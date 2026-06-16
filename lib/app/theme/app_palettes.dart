import 'package:flutter/material.dart';

/// A named accent color. Brightness is chosen separately (light/dark), so every
/// palette works in both modes.
class AppPalette {
  const AppPalette({required this.id, required this.name, required this.seed});

  final String id;
  final String name;
  final Color seed;
}

/// The curated accent colors the user can pick from in Settings.
class AppPalettes {
  const AppPalettes._();

  static const List<AppPalette> all = [
    AppPalette(id: 'midnight', name: 'Midnight', seed: Color(0xFF6C7BFF)),
    AppPalette(id: 'jade', name: 'Jade', seed: Color(0xFF1FCB8E)),
    AppPalette(id: 'ember', name: 'Ember', seed: Color(0xFFFF6B4A)),
    AppPalette(id: 'amethyst', name: 'Amethyst', seed: Color(0xFFB06CFF)),
    AppPalette(id: 'sakura', name: 'Sakura', seed: Color(0xFFFF6F9C)),
    AppPalette(id: 'lavender', name: 'Lavender', seed: Color(0xFF8C7BFF)),
    AppPalette(id: 'ocean', name: 'Ocean', seed: Color(0xFF1AA7EC)),
    AppPalette(id: 'sand', name: 'Sand', seed: Color(0xFFE0A437)),
  ];

  static AppPalette get fallback => all.first; // Midnight

  static AppPalette byId(String? id) =>
      all.firstWhere((p) => p.id == id, orElse: () => fallback);
}
