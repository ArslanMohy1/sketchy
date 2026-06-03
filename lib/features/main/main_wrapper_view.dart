import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'main_wrapper_controller.dart';
import '../home/home_view.dart';
import '../settings/settings_view.dart';
import '../../core/theme/theme_service.dart';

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
        body: Obx(() {
          return IndexedStack(
            // We map the index because index 1 is reserved for the capture action
            index: controller.selectedIndex.value == 2 ? 1 : 0,
            children: const [
              HomeView(),
              SettingsView(),
            ],
          );
        }),
        bottomNavigationBar: Obx(() {
          final theme = ThemeService.to.currentTheme.value;
          return CurvedNavigationBar(
            index: controller.selectedIndex.value,
            height: 60.0,
            color: theme.backgroundColor,
            buttonBackgroundColor: theme.primaryColor,
            backgroundColor: Colors.transparent,
            animationCurve: Curves.easeInOut,
            animationDuration: const Duration(milliseconds: 300),
            onTap: controller.changeTabIndex,
            items: <Widget>[
              Icon(Icons.home, size: 30, color: Colors.white),
              Icon(Icons.camera_alt, size: 30, color: Colors.white),
              Icon(Icons.settings, size: 30, color: Colors.white),
            ],
          );
        }),
      ),
    );
  }
}
