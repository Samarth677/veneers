// lib/core/theme.dart
import 'package:flutter/material.dart';

ThemeData appTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorSchemeSeed: Colors.blue,
    brightness: Brightness.light,
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      titleTextStyle: TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 22,
        letterSpacing: 0.2,
        color: Colors.black87,
      ),
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),

    // Keep CardTheme minimal. Only supported fields.
    cardTheme: const CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),

    listTileTheme: const ListTileThemeData(
      shape: StadiumBorder(),
      titleTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: const StadiumBorder(),
      ),
    ),

    extensions: const <ThemeExtension<dynamic>>[
      DangerColors(danger: Color(0xFFE53935)),
    ],
  );
}

/// ThemeExtension for “danger” color.
@immutable
class DangerColors extends ThemeExtension<DangerColors> {
  final Color danger;
  const DangerColors({required this.danger});

  @override
  DangerColors copyWith({Color? danger}) =>
      DangerColors(danger: danger ?? this.danger);

  @override
  DangerColors lerp(ThemeExtension<DangerColors>? other, double t) {
    if (other is! DangerColors) return this;
    return DangerColors(danger: Color.lerp(danger, other.danger, t) ?? danger);
  }

  static DangerColors of(BuildContext context) =>
      Theme.of(context).extension<DangerColors>()!;
}
