import 'package:flutter/material.dart';
import 'package:flutter_test_project/shared/widgets/favourite_button.dart';
import 'package:provider/provider.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/debouncer.dart';
import '../../../../shared/widgets/custom_search_bar.dart';
import '../../../../shared/widgets/loading_future_builder.dart';
import '../../../../types/geo_bounds.dart';
import '../../../../types/lat_lon.dart';
import '../../../geo_search/data/geocoding_service.dart';
import '../../../geo_search/model/search_result.dart';
import '../../../geo_search/ui/geo_result_item.dart';
import '../../../poi/data/poi_repository.dart';
import '../../../poi/model/poi.dart';
import '../../../poi/model/poi_category.dart';
import '../../../poi_with_status/model/poi_with_status.dart';
import '../../../poi_with_status/ui/widgets/category_filtered_poi_list.dart';

class SunMapSearchPanel extends StatefulWidget {
  const SunMapSearchPanel({
    super.key,
    required this.loadFavourites,
    required this.getBias,
    required this.onResultSelected,
    required this.onPoiSelected,
  });

  final Future<List<PoiWithStatus>> Function() loadFavourites;
  final LatLon? Function() getBias;
  final ValueChanged<SearchResult> onResultSelected;
  final ValueChanged<POI> onPoiSelected;

  @override
  State<SunMapSearchPanel> createState() => _SunMapSearchPanelState();
}

class _SunMapSearchPanelState extends State<SunMapSearchPanel> {
  final _controller = TextEditingController();
  final _searchDebouncer = Debouncer(const Duration(milliseconds: 400));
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
    _searchDebouncer.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    final id = ++_requestId;
    final query = text.trim();

    if (query.isEmpty) {
      _searchDebouncer.cancel();
      setState(() => _searchFuture = null);
      return;
    }

    _searchDebouncer.debounce(() {
      if (!mounted) return;
      setState(() {
        _searchFuture = _search(query, id);
      });
    });
  }

  Future<List<SearchResult>> _search(String query, int id) async {
    final result = await context.read<GeocodingService>().search(
      query,
      bias: widget.getBias(),
    );

    if (!mounted || id != _requestId) return const [];

    return result.logAndGetOrNull('Geocoding search failed') ?? const [];
  }

  POI? _findFavourite(SearchResult result) {
    for (final f in _favouriteList) {
      if (result.isSamePlaceAs(position: f.poi.position, name: f.poi.name)) {
        return f.poi;
      }
    }
    return null;
  }

  //TODO: move to VM
  Future<void> _onSearchResultTap(SearchResult searchResult) async {
    final favourite = _findFavourite(searchResult);
    if (favourite != null) {
      widget.onPoiSelected(favourite);
      return;
    }

    final bounds = GeoBounds.around(searchResult.position, radiusMeters: 10);
    final candidates = (await context.read<PoiRepository>().getPoisInBounds(
      bounds: bounds,
    )).logAndGetOrNull('POI bounds lookup failed');

    if (!mounted) return;

    if (candidates != null) {
      POI? bestMatch;
      var bestDistance = double.infinity;

      for (final candidate in candidates) {
        if (!searchResult.isSamePlaceAs(
          position: candidate.position,
          name: candidate.name,
        )) {
          continue;
        }

        final distance = candidate.position.distanceTo(searchResult.position);
        if (distance < bestDistance) {
          bestDistance = distance;
          bestMatch = candidate;
        }
      }

      if (bestMatch != null) {
        widget.onPoiSelected(bestMatch);
        return;
      }
    }

    widget.onResultSelected(searchResult);
  }

  void _toggleCategory(POICategory category) {
    setState(() {
      if (!_selectedCategories.remove(category)) {
        _selectedCategories.add(category);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomSearchBar(controller: _controller, onChanged: _onChanged),
        Flexible(
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => _controller.text.trim().isEmpty
                ? CategoryFilteredPoiList(
                    poisFuture: _favourites,
                    selectedCategories: _selectedCategories,
                    onCategoryToggled: _toggleCategory,
                    onPoiSelected: (p) => widget.onPoiSelected(p.poi),
                    emptyMessage: l10n.favouritesEmpty,
                    emptyFilteredMessage: l10n.favouritesEmptyCategory,
                  )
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
        final favourite = _findFavourite(result);

        return GeoResultItem(
          result: result,
          onTap: _onSearchResultTap,
          trailing: favourite != null
              ? const FavoriteIcon(isFavourite: true)
              : null,
        );
      },
    ),
  );
}
