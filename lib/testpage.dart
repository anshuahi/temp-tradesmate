// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:tradesmate_flutter/provider/language_provider.dart';
// import 'package:tradesmate_flutter/shared/%20widgets/language_dropdown_widget.dart';
// import 'package:tradesmate_flutter/utils/app_localizations.dart';
//
// import 'models/language_model.dart';
//
// class LanguageTestPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Language Test')),
//       body: Consumer<LanguageProvider>(
//         builder: (context, languageProvider, child) {
//           final currentLanguage = languageProvider.currentLanguage.code;
//
//           return Padding(
//             padding: EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text('Current Language: ${languageProvider.currentLanguage.nativeName}'),
//                 SizedBox(height: 20),
//
//                 // Test translations
//                 Text('Settings: ${AppLocalizations.translate('settings', currentLanguage)}'),
//                 Text('Language: ${AppLocalizations.translate('language', currentLanguage)}'),
//                 Text('Welcome: ${AppLocalizations.translate('welcome', currentLanguage)}'),
//                 Text('Hello: ${AppLocalizations.translate('hello', currentLanguage)}'),
//
//                 SizedBox(height: 20),
//                 LanguageDropdownWidget(isDarkMode: false),
//
//                 SizedBox(height: 20),
//                 ElevatedButton(
//                   onPressed: () {
//                     // Test manual language change
//                     languageProvider.changeLanguage(
//                         Language.supportedLanguages[1] // Spanish
//                     );
//                   },
//                   child: Text('Switch to Spanish'),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
