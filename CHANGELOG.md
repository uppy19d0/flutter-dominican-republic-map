## 1.5.0

- First release from its own repository.
- Add `showLabels`, `MapColors.label` and `Province.labelX` / `labelY`.
- Info callout (`showCallout`), choropleth legend (`showLegend` + `MapLegend`), province search (`showSearch`), built-in marker icons (`MapMarkerIcon`) and an imperative `DominicanRepublicMapController` (select, drill, reset zoom, `zoomToProvince`).
- Province → municipality drill-down (`drillDown`): opens a province with its municipal polygons and the full municipality list, from the shared geodata and boundary sources. `MunicipalityMap`, `municipalityData`, `onMunicipalityTap`.
- Developer-controlled styling: `getProvinceStyle` and `getMunicipalityStyle` resolvers, on top of `colors` and `colorScale`.
- Smooth animations: selection color crossfade, animated zoom and double-tap to zoom, plus + / − / reset buttons (`animated`, `showZoomControls`).
- Expose each province as a semantic button so screen readers can select it.
- Fix a crash when only `valueMin` or `valueMax` was set and there was no data.
- Fix a crash when a province value was `NaN`.
- `findProvinceByName` also matches abbreviations and capitals; names win.

## 1.4.2

- Initial version, inside the `dominican-republic-map` repository. Never published to pub.dev.
