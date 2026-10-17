/// Backend serving shadow tiles and shade queries.
/// NOTE: 10.0.2.2 = Android emulator alias for host localhost, for iOS
/// use "localhost" instead.

const String shadowServerBaseUrl = "http://10.0.2.2:8000/";
const int shadowTileSize = 256;

const String basemapTilesUrl = "https://tiles.openfreemap.org/styles/positron";

const String overpassApiUrl = "http://10.0.2.2:12345/api/interpreter";

const String userAgent = "MyTestSunApp/1.0 567795@mail.muni.cz";

const double targetLat = 49.1951;
const double targetLon = 16.606;