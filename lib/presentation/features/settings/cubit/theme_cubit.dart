import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app/theme/app_palettes.dart';

class ThemeState extends Equatable {
  const ThemeState({required this.palette, this.seedOverride});

  /// The user-selected named theme.
  final AppPalette palette;

  /// Temporary accent override from the active station's artwork (X4); keeps
  /// the palette's brightness but re-tints the scheme.
  final Color? seedOverride;

  Color get seed => seedOverride ?? palette.seed;
  Brightness get brightness => palette.brightness;

  @override
  List<Object?> get props => [palette.id, seedOverride?.toARGB32()];
}

/// Persists the chosen palette and exposes the adaptive accent override used by
/// the Now Playing screen.
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(SharedPreferences prefs)
    : _prefs = prefs,
      super(ThemeState(palette: AppPalettes.byId(prefs.getString(_key))));

  final SharedPreferences _prefs;
  static const String _key = 'palette_id';

  void selectPalette(AppPalette palette) {
    _prefs.setString(_key, palette.id);
    emit(ThemeState(palette: palette));
  }

  /// Adaptive color: re-tint around a color extracted from station artwork.
  void updateSeed(Color seed) =>
      emit(ThemeState(palette: state.palette, seedOverride: seed));

  void resetSeed() => emit(ThemeState(palette: state.palette));
}
