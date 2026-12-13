import 'package:material_ui/material_ui.dart';

import 'preferences.dart';

(Color, Color) readingColors(ReaderPalette palette) => switch (palette) {
  ReaderPalette.paper => (const Color(0xFFFFFFFF), const Color(0xFF222222)),
  ReaderPalette.sepia => (const Color(0xFFF5ECD7), const Color(0xFF5B4636)),
  ReaderPalette.ink => (const Color(0xFF121212), const Color(0xFFB8B8B8)),
};

ThemeData readerTheme(ReaderPalette palette) {
  final dark = palette == ReaderPalette.ink;
  final (background, foreground) = readingColors(palette);
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xFF47695B),
    brightness: dark ? Brightness.dark : Brightness.light,
  ).copyWith(surface: background, onSurface: foreground);
  final base = ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: foreground,
    ),
    dividerTheme: DividerThemeData(color: foreground.withValues(alpha: .15)),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainer.withValues(alpha: .48),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: foreground,
      displayColor: foreground,
    ),
  );
}
