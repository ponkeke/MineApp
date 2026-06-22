import 'package:flutter/material.dart';

class AppColors {
  static const Color azulOscuro = Color(0xFF0A1F3F);
  static const Color grafito = Color(0xFF2C3E50);
  static const Color blanco = Color(0xFFFFFFFF);
  static const Color naranjaIndustrial = Color(0xFFE67E22);
  static const Color grisClaro = Color(0xFFF0F2F5);
  static const Color grisMedio = Color(0xFF95A5A6);
  static const Color grisTexto = Color(0xFF7F8C8D);
  static const Color verdeStock = Color(0xFF27AE60);
  static const Color amarilloStock = Color(0xFFF1C40F);
  static const Color rojoStock = Color(0xFFE74C3C);
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.azulOscuro,
        onPrimary: AppColors.blanco,
        secondary: AppColors.naranjaIndustrial,
        onSecondary: AppColors.blanco,
        tertiary: AppColors.grafito,
        onTertiary: AppColors.blanco,
        error: AppColors.rojoStock,
        onError: AppColors.blanco,
        surface: AppColors.blanco,
        onSurface: AppColors.azulOscuro,
      ),
      scaffoldBackgroundColor: AppColors.grisClaro,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.azulOscuro,
        foregroundColor: AppColors.blanco,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.blanco,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.grisClaro),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.naranjaIndustrial, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.naranjaIndustrial,
          foregroundColor: AppColors.blanco,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
        ),
      ),
    );
  }
}
