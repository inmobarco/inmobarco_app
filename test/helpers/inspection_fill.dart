import 'package:inmobarco_app/core/constants/inspection_checklist.dart';
import 'package:inmobarco_app/data/local/daos/inspection_dao.dart';

var _fillSeq = 0;

/// Foto ya "comprimida" para insertar directo con [InspectionDao.insertPhoto].
NewInspectionPhoto testPhoto(
  String reportId,
  String id, {
  String? areaId,
  String? itemId,
  String? meterId,
  InspectionShotSlot? shotSlot,
}) => NewInspectionPhoto(
  id: id,
  reportId: reportId,
  areaId: areaId,
  itemId: itemId,
  meterId: meterId,
  shotSlot: shotSlot,
  localPath: 'inspections/$reportId/$id.jpg',
  width: 2048,
  height: 1536,
  sizeBytes: 500000,
  sha256: 'a' * 64,
  capturedAt: DateTime.utc(2026, 12, 9, 14),
  tzOffsetMinutes: -300,
);

/// Deja un borrador listo para finalizar: todos los elementos en Bueno,
/// accesos en 0, lecturas de energía y agua con su foto, gas "No tiene" y las
/// tomas guiadas de cada sección. Retorna los ids de las fotos agregadas.
Future<List<String>> fillChecklist(InspectionDao dao, String reportId) async {
  final added = <String>[];
  Future<void> add({
    String? areaId,
    String? meterId,
    InspectionShotSlot? shotSlot,
  }) async {
    final id = 'fill${++_fillSeq}';
    await dao.insertPhoto(
      testPhoto(
        reportId,
        id,
        areaId: areaId,
        meterId: meterId,
        shotSlot: shotSlot,
      ),
    );
    added.add(id);
  }

  final snapshot = (await dao.getSnapshot(reportId))!;
  for (final area in snapshot.areas) {
    await dao.markAllGood(area.id);
    for (final slot in InspectionChecklist.shotSlotsFor(area.areaType)) {
      if (snapshot.shotPhoto(area.id, slot) == null) {
        await add(areaId: area.id, shotSlot: slot);
      }
    }
  }
  for (final field in InspectionAccessField.values) {
    await dao.updateAccessCount(reportId, field, 0);
  }
  for (final meter in snapshot.meters) {
    if (meter.service == InspectionMeterService.gas.value) {
      await dao.setMeterNotPresent(meter.id, true);
      continue;
    }
    await dao.updateMeterReading(meter.id, 1234.5);
    if (snapshot.photosOfMeter(meter.id).isEmpty) {
      await add(meterId: meter.id);
    }
  }
  return added;
}
