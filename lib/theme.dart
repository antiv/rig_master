import 'package:material_ui/material_ui.dart';

/// Paleta boja inspirisana gitarskim pojačalima (Tolex, brušeni metal, tube glow).
class RigColors {
  // Pozadine i paneli
  static const bgPrimary = Color(0xFF0D0F14);
  static const bgSurface = Color(0xFF161922);
  static const bgCard = Color(0xFF1E222E);
  static const bgElevated = Color(0xFF262B3A);
  static const border = Color(0xFF2F364A);
  static const borderSubtle = Color(0xFF232838);

  // Tekst
  static const textPrimary = Color(0xFFF3F4F6);
  static const textSecondary = Color(0xFF9CA3AF);
  static const textMuted = Color(0xFF6B7280);

  // Akcenti (Tube Amber / Gold faceplate)
  static const amber = Color(0xFFF59E0B);
  static const amberLight = Color(0xFFFBBF24);
  static const amberGlow = Color(0x33F59E0B);

  // Kategorije i indikatori
  static const guitarCyan = Color(0xFF06B6D4);
  static const ampGold = Color(0xFFF59E0B);
  static const pedalCrimson = Color(0xFFEC4899);
  static const fxBlue = Color(0xFF3B82F6);
  static const ledGreen = Color(0xFF10B981);
  static const ledRed = Color(0xFFEF4444);
}

ThemeData buildRigTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: RigColors.bgPrimary,
    colorScheme: const ColorScheme.dark(
      primary: RigColors.amber,
      secondary: RigColors.guitarCyan,
      surface: RigColors.bgSurface,
      onPrimary: Color(0xFF111318),
      onSurface: RigColors.textPrimary,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: RigColors.bgPrimary,
      foregroundColor: RigColors.textPrimary,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: RigColors.bgCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: RigColors.border, width: 1),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: RigColors.bgSurface,
      hintStyle: const TextStyle(color: RigColors.textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: RigColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: RigColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: RigColors.amber, width: 1.5),
      ),
    ),
  );
}
