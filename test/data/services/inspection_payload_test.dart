import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_checklist.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/core/constants/inspection_signoff.dart';
import 'package:inmobarco_app/data/local/app_database.dart';
import 'package:inmobarco_app/data/local/daos/inspection_dao.dart';
import 'package:inmobarco_app/data/services/inspection_payload.dart';

import '../../helpers/inspection_fill.dart';

void main() {
  late AppDatabase db;
  late InspectionDao dao;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 9, 15);
    dao = InspectionDao(
      db,
      clock: () => now = now.add(const Duration(seconds: 1)),
    );
  });

  tearDown(() => db.close());

  Future<String> completedReport() async {
    final id = await dao.createReport(
      advisorId: 7,
      reportType: InspectionReportType.moveOut,
      propertyLabel: 'Apartamento en Envigado · Cra 43A #38 Sur-25',
      propertyIdWasi: '9412337',
      propertyReference: 'INM-1203',
      unitLabel: 'Apto 1203',
    );
    await fillChecklist(dao, id);
    await dao.updateContractNumber(id, 'ct-15');
    await dao.updateAccessCount(id, InspectionAccessField.keys, 3);
    await dao.updateAccessNotes(id, '2 llaves de puerta');
    final snapshot = (await dao.getSnapshot(id))!;
    final meson = snapshot.items.firstWhere((i) => i.itemSlug == 'meson');
    await dao.setItemCondition(meson.id, InspectionCondition.poor);
    await dao.updateItemNotes(meson.id, 'Mesón rayado');
    await dao.insertPhoto(testPhoto(id, 'damage', itemId: meson.id));
    await dao.completeReport(id);
    await signOff(dao, id);
    return id;
  }

  Future<InspectionPayload> payloadOf(String id) async =>
      InspectionPayload.fromSnapshot((await dao.getSnapshot(id))!);

  test('the report fields follow the API', () async {
    final id = await completedReport();
    final json = (await payloadOf(id)).json;

    expect(json['report_type'], 'move_out');
    expect(json['property_id_wasi'], '9412337');
    expect(json['property_reference'], 'INM-1203');
    expect(json['property_label'], startsWith('Apartamento en Envigado'));
    expect(json['unit_label'], 'Apto 1203');
    expect(json['contract_number'], 'CT-15');
    expect(json['general_notes'], '');
    expect(json['checklist_version'], 1);
    expect(json['keys_count'], 3);
    expect(json['remotes_count'], 0);
    expect(json['cards_count'], 0);
    expect(json['access_notes'], '2 llaves de puerta');
    expect(json['has_water'], isTrue);
    expect(json['has_energy'], isTrue);
    expect(json['has_gas'], isFalse);
    for (final key in ['device_created_at', 'device_completed_at']) {
      final value = json[key] as String;
      expect(value, endsWith('Z'), reason: key);
      expect(DateTime.parse(value).isUtc, isTrue);
    }
    // Lo que no se envía.
    for (final key in ['advisor_id', 'status', 'updated_at', 'meters']) {
      expect(json.containsKey(key), isFalse, reason: key);
    }
  });

  test('areas in screen order from 0, with their items', () async {
    final id = await completedReport();
    final areas = ((await payloadOf(id)).json['areas'] as List)
        .cast<Map<String, dynamic>>();

    expect(
      [for (final a in areas) a['area_type']],
      ['general', 'cocina', 'bano', 'sala'],
    );
    expect([for (final a in areas) a['position']], [0, 1, 2, 3]);
    final general = areas.first;
    expect(general['display_name'], 'General');
    expect(general['instance_number'], 1);
    expect(general['is_required'], isTrue);
    expect(general['notes'], '');
    final cocina = areas[1]['items'] as List;
    expect(cocina, hasLength(10));
    final meson = cocina.cast<Map>().firstWhere(
      (i) => i['item_slug'] == 'meson',
    );
    expect(meson['condition'], 'poor');
    expect(meson['notes'], 'Mesón rayado');
    expect(meson.keys.toSet(), {
      'id',
      'item_slug',
      'position',
      'condition',
      'notes',
    });
  });

  test('photos carry their saved label and link', () async {
    final id = await completedReport();
    final payload = await payloadOf(id);
    final media = (payload.json['media'] as List).cast<Map<String, dynamic>>();
    final snapshot = (await dao.getSnapshot(id))!;

    expect(media, hasLength(snapshot.photos.length));
    expect(payload.mediaIds, [for (final p in snapshot.photos) p.media.id]);
    expect(
      media.every(
        (m) =>
            RegExp(r'^[a-z][a-z0-9]*_[0-9]+$').hasMatch(m['label'] as String),
      ),
      isTrue,
    );
    expect(media.map((m) => m['label']).toSet(), hasLength(media.length));

    final damage = media.firstWhere((m) => m['id'] == 'damage');
    final meson = snapshot.items.firstWhere((i) => i.itemSlug == 'meson');
    expect(damage['item_id'], meson.id);
    expect(damage['shot_slot'], isNull);
    expect(
      damage['area_id'],
      snapshot.photos.firstWhere((p) => p.media.id == 'damage').area.id,
    );
    expect(damage['kind'], 'photo');
    expect(damage['mime'], 'image/jpeg');
    expect(damage['size_bytes'], 500000);
    expect(damage['sha256'], 'a' * 64);
    expect(damage['captured_at'], '2026-12-09T14:00:00.000Z');
    expect(damage['tz_offset_minutes'], -300);
    expect(damage.containsKey('local_path'), isFalse);
    expect(damage.containsKey('upload_status'), isFalse);

    final shots = media.where((m) => m['shot_slot'] != null);
    expect(shots.map((m) => m['shot_slot']).toSet(), {
      'pano_door',
      'pano_opposite',
    });
  });

  test('it encodes to JSON well under the size limit', () async {
    final id = await completedReport();
    final payload = await payloadOf(id);
    final bytes = payload.encode();
    expect(jsonDecode(utf8.decode(bytes)), payload.json);
    expect(payload.fitsLimit, isTrue);
    expect(bytes.length, lessThan(InspectionPayload.maxBodyBytes ~/ 10));
  });

  test('a draft cannot be sent', () async {
    final id = await dao.createReport(
      advisorId: 7,
      reportType: InspectionReportType.moveIn,
      propertyLabel: 'Apto',
    );
    expect(
      () async => InspectionPayload.fromSnapshot((await dao.getSnapshot(id))!),
      throwsStateError,
    );
  });

  group('signoff', () {
    test('without a signer: the reason and its notes', () async {
      final id = await completedReport();
      await dao.saveUnsigned(
        id,
        reason: InspectionUnsignedReason.refused,
        notes: 'Lo revisa con su abogado',
      );
      final payload = await payloadOf(id);
      expect(payload.json['signer'], isNull);
      expect(payload.json['unsigned_reason'], 'refused');
      expect(payload.json['unsigned_notes'], 'Lo revisa con su abogado');
      expect(payload.signoffFileIds, isEmpty);
      expect(payload.mediaIds, isNot(contains(startsWith('sig'))));
    });

    test(
      'with a signer: its data and images, without unsigned_notes',
      () async {
        final id = await completedReport();
        await signOff(dao, id, signed: true, photo: true);
        final payload = await payloadOf(id);
        final json = payload.json;

        expect(json['unsigned_reason'], isNull);
        expect(json.containsKey('unsigned_notes'), isFalse);
        final signer = json['signer'] as Map<String, dynamic>;
        expect(signer, containsPair('full_name', 'Ana María Pérez'));
        expect(signer, containsPair('document_type', 'CC'));
        expect(signer, containsPair('document_number', '1037000111'));
        expect(signer, containsPair('phone', '+573001234567'));
        expect(signer, containsPair('capacity', 'tenant'));
        expect(signer, containsPair('company_name', null));
        expect(signer, containsPair('company_nit', null));
        expect(signer, containsPair('tz_offset_minutes', -300));
        expect(signer, containsPair('consent_version', 1));
        expect(signer['signed_at'], endsWith('Z'));
        expect(signer['signature'], {
          'id': 'sig-$id',
          'mime': 'image/jpeg',
          'width': 800,
          'height': 300,
          'size_bytes': 45210,
          'sha256': 'b' * 64,
        });
        expect((signer['photo'] as Map)['id'], 'pic-$id');
        expect(payload.signoffFileIds, ['sig-$id', 'pic-$id']);
      },
    );

    test('a signer without photo sends photo null', () async {
      final id = await completedReport();
      await signOff(dao, id, signed: true);
      final signer = (await payloadOf(id)).json['signer'] as Map;
      expect(signer.containsKey('photo'), isTrue);
      expect(signer['photo'], isNull);
    });

    test('a report not signed off cannot be sent', () async {
      final id = await completedReport();
      await dao.reopenReport(id);
      await dao.completeReport(id);
      expect(
        () async =>
            InspectionPayload.fromSnapshot((await dao.getSnapshot(id))!),
        throwsStateError,
      );
    });
  });
}
