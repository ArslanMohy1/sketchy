import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:gal/gal.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/image_processing.dart';

class SketchController extends GetxController {
  final ImagePicker _picker = ImagePicker();
  
  Rx<Uint8List?> originalImageBytes = Rx<Uint8List?>(null);
  Rx<Uint8List?> sketchImageBytes = Rx<Uint8List?>(null);
  RxBool isProcessing = false.obs;
  RxBool isSaving = false.obs;

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
    );
    if (image == null) return;

    final croppedFile = await ImageCropper().cropImage(
      sourcePath: image.path,

      uiSettings: [
        AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: AppColors.surfaceContainerHigh,
            toolbarWidgetColor: AppColors.primaryCyan,
            activeControlsWidgetColor: AppColors.primaryCyan,
            backgroundColor: AppColors.surfaceDim,
            cropFrameColor: AppColors.primaryCyan,
            cropGridColor: AppColors.primaryCyan.withValues(alpha: 0.5),
            dimmedLayerColor: Colors.black.withValues(alpha: 0.8),
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false),
        IOSUiSettings(
          title: 'Crop Image',
        ),
      ],
    );

    if (croppedFile == null) return;

    final bytes = await croppedFile.readAsBytes();
    originalImageBytes.value = bytes;
    sketchImageBytes.value = null; // Clear previous sketch
    
    await processSketch(bytes);
  }

  Future<void> processSketch(Uint8List bytes) async {
    isProcessing.value = true;
    try {
      final processedBytes = await ImageProcessingUtils.processForPencilSketch(bytes);
      sketchImageBytes.value = processedBytes;
    } catch (e) {
      Get.snackbar('Processing Error', 'Failed to generate sketch: $e');
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> saveToGallery() async {
    if (sketchImageBytes.value == null) return;

    isSaving.value = true;
    try {
      final hasAccess = await Gal.hasAccess();
      if (!hasAccess) {
        final request = await Gal.requestAccess();
        if (!request) {
          Get.snackbar('Permission Denied', 'Cannot save without gallery access');
          return;
        }
      }

      await Gal.putImageBytes(sketchImageBytes.value!, name: 'sketchy_sketch_${DateTime.now().millisecondsSinceEpoch}');
      Get.snackbar(
        'Success', 
        'Sketch saved to gallery!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black54,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Save Error', 'Failed to save image: $e');
    } finally {
      isSaving.value = false;
    }
  }

  void reset() {
    originalImageBytes.value = null;
    sketchImageBytes.value = null;
  }
}
