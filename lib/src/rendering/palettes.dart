import 'dart:ui' show Color;

import '../data/provinces_data.dart' show provinces;
import '../models/models.dart' show ProvinceData;

/// Built-in sequential color scales (low → high), selectable by name.
///
/// Pass one as the map's `colorScale`, for example
/// `colorScale: mapPalettes['amber']`.
const Map<String, List<Color>> mapPalettes = <String, List<Color>>{
  'blue': <Color>[
    Color(0xFFDBEAFE),
    Color(0xFF93C5FD),
    Color(0xFF3B82F6),
    Color(0xFF1D4ED8),
    Color(0xFF1E3A8A),
  ],
  'teal': <Color>[
    Color(0xFFCCFBF1),
    Color(0xFF5EEAD4),
    Color(0xFF14B8A6),
    Color(0xFF0F766E),
    Color(0xFF134E4A),
  ],
  'green': <Color>[
    Color(0xFFDCFCE7),
    Color(0xFF86EFAC),
    Color(0xFF22C55E),
    Color(0xFF15803D),
    Color(0xFF14532D),
  ],
  'amber': <Color>[
    Color(0xFFFEF3C7),
    Color(0xFFFCD34D),
    Color(0xFFF59E0B),
    Color(0xFFB45309),
    Color(0xFF78350F),
  ],
  'rose': <Color>[
    Color(0xFFFFE4E6),
    Color(0xFFFDA4AF),
    Color(0xFFF43F5E),
    Color(0xFFBE123C),
    Color(0xFF881337),
  ],
  'purple': <Color>[
    Color(0xFFF3E8FF),
    Color(0xFFD8B4FE),
    Color(0xFFA855F7),
    Color(0xFF7E22CE),
    Color(0xFF581C87),
  ],
  'indigo': <Color>[
    Color(0xFFE0E7FF),
    Color(0xFFA5B4FC),
    Color(0xFF6366F1),
    Color(0xFF4338CA),
    Color(0xFF312E81),
  ],
  'slate': <Color>[
    Color(0xFFF1F5F9),
    Color(0xFFCBD5E1),
    Color(0xFF94A3B8),
    Color(0xFF475569),
    Color(0xFF1E293B),
  ],
};

/// Builds per-province data from a region → color map. Regions use the
/// `region` field of the provinces (for example `'Cibao Norte'`, `'Ozama'`).
/// Provinces whose region is not in the map are left out.
///
/// ```dart
/// data: colorByRegion({'Cibao Norte': Color(0xFF2563EB), 'Ozama': Color(0xFFF59E0B)}),
/// ```
Map<String, ProvinceData> colorByRegion(Map<String, Color> regionColors) {
  final result = <String, ProvinceData>{};
  for (final province in provinces) {
    final color = regionColors[province.region];
    if (color != null) result[province.id] = ProvinceData(fill: color);
  }
  return result;
}
