import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/core/constants/inspection_signoff.dart';
import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/data/local/daos/inspection_consent_dao.dart';
import 'package:inmobarco_app/data/local/daos/inspection_dao.dart';
import 'package:inmobarco_app/domain/models/inspection_signer.dart';

import '../../helpers/inspection_fill.dart';

/// Firma del inventario (esquema v5).
void main() {
  late AppDatabase db;
  late InspectionDao dao;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 19, 15);
    dao = InspectionDao(
      db,
      clock: () => now = now.add(const Duration(seconds: 1)),
    );
  });

  tearDown(() => db.close());

  Future<String> completedReport() async {
    final id = await dao.createReport(
      advisorId: 7,
      reportType: InspectionReportType.moveIn,
      propertyLabel: 'Apto 302',
    );
    await fillChecklist(dao, id);
    await dao.completeReport(id);
    return id;
  }

  Matcher throwsInspection(InspectionError error) => throwsA(
    isA<InspectionException>().having((e) => e.error, 'error', error),
  );

  test('a signature is stored normalized, after the completion', () async {
    final id = await completedReport();
    await signOff(dao, id, signed: true, photo: true);

    final snapshot = (await dao.getSnapshot(id))!;
    expect(snapshot.isSignedOff, isTrue);
    final s = snapshot.signoff!;
    expect(s.fullName, 'Ana María Pérez');
    expect(s.documentType, 'CC');
    expect(s.documentNumber, '1037000111');
    expect(s.phone, '+573001234567');
    expect(s.capacity, 'tenant');
    expect(s.companyName, isNull);
    expect(s.consentVersion, 1);
    expect(s.tzOffsetMinutes, -300);
    expect(s.unsignedReason, isNull);
    expect(s.signedAt!.isBefore(snapshot.report.completedAt!), isFalse);

    expect(
      [for (final f in snapshot.signoffFiles) f.role],
      ['signature', 'photo'],
    );
    final signature = snapshot.signoffFile(
      InspectionSignoffFileRole.signature,
    )!;
    expect(signature.id, 'sig-$id');
    expect(signature.mime, 'image/jpeg');
    expect(signature.uploadStatus, InspectionUploadStatus.local);
  });

  test('an invalid signer is refused before writing', () async {
    final id = await completedReport();
    expect(
      () => dao.saveSignature(
        id,
        signer: const InspectionSignerInput(
          fullName: 'A',
          documentType: null,
          documentNumber: '',
          phone: '',
          capacity: null,
        ),
        signature: testSignoffFile(
          id,
          's',
          InspectionSignoffFileRole.signature,
        ),
        consentVersion: 1,
        tzOffsetMinutes: -300,
      ),
      throwsArgumentError,
    );
    expect(await dao.getSignoff(id), isNull);
  });

  test('signing again replaces the old one and returns its files', () async {
    final id = await completedReport();
    await signOff(dao, id, signed: true, photo: true);

    final old = await dao.saveUnsigned(
      id,
      reason: InspectionUnsignedReason.refused,
      notes: '  Lo revisa con su abogado ',
    );
    expect(old, [
      'inspections/$id/signoff/sig-$id.jpg',
      'inspections/$id/signoff/pic-$id.jpg',
    ]);
    final s = (await dao.getSignoff(id))!;
    expect(s.fullName, isNull);
    expect(s.unsignedReason, 'refused');
    expect(s.unsignedNotes, 'Lo revisa con su abogado');
    expect(await dao.getSignoffFiles(id), isEmpty);
  });

  test('only a completed report out of the queue can be signed', () async {
    final draft = await dao.createReport(
      advisorId: 7,
      reportType: InspectionReportType.moveIn,
      propertyLabel: 'Casa',
    );
    await expectLater(
      signOff(dao, draft),
      throwsInspection(InspectionError.notCompleted),
    );

    final id = await completedReport();
    await signOff(dao, id);
    await dao.queueForSend(id);
    await expectLater(
      signOff(dao, id, signed: true),
      throwsInspection(InspectionError.sendPending),
    );

    await dao.markSubmitted(id, DateTime.utc(2026, 12, 19, 16));
    await expectLater(
      signOff(dao, id),
      throwsInspection(InspectionError.alreadySynced),
    );
  });

  test('"Enviar" needs a signature or a reason', () async {
    final id = await completedReport();
    await expectLater(
      dao.queueForSend(id),
      throwsInspection(InspectionError.notSignedOff),
    );
    await signOff(dao, id);
    await dao.queueForSend(id);
    expect((await dao.getReport(id))!.syncStatus, InspectionSyncStatus.queued);
  });

  test('reopening drops the signature and returns its files', () async {
    final id = await completedReport();
    await signOff(dao, id, signed: true);

    expect(await dao.reopenReport(id), ['inspections/$id/signoff/sig-$id.jpg']);
    expect(await dao.getSignoff(id), isNull);
    expect(await dao.getSignoffFiles(id), isEmpty);
  });

  test('the send state covers the signature files', () async {
    final id = await completedReport();
    await signOff(dao, id, signed: true, photo: true);
    await dao.queueForSend(id);
    Future<Map<String, String>> status() async => {
      for (final f in await dao.getSignoffFiles(id)) f.id: f.uploadStatus,
    };

    await dao.markReceived(id, revision: 1, pendingMediaIds: ['sig-$id']);
    expect(await status(), {
      'sig-$id': InspectionUploadStatus.local,
      'pic-$id': InspectionUploadStatus.confirmed,
    });

    await dao.markMediaConfirmed(id, ['sig-$id']);
    expect((await status())['sig-$id'], InspectionUploadStatus.confirmed);

    await dao.markMediaPending(id, ['pic-$id']);
    expect((await status())['pic-$id'], InspectionUploadStatus.local);

    await dao.markSubmitted(id, DateTime.utc(2026, 12, 19, 16));
    expect(await status(), {
      'sig-$id': InspectionUploadStatus.confirmed,
      'pic-$id': InspectionUploadStatus.confirmed,
    });
  });

  test('the list knows which reports are signed off', () async {
    final unsigned = await completedReport();
    final signed = await completedReport();
    await signOff(dao, signed, signed: true);

    final summaries = {
      for (final s in await dao.watchReports(7).first) s.report.id: s,
    };
    expect(summaries[signed]!.isSignedOff, isTrue);
    expect(summaries[unsigned]!.isSignedOff, isFalse);
    // La fila de la firma no cambia el conteo de fotos.
    expect(summaries[signed]!.photoCount, summaries[unsigned]!.photoCount);
  });

  test('deleting the report deletes its signature', () async {
    final id = await completedReport();
    await signOff(dao, id, signed: true, photo: true);
    await dao.deleteReport(id);
    expect(await db.select(db.inspectionSignoffs).get(), isEmpty);
    expect(await db.select(db.inspectionSignoffFiles).get(), isEmpty);
  });

  test('a signoff row holds a signer or a reason, never both', () async {
    final id = await completedReport();
    final t = DateTime.utc(2026, 12, 19);
    for (final row in [
      InspectionSignoffsCompanion.insert(reportId: id, createdAt: t),
      InspectionSignoffsCompanion.insert(
        reportId: id,
        createdAt: t,
        fullName: const Value('Ana'),
        unsignedReason: const Value('absent'),
      ),
    ]) {
      await expectLater(
        db.into(db.inspectionSignoffs).insert(row),
        throwsA(isA<SqliteException>()),
      );
    }
  });

  group('consent text', () {
    test('keeps the latest one fetched', () async {
      final consents = InspectionConsentDao(
        db,
        clock: () => now = now.add(const Duration(seconds: 1)),
      );
      expect(await consents.current(), isNull);

      await consents.save(version: 1, title: 'V1', body: 'Uno.');
      await consents.save(
        version: 2,
        title: 'V2',
        body: 'Uno.\n\nDos.',
        publishedAt: DateTime.utc(2026, 12, 20),
      );
      expect((await consents.current())!.version, 2);
      expect((await consents.byVersion(1))!.title, 'V1');

      // La misma versión otra vez se actualiza, sin duplicarse.
      await consents.save(version: 2, title: 'V2b', body: 'Otro.');
      expect((await consents.current())!.title, 'V2b');
      expect(await db.select(db.inspectionConsents).get(), hasLength(2));
    });
  });
}
