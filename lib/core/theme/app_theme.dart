import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Brand colors for Maison du Goût.
class BrandColors {
  BrandColors._();

  static const Color black = Color(0xFF0B0B0C);
  static const Color ink = Color(0xFF14110F);
  static const Color cream = Color(0xFFF8F4EC);
  static const Color beige = Color(0xFFEADFCB);
  static const Color gold = Color(0xFFC6A15B);
  static const Color champagne = Color(0xFFE3C88A);
}

/// Theme-aware palette exposed through [BuildContext.palette].
class Palette extends ThemeExtension<Palette> {
  final Color background;
  final Color surface;
  final Color card;
  final Color textPrimary;
  final Color textMuted;
  final Color border;
  final Color gold;
  final Color goldSoft;
  final Color cream;
  final Color black;
  final bool isDark;

  const Palette({
    required this.background,
    required this.surface,
    required this.card,
    required this.textPrimary,
    required this.textMuted,
    required this.border,
    required this.gold,
    required this.goldSoft,
    required this.cream,
    required this.black,
    required this.isDark,
  });

  static const Palette light = Palette(
    background: Color(0xFFF8F4EC),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF14110F),
    textMuted: Color(0xFF6E655C),
    border: Color(0xFFE6DDCE),
    gold: Color(0xFFC6A15B),
    goldSoft: Color(0xFFF0E4CE),
    cream: Color(0xFFF8F4EC),
    black: Color(0xFF0B0B0C),
    isDark: false,
  );

  static const Palette dark = Palette(
    background: Color(0xFF0B0B0C),
    surface: Color(0xFF131316),
    card: Color(0xFF17171B),
    textPrimary: Color(0xFFF4EDE0),
    textMuted: Color(0xFFA89F92),
    border: Color(0xFF2A2622),
    gold: Color(0xFFD4B06A),
    goldSoft: Color(0xFF2A2418),
    cream: Color(0xFFF4EDE0),
    black: Color(0xFF0B0B0C),
    isDark: true,
  );

  @override
  Palette copyWith({
    Color? background,
    Color? surface,
    Color? card,
    Color? textPrimary,
    Color? textMuted,
    Color? border,
    Color? gold,
    Color? goldSoft,
    Color? cream,
    Color? black,
    bool? isDark,
  }) {
    return Palette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      border: border ?? this.border,
      gold: gold ?? this.gold,
      goldSoft: goldSoft ?? this.goldSoft,
      cream: cream ?? this.cream,
      black: black ?? this.black,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  Palette lerp(covariant ThemeExtension<Palette>? other, double t) {
    if (other is! Palette) return this;
    return Palette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldSoft: Color.lerp(goldSoft, other.goldSoft, t)!,
      cream: Color.lerp(cream, other.cream, t)!,
      black: Color.lerp(black, other.black, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension PaletteContext on BuildContext {
  Palette get palette =>
      Theme.of(this).extension<Palette>() ?? Palette.light;
}

/// Typography helpers: elegant serif headings and modern sans body text.
class AppType {
  AppType._();

  static TextStyle serif({
    double size = 36,
    FontWeight weight = FontWeight.w600,
    Color? color,
    double letterSpacing = 0,
    double height = 1.15,
  }) =>
      GoogleFonts.playfairDisplay(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  static TextStyle sans({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double letterSpacing = 0,
    double height = 1.6,
  }) =>
      GoogleFonts.poppins(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  /// Uppercase, widely tracked label used for overlines.
  static TextStyle overline({Color? color, double size = 11}) => GoogleFonts.poppins(
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: 3.2,
        height: 1.4,
      );
}

/// App-wide Material 3 themes.
class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(Palette.light, Brightness.light);
  static ThemeData get dark => _build(Palette.dark, Brightness.dark);

  static ThemeData _build(Palette p, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: p.gold,
      brightness: brightness,
      primary: p.gold,
      onPrimary: BrandColors.black,
      secondary: p.gold,
      surface: p.surface,
      onSurface: p.textPrimary,
      error: const Color(0xFFB3261E),
    );

    final base = brightness == Brightness.dark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);

    final textTheme = base.textTheme.apply(
      fontFamily: GoogleFonts.poppins().fontFamily,
      bodyColor: p.textPrimary,
      displayColor: p.textPrimary,
    ).copyWith(
      displayLarge: AppType.serif(size: 56, weight: FontWeight.w700, color: p.textPrimary, height: 1.08),
      displayMedium: AppType.serif(size: 44, weight: FontWeight.w600, color: p.textPrimary),
      displaySmall: AppType.serif(size: 34, weight: FontWeight.w600, color: p.textPrimary),
      headlineLarge: AppType.serif(size: 28, weight: FontWeight.w600, color: p.textPrimary),
      headlineMedium: AppType.serif(size: 24, weight: FontWeight.w600, color: p.textPrimary),
      headlineSmall: AppType.serif(size: 20, weight: FontWeight.w600, color: p.textPrimary),
      titleLarge: AppType.sans(size: 18, weight: FontWeight.w600, color: p.textPrimary),
      titleMedium: AppType.sans(size: 15, weight: FontWeight.w500, color: p.textPrimary),
      titleSmall: AppType.sans(size: 13, weight: FontWeight.w500, color: p.textMuted),
      bodyLarge: AppType.sans(size: 16, color: p.textMuted),
      bodyMedium: AppType.sans(size: 14, color: p.textMuted),
      bodySmall: AppType.sans(size: 12, color: p.textMuted),
      labelLarge: AppType.sans(size: 13, weight: FontWeight.w600, color: p.textPrimary, letterSpacing: 0.4),
      labelMedium: AppType.sans(size: 12, weight: FontWeight.w500, color: p.textMuted),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      textTheme: textTheme,
      extensions: [p],
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: p.background,
        foregroundColor: p.textPrimary,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppType.serif(size: 22, color: p.textPrimary),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: p.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.isDark ? p.card : p.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: AppType.sans(color: p.textMuted.withValues(alpha: 0.7)),
        labelStyle: AppType.sans(color: p.textMuted, size: 13),
        floatingLabelStyle: AppType.sans(color: p.gold, size: 12),
        errorStyle: AppType.sans(color: scheme.error, size: 11.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: BorderSide(color: p.gold, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: BorderSide(color: scheme.error, width: 1.4),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.isDark ? p.cream : BrandColors.black,
        contentTextStyle: AppType.sans(color: p.isDark ? BrandColors.black : BrandColors.cream),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(color: p.border),
        ),
        textStyle: AppType.sans(color: p.textPrimary),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(p.gold.withValues(alpha: 0.5)),
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(8),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: BrandColors.black,
          borderRadius: BorderRadius.circular(3),
        ),
        textStyle: AppType.sans(color: BrandColors.cream, size: 11),
      ),
    );
  }
}
