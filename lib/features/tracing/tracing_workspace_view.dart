import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tracing_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/image_processing.dart';

class TracingWorkspaceView extends GetView<TracingController> {
  const TracingWorkspaceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => PopScope(
        canPop: !controller.isRecording.value,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            unawaited(controller.handleBack());
          }
        },
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
        children: [
          // ── Layer 1: Camera Preview ──────────────────────────────────────
          Obx(() {
            if (controller.previewOverride.value != null) {
              return SizedBox.expand(child: controller.previewOverride.value!);
            }
            if (!controller.isCameraInitialized.value || controller.cameraController == null) {
              return const Center(child: CircularProgressIndicator(color: AppColors.primaryCyan));
            }
            return SizedBox.expand(
              child: CameraPreview(controller.cameraController!),
            );
          }),

          // ── Layer 2: Tracing Image Overlay ───────────────────────────────
          Obx(() {
            if (controller.processedImageBytes.value == null) {
              return const SizedBox.shrink();
            }

            return Stack(
              children: [
                GestureDetector(
                  onScaleStart: (_) => controller.onScaleStart(),
                  onScaleUpdate: (details) => controller.onScaleUpdate(details),
                  child: Container(
                    color: Colors.transparent,
                    width: double.infinity,
                    height: double.infinity,
                    child: Transform(
                      alignment: FractionalOffset.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        // ignore: deprecated_member_use
                        ..translate(controller.position.value.dx, controller.position.value.dy)
                        // ignore: deprecated_member_use
                        ..scale(controller.scale.value)
                        ..rotateZ(controller.rotation.value)
                        ..rotateX(controller.pitch.value)
                        ..rotateY(controller.yaw.value),
                      child: Obx(() {
                        final showImage = controller.isBlinkActive.value 
                            ? controller.blinkVisible.value 
                            : true;
                            
                        return Opacity(
                          opacity: showImage ? controller.opacity.value : 0.0,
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
                        );
                      }),
                    ),
                  ),
                ),
                if (controller.isGridVisible.value)
                  IgnorePointer(
                    child: CustomPaint(
                      painter: _GridPainter(AppColors.primaryCyan),
                      child: const SizedBox.expand(),
                    ),
                  ),
              ],
            );
          }),

          // ── Layer 3: Pick Image Prompt ───────────────────────────────────
          Obx(() {
            if (controller.processedImageBytes.value != null || controller.isProcessing.value) {
              return const SizedBox.shrink();
            }
            return Center(
              child: GestureDetector(
                onTap: controller.pickAndProcessImage,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.primaryCyan.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add_photo_alternate, color: AppColors.primaryCyan, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        'TAP TO PICK IMAGE',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          // ── Layer 4: Loading Indicator ───────────────────────────────────
          Obx(() {
            if (controller.isProcessing.value) {
              return Container(
                color: Colors.black54,
                child: const Center(
                  child: CircularProgressIndicator(color: AppColors.primaryCyan),
                ),
              );
            }
            return const SizedBox.shrink();
          }),

          // ── Layer 5: Top UI Controls (Back + Quick Toggles) ───────────────
          Obx(() => AnimatedOpacity(
            opacity: controller.isLocked.value ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 300),
            child: IgnorePointer(
              ignoring: controller.isLocked.value,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Back Button
                      _buildTopButton(
                        Icons.chevron_left,
                        controller.handleBack,
                        false,
                      ),

                      // Interactive Timelapse Screen Recording Toggle Pill
                      _buildRecordingTogglePill(),

                      // Right Toolbar (Only show if image is picked)
                      if (controller.processedImageBytes.value != null)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildTopButton(
                              Icons.visibility,
                              controller.toggleBlink,
                              controller.isBlinkActive.value,
                            ),
                            const SizedBox(height: 12),
                            _buildTopButton(
                              Icons.flash_on,
                              controller.toggleFlashlight,
                              false,
                            ),
                            const SizedBox(height: 12),
                            _buildTopButton(
                              Icons.grid_on,
                              controller.toggleGrid,
                              controller.isGridVisible.value,
                            ),
                            const SizedBox(height: 12),
                            _buildTopButton(
                              Icons.invert_colors,
                              controller.toggleInvert,
                              controller.isInverted.value,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          )),

          // ── Layer 6: Dynamic Tool Controls & Bottom Bar ────────────────────
          Obx(() {
            if (controller.processedImageBytes.value == null) {
              return const SizedBox.shrink();
            }
            final isLocked = controller.isLocked.value;
            final canUndo = controller.canUndo.value;

            return Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: 24 + MediaQuery.of(context).viewPadding.bottom),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Dynamic Tool Panel (Hides when locked)
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                      child: isLocked 
                          ? const SizedBox.shrink() 
                          : const _DynamicToolPanel(),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Main Bottom Row (Undo + Tools + Lock)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Undo Button
                        AnimatedOpacity(
                          opacity: (isLocked || !canUndo) ? 0.0 : 1.0,
                          duration: const Duration(milliseconds: 200),
                          child: IgnorePointer(
                            ignoring: isLocked || !canUndo,
                            child: GestureDetector(
                              onTap: controller.undo,
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.surfaceContainerHigh,
                                  border: Border.all(color: AppColors.primaryCyan),
                                ),
                                child: const Icon(Icons.undo, color: AppColors.primaryCyan, size: 24),
                              ),
                            ),
                          ),
                        ),
                        
                        // Tool Icons Row (Hides when locked)
                        AnimatedOpacity(
                          opacity: isLocked ? 0.0 : 1.0,
                          duration: const Duration(milliseconds: 300),
                          child: IgnorePointer(
                            ignoring: isLocked,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(32),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _ToolIcon(icon: Icons.opacity, tool: TracingTool.opacity),
                                  const SizedBox(width: 16),
                                  _ToolIcon(icon: Icons.threed_rotation, tool: TracingTool.perspective),
                                  const SizedBox(width: 16),
                                  _ToolIcon(icon: Icons.zoom_in, tool: TracingTool.camera),
                                  const SizedBox(width: 16),
                                  _ToolIcon(icon: Icons.auto_fix_high, tool: TracingTool.filters),
                                ],
                              ),
                            ),
                          ),
                        ),
                        
                        // Lock Button (Always visible)
                        GestureDetector(
                          onTap: controller.toggleLock,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isLocked ? AppColors.primaryCyan : Colors.black.withValues(alpha: 0.6),
                              boxShadow: isLocked
                                  ? [BoxShadow(color: AppColors.primaryCyan.withValues(alpha: 0.6), blurRadius: 16, spreadRadius: 2)]
                                  : [],
                              border: Border.all(
                                color: isLocked ? Colors.transparent : AppColors.primaryCyan.withValues(alpha: 0.5),
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              isLocked ? Icons.lock : Icons.lock_open,
                              color: isLocked ? Colors.black : AppColors.primaryCyan,
                              size: 28,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
        ),
      ),
    );
  }

  Widget _buildRecordingTogglePill() {
    final recording = controller.isRecording.value;
    final busy = controller.isTogglingRecording.value;
    return Semantics(
      button: true,
      label: recording ? 'Stop timelapse recording' : 'Start timelapse recording',
      child: GestureDetector(
        onTap: busy ? null : controller.toggleRecording,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: recording ? 0.78 : 0.62),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: recording
                  ? Colors.redAccent.withValues(alpha: 0.85)
                  : AppColors.primaryCyan.withValues(alpha: 0.45),
            ),
            boxShadow: [
              BoxShadow(
                color: (recording ? Colors.redAccent : AppColors.primaryCyan)
                    .withValues(alpha: recording ? 0.38 : 0.14),
                blurRadius: 12,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (recording)
                const Icon(
                  Icons.stop_rounded,
                  color: Colors.redAccent,
                  size: 14,
                )
              else
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                ),
              const SizedBox(width: 8),
              Text(
                recording ? 'TIMELAPSE REC' : 'REC TIMELAPSE',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopButton(IconData icon, VoidCallback onTap, bool isActive) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryCyan.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.5),
          shape: BoxShape.circle,
          border: Border.all(color: isActive ? AppColors.primaryCyan : Colors.white.withValues(alpha: 0.1)),
        ),
        child: Icon(icon, color: isActive ? AppColors.primaryCyan : Colors.white, size: 20),
      ),
    );
  }
}

class _ToolIcon extends GetView<TracingController> {
  final IconData icon;
  final TracingTool tool;

  const _ToolIcon({required this.icon, required this.tool});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isActive = controller.activeTool.value == tool;
      return GestureDetector(
        onTap: () {
          if (isActive) {
            controller.activeTool.value = TracingTool.none;
          } else {
            controller.activeTool.value = tool;
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primaryCyan.withValues(alpha: 0.2) : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: isActive ? AppColors.primaryCyan : Colors.white70,
            size: 24,
          ),
        ),
      );
    });
  }
}

class _DynamicToolPanel extends GetView<TracingController> {
  const _DynamicToolPanel();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final tool = controller.activeTool.value;
      if (tool == TracingTool.none) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: _buildToolContent(tool),
      );
    });
  }

  Widget _buildToolContent(TracingTool tool) {
    switch (tool) {
      case TracingTool.opacity:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('OPACITY'),
            Slider(
              value: controller.opacity.value,
              min: 0.1,
              max: 1.0,
              activeColor: AppColors.primaryCyan,
              inactiveColor: Colors.white24,
              onChanged: controller.setOpacity,
            ),
          ],
        );
      case TracingTool.perspective:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('PITCH'),
            Slider(
              value: controller.pitch.value,
              min: -0.5,
              max: 0.5,
              activeColor: AppColors.primaryCyan.withValues(alpha: 0.8),
              inactiveColor: Colors.white24,
              onChanged: controller.updatePitch,
            ),
            const SizedBox(height: 8),
            _buildSectionTitle('YAW'),
            Slider(
              value: controller.yaw.value,
              min: -0.5,
              max: 0.5,
              activeColor: AppColors.magenta.withValues(alpha: 0.8),
              inactiveColor: Colors.white24,
              onChanged: controller.updateYaw,
            ),
          ],
        );
      case TracingTool.camera:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('CAMERA ZOOM'),
            Slider(
              value: controller.cameraZoom.value,
              min: controller.minCameraZoom,
              max: controller.maxCameraZoom,
              activeColor: AppColors.primaryCyan,
              inactiveColor: Colors.white24,
              onChanged: controller.setCameraZoom,
            ),
          ],
        );
      case TracingTool.filters:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('EDGE STYLE'),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: const [
                  _FilterChip(label: 'Original', filter: TracingFilter.original),
                  SizedBox(width: 8),
                  _FilterChip(label: 'Sharp', filter: TracingFilter.edgeSharp),
                  SizedBox(width: 8),
                  _FilterChip(label: 'Normal', filter: TracingFilter.edgeNormal),
                  SizedBox(width: 8),
                  _FilterChip(label: 'Thick', filter: TracingFilter.edgeThick),
                  SizedBox(width: 8),
                  _FilterChip(label: 'Shading', filter: TracingFilter.pencil),
                ],
              ),
            ),
            
            // Show Simplify Lines only when edge filters are active
            if (controller.currentFilter.value == TracingFilter.edgeSharp || 
                controller.currentFilter.value == TracingFilter.edgeNormal || 
                controller.currentFilter.value == TracingFilter.edgeThick) ...[
              const SizedBox(height: 16),
              _buildSectionTitle('SIMPLIFY LINES'),
              Slider(
                value: controller.edgeThreshold.value,
                min: 0.0,
                max: 1.0,
                activeColor: AppColors.magenta,
                inactiveColor: Colors.white24,
                onChanged: controller.setEdgeThreshold,
              ),
            ],
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.spaceGrotesk(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        color: Colors.white70,
      ),
    );
  }
}

class _FilterChip extends GetView<TracingController> {
  final String label;
  final TracingFilter filter;

  const _FilterChip({required this.label, required this.filter});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isActive = controller.currentFilter.value == filter;
      return GestureDetector(
        onTap: () => controller.setFilter(filter),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primaryCyan.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive ? AppColors.primaryCyan.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.1),
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? AppColors.primaryCyan : Colors.white60,
            ),
          ),
        ),
      );
    });
  }
}

class _GridPainter extends CustomPainter {
  final Color gridColor;

  _GridPainter(this.gridColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = gridColor.withValues(alpha: 0.3)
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
