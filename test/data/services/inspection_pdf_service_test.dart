import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/data/services/inspection_api_service.dart';
import 'package:inmobarco_app/data/services/inspection_pdf_service.dart';
import 'package:inmobarco_app/domain/models/inspection_property.dart';
import 'package:inmobarco_app/ui/providers/inspection_provider.dart';

import '../../helpers/fake_inspection_media.dart';
import '../../helpers/fake_inspection_server.dart';

void main() {
  late Directory cache;
  late FakeInspectionServer server;
  late DateTime now;
  late InspectionPdfService service;

  setUp(() async {
    cache = await Directory.systemTemp.createTemp('inspection_pdf');
    server = FakeInspectionServer();
    now = DateTime.utc(2026, 12, 12);
    service = InspectionPdfService(
      api: () async => InspectionApiService(
        Dio(BaseOptions(baseUrl: 'https://api.test'))
          ..httpClientAdapter = server,
      ),
      download: Dio()..httpClientAdapter = server,
      cacheDirectory: () async => cache,
      clock: () => now,
      pollInterval: Duration.zero,
      maxPolls: 4,
    );
  });

  tearDown(() async {
    if (await cache.exists()) await cache.delete(recursive: true);
  });

  test('available for 10 days after the delivery', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final provider = InspectionProvider(
      dao: db.inspectionDao,
      media: FakeInspectionMedia(),
    );
    addTearDown(provider.dispose);
    final id = await provider.createReport(
      advisorId: 7,
      reportType: InspectionReportType.moveIn,
      property: const InspectionPropertySelection(label: 'Apto 101'),
    );
    final draft = (await db.inspectionDao.getReport(id))!;
    expect(InspectionPdfService.availableUntil(draft), isNull);
    expect(service.isAvailable(draft), isFalse);
    expect(service.isExpired(draft), isFalse);

    final delivered = draft.copyWith(
      syncStatus: InspectionSyncStatus.submitted,
      syncedAt: Value(DateTime.utc(2026, 12, 10, 15)),
    );
    expect(
      InspectionPdfService.availableUntil(delivered),
      DateTime.utc(2026, 12, 20, 15),
    );
    expect(service.isAvailable(delivered), isTrue);

    now = DateTime.utc(2026, 12, 20, 15);
    expect(service.isAvailable(delivered), isFalse);
    expect(service.isExpired(delivered), isTrue);
  });

  test('it asks again while the PDF is being generated', () async {
    server.pdf['r1'] = ['pending', 'generating', 'ready'];

    final info = await service.waitUntilDone('r1');

    expect(info.status, InspectionPdfStatus.ready);
    expect(server.log, List.filled(3, 'GET /inspections/r1/pdf'));
  });

  test('it gives up after maxPolls, or when cancelled', () async {
    server.pdf['r1'] = ['generating'];
    var info = await service.waitUntilDone('r1');
    expect(info.status, InspectionPdfStatus.generating);
    expect(server.log, hasLength(4));

    server.log.clear();
    info = await service.waitUntilDone('r1', isCancelled: () => true);
    expect(server.log, hasLength(1));
  });

  test('a failed PDF is not asked for again', () async {
    server.pdf['r1'] = ['failed', 'ready'];
    final info = await service.waitUntilDone('r1');
    expect(info.status, InspectionPdfStatus.failed);
    expect(server.log, hasLength(1));
  });

  test('the download goes to R2 without the token and replaces the last '
      'one', () async {
    server.pdf['r1'] = ['ready'];
    server.pdf['r2'] = ['ready'];
    final old = File('${cache.path}/inspection_pdf/old.pdf');
    await old.create(recursive: true);

    final file = await service.download(await service.fetch('r1'));

    expect(file.path, endsWith('INM-2045_inventario.pdf'));
    expect(await file.readAsString(), FakeInspectionServer.pdfBytes);
    expect(await old.exists(), isFalse);
    expect(server.log.last, 'PDF r1');
    expect(
      server.r2Headers.single.keys.map((k) => k.toLowerCase()),
      isNot(contains('authorization')),
    );

    await service.clearDownloads();
    expect(await file.exists(), isFalse);
  });

  test('a PDF that is not ready is not downloaded', () async {
    server.pdf['r1'] = ['generating'];
    await expectLater(
      service.download(await service.fetch('r1')),
      throwsStateError,
    );
  });

  test('without network the download fails as network', () async {
    server.pdf['r1'] = ['ready'];
    final info = await service.fetch('r1');
    server.offline = true;
    await expectLater(
      service.download(info),
      throwsA(
        isA<InspectionPdfDownloadException>().having(
          (e) => e.error,
          'error',
          InspectionPdfDownloadError.network,
        ),
      ),
    );
    expect(Directory('${cache.path}/inspection_pdf').listSync(), isEmpty);
  });

  test('errors of the endpoint', () async {
    await expectLater(
      service.fetch('r1'),
      throwsA(
        isA<InspectionApiException>().having(
          (e) => e.error,
          'error',
          InspectionApiError.notSubmitted,
        ),
      ),
    );
    server.forced['GET /inspections/r1/pdf'] = () => FakeInspectionServer.json(
      403,
      {'detail': 'Solo la oficina puede descargar este PDF'},
    );
    await expectLater(
      service.fetch('r1'),
      throwsA(
        isA<InspectionApiException>().having(
          (e) => e.error,
          'error',
          InspectionApiError.officeOnly,
        ),
      ),
    );
  });
}
