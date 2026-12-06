import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colores de marca (azul marino elegante).
class GekoColors {
  static const navy = Color(0xFF0A1F44);
  static const navyDeep = Color(0xFF071630);
  static const navySoft = Color(0xFF123763);
  static const blue = Color(0xFF2F6BFF);
  static const gold = Color(0xFFD8B26A);
  static const red = Color(0xFFE5484D);
  static const green = Color(0xFF1FA971);
  static const headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0A1F44), Color(0xFF123763)],
  );
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A1F44), Color(0xFF1B3B6B)],
  );
}

/// Paleta de superficies según tema (claro "Azul Marino" / oscuro "Negro Ónix").
class Palette {
  final Color bg, card, ink, muted, line;
  final Color blueSoft, greenSoft, redSoft, goldSoft, tabbar;
  const Palette({
    required this.bg,
    required this.card,
    required this.ink,
    required this.muted,
    required this.line,
    required this.blueSoft,
    required this.greenSoft,
    required this.redSoft,
    required this.goldSoft,
    required this.tabbar,
  });

  static const light = Palette(
    bg: Color(0xFFEEF2F8),
    card: Colors.white,
    ink: Color(0xFF0E1B33),
    muted: Color(0xFF6C7C95),
    line: Color(0xFFE4EAF3),
    blueSoft: Color(0xFFEAF1FF),
    greenSoft: Color(0xFFE6F7F0),
    redSoft: Color(0xFFFDECEC),
    goldSoft: Color(0xFFFBF3E2),
    tabbar: Colors.white,
  );

  static const dark = Palette(
    bg: Color(0xFF0B1220),
    card: Color(0xFF131D33),
    ink: Color(0xFFE9EEF8),
    muted: Color(0xFF8FA0BC),
    line: Color(0xFF22304C),
    blueSoft: Color(0xFF182744),
    greenSoft: Color(0xFF132B21),
    redSoft: Color(0xFF2E1721),
    goldSoft: Color(0xFF2B2414),
    tabbar: Color(0xFF0B1220),
  );

  static Palette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

class AppTheme {
  static ThemeData light() => _base(Brightness.light);
  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: GekoColors.blue,
        brightness: brightness,
      ),
      scaffoldBackgroundColor: isDark ? Palette.dark.bg : Palette.light.bg,
    );
    return base.copyWith(
      textTheme: GoogleFonts.manropeTextTheme(base.textTheme),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
