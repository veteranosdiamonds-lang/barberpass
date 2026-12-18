import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const Color black = Color(0xFF101010);
  static const Color gold = Color(0xFFD6A85F);
  static const Color background = Color(0xFF080808);

  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: gold,
      colorScheme: const ColorScheme.dark(
        primary: gold,
        secondary: gold,
        surface: black,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: gold,
        elevation: 0,
      ),
      useMaterial3: true,
    );
  }
}
