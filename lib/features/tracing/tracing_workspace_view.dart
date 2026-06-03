import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'tracing_controller.dart';
import '../../core/theme/theme_service.dart';

class TracingWorkspaceView extends GetView<TracingController> {
  const TracingWorkspaceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Base Layer: Camera Preview (Fullscreen)
          Obx(() {
            final theme = ThemeService.to.currentTheme.value;
            if (!controller.isCameraInitialized.value || controller.cameraController == null) {
              return Center(child: CircularProgressIndicator(color: theme.primaryColor));
            }
            return SizedBox.expand(
              child: CameraPreview(controller.cameraController!),
            );
          }),

          // Middle Layer: Stencil Overlay with Advanced Gestures
          Obx(() {
            if (controller.processedImageBytes.value == null) {
              return const Center(
                child: Text(
                  'Pick an image to start tracing',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600, shadows: [Shadow(color: Colors.black, blurRadius: 4)]),
                ),
              );
            }

            return Stack(
              children: [
                GestureDetector(
                  onScaleStart: (details) => controller.onScaleStart(),
                  onScaleUpdate: (details) => controller.onScaleUpdate(details),
                  child: Container(
                    color: Colors.transparent, // Ensures gestures are caught across whole screen
                    width: double.infinity,
                    height: double.infinity,
                    child: Transform(
                      alignment: FractionalOffset.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001) // Perspective
                        // ignore: deprecated_member_use
                        ..translate(controller.position.value.dx, controller.position.value.dy)
                        // ignore: deprecated_member_use
                        ..scale(controller.scale.value)
                        ..rotateZ(controller.rotation.value)
                        ..rotateX(controller.pitch.value)
                        ..rotateY(controller.yaw.value),
                      child: Opacity(
                        opacity: controller.opacity.value,
                        child: controller.isInverted.value
                            ? ColorFiltered(
                                colorFilter: const ColorFilter.matrix([
                                  -1,  0,  0, 0, 255,
                                   0, -1,  0, 0, 255,
                                   0,  0, -1, 0, 255,
                                   0,  0,  0, 1, 0,
                                ]),
                                child: Image.memory(
                                  controller.processedImageBytes.value!,
                                  fit: BoxFit.contain,
                                ),
                              )
                            : Image.memory(
                                controller.processedImageBytes.value!,
                                fit: BoxFit.contain,
                              ),
                      ),
                    ),
                  ),
                ),
                // Grid Overlay
                if (controller.isGridVisible.value)
                  IgnorePointer(
                    child: CustomPaint(
                      painter: _GridPainter(ThemeService.to.currentTheme.value.primaryColor),
                      child: const SizedBox.expand(),
                    ),
                  ),
              ],
            );
          }),

          // Loading Indicator
          Obx(() {
            final theme = ThemeService.to.currentTheme.value;
            if (controller.isProcessing.value) {
              return Container(
                color: Colors.black54,
                child: Center(
                  child: CircularProgressIndicator(color: theme.primaryColor),
                ),
              );
            }
            return const SizedBox.shrink();
          }),

          // Top UI: Back Button (Fades out when locked)
          Obx(() => AnimatedOpacity(
            opacity: controller.isLocked.value ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 300),
            child: IgnorePointer(
              ignoring: controller.isLocked.value,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.3),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.chevron_left, color: Colors.white, size: 36),
                      onPressed: () => Get.back(),
                    ),
                  ),
                ),
              ),
            ),
          )),

          // Bottom UI: Controls (Fades out when locked)
          Obx(() {
            final theme = ThemeService.to.currentTheme.value;
            return AnimatedOpacity(
              opacity: controller.isLocked.value ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 300),
              child: IgnorePointer(
                ignoring: controller.isLocked.value,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 130, left: 24, right: 24),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E1E).withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(color: theme.primaryColor.withValues(alpha: 0.3)),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.opacity, color: Colors.white54, size: 20),
                                  Expanded(
                                    child: Slider(
                                      value: controller.opacity.value,
                                      min: 0.1,
                                      max: 1.0,
                                      activeColor: theme.primaryColor,
                                      inactiveColor: Colors.white24,
                                      onChanged: controller.setOpacity,
                                    ),
                                  ),
                                ],
                              ),
                              // Pitch and Yaw Sliders
                              Row(
                                children: [
                                  const Icon(Icons.threed_rotation, color: Colors.white54, size: 20),
                                  Expanded(
                                    child: Slider(
                                      value: controller.pitch.value,
                                      min: -0.5,
                                      max: 0.5,
                                      activeColor: theme.primaryColor.withValues(alpha: 0.8),
                                      inactiveColor: Colors.white24,
                                      onChanged: controller.updatePitch,
                                    ),
                                  ),
                                  Expanded(
                                    child: Slider(
                                      value: controller.yaw.value,
                                      min: -0.5,
                                      max: 0.5,
                                      activeColor: theme.secondaryColor.withValues(alpha: 0.8),
                                      inactiveColor: Colors.white24,
                                      onChanged: controller.updateYaw,
                                    ),
                                  ),
                                ],
                              ),
                              // Dominant Colors
                              if (controller.dominantColors.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text(
                                        'Dominant Palette',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: controller.dominantColors.map<Widget>((color) => Container(
                                          width: 24, height: 24,
                                          margin: const EdgeInsets.symmetric(horizontal: 4),
                                          decoration: BoxDecoration(
                                            color: color,
                                            shape: BoxShape.circle,
                                            border: Border.all(color: Colors.white24),
                                            boxShadow: [
                                              BoxShadow(
                                                color: color.withValues(alpha: 0.5),
                                                blurRadius: 4,
                                              )
                                            ]
                                          ),
                                        )).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  _buildIconBtn(Icons.flash_on, controller.toggleFlashlight, false, theme),
                                  _buildIconBtn(Icons.grid_on, controller.toggleGrid, controller.isGridVisible.value, theme),
                                  _buildIconBtn(Icons.invert_colors, controller.toggleInvert, controller.isInverted.value, theme),
                                  _buildIconBtn(Icons.photo_library, controller.pickAndProcessImage, false, theme),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),

          // The Lock FAB (Always visible)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 32.0),
              child: Obx(() {
                final isLocked = controller.isLocked.value;
                final theme = ThemeService.to.currentTheme.value;
                return GestureDetector(
                  onTap: controller.toggleLock,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: isLocked ? LinearGradient(colors: theme.gradientColors) : null,
                      color: isLocked ? null : Colors.black.withValues(alpha: 0.6),
                      boxShadow: isLocked
                          ? [BoxShadow(color: theme.primaryColor.withValues(alpha: 0.6), blurRadius: 24, spreadRadius: 4)]
                          : [const BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 4))],
                      border: Border.all(
                        color: isLocked ? Colors.transparent : theme.primaryColor.withValues(alpha: 0.5),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      isLocked ? Icons.lock : Icons.lock_open,
                      color: isLocked ? Colors.white : theme.primaryColor,
                      size: 32,
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconBtn(IconData icon, VoidCallback onTap, bool isActive, CustomTheme theme) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? theme.primaryColor.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.1),
          shape: BoxShape.circle,
          border: Border.all(color: isActive ? theme.primaryColor : Colors.transparent),
        ),
        child: Icon(icon, color: isActive ? theme.primaryColor : Colors.white, size: 24),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final Color gridColor;

  _GridPainter(this.gridColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = gridColor.withValues(alpha: 0.5)
      ..strokeWidth = 1.0;

    for (int i = 1; i < 4; i++) {
      double x = (size.width / 4) * i;
      double y = (size.height / 4) * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
