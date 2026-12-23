import 'dart:math' as math;

import 'package:dominican_republic_map/dominican_republic_map.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_drawing/path_drawing.dart';

/// Finds a point that is guaranteed to lie inside [province], in viewBox space.
Offset _interiorPoint(Province province) {
  final path = parseSvgPathData(province.path);
  final bounds = path.getBounds();
  for (var y = bounds.top; y < bounds.bottom; y += 1) {
    for (var x = bounds.left; x < bounds.right; x += 1) {
      if (path.contains(Offset(x, y))) return Offset(x, y);
    }
  }
  throw StateError('No interior point for ${province.id}');
}

void main() {
  testWidgets('tapping a province reports it and toggles selection', (
    tester,
  ) async {
    const size = Size(800, 800 * mapHeight / mapWidth);
    List<String>? selection;
    Province? tapped;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: DominicanRepublicMap(
              zoomable: false,
              selectionMode: SelectionMode.single,
              onSelectionChange: (value) => selection = value,
              onProvinceTap: (province) => tapped = province,
            ),
          ),
        ),
      ),
    );

    final target = getProvince('DO-01')!;
    final point = _interiorPoint(target);
    final scale = math.min(size.width / mapWidth, size.height / mapHeight);
    final local = Offset(
      (point.dx - mapViewBox[0]) * scale + (size.width - mapWidth * scale) / 2,
      (point.dy - mapViewBox[1]) * scale +
          (size.height - mapHeight * scale) / 2,
    );
    final origin = tester.getTopLeft(find.byType(DominicanRepublicMap));

    await tester.tapAt(origin + local);
    await tester.pumpAndSettle();

    expect(tapped?.id, 'DO-01');
    expect(selection, ['DO-01']);
  });

  testWidgets('disabled provinces are not selectable', (tester) async {
    const size = Size(800, 800 * mapHeight / mapWidth);
    List<String>? selection;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: DominicanRepublicMap(
              zoomable: false,
              selectionMode: SelectionMode.single,
              data: const {'DO-01': ProvinceData(disabled: true)},
              onSelectionChange: (value) => selection = value,
            ),
          ),
        ),
      ),
    );

    final point = _interiorPoint(getProvince('DO-01')!);
    final scale = math.min(size.width / mapWidth, size.height / mapHeight);
    final local = Offset(
      (point.dx - mapViewBox[0]) * scale + (size.width - mapWidth * scale) / 2,
      (point.dy - mapViewBox[1]) * scale +
          (size.height - mapHeight * scale) / 2,
    );
    await tester.tapAt(
      tester.getTopLeft(find.byType(DominicanRepublicMap)) + local,
    );
    await tester.pumpAndSettle();

    expect(selection, isNull);
  });

  testWidgets('renders labels and a lone bound without errors', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 400,
            child: DominicanRepublicMap(showLabels: true, valueMin: 0),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('screen readers can activate a province', (tester) async {
    final handle = tester.ensureSemantics();
    Province? tapped;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 400,
            child: DominicanRepublicMap(
              zoomable: false,
              onProvinceTap: (province) => tapped = province,
            ),
          ),
        ),
      ),
    );

    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(DominicanRepublicMap),
        matching: find.byType(CustomPaint),
      ),
    );
    final nodes = paint.painter!.semanticsBuilder!(const Size(400, 283));
    expect(nodes, hasLength(32));
    final santiago = nodes.firstWhere(
      (n) => n.properties.label!.startsWith('Santiago,'),
    );
    santiago.properties.onTap!();
    expect(tapped?.id, 'DO-25');
    handle.dispose();
  });

  testWidgets('shows animated zoom controls when zoomable', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(width: 400, child: DominicanRepublicMap()),
        ),
      ),
    );
    expect(find.text('+'), findsOneWidget);
    expect(find.text('⟲'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('selects with animations disabled and no zoom controls', (
    tester,
  ) async {
    const size = Size(800, 800 * mapHeight / mapWidth);
    List<String>? selection;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: DominicanRepublicMap(
              animated: false,
              zoomable: false,
              selectionMode: SelectionMode.single,
              onSelectionChange: (value) => selection = value,
            ),
          ),
        ),
      ),
    );

    final point = _interiorPoint(getProvince('DO-01')!);
    final scale = math.min(size.width / mapWidth, size.height / mapHeight);
    final local = Offset(
      (point.dx - mapViewBox[0]) * scale + (size.width - mapWidth * scale) / 2,
      (point.dy - mapViewBox[1]) * scale +
          (size.height - mapHeight * scale) / 2,
    );
    await tester.tapAt(
      tester.getTopLeft(find.byType(DominicanRepublicMap)) + local,
    );
    await tester.pumpAndSettle();
    expect(selection, ['DO-01']);
    expect(find.bySemanticsLabel('Acercar'), findsNothing);
  });

  testWidgets('drills into a province and lists its municipalities', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 400,
            height: 600,
            child: DominicanRepublicMap(
              drillDown: true,
              focusedProvince: 'DO-25',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Santiago'), findsOneWidget);
    expect(find.text('Santiago de los Caballeros ★'), findsOneWidget);
    expect(find.text('← Provincias'), findsOneWidget);
  });

  testWidgets('renders legend, marker icons and a controller without errors', (
    tester,
  ) async {
    final controller = DominicanRepublicMapController();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 400,
            height: 500,
            child: DominicanRepublicMap(
              controller: controller,
              data: const {
                'DO-25': ProvinceData(value: 40),
                'DO-01': ProvinceData(value: 90),
              },
              showLegend: true,
              legendTitle: 'Proyectos',
              markers: const [
                MapMarker(
                  id: 'h',
                  x: 238,
                  y: 136,
                  icon: MapMarkerIcon.hospital,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Proyectos'), findsOneWidget);
    expect(controller.isAttached, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark theme renders chrome and drill-down without errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 400,
            height: 600,
            child: DominicanRepublicMap(
              theme: MapTheme.dark,
              data: {
                'DO-25': ProvinceData(value: 70),
                'DO-01': ProvinceData(value: 95),
              },
              showLegend: true,
              legendTitle: 'Proyectos',
              showSearch: true,
              drillDown: true,
              focusedProvince: 'DO-25',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Santiago'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
