import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:perfect_freehand/perfect_freehand.dart';
import 'package:image/image.dart' as img;

import 'digital_sketch_controller.dart';
import 'stroke_model.dart';
import '../../core/theme/app_theme.dart';

class DigitalSketchView extends GetView<DigitalSketchController> {
  const DigitalSketchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          key: controller.stackKey,
          children: [
            // ── Interactive Canvas Area ─────────────────────────────────────
            Obx(() {
              if (controller.backgroundImageBytes.value == null) {
                return _buildEmptyState();
              }

              return InteractiveViewer(
                minScale: 0.5,
                maxScale: 50.0,
                // Only allow pan/zoom when multi-touch (2+ fingers) or the Pan tool is active
                panEnabled: controller.activePointers.value >= 2 || controller.currentBrushType.value == BrushType.pan,
                scaleEnabled: controller.activePointers.value >= 2 || controller.currentBrushType.value == BrushType.pan,
                child: Center(
                  child: RepaintBoundary(
                    key: controller.canvasKey,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Background Image (Hidden during export or when background is toggled off)
                        if (!controller.isExporting.value && controller.showBackgroundImage.value)
                          Image.memory(
                            controller.backgroundImageBytes.value!,
                            fit: BoxFit.contain,
                          )
                        else
                          Container(color: Colors.white),
                        
                        // Drawing Overlay - Listener routes events to controller
                        Listener(
                          onPointerDown: controller.handlePointerDown,
                          onPointerMove: controller.handlePointerMove,
                          onPointerUp: controller.handlePointerUp,
                          onPointerCancel: controller.handlePointerCancel,
                          child: CustomPaint(
                            painter: _FreehandPainter(
                              strokes: controller.strokes.toList(),
                              currentStroke: controller.currentStroke.value,
                              tweakingStroke: controller.tweakingStroke.value,
                              smoothness: controller.smoothness.value,
                              stabilizer: controller.stabilizer.value,
                            ),
                            size: Size.infinite,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            // ── Top Bar ─────────────────────────────────────────────────────
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _buildTopBar(),
            ),

            // ── Left Vertical Sidebar (Brush settings) ───────────────────────
            Obx(() {
              if (controller.backgroundImageBytes.value == null) {
                return const SizedBox.shrink();
              }
              return Positioned(
                left: 16,
                top: 100,
                bottom: 180,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _buildSidebar(),
                ),
              );
            }),

            // ── Floating Tool Dock ──────────────────────────────────────────
            Obx(() {
              if (controller.backgroundImageBytes.value == null) {
                return const SizedBox.shrink();
              }
              return Positioned(
                bottom: 24,
                left: 16,
                right: 16,
                child: _buildFloatingDock(),
              );
            }),

            // ── Eyedropper Magnifying Glass Overlay ─────────────────────────
            Obx(() {
              if (!controller.isEyedropperActive.value || controller.decodedImage == null) {
                return const SizedBox.shrink();
              }

              final globalPos = controller.eyedropperPosition.value;
              final RenderBox? stackBox = controller.stackKey.currentContext?.findRenderObject() as RenderBox?;
              if (stackBox == null || !stackBox.hasSize) return const SizedBox.shrink();

              final localPos = stackBox.globalToLocal(globalPos);

              // Circular magnifier layout
              const double magnifierSize = 130;
              const double offsetFromFinger = -80.0; // Float above the finger

              final double left = localPos.dx - (magnifierSize / 2);
              final double top = localPos.dy - magnifierSize + offsetFromFinger;
              
              final RenderBox? canvasBox = controller.canvasKey.currentContext?.findRenderObject() as RenderBox?;
              final Size canvasSize = canvasBox?.hasSize == true ? canvasBox!.size : Size.zero;

              return Positioned(
                left: left.clamp(16.0, stackBox.size.width - magnifierSize - 16.0),
                top: top.clamp(16.0, stackBox.size.height - magnifierSize - 16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: magnifierSize,
                      height: magnifierSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: CustomPaint(
                          painter: _MagnifyingPainter(
                            image: controller.decodedImage!,
                            canvasTouchPosition: controller.lastCanvasTouchPosition.value,
                            canvasSize: canvasSize,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (controller.eyedropperColor.value != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white24, width: 1),
                        ),
                        child: Text(
                          '#${controller.eyedropperColor.value!.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                          style: GoogleFonts.spaceGrotesk(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),



            // ── Tweak Mode Toolbar Overlay ───────────────────────────────────
            Obx(() {
              if (controller.tweakingStroke.value == null) {
                return const SizedBox.shrink();
              }
              return Positioned(
                bottom: 150, // Floating above bottom tool dock
                left: 24,
                right: 24,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.primaryCyan.withValues(alpha: 0.3), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryCyan.withValues(alpha: 0.15),
                        blurRadius: 20,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      // Guide Icon
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.primaryCyan.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.gesture_rounded, color: AppColors.primaryCyan, size: 18),
                      ),
                      const SizedBox(width: 12),
                      
                      // Title/Text
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Line Tweak Mode',
                              style: GoogleFonts.spaceGrotesk(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Drag anywhere to bend the line',
                              style: GoogleFonts.inter(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Discard Button
                      GestureDetector(
                        onTap: controller.discardTweakedStroke,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                        ),
                      ),
                      const SizedBox(width: 8),
                      
                      // Confirm Button
                      GestureDetector(
                        onTap: controller.confirmTweakedStroke,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.greenAccent.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check_rounded, color: Colors.greenAccent, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black.withValues(alpha: 0.8), Colors.transparent],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back Button
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 20),
            ),
          ),
          
          const SizedBox(width: 8),

          // Action Buttons
          Expanded(
            child: Obx(() {
              final hasStrokes = controller.strokes.isNotEmpty;
              final hasImage = controller.backgroundImageBytes.value != null;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (hasImage) ...[
                      IconButton(
                        icon: Icon(
                          controller.showBackgroundImage.value
                              ? Icons.visibility_rounded
                              : Icons.visibility_off_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () => controller.showBackgroundImage.value = !controller.showBackgroundImage.value,
                        tooltip: 'Toggle background template',
                      ),
                      const SizedBox(width: 4),
                    ],
                    IconButton(
                      icon: const Icon(Icons.folder_open_rounded),
                      color: Colors.white,
                      onPressed: controller.loadProgress,
                      tooltip: 'Load Progress',
                    ),
                    IconButton(
                      icon: const Icon(Icons.save_rounded),
                      color: Colors.white,
                      onPressed: controller.saveProgress,
                      tooltip: 'Save Progress',
                    ),
                    IconButton(
                      icon: const Icon(Icons.undo_rounded),
                      color: hasStrokes ? Colors.white : Colors.white38,
                      onPressed: hasStrokes ? controller.undo : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.redo_rounded),
                      color: Colors.white,
                      onPressed: controller.redo,
                    ),
                    const SizedBox(width: 8),
                    if (hasImage)
                      GestureDetector(
                        onTap: controller.isSaving.value ? null : controller.saveToGallery,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: hasStrokes ? AppColors.primaryCyan : Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: hasStrokes
                                ? [BoxShadow(color: AppColors.primaryCyan.withValues(alpha: 0.3), blurRadius: 12)]
                                : [],
                          ),
                          child: controller.isSaving.value 
                            ? const SizedBox(
                                width: 16, height: 16, 
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)
                              )
                            : Text(
                                'SAVE',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: hasStrokes ? Colors.black : Colors.white54,
                                  letterSpacing: 1.2,
                                ),
                              ),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 56,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 16,
            spreadRadius: 1,
            offset: const Offset(4, 0),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Brush size slider
          _buildVerticalSlider(
            value: controller.strokeWidth.value,
            min: 0.1,
            max: 50.0,
            icon: Icons.line_weight_rounded,
            onChanged: (val) => controller.strokeWidth.value = val,
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Divider(color: Colors.white12, height: 1),
          ),
          
          // Live preview circle
          _buildLivePreview(),
          
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Divider(color: Colors.white12, height: 1),
          ),
          
          // Opacity slider
          _buildVerticalSlider(
            value: controller.brushOpacity.value,
            min: 0.05,
            max: 1.0,
            icon: Icons.opacity_rounded,
            onChanged: (val) => controller.brushOpacity.value = val,
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalSlider({
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
    required IconData icon,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white60, size: 16),
        const SizedBox(height: 6),
        SizedBox(
          height: 110,
          width: 32,
          child: RotatedBox(
            quarterTurns: 3,
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                activeTrackColor: AppColors.primaryCyan,
                inactiveTrackColor: Colors.white12,
                thumbColor: Colors.white,
              ),
              child: Slider(
                value: value,
                min: min,
                max: max,
                onChanged: onChanged,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLivePreview() {
    final double strokeSize = controller.strokeWidth.value;
    // Map strokeSize [1..50] to visual size [3..32]
    final double displaySize = 3 + (strokeSize - 1) / 49 * 29;

    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: displaySize,
        height: displaySize,
        decoration: BoxDecoration(
          color: controller.currentBrushType.value == BrushType.eraser
              ? Colors.white.withValues(alpha: 0.25)
              : controller.selectedColor.value.withValues(alpha: controller.brushOpacity.value),
          shape: BoxShape.circle,
          border: controller.currentBrushType.value == BrushType.eraser
              ? Border.all(color: Colors.white60, width: 1, style: BorderStyle.solid)
              : null,
        ),
      ),
    );
  }

  Widget _buildFloatingDock() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 20,
            spreadRadius: 5,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Brush Types
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _BrushTypeButton(
                  icon: Icons.pan_tool_rounded,
                  label: 'Pan',
                  type: BrushType.pan,
                ),
                _BrushTypeButton(
                  icon: Icons.edit_rounded,
                  label: 'Pen',
                  type: BrushType.pen,
                ),
                _BrushTypeButton(
                  icon: Icons.gesture_rounded,
                  label: 'Curve',
                  type: BrushType.curve,
                ),
                _BrushTypeButton(
                  icon: Icons.polyline_rounded,
                  label: 'Tweak',
                  type: BrushType.tweak,
                ),
                _BrushTypeButton(
                  icon: Icons.brush_rounded,
                  label: 'Pencil',
                  type: BrushType.pencil,
                ),
                _BrushTypeButton(
                  icon: Icons.format_paint_rounded,
                  label: 'Marker',
                  type: BrushType.marker,
                ),
                _BrushTypeButton(
                  icon: Icons.cleaning_services_rounded,
                  label: 'Eraser',
                  type: BrushType.eraser,
                ),
                _BrushTypeButton(
                  icon: Icons.colorize_rounded,
                  label: 'Pipette',
                  type: BrushType.eyedropper,
                ),
                _BrushTypeButton(
                  icon: Icons.format_color_fill_rounded,
                  label: 'Fill',
                  type: BrushType.fill,
                ),
                _BrushTypeButton(
                  icon: Icons.air_rounded,
                  label: 'Airbrush',
                  type: BrushType.airbrush,
                ),
              ],
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: Colors.white12, height: 1),
          ),
          
          // Stabilizer Slider
          Row(
            children: [
              const Icon(Icons.insights_rounded, color: Colors.white54, size: 16),
              const SizedBox(width: 8),
              Text(
                'Stabilizer',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: Colors.white54,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    trackHeight: 2,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                  ),
                  child: Slider(
                    value: controller.stabilizer.value,
                    min: 0.0,
                    max: 1.0,
                    activeColor: AppColors.primaryCyan,
                    inactiveColor: Colors.white12,
                    onChanged: (val) => controller.stabilizer.value = val,
                  ),
                ),
              ),
              Text(
                '${(controller.stabilizer.value * 100).round()}%',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 11,
                  color: AppColors.primaryCyan,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Colors (Hidden if eraser is selected)
          Obx(() {
            if (controller.currentBrushType.value == BrushType.eraser) {
              return const SizedBox.shrink();
            }
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildColorButton(Colors.black),
                  _buildColorButton(Colors.white),
                  _buildColorButton(Colors.grey[400]!),
                  _buildColorButton(Colors.redAccent),
                  _buildColorButton(Colors.orangeAccent),
                  _buildColorButton(Colors.yellowAccent),
                  _buildColorButton(Colors.greenAccent),
                  _buildColorButton(Colors.blueAccent),
                  _buildColorButton(AppColors.primaryCyan),
                  _buildColorButton(AppColors.magenta),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildColorButton(Color color) {
    final isSelected = controller.selectedColor.value == color;
    return GestureDetector(
      onTap: () => controller.setToolColor(color),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 6),
        width: isSelected ? 32 : 28,
        height: isSelected ? 32 : 28,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white24,
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 8, spreadRadius: 2)]
              : [],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: GestureDetector(
        onTap: controller.pickImage,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: AppColors.primaryCyan.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryCyan.withValues(alpha: 0.1),
                blurRadius: 30,
                spreadRadius: 10,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add_photo_alternate_rounded, color: AppColors.primaryCyan, size: 56),
              const SizedBox(height: 20),
              Text(
                'STUDIO CANVAS',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap to load a background image',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: Colors.white54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


}

class _BrushTypeButton extends GetView<DigitalSketchController> {
  final IconData icon;
  final String label;
  final BrushType type;

  const _BrushTypeButton({required this.icon, required this.label, required this.type});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSelected = controller.currentBrushType.value == type;
      return GestureDetector(
        onTap: () => controller.setBrushType(type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryCyan.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.primaryCyan.withValues(alpha: 0.5) : Colors.transparent,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.primaryCyan : Colors.white54,
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? AppColors.primaryCyan : Colors.white54,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _FreehandPainter extends CustomPainter {
  final List<Stroke> strokes;
  final Stroke? currentStroke;
  final Stroke? tweakingStroke;
  final double smoothness;
  final double stabilizer;

  _FreehandPainter({
    required this.strokes,
    required this.currentStroke,
    required this.tweakingStroke,
    required this.smoothness,
    required this.stabilizer,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), Paint());

    for (final stroke in strokes) {
      _paintFreehandStroke(canvas, stroke);
    }
    
    if (currentStroke != null) {
      _paintFreehandStroke(canvas, currentStroke!);
    }

    if (tweakingStroke != null) {
      _paintFreehandStroke(canvas, tweakingStroke!);
      _paintTweakGuides(canvas, tweakingStroke!);
    }

    canvas.restore();
  }

  void _paintTweakGuides(Canvas canvas, Stroke stroke) {
    if (stroke.points.isEmpty) return;
    
    final dotPaint = Paint()
      ..color = AppColors.primaryCyan
      ..style = PaintingStyle.fill;
      
    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
      
    // Draw glow under dots
    final glowPaint = Paint()
      ..color = AppColors.primaryCyan.withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    const int numHandles = 8;
    for (int j = 0; j < numHandles; j++) {
      int idx = ((j / (numHandles - 1)) * (stroke.points.length - 1)).round();
      if (idx >= 0 && idx < stroke.points.length) {
        Offset pt = stroke.points[idx];
        canvas.drawCircle(pt, 7, glowPaint);
        canvas.drawCircle(pt, 4.5, dotPaint);
        canvas.drawCircle(pt, 4.5, borderPaint);
      }
    }
  }

  void _paintFreehandStroke(Canvas canvas, Stroke stroke) {
    if (stroke.points.isEmpty) return;

    if (stroke.brushType == BrushType.fill) {
      final path = Path();
      path.moveTo(stroke.points[0].dx, stroke.points[0].dy);
      for (int i = 1; i < stroke.points.length; i++) {
        path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
      }
      path.close();
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = stroke.color.withValues(alpha: stroke.opacity);
      canvas.drawPath(path, paint);
      return;
    }

    // Map the brush type to perfect_freehand options
    final bool simulatePressure = stroke.brushType == BrushType.pen;
    final double thinning = stroke.brushType == BrushType.pen ? 0.5 : 0.0;
    final double taperEnd = stroke.brushType == BrushType.pen ? stroke.strokeWidth : 0.0;

    final options = StrokeOptions(
      size: stroke.strokeWidth,
      thinning: thinning,
      smoothing: 0.5 + (smoothness / 30.0), // Scale smoothness to freehand range
      streamline: stabilizer, // Use stabilizer value!
      start: StrokeEndOptions.start(customTaper: 0.0),
      end: StrokeEndOptions.end(customTaper: taperEnd),
      simulatePressure: simulatePressure,
    );

    final outlinePoints = getStroke(
      stroke.points.map((p) => PointVector(p.dx, p.dy)).toList(),
      options: options,
    );

    if (outlinePoints.isEmpty) return;

    final path = Path();
    path.moveTo(outlinePoints[0].dx, outlinePoints[0].dy);
    for (int i = 1; i < outlinePoints.length; ++i) {
      path.lineTo(outlinePoints[i].dx, outlinePoints[i].dy);
    }
    path.close();

    final paint = Paint()..style = PaintingStyle.fill;
    
    switch (stroke.brushType) {
      case BrushType.pen:
      case BrushType.curve:
      case BrushType.tweak:
        paint.color = stroke.color.withValues(alpha: stroke.opacity);
        break;
      case BrushType.airbrush:
        paint.color = stroke.color.withValues(alpha: stroke.opacity);
        paint.maskFilter = MaskFilter.blur(BlurStyle.normal, stroke.strokeWidth * 0.8);
        break;
      case BrushType.pencil:
        // Graphite look: slight opacity
        paint.color = stroke.color.withValues(alpha: 0.7 * stroke.opacity);
        break;
      case BrushType.marker:
        // Highlighter look: transparent overlay
        paint.color = stroke.color.withValues(alpha: 0.3 * stroke.opacity);
        paint.blendMode = BlendMode.multiply;
        break;
      case BrushType.eraser:
        paint.color = Colors.transparent;
        paint.blendMode = BlendMode.clear;
        break;
      case BrushType.pan:
      case BrushType.eyedropper:
      case BrushType.fill:
        // These tools don't draw here
        break;
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FreehandPainter oldDelegate) => true;
}

class _MagnifyingPainter extends CustomPainter {
  final img.Image image;
  final Offset canvasTouchPosition;
  final Size canvasSize;

  _MagnifyingPainter({
    required this.image,
    required this.canvasTouchPosition,
    required this.canvasSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Calculate image coordinate relative to contain-fit scale
    final double imgW = image.width.toDouble();
    final double imgH = image.height.toDouble();
    final double scale = math.min(canvasSize.width / imgW, canvasSize.height / imgH);
    final double offsetX = (canvasSize.width - imgW * scale) / 2;
    final double offsetY = (canvasSize.height - imgH * scale) / 2;

    final int centerX = ((canvasTouchPosition.dx - offsetX) / scale).round().clamp(0, image.width - 1);
    final int centerY = ((canvasTouchPosition.dy - offsetY) / scale).round().clamp(0, image.height - 1);

    // 2. Draw 9x9 grid of pixel squares
    const int gridSize = 9;
    const int radius = gridSize ~/ 2;
    final double cellSize = size.width / gridSize;

    final paint = Paint()..style = PaintingStyle.fill;

    for (int y = -radius; y <= radius; y++) {
      for (int x = -radius; x <= radius; x++) {
        final int px = (centerX + x).clamp(0, image.width - 1);
        final int py = (centerY + y).clamp(0, image.height - 1);

        final pixel = image.getPixel(px, py);
        paint.color = Color.fromARGB(
          pixel.a.toInt(),
          pixel.r.toInt(),
          pixel.g.toInt(),
          pixel.b.toInt(),
        );

        final rect = Rect.fromLTWH(
          (x + radius) * cellSize,
          (y + radius) * cellSize,
          cellSize,
          cellSize,
        );
        canvas.drawRect(rect, paint);
      }
    }

    // Center pixel highlight
    final centerRect = Rect.fromLTWH(
      radius * cellSize,
      radius * cellSize,
      cellSize,
      cellSize,
    );
    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawRect(centerRect, strokePaint);

    strokePaint.color = Colors.black;
    strokePaint.strokeWidth = 1.0;
    canvas.drawRect(centerRect.inflate(1), strokePaint);
  }

  @override
  bool shouldRepaint(covariant _MagnifyingPainter oldDelegate) => true;
}
