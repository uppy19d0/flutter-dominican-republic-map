## 1.7.1

- Add the demo GIF to the README (shown on pub.dev).

## 1.7.0

- Named palettes (`mapPalettes`: blue, teal, green, amber, rose, purple, indigo, slate); pass one as `colorScale: mapPalettes['amber']`.
- `colorByRegion(regionColors)` builds per-province data from a region → color map.
- The `MapTheme` object is unchanged; these add quick, consistent color options.

## 1.6.0

- New `MapTheme` with `MapTheme.light` and `MapTheme.dark` presets, passed as `theme:`. One value styles the whole UI (background, search, zoom, legend, callout, markers) and the default province fills and choropleth scale. `copyWith` to brand it; `colors`, `colorScale`, `getProvinceStyle` and `getMunicipalityStyle` still override it.
- Redesigned chrome: the callout is now a bottom sheet with a grab handle and a metric bar; zoom controls are one grouped pill with dividers and a soft shadow; the legend uses a smooth gradient with min/mid/max ticks; the search box has a leading icon and a clear button.
- Depth: a soft drop shadow under the island, a glow on the selected province in dark themes, and soft shadows under markers.
- `MunicipalityMap` follows the theme (light/dark) and highlights the selected municipality.
- `colors` and `colorScale` are now optional (`null` derives them from `theme`); existing code that sets them keeps working unchanged.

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
