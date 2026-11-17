import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/widgets/custom_search_bar.dart';
import '../../../../shared/widgets/loading_future_builder.dart';
import '../../../../types/lat_lon.dart';
import '../../../../types/result.dart';
import '../../../geo_search/data/geocoding_service.dart';
import '../../../geo_search/model/search_result.dart';
import '../../../geo_search/ui/geo_results_list.dart';
import '../../../poi_with_status/model/poi_with_status.dart';
import '../../../poi_with_status/ui/widgets/poi_list.dart';

class SunMapSearchPanel extends StatefulWidget {
  const SunMapSearchPanel({
    super.key,
    required this.loadFavourites,
    required this.getBias,
    required this.onResultSelected,
    required this.onFavouriteSelected,
  });

  final Future<List<PoiWithStatus>> Function() loadFavourites;
  final LatLon? Function() getBias;
  final ValueChanged<SearchResult> onResultSelected;
  final ValueChanged<PoiWithStatus> onFavouriteSelected;

  @override
  State<SunMapSearchPanel> createState() => _SunMapSearchPanelState();
}

class _SunMapSearchPanelState extends State<SunMapSearchPanel> {
  final _controller = TextEditingController();
  late final Future<List<PoiWithStatus>> _favourites;

  Future<List<SearchResult>>? _searchFuture;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _favourites = widget.loadFavourites();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    final id = ++_requestId;

    setState(() {
      _searchFuture = text.trim().isEmpty ? null : _search(text, id);
    });
  }

  Future<List<SearchResult>> _search(String text, int id) async {
    await Future.delayed(const Duration(milliseconds: 400));

    if (!mounted || id != _requestId) return const [];

    final result = await context.read<GeocodingService>().search(
      text,
      bias: widget.getBias(),
    );

    switch (result) {
      case Ok(:final value):
        return value;
      case Error(:final error):
        debugPrint(error.toString());
        return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomSearchBar(controller: _controller, onChanged: _onChanged),
        Flexible(
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => _controller.text.trim().isEmpty
                ? _buildFavouritesList()
                : _buildGeoResultsList(),
          ),
        ),
      ],
    );
  }

  Widget _buildGeoResultsList() => LoadingFutureBuilder<List<SearchResult>>(
    future: _searchFuture,
    builder: (context, results) =>
        GeoResultsList(results: results, onTap: widget.onResultSelected),
  );

  Widget _buildFavouritesList() => LoadingFutureBuilder<List<PoiWithStatus>>(
    future: _favourites,
    builder: (context, favourites) =>
        PoiList(pois: favourites, onPoiTap: widget.onFavouriteSelected),
  );
}
