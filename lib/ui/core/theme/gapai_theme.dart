import 'package:material_ui/material_ui.dart';

abstract final class GapaiColors {
  static const ink = Color(0xFF12141A);
  static const surface = Color(0xFF1C1F27);
  static const paper = Color(0xFFF6F1E8);
  static const accent = Color(0xFFE25B45);
  static const accentInk = Color(0xFFFFF8F5);
  static const muted = Color(0xFF9AA1AD);
  static const ok = Color(0xFF3C9A68);
  static const line = Color(0xFF343844);
}

ThemeData gapaiTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: GapaiColors.accent,
    onPrimary: GapaiColors.accentInk,
    secondary: dark ? GapaiColors.muted : const Color(0xFF5C6370),
    onSecondary: dark ? GapaiColors.ink : GapaiColors.paper,
    error: const Color(0xFFB3261E),
    onError: Colors.white,
    surface: dark ? GapaiColors.surface : GapaiColors.paper,
    onSurface: dark ? GapaiColors.paper : const Color(0xFF1A1C22),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? GapaiColors.ink : const Color(0xFFEFEAE1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 56)),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: dark ? GapaiColors.line : const Color(0xFFE2DCD2)),
      ),
    ),
  );
}
