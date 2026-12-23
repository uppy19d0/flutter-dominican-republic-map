import 'package:dominican_republic_map/dominican_republic_map.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) => WidgetsApp(
    color: const Color(0xFF4338CA),
    debugShowCheckedModeBanner: false,
    home: const ExamplePage(),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, __) => builder(context),
    ),
  );
}

class ExamplePage extends StatefulWidget {
  const ExamplePage({super.key});

  @override
  State<ExamplePage> createState() => _ExamplePageState();
}

class _ExamplePageState extends State<ExamplePage> {
  final _controller = DominicanRepublicMapController();
  List<String> _selected = <String>[];

  static const _data = <String, ProvinceData>{
    'DO-01': ProvinceData(value: 95, label: '95 proyectos'),
    'DO-25': ProvinceData(value: 70),
    'DO-23': ProvinceData(value: 45),
    'DO-11': ProvinceData(value: 80),
  };
  static const _theme = MapColors(
    defaultFill: Color(0xFFEEF2FF),
    defaultStroke: Color(0xFFFFFFFF),
    selectedFill: Color(0xFF4338CA),
    markerFill: Color(0xFF2563EB),
  );
  static const _scale = <Color>[
    Color(0xFFE0E7FF),
    Color(0xFFC7D2FE),
    Color(0xFF818CF8),
    Color(0xFF4F46E5),
    Color(0xFF3730A3),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8FAFC),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: <Widget>[
          SizedBox(
            height: 320,
            child: DominicanRepublicMap(
              controller: _controller,
              data: _data,
              colors: _theme,
              colorScale: _scale,
              strokeWidth: 1.1,
              showLabels: true,
              showLegend: true,
              legendTitle: 'Proyectos por provincia',
              showSearch: true,
              showCallout: true,
              selectionMode: SelectionMode.single,
              selectedProvinces: _selected,
              onSelectionChange: (v) => setState(() => _selected = v),
              markers: const <MapMarker>[
                MapMarker(
                  id: 'sdq',
                  x: 470,
                  y: 345,
                  icon: MapMarkerIcon.building,
                  label: 'Santo Domingo',
                ),
                MapMarker(
                  id: 'hosp',
                  x: 238,
                  y: 136,
                  icon: MapMarkerIcon.hospital,
                  label: 'Hospital',
                  color: Color(0xFFEF4444),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _controller.resetZoom(),
            child: Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.symmetric(vertical: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: const Text(
                'Reset zoom',
                style: TextStyle(color: Color(0xFF0F172A)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
