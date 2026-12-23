/// Interactive Dominican Republic province + municipality map for Flutter.
library;

// Models (entities, value objects, enums, messages).
export 'src/models/models.dart';
export 'src/models/map_theme.dart' show MapTheme;

// Data (generated single source of truth).
export 'src/data/provinces_data.dart'
    show mapHeight, mapName, mapNameEs, mapViewBox, mapWidth, provinces;
export 'src/data/municipalities_data.dart' show municipalities;

// Geography (lookups over the data).
export 'src/geography/provinces.dart'
    show
        findProvinceByName,
        getProvince,
        getProvincesByRegion,
        provinceIds,
        regions;
export 'src/geography/municipalities.dart'
    show
        getBoundaryAttribution,
        getMissingMunicipalities,
        getMunicipality,
        getMunicipalityBounds,
        getProvinceBoundaries,
        getProvinceMainMunicipality,
        getProvinceMunicipalities,
        isMunicipalityId;

// Rendering (choropleth math, palettes, region coloring).
export 'src/rendering/palettes.dart' show colorByRegion, mapPalettes;
export 'src/rendering/choropleth.dart'
    show
        defaultColorScale,
        interpolateColor,
        parseHexColor,
        resolveDataDomain,
        resolveProvinceFill,
        toggleSelection;

// Presentation (widgets).
export 'src/widgets/dominican_republic_map.dart'
    show DominicanRepublicMap, MapZoomMessages;
export 'src/widgets/municipality_map.dart' show MunicipalityMap;
export 'src/widgets/map_legend.dart' show MapLegend;

// Controller.
export 'src/controller/map_controller.dart' show DominicanRepublicMapController;
