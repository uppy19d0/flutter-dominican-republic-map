import '../data/provinces_data.dart';
import '../models/models.dart';

final Map<String, Province> _byId = <String, Province>{
  for (final p in provinces) p.id: p,
};

final List<String> provinceIds = provinces.map((p) => p.id).toList();

final List<String> regions =
    (provinces.map((p) => p.region).toSet().toList()..sort());

/// Returns the province with [id] (for example `DO-01`), or null.
Province? getProvince(String id) => _byId[id];

String _normalize(String value) {
  const from = 'áàäâãéèëêíìïîóòöôõúùüûñç';
  const to = 'aaaaaeeeeiiiiooooouuuunc';
  final buffer = StringBuffer();
  for (final rune in value.toLowerCase().trim().runes) {
    final char = String.fromCharCode(rune);
    final index = from.indexOf(char);
    buffer.write(index >= 0 ? to[index] : char);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ');
}

List<Province> getProvincesByRegion(String region) {
  final target = _normalize(region);
  return provinces.where((p) => _normalize(p.region) == target).toList();
}

/// Accent- and case-insensitive lookup by province name, abbreviation or
/// capital, like the npm package.
Province? findProvinceByName(String name) {
  final target = _normalize(name);
  for (final p in provinces) {
    if (_normalize(p.name) == target) return p;
  }
  // Names win over capitals: "Santo Domingo" is a province and also the capital
  // of the Distrito Nacional.
  for (final p in provinces) {
    if (_normalize(p.abbr) == target || _normalize(p.capital) == target) {
      return p;
    }
  }
  return null;
}
