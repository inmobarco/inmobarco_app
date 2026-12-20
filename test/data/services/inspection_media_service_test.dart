import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_checklist.dart';
import 'package:inmobarco_app/data/services/inspection_media_service.dart';
import 'package:inmobarco_app/domain/models/inspection_photo_link.dart';

/// JPEG mínimo: SOI, APP0 de relleno, SOF0 con [width] × [height], SOS y EOI.
Uint8List _jpegHeader(int width, int height, {int sofMarker = 0xC0}) =>
    Uint8List.fromList([
      0xFF, 0xD8, // SOI
      0xFF, 0xE0, 0x00, 0x06, 0x4A, 0x46, 0x49, 0x46, // APP0 (length 6)
      0xFF, sofMarker, 0x00, 0x11, 0x08, // SOFn, length 17, precision 8
      height >> 8, height & 0xFF,
      width >> 8, width & 0xFF,
      0x03, 0x01, 0x22, 0x00, 0x02, 0x11, 0x01, 0x03, 0x11, 0x01,
      0xFF, 0xDA, 0x00, 0x02, // SOS
      0xFF, 0xD9, // EOI
    ]);

void main() {
  group('readJpegSize', () {
    test('reads width and height from SOF0', () {
      final size = readJpegSize(_jpegHeader(2048, 1536));
      expect((size!.width, size.height), (2048, 1536));
    });

    test('reads progressive SOF2', () {
      final size = readJpegSize(_jpegHeader(1536, 2048, sofMarker: 0xC2));
      expect((size!.width, size.height), (1536, 2048));
    });

    test('returns null for non-JPEG data', () {
      expect(
        readJpegSize(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47])),
        isNull,
      );
      expect(readJpegSize(Uint8List(0)), isNull);
    });
  });

  test('analyzeJpegBytes computes size, dimensions and sha256', () {
    final bytes = _jpegHeader(2048, 1536);
    final info = analyzeJpegBytes(bytes);
    expect(info.width, 2048);
    expect(info.height, 1536);
    expect(info.sizeBytes, bytes.length);
    expect(info.sha256, sha256.convert(bytes).toString());
    expect(info.sha256, hasLength(64));
  });

  test('analyzeJpegBytes rejects files that are not JPEG', () {
    expect(
      () => analyzeJpegBytes(Uint8List.fromList([1, 2, 3, 4])),
      throwsA(isA<InspectionMediaException>()),
    );
  });

  group('files', () {
    late Directory docs;
    late InspectionMediaService service;

    setUp(() async {
      docs = await Directory.systemTemp.createTemp('inspection_media_test');
      service = InspectionMediaService(documentsDirectory: () async => docs);
      await service.init();
    });

    tearDown(() async {
      if (await docs.exists()) await docs.delete(recursive: true);
    });

    test('relative paths use the media id and forward slashes', () {
      expect(
        InspectionMediaService.relativePathFor('r1', 'm1'),
        'inspections/r1/m1.jpg',
      );
    });

    test('deleteReportFiles removes inspections/{report_id}/', () async {
      final file = service.fileFor('inspections/r1/m1.jpg');
      await file.create(recursive: true);
      final other = service.fileFor('inspections/r2/m2.jpg');
      await other.create(recursive: true);

      expect(await service.listReportFiles('r1'), ['inspections/r1/m1.jpg']);
      await service.deleteReportFiles('r1');

      expect(await Directory('${docs.path}/inspections/r1').exists(), isFalse);
      expect(await other.exists(), isTrue);
      expect(await service.listReportFiles('r1'), isEmpty);
    });

    test('the signoff files are listed apart from the photos', () async {
      await service.fileFor('inspections/r1/m1.jpg').create(recursive: true);
      await service
          .fileFor('inspections/r1/signoff/s1.jpg')
          .create(recursive: true);

      expect(await service.listReportFiles('r1'), ['inspections/r1/m1.jpg']);
      expect(await service.listSignoffFiles('r1'), [
        'inspections/r1/signoff/s1.jpg',
      ]);
      expect(await service.listSignoffFiles('r2'), isEmpty);
    });

    Future<String> cameraTemp(String name) async {
      final temp = File('${docs.path}/cache/$name');
      await temp.create(recursive: true);
      await temp.writeAsBytes([1, 2, 3]);
      return temp.path;
    }

    test('stash moves the camera file into incoming with its data', () async {
      final ids = ['m1'].iterator;
      service = InspectionMediaService(
        documentsDirectory: () async => docs,
        newId: () => (ids..moveNext()).current,
      );
      final tempPath = await cameraTemp('CAP_1.jpg');
      final capturedAt = DateTime(2026, 12, 9, 10, 30, 15, 123, 456);

      final shot = await service.stash(
        tempPath,
        reportId: 'r1',
        areaId: 'area-1',
        capturedAt: capturedAt,
      );

      expect(await File(tempPath).exists(), isFalse);
      expect(await File(shot.path).readAsBytes(), [1, 2, 3]);
      expect(shot.path, contains('inspections'));
      expect(shot.path, contains('incoming'));
      expect(shot.mediaId, 'm1');
      expect(shot.reportId, 'r1');
      expect(shot.areaId, 'area-1');
      expect(shot.capturedAt, capturedAt.toUtc());
      expect(shot.capturedAt.isUtc, isTrue);
      expect(shot.tzOffsetMinutes, capturedAt.timeZoneOffset.inMinutes);
      expect(shot.link, isNull);
    });

    test('a linked shot keeps its link on disk', () async {
      await service.stash(
        await cameraTemp('e.jpg'),
        reportId: 'r1',
        areaId: 'a1',
        capturedAt: DateTime.utc(2026, 12, 9, 15),
        link: const InspectionPhotoLink.shot(InspectionShotSlot.panoOpposite),
      );
      await service.stash(
        await cameraTemp('f.jpg'),
        reportId: 'r1',
        areaId: 'a1',
        capturedAt: DateTime.utc(2026, 12, 9, 15, 1),
        link: const InspectionPhotoLink.item('item-uuid-1'),
      );
      final pending = await service.listPending('r1');
      expect(
        [for (final s in pending) s.link],
        [
          const InspectionPhotoLink.shot(InspectionShotSlot.panoOpposite),
          const InspectionPhotoLink.item('item-uuid-1'),
        ],
      );
    });

    test('listPending reads the shots back in capture order', () async {
      final first = DateTime.utc(2026, 12, 9, 15);
      await service.stash(
        await cameraTemp('b.jpg'),
        reportId: 'r1',
        areaId: 'a2',
        capturedAt: first.add(const Duration(seconds: 5)),
      );
      await service.stash(
        await cameraTemp('a.jpg'),
        reportId: 'r1',
        areaId: 'a1',
        capturedAt: first,
      );
      // Un archivo ajeno no rompe la lectura.
      await File(
        '${docs.path}/inspections/r1/incoming/basura.jpg',
      ).writeAsBytes([0]);

      final pending = await service.listPending('r1');
      expect([for (final s in pending) s.areaId], ['a1', 'a2']);
      expect(pending.first.capturedAt, first);
      expect(await service.listPending('r2'), isEmpty);

      await service.discardPending(pending.first);
      expect(await service.listPending('r1'), hasLength(1));
    });

    test('pending shots are not listed as report files', () async {
      await service.fileFor('inspections/r1/m1.jpg').create(recursive: true);
      await service.stash(
        await cameraTemp('c.jpg'),
        reportId: 'r1',
        areaId: 'a1',
        capturedAt: DateTime.now(),
      );
      expect(await service.listReportFiles('r1'), ['inspections/r1/m1.jpg']);
    });

    test('deleteReportFiles also removes pending shots', () async {
      await service.stash(
        await cameraTemp('d.jpg'),
        reportId: 'r1',
        areaId: 'a1',
        capturedAt: DateTime.now(),
      );
      await service.deleteReportFiles('r1');
      expect(await service.listPending('r1'), isEmpty);
    });

    test('listReportIds lists the report folders', () async {
      expect(await service.listReportIds(), isEmpty);
      await service.fileFor('inspections/r1/m1.jpg').create(recursive: true);
      await service.fileFor('inspections/r2/m2.jpg').create(recursive: true);
      expect(await service.listReportIds(), unorderedEquals(['r1', 'r2']));
    });
  });

  group('PendingShot', () {
    test('the file name round-trips, including negative offsets', () {
      final name = PendingShot.fileNameFor(
        mediaId: '0b5e-uuid',
        areaId: '7f3a-uuid',
        capturedAt: DateTime.utc(2026, 12, 9, 15, 0, 0, 1, 2),
        tzOffsetMinutes: -300,
      );
      final shot = PendingShot.parse('/x/incoming/$name', 'r1')!;
      expect(shot.mediaId, '0b5e-uuid');
      expect(shot.areaId, '7f3a-uuid');
      expect(shot.capturedAt, DateTime.utc(2026, 12, 9, 15, 0, 0, 1, 2));
      expect(shot.tzOffsetMinutes, -300);
      expect(shot.reportId, 'r1');
      expect(shot.path, '/x/incoming/$name');
    });

    test('the link round-trips in the file name', () {
      for (final link in const [
        InspectionPhotoLink.item('3c1d-uuid'),
        InspectionPhotoLink.shot(InspectionShotSlot.panoDoor),
      ]) {
        final name = PendingShot.fileNameFor(
          mediaId: 'm',
          areaId: 'a',
          capturedAt: DateTime.utc(2026),
          tzOffsetMinutes: 0,
          link: link,
        );
        final shot = PendingShot.parse('/x/$name', 'r1')!;
        expect(shot.link, link);
        expect(shot.areaId, 'a');
      }
      // Sin vínculo: foto libre, como las de antes.
      expect(PendingShot.parse('/x/m__a__1__0.jpg', 'r1')!.link, isNull);
      // Los contadores ya no existen: su foto pendiente queda libre.
      final meter = PendingShot.parse('/x/m__a__1__0__meter-9a2b.jpg', 'r1')!;
      expect(meter.link, isNull);
      expect(meter.areaId, 'a');
    });

    test('rejects names that are not pending shots', () {
      expect(PendingShot.parse('/x/m1.jpg', 'r1'), isNull);
      expect(PendingShot.parse('/x/a__b__notanumber__0.jpg', 'r1'), isNull);
      expect(PendingShot.parse('/x/__b__1__0.jpg', 'r1'), isNull);
      expect(PendingShot.parse('/x/a__b__1__0__shot-nope.jpg', 'r1'), isNull);
      expect(PendingShot.parse('/x/a__b__1__0__item-.jpg', 'r1'), isNull);
      expect(PendingShot.parse('/x/a__b__1__0__x-1__y.jpg', 'r1'), isNull);
    });
  });
}
