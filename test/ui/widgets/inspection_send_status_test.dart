import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/data/services/inspection_sender.dart';
import 'package:inmobarco_app/ui/widgets/inspection_send_status.dart';

void main() {
  group('InspectionSendStage.of', () {
    late AppDatabase db;
    late InspectionReport draft;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      final id = await db.inspectionDao.createReport(
        advisorId: 7,
        reportType: InspectionReportType.moveIn,
        propertyLabel: 'Cra 43A #1-50',
      );
      draft = (await db.inspectionDao.getReport(id))!;
    });
    tearDown(() => db.close());

    InspectionSendStage stageOf(
      String syncStatus, {
      String? error,
      bool sending = false,
      bool signedOff = true,
    }) => InspectionSendStage.of(
      draft.copyWith(
        status: InspectionStatus.completed,
        syncStatus: syncStatus,
        syncError: Value(error),
      ),
      sending: sending,
      signedOff: signedOff,
    );

    test('follows the report from draft to delivered', () {
      expect(
        InspectionSendStage.of(draft, sending: false, signedOff: false),
        InspectionSendStage.draft,
      );
      expect(
        stageOf(InspectionSyncStatus.local, signedOff: false),
        InspectionSendStage.unsigned,
      );
      // Salió de la cola por falta de firma: sigue pidiendo firma.
      expect(
        stageOf(InspectionSyncStatus.local, error: 'x', signedOff: false),
        InspectionSendStage.unsigned,
      );
      expect(stageOf(InspectionSyncStatus.local), InspectionSendStage.ready);
      expect(
        stageOf(InspectionSyncStatus.local, error: 'x'),
        InspectionSendStage.failed,
      );
      expect(stageOf(InspectionSyncStatus.queued), InspectionSendStage.queued);
      expect(
        stageOf(InspectionSyncStatus.receiving, error: 'x'),
        InspectionSendStage.retrying,
      );
      expect(
        stageOf(InspectionSyncStatus.queued, error: 'x', sending: true),
        InspectionSendStage.sending,
      );
      expect(
        stageOf(InspectionSyncStatus.submitted),
        InspectionSendStage.delivered,
      );
      expect(
        stageOf(InspectionSyncStatus.withdrawn),
        InspectionSendStage.withdrawn,
      );
    });
  });

  group('InspectionSendProgressBar', () {
    Future<void> pump(WidgetTester tester, InspectionSendProgress? p) =>
        tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: InspectionSendProgressBar(progress: p)),
          ),
        );

    double? valueOf(WidgetTester tester) => tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value;

    testWidgets('counts the photos the server has', (tester) async {
      await pump(tester, const InspectionSendProgress(12, 40));
      expect(find.text('Enviando · 12 de 40 fotos'), findsOneWidget);
      expect(valueOf(tester), 0.3);
    });

    testWidgets('is indeterminate before the photos', (tester) async {
      await pump(tester, null);
      expect(find.text('Enviando datos…'), findsOneWidget);
      expect(valueOf(tester), isNull);
    });

    testWidgets('says Entregando… once every photo is in', (tester) async {
      await pump(tester, const InspectionSendProgress(40, 40));
      expect(find.text('Entregando…'), findsOneWidget);
      expect(valueOf(tester), 1);
    });
  });
}
