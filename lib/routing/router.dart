import 'package:flutter_test_project/features/auth/data/auth_repository.dart';
import 'package:flutter_test_project/features/favourite/data/favourites_repository.dart';
import 'package:flutter_test_project/features/map/ui/view_models/home_view_model.dart';
import 'package:flutter_test_project/features/poi/data/poi_repository.dart';
import 'package:flutter_test_project/features/poi_with_status/domain/filter_pois_use_case.dart';
import 'package:flutter_test_project/features/poi_with_status/domain/get_pois_with_status_use_case.dart';
import 'package:flutter_test_project/features/shadow/data/shade_service.dart';
import 'package:flutter_test_project/features/weather/data/weather_repository.dart';
import 'package:flutter_test_project/routing/routes.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../features/map/map_screen.dart';

GoRouter router() => GoRouter(
  initialLocation: Routes.home,
  debugLogDiagnostics: true,
  routes: [
    GoRoute(
      path: Routes.home,
      builder: (context, state) => ChangeNotifierProvider(
        create: (context) => HomeViewModel(
          poiRepository: context.read<PoiRepository>(),
          shadeService: context.read<ShadeService>(),
          weatherRepository: context.read<WeatherRepository>(),
          authRepository: context.read<AuthRepository>(),
          favouritesRepository: context.read<FavouritesRepository>(),
          filterPois: context.read<FilterPoisUseCase>(),
          getPoisWithStatus: context.read<GetPoisWithStatusUseCase>(),
        ),
        child: const MapScreen(),
      ),
    ),
  ],
);
