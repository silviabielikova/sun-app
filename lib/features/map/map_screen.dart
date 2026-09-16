import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/map/providers/sun_map_provider.dart';
import 'package:provider/provider.dart';

import '../../core/config/constants.dart';
import '../poi/data/overpass_poi_data_source.dart';
import '../shadow/data/shade_server_shadow_data_source.dart';
import 'widgets/sun_map.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SunMapProvider(
        poiDataSource: OverpassPoiDataSource(apiUrl: overpassApiUrl),
        shadowDataSource: HttpShadowDataSource(baseUrl: shadowServerBaseUrl),
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Sun & Shadow Map')),
        body: const SunMap(),
      ),
    );
  }
}