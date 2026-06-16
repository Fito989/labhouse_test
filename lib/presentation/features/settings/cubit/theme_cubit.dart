import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app/theme/app_palettes.dart';

class ThemeState extends Equatable {
  const ThemeState({required this.palette, required this.mode});

  /// The user-selected accent color.
  final AppPalette palette;

  /// Light / dark / system.
  final ThemeMode mode;

  Color get seed => palette.seed;

  @override
  List<Object?> get props => [palette.id, mode];
}

/// Persists the chosen accent palette and light/dark mode.
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(SharedPreferences prefs)
    : _prefs = prefs,
      super(
        ThemeState(
          palette: AppPalettes.byId(prefs.getString(_paletteKey)),
          mode: _readMode(prefs),
        ),
      );

  final SharedPreferences _prefs;
  static const String _paletteKey = 'palette_id';
  static const String _modeKey = 'theme_mode';

  static ThemeMode _readMode(SharedPreferences prefs) {
    final index = prefs.getInt(_modeKey) ?? ThemeMode.dark.index;
    return ThemeMode.values[index.clamp(0, ThemeMode.values.length - 1)];
  }

  void selectPalette(AppPalette palette) {
    _prefs.setString(_paletteKey, palette.id);
    emit(ThemeState(palette: palette, mode: state.mode));
  }

  void setMode(ThemeMode mode) {
    _prefs.setInt(_modeKey, mode.index);
    emit(ThemeState(palette: state.palette, mode: mode));
  }
}
