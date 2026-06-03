import 'package:get/get.dart';
import 'main_wrapper_controller.dart';
import '../home/home_controller.dart';
import '../settings/settings_controller.dart';

class MainWrapperBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(MainWrapperController());
    Get.put(HomeController());
    Get.put(SettingsController());
  }
}
