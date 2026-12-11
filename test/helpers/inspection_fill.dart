import 'package:inmobarco_app/core/constants/inspection_checklist.dart';
import 'package:inmobarco_app/data/local/daos/inspection_dao.dart';

var _fillSeq = 0;

/// Foto ya "comprimida" para insertar directo con [InspectionDao.insertPhoto].
NewInspectionPhoto testPhoto(
  String reportId,
  String id, {
  String? areaId,
  String? itemId,
  InspectionShotSlot? shotSlot,
}) => NewInspectionPhoto(
  id: id,
  reportId: reportId,
  areaId: areaId,
  itemId: itemId,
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
/// accesos en 0, agua y energía marcadas, las tomas guiadas de cada sección y
/// una foto en las obligatorias sin tomas (General). Retorna los ids de las
/// fotos agregadas.
Future<List<String>> fillChecklist(InspectionDao dao, String reportId) async {
  final added = <String>[];
  Future<void> add({String? areaId, InspectionShotSlot? shotSlot}) async {
    final id = 'fill${++_fillSeq}';
    await dao.insertPhoto(
      testPhoto(reportId, id, areaId: areaId, shotSlot: shotSlot),
    );
    added.add(id);
  }

  final snapshot = (await dao.getSnapshot(reportId))!;
  for (final area in snapshot.areas) {
    await dao.markAllGood(area.id);
    final slots = InspectionChecklist.shotSlotsFor(area.areaType);
    for (final slot in slots) {
      if (snapshot.shotPhoto(area.id, slot) == null) {
        await add(areaId: area.id, shotSlot: slot);
      }
    }
    if (slots.isEmpty &&
        area.isRequired &&
        snapshot.photosOf(area.id).isEmpty) {
      await add(areaId: area.id);
    }
  }
  for (final field in InspectionAccessField.values) {
    await dao.updateAccessCount(reportId, field, 0);
  }
  await dao.setService(reportId, InspectionService.water, true);
  await dao.setService(reportId, InspectionService.energy, true);
  return added;
}
