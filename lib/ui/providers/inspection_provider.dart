import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../core/constants/inspection_checklist.dart';
import '../../core/constants/inspection_constants.dart';
import '../../core/constants/inspection_signoff.dart';
import '../../data/local/app_database.dart';
import '../../data/local/daos/inspection_dao.dart';
import '../../data/services/device_storage.dart';
import '../../data/services/inspection_media_service.dart';
import '../../domain/models/inspection_photo_link.dart';
import '../../domain/models/inspection_property.dart';
import '../../domain/models/inspection_signer.dart';

/// Resultado de entregar una foto recién tomada.
enum CaptureOutcome {
  queued,
  limitReached,
  notDraft,

  /// La toma guiada ya tiene foto, guardada o en cola.
  shotTaken,
  failed,
}

/// Estado y acciones del inventario de inmuebles.
///
/// Los datos viven en Drift y las pantallas los leen con los `watch*`, que se
/// actualizan solos en cada cambio. Todo se guarda al momento: no hay botón
/// "Guardar".
///
/// Las fotos de la cámara pasan por una cola: cada disparo se guarda al
/// instante como pendiente (ver [PendingShot]) y se comprime después, una a
/// la vez, para que el asesor pueda seguir disparando. Si la app se cierra
/// con fotos en cola, [resumePending] las retoma.
class InspectionProvider extends ChangeNotifier {
  InspectionProvider({
    required InspectionDao dao,
    required InspectionMediaService media,
    DeviceStorage storage = const DeviceStorage(),
  }) : _dao = dao,
       _media = media,
       _storage = storage;

  final InspectionDao _dao;
  final InspectionMediaService _media;
  final DeviceStorage _storage;

  final _queue = <PendingShot>[];

  /// Inventarios cuya firma se está guardando: sus archivos nuevos aún no
  /// tienen fila, y [cleanSignoffOrphans] no debe tocarlos.
  final _signing = <String>{};
  final _queuedIds = <String>{};
  PendingShot? _current;
  Future<void>? _worker;
  bool _paused = false;
  bool _disposed = false;
  final _captureErrors = StreamController<String>.broadcast();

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

  /// Archivos de la carpeta del inventario que no tienen fila ni están
  /// pendientes de guardar. Se muestran como dañados.
  Future<List<String>> findOrphanFiles(String reportId) async {
    if (isSaving(reportId)) return const [];
    final files = await _media.listReportFiles(reportId);
    if (files.isEmpty) return const [];
    final known = {
      for (final photo in await _dao.getPhotos(reportId)) photo.media.localPath,
    };
    // Una foto comprimida cuyo original sigue pendiente se rehace al
    // retomarla: no está dañada.
    final pending = {
      for (final shot in await _media.listPending(reportId)) shot.mediaId,
    };
    return files
        .where(
          (path) =>
              !known.contains(path) &&
              !pending.contains(p.posix.basenameWithoutExtension(path)),
        )
        .toList();
  }

  Future<void> deleteOrphanFile(String relativePath) =>
      _media.deleteFile(relativePath);

  /// Borra los archivos de `signoff/` que ninguna firma guardada usa: los de
  /// una firma que no llegó a guardarse (la app se cerró antes) o los de una
  /// anterior que no se pudieron borrar. No se muestran: no son fotos.
  /// Retorna cuántos borró.
  Future<int> cleanSignoffOrphans(String reportId) async {
    if (_signing.contains(reportId)) return 0;
    final files = await _media.listSignoffFiles(reportId);
    if (files.isEmpty) return 0;
    final known = {
      for (final file in await _dao.getSignoffFiles(reportId)) file.localPath,
    };
    // Pudo empezar a firmarse mientras se leía la carpeta.
    if (_signing.contains(reportId)) return 0;
    var deleted = 0;
    for (final path in files) {
      if (known.contains(path)) continue;
      await _media.deleteFile(path);
      deleted++;
    }
    return deleted;
  }

  // ---------------------------------------------------------------------------
  // Espacio libre
  // ---------------------------------------------------------------------------

  /// Bytes libres del teléfono, o null si no se pudieron leer.
  Future<int?> freeBytes() => _storage.freeBytes();

  /// Hay espacio para empezar un inventario. Si no se puede leer, no bloquea.
  Future<bool> hasSpaceToStart() async {
    final free = await _storage.freeBytes();
    return free == null || free >= InspectionConstants.minFreeBytesToStart;
  }

  /// Hay espacio para tomar una foto más. Si no se puede leer, no bloquea.
  Future<bool> hasSpaceForPhoto() async {
    final free = await _storage.freeBytes();
    return free == null || free >= InspectionConstants.minFreeBytesPerPhoto;
  }

  // ---------------------------------------------------------------------------
  // Inventario
  // ---------------------------------------------------------------------------

  Future<String> createReport({
    required int advisorId,
    required InspectionReportType reportType,
    required InspectionPropertySelection property,
  }) => _dao.createReport(
    advisorId: advisorId,
    reportType: reportType,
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

  Future<InspectionSnapshot?> getSnapshot(String reportId) =>
      _dao.getSnapshot(reportId);

  /// Todo el inventario, actualizado con cada cambio.
  Stream<InspectionSnapshot?> watchSnapshot(String reportId) =>
      _dao.watchSnapshot(reportId);

  /// Agrega lo que le falte del checklist a un borrador. Se llama al abrir
  /// el editor.
  Future<void> ensureChecklist(String reportId) =>
      _dao.ensureChecklist(reportId);

  Future<void> setReportType(String reportId, InspectionReportType type) =>
      _ignoreIfLocked(() => _dao.setReportType(reportId, type));

  Future<void> saveContractNumber(String reportId, String text) =>
      _ignoreIfLocked(() => _dao.updateContractNumber(reportId, text));

  Future<void> setAccessCount(
    String reportId,
    InspectionAccessField field,
    int? count,
  ) => _ignoreIfLocked(() => _dao.updateAccessCount(reportId, field, count));

  Future<void> saveAccessNotes(String reportId, String text) =>
      _ignoreIfLocked(() => _dao.updateAccessNotes(reportId, text));

  /// Espera a que se guarden las fotos en cola y finaliza. Lanza
  /// [InspectionException] con [InspectionError.incomplete] y lo que falta.
  Future<void> complete(String reportId) async {
    await waitUntilSaved(reportId);
    await _dao.completeReport(reportId);
  }

  /// Lanza [InspectionException] si ya se sincronizó.
  Future<void> reopen(String reportId) async {
    // La firma se pierde al reabrir: se borran sus archivos.
    for (final path in await _dao.reopenReport(reportId)) {
      await _media.deleteFile(path);
    }
    // Fotos que quedaron pendientes mientras estaba finalizado.
    await resumePending(reportId);
  }

  /// Guarda la firma de un inventario finalizado: [signaturePng] es el
  /// dibujo con fondo blanco y [photoPath], si el firmante la autorizó, la
  /// foto de la cámara (se borra al terminar). Reemplaza una firma anterior
  /// y borra sus archivos.
  Future<void> signReport(
    String reportId, {
    required InspectionSignerInput signer,
    required Uint8List signaturePng,
    String? photoPath,
    required int consentVersion,
  }) async {
    final created = <String>[];
    _signing.add(reportId);
    try {
      final signature = await _media.saveSignature(reportId, signaturePng);
      created.add(signature.relativePath);
      ProcessedPhoto? photo;
      if (photoPath != null) {
        photo = await _media.processSignerPhoto(reportId, photoPath);
        created.add(photo.relativePath);
      }
      final old = await _dao.saveSignature(
        reportId,
        signer: signer,
        signature: _signoffFile(signature, InspectionSignoffFileRole.signature),
        photo: photo == null
            ? null
            : _signoffFile(photo, InspectionSignoffFileRole.photo),
        consentVersion: consentVersion,
        tzOffsetMinutes: DateTime.now().timeZoneOffset.inMinutes,
      );
      created.clear();
      for (final path in old) {
        await _media.deleteFile(path);
      }
    } finally {
      // Si algo falló, los archivos nuevos sobran.
      for (final path in created) {
        await _media.deleteFile(path);
      }
      if (photoPath != null) await _media.discardTemp(photoPath);
      _signing.remove(reportId);
    }
  }

  /// El inventario va sin firma por [reason]. Borra los archivos de una
  /// firma anterior.
  Future<void> markUnsigned(
    String reportId, {
    required InspectionUnsignedReason reason,
    String notes = '',
  }) async {
    final old = await _dao.saveUnsigned(reportId, reason: reason, notes: notes);
    for (final path in old) {
      await _media.deleteFile(path);
    }
  }

  static NewSignoffFile _signoffFile(
    ProcessedPhoto file,
    InspectionSignoffFileRole role,
  ) => NewSignoffFile(
    id: file.id,
    role: role,
    localPath: file.relativePath,
    width: file.width,
    height: file.height,
    sizeBytes: file.sizeBytes,
    sha256: file.sha256,
  );

  /// Saca de la cola sus fotos, borra las filas y luego la carpeta de
  /// archivos. Si el borrado de archivos falla, quedan huérfanos pero el
  /// inventario ya no aparece.
  Future<void> deleteReport(String reportId) async {
    await _dropQueued((shot) => shot.reportId == reportId);
    await _dao.deleteReport(reportId);
    await _media.deleteReportFiles(reportId);
  }

  /// Cierre de sesión voluntario: borra los inventarios del asesor y sus
  /// fotos, y las carpetas que ya no tienen inventario. Detiene la cola
  /// mientras tanto para que no escriba en carpetas que se están borrando.
  /// Inventarios del asesor que no se han entregado: los que se pierden al
  /// cerrar sesión.
  Future<int> countUnsent(int advisorId) => _dao.countUnsent(advisorId);

  Future<void> deleteAdvisorData(int advisorId) async {
    _paused = true;
    try {
      await _dropQueued((_) => true);
      final ids = await _dao.deleteReportsOfAdvisor(advisorId);
      for (final id in ids) {
        await _media.deleteReportFiles(id);
      }
      final known = await _dao.allReportIds();
      for (final id in await _media.listReportIds()) {
        if (!known.contains(id)) await _media.deleteReportFiles(id);
      }
    } finally {
      _paused = false;
      _startWorker();
    }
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

  // ---------------------------------------------------------------------------
  // Checklist y contadores
  // ---------------------------------------------------------------------------

  /// Null deja el elemento sin revisar.
  Future<void> setItemCondition(
    String itemId,
    InspectionCondition? condition,
  ) => _ignoreIfLocked(() => _dao.setItemCondition(itemId, condition));

  Future<void> saveItemNotes(String itemId, String text) =>
      _ignoreIfLocked(() => _dao.updateItemNotes(itemId, text));

  /// "Todo en buen estado". Retorna cuántos elementos marcó.
  Future<int> markAllGood(String areaId) => _dao.markAllGood(areaId);

  /// Check de un servicio del inmueble (General).
  Future<void> setService(
    String reportId,
    InspectionService service,
    bool present,
  ) => _ignoreIfLocked(() => _dao.setService(reportId, service, present));

  /// Saca de la cola sus fotos, borra la sección y sus fotos, y luego sus
  /// archivos. Lanza [InspectionException] si la sección es obligatoria.
  Future<void> deleteArea(String areaId) async {
    final area = await _dao.getArea(areaId);
    if (area != null && area.isRequired) {
      throw const InspectionException(InspectionError.requiredAreaLocked);
    }
    await _dropQueued((shot) => shot.areaId == areaId);
    final removed = await _dao.deleteArea(areaId);
    for (final media in removed) {
      await _media.deleteFile(media.localPath);
    }
  }

  // ---------------------------------------------------------------------------
  // Fotos
  // ---------------------------------------------------------------------------

  /// Fotos de la cola que faltan por guardar en el inventario.
  int pendingCount(String reportId) =>
      _queue.where((shot) => shot.reportId == reportId).length;

  /// Fotos de la cola que faltan por guardar en la sección, ligadas o no.
  int pendingCountForArea(String areaId) =>
      _queue.where((shot) => shot.areaId == areaId).length;

  /// Fotos libres de la sección (sin vínculo) que faltan por guardar.
  int pendingFreeCountForArea(String areaId) =>
      _queue.where((shot) => shot.areaId == areaId && shot.link == null).length;

  /// Fotos del elemento que faltan por guardar.
  int pendingCountForItem(String itemId) =>
      _queue.where((shot) => shot.link?.itemId == itemId).length;

  /// La toma guiada tiene una foto en cola.
  bool isShotPending(String areaId, InspectionShotSlot slot) => _queue.any(
    (shot) => shot.areaId == areaId && shot.link?.shotSlot == slot,
  );

  /// True mientras el inventario tiene fotos en cola.
  bool isSaving(String reportId) => pendingCount(reportId) > 0;

  /// Espera a que se guarden las fotos en cola del inventario.
  Future<void> waitUntilSaved(String reportId) =>
      _waitForQueue((shot) => shot.reportId == reportId);

  /// Emite el id del inventario cada vez que una foto en cola no se pudo
  /// guardar.
  Stream<String> get captureErrors => _captureErrors.stream;

  /// Fotos que aún caben en el inventario, contando las que están en cola.
  Future<int> remainingPhotos(String reportId) async =>
      InspectionConstants.maxPhotosPerReport -
      await _dao.countPhotos(reportId) -
      pendingCount(reportId);

  /// Recibe la foto que la cámara dejó en [tempPath]: la guarda como
  /// pendiente y la pone en cola. El permiso de cámara y el espacio libre los
  /// revisa la pantalla antes de disparar.
  ///
  /// Con [link] la foto queda ligada a un elemento (con [areaId] = su
  /// sección), a un contador ([areaId] = General) o a una toma guiada.
  Future<CaptureOutcome> addShot({
    required String reportId,
    required String areaId,
    required String tempPath,
    required DateTime capturedAt,
    InspectionPhotoLink? link,
  }) async {
    try {
      final report = await _dao.getReport(reportId);
      if (report == null) {
        await _media.discardTemp(tempPath);
        return CaptureOutcome.failed;
      }
      if (report.status != InspectionStatus.draft) {
        await _media.discardTemp(tempPath);
        return CaptureOutcome.notDraft;
      }
      if (await remainingPhotos(reportId) <= 0) {
        await _media.discardTemp(tempPath);
        return CaptureOutcome.limitReached;
      }
      final slot = link?.shotSlot;
      if (slot != null &&
          (isShotPending(areaId, slot) || await _dao.hasShot(areaId, slot))) {
        await _media.discardTemp(tempPath);
        return CaptureOutcome.shotTaken;
      }
      final shot = await _media.stash(
        tempPath,
        reportId: reportId,
        areaId: areaId,
        capturedAt: capturedAt,
        link: link,
      );
      _enqueue(shot);
      return CaptureOutcome.queued;
    } catch (e) {
      debugPrint('⚠️ Error guardando la foto del inventario: $e');
      await _media.discardTemp(tempPath);
      return CaptureOutcome.failed;
    }
  }

  /// Pone en cola las fotos pendientes del inventario que quedaron en disco
  /// (la app se cerró antes de comprimirlas).
  Future<void> resumePending(String reportId) async {
    try {
      for (final shot in await _media.listPending(reportId)) {
        _enqueue(shot);
      }
    } catch (e) {
      debugPrint('⚠️ No se pudieron retomar las fotos pendientes: $e');
    }
  }

  /// [resumePending] para todos los inventarios con carpeta.
  Future<void> resumeAllPending() async {
    try {
      final known = await _dao.allReportIds();
      for (final id in await _media.listReportIds()) {
        if (known.contains(id)) await resumePending(id);
      }
    } catch (e) {
      debugPrint('⚠️ No se pudieron retomar las fotos pendientes: $e');
    }
  }

  Future<void> saveCaption(String mediaId, String caption) =>
      _ignoreIfLocked(() => _dao.updateCaption(mediaId, caption.trim()));

  /// Borra la fila (las siguientes se renumeran) y luego el archivo.
  Future<void> deletePhoto(String mediaId) async {
    final media = await _dao.deletePhoto(mediaId);
    await _media.deleteFile(media.localPath);
  }

  // ---------------------------------------------------------------------------
  // Cola de fotos
  // ---------------------------------------------------------------------------

  void _enqueue(PendingShot shot) {
    if (!_queuedIds.add(shot.mediaId)) return;
    _queue.add(shot);
    _notify();
    _startWorker();
  }

  void _startWorker() {
    if (_worker != null || _paused || _queue.isEmpty) return;
    _worker = _drain().whenComplete(() {
      _worker = null;
      _startWorker();
    });
  }

  Future<void> _drain() async {
    while (_queue.isNotEmpty && !_paused) {
      final shot = _queue.first;
      _current = shot;
      await _save(shot);
      _current = null;
      _queue.remove(shot);
      _queuedIds.remove(shot.mediaId);
      _notify();
    }
  }

  /// Comprime y guarda una foto pendiente. Nunca lanza.
  Future<void> _save(PendingShot shot) async {
    try {
      // Ya se guardó antes de que la app se cerrara: solo falta limpiar.
      if (await _dao.mediaExists(shot.mediaId)) {
        await _media.discardPending(shot);
        return;
      }
      final processed = await _media.process(
        shot.path,
        reportId: shot.reportId,
        mediaId: shot.mediaId,
      );
      NewInspectionPhoto photo({required bool linked}) => NewInspectionPhoto(
        id: shot.mediaId,
        reportId: shot.reportId,
        areaId: shot.areaId,
        itemId: linked ? shot.link?.itemId : null,
        shotSlot: linked ? shot.link?.shotSlot : null,
        localPath: processed.relativePath,
        width: processed.width,
        height: processed.height,
        sizeBytes: processed.sizeBytes,
        sha256: processed.sha256,
        capturedAt: shot.capturedAt,
        tzOffsetMinutes: shot.tzOffsetMinutes,
      );
      try {
        try {
          await _dao.insertPhoto(photo(linked: true));
        } on InspectionException catch (e) {
          // La toma se llenó mientras esta esperaba (p. ej. dos fotos
          // retomadas tras un cierre): no se pierde, queda como foto libre.
          if (e.error != InspectionError.shotTaken) rethrow;
          debugPrint('ℹ️ La toma ya tenía foto: se guarda como foto libre');
          await _dao.insertPhoto(photo(linked: false));
        }
      } catch (_) {
        // Sin fila no debe quedar archivo.
        await _media.deleteFile(processed.relativePath);
        rethrow;
      }
      await _media.discardPending(shot);
    } on InspectionException catch (e) {
      switch (e.error) {
        // Finalizado mientras estaba en cola: se conserva y se retoma al
        // reabrirlo.
        case InspectionError.notDraft:
          debugPrint('ℹ️ Foto pendiente conservada: el inventario se finalizó');
        // La sección o el inventario se borraron: la foto ya no va.
        case InspectionError.notFound:
          await _media.discardPending(shot);
        default:
          debugPrint('⚠️ Foto del inventario descartada: ${e.error.name}');
          await _media.discardPending(shot);
          _reportError(shot.reportId);
      }
    } catch (e) {
      debugPrint('⚠️ Error comprimiendo la foto del inventario: $e');
      await _media.discardPending(shot);
      _reportError(shot.reportId);
    }
  }

  /// Saca de la cola las fotos que cumplen [test], borra sus archivos
  /// pendientes y espera a que termine la que se está guardando si es una de
  /// ellas.
  Future<void> _dropQueued(bool Function(PendingShot) test) async {
    final dropped = [
      for (final shot in _queue)
        if (test(shot) && !identical(shot, _current)) shot,
    ];
    for (final shot in dropped) {
      _queue.remove(shot);
      _queuedIds.remove(shot.mediaId);
      await _media.discardPending(shot);
    }
    if (dropped.isNotEmpty) _notify();
    await _waitForQueue(test);
  }

  /// Espera a que no quede en cola ninguna foto que cumpla [test].
  Future<void> _waitForQueue(bool Function(PendingShot) test) async {
    while (_queue.any(test)) {
      final worker = _worker;
      if (worker == null) {
        // La cola está detenida: no hay quién guarde esas fotos ahora.
        return;
      }
      await worker;
    }
  }

  void _reportError(String reportId) {
    if (!_captureErrors.isClosed) _captureErrors.add(reportId);
  }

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

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _captureErrors.close();
    super.dispose();
  }

  /// Mensaje para el asesor; con [InspectionError.incomplete], lo que falta.
  static String describe(InspectionException e) {
    final lines = e.validation?.summary() ?? const <String>[];
    if (e.error != InspectionError.incomplete || lines.isEmpty) {
      return messageFor(e.error);
    }
    return 'Falta para finalizar:\n${lines.join('\n')}';
  }

  /// Mensaje para el asesor.
  static String messageFor(InspectionError error) => switch (error) {
    InspectionError.notFound => 'El inventario ya no existe.',
    InspectionError.notDraft =>
      'El inventario está finalizado. Reábrelo para editarlo.',
    InspectionError.notCompleted => 'El inventario no está finalizado.',
    InspectionError.alreadySynced =>
      'El inventario ya se entregó y no se puede reabrir.',
    InspectionError.photoLimit =>
      'Llegaste al límite de ${InspectionConstants.maxPhotosPerReport} fotos.',
    InspectionError.areaLimit =>
      'Llegaste al límite de ${InspectionLimits.maxAreasPerReport} secciones.',
    InspectionError.incomplete => 'Al inventario le falta información.',
    InspectionError.requiredAreaLocked =>
      'Las secciones obligatorias no se pueden eliminar.',
    InspectionError.shotTaken => 'Esa toma ya tiene foto.',
    InspectionError.notQueued => 'El inventario no está en cola de envío.',
    InspectionError.notSignedOff =>
      'Falta la firma del inventario o el motivo por el que no se firmó.',
    InspectionError.sendPending =>
      'El inventario está en cola de envío: ya no se puede cambiar la firma.',
  };

  /// Mensaje cuando el teléfono no tiene espacio para seguir.
  static const String noSpaceMessage =
      'Libera espacio en el teléfono para seguir tomando fotos.';
}
