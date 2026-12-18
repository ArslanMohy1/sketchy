import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/theme_service.dart';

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
    Get.defaultDialog(
      title: 'Terms & Conditions',
      middleText: 'By using Sketchy, you agree to our awesome terms and conditions.\n\n1. Be creative.\n2. Have fun.',
      backgroundColor: Get.theme.scaffoldBackgroundColor,
      titleStyle: Get.theme.textTheme.titleLarge,
      middleTextStyle: Get.theme.textTheme.bodyMedium,
      textConfirm: 'I Agree',
      confirmTextColor: ThemeService.to.currentTheme.value.onPrimaryColor,
      buttonColor: ThemeService.to.currentTheme.value.primaryColor,
      onConfirm: () => Get.back(),
    );
  }

  void showPrivacyPolicy() {
    Get.defaultDialog(
      title: 'Privacy Policy',
      middleText: 'Your sketches and data belong to you. We do not upload your images to any remote servers without your permission.',
      backgroundColor: Get.theme.scaffoldBackgroundColor,
      titleStyle: Get.theme.textTheme.titleLarge,
      middleTextStyle: Get.theme.textTheme.bodyMedium,
      textConfirm: 'Got it',
      confirmTextColor: ThemeService.to.currentTheme.value.onPrimaryColor,
      buttonColor: ThemeService.to.currentTheme.value.primaryColor,
      onConfirm: () => Get.back(),
    );
  }
}
