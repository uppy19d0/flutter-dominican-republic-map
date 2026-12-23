/// Imperative controller for [DominicanRepublicMap].
///
/// Create one, pass it as `controller:`, and call its methods from your code.
/// It is attached while the map is mounted.
class DominicanRepublicMapController {
  void Function(List<String> ids)? _setSelection;
  void Function(String id)? _openProvince;
  void Function()? _close;
  void Function()? _resetZoom;
  void Function(String id)? _zoomToProvince;

  bool get isAttached => _setSelection != null;

  void selectProvince(String id) => _setSelection?.call(<String>[id]);
  void setSelection(List<String> ids) => _setSelection?.call(ids);
  void clearSelection() => _setSelection?.call(const <String>[]);
  void openProvince(String id) => _openProvince?.call(id);
  void close() => _close?.call();
  void resetZoom() => _resetZoom?.call();
  void zoomToProvince(String id) => _zoomToProvince?.call(id);

  void attach({
    required void Function(List<String> ids) setSelection,
    required void Function(String id) openProvince,
    required void Function() close,
    required void Function() resetZoom,
    required void Function(String id) zoomToProvince,
  }) {
    _setSelection = setSelection;
    _openProvince = openProvince;
    _close = close;
    _resetZoom = resetZoom;
    _zoomToProvince = zoomToProvince;
  }

  void detach() {
    _setSelection = null;
    _openProvince = null;
    _close = null;
    _resetZoom = null;
    _zoomToProvince = null;
  }
}
