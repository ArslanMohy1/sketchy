import 'package:get/get.dart';
import 'sketch_controller.dart';

class SketchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SketchController>(() => SketchController());
  }
}
