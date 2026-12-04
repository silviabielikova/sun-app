import 'package:flutter/widgets.dart';
import 'content_padding.dart';

class PinnedHeaderPanel extends StatelessWidget {
  PinnedHeaderPanel({
    super.key,
    required this.header,
    required List<Widget> children,
    double spacing = 8,
  }) : _body = _ScrollableColumn(spacing: spacing, children: children),
       _spacing = spacing;

  const PinnedHeaderPanel.scrollable({
    super.key,
    required this.header,
    required Widget child,
    double spacing = 8,
  }) : _body = child,
       _spacing = spacing;

  final Widget header;
  final Widget _body;
  final double _spacing;

  @override
  Widget build(BuildContext context) {
    return ContentPadding(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _spacing,
        children: [
          header,
          Flexible(child: _body),
        ],
      ),
    );
  }
}

class _ScrollableColumn extends StatelessWidget {
  const _ScrollableColumn({required this.spacing, required this.children});

  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing,
        children: children,
      ),
    );
  }
}
