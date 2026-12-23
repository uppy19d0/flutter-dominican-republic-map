import 'package:flutter/widgets.dart';

import '../models/map_theme.dart';
import '../rendering/choropleth.dart';

/// A compact choropleth legend: a gradient color bar with its value range.
///
/// Styled from [theme] so it matches the rest of the map. Shows the min, mid
/// and max of the data domain under a smooth gradient built from [colorScale].
class MapLegend extends StatelessWidget {
  const MapLegend({
    super.key,
    required this.min,
    required this.max,
    this.colorScale,
    this.title,
    this.theme,
  });

  final double min;
  final double max;
  final List<Color>? colorScale;
  final String? title;
  final MapTheme? theme;

  String _fmt(double v) {
    final r = (v * 100).round() / 100;
    return r == r.roundToDouble() ? r.toInt().toString() : r.toString();
  }

  @override
  Widget build(BuildContext context) {
    final t = theme ?? MapTheme.light;
    final scale = (colorScale == null || colorScale!.isEmpty)
        ? defaultColorScale
        : colorScale!;
    const barWidth = 132.0;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF0F172A).withAlpha(t.elevation.round() * 3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text(
                title!,
                style: TextStyle(
                  fontSize: 10,
                  color: t.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Container(
            width: barWidth,
            height: 9,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              gradient: LinearGradient(colors: scale),
            ),
          ),
          SizedBox(
            width: barWidth,
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    _fmt(min),
                    style: TextStyle(fontSize: 9, color: t.onSurfaceMuted),
                  ),
                  Text(
                    _fmt((min + max) / 2),
                    style: TextStyle(fontSize: 9, color: t.onSurfaceMuted),
                  ),
                  Text(
                    _fmt(max),
                    style: TextStyle(fontSize: 9, color: t.onSurfaceMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
