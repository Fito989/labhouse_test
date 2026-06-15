import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app/theme/app_theme.dart';

class ThemeState extends Equatable {
  const ThemeState({required this.mode, required this.seed});

  final ThemeMode mode;
  final Color seed;

  @override
  List<Object?> get props => [mode, seed.toARGB32()];
}

/// Holds the theme mode (persisted) and the current accent seed color, which
/// the Now Playing screen updates from the active station's artwork (X4).
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(SharedPreferences prefs) : _prefs = prefs, super(_initial(prefs));

  final SharedPreferences _prefs;
  static const String _modeKey = 'theme_mode';

  static ThemeState _initial(SharedPreferences prefs) {
    final stored = prefs.getInt(_modeKey) ?? ThemeMode.dark.index;
    final index = stored.clamp(0, ThemeMode.values.length - 1);
    return ThemeState(
      mode: ThemeMode.values[index],
      seed: AppTheme.defaultSeed,
    );
  }

  void setMode(ThemeMode mode) {
    _prefs.setInt(_modeKey, mode.index);
    emit(ThemeState(mode: mode, seed: state.seed));
  }

  /// Adaptive color: re-theme around a color extracted from station artwork.
  void updateSeed(Color seed) => emit(ThemeState(mode: state.mode, seed: seed));

  void resetSeed() =>
      emit(ThemeState(mode: state.mode, seed: AppTheme.defaultSeed));
}
