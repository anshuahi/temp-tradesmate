import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/language_model.dart';

class LanguageProvider extends ChangeNotifier {
  Language _currentLanguage = Language.supportedLanguages.first;

  Language get currentLanguage => _currentLanguage;
  Locale get locale => Locale(_currentLanguage.code);

  LanguageProvider() {
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString('selected_language_code') ?? 'en';
    _currentLanguage = Language.getLanguageByCode(savedCode);
    notifyListeners(); // Make sure this is here
  }

  Future<void> changeLanguage(Language language) async {
    if (_currentLanguage.code != language.code) {
      _currentLanguage = language;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_language_code', language.code);
      print('Language changed to: ${language.code}'); // DEBUG
      notifyListeners(); // Make sure this is here
    }
  }
}
