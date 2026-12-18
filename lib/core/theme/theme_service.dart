import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomTheme {
  final String name;
  final Color primaryColor;
  final Color secondaryColor;
  final Color backgroundColor;
  final List<Color> gradientColors;

  const CustomTheme({
    required this.name,
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
    required this.gradientColors,
  });

  /// Readable text color for content drawn on top of [primaryColor].
  Color get onPrimaryColor =>
      ThemeData.estimateBrightnessForColor(primaryColor) == Brightness.dark
          ? Colors.white
          : Colors.black;
}

class ThemeService extends GetxService {
  static ThemeService get to => Get.find();
  
  late SharedPreferences _prefs;
  static const String _themeKey = 'selected_theme';
  
  final Rx<CustomTheme> currentTheme = themes[0].obs;
  
  static const List<CustomTheme> themes = [
    CustomTheme(
      name: 'Neon Cyberpunk',
      primaryColor: Color(0xFF00E5FF),
      secondaryColor: Color(0xFFD500F9),
      backgroundColor: Color(0xFF0B0C10),
      gradientColors: [Color(0xFF00E5FF), Color(0xFFD500F9)],
    ),
    CustomTheme(
      name: 'Sunset Glow',
      primaryColor: Color(0xFFFF512F),
      secondaryColor: Color(0xFFDD2476),
      backgroundColor: Color(0xFF140004),
      gradientColors: [Color(0xFFFF512F), Color(0xFFDD2476)],
    ),
    CustomTheme(
      name: 'Deep Ocean',
      primaryColor: Color(0xFF02AAB0),
      secondaryColor: Color(0xFF00CDAC),
      backgroundColor: Color(0xFF001115),
      gradientColors: [Color(0xFF02AAB0), Color(0xFF00CDAC)],
    ),
    CustomTheme(
      name: 'Emerald Forest',
      primaryColor: Color(0xFF11998E),
      secondaryColor: Color(0xFF38EF7D),
      backgroundColor: Color(0xFF001A10),
      gradientColors: [Color(0xFF11998E), Color(0xFF38EF7D)],
    ),
    CustomTheme(
      name: 'Rose Gold',
      primaryColor: Color(0xFFFDC830),
      secondaryColor: Color(0xFFF37335),
      backgroundColor: Color(0xFF1C0A06),
      gradientColors: [Color(0xFFFDC830), Color(0xFFF37335)],
    ),
    CustomTheme(
      name: 'Midnight Amethyst',
      primaryColor: Color(0xFF8E2DE2),
      secondaryColor: Color(0xFF4A00E0),
      backgroundColor: Color(0xFF0B0014),
      gradientColors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
    ),
    CustomTheme(
      name: 'Crimson Ember',
      primaryColor: Color(0xFFED213A),
      secondaryColor: Color(0xFF93291E),
      backgroundColor: Color(0xFF150202),
      gradientColors: [Color(0xFFED213A), Color(0xFF93291E)],
    ),
    CustomTheme(
      name: 'Solar Flare',
      primaryColor: Color(0xFFFFB75E),
      secondaryColor: Color(0xFFED8F03),
      backgroundColor: Color(0xFF170E01),
      gradientColors: [Color(0xFFFFB75E), Color(0xFFED8F03)],
    ),
    CustomTheme(
      name: 'Arctic Frost',
      primaryColor: Color(0xFF2980B9),
      secondaryColor: Color(0xFF6DD5FA),
      backgroundColor: Color(0xFF03141F),
      gradientColors: [Color(0xFF2980B9), Color(0xFF6DD5FA), Color(0xFFFFFFFF)],
    ),
    CustomTheme(
      name: 'Monochrome Slate',
      primaryColor: Color(0xFF8E9EAB),
      secondaryColor: Color(0xFFEEF2F3),
      backgroundColor: Color(0xFF0E1113),
      gradientColors: [Color(0xFF8E9EAB), Color(0xFFEEF2F3)],
    ),
  ];

  Future<ThemeService> init() async {
    _prefs = await SharedPreferences.getInstance();
    final savedThemeIndex = _prefs.getInt(_themeKey) ?? 0;
    if (savedThemeIndex >= 0 && savedThemeIndex < themes.length) {
      currentTheme.value = themes[savedThemeIndex];
    }
    return this;
  }
  
  void setTheme(CustomTheme theme) {
    currentTheme.value = theme;
    _prefs.setInt(_themeKey, themes.indexOf(theme));
  }
}
