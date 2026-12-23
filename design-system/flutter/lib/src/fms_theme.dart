// FMS Design System v1.0.0 | MIT License | (c) 2026 FMS Projects
import 'package:material_ui/material_ui.dart';

/// Tema FMS. Pakai di MaterialApp:
/// `MaterialApp(theme: FmsTheme.light(), darkTheme: FmsTheme.dark())`
abstract final class FmsTheme {
  static const double radius = 14;
  static const Duration duration = Duration(milliseconds: 450);
  static const Curve spring = Cubic(0.34, 1.55, 0.64, 1);

  /// Daftarkan font-nya di pubspec.yaml. Tanpa itu Flutter memakai font bawaan.
  static const String fontFamily = 'Plus Jakarta Sans';

  static const Color success = Color(0xFF16794A);
  static const Color warning = Color(0xFF9A5700);

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFFFB800),
    onPrimary: Color(0xFF2F1C00),
    primaryContainer: Color(0xFFFEECCE),
    onPrimaryContainer: Color(0xFF875F00),
    secondary: Color(0xFF241A07),
    onSecondary: Color(0xFFFFFFFF),
    error: Color(0xFFC8232C),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF241A07),
    onSurfaceVariant: Color(0xFF695F4E),
    surfaceContainerHighest: Color(0xFFF9F6F0),
    outline: Color(0xFF695F4E),
    outlineVariant: Color(0xFFE3DDD3),
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFFC527),
    onPrimary: Color(0xFF2F1C00),
    primaryContainer: Color(0xFF483207),
    onPrimaryContainer: Color(0xFFFFC527),
    secondary: Color(0xFFF7F3EC),
    onSecondary: Color(0xFF20180B),
    error: Color(0xFFFF8F87),
    onError: Color(0xFF3A0505),
    surface: Color(0xFF20180B),
    onSurface: Color(0xFFF7F3EC),
    onSurfaceVariant: Color(0xFFB9B0A0),
    surfaceContainerHighest: Color(0xFF2D2413),
    outline: Color(0xFFB9B0A0),
    outlineVariant: Color(0xFF493E2B),
  );

  static ThemeData light() => _build(lightScheme);
  static ThemeData dark() => _build(darkScheme);

  static ThemeData _build(ColorScheme scheme) {
    final RoundedRectangleBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: scheme.surface,
      dividerColor: scheme.outlineVariant,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        shape: shape.copyWith(side: BorderSide(color: scheme.outlineVariant)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
