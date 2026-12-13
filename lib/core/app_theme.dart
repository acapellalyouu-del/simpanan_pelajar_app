import 'package:material_ui/material_ui.dart';

import 'brand.dart';
import 'config.dart';
import 'models.dart';

/// Tema aktif dari backend. Disimpan global supaya semua layar bisa ikut.
abstract final class AppTheme {
  static final ValueNotifier<ThemeInfo?> active = ValueNotifier<ThemeInfo?>(null);

  static ThemeInfo get current => active.value ?? const ThemeInfo(code: 'default', name: 'Default');

  static bool get isEventTheme => current.code != 'default';

  static Color get primary => _color('primary', SimPelColors.emeraldDark);

  static Color get primaryDark => _color('primary_dark', SimPelColors.authBtn);

  static Color get accent => _color('accent', SimPelColors.emerald700);

  static Color get surface => _color('surface', SimPelColors.babyblueSoft);

  static String resolveImage(String? url) {
    if (url == null || url.isEmpty) return '';
    if (url.startsWith('http')) return url;
    final base = Config.apiBaseUrl.replaceFirst(RegExp(r'/api/v1/?$'), '');
    return '$base$url';
  }

  static Color _color(String key, Color fallback) {
    final value = current.config[key];
    if (value is String && value.startsWith('#')) {
      final hex = value.replaceFirst('#', '');
      final parsed = int.tryParse(hex.length == 6 ? 'FF$hex' : hex, radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return fallback;
  }
}