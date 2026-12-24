# dominican_republic_map

Interactive map of the 32 provinces of the Dominican Republic for Flutter. Drawn
natively with a `CustomPainter`, without a WebView, on Android, iOS, web and desktop.

Mapa interactivo de las 32 provincias de la República Dominicana para Flutter.

![Demo](https://raw.githubusercontent.com/uppy19d0/flutter-dominican-republic-map/main/assets/demo.gif)

## Install

```sh
flutter pub add dominican_republic_map
```

## Usage

```dart
import 'package:dominican_republic_map/dominican_republic_map.dart';

DominicanRepublicMap(
  showLabels: true,
  selectionMode: SelectionMode.multiple,
  selectedProvinces: selected,
  onSelectionChange: (ids) => setState(() => selected = ids),
  data: const {
    'DO-01': ProvinceData(value: 90, label: '90 proyectos'),
    'DO-25': ProvinceData(value: 40),
  },
  colors: const MapColors(selectedFill: Color(0xFF047857)),
)
```

See [`example/`](https://github.com/uppy19d0/flutter-dominican-republic-map/tree/main/example)
for a complete page. Run `flutter create .` inside it once to add the platform folders.

## Theming

Pass a `theme` for a cohesive, professional look out of the box. Two presets are
provided; `copyWith` brands them, and `colors` / `colorScale` / `getProvinceStyle`
still override the theme per province.

```dart
DominicanRepublicMap(
  theme: MapTheme.dark, // or MapTheme.light (default)
  data: data,
  showLegend: true,
  showSearch: true,
)

// Brand it:
final brand = MapTheme.light.copyWith(
  accent: const Color(0xFF047857),
  colorScale: const [Color(0xFFD1FAE5), Color(0xFF10B981), Color(0xFF065F46)],
);
```

The theme drives the background, the bottom-sheet callout, the zoom pill, the
legend, the search box and marker colors, plus the default province fills.

## Options

| Parameter | Purpose |
| --- | --- |
| `selectionMode`, `selectedProvinces`, `onSelectionChange` | Controlled selection: `none`, `single` or `multiple` |
| `data` | `ProvinceData` by province id: value, fills, `disabled`, label |
| `theme` | `MapTheme` preset (`light` / `dark`) that styles the whole UI |
| `colorScale`, `valueMin`, `valueMax` | Choropleth colors for numeric values (override the theme) |
| `colors` | Low-level palette (`MapColors`) override |
| `showLabels` | Province abbreviations on the map |
| `showCallout` | Info card on tap (default true) |
| `showLegend`, `legendTitle` | Choropleth legend overlay |
| `showSearch`, `searchPlaceholder` | Search provinces by name |
| `controller` | `DominicanRepublicMapController`: select, zoom-to-province, reset |
| markers' `icon` | Built-in `MapMarkerIcon` (pin, hospital, school…) |
| `drillDown` | Open a province's municipalities on tap |
| `municipalityData`, `onMunicipalityTap` | Values by municipality id, and the tap event |
| `getProvinceStyle`, `getMunicipalityStyle` | Resolvers to fully control the look |
| `animated` | Crossfade colors and animate zoom (default true) |
| `showZoomControls` | Show + / − / reset buttons (default true) |
| `markers`, `onMarkerTap` | Points in map coordinates (`MapMarker`) |
| `onProvinceTap`, `onProvinceHover` | Province events; hover sends `null` on exit |
| `zoomable`, `minScale`, `maxScale` | Pinch zoom, pan and double-tap to zoom |

Fill priority: disabled, selected, hover, per-province `fill`, choropleth, default.

Helpers: `provinces`, `getProvince`, `findProvinceByName` (ignores accents and case),
`getProvincesByRegion`, `regions`.

Municipalities (`drillDown: true`): tapping a province opens its municipal polygons
and the full list, sharing ids with
[dominican-republic-geodata](https://github.com/uppy19d0/dominican-republic-geodata).
Peravia uses its attributed HDX supplement; a few municipalities appear in the list only.

Not included: custom GeoJSON, built-in popups and marker icons.

## Related packages

- [dominican-republic-map](https://github.com/uppy19d0/library-dominican-republic-map): React and Web Components. Source of the province geometry.
- [react-native-dominican-republic-map](https://github.com/uppy19d0/react-native-dominican-republic-map): React Native.

## Maintenance

`lib/src/data/provinces_data.dart` is generated. To update it, with the web repository
cloned next to this one:

```sh
node tool/sync_data.mjs ../library-dominican-republic-map ../dominican-republic-geodata
```

That regenerates the provinces, the municipality list and the boundary polygons.

Release steps are in [RELEASING.md](https://github.com/uppy19d0/flutter-dominican-republic-map/blob/main/RELEASING.md).

## License

MIT © Luis Aneuris Tavarez De Jesus
