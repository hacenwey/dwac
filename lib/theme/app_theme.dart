import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Official Dwac brand palette.
  static const brandBlue = Color(0xFF0A73D9);      // main blue (primary)
  static const brandBlueDark = Color(0xFF0057B8);  // dark blue (depth)
  static const brandGreen = Color(0xFF18B52B);     // main green (secondary)
  static const brandGreenLight = Color(0xFF6EDB1F);// light green (accent)
  static const brandWhite = Color(0xFFFFFFFF);
  static const brandBgGray = Color(0xFFF3F3F3);    // light gray surface
  static const brandBorder = Color(0xFFE5E7EB);    // hairline borders

  static ThemeData light({Locale? locale}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: brandBlue,
      brightness: Brightness.light,
    ).copyWith(
      primary: brandBlue,
      onPrimary: brandWhite,
      secondary: brandGreen,
      onSecondary: brandWhite,
      tertiary: brandGreenLight,
      surface: brandWhite,
      surfaceContainerLowest: brandWhite,
      surfaceContainerLow: brandBgGray,
      surfaceContainer: brandBgGray,
      outlineVariant: brandBorder,
    );
    return _base(scheme, Brightness.light, locale);
  }

  static ThemeData dark({Locale? locale}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: brandBlue,
      brightness: Brightness.dark,
    ).copyWith(
      primary: brandBlue,
      secondary: brandGreen,
      tertiary: brandGreenLight,
    );
    return _base(scheme, Brightness.dark, locale);
  }

  static ThemeData _base(ColorScheme scheme, Brightness b, Locale? locale) {
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      brightness: b,
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
    );

    // Tajawal is a modern Arabic typeface with full Latin coverage too —
    // shipping it for both locales would harmonize the look. We still keep
    // the Inter+Poppins mix for Latin where it shines.
    final isArabic = locale?.languageCode == 'ar';
    final TextTheme textTheme = isArabic
        ? GoogleFonts.tajawalTextTheme(base.textTheme).copyWith(
            titleLarge: GoogleFonts.tajawal(
              textStyle: base.textTheme.titleLarge,
              fontWeight: FontWeight.w700,
            ),
            titleMedium: GoogleFonts.tajawal(
              textStyle: base.textTheme.titleMedium,
              fontWeight: FontWeight.w700,
            ),
            headlineMedium: GoogleFonts.tajawal(
              textStyle: base.textTheme.headlineMedium,
              fontWeight: FontWeight.w800,
            ),
            headlineSmall: GoogleFonts.tajawal(
              textStyle: base.textTheme.headlineSmall,
              fontWeight: FontWeight.w700,
            ),
            labelLarge: GoogleFonts.tajawal(
              textStyle: base.textTheme.labelLarge,
              fontWeight: FontWeight.w700,
            ),
          )
        : GoogleFonts.interTextTheme(base.textTheme).copyWith(
            titleLarge: GoogleFonts.poppins(
              textStyle: base.textTheme.titleLarge,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
            titleMedium: GoogleFonts.poppins(
              textStyle: base.textTheme.titleMedium,
              fontWeight: FontWeight.w600,
            ),
            headlineMedium: GoogleFonts.poppins(
              textStyle: base.textTheme.headlineMedium,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
            headlineSmall: GoogleFonts.poppins(
              textStyle: base.textTheme.headlineSmall,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
            ),
            labelLarge: GoogleFonts.inter(
              textStyle: base.textTheme.labelLarge,
              fontWeight: FontWeight.w600,
            ),
          );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: scheme.surface,
        scrolledUnderElevation: 1,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 16,
        titleTextStyle: textTheme.titleLarge?.copyWith(fontSize: 19),
        iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: textTheme.labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          side: BorderSide(color: scheme.outlineVariant, width: 1),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: b == Brightness.light
            ? brandBgGray
            : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        floatingLabelStyle: TextStyle(color: scheme.primary),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: b == Brightness.light
            ? brandWhite
            : scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: b == Brightness.light
              ? BorderSide(color: brandBorder, width: 1)
              : BorderSide.none,
        ),
        margin: const EdgeInsets.symmetric(vertical: 6),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide.none,
        backgroundColor: scheme.surfaceContainerHighest,
        labelStyle: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        focusElevation: 4,
        hoverElevation: 4,
        highlightElevation: 6,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        extendedTextStyle: textTheme.labelLarge,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        insetPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          selectedBackgroundColor: scheme.primaryContainer,
          selectedForegroundColor: scheme.onPrimaryContainer,
        ),
      ),
    );
  }
}
