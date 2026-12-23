import 'dart:ui' show Rect;

import '../data/municipalities_data.dart';
import '../data/municipality_boundaries_data.dart';
import '../models/models.dart';

Map<String, List<T>> _groupBy<T>(List<T> items, String Function(T) key) {
  final map = <String, List<T>>{};
  for (final item in items) {
    (map[key(item)] ??= <T>[]).add(item);
  }
  return map;
}

final Map<String, List<Municipality>> _byProvince = _groupBy(
  municipalities,
  (m) => m.provinceId,
);
final Map<String, List<MunicipalityBoundary>> _boundariesByProvince = _groupBy(
  municipalityBoundaries,
  (b) => b.provinceId,
);
final Map<String, Municipality> _byId = <String, Municipality>{
  for (final m in municipalities) m.id: m,
};

bool isMunicipalityId(String id) => _byId.containsKey(id);

Municipality? getMunicipality(String id) => _byId[id];

/// All municipalities of a province (`DO-25`), cabecera first.
List<Municipality> getProvinceMunicipalities(String provinceId) =>
    _byProvince[provinceId] ?? const <Municipality>[];

Municipality? getProvinceMainMunicipality(String provinceId) {
  for (final m in getProvinceMunicipalities(provinceId)) {
    if (m.isMain) return m;
  }
  return null;
}

/// Municipal boundary polygons of a province (Peravia uses its HDX supplement).
List<MunicipalityBoundary> getProvinceBoundaries(String provinceId) =>
    _boundariesByProvince[provinceId] ?? const <MunicipalityBoundary>[];

/// Municipalities of a province that have no boundary polygon (list only).
List<Municipality> getMissingMunicipalities(String provinceId) {
  final drawn = getProvinceBoundaries(provinceId).map((b) => b.id).toSet();
  return getProvinceMunicipalities(provinceId)
      .where((m) => !drawn.contains(m.id))
      .toList();
}

String getBoundaryAttribution(String provinceId) => provinceId == 'DO-17'
    ? 'HDX / OCHA COD-AB DOM v01 · CC BY-IGO. No es un límite legal actualizado.'
    : 'geoBoundaries / Caribbean GeoPortal · 2020 · CC BY 4.0. Geometría simplificada; no es un límite legal actualizado.';

/// A rectangle fitting the given boundaries, with a little padding.
Rect getMunicipalityBounds(List<MunicipalityBoundary> boundaries) {
  if (boundaries.isEmpty) return const Rect.fromLTRB(0, 0, 1, 1);
  var minX = double.infinity, minY = double.infinity;
  var maxX = double.negativeInfinity, maxY = double.negativeInfinity;
  for (final b in boundaries) {
    if (b.bounds[0] < minX) minX = b.bounds[0];
    if (b.bounds[1] < minY) minY = b.bounds[1];
    if (b.bounds[2] > maxX) maxX = b.bounds[2];
    if (b.bounds[3] > maxY) maxY = b.bounds[3];
  }
  final pad = (maxX - minX > maxY - minY ? maxX - minX : maxY - minY) * 0.06;
  return Rect.fromLTRB(minX - pad, minY - pad, maxX + pad, maxY + pad);
}
