import 'package:flutter/widgets.dart';
import 'package:path_drawing/path_drawing.dart';

import '../models/models.dart';

final Map<String, Path> _iconPaths = <String, Path>{};
Path _p(String d) => _iconPaths.putIfAbsent(d, () => parseSvgPathData(d));

/// Draws a built-in marker glyph centered on [center], mirroring the web/React
/// Native icon set. Geometry is in a ~34-unit box, scaled by [size].
void drawMarkerIcon(
  Canvas canvas,
  Offset center,
  MapMarkerIcon icon,
  double size,
  Color fill,
  Color stroke, {
  bool shadow = false,
}) {
  if (shadow) {
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(0, size * 0.95),
        width: size * 1.7,
        height: size * 0.75,
      ),
      Paint()
        ..color = const Color(0x4D0F172A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
  }
  if (icon == MapMarkerIcon.dot) {
    canvas.drawCircle(center, size, Paint()..color = fill);
    canvas.drawCircle(
      center,
      size,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = stroke,
    );
    return;
  }

  canvas
    ..save()
    ..translate(center.dx, center.dy)
    ..scale(size / 12);

  final f = Paint()
    ..color = fill
    ..style = PaintingStyle.fill;
  final sf = Paint()
    ..color = stroke
    ..style = PaintingStyle.fill;
  final st = Paint()
    ..color = stroke
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round;

  void stroked(String d, double sw) {
    final path = _p(d);
    canvas.drawPath(path, f);
    st.strokeWidth = sw;
    canvas.drawPath(path, st);
  }

  switch (icon) {
    case MapMarkerIcon.pin:
      stroked(
        'M0 -15C-7.7 -15 -14 -8.7 -14 -1c0 10.2 14 21 14 21S14 9.2 14 -1C14 -8.7 7.7 -15 0 -15Z',
        2,
      );
      canvas.drawCircle(const Offset(0, -1), 4.4, sf);
      break;
    case MapMarkerIcon.car:
      stroked('M-16 0h3.3l3-7.5H8.8L12.5 0H16v8H-16V0Z', 2);
      canvas.drawPath(_p('M-7 -5h5v5h-7l2-5Zm7 0h7l2.3 5H0v-5Z'), sf);
      canvas.drawCircle(const Offset(-9, 8), 3.1, sf);
      canvas.drawCircle(const Offset(9, 8), 3.1, sf);
      break;
    case MapMarkerIcon.pickup:
    case MapMarkerIcon.truck:
      stroked('M-17 -6H2v13h-19V-6Zm19 3h8l7 7v3H2V-3Z', 2);
      canvas.drawPath(_p('M5 -1h4l3.8 4H5v-4Z'), sf);
      canvas.drawCircle(const Offset(-10, 8), 3.1, sf);
      canvas.drawCircle(const Offset(10, 8), 3.1, sf);
      break;
    case MapMarkerIcon.people:
      for (final c in const <Offset>[Offset(-7, -7), Offset(8, -6)]) {
        canvas.drawCircle(c, c.dx < 0 ? 4.6 : 4.1, f);
        canvas.drawCircle(c, c.dx < 0 ? 4.6 : 4.1, st..strokeWidth = 2);
      }
      stroked(
        'M-16 10c1.4-7.3 5-10.8 9-10.8S0.7 2.7 2 10H-16Zm0 0h31c-1.1-6.2-3.9-9.2-7.2-9.2-2.4 0-4.5 1.5-5.8 4.5',
        2,
      );
      break;
    case MapMarkerIcon.building:
    case MapMarkerIcon.school:
      if (icon == MapMarkerIcon.school) {
        st.strokeWidth = 2.2;
        canvas.drawPath(_p('M-16 -7L0 -15 16 -7'), st);
      }
      final rect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-13, -10, 26, 24),
        const Radius.circular(2),
      );
      canvas
        ..drawRRect(rect, f)
        ..drawRRect(rect, st..strokeWidth = 2)
        ..drawPath(
          _p('M-7 -4h4v4h-4v-4Zm10 0h4v4H3v-4ZM-7 6h4v4h-4V6Zm10 0h4v4H3V6Z'),
          sf,
        );
      break;
    case MapMarkerIcon.hospital:
      final rect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-13, -13, 26, 26),
        const Radius.circular(4),
      );
      canvas
        ..drawRRect(rect, f)
        ..drawRRect(rect, st..strokeWidth = 2)
        ..drawPath(_p('M-2 -8h4v6h6v4H2v6h-4V2h-6v-4h6v-6Z'), sf);
      break;
    case MapMarkerIcon.shield:
      stroked(
        'M0 -15 13 -10v8c0 8-5.1 14.2-13 18C-7.9 12.2-13 6-13-2v-8L0-15Z',
        2,
      );
      break;
    case MapMarkerIcon.warning:
      stroked('M0 -15 16 13h-32L0-15Z', 2);
      canvas.drawPath(_p('M-1.5 -5h3v9h-3v-9Zm0 12h3v3h-3V7Z'), sf);
      break;
    case MapMarkerIcon.dot:
      break;
  }
  canvas.restore();
}
