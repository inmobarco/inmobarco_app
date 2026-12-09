import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/inspection_constants.dart';
import '../../data/local/app_database.dart';
import '../../data/local/daos/inspection_dao.dart';
import '../../data/services/inspection_media_service.dart';
import '../../domain/models/inspection_property.dart';

/// Resultado de tomar una foto.
enum CaptureOutcome {
  captured,
  cancelled,
  busy,
  limitReached,
  notDraft,
  failed,
}

/// Estado y acciones del inventario de inmuebles.
///
/// Los datos viven en Drift y las pantallas los leen con los `watch*`, que se
/// actualizan solos en cada cambio. Todo se guarda al momento: no hay botón
/// "Guardar". El único estado propio es la captura en curso.
class InspectionProvider extends ChangeNotifier {
  InspectionProvider({
    required InspectionDao dao,
    required InspectionMediaService media,
  }) : _dao = dao,
       _media = media;

  final InspectionDao _dao;
  final InspectionMediaService _media;

  bool _isCapturing = false;
  bool _disposed = false;

  /// True mientras se toma o se procesa una foto: evita dos capturas a la vez.
  bool get isCapturing => _isCapturing;

  /// Resuelve la carpeta de documentos para que [fileFor] sea síncrono.
  Future<void> ensureReady() => _media.init();
  bool get isReady => _media.isReady;

  File fileFor(String relativePath) => _media.fileFor(relativePath);

  // ---------------------------------------------------------------------------
  // Lectura
  // ---------------------------------------------------------------------------

  Stream<List<InspectionReportSummary>> watchReports(int advisorId) =>
      _dao.watchReports(advisorId);

  Stream<InspectionReport?> watchReport(String reportId) =>
      _dao.watchReport(reportId);

  Stream<List<InspectionArea>> watchAreas(String reportId) =>
      _dao.watchAreas(reportId);

  Stream<List<InspectionPhoto>> watchPhotos(String reportId) =>
      _dao.watchPhotos(reportId);

  /// Archivos de la carpeta del inventario que no tienen fila (p. ej. la app
  /// se cerró mientras se comprimía una foto). Se muestran como dañados.
  Future<List<String>> findOrphanFiles(String reportId) async {
    if (_isCapturing) return const [];
    final files = await _media.listReportFiles(reportId);
    if (files.isEmpty) return const [];
    final known = {
      for (final photo in await _dao.getPhotos(reportId)) photo.media.localPath,
    };
    return files.where((path) => !known.contains(path)).toList();
  }

  Future<void> deleteOrphanFile(String relativePath) =>
      _media.deleteFile(relativePath);

  // ---------------------------------------------------------------------------
  // Inventario
  // ---------------------------------------------------------------------------

  Future<String> createReport({
    required int advisorId,
    required InspectionPropertySelection property,
  }) => _dao.createReport(
    advisorId: advisorId,
    propertyLabel: property.label,
    propertyIdWasi: property.wasiId,
    propertyReference: property.reference,
  );

  Future<void> setProperty(
    String reportId,
    InspectionPropertySelection property,
  ) => _dao.updateProperty(
    reportId,
    propertyLabel: property.label,
    propertyIdWasi: property.wasiId,
    propertyReference: property.reference,
  );

  Future<void> saveUnitLabel(String reportId, String text) => _ignoreIfLocked(
    () => _dao.updateUnitLabel(
      reportId,
      text.trim().isEmpty ? null : text.trim(),
    ),
  );

  Future<void> saveGeneralNotes(String reportId, String text) =>
      _ignoreIfLocked(() => _dao.updateGeneralNotes(reportId, text));

  /// Lanza [InspectionException] si falta el inmueble o alguna sección
  /// obligatoria no tiene fotos.
  Future<void> complete(String reportId) => _dao.completeReport(reportId);

  /// Lanza [InspectionException] si ya se sincronizó.
  Future<void> reopen(String reportId) => _dao.reopenReport(reportId);

  /// Borra las filas y luego la carpeta de archivos. Si el borrado de archivos
  /// falla, quedan huérfanos pero el inventario ya no aparece.
  Future<void> deleteReport(String reportId) async {
    await _dao.deleteReport(reportId);
    await _media.deleteReportFiles(reportId);
  }

  // ---------------------------------------------------------------------------
  // Secciones
  // ---------------------------------------------------------------------------

  /// Agrega una sección del catálogo al final. Retorna su id.
  Future<String> addArea(String reportId, InspectionAreaType type) =>
      _dao.addArea(reportId, type.slug);

  /// Un nombre en blanco no se guarda: la sección conserva el que tenía.
  Future<void> renameArea(String areaId, String name) async {
    if (name.trim().isEmpty) return;
    await _dao.renameArea(areaId, name);
  }

  Future<void> saveAreaNotes(String areaId, String text) =>
      _ignoreIfLocked(() => _dao.updateAreaNotes(areaId, text));

  /// Borra la sección y sus fotos, y luego sus archivos. Lanza
  /// [InspectionException] si la sección es obligatoria.
  Future<void> deleteArea(String areaId) async {
    final removed = await _dao.deleteArea(areaId);
    for (final media in removed) {
      await _media.deleteFile(media.localPath);
    }
  }

  // ---------------------------------------------------------------------------
  // Fotos
  // ---------------------------------------------------------------------------

  /// Toma una foto con la cámara, la comprime a su ruta definitiva, guarda su
  /// fila en la sección [areaId] (la primera si es null) y borra la temporal.
  /// El permiso de cámara lo pide la pantalla antes.
  Future<CaptureOutcome> capturePhoto(String reportId, {String? areaId}) async {
    if (_isCapturing) return CaptureOutcome.busy;
    _setCapturing(true);
    XFile? shot;
    try {
      if (await _dao.countPhotos(reportId) >=
          InspectionConstants.maxPhotosPerReport) {
        return CaptureOutcome.limitReached;
      }
      shot = await _media.takePicture();
      if (shot == null) return CaptureOutcome.cancelled;
      final capturedAt = DateTime.now();

      final processed = await _media.process(shot, reportId);
      try {
        await _dao.insertPhoto(
          NewInspectionPhoto(
            id: processed.id,
            reportId: reportId,
            areaId: areaId,
            localPath: processed.relativePath,
            width: processed.width,
            height: processed.height,
            sizeBytes: processed.sizeBytes,
            sha256: processed.sha256,
            capturedAt: capturedAt.toUtc(),
            tzOffsetMinutes: capturedAt.timeZoneOffset.inMinutes,
          ),
        );
      } catch (_) {
        // Sin fila no debe quedar archivo.
        await _media.deleteFile(processed.relativePath);
        rethrow;
      }
      return CaptureOutcome.captured;
    } on InspectionException catch (e) {
      return switch (e.error) {
        InspectionError.photoLimit => CaptureOutcome.limitReached,
        InspectionError.notDraft => CaptureOutcome.notDraft,
        _ => CaptureOutcome.failed,
      };
    } catch (e) {
      debugPrint('⚠️ Error tomando la foto del inventario: $e');
      return CaptureOutcome.failed;
    } finally {
      if (shot != null) await _media.discardTemp(shot);
      _setCapturing(false);
    }
  }

  Future<void> saveCaption(String mediaId, String caption) =>
      _ignoreIfLocked(() => _dao.updateCaption(mediaId, caption.trim()));

  /// Borra la fila (las siguientes se renumeran) y luego el archivo.
  Future<void> deletePhoto(String mediaId) async {
    final media = await _dao.deletePhoto(mediaId);
    await _media.deleteFile(media.localPath);
  }

  /// Pasa la foto al final de otra sección del mismo inventario.
  Future<void> movePhoto(String mediaId, String areaId) =>
      _dao.movePhoto(mediaId, areaId);

  // ---------------------------------------------------------------------------
  // Auxiliares
  // ---------------------------------------------------------------------------

  /// Guardados automáticos: si el inventario se finalizó o se borró mientras
  /// había un cambio pendiente, ese cambio se descarta.
  Future<void> _ignoreIfLocked(Future<void> Function() save) async {
    try {
      await save();
    } on InspectionException catch (e) {
      debugPrint('ℹ️ Cambio del inventario descartado: ${e.error.name}');
    }
  }

  void _setCapturing(bool value) {
    _isCapturing = value;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// Mensaje para el asesor, con las secciones que falten si las hay.
  static String describe(InspectionException e) =>
      messageFor(e.error, areaNames: e.areaNames);

  /// Mensaje para el asesor.
  static String messageFor(
    InspectionError error, {
    List<String> areaNames = const [],
  }) => switch (error) {
    InspectionError.notFound => 'El inventario ya no existe.',
    InspectionError.notDraft =>
      'El inventario está finalizado. Reábrelo para editarlo.',
    InspectionError.notCompleted => 'El inventario no está finalizado.',
    InspectionError.alreadySynced =>
      'El inventario ya se sincronizó y no se puede reabrir.',
    InspectionError.photoLimit =>
      'Llegaste al límite de ${InspectionConstants.maxPhotosPerReport} fotos.',
    InspectionError.missingProperty => 'Elige el inmueble antes de finalizar.',
    InspectionError.noPhotos => 'Toma al menos una foto antes de finalizar.',
    InspectionError.requiredAreaEmpty =>
      areaNames.isEmpty
          ? 'Cada sección obligatoria necesita al menos una foto.'
          : areaNames.length == 1
          ? 'Falta al menos una foto en ${areaNames.single}.'
          : 'Falta al menos una foto en: ${areaNames.join(', ')}.',
    InspectionError.requiredAreaLocked =>
      'Las secciones obligatorias no se pueden eliminar.',
  };
}
