import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gal/gal.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../core/utils/image_processing.dart';

class StencilController extends GetxController {
  final ImagePicker _picker = ImagePicker();
  
  Rxn<Uint8List> originalImageBytes = Rxn<Uint8List>();
  Rxn<Uint8List> processedImageBytes = Rxn<Uint8List>();
  RxBool isProcessing = false.obs;
  
  RxDouble threshold = 128.0.obs;
  
  @override
  void onInit() {
    super.onInit();
    // Debounce the threshold slider to prevent spamming compute() isolates
    debounce(threshold, (_) => _processImage(), time: const Duration(milliseconds: 300));
  }

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
    );
    if (image != null) {
      originalImageBytes.value = await image.readAsBytes();
      await _processImage();
    }
  }

  Future<void> _processImage() async {
    if (originalImageBytes.value == null) return;
    
    isProcessing.value = true;
    try {
      final processed = await ImageProcessingUtils.processForTattooStencil(
        originalImageBytes.value!, 
        threshold.value.toInt()
      );
      processedImageBytes.value = processed;
    } catch (e) {
      Get.snackbar('Error', 'Failed to process image');
    } finally {
      isProcessing.value = false;
    }
  }

  void updateThreshold(double value) {
    threshold.value = value;
  }

  Future<void> saveToGallery() async {
    if (processedImageBytes.value == null) return;
    try {
      await Gal.putImageBytes(processedImageBytes.value!);
      Get.snackbar('Success', 'Stencil saved to gallery', 
          snackPosition: SnackPosition.BOTTOM, 
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to save to gallery');
    }
  }

  Future<void> printPdf() async {
    if (processedImageBytes.value == null) return;
    
    isProcessing.value = true;
    try {
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async {
          final doc = pw.Document();
          final image = pw.MemoryImage(processedImageBytes.value!);

          doc.addPage(
            pw.Page(
              pageFormat: format,
              build: (pw.Context context) {
                return pw.Center(
                  child: pw.Image(image, fit: pw.BoxFit.contain),
                );
              },
            ),
          );
          return doc.save();
        },
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to print PDF: $e');
    } finally {
      isProcessing.value = false;
    }
  }
}
