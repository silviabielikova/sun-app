import 'package:flutter/material.dart';
import 'package:flutter_test_project/shared/widgets/favourite_button.dart';
import 'package:provider/provider.dart';

import '../../../../shared/widgets/custom_search_bar.dart';
import '../../../../shared/widgets/filter_chip_bar.dart';
import '../../../../shared/widgets/loading_future_builder.dart';
import '../../../../types/lat_lon.dart';
import '../../../../types/result.dart';
import '../../../geo_search/data/geocoding_service.dart';
import '../../../geo_search/model/search_result.dart';
import '../../../geo_search/ui/geo_result_item.dart';
import '../../../poi/model/poi_category.dart';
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

  List<PoiWithStatus> _favouriteList = const [];
  final Set<POICategory> _selectedCategories = {};
  Future<List<SearchResult>>? _searchFuture;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _favourites = widget.loadFavourites();
    _cacheFavourites();
  }

  Future<void> _cacheFavourites() async {
    try {
      final favourites = await _favourites;
      if (!mounted) return;
      setState(() => _favouriteList = favourites);
    } catch (e) {
      debugPrint(e.toString());
    }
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

  bool _isFavourite(SearchResult result) => _favouriteList.any(
    (f) => result.isSamePlaceAs(position: f.poi.position, name: f.poi.name),
  );

  void _toggleCategory(POICategory category) {
    setState(() {
      if (!_selectedCategories.remove(category)) {
        _selectedCategories.add(category);
      }
    });
  }

  //TODO: move to VM
  List<PoiWithStatus> _applyFilter(List<PoiWithStatus> favourites) =>
      _selectedCategories.isEmpty
      ? favourites
      : favourites
            .where((f) => _selectedCategories.contains(f.poi.type.category))
            .toList();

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
    builder: (context, results) => ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: results.length,
      itemBuilder: (_, i) {
        final result = results[i];
        return GeoResultItem(
          result: result,
          onTap: widget.onResultSelected,
          trailing: _isFavourite(result)
              ? const FavoriteIcon(isFavourite: true)
              : null,
        );
      },
    ),
  );

  Widget _buildFavouritesList() => LoadingFutureBuilder<List<PoiWithStatus>>(
    future: _favourites,
    builder: (context, favourites) {
      return (favourites.isEmpty)
          ? Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: Text(
                  "Search for your favourite places and save them. They will appear here.",
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilterChipBar<POICategory>(
                  options: [
                    for (final c in POICategory.values)
                      FilterChipOption(value: c, label: c.displayName),
                  ],
                  selected: _selectedCategories,
                  onToggled: _toggleCategory,
                ),
                //TODO: message if _applyFilter(favourites).isEmpty
                Flexible(
                  child: PoiList(
                    pois: _applyFilter(favourites),
                    onPoiTap: widget.onFavouriteSelected,
                  ),
                ),
              ],
            );
    },
  );
}
