import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';

/// Lo que hace `flutter_image_compress` en Android (BitmapCompressExt.kt):
/// decodifica con `inSampleSize`, escala por
/// `max(1, min(w / minWidth, h / minHeight))` sobre el bitmap sin rotar,
/// trunca y después rota.
({int width, int height}) _pluginOutput(
  int rawWidth,
  int rawHeight, {
  required int minWidth,
  required int minHeight,
  required int inSampleSize,
  int exifRotation = 0,
}) {
  final w = rawWidth / inSampleSize;
  final h = rawHeight / inSampleSize;
  // Con EXIF a 90/270 el plugin intercambia minWidth y minHeight.
  final swap = exifRotation == 90 || exifRotation == 270;
  final mw = swap ? minHeight : minWidth;
  final mh = swap ? minWidth : minHeight;
  final scale = math.max(1.0, math.min(w / mw, h / mh));
  final destW = (w / scale).toInt();
  final destH = (h / scale).toInt();
  return swap ? (width: destH, height: destW) : (width: destW, height: destH);
}

({int width, int height}) _compress(int w, int h, {int exifRotation = 0}) {
  final minSide = InspectionMediaSpec.compressMinSide(w, h);
  return _pluginOutput(
    w,
    h,
    minWidth: minSide,
    minHeight: minSide,
    inSampleSize: InspectionMediaSpec.compressSampleSize(w, h),
    exifRotation: exifRotation,
  );
}

void main() {
  test('spec values', () {
    expect(InspectionMediaSpec.mime, 'image/jpeg');
    expect(InspectionMediaSpec.maxLongSide, 2048);
    expect(InspectionMediaSpec.quality, 80);
    expect(InspectionConstants.maxPhotosPerReport, 100);
  });

  group('targetSize', () {
    test('a 4000 × 3000 image becomes 2048 × 1536', () {
      final size = InspectionMediaSpec.targetSize(4000, 3000);
      expect((size.width, size.height), (2048, 1536));
    });

    test('a portrait 3000 × 4000 image becomes 1536 × 2048', () {
      final size = InspectionMediaSpec.targetSize(3000, 4000);
      expect((size.width, size.height), (1536, 2048));
    });

    test('small images are not upscaled', () {
      final size = InspectionMediaSpec.targetSize(1600, 1200);
      expect((size.width, size.height), (1600, 1200));
    });
  });

  group('plugin parameters keep the long side at 2048 or less', () {
    test('passing 2048 as minWidth and minHeight would NOT work', () {
      // Por esto existe compressMinSide.
      final naive = _pluginOutput(
        4000,
        3000,
        minWidth: 2048,
        minHeight: 2048,
        inSampleSize: 1,
      );
      expect((naive.width, naive.height), (2730, 2048));
    });

    test('landscape 4000 × 3000', () {
      final out = _compress(4000, 3000);
      expect((out.width, out.height), (2048, 1536));
    });

    test('sensor stored landscape with EXIF rotation 90 (portrait photo)', () {
      final out = _compress(4000, 3000, exifRotation: 90);
      expect((out.width, out.height), (1536, 2048));
    });

    test('raw portrait 3000 × 4000', () {
      final out = _compress(3000, 4000);
      expect((out.width, out.height), (1536, 2048));
    });

    test('50 MP 8160 × 6120 is decoded at half size and ends at 2048', () {
      expect(InspectionMediaSpec.compressSampleSize(8160, 6120), 2);
      final out = _compress(8160, 6120);
      expect(math.max(out.width, out.height), 2048);
      expect(math.min(out.width, out.height), 1536);
    });

    test('16:9 and odd ratios never exceed 2048', () {
      for (final (w, h) in [
        (4032, 2268),
        (4624, 3472),
        (3264, 2448),
        (8000, 2000), // panorámica
        (4000, 1800),
        (12000, 9000),
      ]) {
        final out = _compress(w, h);
        final longSide = math.max(out.width, out.height);
        expect(longSide, lessThanOrEqualTo(2048), reason: '$w×$h');
        expect(longSide, greaterThanOrEqualTo(2046), reason: '$w×$h');
      }
    });

    test('images already within the limit keep their size', () {
      final out = _compress(1600, 1200);
      expect((out.width, out.height), (1600, 1200));
      expect(InspectionMediaSpec.compressSampleSize(1600, 1200), 1);
    });
  });
}
