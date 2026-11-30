import 'package:flutter/material.dart';

const Color brandRed = Color(0xFFB8080E);
const Color brandRedDeep = Color(0xFF6B0203);
const Color brandRedLight = Color(0xFFD93A3F);
const Color brandGold = Color(0xFFC9A24C);
const Color brandGoldSoft = Color(0xFFF0DDB4);
const Color creamBg = Color(0xFFFDF4EA);
const Color warmSurface = Color(0xFFF6EBDD);
const Color espressoBg = Color(0xFF15100E);
const Color espressoCard = Color(0xFF1F1815);
const Color espressoSoft = Color(0xFF2A221F);
const Color charcoal = Color(0xFF191412);
const Color successGreen = Color(0xFF1E8E5A);

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: brandRed,
    brightness: brightness,
    primary: dark ? brandRedLight : brandRed,
    onPrimary: Colors.white,
    secondary: brandGold,
    onSecondary: charcoal,
    surface: dark ? espressoCard : Colors.white,
    onSurface: dark ? const Color(0xFFF6EFE7) : charcoal,
  ).copyWith(
    outlineVariant: dark ? const Color(0xFF352C28) : const Color(0xFFE7DFD3),
    surfaceContainerHighest: dark ? espressoSoft : warmSurface,
    onSurfaceVariant: dark ? const Color(0xFFBBAFA4) : const Color(0xFF6B615A),
  );

  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Cairo',
    scaffoldBackgroundColor: dark ? espressoBg : creamBg,
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: dark ? espressoBg : creamBg,
      titleTextStyle: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 17,
        fontWeight: FontWeight.w900,
        color: scheme.onSurface,
      ),
      iconTheme: IconThemeData(color: scheme.onSurface),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? espressoSoft : warmSurface.withValues(alpha: .55),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 13),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 12.5),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

IconData themeIcon(ThemeMode m) => m == ThemeMode.light
    ? Icons.light_mode_outlined
    : m == ThemeMode.dark
        ? Icons.dark_mode_outlined
        : Icons.brightness_auto_outlined;

String themeLabel(ThemeMode m) =>
    m == ThemeMode.light ? 'فاتح' : m == ThemeMode.dark ? 'غامق' : 'تلقائي';
