import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/data/local/daos/inspection_dao.dart';
import 'package:inmobarco_app/domain/models/inspection_property.dart';
import 'package:inmobarco_app/ui/providers/inspection_provider.dart';
import 'package:inmobarco_app/ui/screens/inspection_editor_screen.dart';
import 'package:inmobarco_app/ui/screens/inspection_photo_screen.dart';
import 'package:provider/provider.dart';

import '../../helpers/fake_inspection_media.dart';

void main() {
  late AppDatabase db;
  late InspectionDao dao;
  late InspectionProvider provider;
  late String reportId;
  var mediaSeq = 0;

  setUpAll(() => initializeDateFormatting('es_ES'));

  setUp(() {
    // Cerrar los streams de Drift al instante evita timers pendientes al
    // terminar cada prueba.
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    dao = db.inspectionDao;
    provider = InspectionProvider(dao: dao, media: FakeInspectionMedia());
    mediaSeq = 0;
  });

  tearDown(() => db.close());

  /// Las consultas de Drift corren fuera del reloj falso de la prueba.
  Future<T> real<T>(WidgetTester tester, Future<T> Function() body) async =>
      (await tester.runAsync(body)) as T;

  Future<void> createReport(WidgetTester tester) async {
    reportId = await real(
      tester,
      () => provider.createReport(
        advisorId: 7,
        reportType: InspectionReportType.moveIn,
        property: const InspectionPropertySelection(label: 'Cra 43A #1-50'),
      ),
    );
  }

  Future<String> addPhoto(WidgetTester tester, String areaId) =>
      real(tester, () async {
        final id = 'm${++mediaSeq}';
        await dao.insertPhoto(
          NewInspectionPhoto(
            id: id,
            reportId: reportId,
            areaId: areaId,
            localPath: 'inspections/$reportId/$id.jpg',
            width: 2048,
            height: 1536,
            sizeBytes: 500000,
            sha256: 'a' * 64,
            capturedAt: DateTime.utc(2026, 12, 9, 14),
            tzOffsetMinutes: -300,
          ),
        );
        return id;
      });

  Future<InspectionArea> area(WidgetTester tester, String type, [int n = 1]) =>
      real(
        tester,
        () async => (await dao.getAreas(
          reportId,
        )).singleWhere((a) => a.areaType == type && a.instanceNumber == n),
      );

  /// Deja que lleguen los streams de Drift y se redibuje la pantalla.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future.delayed(Duration.zero));
      await tester.pump();
    }
  }

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    // Alto de sobra: con General son cuatro secciones en la lista.
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(home: screen),
      ),
    );
    await settle(tester);
  }

  Future<void> pumpEditor(WidgetTester tester) =>
      pumpScreen(tester, InspectionEditorScreen(reportId: reportId));

  /// Desmonta la pantalla para que cancele sus streams antes de cerrar la
  /// base.
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  }

  testWidgets('a new inventory shows the four required sections', (
    tester,
  ) async {
    await createReport(tester);
    await pumpEditor(tester);

    expect(find.text('General'), findsOneWidget);
    expect(find.text('Cocina'), findsOneWidget);
    expect(find.text('Baño'), findsOneWidget);
    expect(find.text('Sala'), findsOneWidget);
    expect(find.text('Falta foto'), findsNWidgets(4));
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

    await unmount(tester);
  });

  testWidgets('a section with a photo stops showing "Falta foto"', (
    tester,
  ) async {
    await createReport(tester);
    await addPhoto(tester, (await area(tester, 'cocina')).id);
    await pumpEditor(tester);

    expect(find.text('Falta foto'), findsNWidgets(3));
    expect(find.text('1 foto'), findsOneWidget);
    expect(find.text('cocina_1'), findsOneWidget);
    expect(
      find.text('1 / ${InspectionConstants.maxPhotosPerReport} fotos · 489 KB'),
      findsOneWidget,
    );

    await unmount(tester);
  });

  testWidgets('adds and deletes an optional section', (tester) async {
    await createReport(tester);
    await pumpEditor(tester);

    await tester.scrollUntilVisible(
      find.text('Agregar sección'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Agregar sección'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Habitación'));
    await settle(tester);
    await tester.pumpAndSettle();

    expect(find.text('Habitación'), findsOneWidget);
    final areas = await real(tester, () => dao.getAreas(reportId));
    expect(areas.last.areaType, 'habitacion');

    // Su menú sí permite eliminarla.
    await tester.ensureVisible(find.text('Habitación'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Opciones de la sección').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar sección'));
    await tester.pumpAndSettle();
    expect(find.text('La sección no tiene fotos.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await settle(tester);
    await tester.pumpAndSettle();

    expect(find.text('Habitación'), findsNothing);
    expect(await real(tester, () => dao.getAreas(reportId)), hasLength(4));

    await unmount(tester);
  });

  testWidgets('renames a section', (tester) async {
    await createReport(tester);
    await pumpEditor(tester);

    await tester.tap(find.byTooltip('Opciones de la sección').at(3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cambiar nombre'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Sala comedor');
    await tester.tap(find.text('Guardar'));
    await settle(tester);
    await tester.pumpAndSettle();

    expect(find.text('Sala comedor'), findsOneWidget);
    expect((await area(tester, 'sala')).displayName, 'Sala comedor');

    await unmount(tester);
  });

  testWidgets('finishing lists what is missing', (tester) async {
    await createReport(tester);
    await addPhoto(tester, (await area(tester, 'cocina')).id);
    await pumpEditor(tester);

    await tester.tap(find.text('Finalizar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Finalizar').last);
    await settle(tester);
    await tester.pump();

    expect(find.textContaining('Falta para finalizar:'), findsOneWidget);
    expect(
      find.textContaining('Cocina: faltan 2 tomas guiadas'),
      findsOneWidget,
    );
    final report = await real(tester, () => dao.getReport(reportId));
    expect(report!.status, InspectionStatus.draft);

    await unmount(tester);
  });

  testWidgets('section notes are saved automatically', (tester) async {
    await createReport(tester);
    await pumpEditor(tester);

    await tester.enterText(
      find.widgetWithText(TextField, 'Notas de Cocina'),
      'Hornilla dañada',
    );
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);

    expect((await area(tester, 'cocina')).notes, 'Hornilla dañada');

    await unmount(tester);
  });

  testWidgets('pending section notes are saved when leaving', (tester) async {
    await createReport(tester);
    await pumpEditor(tester);

    await tester.enterText(
      find.widgetWithText(TextField, 'Notas de Baño'),
      'Sin ducha',
    );
    // Sale antes de la pausa del guardado automático.
    await unmount(tester);

    expect((await area(tester, 'bano')).notes, 'Sin ducha');
  });

  testWidgets('a draft without General gets it when opened', (tester) async {
    reportId = 'old';
    await real(tester, () async {
      final t = DateTime.utc(2026, 12, 1);
      await db
          .into(db.inspectionReports)
          .insert(
            InspectionReportsCompanion.insert(
              id: reportId,
              propertyLabel: 'Apto viejo',
              advisorId: 7,
              checklistVersion: const Value(0),
              createdAt: t,
              updatedAt: t,
            ),
          );
      await db
          .into(db.inspectionAreas)
          .insert(
            InspectionAreasCompanion.insert(
              id: 'cocina',
              reportId: reportId,
              areaType: 'cocina',
              displayName: 'Cocina',
              position: 1,
              isRequired: const Value(true),
              createdAt: t,
              updatedAt: t,
            ),
          );
    });
    await addPhoto(tester, 'cocina');
    await pumpEditor(tester);

    expect(find.text('General'), findsOneWidget);
    expect(find.text('cocina_1'), findsOneWidget);
    final snapshot = await real(tester, () => dao.getSnapshot(reportId));
    expect(snapshot!.report.checklistVersion, 1);
    expect(snapshot.items, hasLength(12));
    expect(snapshot.meters, hasLength(3));

    await unmount(tester);
  });

  testWidgets('the photo detail no longer offers moving it', (tester) async {
    await createReport(tester);
    final mediaId = await addPhoto(tester, (await area(tester, 'cocina')).id);
    await pumpScreen(
      tester,
      InspectionPhotoScreen(reportId: reportId, mediaId: mediaId),
    );

    expect(find.text('cocina_1'), findsOneWidget); // Título.
    expect(find.byTooltip('Mover a otra sección'), findsNothing);
    expect(find.byTooltip('Eliminar foto'), findsOneWidget);

    await unmount(tester);
  });
}
