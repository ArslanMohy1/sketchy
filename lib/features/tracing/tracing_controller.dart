import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/utils/image_processing.dart';
import 'package:palette_generator/palette_generator.dart';
class TracingController extends GetxController {
  CameraController? cameraController;
  RxBool isCameraInitialized = false.obs;
  RxBool isLocked = false.obs;
  RxDouble opacity = 0.5.obs;
  RxBool isProcessing = false.obs;
  
  Rx<Uint8List?> processedImageBytes = Rx<Uint8List?>(null);

  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    _initCamera();
    if (Get.arguments != null && Get.arguments['imageBytes'] != null) {
      _processImageBytes(Get.arguments['imageBytes']);
    }
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;
      
      // Select the first back camera
      final backCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      cameraController = CameraController(
        backCamera, 
        ResolutionPreset.medium, 
        enableAudio: false,
      );

      await cameraController!.initialize();
      isCameraInitialized.value = true;
    } catch (e) {
      Get.snackbar('Camera Error', 'Could not initialize camera: $e');
    }
  }

  Future<void> pickAndProcessImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
    );
    if (image == null) return;
    
    final bytes = await image.readAsBytes();
    await _processImageBytes(bytes);
  }

  Future<void> _processImageBytes(Uint8List bytes) async {
    isProcessing.value = true;
    try {
      try {
        final palette = await PaletteGenerator.fromImageProvider(MemoryImage(bytes));
        dominantColors.value = palette.colors.take(5).toList();
      } catch (_) {}

      final processedBytes = await ImageProcessingUtils.processForTracing(bytes);
      processedImageBytes.value = processedBytes;
    } catch (e) {
      Get.snackbar('Processing Error', 'Failed to process image: $e');
    } finally {
      isProcessing.value = false;
    }
  }

  // Phase 3 State
  RxBool isGridVisible = false.obs;
  RxBool isInverted = false.obs;
  RxList<Color> dominantColors = <Color>[].obs;
  RxDouble pitch = 0.0.obs;
  RxDouble yaw = 0.0.obs;

  void toggleGrid() => isGridVisible.value = !isGridVisible.value;
  void toggleInvert() => isInverted.value = !isInverted.value;
  void updatePitch(double value) => pitch.value = value;
  void updateYaw(double value) => yaw.value = value;

  // Gesture Transform State
  Rx<Offset> position = Offset.zero.obs;
  RxDouble scale = 1.0.obs;
  RxDouble rotation = 0.0.obs;

  double _baseScale = 1.0;
  double _baseRotation = 0.0;

  void onScaleStart() {
    _baseScale = scale.value;
    _baseRotation = rotation.value;
  }

  void onScaleUpdate(ScaleUpdateDetails details) {
    if (isLocked.value) return;
    position.value += details.focalPointDelta;
    scale.value = _baseScale * details.scale;
    rotation.value = _baseRotation + details.rotation;
  }

  void toggleLock() {
    isLocked.value = !isLocked.value;
  }

  void setOpacity(double value) {
    opacity.value = value;
  }

  Future<void> toggleFlashlight() async {
    if (cameraController == null || !cameraController!.value.isInitialized) return;
    
    if (cameraController!.value.flashMode == FlashMode.torch) {
      await cameraController!.setFlashMode(FlashMode.off);
    } else {
      await cameraController!.setFlashMode(FlashMode.torch);
    }
  }

  @override
  void onClose() {
    cameraController?.dispose();
    processedImageBytes.value = null; // Free up memory
    super.onClose();
  }
}
