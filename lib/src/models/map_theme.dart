import 'dart:ui' show Brightness, Color;

import 'models.dart' show MapColors;

/// A complete visual theme for [DominicanRepublicMap] and [MunicipalityMap].
///
/// A theme drives the whole "chrome" (search box, zoom controls, legend,
/// bottom-sheet callout, background and marker colors) as well as the default
/// province fills and choropleth scale, so a single value gives a cohesive,
/// professional look. Two presets are provided, [MapTheme.light] and
/// [MapTheme.dark]; copy one with [copyWith] to brand it.
///
/// The developer can still override any province or municipality look through
/// `colors`, `colorScale`, `getProvinceStyle` and `getMunicipalityStyle`; those
/// win over the theme.
class MapTheme {
  const MapTheme({
    required this.brightness,
    required this.background,
    required this.backgroundGradient,
    required this.surface,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.border,
    required this.accent,
    required this.accentGlow,
    required this.colorScale,
    required this.emptyFill,
    required this.hoverFill,
    required this.disabledFill,
    required this.provinceStroke,
    required this.selectedStroke,
    required this.markerFill,
    required this.markerStroke,
    required this.labelColor,
    this.radius = 20,
    this.elevation = 6,
  });

  /// Light or dark; used for sensible fallbacks and ordering.
  final Brightness brightness;

  /// Solid background behind the map (used when [backgroundGradient] is empty).
  final Color background;

  /// Vertical gradient painted behind the map. Empty uses [background].
  final List<Color> backgroundGradient;

  /// Card color for search, zoom, legend and the callout sheet.
  final Color surface;
  final Color onSurface;
  final Color onSurfaceMuted;
  final Color border;

  /// Accent used for selection, the metric bar and focus.
  final Color accent;

  /// Glow drawn around the selected province (mainly for dark themes).
  final Color accentGlow;

  /// Sequential choropleth scale (low → high).
  final List<Color> colorScale;

  /// Fill for provinces without data.
  final Color emptyFill;
  final Color hoverFill;
  final Color disabledFill;

  /// Stroke between provinces and municipalities.
  final Color provinceStroke;

  /// Stroke around the selected province.
  final Color selectedStroke;

  final Color markerFill;
  final Color markerStroke;
  final Color labelColor;

  /// Corner radius of the map surface.
  final double radius;

  /// Drop-shadow strength under the island and chrome cards.
  final double elevation;

  /// Bridges a theme into the lower-level [MapColors] the painter consumes.
  MapColors toColors() => MapColors(
    defaultFill: emptyFill,
    defaultStroke: provinceStroke,
    hoverFill: hoverFill,
    selectedFill: accent,
    disabledFill: disabledFill,
    markerFill: markerFill,
    markerStroke: markerStroke,
    label: labelColor,
  );

  MapTheme copyWith({
    Brightness? brightness,
    Color? background,
    List<Color>? backgroundGradient,
    Color? surface,
    Color? onSurface,
    Color? onSurfaceMuted,
    Color? border,
    Color? accent,
    Color? accentGlow,
    List<Color>? colorScale,
    Color? emptyFill,
    Color? hoverFill,
    Color? disabledFill,
    Color? provinceStroke,
    Color? selectedStroke,
    Color? markerFill,
    Color? markerStroke,
    Color? labelColor,
    double? radius,
    double? elevation,
  }) => MapTheme(
    brightness: brightness ?? this.brightness,
    background: background ?? this.background,
    backgroundGradient: backgroundGradient ?? this.backgroundGradient,
    surface: surface ?? this.surface,
    onSurface: onSurface ?? this.onSurface,
    onSurfaceMuted: onSurfaceMuted ?? this.onSurfaceMuted,
    border: border ?? this.border,
    accent: accent ?? this.accent,
    accentGlow: accentGlow ?? this.accentGlow,
    colorScale: colorScale ?? this.colorScale,
    emptyFill: emptyFill ?? this.emptyFill,
    hoverFill: hoverFill ?? this.hoverFill,
    disabledFill: disabledFill ?? this.disabledFill,
    provinceStroke: provinceStroke ?? this.provinceStroke,
    selectedStroke: selectedStroke ?? this.selectedStroke,
    markerFill: markerFill ?? this.markerFill,
    markerStroke: markerStroke ?? this.markerStroke,
    labelColor: labelColor ?? this.labelColor,
    radius: radius ?? this.radius,
    elevation: elevation ?? this.elevation,
  );

  /// Clean light theme with an indigo accent.
  static const MapTheme light = MapTheme(
    brightness: Brightness.light,
    background: Color(0xFFEDF2FB),
    backgroundGradient: <Color>[Color(0xFFF1F6FF), Color(0xFFE8EEFB)],
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0F172A),
    onSurfaceMuted: Color(0xFF64748B),
    border: Color(0xFFE2E8F0),
    accent: Color(0xFF4F46E5),
    accentGlow: Color(0x00000000),
    colorScale: <Color>[
      Color(0xFFE8EDFF),
      Color(0xFFC7D2FE),
      Color(0xFF9AA6FB),
      Color(0xFF5B54E0),
      Color(0xFF312E81),
    ],
    emptyFill: Color(0xFFEEF2FF),
    hoverFill: Color(0xFFC7D2FE),
    disabledFill: Color(0xFFE2E8F0),
    provinceStroke: Color(0xFFFFFFFF),
    selectedStroke: Color(0xFFFFFFFF),
    markerFill: Color(0xFFF43F5E),
    markerStroke: Color(0xFFFFFFFF),
    labelColor: Color(0xFF334155),
    elevation: 6,
  );

  /// Dark "dashboard" theme with a cyan accent and a glow on selection.
  static const MapTheme dark = MapTheme(
    brightness: Brightness.dark,
    background: Color(0xFF0B1220),
    backgroundGradient: <Color>[Color(0xFF12233B), Color(0xFF0B1220)],
    surface: Color(0xFF16222F),
    onSurface: Color(0xFFE2E8F0),
    onSurfaceMuted: Color(0xFF94A3B8),
    border: Color(0xFF24324A),
    accent: Color(0xFF22D3EE),
    accentGlow: Color(0x9922D3EE),
    colorScale: <Color>[
      Color(0xFF0E2A3A),
      Color(0xFF115E75),
      Color(0xFF0E9BB0),
      Color(0xFF22D3EE),
      Color(0xFFA5F3FC),
    ],
    emptyFill: Color(0xFF132033),
    hoverFill: Color(0xFF1C2E45),
    disabledFill: Color(0xFF1E293B),
    provinceStroke: Color(0xFF0B1220),
    selectedStroke: Color(0xFFA5F3FC),
    markerFill: Color(0xFFF43F5E),
    markerStroke: Color(0xFFFFFFFF),
    labelColor: Color(0xFFCBD5E1),
    elevation: 10,
  );
}
