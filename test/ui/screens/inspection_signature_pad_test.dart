import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/ui/screens/inspection_signature_pad_screen.dart';

void main() {
  testWidgets('the signature is a white PNG with the long side at 1200 px', (
    tester,
  ) async {
    final controller = InspectionSignatureController();
    expect(controller.isEmpty, isTrue);
    controller
      ..begin(const Offset(10, 10))
      ..extend(const Offset(300, 150));
    expect(controller.isEmpty, isFalse);

    final image = (await tester.runAsync(() async {
      final png = await controller.toPng(const Size(400, 200));
      final codec = await ui.instantiateImageCodec(png);
      return (await codec.getNextFrame()).image;
    }))!;
    expect(image.width, 1200);
    expect(image.height, 600);

    // Una esquina sin trazo queda blanca y opaca (el JPEG no tiene
    // transparencia).
    final pixels = (await tester.runAsync(
      () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
    ))!;
    final corner = [for (var i = 0; i < 4; i++) pixels.getUint8(i)];
    expect(corner, [255, 255, 255, 255]);
    image.dispose();

    controller.clear();
    expect(controller.isEmpty, isTrue);
    controller.dispose();
  });
}
