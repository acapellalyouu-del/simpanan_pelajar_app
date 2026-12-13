import 'package:google_fonts/google_fonts.dart' as google_fonts;
import 'package:material_ui/material_ui.dart' as ui show TextTheme;

/// Ubah TextTheme google_fonts (tipe flutter/material) ke TextTheme
/// punya material_ui — bentuknya sama tapi kelasnya beda.
ui.TextTheme jakartaTextTheme() {
  final source = google_fonts.GoogleFonts.plusJakartaSansTextTheme();
  return ui.TextTheme(
    displayLarge: source.displayLarge,
    displayMedium: source.displayMedium,
    displaySmall: source.displaySmall,
    headlineLarge: source.headlineLarge,
    headlineMedium: source.headlineMedium,
    headlineSmall: source.headlineSmall,
    titleLarge: source.titleLarge,
    titleMedium: source.titleMedium,
    titleSmall: source.titleSmall,
    bodyLarge: source.bodyLarge,
    bodyMedium: source.bodyMedium,
    bodySmall: source.bodySmall,
    labelLarge: source.labelLarge,
    labelMedium: source.labelMedium,
    labelSmall: source.labelSmall,
  );
}
