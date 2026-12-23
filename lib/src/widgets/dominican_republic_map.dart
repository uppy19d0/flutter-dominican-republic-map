import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals, listEquals, mapEquals;
import 'package:flutter/semantics.dart' show SemanticsProperties;
import 'package:flutter/widgets.dart';
import 'package:path_drawing/path_drawing.dart';

import '../rendering/choropleth.dart';
import '../data/provinces_data.dart';
import '../models/models.dart';
import '../controller/map_controller.dart';
import 'map_legend.dart';
import '../rendering/marker_icons.dart';
import 'municipality_map.dart';
import '../geography/provinces.dart' show findProvinceByName, getProvince;

final Map<String, Path> _pathCache = <String, Path>{};

Path _pathFor(Province province) =>
    _pathCache.putIfAbsent(province.id, () => parseSvgPathData(province.path));

const Duration _fillDuration = Duration(milliseconds: 200);
const Duration _zoomDuration = Duration(milliseconds: 260);
const double _doubleTapScale = 2.5;
const double _buttonStep = 1.8;
const int _doubleTapMs = 300;

/// Interactive map of the 32 provinces, including the Distrito Nacional.
///
/// Mirrors the React `DominicanRepublicMap`: selection modes, choropleth data,
/// color overrides and markers. Selection color, zoom and double-tap are
/// animated; set [animated] to false to disable the transitions.
class _CalloutData {
  const _CalloutData({required this.title, this.subtitle, this.value});
  final String title;
  final String? subtitle;
  final String? value;
}

class DominicanRepublicMap extends StatefulWidget {
  const DominicanRepublicMap({
    super.key,
    this.selectionMode = SelectionMode.none,
    this.selectedProvinces = const <String>[],
    this.onSelectionChange,
    this.onProvinceTap,
    this.onProvinceHover,
    this.onMarkerTap,
    this.data = const <String, ProvinceData>{},
    this.colors = const MapColors(),
    this.colorScale = defaultColorScale,
    this.valueMin,
    this.valueMax,
    this.markers = const <MapMarker>[],
    this.strokeWidth = 0.8,
    this.showLabels = false,
    this.animated = true,
    this.zoomable = true,
    this.showZoomControls = true,
    this.minScale = 1,
    this.maxScale = 8,
    this.messages = const MapZoomMessages(),
    this.drillDown = false,
    this.focusedProvince,
    this.onFocusedProvinceChange,
    this.municipalityData = const <String, MunicipalityData>{},
    this.municipalityMessages = const MunicipalityMessages(),
    this.onMunicipalityTap,
    this.getProvinceStyle,
    this.getMunicipalityStyle,
    this.showCallout = true,
    this.showLegend = false,
    this.legendTitle,
    this.showSearch = false,
    this.searchPlaceholder = 'Buscar provincia…',
    this.controller,
    this.semanticsLabel = 'Mapa de la República Dominicana',
  });

  final SelectionMode selectionMode;

  /// Currently selected province ids, for example `['DO-01', 'DO-25']`.
  final List<String> selectedProvinces;
  final ValueChanged<List<String>>? onSelectionChange;
  final void Function(Province province)? onProvinceTap;

  /// Called with the hovered province, or null when the pointer leaves.
  final void Function(Province? province)? onProvinceHover;

  /// Open a province detail with its municipalities on selection.
  final bool drillDown;

  /// Province shown in detail; null shows the country. Updated via
  /// [onFocusedProvinceChange].
  final String? focusedProvince;
  final ValueChanged<String?>? onFocusedProvinceChange;

  /// Application data keyed by municipality id (DO-25-01).
  final Map<String, MunicipalityData> municipalityData;
  final MunicipalityMessages municipalityMessages;
  final void Function(Municipality municipality, Province province)?
  onMunicipalityTap;

  /// Fully control a province's fill/stroke per state.
  final ProvinceStyleResolver? getProvinceStyle;

  /// Fully control a municipality's fill/stroke in the detail view.
  final MunicipalityStyleResolver? getMunicipalityStyle;

  /// Show a floating info card when a province or marker is tapped.
  final bool showCallout;

  /// Show a choropleth legend overlay (needs numeric data).
  final bool showLegend;
  final String? legendTitle;

  /// Show a search box that filters provinces by name.
  final bool showSearch;
  final String searchPlaceholder;

  /// Imperative controller for selection, drill-down and zoom.
  final DominicanRepublicMapController? controller;
  final void Function(MapMarker marker)? onMarkerTap;

  /// Per-province data keyed by id (`DO-01`).
  final Map<String, ProvinceData> data;
  final MapColors colors;
  final List<Color> colorScale;
  final double? valueMin;
  final double? valueMax;
  final List<MapMarker> markers;
  final double strokeWidth;

  /// Draws the province abbreviations on the map.
  final bool showLabels;

  /// Animate selection color and zoom changes.
  final bool animated;
  final bool zoomable;

  /// Show the + / − / reset buttons when [zoomable].
  final bool showZoomControls;
  final double minScale;
  final double maxScale;
  final MapZoomMessages messages;
  final String semanticsLabel;

  @override
  State<DominicanRepublicMap> createState() => _DominicanRepublicMapState();
}

/// Accessible labels for the zoom controls.
class MapZoomMessages {
  const MapZoomMessages({
    this.zoomIn = 'Acercar',
    this.zoomOut = 'Alejar',
    this.resetZoom = 'Restablecer zoom',
  });

  final String zoomIn;
  final String zoomOut;
  final String resetZoom;
}

class _DominicanRepublicMapState extends State<DominicanRepublicMap>
    with TickerProviderStateMixin {
  String? _hoveredId;
  String? _focused;
  Size _size = Size.zero;
  _CalloutData? _callout;
  String _query = '';
  late final TextEditingController _searchCtl;
  late final FocusNode _searchFocus;

  // Fill crossfade.
  late final AnimationController _fade;
  Map<String, Color> _fromFills = <String, Color>{};
  Map<String, Color> _targetFills = <String, Color>{};

  // Zoom transform (viewport pixels), animated for buttons and double-tap.
  late final AnimationController _zoomCtl;
  late final Animation<double> _zoomCurve;
  double _scale = 1, _tx = 0, _ty = 0;
  double _zFromS = 1, _zFromX = 0, _zFromY = 0, _zToS = 1, _zToX = 0, _zToY = 0;

  // Pinch / pan gesture start.
  double _startScale = 1, _startTx = 0, _startTy = 0;
  Offset _startFocal = Offset.zero;

  // Taps come from the scale recognizer (a tap is a scale gesture that does not
  // move), so tap-to-select and pinch never fight in the gesture arena.
  bool _tapCandidate = false;
  Offset _downFocal = Offset.zero;
  int _lastTapMs = 0;
  Offset _lastTapPos = Offset.zero;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(vsync: this, duration: _fillDuration, value: 1);
    _zoomCtl = AnimationController(vsync: this, duration: _zoomDuration);
    _zoomCurve = CurvedAnimation(parent: _zoomCtl, curve: Curves.easeOutCubic);
    _zoomCtl.addListener(() {
      final t = _zoomCurve.value;
      setState(() {
        _scale = _zFromS + (_zToS - _zFromS) * t;
        _tx = _zFromX + (_zToX - _zFromX) * t;
        _ty = _zFromY + (_zToY - _zFromY) * t;
      });
    });
    _focused = widget.focusedProvince;
    _searchCtl = TextEditingController();
    _searchFocus = FocusNode();
    _searchCtl.addListener(() {
      if (_query != _searchCtl.text) setState(() => _query = _searchCtl.text);
    });
    widget.controller?.attach(
      setSelection: (ids) =>
          widget.onSelectionChange?.call(List<String>.from(ids)),
      openProvince: _setFocus,
      close: () => _setFocus(null),
      resetZoom: () => _animateZoom(1, 0, 0),
      zoomToProvince: _zoomToProvince,
    );
    _targetFills = _computeFills();
    _fromFills = _targetFills;
  }

  @override
  void didUpdateWidget(DominicanRepublicMap old) {
    super.didUpdateWidget(old);
    if (old.focusedProvince != widget.focusedProvince) {
      _focused = widget.focusedProvince;
    }
    if (!listEquals(old.selectedProvinces, widget.selectedProvinces) ||
        !mapEquals(old.data, widget.data) ||
        old.colors != widget.colors ||
        !listEquals(old.colorScale, widget.colorScale) ||
        old.valueMin != widget.valueMin ||
        old.valueMax != widget.valueMax) {
      _retargetFills();
    }
  }

  @override
  void dispose() {
    widget.controller?.detach();
    _searchCtl.dispose();
    _searchFocus.dispose();
    _fade.dispose();
    _zoomCtl.dispose();
    super.dispose();
  }

  ({double min, double max})? get _domain => resolveDataDomain(
    widget.data.values,
    valueMin: widget.valueMin,
    valueMax: widget.valueMax,
  );

  Map<String, Color> _computeFills() {
    final domain = _domain;
    final selected = widget.selectedProvinces.toSet();
    return <String, Color>{
      for (final province in provinces)
        province.id: resolveProvinceFill(
          data: widget.data[province.id],
          domain: domain,
          colorScale: widget.colorScale,
          colors: widget.colors,
          hovered: _hoveredId == province.id,
          selected: selected.contains(province.id),
          disabled: widget.data[province.id]?.disabled ?? false,
        ),
    };
  }

  Map<String, Color> _displayedFills() {
    final t = _fade.value;
    return <String, Color>{
      for (final province in provinces)
        province.id: Color.lerp(
          _fromFills[province.id] ?? _targetFills[province.id]!,
          _targetFills[province.id]!,
          t,
        )!,
    };
  }

  // Never calls setState: didUpdateWidget already rebuilds, and the hover path
  // wraps its own state change in setState. The fade controller drives the
  // crossfade frames.
  void _retargetFills() {
    _fromFills = _displayedFills();
    _targetFills = _computeFills();
    if (widget.animated) {
      _fade.forward(from: 0);
    } else {
      _fade.value = 1;
    }
  }

  // Maps a local position to viewBox space, undoing zoom then the fit transform.
  Offset _toMapSpace(Offset local) {
    final unzoomed = Offset(
      (local.dx - _tx) / _scale,
      (local.dy - _ty) / _scale,
    );
    final fit = math.min(_size.width / mapWidth, _size.height / mapHeight);
    final dx = (_size.width - mapWidth * fit) / 2;
    final dy = (_size.height - mapHeight * fit) / 2;
    return Offset(
      (unzoomed.dx - dx) / fit + mapViewBox[0],
      (unzoomed.dy - dy) / fit + mapViewBox[1],
    );
  }

  Province? _hitTest(Offset local) {
    final point = _toMapSpace(local);
    for (final province in provinces.reversed) {
      if (_pathFor(province).contains(point)) return province;
    }
    return null;
  }

  MapMarker? _hitTestMarker(Offset local) {
    final point = _toMapSpace(local);
    for (final marker in widget.markers.reversed) {
      final radius = math.max(marker.size, 10) / _scale;
      if ((Offset(marker.x, marker.y) - point).distance <= radius) {
        return marker;
      }
    }
    return null;
  }

  Province? _provinceById(String id) {
    for (final province in provinces) {
      if (province.id == id) return province;
    }
    return null;
  }

  void _handleTap(Offset local) {
    final marker = _hitTestMarker(local);
    if (marker != null) {
      widget.onMarkerTap?.call(marker);
      if (widget.showCallout) {
        final p = marker.provinceId != null
            ? getProvince(marker.provinceId!)
            : null;
        setState(
          () => _callout = _CalloutData(
            title: marker.label ?? marker.id,
            subtitle: p?.name,
          ),
        );
      }
      return;
    }
    final province = _hitTest(local);
    if (province != null) _activate(province);
  }

  void _setFocus(String? id) {
    setState(() => _focused = id);
    widget.onFocusedProvinceChange?.call(id);
  }

  void _activate(Province province) {
    if (widget.data[province.id]?.disabled ?? false) return;
    widget.onProvinceTap?.call(province);
    if (widget.selectionMode != SelectionMode.none) {
      widget.onSelectionChange?.call(
        toggleSelection(
          widget.selectedProvinces,
          province.id,
          widget.selectionMode,
        ),
      );
    }
    if (widget.drillDown) {
      _setFocus(province.id);
    } else if (widget.showCallout) {
      setState(() => _callout = _calloutFor(province));
    }
  }

  _CalloutData _calloutFor(Province province) {
    final entry = widget.data[province.id];
    return _CalloutData(
      title: province.name,
      subtitle: province.region,
      value: entry?.label ?? entry?.value?.toString(),
    );
  }

  void _zoomToProvince(String id) {
    final province = getProvince(id);
    if (province == null || _size == Size.zero) return;
    final b = _pathFor(province).getBounds();
    final fit = math.min(_size.width / mapWidth, _size.height / mapHeight);
    final dx = (_size.width - mapWidth * fit) / 2;
    final dy = (_size.height - mapHeight * fit) / 2;
    final fx = (b.left - mapViewBox[0]) * fit + dx;
    final fy = (b.top - mapViewBox[1]) * fit + dy;
    final fw = b.width * fit, fh = b.height * fit;
    if (fw <= 0 || fh <= 0) return;
    final zs = (math.min(_size.width / fw, _size.height / fh) * 0.85)
        .clamp(widget.minScale, widget.maxScale)
        .toDouble();
    final cx = fx + fw / 2, cy = fy + fh / 2;
    final c = _clamp(zs, _size.width / 2 - cx * zs, _size.height / 2 - cy * zs);
    _animateZoom(c.$1, c.$2, c.$3);
  }

  void _selectFromSearch(Province province) {
    widget.onProvinceTap?.call(province);
    if (widget.selectionMode != SelectionMode.none) {
      widget.onSelectionChange?.call(<String>[province.id]);
    }
    if (widget.showCallout) setState(() => _callout = _calloutFor(province));
    _zoomToProvince(province.id);
    _searchCtl.clear();
    _searchFocus.unfocus();
  }

  List<Province> get _searchResults {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return const <Province>[];
    return provinces
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.capital.toLowerCase().contains(q),
        )
        .take(6)
        .toList();
  }

  void _handleHover(Offset local) {
    final id = _hitTest(local)?.id;
    if (id == _hoveredId) return;
    setState(() => _hoveredId = id);
    widget.onProvinceHover?.call(id == null ? null : _provinceById(id));
    _retargetFills();
  }

  (double, double, double) _clamp(double s, double tx, double ty) {
    final scale = s.clamp(widget.minScale, widget.maxScale).toDouble();
    if (scale <= 1.0001) return (1.0, 0.0, 0.0);
    return (
      scale,
      tx.clamp(_size.width * (1 - scale), 0.0).toDouble(),
      ty.clamp(_size.height * (1 - scale), 0.0).toDouble(),
    );
  }

  void _animateZoom(double s, double tx, double ty) {
    final clamped = _clamp(s, tx, ty);
    if (!widget.animated) {
      setState(() {
        _scale = clamped.$1;
        _tx = clamped.$2;
        _ty = clamped.$3;
      });
      return;
    }
    _zFromS = _scale;
    _zFromX = _tx;
    _zFromY = _ty;
    _zToS = clamped.$1;
    _zToX = clamped.$2;
    _zToY = clamped.$3;
    _zoomCtl.forward(from: 0);
  }

  void _zoomBy(double factor) {
    final focal = Offset(_size.width / 2, _size.height / 2);
    _zoomAround(focal, _scale * factor);
  }

  void _zoomAround(Offset focal, double newScale) {
    final ratio = newScale / _scale;
    _animateZoom(
      newScale,
      focal.dx - (focal.dx - _tx) * ratio,
      focal.dy - (focal.dy - _ty) * ratio,
    );
  }

  void _handleDoubleTap(Offset focal) {
    if (!widget.zoomable) return;
    if (_scale > 1.5) {
      _animateZoom(1, 0, 0);
    } else {
      _zoomAround(focal, _doubleTapScale);
    }
  }

  void _onTap(Offset local) {
    if (!widget.zoomable) {
      _handleTap(local);
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastTapMs < _doubleTapMs &&
        (local - _lastTapPos).distance < 30) {
      _lastTapMs = 0;
      _handleDoubleTap(local);
    } else {
      _lastTapMs = now;
      _lastTapPos = local;
      _handleTap(local);
    }
  }

  Widget _buildSearch() {
    final results = _searchResults;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Stack(
            children: <Widget>[
              if (_query.isEmpty)
                IgnorePointer(
                  child: Text(
                    widget.searchPlaceholder,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ),
              EditableText(
                controller: _searchCtl,
                focusNode: _searchFocus,
                style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
                cursorColor: const Color(0xFF2563EB),
                backgroundCursorColor: const Color(0xFF94A3B8),
                onSubmitted: (_) {
                  final found = findProvinceByName(_query);
                  if (found != null) _selectFromSearch(found);
                },
              ),
            ],
          ),
        ),
        if (results.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (final p in results)
                  GestureDetector(
                    onTap: () => _selectFromSearch(p),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      color: const Color(0x00000000),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            p.name,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            p.region,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCallout(_CalloutData callout) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  callout.title,
                  style: const TextStyle(
                    color: Color(0xFFFFFFFF),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (callout.subtitle != null)
                  Text(
                    callout.subtitle!,
                    style: const TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 12,
                    ),
                  ),
                if (callout.value != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      callout.value!,
                      style: const TextStyle(
                        color: Color(0xFF93C5FD),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: 'Cerrar',
            child: GestureDetector(
              onTap: () => setState(() => _callout = null),
              child: const Padding(
                padding: EdgeInsets.only(left: 10),
                child: Text(
                  '✕',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.drillDown && _focused != null) {
      final province = getProvince(_focused!);
      if (province != null) {
        return MunicipalityMap(
          province: province,
          data: widget.municipalityData,
          colors: widget.colors,
          getMunicipalityStyle: widget.getMunicipalityStyle,
          messages: widget.municipalityMessages,
          strokeWidth: widget.strokeWidth,
          onBack: () => _setFocus(null),
          onMunicipalityTap: (m) => widget.onMunicipalityTap?.call(m, province),
        );
      }
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticsLabel,
      child: AspectRatio(
        aspectRatio: mapWidth / mapHeight,
        child: LayoutBuilder(
          builder: (context, constraints) {
            _size = Size(constraints.maxWidth, constraints.maxHeight);
            final map = MouseRegion(
              onHover: (event) => _handleHover(event.localPosition),
              onExit: (_) {
                if (_hoveredId == null) return;
                setState(() => _hoveredId = null);
                widget.onProvinceHover?.call(null);
                _retargetFills();
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                // The painter exposes one semantic button per province.
                excludeFromSemantics: true,
                onScaleStart: (d) {
                  _tapCandidate = true;
                  _downFocal = d.localFocalPoint;
                  if (widget.zoomable) {
                    _zoomCtl.stop();
                    _startScale = _scale;
                    _startTx = _tx;
                    _startTy = _ty;
                    _startFocal = d.localFocalPoint;
                  }
                },
                onScaleUpdate: (d) {
                  if ((d.scale - 1).abs() > 0.02 ||
                      (d.localFocalPoint - _downFocal).distance > 8) {
                    _tapCandidate = false;
                  }
                  if (!widget.zoomable) return;
                  final newScale = (_startScale * d.scale)
                      .clamp(widget.minScale, widget.maxScale)
                      .toDouble();
                  final childX = (_startFocal.dx - _startTx) / _startScale;
                  final childY = (_startFocal.dy - _startTy) / _startScale;
                  final f = d.localFocalPoint;
                  final clamped = _clamp(
                    newScale,
                    f.dx - childX * newScale,
                    f.dy - childY * newScale,
                  );
                  setState(() {
                    _scale = clamped.$1;
                    _tx = clamped.$2;
                    _ty = clamped.$3;
                  });
                },
                onScaleEnd: (_) {
                  if (_tapCandidate) _onTap(_downFocal);
                },
                child: AnimatedBuilder(
                  animation: _fade,
                  builder: (context, _) => CustomPaint(
                    size: _size,
                    painter: _MapPainter(
                      colors: widget.colors,
                      fromFills: _fromFills,
                      targetFills: _targetFills,
                      fade: _fade.value,
                      data: widget.data,
                      selected: widget.selectedProvinces.toSet(),
                      markers: widget.markers,
                      strokeWidth: widget.strokeWidth,
                      showLabels: widget.showLabels,
                      scale: _scale,
                      tx: _tx,
                      ty: _ty,
                      onActivate: _activate,
                      hoveredId: _hoveredId,
                      getProvinceStyle: widget.getProvinceStyle,
                    ),
                  ),
                ),
              ),
            );
            final domain = _domain;
            final callout = _callout;
            return Stack(
              children: <Widget>[
                Positioned.fill(child: map),
                if (widget.zoomable && widget.showZoomControls)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Column(
                      children: <Widget>[
                        _ZoomButton(
                          label: widget.messages.zoomIn,
                          symbol: '+',
                          onTap: () => _zoomBy(_buttonStep),
                        ),
                        const SizedBox(height: 8),
                        _ZoomButton(
                          label: widget.messages.zoomOut,
                          symbol: '−',
                          onTap: () => _zoomBy(1 / _buttonStep),
                        ),
                        const SizedBox(height: 8),
                        _ZoomButton(
                          label: widget.messages.resetZoom,
                          symbol: '⟲',
                          onTap: () => _animateZoom(1, 0, 0),
                        ),
                      ],
                    ),
                  ),
                if (widget.showLegend && domain != null)
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: MapLegend(
                      min: domain.min,
                      max: domain.max,
                      colorScale: widget.colorScale,
                      title: widget.legendTitle,
                    ),
                  ),
                if (widget.showCallout && callout != null)
                  Positioned(
                    left: 8,
                    right: 8,
                    bottom: 8,
                    child: _buildCallout(callout),
                  ),
                if (widget.showSearch)
                  Positioned(top: 8, left: 8, right: 8, child: _buildSearch()),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    required this.label,
    required this.symbol,
    required this.onTap,
  });

  final String label;
  final String symbol;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: Text(
            symbol,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({
    required this.colors,
    required this.fromFills,
    required this.targetFills,
    required this.fade,
    required this.data,
    required this.selected,
    required this.markers,
    required this.strokeWidth,
    required this.showLabels,
    required this.scale,
    required this.tx,
    required this.ty,
    required this.onActivate,
    required this.hoveredId,
    required this.getProvinceStyle,
  });

  final MapColors colors;
  final Map<String, Color> fromFills;
  final Map<String, Color> targetFills;
  final double fade;
  final Map<String, ProvinceData> data;
  final Set<String> selected;
  final List<MapMarker> markers;
  final double strokeWidth;
  final bool showLabels;
  final double scale;
  final double tx;
  final double ty;
  final void Function(Province province) onActivate;
  final String? hoveredId;
  final ProvinceStyleResolver? getProvinceStyle;

  Color _fillFor(String id) => Color.lerp(
    fromFills[id] ?? targetFills[id] ?? colors.defaultFill,
    targetFills[id] ?? colors.defaultFill,
    fade,
  )!;

  @override
  void paint(Canvas canvas, Size size) {
    final fit = math.min(size.width / mapWidth, size.height / mapHeight);
    canvas
      ..save()
      ..translate(tx, ty)
      ..scale(scale)
      ..translate(
        (size.width - mapWidth * fit) / 2,
        (size.height - mapHeight * fit) / 2,
      )
      ..scale(fit)
      ..translate(-mapViewBox[0], -mapViewBox[1]);

    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;

    for (final province in provinces) {
      final custom = getProvinceStyle?.call(
        province,
        ProvinceRenderState(
          hovered: hoveredId == province.id,
          selected: selected.contains(province.id),
          disabled: data[province.id]?.disabled ?? false,
          data: data[province.id],
        ),
      );
      fill.color = custom?.fill ?? _fillFor(province.id);
      stroke
        ..color = custom?.stroke ?? colors.defaultStroke
        ..strokeWidth = custom?.strokeWidth ?? strokeWidth;
      final path = _pathFor(province);
      canvas
        ..drawPath(path, fill)
        ..drawPath(path, stroke);
    }

    if (showLabels) {
      for (final province in provinces) {
        final label = TextPainter(
          text: TextSpan(
            text: province.abbr,
            style: TextStyle(
              color: colors.label,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        label.paint(
          canvas,
          Offset(
            province.labelX - label.width / 2,
            province.labelY - label.height / 2,
          ),
        );
        label.dispose();
      }
    }

    for (final marker in markers) {
      drawMarkerIcon(
        canvas,
        Offset(marker.x, marker.y),
        marker.icon,
        marker.size,
        marker.color ?? colors.markerFill,
        colors.markerStroke,
      );
    }
    canvas.restore();
  }

  /// One button per province, so screen readers can explore and select them.
  @override
  SemanticsBuilderCallback get semanticsBuilder => (Size size) {
    final fit = math.min(size.width / mapWidth, size.height / mapHeight);
    final effective = fit * scale;
    final originX =
        ((size.width - mapWidth * fit) / 2) * scale +
        tx -
        mapViewBox[0] * effective;
    final originY =
        ((size.height - mapHeight * fit) / 2) * scale +
        ty -
        mapViewBox[1] * effective;
    return <CustomPainterSemantics>[
      for (final province in provinces)
        _semanticsFor(province, effective, Offset(originX, originY)),
    ];
  };

  CustomPainterSemantics _semanticsFor(
    Province province,
    double scale,
    Offset origin,
  ) {
    final bounds = _pathFor(province).getBounds();
    final entry = data[province.id];
    final enabled = !(entry?.disabled ?? false);
    final detail = entry?.label ?? entry?.value?.toString();
    return CustomPainterSemantics(
      key: ValueKey<String>(province.id),
      rect: Rect.fromLTRB(
        bounds.left * scale + origin.dx,
        bounds.top * scale + origin.dy,
        bounds.right * scale + origin.dx,
        bounds.bottom * scale + origin.dy,
      ),
      properties: SemanticsProperties(
        label: '${province.name}, ${province.region}',
        value: detail,
        textDirection: TextDirection.ltr,
        button: true,
        enabled: enabled,
        selected: selected.contains(province.id),
        onTap: enabled ? () => onActivate(province) : null,
      ),
    );
  }

  @override
  bool shouldRebuildSemantics(_MapPainter old) =>
      old.data != data ||
      old.scale != scale ||
      old.tx != tx ||
      old.ty != ty ||
      !setEquals(old.selected, selected);

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.colors != colors ||
      old.hoveredId != hoveredId ||
      old.getProvinceStyle != getProvinceStyle ||
      old.fade != fade ||
      old.fromFills != fromFills ||
      old.targetFills != targetFills ||
      old.strokeWidth != strokeWidth ||
      old.showLabels != showLabels ||
      old.scale != scale ||
      old.tx != tx ||
      old.ty != ty ||
      old.markers != markers ||
      !setEquals(old.selected, selected);
}
