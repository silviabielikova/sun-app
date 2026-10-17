import 'package:flutter_test_project/core/config/constants.dart';
import 'package:flutter_test_project/features/poi/data/osm/overpass_poi_repository.dart';
import 'package:flutter_test_project/features/poi/data/osm/overpass_service.dart';
import 'package:flutter_test_project/features/weather/data/weather_repository.dart';
import 'package:flutter_test_project/features/weather/data/yr_service.dart';
import 'package:flutter_test_project/features/weather/data/yr_weather_repository.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../features/poi/data/poi_repository.dart';
import '../../features/shadow/data/my_shade_service.dart';
import '../../features/shadow/data/shade_service.dart';

List<SingleChildWidget> get providers => [
  Provider<ShadeService>(
    create: (_) => MyShadeService(baseUrl: shadowServerBaseUrl),
  ),
  Provider<PoiRepository>(
    create: (_) =>
        OverpassPoiRepository(service: OverpassService(apiUrl: overpassApiUrl)),
  ),
  Provider<WeatherRepository>(create: (_) => YrWeatherRepository(service: YrService(userAgent: userAgent)))
];
