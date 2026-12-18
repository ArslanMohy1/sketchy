import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'sketch_controller.dart';
import '../../core/theme/theme_service.dart';
import '../../core/theme/app_theme.dart';

class SketchView extends GetView<SketchController> {
  const SketchView({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ───────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.07),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white70,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pencil Sketch',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'Turn photos into graphite art',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.white38,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Reset Button
                  Obx(() {
                    if (controller.originalImageBytes.value == null) {
                      return const SizedBox.shrink();
                    }
                    return GestureDetector(
                      onTap: controller.reset,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.15),
                          ),
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                        child: Text(
                          'Reset',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.white54,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            // ── Image Display Area ──────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Obx(() {
                  final t = ThemeService.to.currentTheme.value;

                  if (controller.originalImageBytes.value == null) {
                    return _buildEmptyState(t);
                  }

                  return ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.03),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: t.primaryColor.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          fit: StackFit.expand,
                          children: [
                            // Show sketch if processed, else show original
                            if (controller.sketchImageBytes.value != null)
                              Image.memory(
                                controller.sketchImageBytes.value!,
                                fit: BoxFit.contain,
                                gaplessPlayback: true,
                              )
                            else
                              Image.memory(
                                controller.originalImageBytes.value!,
                                fit: BoxFit.contain,
                                gaplessPlayback: true,
                              ),
                            
                            // Loading overlay
                            if (controller.isProcessing.value)
                              Container(
                                color: Colors.black.withValues(alpha: 0.4),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: t.primaryColor,
                                    strokeWidth: 3,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            // ── Action Buttons ──────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                bottom: 24 + MediaQuery.of(context).viewPadding.bottom,
              ),
              child: Obx(() {
                final t = ThemeService.to.currentTheme.value;
                final hasSketch = controller.sketchImageBytes.value != null;

                if (!hasSketch && controller.originalImageBytes.value == null) {
                  return const SizedBox.shrink(); // Empty state has its own button
                }

                return Row(
                  children: [
                    // Pick new image button
                    Expanded(
                      child: GestureDetector(
                        onTap: controller.pickImage,
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: Colors.white.withValues(alpha: 0.07),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.12),
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.photo_library_rounded,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Save Button
                    Expanded(
                      flex: 3,
                      child: GestureDetector(
                        onTap: (hasSketch && !controller.isSaving.value)
                            ? controller.saveToGallery
                            : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 56,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: hasSketch
                                ? t.primaryColor
                                : Colors.white.withValues(alpha: 0.05),
                            boxShadow: hasSketch
                                ? [
                                    BoxShadow(
                                      color: t.primaryColor.withValues(alpha: 0.4),
                                      blurRadius: 20,
                                      spreadRadius: 1,
                                    )
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: controller.isSaving.value
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.black,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.save_alt_rounded,
                                        color: hasSketch
                                            ? Colors.black
                                            : Colors.white38,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'SAVE SKETCH',
                                        style: GoogleFonts.spaceGrotesk(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.2,
                                          color: hasSketch
                                              ? Colors.black
                                              : Colors.white38,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(CustomTheme t) {
    return GestureDetector(
      onTap: controller.pickImage,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.02),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.08),
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: t.primaryColor.withValues(alpha: 0.1),
                border: Border.all(
                  color: t.primaryColor.withValues(alpha: 0.3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: t.primaryColor.withValues(alpha: 0.15),
                    blurRadius: 30,
                    spreadRadius: 5,
                  )
                ],
              ),
              child: Icon(
                Icons.add_photo_alternate_rounded,
                size: 48,
                color: t.primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Select an Image',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pick a photo from your gallery to\nconvert it into a pencil sketch.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: Colors.white54,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
