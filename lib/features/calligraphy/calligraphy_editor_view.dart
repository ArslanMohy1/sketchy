import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'calligraphy_controller.dart';
import '../../core/theme/theme_service.dart';
import '../../core/theme/app_theme.dart';

class CalligraphyEditorView extends GetView<CalligraphyController> {
  const CalligraphyEditorView({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text('Calligraphy', style: AppTheme.headerStyle.copyWith(fontSize: 24)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Text Input Area
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Obx(() {
              final theme = ThemeService.to.currentTheme.value;
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.primaryColor.withValues(alpha: 0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: TextField(
                  controller: controller.textController,
                  maxLength: 500,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  decoration: InputDecoration(
                    hintText: 'Type your text here...',
                    hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                    counterStyle: const TextStyle(color: Colors.white54),
                  ),
                ),
              );
            }),
          ),

          // Font Selector Ribbon
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: controller.fonts.length,
              itemBuilder: (context, index) {
                final font = controller.fonts[index];
                return Obx(() {
                  final theme = ThemeService.to.currentTheme.value;
                  final isSelected = controller.selectedFont.value == font;
                  return GestureDetector(
                    onTap: () => controller.setFont(font),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: isSelected ? LinearGradient(colors: theme.gradientColors) : null,
                        color: isSelected ? null : Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(30),
                        border: isSelected ? null : Border.all(color: Colors.white.withValues(alpha: 0.1)),
                        boxShadow: isSelected ? [
                          BoxShadow(
                            color: theme.primaryColor.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ] : null,
                      ),
                      child: Center(
                        child: Text(
                          font,
                          style: GoogleFonts.getFont(
                            font,
                            textStyle: TextStyle(
                              color: isSelected ? Colors.white : Colors.white70,
                              fontSize: 16,
                            )
                          ),
                        ),
                      ),
                    ),
                  );
                });
              },
            ),
          ),

          const SizedBox(height: 24),

          // Rendered Image Preview
          Expanded(
            child: Obx(() {
              final theme = ThemeService.to.currentTheme.value;
              if (controller.isGenerating.value) {
                return Center(child: CircularProgressIndicator(color: theme.primaryColor));
              }
              if (controller.generatedImageBytes.value == null) {
                return const Center(child: Text('Type to generate...', style: TextStyle(color: Colors.white54)));
              }
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: InteractiveViewer(
                    child: Center(
                      child: Image.memory(
                        controller.generatedImageBytes.value!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Obx(() {
              final theme = ThemeService.to.currentTheme.value;
              return Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.camera_alt,
                      label: 'Trace AR',
                      onTap: controller.sendToTracing,
                      isPrimary: false,
                      theme: theme,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.save_alt,
                      label: 'Export',
                      onTap: controller.saveToGallery,
                      isPrimary: true,
                      theme: theme,
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, required VoidCallback onTap, required bool isPrimary, required CustomTheme theme}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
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
          mainAxisAlignment: MainAxisAlignment.center,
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
