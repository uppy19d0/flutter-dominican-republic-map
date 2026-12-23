# Contributing

Thanks for helping improve `dominican_republic_map`.

## Project layout

The package is organised in layers under `lib/src/`:

```
models/       Plain data types: Province, Municipality, MapMarker, colors, styles, messages.
data/         GENERATED datasets (single source of truth). Do not edit by hand.
geography/    Lookups over the data: getProvince, getProvinceMunicipalities, boundaries…
rendering/    Pure drawing logic: choropleth math and the marker-icon painter.
widgets/      Flutter widgets: DominicanRepublicMap, MunicipalityMap, MapLegend.
controller/   DominicanRepublicMapController (imperative API).
```

`lib/dominican_republic_map.dart` is the only public entry point; everything the
package exposes is re-exported there.

## Development

```sh
flutter pub get
flutter analyze        # must be clean
dart format .          # style gate (generated data excluded)
flutter test           # must pass
dart pub publish --dry-run
```

## Data

`lib/src/data/*.dart` is generated from the sibling repositories
`library-dominican-republic-map` (geometry) and `dominican-republic-geodata`
(municipality list). Regenerate — never hand-edit — with both cloned next to this one:

```sh
node tool/sync_data.mjs ../library-dominican-republic-map ../dominican-republic-geodata
```

## Pull requests

Every PR must pass the CI quality gates (analyze, format, test, package dry-run).
Keep changes focused, add tests for behaviour changes, and update `CHANGELOG.md`.
See [RELEASING.md](RELEASING.md) for the pub.dev release flow.
