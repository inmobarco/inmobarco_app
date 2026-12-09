import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/data/local/daos/inspection_dao.dart';
import 'package:inmobarco_app/data/services/inspection_media_service.dart';
import 'package:inmobarco_app/domain/models/inspection_property.dart';
import 'package:inmobarco_app/ui/providers/inspection_provider.dart';

/// Servicio de fotos sin cámara ni plugin: registra lo que se borra.
class _FakeMedia implements InspectionMediaService {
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

void main() {
  late AppDatabase db;
  late InspectionDao dao;
  late _FakeMedia media;
  late InspectionProvider provider;
  late String reportId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dao = InspectionDao(db);
    media = _FakeMedia();
    provider = InspectionProvider(dao: dao, media: media);
    reportId = await provider.createReport(
      advisorId: 7,
      property: const InspectionPropertySelection(label: 'Apto 101'),
    );
  });

  tearDown(() => db.close());

  test('captures, stores the row and discards the temp file', () async {
    final outcome = await provider.capturePhoto(reportId);

    expect(outcome, CaptureOutcome.captured);
    final photo = (await dao.getPhotos(reportId)).single;
    expect(photo.label, 'foto_1');
    expect(photo.media.localPath, 'inspections/$reportId/media1.jpg');
    expect(photo.media.capturedAt.isUtc, isTrue);
    expect(
      photo.media.tzOffsetMinutes,
      DateTime.now().timeZoneOffset.inMinutes,
    );
    expect(media.discardedTemps, ['/cache/shot.jpg']);
    expect(media.deletedFiles, isEmpty);
    expect(provider.isCapturing, isFalse);
  });

  test('cancelling the camera stores nothing', () async {
    media.nextShot = null;
    expect(await provider.capturePhoto(reportId), CaptureOutcome.cancelled);
    expect(await dao.countPhotos(reportId), 0);
  });

  test('a compression failure keeps no row and discards the temp', () async {
    media.processError = const InspectionMediaException('boom');
    expect(await provider.capturePhoto(reportId), CaptureOutcome.failed);
    expect(await dao.countPhotos(reportId), 0);
    expect(media.discardedTemps, ['/cache/shot.jpg']);
  });

  test(
    'if the row cannot be inserted the compressed file is deleted',
    () async {
      await provider.capturePhoto(reportId);
      // El inventario se finaliza mientras se procesa la siguiente foto.
      media.beforeProcessReturns = () => dao.completeReport(reportId);

      expect(await provider.capturePhoto(reportId), CaptureOutcome.notDraft);
      expect(media.deletedFiles, ['inspections/$reportId/media2.jpg']);
      expect(media.discardedTemps, hasLength(2));
      expect(await dao.countPhotos(reportId), 1);
    },
  );

  test('does not open the camera once the limit is reached', () async {
    for (var i = 0; i < InspectionConstants.maxPhotosPerReport; i++) {
      await provider.capturePhoto(reportId);
    }
    media.discardedTemps.clear();
    expect(await provider.capturePhoto(reportId), CaptureOutcome.limitReached);
    expect(media.discardedTemps, isEmpty, reason: 'camera never opened');
  });

  test('deletePhoto removes the row and then the file', () async {
    await provider.capturePhoto(reportId);
    final mediaId = (await dao.getPhotos(reportId)).single.media.id;
    await provider.deletePhoto(mediaId);
    expect(await dao.countPhotos(reportId), 0);
    expect(media.deletedFiles, ['inspections/$reportId/$mediaId.jpg']);
  });

  test('deleteReport removes rows and the report folder', () async {
    await provider.capturePhoto(reportId);
    await provider.deleteReport(reportId);
    expect(await dao.getReport(reportId), isNull);
    expect(media.deletedReports, [reportId]);
  });

  test('files without a row are reported as orphans', () async {
    await provider.capturePhoto(reportId);
    media.filesOnDisk = [
      'inspections/$reportId/media1.jpg',
      'inspections/$reportId/lost.jpg',
    ];
    expect(await provider.findOrphanFiles(reportId), [
      'inspections/$reportId/lost.jpg',
    ]);
  });

  test('autosave on a completed report is silently discarded', () async {
    await provider.capturePhoto(reportId);
    await provider.complete(reportId);
    await provider.saveGeneralNotes(reportId, 'late keystroke');
    expect((await dao.getReport(reportId))!.generalNotes, '');
  });
}
