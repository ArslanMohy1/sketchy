import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'stencil_controller.dart';
import '../../core/theme/theme_service.dart';
import '../../core/theme/app_theme.dart';

class StencilEditorView extends GetView<StencilController> {
  const StencilEditorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Atmospheric orbs ────────────────────────────────────
          Positioned(
            top: -120,
            left: -120,
            child: Container(
              width: 500,
              height: 500,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x2500F2FF), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -200,
            right: -150,
            child: Container(
              width: 600,
              height: 600,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x1EFE00FE), Colors.transparent],
                ),
              ),
            ),
          ),

          // ── Main column ─────────────────────────────────────────
          Column(
            children: [
              SafeArea(bottom: false, child: _buildAppBar()),
              Expanded(
                child: Stack(
                  children: [
                    // Canvas area — leave room for bottom panel
                    // FIX: Use MediaQuery safe-area-aware bottom offset
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: 220 + MediaQuery.of(context).viewPadding.bottom,
                      ),
                      child: _buildCanvas(),
                    ),

                    // Vertical tool strip (left)
                    Positioned(
                      left: 16,
                      top: 0,
                      bottom: 220 + MediaQuery.of(context).viewPadding.bottom,
                      child: Center(child: _buildVerticalToolStrip()),
                    ),

                    // Loading overlay
                    Obx(() {
                      if (!controller.isProcessing.value) {
                        return const SizedBox.shrink();
                      }
                      return Container(
                        color: Colors.black.withValues(alpha: 0.5),
                        child: Center(
                          child: Obx(() {
                            final theme = ThemeService.to.currentTheme.value;
                            return CircularProgressIndicator(
                              color: theme.primaryColor,
                              strokeWidth: 2,
                              strokeCap: StrokeCap.round,
                            );
                          }),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),

          // ── Bottom control panel ────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomPanel(context),
          ),
        ],
      ),
    );
  }

  // ── Inline App Bar ──────────────────────────────────────────────────────

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          // Menu icon
          GestureDetector(
            onTap: () => Get.back(),
            child: _GlassIconButton(
              icon: Icons.arrow_back_ios_new_rounded,
              size: 18,
            ),
          ),
          const SizedBox(width: 16),
          // Title
          Obx(() {
            final theme = ThemeService.to.currentTheme.value;
            return Text(
              'Sketchy',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryOnDark,
                letterSpacing: -0.4,
                shadows: [
                  Shadow(
                    color: theme.primaryColor.withValues(alpha: 0.4),
                    blurRadius: 14,
                  ),
                ],
              ),
            );
          }),
          const Spacer(),
          // Avatar
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              color: AppColors.surfaceContainerHighest,
            ),
            child: const Icon(Icons.person_rounded, size: 18, color: Colors.white54),
          ),
        ],
      ),
    );
  }

  // ── Canvas area ──────────────────────────────────────────────────────────

  Widget _buildCanvas() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.glassBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Image or placeholder
                Obx(() {
                  if (controller.processedImageBytes.value == null) {
                    return GestureDetector(
                      onTap: controller.pickImage,
                      child: Center(
                        child: Obx(() {
                          final theme = ThemeService.to.currentTheme.value;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(22),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: theme.primaryColor.withValues(alpha: 0.08),
                                  border: Border.all(
                                    color: theme.primaryColor.withValues(alpha: 0.4),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: theme.primaryColor.withValues(alpha: 0.2),
                                      blurRadius: 24,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.add_photo_alternate_rounded,
                                  size: 48,
                                  color: theme.primaryColor,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'TAP TO PICK AN IMAGE',
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    );
                  }
                  return InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 5.0,
                    child: Center(
                      child: Image.memory(
                        controller.processedImageBytes.value!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                }),

                // Focus corner brackets — exact Stitch design
                Positioned(
                  top: 14, left: 14,
                  child: _CornerBracket(corner: _Corner.topLeft),
                ),
                Positioned(
                  top: 14, right: 14,
                  child: _CornerBracket(corner: _Corner.topRight),
                ),
                Positioned(
                  bottom: 14, left: 14,
                  child: _CornerBracket(corner: _Corner.bottomLeft),
                ),
                Positioned(
                  bottom: 14, right: 14,
                  child: _CornerBracket(corner: _Corner.bottomRight),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Vertical floating tool strip ─────────────────────────────────────────

  Widget _buildVerticalToolStrip() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: AppColors.glassBg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pick image
              _ToolIcon(
                icon: Icons.add_photo_alternate_rounded,
                toolIndex: 0,
                tooltip: 'Pick Image',
                onTap: controller.pickImage,
              ),
              const SizedBox(height: 16),
              // Save to gallery
              _ToolIcon(
                icon: Icons.save_alt_rounded,
                toolIndex: 1,
                tooltip: 'Save',
                onTap: controller.saveToGallery,
              ),
              const SizedBox(height: 16),
              // Re-process / contrast
              _ToolIcon(
                icon: Icons.contrast_rounded,
                toolIndex: 2,
                tooltip: 'Re-process',
                onTap: controller.reProcess,
              ),
              const SizedBox(height: 16),
              // Undo last adjustment
              _ToolIcon(
                icon: Icons.undo_rounded,
                toolIndex: 3,
                tooltip: 'Undo',
                onTap: () async => controller.undo(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Bottom control panel ─────────────────────────────────────────────────

  Widget _buildBottomPanel(BuildContext context) {
    // FIX: Add viewPadding.bottom so panel clears gesture nav bar on Android
    final safeBottom = MediaQuery.of(context).viewPadding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + safeBottom),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.glassBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.6),
                  blurRadius: 40,
                  offset: const Offset(0, -10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Threshold slider row
                Obx(() {
                  final theme = ThemeService.to.currentTheme.value;
                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'THRESHOLD BALANCE',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            '${controller.threshold.value.toInt()}',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: theme.primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SliderTheme(
                        // FIX: Use Builder widget context, not Get.context! which may be stale
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 2,
                          thumbShape: _NeonThumbShape(color: theme.primaryColor),
                          activeTrackColor: theme.primaryColor,
                          inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
                          overlayShape: SliderComponentShape.noOverlay,
                        ),
                        child: Slider(
                          value: controller.threshold.value,
                          min: 0,
                          max: 255,
                          onChanged: controller.updateThreshold,
                        ),
                      ),
                    ],
                  );
                }),
                const SizedBox(height: 14),
                // Action buttons
                Row(
                  children: [
                    // Pick image
                    Expanded(
                      child: _StencilActionButton(
                        icon: Icons.add_photo_alternate_rounded,
                        label: 'Pick Image',
                        onTap: controller.pickImage,
                        isPrimary: false,
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Save
                    Expanded(
                      child: _StencilActionButton(
                        icon: Icons.save_alt_rounded,
                        label: 'Save',
                        onTap: controller.saveToGallery,
                        isPrimary: false,
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Print PDF — neon primary
                    Expanded(
                      child: Obx(() {
                        final theme = ThemeService.to.currentTheme.value;
                        return _StencilActionButton(
                          icon: Icons.picture_as_pdf_rounded,
                          label: 'Print PDF',
                          onTap: controller.printPdf,
                          isPrimary: true,
                          primaryColor: theme.primaryColor,
                        );
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Corner bracket widget ──────────────────────────────────────────────────

enum _Corner { topLeft, topRight, bottomLeft, bottomRight }

class _CornerBracket extends StatelessWidget {
  final _Corner corner;
  const _CornerBracket({required this.corner});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(18, 18),
      painter: _CornerPainter(corner: corner),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final _Corner corner;
  _CornerPainter({required this.corner});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryCyan.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    final w = size.width;
    final h = size.height;

    switch (corner) {
      case _Corner.topLeft:
        canvas.drawLine(Offset(0, h), Offset(0, 0), paint);
        canvas.drawLine(Offset(0, 0), Offset(w, 0), paint);
        break;
      case _Corner.topRight:
        canvas.drawLine(Offset(0, 0), Offset(w, 0), paint);
        canvas.drawLine(Offset(w, 0), Offset(w, h), paint);
        break;
      case _Corner.bottomLeft:
        canvas.drawLine(Offset(0, 0), Offset(0, h), paint);
        canvas.drawLine(Offset(0, h), Offset(w, h), paint);
        break;
      case _Corner.bottomRight:
        canvas.drawLine(Offset(w, 0), Offset(w, h), paint);
        canvas.drawLine(Offset(0, h), Offset(w, h), paint);
        break;
    }
  }

  @override
  bool shouldRepaint(_CornerPainter old) => false;
}

// ── Tool icon with active glow dot ────────────────────────────────────────

class _ToolIcon extends StatefulWidget {
  final IconData icon;
  final int toolIndex;
  final String tooltip;
  final Future<void> Function() onTap;

  const _ToolIcon({
    required this.icon,
    required this.toolIndex,
    required this.tooltip,
    required this.onTap,
  });

  @override
  State<_ToolIcon> createState() => _ToolIconState();
}

class _ToolIconState extends State<_ToolIcon> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<StencilController>();
    return Obx(() {
      final theme = ThemeService.to.currentTheme.value;
      final isActive = ctrl.activeTool.value == widget.toolIndex;
      return Tooltip(
        message: widget.tooltip,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) async {
            setState(() => _pressed = false);
            await widget.onTap();
          },
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? 0.85 : 1.0,
            duration: const Duration(milliseconds: 100),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive
                    ? theme.primaryColor.withValues(alpha: 0.18)
                    : Colors.transparent,
                border: isActive
                    ? Border.all(
                        color: theme.primaryColor.withValues(alpha: 0.5),
                        width: 1.5,
                      )
                    : null,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Icon(
                    widget.icon,
                    size: 22,
                    color: isActive
                        ? theme.primaryColor
                        : AppColors.onSurfaceVariant,
                  ),
                  if (isActive)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: theme.primaryColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: theme.primaryColor.withValues(alpha: 0.8),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

// ── Stencil action button ──────────────────────────────────────────────────

class _StencilActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;
  final Color? primaryColor;

  const _StencilActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isPrimary,
    this.primaryColor,
  });

  @override
  State<_StencilActionButton> createState() => _StencilActionButtonState();
}

class _StencilActionButtonState extends State<_StencilActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.isPrimary
        ? (widget.primaryColor ?? AppColors.primaryCyan)
        : AppColors.glassBg;
    final textColor =
        widget.isPrimary ? Colors.black : AppColors.primaryOnDark;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: widget.isPrimary
                ? null
                : Border.all(color: AppColors.glassBorder),
            boxShadow: widget.isPrimary
                ? [
                    BoxShadow(
                      color: (widget.primaryColor ?? AppColors.primaryCyan)
                          .withValues(alpha: 0.4),
                      blurRadius: 16,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 15, color: textColor),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  widget.label,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: textColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: TextScaler.noScaling,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Glass icon button ──────────────────────────────────────────────────────

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final double size;
  const _GlassIconButton({required this.icon, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.glassBg,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Icon(icon, size: size, color: AppColors.primaryOnDark),
        ),
      ),
    );
  }
}

// ── Custom neon slider thumb ───────────────────────────────────────────────

class _NeonThumbShape extends SliderComponentShape {
  final Color color;
  const _NeonThumbShape({required this.color});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size(16, 16);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    // Outer glow
    canvas.drawCircle(
      center,
      10,
      Paint()
        ..color = color.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    // Thumb circle
    canvas.drawCircle(
      center,
      7,
      Paint()..color = color,
    );
    // Inner highlight
    canvas.drawCircle(
      center - const Offset(2, 2),
      2,
      Paint()..color = Colors.white.withValues(alpha: 0.4),
    );
  }
}
