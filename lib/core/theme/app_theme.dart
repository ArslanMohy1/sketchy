import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme_service.dart';

class AppTheme {
  static ThemeData get baseTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: const Color(0xFF0B0C10),
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
    );
  }

  static TextStyle get headerStyle => GoogleFonts.spaceGrotesk(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        color: Colors.white,
        letterSpacing: 1.2,
      );
}

class GlassScaffold extends StatelessWidget {
  final Widget body;
  final Widget? bottomNavigationBar;
  final PreferredSizeWidget? appBar;

  const GlassScaffold({super.key, required this.body, this.bottomNavigationBar, this.appBar});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final theme = ThemeService.to.currentTheme.value;
      return Scaffold(
        backgroundColor: theme.backgroundColor,
        appBar: appBar,
        bottomNavigationBar: bottomNavigationBar,
        body: Stack(
          children: [
            // Abstract background glow 1
            Positioned(
              top: -100,
              left: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.primaryColor.withValues(alpha: 0.15),
                ),
              ),
            ),
            // Abstract background glow 2
            Positioned(
              bottom: -100,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.secondaryColor.withValues(alpha: 0.15),
                ),
              ),
            ),
            // Heavy blur over the background
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
              child: Container(color: Colors.transparent),
            ),
            // Main content
            body,
          ],
        ),
      );
    });
  }
}
