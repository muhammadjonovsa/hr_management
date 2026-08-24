import 'package:flutter/material.dart';

class AppBreakpoints {
  static const double mobile = 600;
  static const double tablet = 900;
  static const double desktop = 1200;
  static const double largeDesktop = 1600;

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobile;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return w >= mobile && w < desktop;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= desktop;
}

class Responsive {
  static double scale(BuildContext context, double value) {
    final width = MediaQuery.of(context).size.width;
    if (width > AppBreakpoints.largeDesktop) return value * 1.05;
    if (width > AppBreakpoints.desktop) return value * 1.02;
    return value;
  }

  static EdgeInsets contentPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final h = width > AppBreakpoints.largeDesktop
        ? 40.0
        : width > AppBreakpoints.desktop
            ? 32.0
            : 24.0;
    return EdgeInsets.symmetric(horizontal: h, vertical: 20);
  }

  static double maxContentWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1800) return width - 80;
    if (width > AppBreakpoints.desktop) return width - 64;
    return width;
  }

  static double formMaxWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > AppBreakpoints.largeDesktop) return 1000;
    if (width > AppBreakpoints.desktop) return 900;
    if (width > AppBreakpoints.tablet) return 800;
    return width;
  }
}
