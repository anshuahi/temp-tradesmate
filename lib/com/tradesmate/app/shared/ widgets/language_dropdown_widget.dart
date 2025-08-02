import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/language_model.dart';
import '../../provider/language_provider.dart';
import '../../utils/app_localizations.dart';

class LanguageDropdownWidget extends StatelessWidget {
  final bool isDarkMode;

  const LanguageDropdownWidget({Key? key, this.isDarkMode = false})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color:
                isDarkMode ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDarkMode ? Colors.white12 : Colors.black12,
              width: 1,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<Language>(
              isExpanded: true,
              value: languageProvider.currentLanguage,
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: isDarkMode ? Colors.white70 : Colors.black54,
              ),
              iconSize: 24,
              elevation: 16,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
              dropdownColor:
                  isDarkMode ? const Color(0xFF2D2D44) : Colors.white,
              onChanged: (Language? newLanguage) async {
                if (newLanguage != null) {
                  await languageProvider.changeLanguage(newLanguage);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.translate(
                          'language_changed',
                          newLanguage.code,
                        ),
                        style: GoogleFonts.poppins(),
                      ),
                      duration: const Duration(seconds: 2),
                      backgroundColor: const Color(0xFF8B5CF6),
                    ),
                  );
                }
              },
              items:
                  Language.supportedLanguages.map<DropdownMenuItem<Language>>((
                    Language language,
                  ) {
                    return DropdownMenuItem<Language>(
                      value: language,
                      child: Row(
                        children: [
                          Text(
                            language.flag,
                            style: const TextStyle(fontSize: 20),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            language.nativeName,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: isDarkMode ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
            ),
          ),
        );
      },
    );
  }
}
