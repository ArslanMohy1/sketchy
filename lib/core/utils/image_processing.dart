import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class ImageProcessingUtils {
  /// Processes an image for tracing (Edge Detection)
  /// This should be called via compute() to run in a separate isolate.
  static Future<Uint8List?> processForTracing(Uint8List imageBytes) async {
    return compute(_processForTracingSync, imageBytes);
  }

  static Uint8List? _processForTracingSync(Uint8List imageBytes) {
    // Decode image
    final image = img.decodeImage(imageBytes);
    if (image == null) return null;

    // Convert to grayscale
    var processed = img.grayscale(image);

    // Apply Gaussian blur for noise reduction
    processed = img.gaussianBlur(processed, radius: 2);

    // Apply edge detection (Sobel)
    processed = img.sobel(processed);

    // Invert colors so edges are black on white background
    processed = img.invert(processed);

    // Encode back to PNG
    return img.encodePng(processed);
  }

  /// Processes an image for a high-contrast tattoo stencil
  static Future<Uint8List?> processForTattooStencil(Uint8List imageBytes, int threshold) async {
    return compute(_processForTattooStencilSync, {
      'bytes': imageBytes,
      'threshold': threshold,
    });
  }

  static Uint8List? _processForTattooStencilSync(Map<String, dynamic> params) {
    final Uint8List imageBytes = params['bytes'];
    final int threshold = params['threshold'];

    final image = img.decodeImage(imageBytes);
    if (image == null) return null;

    // Convert to grayscale
    var processed = img.grayscale(image);

    // Apply hard thresholding
    for (var p in processed) {
      // In grayscale, r = g = b. We can just check the red channel.
      if (p.r < threshold) {
        p.setRgb(0, 0, 0); // Black
      } else {
        p.setRgb(255, 255, 255); // White
      }
    }

    return img.encodePng(processed);
  }
}
