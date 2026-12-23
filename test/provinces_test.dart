import 'package:dominican_republic_map/dominican_republic_map.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('province data', () {
    test('has the 32 ISO entries DO-01..DO-32', () {
      expect(provinces, hasLength(32));
      expect(
        provinceIds,
        List<String>.generate(
          32,
          (i) => 'DO-${(i + 1).toString().padLeft(2, '0')}',
        ),
      );
    });

    test('every province has an SVG path', () {
      for (final province in provinces) {
        expect(province.path.trim(), isNotEmpty, reason: province.id);
      }
    });

    test('getProvince returns the province or null', () {
      expect(getProvince('DO-01')?.name, 'Distrito Nacional');
      expect(getProvince('DO-99'), isNull);
    });

    test('findProvinceByName ignores accents and case', () {
      expect(findProvinceByName('distrito nacional')?.id, 'DO-01');
      expect(findProvinceByName('  DISTRITO   NACIONAL ')?.id, 'DO-01');
      expect(findProvinceByName('DN')?.id, 'DO-01');
      expect(findProvinceByName('Santo Domingo')?.id, 'DO-32');
      expect(findProvinceByName('azua de compostela')?.id, 'DO-02');
      expect(findProvinceByName('does not exist'), isNull);
    });

    test('getProvincesByRegion filters by region', () {
      final ozama = getProvincesByRegion('ozama');
      expect(ozama, isNotEmpty);
      expect(ozama.every((p) => p.region == 'Ozama'), isTrue);
    });
  });
}
