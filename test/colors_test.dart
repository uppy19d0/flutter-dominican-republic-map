import 'dart:ui';

import 'package:dominican_republic_map/dominican_republic_map.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const colors = MapColors();
  const scale = <Color>[Color(0xFF000000), Color(0xFFFFFFFF)];

  group('parseHexColor', () {
    test('parses 6 and 3 digit values', () {
      expect(parseHexColor('#ff0000'), const Color(0xFFFF0000));
      expect(parseHexColor('#f00'), const Color(0xFFFF0000));
    });

    test('returns null for invalid values', () {
      expect(parseHexColor('nope'), isNull);
      expect(parseHexColor('#12345'), isNull);
      expect(parseHexColor('-12345'), isNull);
    });
  });

  group('interpolateColor', () {
    test('clamps and interpolates', () {
      expect(interpolateColor(0, 0, 10, scale), const Color(0xFF000000));
      expect(interpolateColor(10, 0, 10, scale), const Color(0xFFFFFFFF));
      expect(interpolateColor(99, 0, 10, scale), const Color(0xFFFFFFFF));
    });

    test('returns the last color when the domain is empty', () {
      expect(interpolateColor(5, 3, 3, scale), const Color(0xFFFFFFFF));
    });
  });

  group('resolveDataDomain', () {
    test('uses finite values and explicit bounds', () {
      const data = [
        ProvinceData(value: 10),
        ProvinceData(value: 40),
        ProvinceData(value: double.nan),
        ProvinceData(),
      ];
      expect(resolveDataDomain(data), (min: 10.0, max: 40.0));
      expect(resolveDataDomain(data, valueMin: 0), (min: 0.0, max: 40.0));
    });

    test('a single bound without values does not throw', () {
      expect(resolveDataDomain(const [], valueMin: 0), isNull);
      expect(resolveDataDomain(const []), isNull);
    });
  });

  group('resolveProvinceFill priority', () {
    Color fill({
      ProvinceData? data,
      bool hovered = false,
      bool selected = false,
      bool disabled = false,
      ({double min, double max})? domain,
    }) => resolveProvinceFill(
      data: data,
      domain: domain,
      colorScale: scale,
      colors: colors,
      hovered: hovered,
      selected: selected,
      disabled: disabled,
    );

    test('disabled beats selected beats hover beats fill', () {
      const data = ProvinceData(fill: Color(0xFF111111));
      expect(
        fill(data: data, disabled: true, selected: true, hovered: true),
        colors.disabledFill,
      );
      expect(
        fill(data: data, selected: true, hovered: true),
        colors.selectedFill,
      );
      expect(fill(data: data, hovered: true), colors.hoverFill);
      expect(fill(data: data), const Color(0xFF111111));
    });

    test('choropleth value is used when no explicit fill is set', () {
      expect(
        fill(data: const ProvinceData(value: 10), domain: (min: 0, max: 10)),
        const Color(0xFFFFFFFF),
      );
    });

    test('non-finite values use the default fill', () {
      expect(
        fill(
          data: const ProvinceData(value: double.nan),
          domain: (min: 0, max: 10),
        ),
        colors.defaultFill,
      );
    });

    test('falls back to the default fill', () {
      expect(fill(), colors.defaultFill);
    });
  });

  group('toggleSelection', () {
    test('none keeps the selection', () {
      expect(toggleSelection(['DO-01'], 'DO-02', SelectionMode.none), [
        'DO-01',
      ]);
    });

    test('single replaces or clears', () {
      expect(toggleSelection(['DO-01'], 'DO-02', SelectionMode.single), [
        'DO-02',
      ]);
      expect(
        toggleSelection(['DO-01'], 'DO-01', SelectionMode.single),
        isEmpty,
      );
    });

    test('multiple toggles membership', () {
      expect(toggleSelection(['DO-01'], 'DO-02', SelectionMode.multiple), [
        'DO-01',
        'DO-02',
      ]);
      expect(
        toggleSelection(['DO-01', 'DO-02'], 'DO-01', SelectionMode.multiple),
        ['DO-02'],
      );
    });
  });
}
