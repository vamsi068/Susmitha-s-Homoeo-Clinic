import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class ClinicColors {
  ClinicColors._();

  // Brand Deep & Primary Teals (exact match to design mockups)
  static const Color topBarTeal = Color(0xFF0A4E48);
  static const Color footerTeal = Color(0xFF0D5952);
  static const Color footerBottomTeal = Color(0xFF08423C);
  static const Color deepTealHeading = Color(0xFF0D4D46);
  static const Color primaryTeal = Color(0xFF1A8479);
  static const Color primaryTealLight = Color(0xFF289F92);
  static const Color trustStripLeft = Color(0xFF5BB3A5);
  static const Color trustStripRight = Color(0xFF47A193);

  // Surfaces & Soft Mint Tints
  static const Color heroMintTop = Color(0xFFEAF6F3);
  static const Color heroMintBottom = Color(0xFFF7FCFA);
  static const Color softMintBg = Color(0xFFE6F4F0);
  static const Color softMintCard = Color(0xFFE9F6F2);
  static const Color mintWave = Color(0xFFCDE9E3);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE1EFEA);
  static const Color inputBorder = Color(0xFFD5E3DF);

  // Text Colors
  static const Color textDark = Color(0xFF163532);
  static const Color textBody = Color(0xFF4A6562);
  static const Color textMuted = Color(0xFF6B8582);

  // Accents
  static const Color whatsappGreen = Color(0xFF25B85D);
  static const Color whatsappGreenDark = Color(0xFF1DA450);
  static const Color goldAccent = Color(0xFFC8A14B);
  static const Color closedRedBg = Color(0xFFFDEEEE);
  static const Color closedRedText = Color(0xFFC74A4A);
}

class ClinicTheme {
  ClinicTheme._();

  static const double maxContentWidth = 1220;

  static ThemeData buildTheme() {
    final sansFamily = GoogleFonts.plusJakartaSans().fontFamily;
    return ThemeData(
      useMaterial3: true,
      fontFamily: sansFamily,
      scaffoldBackgroundColor: ClinicColors.pureWhite,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ClinicColors.primaryTeal,
        primary: ClinicColors.primaryTeal,
        secondary: ClinicColors.deepTealHeading,
        surface: ClinicColors.pureWhite,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ClinicColors.pureWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        hintStyle: GoogleFonts.plusJakartaSans(
          color: const Color(0xFF8AA09D),
          fontSize: 13.5,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: ClinicColors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: ClinicColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: ClinicColors.primaryTeal, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: ClinicColors.closedRedText),
        ),
      ),
    );
  }

  static TextStyle serifDisplay({
    double size = 48,
    FontWeight weight = FontWeight.w700,
    Color color = ClinicColors.deepTealHeading,
    FontStyle fontStyle = FontStyle.normal,
    double height = 1.12,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: size,
      fontWeight: weight,
      color: color,
      fontStyle: fontStyle,
      height: height,
    );
  }

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = ClinicColors.textBody,
    double height = 1.55,
    double? letterSpacing,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF0E4F49).withValues(alpha: 0.07),
          blurRadius: 22,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get subtleShadow => [
        BoxShadow(
          color: const Color(0xFF0E4F49).withValues(alpha: 0.05),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];
}
