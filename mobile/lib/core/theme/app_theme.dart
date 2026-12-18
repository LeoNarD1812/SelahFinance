import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Tema Material 3 luminoso con superficies escarchadas, píldoras oscuras y tipografía Epilogue.
abstract final class AppTheme {
  static ThemeData claro() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primario,
        primary: AppColors.primario,
        secondary: AppColors.terracota,
        surface: AppColors.superficie,
        error: AppColors.rojo,
      ),
      scaffoldBackgroundColor: AppColors.fondo,
    );

    final texto = GoogleFonts.epilogueTextTheme(base.textTheme).apply(
      bodyColor: AppColors.texto,
      displayColor: AppColors.texto,
    );

    return base.copyWith(
      textTheme: texto,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.texto,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 62,
        titleTextStyle: texto.headlineSmall?.copyWith(fontSize: 24, fontWeight: FontWeight.w800),
      ),
      cardTheme: CardThemeData(
        color: AppColors.superficie,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.borde),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.superficie,
        selectedColor: AppColors.primario,
        side: const BorderSide(color: AppColors.borde),
        shape: const StadiumBorder(),
        labelStyle: texto.labelLarge?.copyWith(color: AppColors.textoSecundario, fontWeight: FontWeight.w600),
        secondaryLabelStyle: texto.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
        showCheckmark: false,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? AppColors.primario : AppColors.superficie.withValues(alpha: 0.9),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : AppColors.textoSecundario,
          ),
          side: const WidgetStatePropertyAll(BorderSide(color: AppColors.borde)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(999))),
          textStyle: WidgetStatePropertyAll(texto.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
          padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primario,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: texto.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.superficie.withValues(alpha: 0.9),
          foregroundColor: AppColors.texto,
          side: const BorderSide(color: AppColors.borde),
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: texto.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.superficie.withValues(alpha: 0.95),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.borde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.borde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.primario, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.superficie,
        indicatorColor: AppColors.chip,
        labelTextStyle: WidgetStatePropertyAll(
          texto.labelSmall?.copyWith(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primario,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
