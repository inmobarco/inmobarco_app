import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/data/services/inspection_media_service.dart';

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
  });
}
