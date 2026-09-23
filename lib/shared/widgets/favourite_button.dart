import 'package:flutter/material.dart';

class FavoriteButton extends StatefulWidget {
  const FavoriteButton({
    super.key,
    this.initiallyLiked = false,
    this.onChanged,
  });

  final bool initiallyLiked;

  final ValueChanged<bool>? onChanged;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  late bool _isLiked = widget.initiallyLiked;

  void _toggle() {
    setState(() => _isLiked = !_isLiked);
    widget.onChanged?.call(_isLiked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IconButton(
      onPressed: _toggle,
      icon: Icon(
        _isLiked ? Icons.favorite : Icons.favorite_border,
        color: _isLiked ? Colors.red : theme.iconTheme.color,
      ),
    );
  }
}