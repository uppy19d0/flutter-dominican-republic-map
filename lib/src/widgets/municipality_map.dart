import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:path_drawing/path_drawing.dart';

import '../models/models.dart';
import '../geography/municipalities.dart';

final Map<String, Path> _muniPathCache = <String, Path>{};
Path _pathFor(MunicipalityBoundary b) =>
    _muniPathCache.putIfAbsent(b.id, () => parseSvgPathData(b.path));

/// Province detail: the municipal polygons plus the full municipality list.
///
/// Rendered by [DominicanRepublicMap] when `drillDown` is on, or usable on its
/// own. Selection is reported through [onMunicipalityTap].
class MunicipalityMap extends StatefulWidget {
  const MunicipalityMap({
    super.key,
    required this.province,
    required this.onBack,
    this.data = const <String, MunicipalityData>{},
    this.colors = const MapColors(),
    this.getMunicipalityStyle,
    this.messages = const MunicipalityMessages(),
    this.strokeWidth = 0.6,
    this.onMunicipalityTap,
  });

  final Province province;
  final VoidCallback onBack;
  final Map<String, MunicipalityData> data;
  final MapColors colors;
  final MunicipalityStyleResolver? getMunicipalityStyle;
  final MunicipalityMessages messages;
  final double strokeWidth;
  final void Function(Municipality municipality)? onMunicipalityTap;

  @override
  State<MunicipalityMap> createState() => _MunicipalityMapState();
}

class _MunicipalityMapState extends State<MunicipalityMap> {
  String? _selectedId;

  List<MunicipalityBoundary> get _boundaries =>
      getProvinceBoundaries(widget.province.id);
  List<Municipality> get _municipalities =>
      getProvinceMunicipalities(widget.province.id);

  void _select(Municipality municipality) {
    setState(() => _selectedId = municipality.id);
    widget.onMunicipalityTap?.call(municipality);
  }

  Municipality? _municipalityOf(String id) {
    for (final m in _municipalities) {
      if (m.id == id) return m;
    }
    return null;
  }

  void _handleTap(Offset local, Size size, Rect bounds) {
    final scale = math.min(
      size.width / bounds.width,
      size.height / bounds.height,
    );
    final dx = (size.width - bounds.width * scale) / 2;
    final dy = (size.height - bounds.height * scale) / 2;
    final point = Offset(
      (local.dx - dx) / scale + bounds.left,
      (local.dy - dy) / scale + bounds.top,
    );
    for (final boundary in _boundaries.reversed) {
      if (_pathFor(boundary).contains(point)) {
        final municipality = _municipalityOf(boundary.id);
        if (municipality != null) _select(municipality);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final boundaries = _boundaries;
    final municipalities = _municipalities;
    final missing = getMissingMunicipalities(widget.province.id)
        .map((m) => m.id)
        .toSet();
    final bounds = getMunicipalityBounds(boundaries);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Semantics(
              button: true,
              label: widget.messages.back,
              child: GestureDetector(
                onTap: widget.onBack,
                child: Padding(
                  padding: const EdgeInsets.only(right: 10, top: 4, bottom: 4),
                  child: Text(
                    widget.messages.back,
                    style: const TextStyle(
                      color: Color(0xFF2563EB),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                widget.province.name,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${municipalities.length}',
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 6),
          child: Text(
            widget.messages.instruction,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
          ),
        ),
        if (boundaries.isNotEmpty)
          Expanded(
            flex: 3,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, constraints.maxHeight);
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) =>
                      _handleTap(details.localPosition, size, bounds),
                  child: CustomPaint(
                    size: size,
                    painter: _MuniPainter(
                      boundaries: boundaries,
                      bounds: bounds,
                      selectedId: _selectedId,
                      data: widget.data,
                      colors: widget.colors,
                      strokeWidth: widget.strokeWidth,
                      getMunicipalityStyle: widget.getMunicipalityStyle,
                      municipalityOf: _municipalityOf,
                    ),
                  ),
                );
              },
            ),
          ),
        Expanded(
          flex: 2,
          child: ListView.builder(
            itemCount: municipalities.length,
            itemBuilder: (context, index) {
              final municipality = municipalities[index];
              final entry = widget.data[municipality.id];
              final selected = municipality.id == _selectedId;
              final meta =
                  entry?.label ??
                  entry?.value?.toString() ??
                  (missing.contains(municipality.id)
                      ? widget.messages.missing
                      : '');
              return GestureDetector(
                onTap: () => _select(municipality),
                child: Container(
                  color: selected
                      ? widget.colors.selectedFill.withAlpha(31)
                      : const Color(0x00000000),
                  padding: const EdgeInsets.symmetric(
                    vertical: 9,
                    horizontal: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          municipality.isMain
                              ? '${municipality.name} ★'
                              : municipality.name,
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Text(
                        meta,
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            getBoundaryAttribution(widget.province.id),
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 9),
          ),
        ),
      ],
    );
  }
}

class _MuniPainter extends CustomPainter {
  _MuniPainter({
    required this.boundaries,
    required this.bounds,
    required this.selectedId,
    required this.data,
    required this.colors,
    required this.strokeWidth,
    required this.getMunicipalityStyle,
    required this.municipalityOf,
  });

  final List<MunicipalityBoundary> boundaries;
  final Rect bounds;
  final String? selectedId;
  final Map<String, MunicipalityData> data;
  final MapColors colors;
  final double strokeWidth;
  final MunicipalityStyleResolver? getMunicipalityStyle;
  final Municipality? Function(String id) municipalityOf;

  Color _fillFor(MunicipalityBoundary boundary, bool selected) {
    final entry = data[boundary.id];
    final municipality = municipalityOf(boundary.id);
    final custom = municipality == null
        ? null
        : getMunicipalityStyle?.call(municipality, selected, entry);
    if (custom?.fill != null) return custom!.fill!;
    if (selected) return entry?.selectedFill ?? colors.selectedFill;
    return entry?.fill ?? colors.defaultFill;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / bounds.width,
      size.height / bounds.height,
    );
    canvas
      ..save()
      ..translate(
        (size.width - bounds.width * scale) / 2,
        (size.height - bounds.height * scale) / 2,
      )
      ..scale(scale)
      ..translate(-bounds.left, -bounds.top);

    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth / scale
      ..strokeJoin = StrokeJoin.round
      ..color = colors.defaultStroke;

    for (final boundary in boundaries) {
      fill.color = _fillFor(boundary, boundary.id == selectedId);
      final path = _pathFor(boundary);
      canvas
        ..drawPath(path, fill)
        ..drawPath(path, stroke);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MuniPainter old) =>
      old.selectedId != selectedId ||
      old.data != data ||
      old.colors != colors ||
      old.boundaries != boundaries;
}
