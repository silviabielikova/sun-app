import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/custom_search_bar.dart';
import '../../../types/lat_lon.dart';
import '../../../types/result.dart';
import '../data/geocoding_service.dart';
import '../model/search_result.dart';

class GeoSearchBar extends StatefulWidget {
  final void Function(SearchResult) onResultSelected;
  final LatLon? Function()? getBias;

  const GeoSearchBar({super.key, required this.onResultSelected, this.getBias});

  @override
  State<GeoSearchBar> createState() => _GeoSearchBarState();
}

class _GeoSearchBarState extends State<GeoSearchBar> {
  final _textController = TextEditingController();
  Timer? _debounce;
  int _requestId = 0;
  List<SearchResult> _results = [];

  @override
  void dispose() {
    _debounce?.cancel();
    _textController.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final id = ++_requestId;
      final result = await context
          .read<GeocodingService>()
          .search(text, bias: widget.getBias?.call());
      if (!mounted || id != _requestId) return;

      setState(() {
        switch (result) {
          case Ok(:final value):
            _results = value;
          case Error():
            _results = [];
            debugPrint(result.error.toString());
        }
      });
    });
  }

  void _select(SearchResult result) {
    FocusScope.of(context).unfocus();
    _textController.text = result.title;
    setState(() => _results = []);
    widget.onResultSelected(result);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomSearchBar(
          controller: _textController,
          onChanged: _onChanged,
        ),
        if (_results.isNotEmpty)
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: _results.length,
              itemBuilder: (_, i) {
                final result = _results[i];
                return ListTile(
                  title: Text(result.title),
                  subtitle: Text(result.subtitle),
                  onTap: () => _select(result),
                );
              },
            ),
          ),
      ],
    );
  }
}
