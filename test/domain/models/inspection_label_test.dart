import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/constants/inspection_constants.dart';
import 'package:inmobarco_app/domain/models/inspection_label.dart';

typedef _Item = ({String id, String area, String type, int instance, int pos});

Map<String, String> _labels(List<_Item> items) => InspectionLabel.compute(
  items,
  id: (i) => i.id,
  areaKey: (i) => i.area,
  position: (i) => i.pos,
  areaType: (i) => i.type,
  instanceNumber: (i) => i.instance,
);

void main() {
  group('prefixFor', () {
    test('the general area uses "foto"', () {
      expect(InspectionLabel.prefixFor('general', 1), 'foto');
    });

    test('the first instance of a type has no number', () {
      expect(InspectionLabel.prefixFor('cocina', 1), 'cocina');
      expect(InspectionLabel.prefixFor('habitacion', 1), 'habitacion');
    });

    test('later instances append their number', () {
      expect(InspectionLabel.prefixFor('bano', 2), 'bano2');
      expect(InspectionLabel.prefixFor('habitacion', 3), 'habitacion3');
    });
  });

  test('catalog slugs have no accents or ñ', () {
    final slugs = [
      InspectionAreaCatalog.general.slug,
      for (final s in InspectionAreaCatalog.sections) s.slug,
    ];
    for (final slug in slugs) {
      expect(slug, matches(RegExp(r'^[a-z]+$')), reason: slug);
    }
    expect(slugs, containsAll(['bano', 'habitacion', 'util', 'balcon']));
  });

  group('catalog', () {
    test('new reports start with General, Cocina, Baño and Sala', () {
      expect(
        [for (final s in InspectionAreaCatalog.requiredSections) s.slug],
        ['general', 'cocina', 'bano', 'sala'],
      );
    });

    test('find knows the sections but not general', () {
      expect(InspectionAreaCatalog.find('lavadero')!.name, 'Lavadero');
      expect(InspectionAreaCatalog.find('general'), isNull);
      expect(InspectionAreaCatalog.find('piscina'), isNull);
    });

    test('later instances get a number in their name', () {
      final bano = InspectionAreaCatalog.find('bano')!;
      expect(bano.displayNameFor(1), 'Baño');
      expect(bano.displayNameFor(2), 'Baño 2');
    });
  });

  group('compute', () {
    test('numbers photos by position, starting at 1', () {
      final labels = _labels([
        (id: 'c', area: 'g', type: 'general', instance: 1, pos: 3),
        (id: 'a', area: 'g', type: 'general', instance: 1, pos: 1),
        (id: 'b', area: 'g', type: 'general', instance: 1, pos: 2),
      ]);
      expect(labels, {'a': 'foto_1', 'b': 'foto_2', 'c': 'foto_3'});
    });

    test('renumbers without gaps after a deletion', () {
      // foto_2 de 5 se borró: quedan las posiciones 1, 3, 4, 5.
      final labels = _labels([
        for (final pos in [1, 3, 4, 5])
          (id: 'p$pos', area: 'g', type: 'general', instance: 1, pos: pos),
      ]);
      expect(labels.values, ['foto_1', 'foto_2', 'foto_3', 'foto_4']);
      expect(labels['p5'], 'foto_4');
    });

    test('numbering is independent per area, with repeated types', () {
      final labels = _labels([
        (id: 'k1', area: 'kitchen', type: 'cocina', instance: 1, pos: 1),
        (id: 'b1', area: 'bath1', type: 'bano', instance: 1, pos: 1),
        (id: 'b2', area: 'bath2', type: 'bano', instance: 2, pos: 1),
        (id: 'r1', area: 'room2', type: 'habitacion', instance: 2, pos: 1),
        (id: 'r3', area: 'room2', type: 'habitacion', instance: 2, pos: 3),
        (id: 'r2', area: 'room2', type: 'habitacion', instance: 2, pos: 2),
      ]);
      expect(labels, {
        'k1': 'cocina_1',
        'b1': 'bano_1',
        'b2': 'bano2_1',
        'r1': 'habitacion2_1',
        'r2': 'habitacion2_2',
        'r3': 'habitacion2_3',
      });
    });
  });
}
