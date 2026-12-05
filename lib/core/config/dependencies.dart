import 'package:flutter_test_project/core/config/constants.dart';
import 'package:flutter_test_project/core/config/env.dart';
import 'package:flutter_test_project/features/geo_search/data/geocoding_service.dart';
import 'package:flutter_test_project/features/geo_search/data/photon_geocoding_service.dart';
import 'package:flutter_test_project/features/poi/data/osm/overpass_poi_repository.dart';
import 'package:flutter_test_project/features/poi/data/osm/overpass_service.dart';
import 'package:flutter_test_project/features/weather/data/mock_weather_repository.dart';
import 'package:flutter_test_project/features/weather/data/weather_repository.dart';
import 'package:flutter_test_project/features/weather/data/yr_service.dart';
import 'package:flutter_test_project/features/weather/data/yr_weather_repository.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/data/supabase_auth_repository.dart';
import '../../features/favourite/data/favourites_repository.dart';
import '../../features/favourite/data/supabase_favourites_repository.dart';
import '../../features/poi/data/poi_repository.dart';
import '../../features/poi_with_status/domain/filter_pois_use_case.dart';
import '../../features/poi_with_status/domain/get_pois_with_status_use_case.dart';
import '../../features/shadow/data/my_shade_service.dart';
import '../../features/shadow/data/shade_service.dart';

List<SingleChildWidget> get providers => [
  // services, repositories

  //TODO: use for more repositories/services
  Provider<http.Client>(
    create: (_) => http.Client(),
    dispose: (_, client) => client.close(),
  ),
  Provider<ShadeService>(
    create: (context) => MyShadeService(
      baseUrl: Env.shadowServerBaseUrl,
      client: context.read<http.Client>(),
    ),
  ),
  Provider<PoiRepository>(
    create: (_) => OverpassPoiRepository(
      service: OverpassService(apiUrl: Env.overpassApiUrl),
    ),
  ),
  Provider<WeatherRepository>(
    create: (_) => MockWeatherRepository(),
  ),
  Provider<AuthRepository>(
    create: (_) => SupabaseAuthRepository(Supabase.instance.client.auth),
  ),
  Provider<FavouritesRepository>(
    create: (context) => SupabaseFavouritesRepository(
      client: Supabase.instance.client,
      authRepository: context.read<AuthRepository>(),
    ),
  ),
  Provider<GeocodingService>(
    create: (_) => PhotonGeocodingService(baseUrl: "https://photon.komoot.io/"),
  ),

  // use cases
  Provider<FilterPoisUseCase>(create: (_) => FilterPoisUseCase()),
  Provider<GetPoisWithStatusUseCase>(
    create: (context) => GetPoisWithStatusUseCase(
      poiRepository: context.read<PoiRepository>(),
      shadeService: context.read<ShadeService>(),
      favouritesRepository: context.read<FavouritesRepository>(),
    ),
  ),
];
