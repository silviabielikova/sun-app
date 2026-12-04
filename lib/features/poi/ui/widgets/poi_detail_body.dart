import 'package:flutter/material.dart';

class PoiDetailBody extends StatelessWidget {
  const PoiDetailBody({super.key, required this.attributes});

  static const double _bodyHorizontalPadding = 20;

  final List<Widget> attributes;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _bodyHorizontalPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: attributes,
      ),
    );
  }
}
