import 'package:flutter/material.dart';
import 'package:leyline/domain/enums/enums.dart';

/// The canonical colors of a terminal/editor color scheme.
///
/// This is the single source of truth used to build a Material 3 [ColorScheme]
/// that matches each palette as closely as possible.
class AppColorSchemePalette {
  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color primary;
  final Color secondary;
  final Color foreground;
  final Color error;

  const AppColorSchemePalette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.primary,
    required this.secondary,
    required this.foreground,
    required this.error,
  });
}

/// Terminal/editor color schemes offered by the app.
///
/// [AppColorSchemeType.classic] is intentionally NOT mapped here: it must
/// reproduce today's accent-seeded Material 3 theme, so it is delegated to
/// [AppAccentColorType.getThemeData] (see the switch in `app_widget.dart`).
const Map<AppColorSchemeType, AppColorSchemePalette> appColorSchemePalettes = {
  AppColorSchemeType.gruvbox: AppColorSchemePalette(
    brightness: Brightness.dark,
    background: Color(0xFF282828),
    surface: Color(0xFF1D2021),
    primary: Color(0xFF83A598), // blue
    secondary: Color(0xFF8EC07C), // aqua / green
    foreground: Color(0xFFEBDBB2),
    error: Color(0xFFFB4934), // bright red
  ),
  AppColorSchemeType.dracula: AppColorSchemePalette(
    brightness: Brightness.dark,
    background: Color(0xFF282A36),
    surface: Color(0xFF21222C),
    primary: Color(0xFFBD93F9), // purple
    secondary: Color(0xFF8BE9FD), // cyan
    foreground: Color(0xFFF8F8F2),
    error: Color(0xFFFF5555), // red
  ),
  AppColorSchemeType.nord: AppColorSchemePalette(
    brightness: Brightness.dark,
    background: Color(0xFF2E3440), // nord0
    surface: Color(0xFF3B4252), // nord1
    primary: Color(0xFF88C0D0), // nord8 frost
    secondary: Color(0xFFA3BE8C), // nord14 green
    foreground: Color(0xFFD8DEE9), // nord4
    error: Color(0xFFBF616A), // nord11 red
  ),
  AppColorSchemeType.solarized: AppColorSchemePalette(
    brightness: Brightness.dark,
    background: Color(0xFF002B36), // base03
    surface: Color(0xFF073642), // base02
    primary: Color(0xFF268BD2), // blue
    secondary: Color(0xFF2AA198), // cyan
    foreground: Color(0xFF839496), // base0
    error: Color(0xFFDC322F), // red
  ),
  AppColorSchemeType.oneDark: AppColorSchemePalette(
    brightness: Brightness.dark,
    background: Color(0xFF282C34),
    surface: Color(0xFF21252B),
    primary: Color(0xFF61AFEF), // blue
    secondary: Color(0xFF98C379), // green
    foreground: Color(0xFFABB2BF),
    error: Color(0xFFE06C75), // red
  ),
  AppColorSchemeType.tokyoNight: AppColorSchemePalette(
    brightness: Brightness.dark,
    background: Color(0xFF1A1B26),
    surface: Color(0xFF16161E),
    primary: Color(0xFF7AA2F7), // blue
    secondary: Color(0xFFBB9AF7), // magenta
    foreground: Color(0xFFC0CAF5),
    error: Color(0xFFF7768E), // red
  ),
  AppColorSchemeType.catppuccin: AppColorSchemePalette(
    brightness: Brightness.dark,
    background: Color(0xFF1E1E2E), // base
    surface: Color(0xFF181825), // mantle
    primary: Color(0xFF89B4FA), // blue
    secondary: Color(0xFFA6E3A1), // green
    foreground: Color(0xFFCDD6F4), // text
    error: Color(0xFFF38BA8), // red
  ),
  AppColorSchemeType.monokai: AppColorSchemePalette(
    brightness: Brightness.dark,
    background: Color(0xFF272822),
    surface: Color(0xFF1F201D),
    primary: Color(0xFFA6E22E), // green
    secondary: Color(0xFF66D9EF), // cyan / blue
    foreground: Color(0xFFF8F8F2),
    error: Color(0xFFF92672), // red / pink
  ),
  AppColorSchemeType.ayu: AppColorSchemePalette(
    brightness: Brightness.dark,
    background: Color(0xFF0B0E14),
    surface: Color(0xFF141921),
    primary: Color(0xFF59C2FF), // blue
    secondary: Color(0xFFAAD94C), // green
    foreground: Color(0xFFB3B1AD),
    error: Color(0xFFF07178), // red
  ),
  AppColorSchemeType.cyberpunk: AppColorSchemePalette(
    brightness: Brightness.dark,
    background: Color(0xFF0F0F1A),
    surface: Color(0xFF1A1A2E),
    primary: Color(0xFFFF2E88), // neon magenta
    secondary: Color(0xFF00FFF9), // neon cyan
    foreground: Color(0xFFE0E0FF),
    error: Color(0xFFFF003C), // neon red
  ),
};

extension AppColorSchemeTypeExtensions on AppColorSchemeType {
  bool get isClassic => this == AppColorSchemeType.classic;

  /// The palette colors of this scheme.
  ///
  /// Throws for [AppColorSchemeType.classic], which is handled by the
  /// accent-seeded path instead.
  AppColorSchemePalette get palette => appColorSchemePalettes[this]!;

  /// Builds the [ThemeData] for a terminal palette.
  ///
  /// Non-classic schemes always use the palette's canonical brightness (most
  /// are dark), regardless of the base [AppThemeType] selected in the app; the
  /// base theme setting only influences the `classic` (accent-seeded) scheme.
  ThemeData getThemeData({bool useDarkAmoledTheme = false}) {
    final palette = this.palette;
    final colorScheme = ColorScheme(
      brightness: palette.brightness,
      background: palette.background,
      onBackground: palette.foreground,
      surface: palette.surface,
      onSurface: palette.foreground,
      primary: palette.primary,
      onPrimary: _contrastColor(palette.primary),
      secondary: palette.secondary,
      onSecondary: _contrastColor(palette.secondary),
      error: palette.error,
      onError: _contrastColor(palette.error),
    );

    var themeData = ThemeData.from(colorScheme: colorScheme, useMaterial3: true);

    // We honor the (donation-gated) dark amoled setting for non-classic dark
    // schemes too, applying the exact same near-black surface overrides as the
    // classic dark path, so the behavior stays consistent across all schemes.
    if (useDarkAmoledTheme && palette.brightness == Brightness.dark) {
      const almostBlackColor = Color.fromARGB(255, 20, 20, 20);
      themeData = themeData.copyWith(
        scaffoldBackgroundColor: Colors.black,
        popupMenuTheme: const PopupMenuThemeData(color: almostBlackColor),
        bottomSheetTheme: const BottomSheetThemeData(backgroundColor: almostBlackColor),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(backgroundColor: almostBlackColor),
        dialogTheme: const DialogThemeData(backgroundColor: almostBlackColor),
        cardColor: almostBlackColor,
        colorScheme: colorScheme.copyWith(surface: almostBlackColor),
      );
    }
    return themeData;
  }
}

/// Picks black or white depending on how bright [color] is, so text drawn on
/// top of it stays readable.
Color _contrastColor(Color color) => color.computeLuminance() > 0.4 ? Colors.black : Colors.white;
