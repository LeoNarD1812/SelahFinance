import 'package:flutter/material.dart';

/// Paleta moderna aireada con acentos pastel suaves y alto contraste en texto.
abstract final class AppColors {
  static const primario = Color(0xFF161922);
  static const primarioOscuro = Color(0xFF0C0E14);
  static const fondo = Color(0xFFF3F6FB);
  static const superficie = Color(0xFFFFFFFF);
  static const brilloDurazno = Color(0xFFFFE5D4);
  static const brilloAzul = Color(0xFFDCE7FF);
  static const acentoAzul = Color(0xFF5D6FE2);

  static const texto = Color(0xFF141824);
  static const textoSecundario = Color(0xFF667085);
  static const textoTenue = Color(0xFF98A2B3);
  static const borde = Color(0xFFE4ECF6);
  static const chip = Color(0xFFEEF2F8);

  // Mayordomía (diezmos y ofrendas): tono durazno luminoso
  static const terracota = Color(0xFFDC764C);
  static const terracotaTinte = Color(0xFFFFECE0);
  static const terracotaOscuro = Color(0xFF4F2415);

  // Tipos de movimiento
  static const ingreso = Color(0xFF16A36E);
  static const gasto = Color(0xFF1E2433);
  static const pagoDeuda = Color(0xFF5D6FE2);
  static const aporteMeta = primario;

  // Semáforo
  static const verde = Color(0xFF16A36E);
  static const verdeTinte = Color(0xFFE1F6EE);
  static const ambar = Color(0xFFE58E35);
  static const ambarTinte = Color(0xFFFFF0DC);
  static const rojo = Color(0xFFE04F5F);
  static const rojoTinte = Color(0xFFFFE5E8);

  // Categorías sugeridas
  static const categorias = <String, Color>{
    'Vivienda': Color(0xFF5B7CF0),
    'Alimentación': Color(0xFF9C7A1F),
    'Transporte': Color(0xFF1A9E8F),
    'Salud': Color(0xFFB05E9B),
    'Educación': Color(0xFF7A6BE0),
    'Deudas': Color(0xFF5E6778),
    'Ocio': Color(0xFFE07D42),
  };
}
