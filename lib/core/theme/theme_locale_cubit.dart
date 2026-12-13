import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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

/// Manages live Clean White / Deep Dark theme switching and EN / HI language selection.
class ThemeLocaleCubit extends Cubit<ThemeLocaleState> {
  ThemeLocaleCubit() : super(const ThemeLocaleState());

  void toggleTheme() {
    emit(
      state.copyWith(
        themeMode:
            state.themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
      ),
    );
  }

  void setLocale(String localeCode) {
    final String normalized = localeCode == 'hi' ? 'hi' : 'en';
    emit(state.copyWith(localeCode: normalized));
  }

  void toggleLocale() {
    emit(state.copyWith(localeCode: state.isHindi ? 'en' : 'hi'));
  }
}
