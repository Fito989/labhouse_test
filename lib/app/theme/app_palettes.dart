import 'package:flutter/material.dart';

/// A named color theme: a seed color + a brightness. The whole Material 3
/// scheme is derived from the seed, so one color defines a full theme.
class AppPalette {
  const AppPalette({
    required this.id,
    required this.name,
    required this.seed,
    required this.brightness,
  });

  final String id;
  final String name;
  final Color seed;
  final Brightness brightness;

  bool get isDark => brightness == Brightness.dark;
}

/// The curated set of themes the user can pick from in Settings.
class AppPalettes {
  const AppPalettes._();

  static const List<AppPalette> dark = [
    AppPalette(
      id: 'midnight',
      name: 'Midnight',
      seed: Color(0xFF6C7BFF),
      brightness: Brightness.dark,
    ),
    AppPalette(
      id: 'jade',
      name: 'Jade',
      seed: Color(0xFF1FCB8E),
      brightness: Brightness.dark,
    ),
    AppPalette(
      id: 'ember',
      name: 'Ember',
      seed: Color(0xFFFF6B4A),
      brightness: Brightness.dark,
    ),
    AppPalette(
      id: 'amethyst',
      name: 'Amethyst',
      seed: Color(0xFFB06CFF),
      brightness: Brightness.dark,
    ),
  ];

  static const List<AppPalette> light = [
    AppPalette(
      id: 'sakura',
      name: 'Sakura',
      seed: Color(0xFFFF6F9C),
      brightness: Brightness.light,
    ),
    AppPalette(
      id: 'lavender',
      name: 'Lavender',
      seed: Color(0xFF8C7BFF),
      brightness: Brightness.light,
    ),
    AppPalette(
      id: 'ocean',
      name: 'Ocean',
      seed: Color(0xFF1AA7EC),
      brightness: Brightness.light,
    ),
    AppPalette(
      id: 'sand',
      name: 'Sand',
      seed: Color(0xFFE0A437),
      brightness: Brightness.light,
    ),
  ];

  static List<AppPalette> get all => [...dark, ...light];

  /// Default theme on first launch.
  static AppPalette get fallback => dark.first; // Midnight

  static AppPalette byId(String? id) =>
      all.firstWhere((p) => p.id == id, orElse: () => fallback);
}
