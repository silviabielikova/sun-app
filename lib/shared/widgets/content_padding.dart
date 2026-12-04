import 'package:flutter/material.dart';

class ContentPadding extends StatelessWidget {
  const ContentPadding({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(padding: EdgeInsetsGeometry.all(16), child: child);
  }
}
