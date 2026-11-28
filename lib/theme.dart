import 'package:flutter/material.dart';

const Color navy = Color(0xFF142C4C);
const Color navyDeep = Color(0xFF0B192E);
const Color gold = Color(0xFFC9A24B);
const Color goldSoft = Color(0xFFE7CE96);
const Color cream = Color(0xFFF7F4ED);
const Color ink = Color(0xFF1B2738);
const Color successGreen = Color(0xFF1E8E5A);

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: navy,
    brightness: brightness,
    primary: dark ? goldSoft : navy,
    onPrimary: dark ? navyDeep : Colors.white,
    secondary: gold,
    onSecondary: navyDeep,
    surface: dark ? const Color(0xFF13233B) : Colors.white,
    onSurface: dark ? const Color(0xFFF1F4F9) : ink,
  ).copyWith(
    outlineVariant: dark ? const Color(0xFF2B4160) : const Color(0xFFE5DFD3),
    surfaceContainerHighest: dark ? const Color(0xFF1C3050) : const Color(0xFFEDE8DC),
    onSurfaceVariant: dark ? const Color(0xFFAEC0D8) : const Color(0xFF5D6B7E),
  );

  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Cairo',
    scaffoldBackgroundColor: dark ? navyDeep : cream,
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: dark ? navyDeep : cream,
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
      fillColor: dark ? const Color(0xFF13233B) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        textStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 13),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        textStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 12),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? const Color(0xFF10203A) : Colors.white,
      indicatorColor: dark ? const Color(0xFF274066) : const Color(0xFFEBE4D4),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w800),
      ),
    ),
  );
}

IconData themeIcon(ThemeMode m) => m == ThemeMode.light
    ? Icons.light_mode_outlined
    : m == ThemeMode.dark
        ? Icons.dark_mode_outlined
        : Icons.brightness_auto;

String themeLabel(ThemeMode m) =>
    m == ThemeMode.light ? 'فاتح' : m == ThemeMode.dark ? 'غامق' : 'حسب النظام';
