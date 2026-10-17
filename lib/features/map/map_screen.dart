import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/weather/data/weather_repository.dart';
import 'package:provider/provider.dart';

import '../poi/data/poi_repository.dart';
import '../shadow/data/shade_service.dart';
import 'view_models/home_view_model.dart';
import 'widgets/sun_map.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => HomeViewModel(
        poiRepository: context.read<PoiRepository>(),
        shadeService: context.read<ShadeService>(),
        weatherRepository: context.read<WeatherRepository>()
      ),
      child: const Scaffold(body: SunMap()),
    );
  }
}