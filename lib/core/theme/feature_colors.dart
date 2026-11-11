import 'package:flutter/material.dart';

@immutable
class FeatureColors extends ThemeExtension<FeatureColors> {
  const FeatureColors({
    required this.sun,
    required this.shade,
    required this.unknown,
    required this.tree,
    required this.favourite,
    required this.areaOutline,
    required this.markerOutline,
    required this.labelText,
    required this.labelHalo,
  });

  final Color sun;
  final Color shade;
  final Color unknown;

  final Color tree;

  final Color favourite;

  final Color areaOutline;

  final Color markerOutline;
  final Color labelText;
  final Color labelHalo;

  static const standard = FeatureColors(
    sun: Color(0xFFF5D467),
    shade: Color(0xFFA0AD92),
    unknown: Color(0xFF888888),
    tree: Color(0xFF99C17A),
    favourite: Color(0xFFDD2D2D),
    areaOutline: Color(0xFF476730),
    markerOutline: Color(0xFFFFFFFF),
    labelText: Color(0xFF333333),
    labelHalo: Color(0xFFFFFFFF),
  );

  @override
  FeatureColors copyWith({
    Color? sun,
    Color? shade,
    Color? unknown,
    Color? tree,
    Color? favourite,
    Color? areaOutline,
    Color? markerOutline,
    Color? labelText,
    Color? labelHalo,
  }) {
    return FeatureColors(
      sun: sun ?? this.sun,
      shade: shade ?? this.shade,
      unknown: unknown ?? this.unknown,
      favourite: favourite ?? this.favourite,
      tree: tree ?? this.tree,
      areaOutline: areaOutline ?? this.areaOutline,
      markerOutline: markerOutline ?? this.markerOutline,
      labelText: labelText ?? this.labelText,
      labelHalo: labelHalo ?? this.labelHalo,
    );
  }

  @override
  FeatureColors lerp(ThemeExtension<FeatureColors>? other, double t) {
    if (other is! FeatureColors) return this;
    return FeatureColors(
      sun: Color.lerp(sun, other.sun, t)!,
      shade: Color.lerp(shade, other.shade, t)!,
      unknown: Color.lerp(unknown, other.unknown, t)!,
      favourite: Color.lerp(favourite, other.favourite, t)!,
      tree: Color.lerp(tree, other.tree, t)!,
      areaOutline: Color.lerp(areaOutline, other.areaOutline, t)!,
      markerOutline: Color.lerp(markerOutline, other.markerOutline, t)!,
      labelText: Color.lerp(labelText, other.labelText, t)!,
      labelHalo: Color.lerp(labelHalo, other.labelHalo, t)!,
    );
  }
}

extension ColorToMapHex on Color {
  String toMapHex() =>
      '#${(toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
}