import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'stencil_controller.dart';
import '../../core/theme/theme_service.dart';
import '../../core/theme/app_theme.dart';

class StencilEditorView extends GetView<StencilController> {
  const StencilEditorView({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text('Tattoo Stencil', style: AppTheme.headerStyle.copyWith(fontSize: 24)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          // Image Preview
          Column(
            children: [
              Expanded(
                child: Obx(() {
                  if (controller.processedImageBytes.value == null) {
                    return Center(
                      child: GestureDetector(
                        onTap: controller.pickImage,
                        child: Obx(() {
                          final theme = ThemeService.to.currentTheme.value;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: theme.primaryColor.withValues(alpha: 0.1),
                                  border: Border.all(color: theme.primaryColor.withValues(alpha: 0.5)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: theme.primaryColor.withValues(alpha: 0.2),
                                      blurRadius: 30,
                                    )
                                  ],
                                ),
                                child: Icon(Icons.add_photo_alternate, size: 64, color: theme.primaryColor),
                              ),
                              const SizedBox(height: 24),
                              Text('Tap to pick an image', 
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 18, letterSpacing: 1.1)),
                            ],
                          );
                        }),
                      ),
                    );
                  }

                  return InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 4.0,
                    child: Center(
                      child: Image.memory(
                        controller.processedImageBytes.value!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                }),
              ),
              // Spacer for the bottom control sheet
              const SizedBox(height: 180),
            ],
          ),

          // Loading Overlay
          Obx(() {
            if (controller.isProcessing.value) {
              return Container(
                color: Colors.black45,
                child: Center(
                  child: CircularProgressIndicator(color: ThemeService.to.currentTheme.value.primaryColor),
                ),
              );
            }
            return const SizedBox.shrink();
          }),

          // Bottom Controls (Glassmorphism)
          Align(
            alignment: Alignment.bottomCenter,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Obx(() {
                  final theme = ThemeService.to.currentTheme.value;
                  return Container(
                    height: 180,
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E).withValues(alpha: 0.6),
                      border: Border(top: BorderSide(color: theme.primaryColor.withValues(alpha: 0.3))),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Threshold', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            Text('${controller.threshold.value.toInt()}', 
                                style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                        Slider(
                          value: controller.threshold.value,
                          min: 0,
                          max: 255,
                          activeColor: theme.primaryColor,
                          inactiveColor: Colors.white24,
                          onChanged: controller.updateThreshold,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            GestureDetector(
                              onTap: controller.pickImage,
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.photo_library, color: Colors.white, size: 24),
                              ),
                            ),
                            _buildActionButton(
                              icon: Icons.save_alt,
                              label: 'Gallery',
                              onTap: controller.saveToGallery,
                              isPrimary: false,
                              theme: theme,
                            ),
                            _buildActionButton(
                              icon: Icons.print,
                              label: 'Print',
                              onTap: controller.printPdf,
                              isPrimary: true,
                              theme: theme,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, required VoidCallback onTap, required bool isPrimary, required CustomTheme theme}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
        decoration: BoxDecoration(
          gradient: isPrimary ? LinearGradient(colors: theme.gradientColors) : null,
          color: isPrimary ? null : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: isPrimary ? null : Border.all(color: Colors.white.withValues(alpha: 0.1)),
          boxShadow: isPrimary ? [
            BoxShadow(
              color: theme.primaryColor.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            )
          ] : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: isPrimary ? Colors.white : Colors.white70, size: 20),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: isPrimary ? Colors.white : Colors.white70, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
