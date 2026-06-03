import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'settings_controller.dart';
import '../../core/theme/theme_service.dart';
import '../../core/theme/app_theme.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text('Settings', style: AppTheme.headerStyle.copyWith(fontSize: 24)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Profile Picture
            Obx(() {
              final theme = ThemeService.to.currentTheme.value;
              return GestureDetector(
                onTap: controller.pickProfileImage,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.1),
                    border: Border.all(color: theme.primaryColor, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: theme.primaryColor.withValues(alpha: 0.3),
                        blurRadius: 20,
                      )
                    ],
                    image: controller.profileImagePath.value.isNotEmpty
                        ? DecorationImage(
                            image: FileImage(File(controller.profileImagePath.value)),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: controller.profileImagePath.value.isEmpty
                      ? const Icon(Icons.person, size: 60, color: Colors.white54)
                      : null,
                ),
              );
            }),
            const SizedBox(height: 16),
            const Text('Tap to change DP', style: TextStyle(color: Colors.white54)),
            const SizedBox(height: 40),

            // Theme Selection
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Themes', style: AppTheme.headerStyle.copyWith(fontSize: 20)),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: ThemeService.themes.length,
                itemBuilder: (context, index) {
                  final themeOption = ThemeService.themes[index];
                  return Obx(() {
                    final isSelected = ThemeService.to.currentTheme.value == themeOption;
                    return GestureDetector(
                      onTap: () => ThemeService.to.setTheme(themeOption),
                      child: Container(
                        width: 80,
                        margin: const EdgeInsets.only(right: 16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: isSelected ? Border.all(color: themeOption.primaryColor, width: 2) : Border.all(color: Colors.white12),
                          boxShadow: isSelected ? [
                            BoxShadow(color: themeOption.primaryColor.withValues(alpha: 0.3), blurRadius: 10)
                          ] : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(colors: themeOption.gradientColors),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              themeOption.name.split(' ').first,
                              style: TextStyle(
                                color: isSelected ? themeOption.primaryColor : Colors.white54,
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  });
                },
              ),
            ),
            const SizedBox(height: 40),

            // Legal Documents
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Legal', style: AppTheme.headerStyle.copyWith(fontSize: 20)),
            ),
            const SizedBox(height: 16),
            _buildListTile(
              icon: Icons.description,
              title: 'Terms and Conditions',
              onTap: controller.showTermsAndConditions,
            ),
            const SizedBox(height: 12),
            _buildListTile(
              icon: Icons.privacy_tip,
              title: 'Privacy Policy',
              onTap: controller.showPrivacyPolicy,
            ),
            const SizedBox(height: 100), // padding for curved nav bar
          ],
        ),
      ),
    );
  }

  Widget _buildListTile({required IconData icon, required String title, required VoidCallback onTap}) {
    return Obx(() {
      final theme = ThemeService.to.currentTheme.value;
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(
            children: [
              Icon(icon, color: theme.primaryColor),
              const SizedBox(width: 16),
              Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16))),
              const Icon(Icons.chevron_right, color: Colors.white54),
            ],
          ),
        ),
      );
    });
  }
}
