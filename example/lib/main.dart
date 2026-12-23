import 'package:dominican_republic_map/dominican_republic_map.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) => WidgetsApp(
    color: const Color(0xFF4F46E5),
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
  bool _dark = false;

  static const _data = <String, ProvinceData>{
    'DO-01': ProvinceData(value: 95, label: '95'),
    'DO-32': ProvinceData(value: 88),
    'DO-25': ProvinceData(value: 70),
    'DO-11': ProvinceData(value: 80),
    'DO-23': ProvinceData(value: 45),
    'DO-05': ProvinceData(value: 55),
    'DO-18': ProvinceData(value: 38),
    'DO-02': ProvinceData(value: 50),
    'DO-09': ProvinceData(value: 62),
    'DO-21': ProvinceData(value: 66),
  };

  @override
  Widget build(BuildContext context) {
    final theme = _dark ? MapTheme.dark : MapTheme.light;
    final pageBg = _dark ? const Color(0xFF070B14) : const Color(0xFFEDF1F7);
    return Container(
      color: pageBg,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Header(theme: theme),
          const SizedBox(height: 10),
          SizedBox(
            height: 360,
            child: DominicanRepublicMap(
              controller: _controller,
              theme: theme,
              data: _data,
              showLabels: true,
              showLegend: true,
              legendTitle: 'Proyectos',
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
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: _Button(
                  theme: theme,
                  label: _dark ? '☀︎  Tema claro' : '☾  Tema oscuro',
                  onTap: () => setState(() => _dark = !_dark),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Button(
                  theme: theme,
                  label: 'Ver municipios de Santiago',
                  onTap: () => _controller.openProvince('DO-25'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.theme});
  final MapTheme theme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'República Dominicana',
                style: TextStyle(
                  color: theme.onSurface,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Proyectos por provincia · 2026',
                style: TextStyle(color: theme.onSurfaceMuted, fontSize: 12),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: theme.accent.withAlpha(28),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '32 prov.',
            style: TextStyle(
              color: theme.accent,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _Button extends StatelessWidget {
  const _Button({
    required this.theme,
    required this.label,
    required this.onTap,
  });
  final MapTheme theme;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.border),
        ),
        child: Text(
          label,
          style: TextStyle(color: theme.onSurface, fontSize: 13),
        ),
      ),
    );
  }
}
