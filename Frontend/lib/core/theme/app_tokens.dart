import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF1F5D47);
  static const primarySubtle = Color(0xFFE8F1EB);
  static const background = Color(0xFFF7F7F2);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF202520);
  static const textSecondary = Color(0xFF66716B);
  static const border = Color(0xFFE3E8E4);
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
