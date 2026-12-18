import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme_service.dart';

/// Stitch design system color tokens
class AppColors {
  // Primary — Neon Cyan
  static const Color primaryCyan = Color(0xFF00F2FF);
  static const Color primaryOnDark = Color(0xFFE1FDFF);     // text on dark bg
  static const Color primaryContainer = Color(0xFF00F2FF);  // filled active states

  // Secondary — Magenta
  static const Color magenta = Color(0xFFFE00FE);
  static const Color secondaryOnDark = Color(0xFFFFABF3);

  // Surfaces
  static const Color surfaceDim = Color(0xFF131313);
  static const Color surfaceContainer = Color(0xFF1F1F1F);
  static const Color surfaceContainerHigh = Color(0xFF2A2A2A);
  static const Color surfaceContainerHighest = Color(0xFF353535);

  // On-surface
  static const Color onSurface = Color(0xFFE2E2E2);
  static const Color onSurfaceVariant = Color(0xFFB9CACB);
  static const Color outlineVariant = Color(0xFF3A494B);

  // Error
  static const Color error = Color(0xFFFFB4AB);

  // Glass panel
  static Color get glassBg => Colors.white.withValues(alpha: 0.05);
  static Color get glassBorder => Colors.white.withValues(alpha: 0.1);
  static Color get glassBorderBright => Colors.white.withValues(alpha: 0.2);

  // Neon glow helpers
  static Color get cyanGlow => primaryCyan.withValues(alpha: 0.3);
  static Color get magentaGlow => magenta.withValues(alpha: 0.25);
}

class AppTheme {
  static ThemeData get baseTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: Colors.black,
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
    );
  }

  /// Space Grotesk headline — neon cyan glow on dark
  static TextStyle get headerStyle => GoogleFonts.spaceGrotesk(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryOnDark,
        letterSpacing: -0.5,
        shadows: [
          Shadow(
            color: AppColors.primaryCyan.withValues(alpha: 0.4),
            blurRadius: 12,
          ),
        ],
      );

  /// Space Grotesk — body variant
  static TextStyle get labelCaps => GoogleFonts.spaceGrotesk(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.6,
        color: AppColors.onSurfaceVariant,
      );

  /// Inter body
  static TextStyle get bodySm => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurfaceVariant,
      );
}

/// Glassmorphic scaffold matching the Stitch atmospheric HUD aesthetic
class GlassScaffold extends StatelessWidget {
  final Widget body;
  final Widget? bottomNavigationBar;
  final PreferredSizeWidget? appBar;

  const GlassScaffold({
    super.key,
    required this.body,
    this.bottomNavigationBar,
    this.appBar,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final theme = ThemeService.to.currentTheme.value;
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: appBar,
        bottomNavigationBar: bottomNavigationBar,
        body: Stack(
          children: [
            // Atmospheric orb — Cyan top-left
            Positioned(
              top: -120,
              left: -120,
              child: Container(
                width: 500,
                height: 500,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      theme.primaryColor.withValues(alpha: 0.18),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Atmospheric orb — Magenta/Secondary mid-right
            Positioned(
              top: MediaQuery.of(context).size.height * 0.4,
              right: -180,
              child: Container(
                width: 600,
                height: 600,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      theme.secondaryColor.withValues(alpha: 0.14),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Atmospheric orb — subtle Cyan bottom-left
            Positioned(
              bottom: -150,
              left: MediaQuery.of(context).size.width * 0.2,
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      theme.primaryColor.withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Main content above orbs
            body,
          ],
        ),
      );
    });
  }
}

/// Reusable glass panel widget matching Stitch glass-panel style
class GlassPanel extends StatelessWidget {
  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final Border? border;
  final double blurSigma;

  const GlassPanel({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding,
    this.border,
    this.blurSigma = 20,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: AppColors.glassBg,
            borderRadius: borderRadius ?? BorderRadius.circular(16),
            border: border ??
                Border.all(color: AppColors.glassBorder, width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}
