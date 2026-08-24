import 'package:flutter/material.dart';

class AppDesign {
  static bool dark = false;

  static Color get primaryBlue => dark ? const Color(0xFF7FA9E0) : const Color(0xFF0F4A96);
  static Color get backgroundLight =>
      dark ? const Color(0xFF14171B) : const Color(0xFFEEF2F5);
  static Color get cardWhite => dark ? const Color(0xFF1E2228) : const Color(0xFFFFFFFF);
  static Color get borderColor =>
      dark ? const Color(0xFF3A4047) : const Color(0xFFCFCFCF);
  static Color get hoverColor =>
      dark ? const Color(0xFF262C34) : const Color(0xFFF3F7FC);
  static Color get pressedColor =>
      dark ? const Color(0xFF2E3540) : const Color(0xFFE6EEF8);
  static Color get textDark => dark ? const Color(0xFFE7EAEE) : const Color(0xFF1A1A2E);
  static Color get textMuted =>
      dark ? const Color(0xFF9AA2AC) : const Color(0xFF5A5A6E);
  static Color get accentBlue =>
      dark ? const Color(0xFF5B9CF4) : const Color(0xFF0B57D0);
  static Color get successGreen =>
      dark ? const Color(0xFF9CCC65) : const Color(0xFF7CB342);
  static Color get dangerRed =>
      dark ? const Color(0xFFEF5350) : const Color(0xFFE53935);
  static Color get tableHeaderBg =>
      dark ? const Color(0xFF272D35) : const Color(0xFFE8EDF5);
  static Color get rowAltColor =>
      dark ? const Color(0xFF1B1F25) : const Color(0xFFF8F9FB);

  static TextStyle get pageTitleStyle => TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: primaryBlue,
      );

  static TextStyle get sectionTitleStyle => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: primaryBlue,
      );

  static TextStyle get tableHeaderStyle => TextStyle(
        color: primaryBlue,
        fontWeight: FontWeight.bold,
        fontSize: 14,
      );

  static TextStyle get tableDataStyle => TextStyle(
        color: textDark,
        fontWeight: FontWeight.w600,
        fontSize: 14,
      );

  static TextStyle get inputLabelStyle => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: primaryBlue,
      );

  static TextStyle get dropdownItemStyle => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: textDark,
      );

  static TextStyle get hintStyle => TextStyle(
        color: textMuted,
        fontWeight: FontWeight.normal,
        fontSize: 15,
      );

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: dark ? 0.35 : 0.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get hoverShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: dark ? 0.45 : 0.12),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get buttonShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: dark ? 0.3 : 0.08),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get buttonHoverShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: dark ? 0.45 : 0.15),
          blurRadius: 10,
          offset: const Offset(0, 5),
        ),
      ];

  static List<BoxShadow> get dropdownShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: dark ? 0.45 : 0.15),
          blurRadius: 12,
          offset: const Offset(0, 6),
        ),
      ];

  static BorderRadius borderRadiusCard = BorderRadius.circular(18);
  static BorderRadius borderRadiusButton = BorderRadius.circular(12);
  static BorderRadius borderRadiusInput = BorderRadius.circular(12);
  static BorderRadius borderRadiusDropdown = BorderRadius.circular(12);

  static const double bannerHeight = 180.0;
  static const double navButtonVerticalPadding = 10.0;
  static const double navButtonHorizontalPadding = 20.0;
  static const double navButtonSpacing = 10.0;
}
