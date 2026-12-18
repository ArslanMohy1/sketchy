import 'dart:io';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/theme_service.dart';
import '../../routes/app_routes.dart';

class MainWrapperController extends GetxController {
  final RxInt selectedIndex = 0.obs;
  final ImagePicker _picker = ImagePicker();

  void changeTabIndex(int index) {
    if (index == 1) {
      // Capture button
      _captureAndTrace();
    } else {
      // 0 = Home, 2 = Settings
      selectedIndex.value = index;
    }
  }

  Future<void> _captureAndTrace() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (image != null) {
        final bytes = await File(image.path).readAsBytes();
        // Route directly to tracing mode with the image bytes as arguments
        Get.toNamed(Routes.TRACING, arguments: {'imageBytes': bytes});
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to capture image');
    }
  }

  Future<bool> onWillPop() async {
    bool exit = false;
    await Get.defaultDialog(
      title: 'Exit App',
      middleText: 'Do you really want to exit Sketchy?',
      backgroundColor: Get.theme.scaffoldBackgroundColor,
      titleStyle: Get.theme.textTheme.titleLarge,
      middleTextStyle: Get.theme.textTheme.bodyMedium,
      textConfirm: 'Yes',
      textCancel: 'No',
      confirmTextColor: ThemeService.to.currentTheme.value.onPrimaryColor,
      cancelTextColor: Get.theme.textTheme.bodyMedium?.color,
      buttonColor: ThemeService.to.currentTheme.value.primaryColor,
      onConfirm: () {
        exit = true;
        Get.back();
      },
    );
    
    if (exit) {
      SystemNavigator.pop();
    }
    
    return exit;
  }
}
