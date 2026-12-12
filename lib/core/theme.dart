import 'package:material_ui/material_ui.dart';

/// Design tokens for the "aurora glass" look: deep gradient backdrops,
/// translucent cards, and vivid accent gradients.
class Palette {
  const Palette({
    required this.dark,
    required this.bg,
    required this.card,
    required this.cardStrong,
    required this.border,
    required this.ink,
    required this.muted,
  });

  final bool dark;
  final Color bg;
  final Color card;
  final Color cardStrong;
  final Color border;
  final Color ink;
  final Color muted;

  static const violet = Color(0xFF7C5CFF);
  static const pink = Color(0xFFFF5CA8);
  static const cyan = Color(0xFF22D3EE);
  static const lime = Color(0xFF8BE05A);
  static const amber = Color(0xFFFFB547);
  static const coral = Color(0xFFFF7A59);
  static const success = Color(0xFF34D399);
  static const danger = Color(0xFFFF5C7A);

  static const brand = LinearGradient(
    colors: [violet, pink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const ocean = LinearGradient(
    colors: [Color(0xFF3B82F6), cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const sunset = LinearGradient(
    colors: [coral, amber],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const mint = LinearGradient(
    colors: [Color(0xFF10B981), lime],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const berry = LinearGradient(
    colors: [Color(0xFF9333EA), pink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const darkPalette = Palette(
    dark: true,
    bg: Color(0xFF0B0919),
    card: Color(0x14FFFFFF),
    cardStrong: Color(0x24FFFFFF),
    border: Color(0x1FFFFFFF),
    ink: Color(0xFFF6F4FF),
    muted: Color(0xFFA9A4C9),
  );

  static const lightPalette = Palette(
    dark: false,
    bg: Color(0xFFF4F1FF),
    card: Color(0xD9FFFFFF),
    cardStrong: Color(0xFFFFFFFF),
    border: Color(0x1F4A36B8),
    ink: Color(0xFF17132E),
    muted: Color(0xFF6B6789),
  );

  static Palette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? darkPalette
      : lightPalette;
}

/// A signature colour for each language so every course feels distinct.
Color accentFor(String languageId) {
  switch (languageId) {
    case 'fr':
      return const Color(0xFF5B8CFF);
    case 'es':
      return const Color(0xFFFF7A59);
    case 'de':
      return const Color(0xFFFFB547);
    case 'it':
      return const Color(0xFF34D399);
    case 'pt':
      return const Color(0xFF22C55E);
    case 'ja':
      return const Color(0xFFFF5C7A);
    case 'hi':
      return const Color(0xFFFF9F43);
    case 'ko':
      return const Color(0xFF6C8BFF);
    case 'zh':
      return const Color(0xFFEF4444);
    case 'ar':
      return const Color(0xFF14B8A6);
    case 'ru':
      return const Color(0xFF60A5FA);
    case 'nl':
      return const Color(0xFFFB923C);
    case 'tr':
      return const Color(0xFFF43F5E);
    default:
      return Palette.violet;
  }
}

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark
      ? Palette.darkPalette
      : Palette.lightPalette;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: Palette.violet,
        brightness: brightness,
      ).copyWith(
        primary: Palette.violet,
        onPrimary: Colors.white,
        surface: p.dark ? const Color(0xFF151230) : Colors.white,
        onSurface: p.ink,
      );

  const shape16 = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.bg,
    fontFamily: 'Roboto',
    splashFactory: InkRipple.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: p.ink,
        fontSize: 19,
        fontWeight: FontWeight.w800,
        letterSpacing: -.3,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.dark
          ? const Color(0xF2120F26)
          : const Color(0xF2FFFFFF),
      surfaceTintColor: Colors.transparent,
      indicatorColor: Palette.violet.withValues(alpha: .24),
      height: 68,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(color: p.ink, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Palette.violet,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 52),
        shape: shape16,
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        minimumSize: const Size(0, 52),
        side: BorderSide(color: p.border),
        shape: shape16,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.muted,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.dark ? const Color(0xFF1A1636) : Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.dark ? const Color(0xFF15122E) : Colors.white,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.dark ? const Color(0xFF2A2550) : const Color(0xFF17132E),
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: Palette.violet,
      thumbColor: Palette.pink,
      inactiveTrackColor: p.border,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Palette.violet,
    ),
  );
}

final ThemeData lightTheme = buildTheme(Brightness.light);
final ThemeData darkTheme = buildTheme(Brightness.dark);
