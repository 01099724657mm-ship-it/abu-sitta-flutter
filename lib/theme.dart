import 'package:flutter/material.dart';

/* ------------------------------------------------------------------ */
/* Abu Sitta brand palette                                             */
/* Deep red, warm cream and a touch of gold, as in the shop identity.   */
/* ------------------------------------------------------------------ */

const Color brandRed = Color(0xFFB8080E);
const Color brandRedDeep = Color(0xFF6B0203);
const Color brandRedDark = Color(0xFF8E0A10);
const Color brandRedLight = Color(0xFFD93A3F);
const Color brandGold = Color(0xFFE8B54A);
const Color brandGoldSoft = Color(0xFFF0DDB4);
const Color creamBg = Color(0xFFFBF4E9);
const Color creamCard = Color(0xFFFFFCF7);
const Color creamSoft = Color(0xFFF6EADB);
const Color softPink = Color(0xFFFBEBEA);
const Color ink = Color(0xFF2A1A17);
const Color mutedInk = Color(0xFF8A7B72);
const Color warmSurface = Color(0xFFF6EBDD);
const Color espressoBg = Color(0xFF0F0808);
const Color espressoCard = Color(0xFF1B0F0F);
const Color espressoSoft = Color(0xFF271515);
const Color charcoal = Color(0xFF191412);
const Color successGreen = Color(0xFF1E8E5A);

/* Royal identity: near-black with red and gold. */
const Color royalBlack = Color(0xFF080404);
const Color royalPanel = Color(0xFF130B0B);
const Color royalGold = Color(0xFFF2C64D);
const Color royalGoldDeep = Color(0xFFB07D1E);

const LinearGradient goldGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFF9DE93), Color(0xFFE8B54A), Color(0xFFB47C1C)],
);

const LinearGradient goldBorderGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFF7D77A), Color(0xFFC9962F), Color(0xFFF7D77A)],
);

const LinearGradient royalRedGradient = LinearGradient(
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
  colors: [Color(0xFFE01A1F), Color(0xFF8E0508)],
);

const LinearGradient redGradient = LinearGradient(
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
  colors: [brandRed, brandRedDeep],
);

const LinearGradient redGradientSoft = LinearGradient(
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
  colors: [Color(0xFFC50C13), Color(0xFF8E0508)],
);

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: brandRed,
    brightness: brightness,
    primary: dark ? brandRedLight : brandRed,
    onPrimary: Colors.white,
    secondary: brandGold,
    onSecondary: charcoal,
    surface: dark ? espressoCard : creamCard,
    onSurface: dark ? const Color(0xFFF6EFE7) : ink,
  ).copyWith(
    outlineVariant: dark ? const Color(0xFF352C28) : const Color(0xFFEFE2D2),
    surfaceContainerHighest: dark ? espressoSoft : warmSurface,
    onSurfaceVariant: dark ? const Color(0xFFBBAFA4) : mutedInk,
  );

  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Cairo',
    scaffoldBackgroundColor: dark ? espressoBg : creamBg,
    canvasColor: dark ? espressoCard : creamCard,
    iconTheme: IconThemeData(color: scheme.onSurfaceVariant),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: scheme.primary,
      selectionColor: scheme.primary.withValues(alpha: .24),
      selectionHandleColor: scheme.primary,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: dark ? espressoCard : creamCard,
      modalBackgroundColor: dark ? espressoCard : creamCard,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: scheme.onSurfaceVariant.withValues(alpha: .55),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: dark ? espressoCard : creamCard,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        fontFamily: 'Cairo',
        fontWeight: FontWeight.w900,
        color: scheme.onSurface,
        fontSize: 18,
      ),
      contentTextStyle: TextStyle(
        fontFamily: 'Cairo',
        color: scheme.onSurfaceVariant,
        fontSize: 13,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.primary.withValues(alpha: .14),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: false,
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
    cardTheme: CardThemeData(
      color: dark ? espressoCard : creamCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .9)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? espressoSoft : creamCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      hintStyle: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 12.5,
        color: scheme.onSurfaceVariant,
      ),
      labelStyle: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 13,
        color: scheme.onSurfaceVariant,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: dark ? brandRedLight : brandRed,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        textStyle: const TextStyle(
            fontFamily: 'Cairo', fontWeight: FontWeight.w900, fontSize: 13),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: dark ? brandGoldSoft : brandRed,
        side: BorderSide(
            color: dark ? const Color(0xFF4A3A34) : const Color(0xFFE8D9C6)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        textStyle: const TextStyle(
            fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 12.5),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: dark ? brandGoldSoft : brandRed,
        textStyle: const TextStyle(
            fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 12),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? espressoSoft : ink,
      contentTextStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 12.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

IconData themeIcon(ThemeMode m) => m == ThemeMode.light
    ? Icons.light_mode_outlined
    : m == ThemeMode.dark
        ? Icons.dark_mode_outlined
        : Icons.brightness_auto_outlined;

String themeLabel(ThemeMode m) => m == ThemeMode.light
    ? 'فاتح'
    : m == ThemeMode.dark
        ? 'غامق'
        : 'تلقائي';

/* ------------------------------------------------------------------ */
/* Theme-aware palette for the hand-drawn page families.               */
/* Every "royal" page reads its colors from here instead of            */
/* hardcoding dark values, so light mode actually looks light.         */
/* ------------------------------------------------------------------ */

class AppPalette {
  final bool dark;
  const AppPalette(this.dark);

  static AppPalette of(BuildContext context) =>
      AppPalette(Theme.of(context).brightness == Brightness.dark);

  // Backgrounds
  Color get pageBg => dark ? const Color(0xFF0B0404) : creamBg;
  Color get cardBg => dark ? const Color(0xFF1A1A1A) : creamCard;
  Color get panelBg => dark ? const Color(0xFF231010) : creamCard;
  Color get panelBgDeep => dark ? const Color(0xFF090404) : creamSoft;
  Color get chipBg => dark ? const Color(0xFF160909) : creamCard;

  // Borders & shadows
  Color get cardBorder => dark
      ? Colors.white.withValues(alpha: .07)
      : const Color(0xFFEFE2D2);
  Color get strongBorder => dark
      ? const Color(0xFF4A3A34)
      : const Color(0xFFE8D9C6);

  // Text
  Color get text => dark ? Colors.white : ink;
  Color get textMuted => dark ? const Color(0xFFB9B3AD) : mutedInk;
  Color get textSoft => dark ? const Color(0xFFF0EAE2) : ink;

  // Accent glows (softer in light mode so cards don't look smudged)
  Color get redGlow => dark ? const Color(0x66E01A1F) : const Color(0x22E01A1F);
  Color get goldGlow =>
      dark ? const Color(0x55E8B54A) : const Color(0x33E8B54A);
}
