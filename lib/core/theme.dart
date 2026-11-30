import 'package:flutter/material.dart';

class AppTheme {
  // Cores Extraídas do Figma
  static const Color background = Color(0xFF0D1117); // Fundo escuro principal
  static const Color surface = Color(0xFF161B22); // Fundo dos cards
  static const Color primary = Color(0xFF3B82F6); // Azul vibrante dos botões
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF8B949E);

  // Cores Semânticas
  static const Color success = Color(0xFF10B981); // Verde
  static const Color warning = Color(0xFFF59E0B); // Amarelo/Laranja
  static const Color error = Color(0xFFEF4444); // Vermelho

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        surface: surface,
        error: error,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        shadowColor: Colors.black54,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        shape: Border(
          bottom: BorderSide(color: Color(0xFF21262D), width: 1),
        ),
      ),
      fontFamily: 'Inter',

      // Estilo dos Botões
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // Estilo Padronizado dos Inputs (TextFields) em todo o app
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: background,
        prefixIconColor: primary,
        suffixIconColor: textSecondary,
        hintStyle: TextStyle(
          color: textSecondary.withValues(alpha: 0.55),
          fontSize: 13,
        ),
        labelStyle: const TextStyle(color: textPrimary, fontSize: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primary, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      // Estilo dos Cards
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
