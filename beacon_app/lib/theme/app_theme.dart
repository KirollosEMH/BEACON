import 'package:flutter/material.dart';

/// BEACON App Theme Configuration
/// This file defines the unified theme for the entire application.
/// All team members should use these constants and theme definitions
/// to ensure consistency across the app.

class AppTheme {
  // Private constructor to prevent instantiation
  AppTheme._();

  // ============================================================================
  // COLOR PALETTE
  // ============================================================================

  /// Primary Red Color - Main brand color
  static const Color primaryRed = Color(0xFFEF5350); // red[400]

  /// Dark Red - For pressed states and emphasis
  static const Color darkRed = Color(0xFFE53935); // red[600]

  /// Light Red - For backgrounds and subtle highlights
  static const Color lightRed = Color(0xFFFFCDD2); // red[100]

  /// Very Light Red - For card backgrounds
  static const Color veryLightRed = Color(0xFFFFEBEE); // red[50]

  /// Accent Red - For notifications and alerts
  static const Color accentRed = Color(0xFFF44336); // red[500]

  // Grayscale
  static const Color black = Color(0xFF000000);
  static const Color darkGray = Color(0xFF424242);
  static const Color mediumGray = Color(0xFF757575);
  static const Color lightGray = Color(0xFFBDBDBD);
  static const Color veryLightGray = Color(0xFFEEEEEE);
  static const Color backgroundGray = Color(0xFFF5F5F5);
  static const Color white = Color(0xFFFFFFFF);

  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFF9E9E9E);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // ============================================================================
  // TYPOGRAPHY
  // ============================================================================

  /// App Title - Large bold text (e.g., "BEACON")
  static const TextStyle appTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: primaryRed,
    letterSpacing: 1.2,
  );

  /// Page Title - Main headings
  static const TextStyle pageTitle = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );

  /// Section Title - Secondary headings
  static const TextStyle sectionTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );

  /// Card Title - Title within cards
  static const TextStyle cardTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  /// Body Text - Regular paragraph text
  static const TextStyle bodyText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: textPrimary,
    height: 1.5,
  );

  /// Subtitle - Supporting text
  static const TextStyle subtitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: textSecondary,
    height: 1.4,
  );

  /// Caption - Small text (hints, labels)
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: textHint,
  );

  /// Button Text - Text on buttons
  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: white,
  );

  /// Navigation Label - Bottom nav labels
  static const TextStyle navLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
  );

  /// Navigation Label Active - Active bottom nav labels
  static const TextStyle navLabelActive = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
  );

  // ============================================================================
  // SPACING
  // ============================================================================

  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double spaceLg = 16.0;
  static const double spaceXl = 24.0;
  static const double spaceXxl = 32.0;
  static const double spaceXxxl = 48.0;

  // ============================================================================
  // BORDER RADIUS
  // ============================================================================

  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusCircle = 999.0;

  // ============================================================================
  // ICON SIZES
  // ============================================================================

  static const double iconSm = 20.0;
  static const double iconMd = 24.0;
  static const double iconLg = 28.0;
  static const double iconXl = 32.0;
  static const double iconXxl = 40.0;

  // ============================================================================
  // ELEVATION / SHADOWS
  // ============================================================================

  static List<BoxShadow> get shadowSm => [
    BoxShadow(
      color: black.withOpacity(0.05),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> get shadowMd => [
    BoxShadow(
      color: black.withOpacity(0.08),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get shadowLg => [
    BoxShadow(
      color: black.withOpacity(0.12),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> get navBarShadow => [
    BoxShadow(
      color: black.withOpacity(0.05),
      blurRadius: 10,
      offset: const Offset(0, -5),
    ),
  ];

  static List<BoxShadow> get buttonShadow => [
    BoxShadow(
      color: primaryRed.withOpacity(0.3),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  // ============================================================================
  // COMMON DECORATIONS
  // ============================================================================

  /// Card decoration with light gray background
  static BoxDecoration get cardDecoration => BoxDecoration(
    color: backgroundGray,
    borderRadius: BorderRadius.circular(radiusXl),
  );

  /// Primary button decoration (red circle)
  static BoxDecoration get primaryButtonDecoration => BoxDecoration(
    color: primaryRed,
    shape: BoxShape.circle,
    boxShadow: buttonShadow,
  );

  /// Icon container decoration (circular)
  static BoxDecoration circularIconDecoration(Color color) =>
      BoxDecoration(color: color, shape: BoxShape.circle);

  /// Gradient decoration for action cards
  static BoxDecoration get actionIconGradient => BoxDecoration(
    shape: BoxShape.circle,
    gradient: RadialGradient(
      colors: [
        const Color(0xFFE57373), // red[300]
        const Color(0xFFEF9A9A), // red[200]
        const Color(0xFFFFCDD2).withOpacity(0.3), // red[100]
      ],
      stops: const [0.4, 0.7, 1.0],
    ),
  );

  // ============================================================================
  // FLUTTER THEME DATA
  // ============================================================================

  /// Light theme configuration for the entire app
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      // Color Scheme
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryRed,
        primary: primaryRed,
        secondary: darkRed,
        error: error,
        surface: white,
        background: white,
      ),

      // Scaffold
      scaffoldBackgroundColor: white,

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: primaryRed,
        foregroundColor: white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: white,
        ),
      ),

      // Text Theme
      textTheme: const TextTheme(
        displayLarge: pageTitle,
        displayMedium: sectionTitle,
        displaySmall: cardTitle,
        bodyLarge: bodyText,
        bodyMedium: subtitle,
        bodySmall: caption,
        labelLarge: buttonText,
      ),

      // Icon Theme
      iconTheme: const IconThemeData(color: textPrimary, size: iconMd),

      // Button Themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryRed,
          foregroundColor: white,
          padding: const EdgeInsets.symmetric(
            horizontal: spaceXl,
            vertical: spaceLg,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: buttonText,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryRed,
          textStyle: buttonText,
        ),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: backgroundGray,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: primaryRed, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: spaceLg,
          vertical: spaceMd,
        ),
      ),

      // Floating Action Button
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryRed,
        foregroundColor: white,
      ),

      // Bottom Navigation Bar
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: white,
        selectedItemColor: primaryRed,
        unselectedItemColor: mediumGray,
        selectedLabelStyle: navLabelActive,
        unselectedLabelStyle: navLabel,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
