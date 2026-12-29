import 'package:flutter/material.dart';
import '../models/models.dart';

class FlipPalette {
  final Color background;
  final Color card;
  final Color cardSoft;
  final Color digit;
  final Color subtleText;
  final Color hingeLine;
  final Color pillBg;
  final Color pillItemBg;
  final Color pillActiveBg;
  final Color pillIcon;
  final Color pillActiveIcon;
  final Color accent;
  final Brightness brightness;

  const FlipPalette({
    required this.background,
    required this.card,
    required this.cardSoft,
    required this.digit,
    required this.subtleText,
    required this.hingeLine,
    required this.pillBg,
    required this.pillItemBg,
    required this.pillActiveBg,
    required this.pillIcon,
    required this.pillActiveIcon,
    required this.accent,
    required this.brightness,
  });

  static FlipPalette of(AppThemePreset preset) {
    switch (preset) {
      case AppThemePreset.cream:
        // Matches the uploaded minimalist flip clock layout image
        return const FlipPalette(
          background: Color(0xFFE5E0D8),
          card: Color(0xFFFBF9F6),
          cardSoft: Color(0xFFF2EFEA),
          digit: Color(0xFF2D2D2D),
          subtleText: Color(0xFF6B655D),
          hingeLine: Color(0xFFE5E0D8),
          pillBg: Color(0xFFFBF9F6),
          pillItemBg: Color(0xFFEFECE7),
          pillActiveBg: Color(0xFF2D2D2D),
          pillIcon: Color(0xFF2D2D2D),
          pillActiveIcon: Color(0xFFFBF9F6),
          accent: Color(0xFF3D6B59),
          brightness: Brightness.light,
        );
      case AppThemePreset.charcoal:
        return const FlipPalette(
          background: Color(0xFF121212),
          card: Color(0xFF1E1E1E),
          cardSoft: Color(0xFF282828),
          digit: Color(0xFFF0EDE8),
          subtleText: Color(0xFF9E9890),
          hingeLine: Color(0xFF121212),
          pillBg: Color(0xFF1E1E1E),
          pillItemBg: Color(0xFF2A2A2A),
          pillActiveBg: Color(0xFFF0EDE8),
          pillIcon: Color(0xFFE5E0D8),
          pillActiveIcon: Color(0xFF181818),
          accent: Color(0xFF6BBF9B),
          brightness: Brightness.dark,
        );
      case AppThemePreset.sage:
        return const FlipPalette(
          background: Color(0xFFD9E1DA),
          card: Color(0xFFF4F8F4),
          cardSoft: Color(0xFFE7EFE8),
          digit: Color(0xFF223328),
          subtleText: Color(0xFF536B5A),
          hingeLine: Color(0xFFD9E1DA),
          pillBg: Color(0xFFF4F8F4),
          pillItemBg: Color(0xFFE4ECE5),
          pillActiveBg: Color(0xFF2E523D),
          pillIcon: Color(0xFF223328),
          pillActiveIcon: Color(0xFFF4F8F4),
          accent: Color(0xFF2E523D),
          brightness: Brightness.light,
        );
      case AppThemePreset.sepia:
        return const FlipPalette(
          background: Color(0xFFE6D5C3),
          card: Color(0xFFFAF3EB),
          cardSoft: Color(0xFFF0E4D6),
          digit: Color(0xFF3E2E23),
          subtleText: Color(0xFF7A6353),
          hingeLine: Color(0xFFE6D5C3),
          pillBg: Color(0xFFFAF3EB),
          pillItemBg: Color(0xFFECE0D2),
          pillActiveBg: Color(0xFF5A3E2B),
          pillIcon: Color(0xFF3E2E23),
          pillActiveIcon: Color(0xFFFAF3EB),
          accent: Color(0xFF8C5A3C),
          brightness: Brightness.light,
        );
    }
  }
}

ThemeData buildAppTheme(AppThemePreset preset) {
  final p = FlipPalette.of(preset);
  final scheme = ColorScheme.fromSeed(
    seedColor: p.accent,
    brightness: p.brightness,
    surface: p.card,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: p.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.background,
    cardColor: p.card,
    appBarTheme: AppBarTheme(
      backgroundColor: p.background,
      foregroundColor: p.digit,
      elevation: 0,
      centerTitle: false,
    ),
    textTheme: ThemeData(brightness: p.brightness).textTheme.apply(
          bodyColor: p.digit,
          displayColor: p.digit,
        ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
  );
}
