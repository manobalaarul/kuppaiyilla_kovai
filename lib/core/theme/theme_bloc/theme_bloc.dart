import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../constants/app_colors.dart';
import '../app_color_scheme.dart';

// Events
abstract class ThemeEvent extends Equatable {
  const ThemeEvent();
  @override
  List<Object?> get props => [];
}

class ToggleThemeEvent extends ThemeEvent {}

class SetThemeModeEvent extends ThemeEvent {
  final ThemeMode mode;
  const SetThemeModeEvent(this.mode);
  @override
  List<Object?> get props => [mode];
}

class ChangeColorSchemeEvent extends ThemeEvent {
  final AppThemeColor colorScheme;
  const ChangeColorSchemeEvent(this.colorScheme);
  @override
  List<Object?> get props => [colorScheme];
}

// State
class ThemeState extends Equatable {
  final ThemeMode themeMode;
  final AppThemeColor colorScheme;

  const ThemeState(
    this.themeMode, {
    this.colorScheme = AppThemeColor.skyBlue,
  });

  bool get isDark => themeMode == ThemeMode.dark;

  AppColorSchemeData get schemeData =>
      AppColorSchemeData.fromThemeColor(colorScheme);

  ThemeState copyWith({
    ThemeMode? themeMode,
    AppThemeColor? colorScheme,
  }) {
    return ThemeState(
      themeMode ?? this.themeMode,
      colorScheme: colorScheme ?? this.colorScheme,
    );
  }

  @override
  List<Object?> get props => [themeMode, colorScheme];
}

// Bloc
class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final SharedPreferences? _prefs;

  ThemeBloc({
    ThemeMode? initialMode,
    AppThemeColor? initialScheme,
    SharedPreferences? prefs,
  })  : _prefs = prefs,
        super(ThemeState(
          _loadSavedMode(prefs, initialMode ?? ThemeMode.light),
          colorScheme:
              _loadSavedScheme(prefs) ?? initialScheme ?? AppThemeColor.skyBlue,
        )) {
    // Keep AppColors.activeScheme synchronized with current state
    AppColors.activeScheme = state.schemeData;

    on<ToggleThemeEvent>((event, emit) {
      final newMode = state.themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
      _prefs?.setString('app_theme_mode', newMode.name);
      emit(state.copyWith(themeMode: newMode));
    });

    on<SetThemeModeEvent>((event, emit) {
      _prefs?.setString('app_theme_mode', event.mode.name);
      emit(state.copyWith(themeMode: event.mode));
    });

    on<ChangeColorSchemeEvent>((event, emit) {
      _prefs?.setString('selected_color_scheme', event.colorScheme.key);
      AppColors.activeScheme =
          AppColorSchemeData.fromThemeColor(event.colorScheme);
      emit(state.copyWith(colorScheme: event.colorScheme));
    });
  }

  static ThemeMode _loadSavedMode(
    SharedPreferences? prefs,
    ThemeMode fallback,
  ) {
    final modeName = prefs?.getString('app_theme_mode');
    if (modeName == 'dark') return ThemeMode.dark;
    if (modeName == 'light') return ThemeMode.light;
    return fallback;
  }

  static AppThemeColor? _loadSavedScheme(SharedPreferences? prefs) {
    final key = prefs?.getString('selected_color_scheme');
    if (key == null || key == 'teal' || key == 'green') return null;
    try {
      return AppThemeColor.values.firstWhere((e) => e.key == key);
    } catch (_) {
      return null;
    }
  }
}
