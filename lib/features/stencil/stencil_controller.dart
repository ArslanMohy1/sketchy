import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gal/gal.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../core/utils/image_processing.dart';

/// One entry in the stencil undo history
class _StencilSnapshot {
  final double threshold;
  final Uint8List? imageBytes;
  _StencilSnapshot({required this.threshold, required this.imageBytes});
}

class StencilController extends GetxController {
  static const int _maxHistory = 20;

  final ImagePicker _picker = ImagePicker();

  Rxn<Uint8List> originalImageBytes = Rxn<Uint8List>();
  Rxn<Uint8List> processedImageBytes = Rxn<Uint8List>();
  RxBool isProcessing = false.obs;

  RxDouble threshold = 128.0.obs;

  /// Which sidebar tool is currently highlighted (0=pick, 1=save, 2=re-process, 3=undo)
  RxInt activeTool = 0.obs;

  // ── Undo history ──────────────────────────────────────────────────────────
  final List<_StencilSnapshot> _history = [];
  final RxBool canUndo = false.obs;

  void _pushSnapshot() {
    _history.add(_StencilSnapshot(
      threshold: threshold.value,
      imageBytes: processedImageBytes.value,
    ));
    if (_history.length > _maxHistory) _history.removeAt(0);
    canUndo.value = true;
  }

  void undo() {
    if (_history.isEmpty) {
      Get.snackbar('Undo', 'Nothing to undo',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.black54,
          colorText: Colors.white70,
          duration: const Duration(seconds: 2));
      return;
    }
    final snap = _history.removeLast();
    // Restore without triggering debounce-reprocess
    threshold.value = snap.threshold;
    processedImageBytes.value = snap.imageBytes;
    canUndo.value = _history.isNotEmpty;
    activeTool.value = 3;
  }

  @override
  void onInit() {
    super.onInit();
    // Debounce the threshold slider — pushes snapshot BEFORE processing
    debounce(threshold, (_) => _processImage(),
        time: const Duration(milliseconds: 300));
  }

  Future<void> pickImage() async {
    activeTool.value = 0;
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
    );
    if (image != null) {
      _pushSnapshot();
      originalImageBytes.value = await image.readAsBytes();
      await _processImage();
    }
  }

  Future<void> _processImage() async {
    if (originalImageBytes.value == null) return;

    isProcessing.value = true;
    try {
      final processed = await ImageProcessingUtils.processForTattooStencil(
          originalImageBytes.value!, threshold.value.toInt());
      processedImageBytes.value = processed;
    } catch (e) {
      Get.snackbar('Error', 'Failed to process image');
    } finally {
      isProcessing.value = false;
    }
  }

  void updateThreshold(double value) {
    // Push before changing so the old state is saved
    _pushSnapshot();
    threshold.value = value;
  }

  /// Re-runs processing with the current threshold (sidebar contrast button).
  Future<void> reProcess() async {
    activeTool.value = 2;
    _pushSnapshot();
    await _processImage();
  }

  /// Resets threshold to default 128 and re-processes (sidebar undo / reset button).
  Future<void> resetToOriginal() async {
    _pushSnapshot();
    activeTool.value = 3;
    threshold.value = 128.0;
    await _processImage();
  }

  Future<void> saveToGallery() async {
    activeTool.value = 1;
    if (processedImageBytes.value == null) {
      Get.snackbar('Nothing to save', 'Pick an image to create a stencil first',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.black54,
          colorText: Colors.white);
      return;
    }
    try {
      await Gal.putImageBytes(processedImageBytes.value!,
          name: 'sketchy_stencil_${DateTime.now().millisecondsSinceEpoch}');
      Get.snackbar(
        'Success',
        'Stencil saved to gallery',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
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
