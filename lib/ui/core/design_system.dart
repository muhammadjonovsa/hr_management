import 'package:flutter/material.dart';

class AppDesign {
  // Colors
  static const Color primaryBlue = Color(0xFF0F4A96);
  static const Color backgroundLight = Color(0xFFF2F4F7);
  static const Color headerBlue = Color(0xFF5B9BD5); // From old tables, though we might phase this out for primaryBlue
  static const Color successGreen = Color(0xFF7CB342);
  static const Color dangerRed = Colors.red;
  static const Color textDark = Colors.black87;
  
  // Text Styles
  static const TextStyle pageTitleStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: primaryBlue,
  );

  static const TextStyle sectionTitleStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: primaryBlue,
  );

  static const TextStyle tableHeaderStyle = TextStyle(
    color: primaryBlue,
    fontWeight: FontWeight.bold,
    fontSize: 14,
  );

  static const TextStyle tableDataStyle = TextStyle(
    color: primaryBlue,
    fontWeight: FontWeight.w600,
    fontSize: 14,
  );
  
  static const TextStyle inputLabelStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: primaryBlue,
  );

  // Box Shadows
  static List<BoxShadow> get modernShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 10,
      offset: const Offset(0, 5),
    ),
  ];

  static List<BoxShadow> get hoverShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.1),
      blurRadius: 15,
      offset: const Offset(0, 8),
    ),
  ];

  // Border Radius
  static BorderRadius borderRadiusCard = BorderRadius.circular(24);
  static BorderRadius borderRadiusButton = BorderRadius.circular(8);
  static BorderRadius borderRadiusInput = BorderRadius.circular(8);
}
