import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sketchy/core/theme/app_theme.dart';
import 'splash_controller.dart';
import '../../core/theme/theme_service.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Sketchy',
              style: AppTheme.headerStyle.copyWith(fontSize: 64),
            ),
            const SizedBox(height: 40),
            Obx(() {
              final theme = ThemeService.to.currentTheme.value;
              return CircularProgressIndicator(
                color: theme.primaryColor,
              );
            }),
          ],
        ),
      ),
    );
  }
}
