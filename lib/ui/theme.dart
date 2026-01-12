import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design System for Pinotes (Dark Mode Collaboration App)
/// Pixel-perfect implementation of the reference designs.
class AppTheme {
  // ============================================
  // COLOR PALETTE (Pinotes Dark Theme)
  // ============================================
  static const Color pureBlack = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF1C1C1E);
  static const Color vibrantOrange = Color(0xFFFF6B00);
  static const Color white = Color(0xFFFFFFFF);
  static const Color greyText = Color(0xFF8E8E93);
  static const Color darkGreyPill = Color(0xFF2C2C2E);
  static const Color darkGreyLight = Color(0xFF3A3A3C);

  // Glass Design Colors
  // Use translucent white to ensure visibility on pure black background
  static const Color glassWhite = Color(0x40FFFFFF); // 25% White
  static const Color glassBorder = Color(0x33FFFFFF); // 20% White
  static const Color liquidGlassFill = Color(0x12FFFFFF); // ~7% White
  static const Color glassSurface = Color(0x1AFFFFFF); // 10% White (Frosty)

  // ============================================
  // SHAPE RADII
  // ============================================
  static const double radiusSmall = 12.0;
  static const double radiusMedium = 20.0;
  static const double radiusLarge = 32.0;
  static const double radiusPill = 999.0;

  // ============================================
  // TEXT STYLES (Inter / SF Pro Display)
  // ============================================

  /// Brand name "Pinotes"
  static TextStyle brandStyle({double size = 20, Color color = vibrantOrange}) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }

  /// Large display heading (Onboarding)
  static TextStyle displayLarge({Color color = white}) {
    return GoogleFonts.inter(
      fontSize: 36,
      fontWeight: FontWeight.w400,
      color: color,
      height: 1.2,
      letterSpacing: -0.5,
    );
  }

  /// Section heading
  static TextStyle headingLarge({Color color = white}) {
    return GoogleFonts.inter(
      fontSize: 28,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }

  static TextStyle headingMedium({Color color = white}) {
    return GoogleFonts.inter(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }

  static TextStyle headingSmall({Color color = white}) {
    return GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }

  /// Body text
  static TextStyle bodyLarge({Color color = greyText}) {
    return GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: color,
    );
  }

  static TextStyle bodyMedium({Color color = greyText}) {
    return GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: color,
    );
  }

  static TextStyle labelBold({Color color = white}) {
    return GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: color,
    );
  }

  static TextStyle caption({Color color = greyText}) {
    return GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: color,
    );
  }

  // ============================================
  // GLASS DESIGN SYSTEM
  // ============================================

  static BoxDecoration liquidGlassDecoration({
    double radius = radiusMedium,
    Color? color,
    bool border = true,
  }) {
    return BoxDecoration(
      color: color ?? glassSurface,
      borderRadius: BorderRadius.circular(radius),
      border: border
          ? Border.all(
              color: white.withOpacity(0.2), // Brighter edge
              width: 1.2,
            )
          : null,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.5),
          blurRadius: 30,
          offset: const Offset(0, 15),
          spreadRadius: -5,
        ),
        // Inner shadow simulation for depth
        BoxShadow(
          color: white.withOpacity(0.1),
          blurRadius: 0,
          offset: const Offset(1, 1),
          spreadRadius: -1,
        ),
      ],
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          white.withOpacity(0.18), // Brighter top
          white.withOpacity(0.05),
          white.withOpacity(0.02),
          white.withOpacity(0.08), // Slight shine at bottom right
        ],
        stops: const [0.0, 0.4, 0.8, 1.0],
      ),
    );
  }

  // ============================================
  // THEME DATA
  // ============================================
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: pureBlack,
      colorScheme: const ColorScheme.dark(
        primary: vibrantOrange,
        secondary: darkSurface,
        surface: darkSurface,
        onPrimary: white,
        onSecondary: white,
        onSurface: white,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: brandStyle(size: 24, color: white),
        iconTheme: const IconThemeData(color: white),
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: vibrantOrange,
        foregroundColor: white,
        elevation: 4,
        shape: CircleBorder(),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: white,
              elevation: 0,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(radiusPill),
              ),
              shadowColor: Colors.transparent,
            ).copyWith(
              backgroundColor: WidgetStateProperty.all(Colors.transparent),
            ),
      ),
    );
  }

  // Keep light theme for compatibility but unused
  static ThemeData get lightTheme => darkTheme;
}
