import 'package:flutter/material.dart';

class AppTheme {
  // ── Persona 5 暗黑红黑色系 ──
  static const Color primaryColor = Color(0xFFE60012);
  static const Color primaryLight = Color(0xFF2D0004);
  static const Color secondaryColor = Color(0xFFF5C518);
  static const Color errorColor = Color(0xFFFF4444);
  static const Color warningColor = Color(0xFFFFB800);
  static const Color successColor = Color(0xFF00C853);

  static const Color bgPrimary = Color(0xFF0D0D0D);
  static const Color bgSecondary = Color(0xFF141414);
  static const Color bgHover = Color(0xFF222222);
  static const Color bgCard = Color(0xFF1A1A1A);
  static const Color bgUserBubble = Color(0xFF1E1E1E);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA0A0A0);
  static const Color textTertiary = Color(0xFF5A5A5A);
  static const Color borderColor = Color(0xFF2E2E2E);
  static const Color borderLight = Color(0xFF222222);

  static const double radiusSm = 4;
  static const double radiusMd = 6;
  static const double radiusLg = 8;

  static ThemeData get personaTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: primaryColor,
          secondary: secondaryColor,
          error: errorColor,
          surface: bgPrimary,
        ),
        scaffoldBackgroundColor: bgPrimary,
        appBarTheme: const AppBarTheme(
          backgroundColor: bgPrimary,
          foregroundColor: textPrimary,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
        ),
        cardTheme: CardThemeData(
          color: bgCard,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
            side: const BorderSide(color: borderLight, width: 0.5),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: bgSecondary,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusMd),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusMd),
            borderSide: const BorderSide(color: borderColor, width: 0.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusMd),
            borderSide: const BorderSide(color: primaryColor, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusMd),
            borderSide: const BorderSide(color: errorColor, width: 1),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusSm)),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: textSecondary,
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: bgSecondary,
          selectedColor: primaryLight,
          labelStyle: const TextStyle(color: textPrimary, fontSize: 12),
          side: const BorderSide(color: borderColor, width: 0.5),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusSm)),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: bgPrimary,
          elevation: 0,
          height: 56,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: primaryColor,
                letterSpacing: 0.3,
              );
            }
            return const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: textSecondary,
              letterSpacing: 0.3,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: primaryColor, size: 22);
            }
            return const IconThemeData(color: textSecondary, size: 22);
          }),
          indicatorColor: bgSecondary,
          surfaceTintColor: Colors.transparent,
        ),
        dividerTheme: const DividerThemeData(
          color: borderLight,
          thickness: 0.5,
          space: 0,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: bgCard,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),
          titleTextStyle: const TextStyle(
            color: textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: bgCard,
          contentTextStyle: const TextStyle(color: textPrimary, fontSize: 14),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusSm)),
        ),
        tabBarTheme: TabBarThemeData(
          labelColor: primaryColor,
          unselectedLabelColor: textTertiary,
          indicatorColor: primaryColor,
          dividerColor: borderLight,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w400, fontSize: 13),
        ),
        popupMenuTheme: PopupMenuThemeData(
          color: bgCard,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: bgCard,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
          ),
        ),
      );

  static Color riskColor(String risk) {
    switch (risk) {
      case 'critical':
        return errorColor;
      case 'high':
        return warningColor;
      case 'medium':
        return secondaryColor;
      case 'low':
        return successColor;
      default:
        return textSecondary;
    }
  }
}
