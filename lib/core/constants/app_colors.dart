import 'package:flutter/material.dart';

/// Paleta do UrbInclusiva, extraída do protótipo no Figma.
///
/// As cores com prefixo `hc` formam a variante de alto contraste.
///
/// Contrastes (WCAG):
///  - branco sobre [brandPrimary]   ≈ 12:1  (ótimo)
///  - [brandPrimary] sobre [alertAction] ≈ 6:1   (bom)
///  - branco sobre [alertAction]    ≈ 2:1   (ruim, evitar para texto/ícones)
abstract final class AppColors {
  // Marca
  static const Color brandPrimary = Color(0xFF1A365D);
  static const Color brandHover = Color(0xFF2A4365);
  static const Color alertAction = Color(0xFFF6AD55);
  static const Color alertHover = Color(0xFFDD6B20);

  /// Ações destrutivas/sair: laranja escuro com bom contraste no fundo claro.
  static const Color exitAction = Color(0xFFB8470A);

  // Superfícies e texto
  static const Color bgPrincipal = Color(0xFFF7FAFC);
  static const Color bgSurface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF2D3748);
  static const Color textSecondary = Color(0xFF4A5568);
  static const Color borderLine = Color(0xFFE2E8F0);

  // Alto contraste (modo claro, derivado da paleta acima)
  static const Color hcBrandPrimary = Color(0xFF0B1F3A);
  static const Color hcAlertAction = Color(0xFFB8470A);
  static const Color hcAlertHover = Color(0xFF8A2E00);
  static const Color hcBgPrincipal = Color(0xFFFFFFFF);
  static const Color hcBgSurface = Color(0xFFFFFFFF);
  static const Color hcTextPrimary = Color(0xFF000000);
  static const Color hcTextSecondary = Color(0xFF1A202C);
  static const Color hcBorderLine = Color(0xFF0B1F3A);
  static const Color hcError = Color(0xFFB00020);
}
