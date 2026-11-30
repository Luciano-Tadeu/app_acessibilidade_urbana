import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

/// Temas do app: claro padrão e uma variante de alto contraste, ambos com
/// alvos de toque grandes.
abstract final class AppTheme {
  static const double _minTouchTarget = 48;
  static const double _radius = 12;

  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.brandPrimary,
      onPrimary: Colors.white,
      secondary: AppColors.alertAction,
      // Texto/ícone escuro sobre laranja (alerta): branco não tem contraste suficiente.
      onSecondary: AppColors.brandPrimary,
      tertiary: AppColors.alertHover,
      onTertiary: Colors.white,
      error: Colors.red,
      onError: Colors.white,
      surface: AppColors.bgSurface,
      onSurface: AppColors.textPrimary,
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
    );

    return ThemeData(
      textTheme: GoogleFonts.redHatDisplayTextTheme(),
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bgPrincipal,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandPrimary,
          foregroundColor: Colors.white,
          minimumSize: const Size(_minTouchTarget, _minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.brandPrimary,
          minimumSize: const Size(_minTouchTarget, _minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          side: const BorderSide(color: AppColors.brandPrimary, width: 2),
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.alertAction,
        foregroundColor: AppColors.brandPrimary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.borderLine),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.borderLine),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.brandPrimary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.bgSurface,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColors.brandPrimary,
        thumbColor: AppColors.brandPrimary,
        inactiveTrackColor: AppColors.borderLine,
        trackHeight: 6,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.brandHover,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: shape,
      ),
    );
  }

  /// Variante de alto contraste: fundo branco puro, texto preto e bordas
  /// espessas, mantendo as cores de marca da paleta principal.
  static ThemeData get highContrast {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.hcBrandPrimary,
      onPrimary: Colors.white,
      secondary: AppColors.alertAction,
      onSecondary: AppColors.hcBrandPrimary,
      tertiary: AppColors.hcAlertHover,
      onTertiary: Colors.white,
      error: AppColors.hcError,
      onError: Colors.white,
      surface: AppColors.hcBgSurface,
      onSurface: AppColors.hcTextPrimary,
      outline: AppColors.hcBorderLine,
      outlineVariant: AppColors.hcBorderLine,
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
    );

    final textTheme = GoogleFonts.redHatDisplayTextTheme().apply(
      bodyColor: AppColors.hcTextPrimary,
      displayColor: AppColors.hcTextPrimary,
    );

    return ThemeData(
      textTheme: textTheme,
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.hcBgPrincipal,
      dividerColor: AppColors.hcBorderLine,
      dividerTheme: const DividerThemeData(
        color: AppColors.hcBorderLine,
        thickness: 1.5,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.hcBrandPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.hcBrandPrimary,
          foregroundColor: Colors.white,
          minimumSize: const Size(_minTouchTarget, _minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.hcBrandPrimary,
          minimumSize: const Size(_minTouchTarget, _minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          side: const BorderSide(color: AppColors.hcBorderLine, width: 3),
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.hcAlertAction,
        foregroundColor: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.hcBgSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.hcBorderLine, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.hcBorderLine, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide:
              const BorderSide(color: AppColors.hcBrandPrimary, width: 3),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.hcError, width: 3),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.hcError, width: 3),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.hcBgSurface,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColors.hcBrandPrimary,
        thumbColor: AppColors.hcBrandPrimary,
        inactiveTrackColor: AppColors.hcBorderLine,
        trackHeight: 8,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.hcTextPrimary,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: shape,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : AppColors.hcBrandPrimary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.hcBrandPrimary
              : Colors.white,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(AppColors.hcBorderLine),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.hcBrandPrimary,
        textColor: AppColors.hcTextPrimary,
      ),
    );
  }
}
