import 'package:flutter/material.dart';

@immutable
class MapFeatureColors extends ThemeExtension<MapFeatureColors> {
  const MapFeatureColors({
    required this.sun,
    required this.shade,
    required this.unknown,
    required this.tree,
    required this.markerOutline,
    required this.labelText,
    required this.labelHalo,
  });

  final Color sun;
  final Color shade;
  final Color unknown;

  final Color tree;

  final Color markerOutline;
  final Color labelText;
  final Color labelHalo;

  static const standard = MapFeatureColors(
    sun: Color(0xFFF5D467),
    shade: Color(0xFFA0AD92),
    unknown: Color(0xFF888888),
    tree: Color(0xFF99C17A),
    markerOutline: Color(0xFFFFFFFF),
    labelText: Color(0xFF333333),
    labelHalo: Color(0xFFFFFFFF),
  );

  @override
  MapFeatureColors copyWith({
    Color? sun,
    Color? shade,
    Color? unknown,
    Color? tree,
    Color? markerOutline,
    Color? labelText,
    Color? labelHalo,
  }) {
    return MapFeatureColors(
      sun: sun ?? this.sun,
      shade: shade ?? this.shade,
      unknown: unknown ?? this.unknown,
      tree: tree ?? this.tree,
      markerOutline: markerOutline ?? this.markerOutline,
      labelText: labelText ?? this.labelText,
      labelHalo: labelHalo ?? this.labelHalo,
    );
  }

  @override
  MapFeatureColors lerp(ThemeExtension<MapFeatureColors>? other, double t) {
    if (other is! MapFeatureColors) return this;
    return MapFeatureColors(
      sun: Color.lerp(sun, other.sun, t)!,
      shade: Color.lerp(shade, other.shade, t)!,
      unknown: Color.lerp(unknown, other.unknown, t)!,
      tree: Color.lerp(tree, other.tree, t)!,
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