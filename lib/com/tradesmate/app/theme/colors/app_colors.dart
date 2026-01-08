import 'dart:ui';

import '../../utils/utils.dart';
import 'color_dark.dart';
import 'color_light.dart';

class AppColors {
  static Color get black => isDarkTheme() ? ColorDark.black : ColorLight.black;

  static Color get white => isDarkTheme() ? ColorDark.white : ColorLight.white;
  static const Color primary = Color(0xFF2563EB); // Royal Blue from Figma
  static const Color secondary = Color(0xFFFFB703);
  static const Color background = Color(0xFFF3F4F6); // Light Gray from Figma

  static const Color textPrimary = Color(0xFF111827); // High contrast gray/black
  static const Color textSecondary = Color(0xFF6B7280); // Muted gray

  static const Color success = Color(0xFF059669); // Emerald green
  static const Color info = Color(0xFF3B82F6); // Info blue
  static const Color warning = Color(0xFFD97706); // Amber warning
  static const Color error = Color(0xFFDC2626); // Red error

  static const Color border = Color(0xFFE5E7EB);
  static const Color icon = Color(0xFF6B7280);
}
