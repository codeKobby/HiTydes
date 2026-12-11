import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const primary = Color(0xFF315FEA);
  static const secondary = Color(0xFF6284F2);
  static const primarySubtle = Color(0xFFE9EEFF);
  static const background = Color(0xFFF5F7FC);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF202538);
  static const textSecondary = Color(0xFF687386);
  static const disabled = Color(0xFFA8B0BF);
  static const border = Color(0xFFE5E9F1);
  static const shadow = Color(0x14202538);
  static const success = Color(0xFF23845B);
  static const warning = Color(0xFFD99027);
  static const error = Color(0xFFD94B4B);
  static const information = primary;
}

abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class AppRadii {
  static const double control = 8;
  static const double input = 12;
  static const double surface = 16;
  static const double feature = 20;
}

abstract final class AppTypography {
  static const brand = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
  );
  static const pageTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: AppColors.textPrimary,
  );
  static const homeGreeting = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
  );
  static const sectionHeading = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );
}

abstract final class AppBreakpoints {
  static const double expandedNavigation = 840;
  static const double contentMaxWidth = 1120;
}
