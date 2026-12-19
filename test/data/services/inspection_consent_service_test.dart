import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/data/local/daos/inspection_consent_dao.dart';
import 'package:inmobarco_app/data/services/inspection_api_service.dart';
import 'package:inmobarco_app/data/services/inspection_consent_service.dart';

import '../../helpers/fake_inspection_server.dart';

void main() {
  late AppDatabase db;
  late InspectionConsentDao dao;
  late FakeInspectionServer server;
  late ValueNotifier<int?> user;
  late StreamController<List<ConnectivityResult>> network;
  late InspectionConsentService service;
  var tokens = true;

  const route = 'GET /inspections/consent/current';
  int fetches() => server.log.where((l) => l == route).length;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = InspectionConsentDao(db);
    server = FakeInspectionServer();
    user = ValueNotifier(7);
    network = StreamController.broadcast();
    tokens = true;
    service = InspectionConsentService(
      dao,
      api: () async => InspectionApiService(
        Dio(BaseOptions(baseUrl: 'https://api.test'))
          ..httpClientAdapter = server,
      ),
      hasSession: () async => tokens,
      sessionChanges: user,
      isLoggedIn: () => user.value != null,
      connectivity: network.stream,
    );
  });

  tearDown(() async {
    service.stopListening();
    await network.close();
    await db.close();
  });

  test('it is fetched when the app starts with a session', () async {
    service.startListening();
    await pumpEventQueue();

    expect(fetches(), 1);
    final saved = await service.current();
    expect(saved!.version, 1);
    expect(saved.title, 'Autorización de tratamiento de datos');
  });

  test('without tokens it is not requested', () async {
    tokens = false;
    user.value = null;
    service.startListening();
    await pumpEventQueue();

    expect(fetches(), 0);
    expect(await service.current(), isNull);
  });

  test('logging in fetches it once', () async {
    tokens = false;
    user.value = null;
    service.startListening();
    await pumpEventQueue();

    tokens = true;
    user.value = 7;
    await pumpEventQueue();
    expect(fetches(), 1);

    // Otros avisos de la sesión con el mismo asesor no vuelven a pedirla.
    user.value = 8;
    await pumpEventQueue();
    expect(fetches(), 1);
    expect(await service.current(), isNotNull);
  });

  test('the network coming back fetches it only while missing', () async {
    server.offline = true;
    service.startListening();
    await pumpEventQueue();
    expect(fetches(), 0);
    expect(await service.current(), isNull);

    server.offline = false;
    network.add([ConnectivityResult.mobile]);
    await pumpEventQueue();
    expect(fetches(), 1);
    expect(await service.current(), isNotNull);

    network.add([ConnectivityResult.wifi]);
    await pumpEventQueue();
    expect(fetches(), 1);
  });

  test('overlapping refreshes make one request', () async {
    final results = await Future.wait([service.refresh(), service.refresh()]);

    expect(fetches(), 1);
    expect(results.map((c) => c!.version), [1, 1]);
  });
}
