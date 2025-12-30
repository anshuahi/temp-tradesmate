import 'dart:ui';

import '../../utils/utils.dart';
import 'color_dark.dart';
import 'color_light.dart';

class AppColors {
  static Color get black => isDarkTheme() ? ColorDark.black : ColorLight.black;

  static Color get white => isDarkTheme() ? ColorDark.white : ColorLight.white;
  static const Color primary = Color(0xFF3A0CA3);
  static const Color secondary = Color(0xFFFFB703);
  static const Color background = Color(0xFFF9F9F9);

  static const Color textPrimary = Color(0xFF0A0A0A);
  static const Color textSecondary = Color(0xFF7D7D7D);

  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFE74C3C);

  static const Color border = Color(0xFFE0E0E0);
  static const Color icon = Color(0xFF4A4A4A);
}
