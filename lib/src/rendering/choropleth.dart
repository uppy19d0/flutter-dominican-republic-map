import 'dart:math' as math;
import 'dart:ui' show Color;

import '../models/models.dart';

/// Default choropleth scale, identical to the npm package.
const List<Color> defaultColorScale = <Color>[
  Color(0xFFDBEAFE),
  Color(0xFF93C5FD),
  Color(0xFF3B82F6),
  Color(0xFF1D4ED8),
  Color(0xFF1E3A8A),
];

/// Parses `#rgb` or `#rrggbb`. Returns null when the value is not valid.
Color? parseHexColor(String hex) {
  var normalized = hex.replaceFirst('#', '').trim();
  if (normalized.length == 3) {
    normalized = normalized.split('').map((c) => '$c$c').join();
  }
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(normalized)) return null;
  final parsed = int.tryParse(normalized, radix: 16);
  if (parsed == null) return null;
  return Color(0xFF000000 | parsed);
}

/// Numeric domain of [data], or null when there is nothing to scale.
///
/// Explicit bounds win. A missing bound comes from the finite values in [data].
({double min, double max})? resolveDataDomain(
  Iterable<ProvinceData> data, {
  double? valueMin,
  double? valueMax,
}) {
  final values = data
      .map((entry) => entry.value?.toDouble())
      .whereType<double>()
      .where((value) => value.isFinite)
      .toList();
  final min = valueMin ?? (values.isEmpty ? null : values.reduce(math.min));
  final max = valueMax ?? (values.isEmpty ? null : values.reduce(math.max));
  if (min == null || max == null || !min.isFinite || !max.isFinite) return null;
  return (min: min, max: max);
}

/// Linear interpolation across [scale], clamped to `[min, max]`.
Color interpolateColor(
  double value,
  double min,
  double max,
  List<Color> scale,
) {
  if (scale.isEmpty) return const Color(0xFF94A3B8);
  if (scale.length == 1 || max == min) return scale.last;
  final t = math.min(1.0, math.max(0.0, (value - min) / (max - min)));
  final scaled = t * (scale.length - 1);
  final index = scaled.floor();
  final next = math.min(index + 1, scale.length - 1);
  return Color.lerp(scale[index], scale[next], scaled - index)!;
}

/// Fill priority, identical to the npm package:
/// disabled, selected, hover, per-province fill, choropleth, default.
Color resolveProvinceFill({
  ProvinceData? data,
  required ({double min, double max})? domain,
  required List<Color> colorScale,
  required MapColors colors,
  required bool hovered,
  required bool selected,
  required bool disabled,
}) {
  if (disabled) return data?.disabledFill ?? colors.disabledFill;
  if (selected) return data?.selectedFill ?? colors.selectedFill;
  if (hovered) return data?.hoverFill ?? colors.hoverFill;
  if (data?.fill != null) return data!.fill!;
  final value = data?.value;
  if (value != null && value.isFinite && domain != null) {
    return interpolateColor(
      value.toDouble(),
      domain.min,
      domain.max,
      colorScale,
    );
  }
  return colors.defaultFill;
}

/// Returns the next selection after toggling [id].
List<String> toggleSelection(
  List<String> current,
  String id,
  SelectionMode mode,
) {
  switch (mode) {
    case SelectionMode.none:
      return current;
    case SelectionMode.single:
      return current.contains(id) ? <String>[] : <String>[id];
    case SelectionMode.multiple:
      return current.contains(id)
          ? current.where((item) => item != id).toList()
          : <String>[...current, id];
  }
}
