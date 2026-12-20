import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:inmobarco_app/core/constants/inspection_signoff.dart';
import 'package:inmobarco_app/ui/screens/inspection_editor_screen.dart';
import 'package:inmobarco_app/ui/screens/inspection_signature_pad_screen.dart';
import 'package:inmobarco_app/ui/screens/inspection_signoff_screen.dart';

import '../../helpers/inspection_fill.dart';
import '../../helpers/inspection_widget_harness.dart';

void main() {
  late InspectionWidgetHarness h;

  setUpAll(() => initializeDateFormatting('es_ES'));
  setUp(() => h = InspectionWidgetHarness());
  tearDown(() => h.close());

  /// Un inventario finalizado, sin firma todavía.
  Future<void> finished(WidgetTester tester) async {
    await h.createReport(tester);
    await h.real(tester, () => fillChecklist(h.dao, h.reportId));
    await h.real(tester, () => h.provider.complete(h.reportId));
  }

  /// Editor de un inventario finalizado, con la pantalla de firma abierta.
  Future<void> openFromEditor(WidgetTester tester) async {
    await finished(tester);
    await h.pumpScreen(tester, InspectionEditorScreen(reportId: h.reportId));
    await h.tapAndSettle(tester, find.text('Firmar'));
    expect(find.byType(InspectionSignoffScreen), findsOneWidget);
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  Future<void> fillSigner(WidgetTester tester) async {
    await tester.enterText(field('Nombre completo'), 'Ana María Pérez');
    await tester.enterText(field('Número de documento'), '1.037.000.111');
    await tester.enterText(field('Teléfono'), '300 123 4567');
    await tester.pump();
  }

  Future<void> acceptConsent(WidgetTester tester) async {
    await tester.tap(find.text('El firmante leyó y acepta la autorización'));
    await tester.pump();
  }

  /// Abre el lienzo, traza una línea y vuelve con la firma.
  Future<void> drawSignature(WidgetTester tester) async {
    await tester.tap(find.text('Firmar'));
    await tester.pumpAndSettle();
    expect(find.byType(InspectionSignaturePadScreen), findsOneWidget);
    expect(find.text('Ana María Pérez'), findsOneWidget);
    await tester.drag(
      find.bySemanticsLabel('Recuadro de la firma'),
      const Offset(120, 30),
    );
    await tester.pump();
    await tester.tap(find.text('Listo'));
    // Dibujar el PNG corre fuera del reloj falso de la prueba.
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.byType(InspectionSignaturePadScreen), findsNothing);
    expect(find.text('Firmar de nuevo'), findsOneWidget);
  }

  Future<void> save(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await h.tapAndSettle(tester, find.text(label));
  }

  testWidgets('signing stores the signer and the signature', (tester) async {
    await openFromEditor(tester);
    expect(find.text('Autorización de tratamiento de datos'), findsOneWidget);
    expect(find.text('Segundo párrafo.'), findsOneWidget);

    await fillSigner(tester);
    await acceptConsent(tester);
    await drawSignature(tester);
    await save(tester, 'Guardar firma');

    // De vuelta en el editor, listo para enviar.
    expect(find.byType(InspectionSignoffScreen), findsNothing);
    expect(
      find.text('Firmado por Ana María Pérez · CC 1037000111'),
      findsOneWidget,
    );
    expect(find.text('Enviar'), findsOneWidget);
    expect(find.text('Cambiar firma'), findsOneWidget);

    final snapshot = await h.snapshot(tester);
    final signoff = snapshot.signoff!;
    expect(signoff.documentNumber, '1037000111');
    expect(signoff.phone, '3001234567');
    expect(signoff.capacity, 'tenant');
    expect(signoff.consentVersion, 1);
    expect([for (final f in snapshot.signoffFiles) f.role], ['signature']);
    // El lienzo entrega un PNG.
    expect(h.media.signatures.single.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);

    await h.unmount(tester);
  });

  testWidgets('nothing is saved until the data, consent and signature are in', (
    tester,
  ) async {
    await openFromEditor(tester);

    await save(tester, 'Guardar firma');
    expect(find.text('Escribe el nombre completo.'), findsOneWidget);
    expect(find.text('De 7 a 15 dígitos.'), findsOneWidget);
    expect(find.text('Revisa los datos del firmante.'), findsOneWidget);

    await fillSigner(tester);
    expect(find.text('Escribe el nombre completo.'), findsNothing);
    await save(tester, 'Guardar firma');
    expect(
      find.text('El firmante debe aceptar la autorización.'),
      findsOneWidget,
    );

    await acceptConsent(tester);
    await save(tester, 'Guardar firma');
    expect(find.text('Falta la firma.'), findsOneWidget);

    expect(find.byType(InspectionSignoffScreen), findsOneWidget);
    expect((await h.snapshot(tester)).signoff, isNull);

    await h.unmount(tester);
  });

  testWidgets('a legal representative also gives the company', (tester) async {
    await openFromEditor(tester);
    expect(field('Empresa arrendataria'), findsNothing);

    await tester.tap(find.text('Arrendatario'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(InspectionSignerCapacity.legalRepresentative.label).last,
    );
    await tester.pumpAndSettle();
    expect(field('Empresa arrendataria'), findsOneWidget);
    expect(field('NIT de la empresa'), findsOneWidget);

    await fillSigner(tester);
    await save(tester, 'Guardar firma');
    expect(find.text('Escribe el nombre de la empresa.'), findsOneWidget);

    await h.unmount(tester);
  });

  testWidgets('without a signature, the reason and a note', (tester) async {
    await openFromEditor(tester);

    await tester.tap(find.text('Sin firma'));
    await tester.pump();
    await save(tester, 'Guardar sin firma');
    expect(find.text('Elige por qué no firma.'), findsOneWidget);

    await tester.tap(find.text('No quiso firmar'));
    await tester.enterText(
      field('Nota (opcional)'),
      'Lo revisa con su abogado',
    );
    await save(tester, 'Guardar sin firma');

    expect(find.text('Sin firma: No quiso firmar'), findsOneWidget);
    expect(find.text('Enviar'), findsOneWidget);
    final signoff = (await h.snapshot(tester)).signoff!;
    expect(signoff.unsignedReason, 'refused');
    expect(signoff.unsignedNotes, 'Lo revisa con su abogado');

    await h.unmount(tester);
  });

  testWidgets('the signer photo, only with permission', (tester) async {
    await finished(tester);
    // La foto que "deja la cámara": un PNG real de 1×1.
    final dir = await h.real(
      tester,
      () => Directory.systemTemp.createTemp('signer_photo'),
    );
    addTearDown(() => dir.delete(recursive: true));
    final photo = File('${dir.path}/front.png');
    await h.real(
      tester,
      () => photo.writeAsBytes(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQ'
          'DwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
        ),
      ),
    );
    await h.pumpScreen(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => InspectionSignoffScreen(
                  reportId: h.reportId,
                  pickPhoto: () async => photo.path,
                ),
              ),
            ),
            child: const Text('Abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    await fillSigner(tester);
    await acceptConsent(tester);
    await drawSignature(tester);
    expect(find.text('Tomar foto'), findsNothing);

    await tester.ensureVisible(
      find.text('El firmante autoriza que se le tome una foto'),
    );
    await tester.tap(find.text('El firmante autoriza que se le tome una foto'));
    await tester.pump();
    await save(tester, 'Guardar firma');
    expect(
      find.text('Toma la foto o quita la autorización de la foto.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Tomar foto'));
    await h.tapAndSettle(tester, find.text('Tomar foto'));
    expect(find.text('Tomar otra'), findsOneWidget);
    await save(tester, 'Guardar firma');

    expect(find.byType(InspectionSignoffScreen), findsNothing);
    expect(h.media.signerPhotos, [photo.path]);
    expect(h.media.discardedTemps, [photo.path]);
    final files = (await h.snapshot(tester)).signoffFiles;
    expect([for (final f in files) f.role], ['signature', 'photo']);

    await h.unmount(tester);
  });

  testWidgets('without the consent text it says how to get it', (tester) async {
    h.consents
      ..saved = null
      ..server = null;
    await openFromEditor(tester);

    expect(
      find.textContaining('No hay texto de autorización en el teléfono'),
      findsOneWidget,
    );
    final before = h.consents.refreshes;
    await h.tapAndSettle(tester, find.text('Reintentar'));
    expect(h.consents.refreshes, before + 1);

    await fillSigner(tester);
    await save(tester, 'Guardar firma');
    expect(
      find.text('Falta el texto de la autorización: conéctate a internet.'),
      findsOneWidget,
    );

    await h.unmount(tester);
  });

  testWidgets('changing a signature starts from its data', (tester) async {
    await finished(tester);
    await h.real(tester, () => signOff(h.dao, h.reportId, signed: true));
    await h.pumpScreen(tester, InspectionEditorScreen(reportId: h.reportId));

    await h.tapAndSettle(tester, find.text('Cambiar firma'));
    expect(
      tester.widget<TextField>(field('Nombre completo')).controller!.text,
      'Ana María Pérez',
    );
    expect(
      tester.widget<TextField>(field('Teléfono')).controller!.text,
      '+573001234567',
    );
    // La firma se toma de nuevo.
    expect(find.text('Firmar'), findsOneWidget);

    await h.unmount(tester);
  });

  testWidgets('reopening a signed report asks first and drops the signature', (
    tester,
  ) async {
    await finished(tester);
    await h.real(tester, () => signOff(h.dao, h.reportId, signed: true));
    await h.pumpScreen(tester, InspectionEditorScreen(reportId: h.reportId));

    await tester.tap(find.text('Reabrir'));
    await tester.pumpAndSettle();
    expect(find.text('Reabrir inventario'), findsOneWidget);
    await h.tapAndSettle(tester, find.widgetWithText(FilledButton, 'Reabrir'));

    final snapshot = await h.snapshot(tester);
    expect(snapshot.isDraft, isTrue);
    expect(snapshot.signoff, isNull);
    expect(h.media.deletedFiles, [
      'inspections/${h.reportId}/signoff/sig-${h.reportId}.jpg',
    ]);

    await h.unmount(tester);
  });
}
