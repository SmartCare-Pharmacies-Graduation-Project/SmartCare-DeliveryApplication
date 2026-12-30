import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class Brand {
  static const pink = Color(0xFFFF9EC4);
  static const blush = Color(0xFFFFF0F6);
  static const shadow = [
    BoxShadow(color: Color(0x261557D6), blurRadius: 24, offset: Offset(0, 10)),
  ];
  static const navy = Color(0xFF0A2A5E);
  static const blue = Color(0xFF1557D6);
  static const sky = Color(0xFF5BB8FF);
  static const ice = Color(0xFFF3F8FF);
  static const line = Color(0xFFD8E6FB);
  static const muted = Color(0xFF5B6B86);
  static const success = Color(0xFF12875A);
  static const warning = Color(0xFFB7791F);
  static const danger = Color(0xFFC93A47);

  static ThemeData get theme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: blue,
        primary: blue,
        surface: Colors.white,
        error: danger,
      ),
      scaffoldBackgroundColor: ice,
    );
    OutlineInputBorder field(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: 1.4),
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    return base.copyWith(
      textTheme: GoogleFonts.readexProTextTheme(
        base.textTheme,
      ).apply(bodyColor: navy, displayColor: navy),
      appBarTheme: AppBarTheme(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        centerTitle: true,
        titleTextStyle: GoogleFonts.readexPro(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: buttonShape,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: field(line),
        enabledBorder: field(line),
        focusedBorder: field(blue),
        errorMaxLines: 3,
      ),
    );
  }
}
