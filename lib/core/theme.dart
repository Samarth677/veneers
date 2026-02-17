// lib/core/theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData appTheme() {
  const neonLavender = Color(0xFF6C63FF);
  const blush = Color(0xFFFFD6E8);

  final scheme = ColorScheme.fromSeed(
    seedColor: neonLavender,
    brightness: Brightness.light,
  ).copyWith(
    primary: neonLavender,
    secondary: blush,
    tertiary: const Color(0xFF7CE7F7),
    background: Colors.transparent,
    surface: Colors.white,
  );

  final baseText = GoogleFonts.poppinsTextTheme().apply(
    bodyColor: const Color(0xFF1F2A44),
    displayColor: const Color(0xFF1F2A44),
  );

  final friendlyText = baseText.copyWith(
    headlineMedium: baseText.headlineMedium?.copyWith(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.3,
    ),
    titleLarge: baseText.titleLarge?.copyWith(
      fontSize: 24,
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: baseText.bodyLarge?.copyWith(
      fontSize: 16,
      height: 1.4,
    ),
    bodyMedium: baseText.bodyMedium?.copyWith(
      fontSize: 15,
      height: 1.5,
    ),
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    fontFamily: GoogleFonts.poppins().fontFamily,
    textTheme: friendlyText,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withOpacity(0.85),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide(color: Colors.black.withOpacity(0.08)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide(color: Colors.black.withOpacity(0.05)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: neonLavender, width: 1.6),
      ),
    ),
  );

  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: scheme.primary,
      elevation: 0,
      centerTitle: true,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: friendlyText.titleLarge?.copyWith(
        fontSize: 22,
        letterSpacing: 0.4,
      ),
    ),
    cardTheme: base.cardTheme.copyWith(
      color: Colors.white.withOpacity(0.95),
      elevation: 0,
      margin: EdgeInsets.zero,
      shadowColor: Colors.black.withOpacity(0.08),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      titleTextStyle: friendlyText.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      iconColor: scheme.primary,
      tileColor: Colors.white.withOpacity(0.7),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(vertical: 18),
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: scheme.secondary.withOpacity(0.3),
      selectedColor: scheme.primary.withOpacity(0.85),
      labelStyle: friendlyText.labelLarge?.copyWith(
        color: scheme.primary,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
    ),
    dividerColor: Colors.white.withOpacity(0.4),
    extensions: const <ThemeExtension<dynamic>>[
      DangerColors(
        danger: Color(0xFFFF6A88),
        alertGradient: LinearGradient(
          colors: [Color(0xFFFF9A8B), Color(0xFFFF6A88)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    ],
  );
}

/// ThemeExtension for emergency red accents.
@immutable
class DangerColors extends ThemeExtension<DangerColors> {
  final Color danger;
  final LinearGradient alertGradient;
  const DangerColors({required this.danger, required this.alertGradient});

  @override
  DangerColors copyWith({Color? danger, LinearGradient? alertGradient}) =>
      DangerColors(
        danger: danger ?? this.danger,
        alertGradient: alertGradient ?? this.alertGradient,
      );

  @override
  DangerColors lerp(ThemeExtension<DangerColors>? other, double t) {
    if (other is! DangerColors) return this;
    final lerpedGradient = Gradient.lerp(alertGradient, other.alertGradient, t);
    return DangerColors(
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      alertGradient: (lerpedGradient as LinearGradient?) ?? alertGradient,
    );
  }

  static DangerColors of(BuildContext context) =>
      Theme.of(context).extension<DangerColors>()!;
}

class AppGradients {
  static const LinearGradient background = LinearGradient(
    colors: [Color(0xFFF3E5F5), Color(0xFFE3F2FD)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primaryButton = LinearGradient(
    colors: [Color(0xFFA5F3FC), Color(0xFF6C63FF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomRight,
  );

  static const LinearGradient mintLavender = LinearGradient(
    colors: [Color(0xFFC2FFD8), Color(0xFFD4B5FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
