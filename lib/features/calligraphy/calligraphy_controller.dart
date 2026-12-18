import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gal/gal.dart';
import 'package:google_fonts/google_fonts.dart';

class CalligraphyController extends GetxController {
  final TextEditingController textController = TextEditingController(text: 'Trace Me');
  
  final List<String> fonts = [
    'Roboto',
    'Dancing Script',
    'Great Vibes',
    'Pacifico',
    'Caveat'
  ];
  
  RxString selectedFont = 'Dancing Script'.obs;
  Rxn<Uint8List> generatedImageBytes = Rxn<Uint8List>();
  RxBool isGenerating = false.obs;

  @override
  void onInit() {
    super.onInit();
    textController.addListener(_generateImage);
    ever(selectedFont, (_) => _generateImage());
    _generateImage();
  }

  void setFont(String fontName) {
    selectedFont.value = fontName;
  }

  Future<void> _generateImage() async {
    final text = textController.text;
    if (text.isEmpty) {
      generatedImageBytes.value = null;
      return;
    }

    isGenerating.value = true;
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = Colors.black;

      final textStyle = GoogleFonts.getFont(
        selectedFont.value,
        textStyle: TextStyle(
          fontSize: 120,
          foreground: paint,
        )
      );

      // Explicitly wait for the font to finish loading so the Canvas can paint it correctly.
      await GoogleFonts.pendingFonts([textStyle.fontFamily ?? '']);

      final textSpan = TextSpan(text: text, style: textStyle);
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      );

      // Add maxWidth to force text wrapping
      textPainter.layout(maxWidth: 1000);
      
      // Draw white background
      final bgPaint = Paint()..color = Colors.white;
      final rect = Rect.fromLTWH(0, 0, textPainter.width + 100, textPainter.height + 100);
      canvas.drawRect(rect, bgPaint);
      
      // Draw text
      textPainter.paint(canvas, const Offset(50, 50));

      final picture = recorder.endRecording();
      final image = await picture.toImage(rect.width.toInt(), rect.height.toInt());
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      
      generatedImageBytes.value = byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint("Generation error: $e");
    } finally {
      isGenerating.value = false;
    }
  }

  void sendToTracing() {
    if (generatedImageBytes.value == null) return;
    Get.toNamed('/tracing', arguments: {'imageBytes': generatedImageBytes.value});
  }

  Future<void> saveToGallery() async {
    if (generatedImageBytes.value == null) return;
    try {
      await Gal.putImageBytes(generatedImageBytes.value!,
          name: 'sketchy_calligraphy_${DateTime.now().millisecondsSinceEpoch}');
      Get.snackbar('Success', 'Calligraphy saved to gallery', 
          snackPosition: SnackPosition.BOTTOM, 
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to save to gallery');
    }
  }

  @override
  void onClose() {
    textController.dispose();
    super.onClose();
  }
}
