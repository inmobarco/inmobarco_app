import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/core/constants/inspection_checklist.dart';
import 'package:inmobarco_app/ui/screens/inspection_area_screen.dart';

import '../../helpers/inspection_fill.dart';
import '../../helpers/inspection_widget_harness.dart';

void main() {
  late InspectionWidgetHarness h;

  setUpAll(() => initializeDateFormatting('es_ES'));
  setUp(() => h = InspectionWidgetHarness());
  tearDown(() => h.close());

  Future<void> pumpArea(WidgetTester tester, String areaType) async {
    final area = await h.area(tester, areaType);
    await h.pumpScreen(
      tester,
      InspectionAreaScreen(reportId: h.reportId, areaId: area.id),
    );
  }

  Finder conditionButton(String itemName, InspectionCondition condition) =>
      find.bySemanticsLabel('$itemName: ${condition.label}');

  Future<String?> conditionOf(
    WidgetTester tester,
    String areaType,
    String slug,
  ) async => (await h.item(tester, areaType, slug)).condition;

  group('checklist', () {
    testWidgets('a tap marks a condition and a second tap clears it', (
      tester,
    ) async {
      await h.createReport(tester);
      await pumpArea(tester, 'sala');

      expect(find.text('0 de 7 revisados · tomas 0 de 2'), findsOneWidget);
      await h.tapAndSettle(
        tester,
        conditionButton('Pisos y zócalos', InspectionCondition.good),
      );
      expect(await conditionOf(tester, 'sala', 'pisos'), 'good');
      expect(find.text('1 de 7 revisados · tomas 0 de 2'), findsOneWidget);

      await h.tapAndSettle(
        tester,
        conditionButton('Pisos y zócalos', InspectionCondition.good),
      );
      expect(await conditionOf(tester, 'sala', 'pisos'), isNull);

      await h.unmount(tester);
    });

    testWidgets('Regular asks for a note and a photo of the item', (
      tester,
    ) async {
      await h.createReport(tester);
      await pumpArea(tester, 'sala');

      expect(find.text('Foto del elemento'), findsNothing);
      await h.tapAndSettle(
        tester,
        conditionButton('Paredes y pintura', InspectionCondition.fair),
      );
      expect(find.text('Foto del elemento'), findsOneWidget);
      expect(find.text('Mínimo 5 caracteres'), findsOneWidget);
      expect(find.textContaining('1 daño sin nota'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Nota de Paredes y pintura'),
        'Humedad junto a la ventana',
      );
      await tester.pump(const Duration(milliseconds: 600));
      await h.settle(tester);
      final paredes = await h.item(tester, 'sala', 'paredes');
      expect(paredes.notes, 'Humedad junto a la ventana');
      expect(find.text('Mínimo 5 caracteres'), findsNothing);
      expect(find.textContaining('1 daño sin nota'), findsNothing);
      expect(find.textContaining('1 daño sin foto'), findsOneWidget);

      // Con la foto ligada, el elemento queda completo.
      await h.addPhoto(tester, itemId: paredes.id);
      await h.settle(tester);
      await tester.pumpAndSettle();
      expect(find.textContaining('daño sin foto'), findsNothing);
      expect(find.text('sala_1'), findsOneWidget);

      await h.unmount(tester);
    });

    testWidgets('"Todo en buen estado" keeps the marked items', (tester) async {
      await h.createReport(tester);
      await pumpArea(tester, 'sala');

      await h.tapAndSettle(
        tester,
        conditionButton('Techo y cielo falso', InspectionCondition.poor),
      );
      await h.tapAndSettle(
        tester,
        conditionButton(
          'Ventanas, vidrios y persianas',
          InspectionCondition.na,
        ),
      );
      await h.tapAndSettle(tester, find.text('Todo en buen estado'));

      expect(find.text('5 elementos marcados en buen estado'), findsOneWidget);
      expect(await conditionOf(tester, 'sala', 'techo'), 'poor');
      expect(await conditionOf(tester, 'sala', 'ventanas'), 'na');
      expect(await conditionOf(tester, 'sala', 'pisos'), 'good');
      // Ya no queda nada sin revisar.
      final button = tester.widget<OutlinedButton>(
        find.ancestor(
          of: find.text('Todo en buen estado'),
          matching: find.byWidgetPredicate((w) => w is OutlinedButton),
        ),
      );
      expect(button.onPressed, isNull);

      await h.unmount(tester);
    });

    testWidgets('section notes are saved automatically', (tester) async {
      await h.createReport(tester);
      await pumpArea(tester, 'cocina');

      await tester.enterText(
        find.widgetWithText(TextField, 'Notas de Cocina'),
        'Hornilla dañada',
      );
      await tester.pump(const Duration(milliseconds: 600));
      await h.settle(tester);
      expect((await h.area(tester, 'cocina')).notes, 'Hornilla dañada');

      await h.unmount(tester);
    });

    testWidgets('pending notes are saved when leaving', (tester) async {
      await h.createReport(tester);
      await pumpArea(tester, 'bano');

      await tester.enterText(
        find.widgetWithText(TextField, 'Notas de Baño'),
        'Sin cortina',
      );
      await h.unmount(tester);
      expect((await h.area(tester, 'bano')).notes, 'Sin cortina');
    });
  });

  group('guided shots', () {
    testWidgets('empty slots show their instruction; taken ones the photo', (
      tester,
    ) async {
      await h.createReport(tester);
      final cocina = await h.area(tester, 'cocina');
      await h.addPhoto(
        tester,
        areaId: cocina.id,
        shotSlot: InspectionShotSlot.panoOpposite,
      );
      await h.addPhoto(tester, areaId: cocina.id); // Libre.
      await pumpArea(tester, 'cocina');

      expect(find.text('Tomas guiadas'), findsOneWidget);
      expect(
        find.text(InspectionShotSlot.panoDoor.instruction),
        findsOneWidget,
      );
      expect(
        find.text(InspectionShotSlot.panoOpposite.instruction),
        findsNothing,
      );
      expect(find.text('cocina_1'), findsOneWidget); // La toma.
      expect(find.text('cocina_2'), findsOneWidget); // En "Otras fotos".
      expect(find.text('0 de 10 revisados · tomas 1 de 2'), findsOneWidget);

      await h.unmount(tester);
    });

    testWidgets('útil asks for one shot; General for none', (tester) async {
      await h.createReport(tester);
      await h.real(
        tester,
        () =>
            h.provider.addArea(h.reportId, InspectionAreaCatalog.find('util')!),
      );
      await pumpArea(tester, 'util');
      expect(
        find.text(InspectionShotSlot.panoDoor.instruction),
        findsOneWidget,
      );
      expect(find.text('Panorámica opuesta'), findsNothing);
      await h.unmount(tester);

      await pumpArea(tester, 'general');
      expect(find.text('Tomas guiadas'), findsNothing);
      await h.unmount(tester);
    });
  });

  group('General', () {
    testWidgets('access counters start empty; minus records 0', (tester) async {
      await h.createReport(tester);
      await pumpArea(tester, 'general');

      expect(find.text('Llaves y accesos'), findsOneWidget);
      expect(find.text('—'), findsNWidgets(3));
      await h.tapAndSettle(tester, find.byTooltip('Menos Llaves'));
      await h.tapAndSettle(tester, find.byTooltip('Más Controles remotos'));
      await h.tapAndSettle(tester, find.byTooltip('Más Controles remotos'));

      final report = (await h.snapshot(tester)).report;
      expect(report.keysCount, 0);
      expect(report.remotesCount, 2);
      expect(report.cardsCount, isNull);
      expect(find.text('—'), findsOneWidget);

      await h.unmount(tester);
    });

    testWidgets('meter readings are validated before saving', (tester) async {
      await h.createReport(tester);
      await pumpArea(tester, 'general');

      final readings = find.widgetWithText(TextField, 'Lectura');
      expect(readings, findsNWidgets(3));
      await tester.enterText(readings.first, '12345,5');
      await tester.pump(const Duration(milliseconds: 600));
      await h.settle(tester);
      expect((await h.snapshot(tester)).meters.first.reading, 12345.5);

      await tester.enterText(readings.at(1), '1,23456');
      await tester.pump();
      expect(find.text('Hasta 9 enteros y 3 decimales'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 600));
      await h.settle(tester);
      expect((await h.snapshot(tester)).meters[1].reading, isNull);

      await h.unmount(tester);
    });

    testWidgets('gas can be marked "No tiene"', (tester) async {
      await h.createReport(tester);
      await pumpArea(tester, 'general');

      expect(find.textContaining('de gas'), findsOneWidget);
      await h.tapAndSettle(tester, find.byType(Switch));

      expect((await h.snapshot(tester)).meters[2].notPresent, isTrue);
      expect(find.text('El inmueble no tiene este servicio.'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Lectura'), findsNWidgets(2));
      expect(find.textContaining('de gas'), findsNothing);

      await h.unmount(tester);
    });

    testWidgets('a filled General is complete', (tester) async {
      await h.createReport(tester);
      await h.real(tester, () => fillChecklist(h.dao, h.reportId));
      await pumpArea(tester, 'general');

      expect(find.text('Sección completa'), findsOneWidget);
      expect(find.text('foto_1'), findsOneWidget);
      expect(find.text('1234.5'), findsNWidgets(2));

      await h.unmount(tester);
    });
  });

  testWidgets('a completed inventory is read-only', (tester) async {
    await h.createReport(tester);
    await h.real(tester, () async {
      await fillChecklist(h.dao, h.reportId);
      await h.dao.completeReport(h.reportId);
    });
    await pumpArea(tester, 'sala');

    expect(find.text('Todo en buen estado'), findsNothing);
    expect(find.text('Tomar fotos'), findsNothing);
    await tester.tap(
      conditionButton('Pisos y zócalos', InspectionCondition.poor),
    );
    await h.settle(tester);
    expect(await conditionOf(tester, 'sala', 'pisos'), 'good');

    await h.unmount(tester);
  });
}
