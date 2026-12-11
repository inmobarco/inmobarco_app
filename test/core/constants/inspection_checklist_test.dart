import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_checklist.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';

void main() {
  final areaTypes = [
    InspectionAreaCatalog.general.slug,
    for (final s in InspectionAreaCatalog.sections) s.slug,
  ];

  test('every section type has a checklist of the documented size', () {
    final sizes = {
      for (final type in areaTypes)
        type: InspectionChecklist.itemsFor(type).length,
    };
    expect(sizes, {
      'general': 2,
      'cocina': 10,
      'bano': 11,
      'sala': 7,
      'habitacion': 7,
      'util': 3,
      'parqueadero': 3,
      'balcon': 6,
      'lavadero': 8,
      'estudio': 6,
    });
    expect(InspectionChecklist.itemsFor('piscina'), isEmpty);
  });

  test('item slugs follow the API format and do not repeat in a section', () {
    final format = RegExp(r'^[a-z][a-z0-9_]*$');
    for (final type in areaTypes) {
      final slugs = [
        for (final item in InspectionChecklist.itemsFor(type)) item.slug,
      ];
      expect(slugs.toSet(), hasLength(slugs.length), reason: type);
      for (final slug in slugs) {
        expect(slug, matches(format));
        expect(slug.length, lessThanOrEqualTo(60));
      }
    }
  });

  test('item names', () {
    expect(
      InspectionChecklist.itemName('bano', 'desague'),
      'Rejilla y desagües',
    );
    expect(
      InspectionChecklist.itemName('parqueadero', 'puerta'),
      'Puerta o cerramiento',
    );
    expect(InspectionChecklist.itemName('sala', 'retirado'), 'retirado');
  });

  test('guided shots per section type', () {
    expect(InspectionChecklist.shotSlotsFor('general'), isEmpty);
    expect(InspectionChecklist.shotSlotsFor('util'), [
      InspectionShotSlot.panoDoor,
    ]);
    expect(InspectionChecklist.shotSlotsFor('parqueadero'), [
      InspectionShotSlot.panoDoor,
    ]);
    expect(
      InspectionChecklist.shotSlotsFor('cocina'),
      InspectionShotSlot.values,
    );
  });

  test('values round-trip', () {
    for (final c in InspectionCondition.values) {
      expect(InspectionCondition.fromValue(c.value), c);
    }
    for (final t in InspectionReportType.values) {
      expect(InspectionReportType.fromValue(t.value), t);
    }
    expect(InspectionCondition.fromValue(null), isNull);
    expect(InspectionReportType.fromValue('periodic'), isNull);
    expect(
      [for (final c in InspectionCondition.values) c.needsEvidence],
      [false, true, true, false],
    );
    expect(
      [for (final s in InspectionMeterService.values) s.canBeAbsent],
      [false, false, true],
    );
  });

  test('readings the API accepts', () {
    for (final ok in [0.0, 1.5, 12345.125, 999999999.999]) {
      expect(InspectionLimits.isValidReading(ok), isTrue, reason: '$ok');
    }
    for (final bad in [-0.5, 1.0005, 1e9, double.nan, double.infinity]) {
      expect(InspectionLimits.isValidReading(bad), isFalse, reason: '$bad');
    }
  });
}
