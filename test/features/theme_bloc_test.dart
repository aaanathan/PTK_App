import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ptk_app/shared/theme/theme_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemeBloc', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('initial state has correct default ThemeMode', () {
      final bloc = ThemeBloc();
      expect(bloc.state.themeMode, ThemeMode.system);
    });

    test('initial state respects custom initial ThemeMode', () {
      final bloc = ThemeBloc(ThemeMode.dark);
      expect(bloc.state.themeMode, ThemeMode.dark);
    });

    blocTest<ThemeBloc, ThemeState>(
      'ThemeChanged event emits the new theme mode',
      build: () => ThemeBloc(),
      act: (bloc) => bloc.add(const ThemeChanged(ThemeMode.dark)),
      expect: () => [
        isA<ThemeState>().having((s) => s.themeMode, 'themeMode', ThemeMode.dark),
      ],
    );

    blocTest<ThemeBloc, ThemeState>(
      'ThemeLoad loads theme mode from preferences',
      setUp: () {
        SharedPreferences.setMockInitialValues({'app_theme_mode': 'light'});
      },
      build: () => ThemeBloc(),
      act: (bloc) => bloc.add(const ThemeLoad()),
      expect: () => [
        isA<ThemeState>().having((s) => s.themeMode, 'themeMode', ThemeMode.light),
      ],
    );

    blocTest<ThemeBloc, ThemeState>(
      'ThemeLoad defaults to system when no preferences saved',
      setUp: () {
        SharedPreferences.setMockInitialValues({});
      },
      build: () => ThemeBloc(ThemeMode.light),
      act: (bloc) => bloc.add(const ThemeLoad()),
      expect: () => [
        isA<ThemeState>().having((s) => s.themeMode, 'themeMode', ThemeMode.system),
      ],
    );
  });
}
