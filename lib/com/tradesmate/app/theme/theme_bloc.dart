import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradesmate_flutter/com/tradesmate/app/theme/theme_event.dart';
import 'package:tradesmate_flutter/com/tradesmate/app/theme/theme_state.dart';

import '../preference/preference_manager.dart';

class ThemeBloc extends Bloc<BaseThemeEvent, ThemeState> {
  ThemeMode themeMode = ThemeMode.light;
  PreferenceManager prefManager;

  ThemeBloc(this.prefManager)
    : super(
        ThemeState(
          themeMode:
              prefManager.isDarkTheme() || ThemeMode.system == ThemeMode.dark
                  ? ThemeMode.dark
                  : ThemeMode.light,
        ),
      ) {
<<<<<<< HEAD
    String language = prefManager.getLanguage();
=======
>>>>>>> phase1task
    bool isDarkTheme = prefManager.isDarkTheme();
    themeMode = isDarkTheme ? ThemeMode.dark : ThemeMode.light;

    on<LightThemeEvent>((event, emit) {
      prefManager.setDarkTheme(false);
      emit(ThemeState(themeMode: ThemeMode.light, locale: state.locale));
    });
    on<DarkThemeEvent>((event, emit) {
      prefManager.setDarkTheme(true);
      emit(ThemeState(themeMode: ThemeMode.dark, locale: state.locale));
    });
    on<LocaleEnEvent>((event, emit) {
      prefManager.setLanguage('en');
      emit(ThemeState(themeMode: state.themeMode, locale: const Locale('en')));
    });
    on<LocaleHiEvent>((event, emit) {
      prefManager.setLanguage('hi');
      emit(ThemeState(themeMode: state.themeMode, locale: const Locale('hi')));
    });
  }
}
