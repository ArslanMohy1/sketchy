import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main_wrapper_controller.dart';
import '../home/home_view.dart';
import '../settings/settings_view.dart';
import '../../core/theme/theme_service.dart';
import '../../core/theme/app_theme.dart';

class MainWrapperView extends GetView<MainWrapperController> {
  const MainWrapperView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await controller.onWillPop();
      },
      child: Scaffold(
        extendBody: true,
        backgroundColor: Colors.black,
        body: Obx(() {
          return IndexedStack(
            index: controller.selectedIndex.value == 2 ? 1 : 0,
            children: const [
              HomeView(),
              SettingsView(),
            ],
          );
        }),
        bottomNavigationBar: const _StitchBottomNav(),
      ),
    );
  }
}

class _StitchBottomNav extends GetView<MainWrapperController> {
  const _StitchBottomNav();

  @override
  Widget build(BuildContext context) {
    return Padding(
      // FIX: Use max(20, viewPadding.bottom) so pill never overlaps Android gesture bar
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        bottom: [20.0, MediaQuery.of(context).viewPadding.bottom].reduce((a, b) => a > b ? a : b),
      ),
      child: Obx(() {
        final selectedIndex = controller.selectedIndex.value;
        final theme = ThemeService.to.currentTheme.value;

        return ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.12),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // Home tab
                  _NavItem(
                    icon: Icons.home_rounded,
                    label: 'HOME',
                    isActive: selectedIndex == 0,
                    activeColor: theme.primaryColor,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      controller.changeTabIndex(0);
                    },
                  ),
                  // Capture (center — navigates to AR Tracing)
                  _NavItem(
                    icon: Icons.add_a_photo_rounded,
                    label: 'CAPTURE',
                    isActive: selectedIndex == 1,
                    activeColor: theme.primaryColor,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      controller.changeTabIndex(1);
                    },
                  ),
                  // Settings tab
                  _NavItem(
                    icon: Icons.settings_rounded,
                    label: 'SETTINGS',
                    isActive: selectedIndex == 2,
                    activeColor: theme.primaryColor,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      controller.changeTabIndex(2);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: 52,
        height: 52,
        decoration: isActive
            ? BoxDecoration(
                color: activeColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.45),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ],
              )
            : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: isActive ? Colors.black : AppColors.onSurfaceVariant,
            ),
            if (!isActive) ...[
              const SizedBox(height: 2),
              Text(
                label,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
