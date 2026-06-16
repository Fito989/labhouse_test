import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the user's language choice. A `null` state means "follow the system
/// language". Persisted across launches.
class LocaleCubit extends Cubit<Locale?> {
  LocaleCubit(SharedPreferences prefs) : _prefs = prefs, super(_read(prefs));

  final SharedPreferences _prefs;
  static const String _key = 'locale_code';

  static Locale? _read(SharedPreferences prefs) {
    final code = prefs.getString(_key);
    return (code == null || code.isEmpty) ? null : Locale(code);
  }

  /// Pass `null` to follow the system language.
  void setLocale(Locale? locale) {
    if (locale == null) {
      _prefs.remove(_key);
    } else {
      _prefs.setString(_key, locale.languageCode);
    }
    emit(locale);
  }
}
