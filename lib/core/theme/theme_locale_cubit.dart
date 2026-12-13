import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeLocaleState extends Equatable {
  const ThemeLocaleState({
    this.themeMode = ThemeMode.light,
    this.localeCode = 'en',
  });

  final ThemeMode themeMode;
  final String localeCode;

  bool get isDark => themeMode == ThemeMode.dark;
  bool get isHindi => localeCode == 'hi';

  ThemeLocaleState copyWith({
    ThemeMode? themeMode,
    String? localeCode,
  }) {
    return ThemeLocaleState(
      themeMode: themeMode ?? this.themeMode,
      localeCode: localeCode ?? this.localeCode,
    );
  }

  @override
  List<Object?> get props => <Object?>[themeMode, localeCode];
}

/// Manages live Clean White / Deep Dark theme switching and EN / HI language selection,
/// persisted locally via `shared_preferences`.
class ThemeLocaleCubit extends Cubit<ThemeLocaleState> {
  ThemeLocaleCubit({this.prefs}) : super(const ThemeLocaleState());

  static const String _themeKey = 'lifebridge_theme';
  static const String _localeKey = 'lifebridge_locale';

  SharedPreferences? prefs;

  Future<void> loadSavedPreferences() async {
    try {
      final SharedPreferences resolvedPrefs =
          prefs ??= await SharedPreferences.getInstance();
      final String? savedTheme = resolvedPrefs.getString(_themeKey);
      final String? savedLocale = resolvedPrefs.getString(_localeKey);
      emit(
        state.copyWith(
          themeMode: savedTheme == 'dark' ? ThemeMode.dark : ThemeMode.light,
          localeCode: savedLocale == 'hi' ? 'hi' : 'en',
        ),
      );
    } catch (_) {
      // Fall back silently to defaults in restricted environments.
    }
  }

  Future<void> toggleTheme() async {
    final ThemeMode next =
        state.themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    emit(state.copyWith(themeMode: next));
    try {
      final SharedPreferences resolvedPrefs =
          prefs ??= await SharedPreferences.getInstance();
      await resolvedPrefs.setString(
        _themeKey,
        next == ThemeMode.dark ? 'dark' : 'light',
      );
    } catch (_) {}
  }

  Future<void> setLocale(String localeCode) async {
    final String normalized = localeCode == 'hi' ? 'hi' : 'en';
    emit(state.copyWith(localeCode: normalized));
    try {
      final SharedPreferences resolvedPrefs =
          prefs ??= await SharedPreferences.getInstance();
      await resolvedPrefs.setString(_localeKey, normalized);
    } catch (_) {}
  }

  Future<void> toggleLocale() async {
    await setLocale(state.isHindi ? 'en' : 'hi');
  }
}
