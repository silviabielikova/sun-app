import 'package:sun_app/features/auth/data/auth_repository.dart';
import 'package:sun_app/features/favourite/data/favourites_repository.dart';
import 'package:sun_app/features/map/ui/view_models/home_view_model.dart';
import 'package:sun_app/features/poi_with_status/domain/filter_pois_use_case.dart';
import 'package:sun_app/features/poi_with_status/domain/get_pois_with_status_use_case.dart';
import 'package:sun_app/features/shadow/data/shade_service.dart';
import 'package:sun_app/features/weather/data/weather_repository.dart';
import 'package:sun_app/routing/routes.dart';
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
          shadeService: context.read<ShadeService>(),
          weatherRepository: context.read<WeatherRepository>(),
          authRepository: context.read<AuthRepository>(),
          favouritesRepository: context.read<FavouritesRepository>(),
          filterPois: context.read<FilterPoisUseCase>(),
          getPoisWithStatus: context.read<GetPoisWithStatusUseCase>(),
        ),
        builder: (context, _) => MapScreen(
          viewModel: context.read<HomeViewModel>(),
        ),
      ),

    ),
  ],
);
