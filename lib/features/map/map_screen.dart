import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/map/providers/sun_map_provider.dart';
import 'package:provider/provider.dart';

import '../../core/config/constants.dart';
import '../poi/data/osm/overpass_poi_repository.dart';
import '../poi/data/osm/overpass_service.dart';
import '../shadow/data/my_shade_service.dart';
import 'widgets/sun_map.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SunMapProvider(
        poiRepository: OverpassPoiRepository(
          service: OverpassService(apiUrl: overpassApiUrl),
        ),
        shadowDataSource: MyShadeService(baseUrl: shadowServerBaseUrl),
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Sun & Shadow Map')),
        body: const SunMap(),
      ),
    );
  }
}
