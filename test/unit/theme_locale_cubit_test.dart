import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifebridge_ai/core/theme/theme_locale_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ThemeLocaleCubit', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test(
      'loads saved dark theme and Hindi locale from SharedPreferences',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'lifebridge_theme': 'dark',
          'lifebridge_locale': 'hi',
        });
        final ThemeLocaleCubit cubit = ThemeLocaleCubit();

        await cubit.loadSavedPreferences();

        expect(cubit.state.themeMode, ThemeMode.dark);
        expect(cubit.state.localeCode, 'hi');
        expect(cubit.state.isDark, isTrue);
        expect(cubit.state.isHindi, isTrue);
        await cubit.close();
      },
    );

    blocTest<ThemeLocaleCubit, ThemeLocaleState>(
      'toggles theme and persists preference',
      build: ThemeLocaleCubit.new,
      act: (ThemeLocaleCubit cubit) async {
        await cubit.toggleTheme();
        await cubit.toggleTheme();
      },
      expect: () => const <ThemeLocaleState>[
        ThemeLocaleState(themeMode: ThemeMode.dark, localeCode: 'en'),
        ThemeLocaleState(themeMode: ThemeMode.light, localeCode: 'en'),
      ],
    );

    blocTest<ThemeLocaleCubit, ThemeLocaleState>(
      'normalizes unknown locale codes and toggles between en and hi',
      build: ThemeLocaleCubit.new,
      act: (ThemeLocaleCubit cubit) async {
        await cubit.setLocale('fr');
        await cubit.toggleLocale();
        await cubit.toggleLocale();
      },
      expect: () => const <ThemeLocaleState>[
        ThemeLocaleState(themeMode: ThemeMode.light, localeCode: 'en'),
        ThemeLocaleState(themeMode: ThemeMode.light, localeCode: 'hi'),
        ThemeLocaleState(themeMode: ThemeMode.light, localeCode: 'en'),
      ],
      verify: (_) async {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('lifebridge_locale'), 'en');
      },
    );
  });
}
