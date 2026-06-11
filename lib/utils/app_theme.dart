import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// AppTheme — Dark mode theme based on Stitch design system
/// Primary: Royal Blue #2563EB | Secondary: Coral #FF5A5F | Font: Inter
class AppTheme {
  // ─── Colors ───────────────────────────────────────────────────────────────
  static const Color background           = Color(0xFF11131B);
  static const Color surface              = Color(0xFF11131B);
  static const Color surfaceContainer     = Color(0xFF1D1F27);
  static const Color surfaceContainerHigh = Color(0xFF282A32);
  static const Color surfaceContainerHighest = Color(0xFF32343D);
  static const Color surfaceLow           = Color(0xFF191B23);

  // Aliases for compatibility
  static const Color surfaceHigh          = surfaceContainerHigh;
  static const Color surfaceHighest       = surfaceContainerHighest;

  static const Color primary              = Color(0xFFB4C5FF);
  static const Color primaryLight          = Color(0xFFB4C5FF);
  static const Color primaryContainer     = Color(0xFF2563EB);
  static const Color onPrimary            = Color(0xFF002A78);

  static const Color secondary            = Color(0xFFFFB3B0); // Coral from Stitch
  static const Color secondaryContainer   = Color(0xFF96041D);
  static const Color onSecondary          = Color(0xFFFFFFFF);

  static const Color onSurface            = Color(0xFFE1E2ED);
  static const Color onSurfaceVariant     = Color(0xFFC3C6D7);
  static const Color outline              = Color(0xFF8D90A0);
  static const Color outlineVariant       = Color(0xFF434655);

  static const Color error                = Color(0xFFFFB4AB);
  static const Color errorContainer       = Color(0xFF93000A);

  static const Color gold                 = Color(0xFFFFB596); // Tertiary from Stitch
  static const Color success              = Color(0xFF4CAF50);

  // ─── Gradients ────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFFB4C5FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient coralGradient = LinearGradient(
    colors: [Color(0xFFFFB3B0), Color(0xFF96041D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardOverlay = LinearGradient(
    colors: [Colors.transparent, Color(0xCC000000)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ─── Border Radius ────────────────────────────────────────────────────────
  static const double radiusXs   = 4.0;
  static const double radiusSm   = 8.0;
  static const double radiusMd   = 16.0;
  static const double radiusLg   = 32.0;
  static const double radiusXl   = 48.0;
  static const double radiusFull = 9999.0;

  // ─── Spacing ──────────────────────────────────────────────────────────────
  static const double spaceXs  = 4.0;
  static const double spaceSm  = 8.0;
  static const double spaceMd  = 16.0;
  static const double spaceLg  = 24.0;
  static const double spaceXl  = 32.0;
  static const double spaceXxl = 48.0;

  // ─── Shadows ──────────────────────────────────────────────────────────────
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.25),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> elevatedShadow = [
    BoxShadow(
      color: const Color(0xFF2563EB).withValues(alpha: 0.15),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  // ─── ThemeData ────────────────────────────────────────────────────────────
  static ThemeData get darkTheme {
    final textTheme = GoogleFonts.interTextTheme(ThemeData.dark().textTheme);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        surface: background,
        primary: primary,
        primaryContainer: primaryContainer,
        onPrimary: onPrimary,
        secondary: secondary,
        onSecondary: onSecondary,
        onSurface: onSurface,
        onSurfaceVariant: onSurfaceVariant,
        outline: outline,
        error: error,
        errorContainer: errorContainer,
      ),
      textTheme: textTheme.copyWith(
        displayLarge: textTheme.displayLarge?.copyWith(
          fontSize: 48, fontWeight: FontWeight.w700,
          color: onSurface, letterSpacing: -0.02 * 48,
        ),
        headlineLarge: textTheme.headlineLarge?.copyWith(
          fontSize: 28, fontWeight: FontWeight.w700,
          color: onSurface, letterSpacing: -0.01 * 28,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontSize: 24, fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        headlineSmall: textTheme.headlineSmall?.copyWith(
          fontSize: 20, fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(
          fontSize: 18, color: onSurface, height: 1.6,
        ),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          fontSize: 16, color: onSurface, height: 1.5,
        ),
        bodySmall: textTheme.bodySmall?.copyWith(
          fontSize: 14, color: onSurfaceVariant, height: 1.4,
        ),
        labelLarge: textTheme.labelLarge?.copyWith(
          fontSize: 14, fontWeight: FontWeight.w500,
          color: onSurface, letterSpacing: 0.05 * 14,
        ),
        labelSmall: textTheme.labelSmall?.copyWith(
          fontSize: 12, color: onSurfaceVariant,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: onSurface),
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20, fontWeight: FontWeight.w600,
          color: onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusFull),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16, fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: const BorderSide(color: primary, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusFull),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16, fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: outlineVariant, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: error, width: 1),
        ),
        labelStyle: GoogleFonts.inter(color: onSurfaceVariant, fontSize: 14),
        hintStyle: GoogleFonts.inter(color: onSurfaceVariant, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        floatingLabelStyle: GoogleFonts.inter(color: primary, fontSize: 12),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceHighest,
        selectedColor: primary,
        labelStyle: GoogleFonts.inter(fontSize: 13, color: onSurface),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusFull),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: primary,
        unselectedLabelColor: onSurfaceVariant,
        indicatorColor: primary,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 14),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceContainer,
        selectedItemColor: primary,
        unselectedItemColor: onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: outlineVariant,
        thickness: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusXl),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceHighest,
        contentTextStyle: GoogleFonts.inter(color: onSurface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        inactiveTrackColor: outlineVariant,
        thumbColor: primary,
        overlayColor: primary.withValues(alpha: 0.2),
        valueIndicatorColor: primary,
        valueIndicatorTextStyle: GoogleFonts.inter(
          color: Colors.white, fontSize: 12,
        ),
      ),
    );
  }
}

