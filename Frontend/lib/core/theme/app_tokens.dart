import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF15724E);
  static const primarySubtle = Color(0xFFE1F2E7);
  static const background = Color(0xFFF5F1E7);
  static const surface = Color(0xFFFFFEFB);
  static const textPrimary = Color(0xFF202820);
  static const textSecondary = Color(0xFF52635A);
  static const border = Color(0xFFDFE7DE);
  static const success = Color(0xFF4D765D);
  static const warning = Color(0xFF987A3D);
  static const error = Color(0xFF9B5151);
  static const information = Color(0xFF52728A);
}

abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
}

abstract final class AppRadii {
  static const double control = 10;
  static const double surface = 14;
}

abstract final class AppBreakpoints {
  static const double expandedNavigation = 840;
  static const double contentMaxWidth = 1120;
}
