import 'package:flutter_test_project/routing/routes.dart';
import 'package:go_router/go_router.dart';

import '../features/map/map_screen.dart';

GoRouter router() => GoRouter(
  initialLocation: Routes.home,
  debugLogDiagnostics: true,
  routes: [
    GoRoute(
      path: Routes.home,
      builder: (context, state) => const MapScreen(),
    ),
  ],
);
