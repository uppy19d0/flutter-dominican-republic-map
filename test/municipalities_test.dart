import 'package:dominican_republic_map/dominican_republic_map.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('municipalities', () {
    test('has 158 municipalities with province-scoped ids', () {
      expect(municipalities, hasLength(158));
      expect(
        municipalities.every((m) => RegExp(r'^DO-\d{2}-\d{2}$').hasMatch(m.id)),
        isTrue,
      );
    });

    test('lists a province with the cabecera first', () {
      final santiago = getProvinceMunicipalities('DO-25');
      expect(santiago, hasLength(10));
      expect(
        getProvinceMainMunicipality('DO-25')?.name,
        'Santiago de los Caballeros',
      );
      expect(santiago.first.isMain, isTrue);
    });

    test('serves polygons, with Peravia from its supplement', () {
      expect(getProvinceBoundaries('DO-25'), hasLength(9));
      expect(getProvinceBoundaries('DO-17').map((b) => b.name).toSet(), {
        'Baní',
        'Matanzas',
        'Nizao',
      });
    });

    test('reports municipalities without a polygon', () {
      expect(
        getMissingMunicipalities('DO-25').map((m) => m.name),
        contains('Baitoa'),
      );
      expect(getMissingMunicipalities('DO-17'), isEmpty);
    });

    test('validates ids and attributes Peravia separately', () {
      expect(isMunicipalityId('DO-25-01'), isTrue);
      expect(isMunicipalityId('nope'), isFalse);
      expect(getBoundaryAttribution('DO-17'), contains('HDX'));
      expect(getBoundaryAttribution('DO-25'), contains('geoBoundaries'));
    });
  });
}
