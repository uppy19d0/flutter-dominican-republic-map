/// Interactive Dominican Republic province map for Flutter.
library dominican_republic_map;

export 'src/colors.dart'
    show
        defaultColorScale,
        interpolateColor,
        parseHexColor,
        resolveDataDomain,
        resolveProvinceFill,
        toggleSelection;
export 'src/data/provinces_data.dart'
    show mapHeight, mapName, mapNameEs, mapViewBox, mapWidth, provinces;
export 'src/controller.dart' show DominicanRepublicMapController;
export 'src/dominican_republic_map.dart' show DominicanRepublicMap, MapZoomMessages;
export 'src/map_legend.dart' show MapLegend;
export 'src/municipality_map.dart' show MunicipalityMap;
export 'src/data/municipalities_data.dart' show municipalities;
export 'src/municipalities.dart'
    show
        getBoundaryAttribution,
        getMissingMunicipalities,
        getMunicipality,
        getMunicipalityBounds,
        getProvinceBoundaries,
        getProvinceMainMunicipality,
        getProvinceMunicipalities,
        isMunicipalityId;
export 'src/models.dart';
export 'src/provinces.dart'
    show findProvinceByName, getProvince, getProvincesByRegion, provinceIds, regions;
