import 'package:flutter/widgets.dart';

import '../rendering/choropleth.dart';

/// A compact choropleth legend: a color bar with its value range.
class MapLegend extends StatelessWidget {
  const MapLegend({
    super.key,
    required this.min,
    required this.max,
    this.colorScale,
    this.title,
  });

  final double min;
  final double max;
  final List<Color>? colorScale;
  final String? title;

  String _fmt(double v) {
    final r = (v * 100).round() / 100;
    return r == r.roundToDouble() ? r.toInt().toString() : r.toString();
  }

  @override
  Widget build(BuildContext context) {
    final scale = (colorScale == null || colorScale!.isEmpty)
        ? defaultColorScale
        : colorScale!;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xEEFFFFFF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                title!,
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF475569),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          SizedBox(
            width: 120,
            height: 8,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Row(
                children: <Widget>[
                  for (final color in scale)
                    Expanded(child: ColoredBox(color: color)),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 120,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  _fmt(min),
                  style: const TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                ),
                Text(
                  _fmt(max),
                  style: const TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
