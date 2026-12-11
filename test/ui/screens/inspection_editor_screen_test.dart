import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:inmobarco_app/core/constants/inspection_checklist.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/ui/screens/inspection_area_screen.dart';
import 'package:inmobarco_app/ui/screens/inspection_editor_screen.dart';
import 'package:inmobarco_app/ui/screens/inspection_photo_screen.dart';

import '../../helpers/inspection_fill.dart';
import '../../helpers/inspection_widget_harness.dart';

void main() {
  late InspectionWidgetHarness h;

  setUpAll(() => initializeDateFormatting('es_ES'));
  setUp(() => h = InspectionWidgetHarness());
  tearDown(() => h.close());

  Future<void> pumpEditor(WidgetTester tester) =>
      h.pumpScreen(tester, InspectionEditorScreen(reportId: h.reportId));

  testWidgets('a new inventory shows its header, progress and sections', (
    tester,
  ) async {
    await h.createReport(tester);
    await pumpEditor(tester);

    expect(find.text('Entrega al arrendatario'), findsOneWidget);
    expect(find.text('Cra 43A #1-50'), findsOneWidget);
    for (final name in ['General', 'Cocina', 'Baño', 'Sala']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(
      find.text('0 de 30 elementos revisados · 0 de 4 secciones completas'),
      findsOneWidget,
    );
    expect(find.text('0 de 2 revisados'), findsOneWidget); // General.
    expect(find.text('0 de 10 revisados'), findsOneWidget); // Cocina.
    expect(find.text('Tomas 0/2'), findsNWidgets(3));
    expect(
      find.text('0 / ${InspectionConstants.maxPhotosPerReport} fotos · 0 KB'),
      findsOneWidget,
    );

    // Las obligatorias no ofrecen "Eliminar sección".
    await tester.tap(find.byTooltip('Opciones de la sección').first);
    await tester.pumpAndSettle();
    expect(find.text('Cambiar nombre'), findsOneWidget);
    expect(find.text('Eliminar sección'), findsNothing);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    await h.unmount(tester);
  });

  testWidgets('section cards show progress, shots and defects', (tester) async {
    await h.createReport(tester);
    final cocina = await h.area(tester, 'cocina');
    final meson = await h.item(tester, 'cocina', 'meson');
    await h.real(tester, () async {
      await h.dao.markAllGood(cocina.id);
      await h.dao.setItemCondition(meson.id, InspectionCondition.poor);
    });
    await h.addPhoto(
      tester,
      areaId: cocina.id,
      shotSlot: InspectionShotSlot.panoDoor,
    );
    await pumpEditor(tester);

    expect(find.text('10 de 10 revisados'), findsOneWidget);
    expect(find.text('Tomas 1/2'), findsOneWidget);
    expect(find.text('1 con daño'), findsOneWidget);
    expect(find.text('1 foto'), findsOneWidget);

    await h.unmount(tester);
  });

  testWidgets('tapping a section opens it', (tester) async {
    await h.createReport(tester);
    await pumpEditor(tester);

    await h.tapAndSettle(tester, find.text('Sala'));
    expect(find.byType(InspectionAreaScreen), findsOneWidget);
    expect(
      find.text('Muebles fijos (centro de TV, repisas, panel)'),
      findsOneWidget,
    );

    await h.unmount(tester);
  });

  testWidgets('adds and deletes an optional section', (tester) async {
    await h.createReport(tester);
    await pumpEditor(tester);

    await h.tapAndSettle(tester, find.text('Agregar sección'));
    await h.tapAndSettle(tester, find.text('Habitación'));

    expect(find.text('Habitación'), findsOneWidget);
    // Sala y la habitación nueva tienen 7 elementos cada una.
    expect(find.text('0 de 7 revisados'), findsNWidgets(2));
    final areas = await h.real(tester, () => h.dao.getAreas(h.reportId));
    expect(areas.last.areaType, 'habitacion');

    // Su menú sí permite eliminarla.
    await tester.tap(find.byTooltip('Opciones de la sección').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar sección'));
    await tester.pumpAndSettle();
    expect(
      find.text('Se borrará la sección con su checklist. No tiene fotos.'),
      findsOneWidget,
    );
    await h.tapAndSettle(tester, find.widgetWithText(FilledButton, 'Eliminar'));

    expect(find.text('Habitación'), findsNothing);
    expect(
      await h.real(tester, () => h.dao.getAreas(h.reportId)),
      hasLength(4),
    );

    await h.unmount(tester);
  });

  testWidgets('renames a section', (tester) async {
    await h.createReport(tester);
    await pumpEditor(tester);

    await tester.tap(find.byTooltip('Opciones de la sección').at(3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cambiar nombre'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Sala comedor');
    await h.tapAndSettle(tester, find.text('Guardar'));

    expect(find.text('Sala comedor'), findsOneWidget);
    expect((await h.area(tester, 'sala')).displayName, 'Sala comedor');

    await h.unmount(tester);
  });

  testWidgets('changes the report type and saves the contract number', (
    tester,
  ) async {
    await h.createReport(tester);
    await pumpEditor(tester);

    await tester.tap(find.widgetWithText(TextButton, 'Cambiar').last);
    await tester.pumpAndSettle();
    await h.tapAndSettle(tester, find.text('Recepción del inmueble'));
    expect(find.text('Recepción del inmueble'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Número de contrato (opcional)'),
      'ct-2026-15',
    );
    await tester.pump(const Duration(milliseconds: 600));
    await h.settle(tester);

    final report = (await h.snapshot(tester)).report;
    expect(report.reportType, 'move_out');
    expect(report.contractNumber, 'CT-2026-15');

    await h.unmount(tester);
  });

  testWidgets('finishing lists what is missing and goes there', (tester) async {
    await h.createReport(tester);
    await pumpEditor(tester);

    await tester.tap(find.text('Finalizar'));
    await h.settle(tester);
    await tester.pumpAndSettle();

    expect(find.text('Falta para finalizar'), findsOneWidget);
    expect(
      find.textContaining('General: 2 elementos sin revisar'),
      findsOneWidget,
    );
    expect(
      find.text('Cocina: faltan 2 tomas guiadas, 10 elementos sin revisar.'),
      findsOneWidget,
    );
    await h.tapAndSettle(tester, find.text('Ir a General'));

    expect(find.byType(InspectionAreaScreen), findsOneWidget);
    expect(find.text('Llaves y accesos'), findsOneWidget);
    final report = (await h.snapshot(tester)).report;
    expect(report.status, InspectionStatus.draft);

    await h.unmount(tester);
  });

  testWidgets('a complete inventory is finished after confirming', (
    tester,
  ) async {
    await h.createReport(tester);
    await h.real(tester, () => fillChecklist(h.dao, h.reportId));
    await pumpEditor(tester);

    expect(
      find.text('30 de 30 elementos revisados · 4 de 4 secciones completas'),
      findsOneWidget,
    );
    await tester.tap(find.text('Finalizar'));
    await h.settle(tester);
    await tester.pumpAndSettle();
    expect(find.text('Finalizar inventario'), findsOneWidget);
    await h.tapAndSettle(
      tester,
      find.widgetWithText(FilledButton, 'Finalizar').last,
    );

    expect(find.text('Reabrir para editar'), findsOneWidget);
    expect(find.textContaining('Solo lectura.'), findsOneWidget);
    final report = (await h.snapshot(tester)).report;
    expect(report.status, InspectionStatus.completed);

    await h.unmount(tester);
  });

  testWidgets('pending header fields are saved when leaving', (tester) async {
    await h.createReport(tester);
    await pumpEditor(tester);

    await tester.enterText(
      find.widgetWithText(TextField, 'Notas generales'),
      'Inmueble amoblado',
    );
    // Sale antes de la pausa del guardado automático.
    await h.unmount(tester);

    final report = (await h.snapshot(tester)).report;
    expect(report.generalNotes, 'Inmueble amoblado');
  });

  testWidgets('a draft without General gets it when opened', (tester) async {
    h.reportId = 'old';
    await h.real(tester, () async {
      final t = DateTime.utc(2026, 12, 1);
      await h.db
          .into(h.db.inspectionReports)
          .insert(
            InspectionReportsCompanion.insert(
              id: h.reportId,
              propertyLabel: 'Apto viejo',
              advisorId: 7,
              checklistVersion: const Value(0),
              createdAt: t,
              updatedAt: t,
            ),
          );
      await h.db
          .into(h.db.inspectionAreas)
          .insert(
            InspectionAreasCompanion.insert(
              id: 'cocina',
              reportId: h.reportId,
              areaType: 'cocina',
              displayName: 'Cocina',
              position: 1,
              isRequired: const Value(true),
              createdAt: t,
              updatedAt: t,
            ),
          );
    });
    await h.addPhoto(tester, areaId: 'cocina');
    await pumpEditor(tester);

    expect(find.text('General'), findsOneWidget);
    expect(find.text('Cocina'), findsOneWidget);
    final snapshot = await h.snapshot(tester);
    expect(snapshot.report.checklistVersion, 1);
    expect(snapshot.items, hasLength(12));
    expect(snapshot.meters, hasLength(3));

    await h.unmount(tester);
  });

  group('photo detail', () {
    testWidgets('shows what the photo is linked to', (tester) async {
      await h.createReport(tester);
      final meson = await h.item(tester, 'cocina', 'meson');
      await h.real(
        tester,
        () => h.dao.setItemCondition(meson.id, InspectionCondition.poor),
      );
      final mediaId = await h.addPhoto(tester, itemId: meson.id);
      await h.pumpScreen(
        tester,
        InspectionPhotoScreen(reportId: h.reportId, mediaId: mediaId),
      );

      expect(find.text('cocina_1'), findsOneWidget); // Título.
      expect(find.text('Foto de: Mesón y cubierta (Malo)'), findsOneWidget);
      expect(find.byTooltip('Mover a otra sección'), findsNothing);

      // Es la única foto del elemento en Malo: el aviso lo dice.
      await tester.tap(find.byTooltip('Eliminar foto'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('tendrás que tomar otra antes de finalizar'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      await h.unmount(tester);
    });

    testWidgets('meter and guided shot photos', (tester) async {
      await h.createReport(tester);
      final meters = (await h.snapshot(tester)).meters;
      final meterPhoto = await h.addPhoto(tester, meterId: meters[1].id);
      await h.pumpScreen(
        tester,
        InspectionPhotoScreen(reportId: h.reportId, mediaId: meterPhoto),
      );
      expect(find.text('Contador de agua'), findsOneWidget);
      await h.unmount(tester);

      final sala = await h.area(tester, 'sala');
      final shot = await h.addPhoto(
        tester,
        areaId: sala.id,
        shotSlot: InspectionShotSlot.panoOpposite,
      );
      await h.pumpScreen(
        tester,
        InspectionPhotoScreen(reportId: h.reportId, mediaId: shot),
      );
      expect(find.text('Toma guiada: Panorámica opuesta'), findsOneWidget);
      await h.unmount(tester);
    });
  });
}
