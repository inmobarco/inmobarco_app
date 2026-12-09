import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:inmobarco_app/data/services/inspection_media_service.dart';

/// Servicio de fotos sin cámara ni plugin: registra lo que se borra.
class FakeInspectionMedia implements InspectionMediaService {
  XFile? nextShot = XFile('/cache/shot.jpg');
  Object? processError;
  Future<void> Function()? beforeProcessReturns;
  final deletedFiles = <String>[];
  final discardedTemps = <String>[];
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
  Future<XFile?> takePicture() async => nextShot;

  @override
  Future<ProcessedPhoto> process(XFile shot, String reportId) async {
    if (processError != null) throw processError!;
    await beforeProcessReturns?.call();
    final id = 'media${++_seq}';
    return ProcessedPhoto(
      id: id,
      relativePath: InspectionMediaService.relativePathFor(reportId, id),
      width: 2048,
      height: 1536,
      sizeBytes: 512000,
      sha256: 'f' * 64,
    );
  }

  @override
  Future<void> discardTemp(XFile shot) async => discardedTemps.add(shot.path);

  @override
  Future<void> deleteFile(String relativePath) async =>
      deletedFiles.add(relativePath);

  @override
  Future<void> deleteReportFiles(String reportId) async =>
      deletedReports.add(reportId);

  @override
  Future<List<String>> listReportFiles(String reportId) async => filesOnDisk;
}
