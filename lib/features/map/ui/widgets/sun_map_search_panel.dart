import 'package:flutter/material.dart';
import 'package:flutter_test_project/shared/widgets/favourite_button.dart';
import 'package:provider/provider.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/custom_search_bar.dart';
import '../../../../shared/widgets/filter_chip_bar.dart';
import '../../../../shared/widgets/loading_future_builder.dart';
import '../../../../types/lat_lon.dart';
import '../../../../types/result.dart';
import '../../../geo_search/data/geocoding_service.dart';
import '../../../geo_search/model/search_result.dart';
import '../../../geo_search/ui/geo_result_item.dart';
import '../../../poi/model/poi_category.dart';
import '../../../poi/ui/extensions/poi_category_ui.dart';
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

  PoiWithStatus? _findFavourite(SearchResult result) {
    for (final f in _favouriteList) {
      if (result.isSamePlaceAs(position: f.poi.position, name: f.poi.name)) {
        return f;
      }
    }
    return null;
  }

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
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomSearchBar(
          controller: _controller,
          onChanged: _onChanged,
          autofocus: true,
        ),
        Flexible(
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => _controller.text.trim().isEmpty
                ? _buildFavouritesList(l10n)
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
          onTap: favourite != null
              ? (_) => widget.onFavouriteSelected(favourite)
              : widget.onResultSelected,
          trailing: favourite != null
              ? const FavoriteIcon(isFavourite: true)
              : null,
        );
      },
    ),
  );

  Widget _buildFavouritesList(AppLocalizations l10n) =>
      LoadingFutureBuilder<List<PoiWithStatus>>(
        future: _favourites,
        builder: (context, favourites) {
          if (favourites.isEmpty) {
            return _buildMessage(l10n.favouritesEmpty);
          }

          final filtered = _applyFilter(favourites);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
                child: FilterChipBar<POICategory>(
                  options: [
                    for (final c in POICategory.values)
                      FilterChipOption(value: c, label: c.displayName(l10n)),
                  ],
                  selected: _selectedCategories,
                  onToggled: _toggleCategory,
                  center: true,
                ),
              ),
              Flexible(
                child: filtered.isEmpty
                    ? _buildMessage(l10n.favouritesEmptyCategory)
                    : PoiList(
                        pois: filtered,
                        onPoiTap: widget.onFavouriteSelected,
                      ),
              ),
            ],
          );
        },
      );

  Widget _buildMessage(String text) => Padding(
    padding: const EdgeInsets.all(16),
    child: Center(child: Text(text, textAlign: TextAlign.center)),
  );
}
