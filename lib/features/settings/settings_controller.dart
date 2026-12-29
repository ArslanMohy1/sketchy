import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/theme_service.dart';
import '../../core/theme/app_theme.dart';

class SettingsController extends GetxController {
  final RxString profileImagePath = ''.obs;
  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    _loadProfileImage();
  }

  void _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    profileImagePath.value = prefs.getString('profile_image') ?? '';
  }

  Future<void> pickProfileImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      profileImagePath.value = image.path;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image', image.path);
    }
  }

  void showTermsAndConditions() {
    _showLegalDialog(
      title: 'Terms & Conditions',
      buttonLabel: 'I Agree',
      body: 'Sketchy is an offline drawing, AR tracing, stencil, and calligraphy '
          'utility published by Rex Technologies.\n\n'
          '1. License: You receive a personal, non-transferable license to use '
          'Sketchy on devices you own or control.\n\n'
          '2. Your Artwork & Content: You retain full rights to any photos you '
          'import and any sketches, stencils, or timelapses you create. Please '
          'ensure you have permission to use any reference images you import.\n\n'
          '3. Local Storage: All saved projects, preferences, and profile images '
          'are stored locally on your device. Uninstalling the app or clearing '
          'app data removes local progress permanently.\n\n'
          '4. No Warranty: Sketchy is provided "as is" without warranty of any kind.\n\n'
          'Contact: support@rextech.pk',
    );
  }

  void showPrivacyPolicy() {
    _showLegalDialog(
      title: 'Privacy Policy',
      buttonLabel: 'Got It',
      body: 'Sketchy processes all photos, stencils, drawings, and screen '
          'recordings 100% locally on your device.\n\n'
          '• No Account or Tracking: Sketchy does not require sign-in and does '
          'not collect analytics, advertising IDs, or personal identifiers.\n\n'
          '• Camera: Used only on-device to display the live camera feed behind '
          'your tracing overlay in AR Tracing mode.\n\n'
          '• Photo Library: Used only when you choose a reference or profile '
          'image, or when you save sketches, stencils, calligraphy, or timelapse '
          'videos to your gallery.\n\n'
          '• Local Data: Your theme choice, profile photo path, and saved '
          'digital sketch strokes remain on your phone. Nothing is uploaded to '
          'our servers.\n\n'
          'Contact: support@rextech.pk',
    );
  }

  void _showLegalDialog({
    required String title,
    required String body,
    required String buttonLabel,
  }) {
    final theme = ThemeService.to.currentTheme.value;
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.glassBorder),
        ),
        title: Text(
          title,
          style: Get.theme.textTheme.titleLarge?.copyWith(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: SingleChildScrollView(
          child: Text(
            body,
            style: Get.theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            style: TextButton.styleFrom(
              foregroundColor: theme.primaryColor,
            ),
            child: Text(
              buttonLabel,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
