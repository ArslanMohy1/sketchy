import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_controller.dart';
import '../../core/theme/theme_service.dart';
import '../../core/theme/app_theme.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    // Responsive card heights clamped to screen size
    final screenH = MediaQuery.of(context).size.height;
    final bentoH = (screenH * 0.33).clamp(200.0, 320.0);
    final bannerH = (screenH * 0.14).clamp(100.0, 150.0);

    return GlassScaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Top App Bar ─────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Obx(() {
                      final theme = ThemeService.to.currentTheme.value;
                      return Text(
                        'Sketchy',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryOnDark,
                          letterSpacing: -0.5,
                          shadows: [
                            Shadow(
                              color: theme.primaryColor.withValues(alpha: 0.4),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                      );
                    }),
                    // Profile avatar
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                        color: AppColors.surfaceContainerHighest,
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: Colors.white54,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Workspace heading ────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      'Workspace',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryOnDark,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Precision tools for modern skin art.\nSelect a module to begin your session.',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // ── Bento Grid ───────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Row 1: AR Tracing (large) + Tattoo Stencil (narrow)
                  // FIX: Removed IntrinsicHeight — use explicit SizedBox height from MediaQuery
                  SizedBox(
                    height: bentoH,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // AR Tracing — hero card
                        Expanded(
                          flex: 5,
                          child: _BentoCard(
                            leftBorderColor: AppColors.primaryCyan.withValues(alpha: 0.5),
                            onTap: controller.navigateToTracing,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Obx(() {
                                  final theme = ThemeService.to.currentTheme.value;
                                  return Icon(
                                    Icons.camera_alt_rounded,
                                    color: theme.primaryColor,
                                    size: 36,
                                  );
                                }),
                                const SizedBox(height: 10),
                                Text(
                                  'AR Tracing',
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryOnDark,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Trace gallery photos with live camera overlay for perfect placement.',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: AppColors.onSurfaceVariant,
                                    height: 1.4,
                                  ),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 14),
                                Obx(() {
                                  final theme = ThemeService.to.currentTheme.value;
                                  return _NeonPillButton(
                                    label: 'LAUNCH',
                                    icon: Icons.arrow_forward_ios_rounded,
                                    color: theme.primaryColor,
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Tattoo Stencil — secondary card
                        Expanded(
                          flex: 3,
                          child: _BentoCard(
                            topBorderColor: AppColors.magenta.withValues(alpha: 0.5),
                            onTap: controller.navigateToStencil,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Icon(
                                  Icons.layers_rounded,
                                  color: AppColors.secondaryOnDark,
                                  size: 28,
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Tattoo\nStencil',
                                      style: GoogleFonts.spaceGrotesk(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.secondaryOnDark,
                                        height: 1.2,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'High-contrast thermal stencils.',
                                      style: GoogleFonts.inter(
                                        fontSize: 10,
                                        color: AppColors.onSurfaceVariant,
                                        height: 1.4,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 12),
                                    // Progress bar — FIX: FractionallySizedBox instead of double.infinity * 0.67
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        LayoutBuilder(
                                          builder: (context, constraints) {
                                            return ClipRRect(
                                              borderRadius: BorderRadius.circular(999),
                                              child: SizedBox(
                                                height: 3,
                                                width: constraints.maxWidth,
                                                child: Stack(
                                                  children: [
                                                    // Background track
                                                    Container(
                                                      color: Colors.white.withValues(alpha: 0.1),
                                                    ),
                                                    // Fill at 67%
                                                    FractionallySizedBox(
                                                      widthFactor: 0.67,
                                                      child: Container(
                                                        decoration: BoxDecoration(
                                                          color: AppColors.secondaryOnDark,
                                                          borderRadius: BorderRadius.circular(999),
                                                          boxShadow: [
                                                            BoxShadow(
                                                              color: AppColors.magenta.withValues(alpha: 0.5),
                                                              blurRadius: 6,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'EFFICIENCY 67%',
                                          style: GoogleFonts.spaceGrotesk(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.2,
                                            color: AppColors.secondaryOnDark.withValues(alpha: 0.7),
                                          ),
                                          textScaler: TextScaler.noScaling,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Row 2: Calligraphy — wide banner card (responsive height)
                  SizedBox(
                    height: bannerH,
                    child: _BentoCard(
                      rightBorderColor: AppColors.primaryCyan.withValues(alpha: 0.4),
                      onTap: controller.navigateToCalligraphy,
                      child: Row(
                        children: [
                          // Icon box
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: AppColors.glassBg,
                              border: Border.all(
                                color: AppColors.primaryCyan.withValues(alpha: 0.2),
                              ),
                            ),
                            child: const Icon(
                              Icons.edit_note_rounded,
                              color: AppColors.primaryOnDark,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Text
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Calligraphy Master',
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryOnDark,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Trace elegant hollow outlines with custom brush physics.',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: AppColors.onSurfaceVariant,
                                    height: 1.4,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Badges
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _BadgeChip(label: '24 BRUSHES', isPrimary: false),
                              const SizedBox(height: 5),
                              _BadgeChip(label: 'PRO TOOL', isPrimary: true),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Row 3: Pencil Sketch — wide banner card
                  SizedBox(
                    height: bannerH,
                    child: _BentoCard(
                      bottomBorderColor: AppColors.secondaryOnDark.withValues(alpha: 0.5),
                      onTap: controller.navigateToSketch,
                      child: Row(
                        children: [
                          // Icon box
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: AppColors.glassBg,
                              border: Border.all(
                                color: AppColors.secondaryOnDark.withValues(alpha: 0.2),
                              ),
                            ),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: AppColors.secondaryOnDark,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Text
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Pencil Sketch',
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryOnDark,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Convert photos into realistic graphite sketches instantly.',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: AppColors.onSurfaceVariant,
                                    height: 1.4,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Badges
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _BadgeChip(label: 'NEW', isPrimary: true),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Row 4: Digital Sketch — wide banner card
                  SizedBox(
                    height: bannerH,
                    child: _BentoCard(
                      bottomBorderColor: AppColors.primaryCyan.withValues(alpha: 0.5),
                      onTap: controller.navigateToDigitalSketch,
                      child: Row(
                        children: [
                          // Icon box
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: AppColors.glassBg,
                              border: Border.all(
                                color: AppColors.primaryCyan.withValues(alpha: 0.2),
                              ),
                            ),
                            child: const Icon(
                              Icons.draw_rounded,
                              color: AppColors.primaryCyan,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Text
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Digital Sketch',
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryOnDark,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Load a photo and digitally draw or sketch over it directly on your screen.',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: AppColors.onSurfaceVariant,
                                    height: 1.4,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Badges
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _BadgeChip(label: 'NEW', isPrimary: true),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bottom padding for nav bar — responsive to safe area
                  SizedBox(height: MediaQuery.of(context).viewPadding.bottom + 84),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Reusable bento card ──────────────────────────────────────────────────────

class _BentoCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? leftBorderColor;
  final Color? topBorderColor;
  final Color? rightBorderColor;
  final Color? bottomBorderColor;

  const _BentoCard({
    required this.child,
    this.onTap,
    this.leftBorderColor,
    this.topBorderColor,
    this.rightBorderColor,
    this.bottomBorderColor,
  });

  @override
  State<_BentoCard> createState() => _BentoCardState();
}

class _BentoCardState extends State<_BentoCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              // FIX: No fixed height here — height is set on the SizedBox parent
              decoration: BoxDecoration(
                color: AppColors.glassBg,
                borderRadius: BorderRadius.circular(24),
                // FIX: Uniform border color — Flutter requires all sides same color with borderRadius
                border: Border.all(color: AppColors.glassBorder, width: 1),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Accent left strip
                  if (widget.leftBorderColor != null)
                    Positioned(
                      left: 0, top: 0, bottom: 0,
                      child: Container(
                        width: 3,
                        decoration: BoxDecoration(
                          color: widget.leftBorderColor,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(24),
                            bottomLeft: Radius.circular(24),
                          ),
                        ),
                      ),
                    ),
                  // Accent top strip
                  if (widget.topBorderColor != null)
                    Positioned(
                      top: 0, left: 0, right: 0,
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: widget.topBorderColor,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(24),
                            topRight: Radius.circular(24),
                          ),
                        ),
                      ),
                    ),
                  // Accent right strip
                  if (widget.rightBorderColor != null)
                    Positioned(
                      right: 0, top: 0, bottom: 0,
                      child: Container(
                        width: 3,
                        decoration: BoxDecoration(
                          color: widget.rightBorderColor,
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(24),
                            bottomRight: Radius.circular(24),
                          ),
                        ),
                      ),
                    ),
                  // Accent bottom strip
                  if (widget.bottomBorderColor != null)
                    Positioned(
                      bottom: 0, left: 0, right: 0,
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: widget.bottomBorderColor,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(24),
                            bottomRight: Radius.circular(24),
                          ),
                        ),
                      ),
                    ),
                  // Card content (padded)
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: widget.child,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Neon pill button ─────────────────────────────────────────────────────────

class _NeonPillButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _NeonPillButton({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
              color: Colors.black,
            ),
            textScaler: TextScaler.noScaling,
          ),
          const SizedBox(width: 5),
          Icon(icon, size: 10, color: Colors.black),
        ],
      ),
    );
  }
}

// ── Badge chip ───────────────────────────────────────────────────────────────

class _BadgeChip extends StatelessWidget {
  final String label;
  final bool isPrimary;

  const _BadgeChip({required this.label, required this.isPrimary});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isPrimary
            ? AppColors.primaryCyan.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isPrimary
              ? AppColors.primaryCyan.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: isPrimary ? AppColors.primaryOnDark : AppColors.onSurfaceVariant,
        ),
        textScaler: TextScaler.noScaling,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
