enum SunExposure {
  sunny,
  partlyShaded,
  shaded,
  unknown;

  static const double _sunnyMaxShadeFraction = 0.2;
  static const double _shadedMinShadeFraction = 0.8;

  factory SunExposure.fromShade(bool? isInShade) => switch (isInShade) {
    false => sunny,
    true => shaded,
    null => unknown,
  };

  factory SunExposure.fromShadeFraction(double? shadeFraction) {
    if (shadeFraction == null) return unknown;
    if (shadeFraction <= _sunnyMaxShadeFraction) return sunny;
    if (shadeFraction >= _shadedMinShadeFraction) return shaded;
    return partlyShaded;
  }
}
