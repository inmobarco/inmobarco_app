import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:inmobarco_app/data/services/device_storage.dart';
import 'package:inmobarco_app/data/services/inspection_media_service.dart';
import 'package:inmobarco_app/domain/models/inspection_photo_link.dart';

/// Servicio de fotos sin disco ni plugin: guarda en memoria las fotos
/// pendientes y registra lo que se borra.
class FakeInspectionMedia implements InspectionMediaService {
  /// Error que lanza [process], si hay.
  Object? processError;

  /// Se espera antes de comprimir cada foto: sirve para detener la cola.
  Future<void> Function(String mediaId)? beforeProcess;

  /// Fotos pendientes "en disco", por inventario.
  final pending = <String, List<PendingShot>>{};

  /// Carpetas de inventario "en disco".
  final reportDirs = <String>{};

  final processed = <String>[];
  final deletedFiles = <String>[];
  final discardedTemps = <String>[];
  final discardedPending = <String>[];
  final deletedReports = <String>[];
  List<String> filesOnDisk = [];
  var _seq = 0;

  @override
  Future<void> init() async {}

  @override
  bool get isReady => true;

  @override
  File fileFor(String relativePath) => File('/docs/$relativePath');

  @override
  Future<PendingShot> stash(
    String tempPath, {
    required String reportId,
    required String areaId,
    required DateTime capturedAt,
    InspectionPhotoLink? link,
  }) async {
    final mediaId = 'media${++_seq}';
    final shot = PendingShot(
      mediaId: mediaId,
      reportId: reportId,
      areaId: areaId,
      link: link,
      capturedAt: capturedAt.toUtc(),
      tzOffsetMinutes: capturedAt.timeZoneOffset.inMinutes,
      path: '/docs/inspections/$reportId/incoming/$mediaId.jpg',
    );
    addPending(shot);
    return shot;
  }

  /// Simula una foto pendiente que quedó en disco.
  void addPending(PendingShot shot) {
    reportDirs.add(shot.reportId);
    pending.putIfAbsent(shot.reportId, () => []).add(shot);
  }

  @override
  Future<List<PendingShot>> listPending(String reportId) async =>
      List.of(pending[reportId] ?? const []);

  @override
  Future<void> discardPending(PendingShot shot) async {
    discardedPending.add(shot.mediaId);
    pending[shot.reportId]?.removeWhere((s) => s.mediaId == shot.mediaId);
  }

  @override
  Future<void> discardTemp(String tempPath) async =>
      discardedTemps.add(tempPath);

  @override
  Future<List<String>> listReportIds() async => reportDirs.toList();

  @override
  Future<ProcessedPhoto> process(
    String sourcePath, {
    required String reportId,
    required String mediaId,
  }) async {
    await beforeProcess?.call(mediaId);
    if (processError != null) throw processError!;
    processed.add(mediaId);
    return ProcessedPhoto(
      id: mediaId,
      relativePath: InspectionMediaService.relativePathFor(reportId, mediaId),
      width: 2048,
      height: 1536,
      sizeBytes: 512000,
      sha256: 'f' * 64,
    );
  }

  /// Firmas guardadas: los bytes PNG que llegaron.
  final signatures = <Uint8List>[];

  /// Fotos del firmante procesadas: su ruta de origen.
  final signerPhotos = <String>[];

  /// Si no es null, [saveSignature] espera a que se complete.
  Completer<void>? signatureGate;

  /// Lo que devuelve [listSignoffFiles].
  List<String> signoffFilesOnDisk = const [];

  @override
  Future<ProcessedPhoto> saveSignature(String reportId, Uint8List png) async {
    signatures.add(png);
    await signatureGate?.future;
    final id = 'signature${++_seq}';
    return ProcessedPhoto(
      id: id,
      relativePath: InspectionMediaService.signoffPathFor(reportId, id),
      width: 800,
      height: 300,
      sizeBytes: 45210,
      sha256: 'c' * 64,
    );
  }

  @override
  Future<ProcessedPhoto> processSignerPhoto(
    String reportId,
    String sourcePath,
  ) async {
    signerPhotos.add(sourcePath);
    final id = 'signer${++_seq}';
    return ProcessedPhoto(
      id: id,
      relativePath: InspectionMediaService.signoffPathFor(reportId, id),
      width: 768,
      height: 1024,
      sizeBytes: 150000,
      sha256: 'd' * 64,
    );
  }

  @override
  Future<void> deleteFile(String relativePath) async =>
      deletedFiles.add(relativePath);

  @override
  Future<void> deleteReportFiles(String reportId) async {
    deletedReports.add(reportId);
    pending.remove(reportId);
    reportDirs.remove(reportId);
  }

  @override
  Future<List<String>> listReportFiles(String reportId) async => filesOnDisk;

  @override
  Future<List<String>> listSignoffFiles(String reportId) async =>
      signoffFilesOnDisk;
}

/// Espacio libre fijo.
class FakeDeviceStorage implements DeviceStorage {
  FakeDeviceStorage([this.free]);

  /// Null: no se pudo leer.
  int? free;

  @override
  Future<int?> freeBytes() async => free;
}
