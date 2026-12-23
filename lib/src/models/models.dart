import 'dart:ui' show Color;

/// A province of the Dominican Republic.
///
/// Mirrors the `Province` type of the npm package. [path] is the SVG path in
/// the map's viewBox space.
class Province {
  const Province({
    required this.id,
    required this.name,
    required this.code,
    required this.iso,
    required this.region,
    required this.capital,
    required this.abbr,
    required this.labelX,
    required this.labelY,
    required this.path,
  });

  /// ISO 3166-2 identifier, for example `DO-01`.
  final String id;
  final String name;
  final String code;
  final String iso;
  final String region;
  final String capital;
  final String abbr;

  /// Suggested label position, in viewBox coordinates.
  final double labelX;
  final double labelY;
  final String path;
}

enum SelectionMode { none, single, multiple }

/// Per-province data: choropleth value, color overrides and state.
class ProvinceData {
  const ProvinceData({
    this.value,
    this.fill,
    this.hoverFill,
    this.selectedFill,
    this.disabledFill,
    this.disabled = false,
    this.label,
    this.metadata,
  });

  final num? value;

  /// Base fill. Overrides the choropleth color for this province.
  final Color? fill;
  final Color? hoverFill;
  final Color? selectedFill;
  final Color? disabledFill;
  final bool disabled;
  final String? label;
  final Map<String, Object?>? metadata;
}

/// Global color palette. Defaults match the React and Web Component versions.
class MapColors {
  const MapColors({
    this.defaultFill = const Color(0xFFC7DFF5),
    this.defaultStroke = const Color(0xFF0F172A),
    this.hoverFill = const Color(0xFF60A5FA),
    this.selectedFill = const Color(0xFF2563EB),
    this.disabledFill = const Color(0xFFE2E8F0),
    this.markerFill = const Color(0xFFEF4444),
    this.markerStroke = const Color(0xFFFFFFFF),
    this.label = const Color(0xFF0F172A),
  });

  final Color defaultFill;
  final Color defaultStroke;
  final Color hoverFill;
  final Color selectedFill;
  final Color disabledFill;
  final Color markerFill;
  final Color markerStroke;

  /// Color of the province abbreviations drawn with `showLabels`.
  final Color label;
}

/// A marker positioned in map viewBox coordinates (the same `x`/`y` space used
/// by the React and Web Component markers).
/// Built-in marker glyphs.
enum MapMarkerIcon {
  dot,
  pin,
  car,
  pickup,
  truck,
  people,
  building,
  hospital,
  school,
  shield,
  warning,
}

class MapMarker {
  const MapMarker({
    required this.id,
    required this.x,
    required this.y,
    this.label,
    this.color,
    this.size = 8,
    this.icon = MapMarkerIcon.dot,
    this.provinceId,
    this.metadata,
  });

  final String id;
  final double x;
  final double y;
  final String? label;
  final Color? color;
  final double size;
  final MapMarkerIcon icon;
  final String? provinceId;
  final Map<String, Object?>? metadata;
}

/// A municipality of a province. [isMain] marks the cabecera.
class Municipality {
  const Municipality({
    required this.id,
    required this.provinceId,
    required this.name,
    required this.isMain,
  });

  /// For example DO-25-01.
  final String id;
  final String provinceId;
  final String name;
  final bool isMain;
}

/// Municipal display geometry. [bounds] is minX, minY, maxX, maxY.
class MunicipalityBoundary {
  const MunicipalityBoundary({
    required this.id,
    required this.provinceId,
    required this.name,
    required this.path,
    required this.bounds,
  });

  final String id;
  final String provinceId;
  final String name;
  final String path;
  final List<double> bounds;
}

/// Per-municipality application data for the detail view.
class MunicipalityData {
  const MunicipalityData({
    this.value,
    this.label,
    this.fill,
    this.selectedFill,
  });

  final num? value;
  final String? label;
  final Color? fill;
  final Color? selectedFill;
}

/// Labels for the municipality detail view.
class MunicipalityMessages {
  const MunicipalityMessages({
    this.back = '← Provincias',
    this.instruction = 'Toca un municipio en el mapa o en la lista.',
    this.missing = 'Sin polígono en esta fuente',
  });

  final String back;
  final String instruction;
  final String missing;
}

/// A fill/stroke override returned by a style resolver. Null fields fall back.
class ShapeStyle {
  const ShapeStyle({this.fill, this.stroke, this.strokeWidth});

  final Color? fill;
  final Color? stroke;
  final double? strokeWidth;
}

/// State passed to [ProvinceStyleResolver].
class ProvinceRenderState {
  const ProvinceRenderState({
    required this.hovered,
    required this.selected,
    required this.disabled,
    this.data,
  });

  final bool hovered;
  final bool selected;
  final bool disabled;
  final ProvinceData? data;
}

/// Lets the developer fully control a province's look per state.
typedef ProvinceStyleResolver = ShapeStyle? Function(
  Province province,
  ProvinceRenderState state,
);

/// Lets the developer control a municipality's look in the detail view.
typedef MunicipalityStyleResolver = ShapeStyle? Function(
  Municipality municipality,
  bool selected,
  MunicipalityData? data,
);
