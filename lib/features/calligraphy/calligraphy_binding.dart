import 'package:get/get.dart';
import 'calligraphy_controller.dart';

class CalligraphyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CalligraphyController>(() => CalligraphyController());
  }
}
