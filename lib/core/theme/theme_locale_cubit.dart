import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Immutable UI theme mode and active EN/HI locale state.
class ThemeLocaleState extends Equatable {
  /// Creates a theme and locale state defaulting to light mode and English.
  const ThemeLocaleState({
    this.themeMode = ThemeMode.light,
    this.localeCode = 'en',
  });

  /// Active Flutter theme mode (`ThemeMode.light` or `ThemeMode.dark`).
  final ThemeMode themeMode;

  /// Active ISO language code (`en` or `hi`).
  final String localeCode;

  /// True when Dark Mode is active.
  bool get isDark => themeMode == ThemeMode.dark;

  /// True when Hindi (`hi`) UI localization is active.
  bool get isHindi => localeCode == 'hi';

  /// Returns a copy with updated [themeMode] or [localeCode].
  ThemeLocaleState copyWith({ThemeMode? themeMode, String? localeCode}) {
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
      final SharedPreferences resolvedPrefs = prefs ??=
          await SharedPreferences.getInstance();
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
    final ThemeMode next = state.themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    emit(state.copyWith(themeMode: next));
    try {
      final SharedPreferences resolvedPrefs = prefs ??=
          await SharedPreferences.getInstance();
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
      final SharedPreferences resolvedPrefs = prefs ??=
          await SharedPreferences.getInstance();
      await resolvedPrefs.setString(_localeKey, normalized);
    } catch (_) {}
  }

  Future<void> toggleLocale() async {
    await setLocale(state.isHindi ? 'en' : 'hi');
  }
}
