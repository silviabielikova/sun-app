import 'package:flutter/material.dart';

class PoiDetailBody extends StatelessWidget {
  const PoiDetailBody({super.key, required this.attributes});

  final List<Widget> attributes;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: attributes,
    );
  }
}
