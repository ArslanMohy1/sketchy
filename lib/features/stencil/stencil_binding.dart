import 'package:get/get.dart';
import 'stencil_controller.dart';

class StencilBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StencilController>(() => StencilController());
  }
}
