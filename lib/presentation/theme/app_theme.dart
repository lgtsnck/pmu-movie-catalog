import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static ThemeData dark() => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF67C6B4),
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: const Color(0xFF101619),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      filled: true,
    ),
  );
}
