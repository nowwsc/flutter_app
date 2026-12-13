import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static ThemeData light() {
    const seed = Color(0xFF276749);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seed,
      surface: const Color(0xFFFBFCFA),
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF5F7F4),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: Color(0xFFF5F7F4),
        surfaceTintColor: Color(0x00000000),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }
}
