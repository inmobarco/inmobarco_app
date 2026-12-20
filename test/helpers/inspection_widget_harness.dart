import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_checklist.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/data/local/daos/inspection_dao.dart';
import 'package:inmobarco_app/data/services/inspection_api_service.dart';
import 'package:inmobarco_app/data/services/inspection_consent_service.dart';
import 'package:inmobarco_app/data/services/inspection_pdf_service.dart';
import 'package:inmobarco_app/domain/models/inspection_property.dart';
import 'package:inmobarco_app/ui/providers/inspection_provider.dart';
import 'package:inmobarco_app/ui/providers/inspection_send_provider.dart';
import 'package:provider/provider.dart';

import 'fake_inspection_consent.dart';
import 'fake_inspection_media.dart';
import 'fake_inspection_sender.dart';
import 'fake_inspection_server.dart';
import 'inspection_fill.dart';

/// Base en memoria, provider y utilidades para probar las pantallas del
/// inventario.
class InspectionWidgetHarness {
  InspectionWidgetHarness() {
    // Cerrar los streams de Drift al instante evita timers pendientes al
    // terminar cada prueba.
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    dao = db.inspectionDao;
    media = FakeInspectionMedia();
    provider = InspectionProvider(dao: dao, media: media);
    sender = FakeInspectionSender(dao);
    // Sin startListening: solo envía con "Enviar".
    sendProvider = InspectionSendProvider(
      dao: dao,
      sender: sender,
      advisorId: () => 7,
      hasSession: () async => true,
    );
    pdfCache = Directory.systemTemp.createTempSync('inspection_pdf_ui');
    pdf = InspectionPdfService(
      api: () async => InspectionApiService(
        Dio(BaseOptions(baseUrl: 'https://api.test'))
          ..httpClientAdapter = server,
      ),
      download: Dio()..httpClientAdapter = server,
      cacheDirectory: () async => pdfCache,
      clock: () => now,
      pollInterval: Duration.zero,
      maxPolls: 3,
    );
  }

  /// La API (solo el PDF) y R2.
  final server = FakeInspectionServer();
  late final Directory pdfCache;
  late final InspectionPdfService pdf;

  /// "Ahora" para la vigencia del PDF: dos días después de [deliver].
  DateTime now = DateTime.utc(2026, 12, 12);

  late final AppDatabase db;
  late final InspectionDao dao;
  late final FakeInspectionMedia media;
  late final InspectionProvider provider;

  /// Con el texto de la autorización ya guardado y servidor disponible.
  final consents = FakeInspectionConsent(
    saved: FakeInspectionConsent.text(),
    server: FakeInspectionConsent.text(),
  );
  late final FakeInspectionSender sender;
  late final InspectionSendProvider sendProvider;
  late String reportId;
  var _mediaSeq = 0;

  Future<void> close() async {
    await db.close();
    try {
      if (pdfCache.existsSync()) pdfCache.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows: la descarga pudo dejar el archivo abierto un instante. Es
      // una carpeta temporal.
    }
  }

  /// Lo deja entregado el 10 de diciembre de 2026 (debe estar firmado).
  Future<void> deliver(WidgetTester tester) => real(tester, () async {
    await dao.queueForSend(reportId);
    await dao.markSubmitted(reportId, DateTime.utc(2026, 12, 10));
  });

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

  Future<String> addPhoto(
    WidgetTester tester, {
    String? areaId,
    String? itemId,
    InspectionShotSlot? shotSlot,
  }) => real(tester, () async {
    final id = 'w${++_mediaSeq}';
    await dao.insertPhoto(
      testPhoto(
        reportId,
        id,
        areaId: areaId,
        itemId: itemId,
        shotSlot: shotSlot,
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

  Future<InspectionSnapshot> snapshot(WidgetTester tester) =>
      real(tester, () async => (await dao.getSnapshot(reportId))!);

  Future<InspectionItem> item(
    WidgetTester tester,
    String areaType,
    String slug,
  ) async {
    final a = await area(tester, areaType);
    return (await snapshot(
      tester,
    )).itemsOf(a.id).singleWhere((i) => i.itemSlug == slug);
  }

  /// Deja que lleguen los streams de Drift y se redibuje la pantalla.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future.delayed(Duration.zero));
      await tester.pump();
    }
  }

  /// Toca y espera a que se guarde y se redibuje.
  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
    await tester.pumpAndSettle();
  }

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    // Alto de sobra: las listas de secciones y elementos son largas.
    tester.view.physicalSize = const Size(1080, 8000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider.value(value: sendProvider),
          Provider<InspectionConsentService>.value(value: consents),
          Provider<InspectionPdfService>.value(value: pdf),
        ],
        child: MaterialApp(home: screen),
      ),
    );
    await settle(tester);
  }

  /// Desmonta la pantalla para que cancele sus streams antes de cerrar la
  /// base.
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  }
}
