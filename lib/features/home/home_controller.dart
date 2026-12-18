import 'package:get/get.dart';
import '../../routes/app_routes.dart';

class HomeController extends GetxController {
  void navigateToTracing() {
    Get.toNamed(Routes.TRACING);
  }

  void navigateToStencil() {
    Get.toNamed(Routes.STENCIL);
  }

  void navigateToCalligraphy() {
    Get.toNamed(Routes.CALLIGRAPHY);
  }

  void navigateToSketch() {
    Get.toNamed(Routes.SKETCH);
  }

  void navigateToDigitalSketch() {
    Get.toNamed(Routes.DIGITAL_SKETCH);
  }
}
