import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

sealed class ThemeEvent {
  const ThemeEvent();
}

final class ThemeLoad extends ThemeEvent {
  const ThemeLoad();
}

final class ThemeChanged extends ThemeEvent {
  final ThemeMode themeMode;
  const ThemeChanged(this.themeMode);
}

final class ThemeState {
  final ThemeMode themeMode;
  const ThemeState(this.themeMode);
}

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  static const _prefKey = 'app_theme_mode';

  ThemeBloc([ThemeMode initialMode = ThemeMode.system]) : super(ThemeState(initialMode)) {
    on<ThemeLoad>(_onLoad);
    on<ThemeChanged>(_onChanged);
  }

  Future<void> _onLoad(ThemeLoad event, Emitter<ThemeState> emit) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final modeStr = prefs.getString(_prefKey);
      final mode = _parseThemeMode(modeStr);
      emit(ThemeState(mode));
    } catch (_) {
      emit(const ThemeState(ThemeMode.system));
    }
  }

  Future<void> _onChanged(ThemeChanged event, Emitter<ThemeState> emit) async {
    emit(ThemeState(event.themeMode));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, event.themeMode.name);
    } catch (_) {}
  }

  ThemeMode _parseThemeMode(String? modeStr) {
    if (modeStr == null) return ThemeMode.system;
    return ThemeMode.values.firstWhere(
      (m) => m.name == modeStr,
      orElse: () => ThemeMode.system,
    );
  }
}
