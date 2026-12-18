import 'package:get/get.dart';
import 'digital_sketch_controller.dart';

class DigitalSketchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DigitalSketchController>(() => DigitalSketchController());
  }
}
