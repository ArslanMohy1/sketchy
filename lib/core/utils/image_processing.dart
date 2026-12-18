import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

enum TracingFilter {
  original,
  edgeSharp,
  edgeNormal,
  edgeThick,
  pencil,
}

class ImageProcessingUtils {
  static Future<Uint8List?> processForTracing(
    Uint8List imageBytes, {
    TracingFilter filter = TracingFilter.edgeNormal,
    double edgeThreshold = 0.0, // 0.0 to 1.0 (amount of noise to remove)
  }) async {
    return compute(_processForTracingSync, {
      'bytes': imageBytes,
      'filter': filter,
      'threshold': edgeThreshold,
    });
  }

  static Uint8List? _processForTracingSync(Map<String, dynamic> params) {
    final Uint8List imageBytes = params['bytes'];
    final TracingFilter filter = params['filter'];
    final double threshold = params['threshold'];
    
    if (filter == TracingFilter.original) {
      return imageBytes;
    }

    if (filter == TracingFilter.pencil) {
      return _processForPencilSketchSync(imageBytes);
    }

    final image = img.decodeImage(imageBytes);
    if (image == null) return null;

    var processed = img.grayscale(image);
    
    int blurRadius;
    switch (filter) {
      case TracingFilter.edgeSharp:
        blurRadius = 0; // Very thin, detailed edges
        break;
      case TracingFilter.edgeNormal:
        blurRadius = 2; // Default, medium edges
        break;
      case TracingFilter.edgeThick:
        blurRadius = 5; // Wide gradients for thicker edges
        break;
      default:
        blurRadius = 2;
    }
    
    if (blurRadius > 0) {
      processed = img.gaussianBlur(processed, radius: blurRadius);
    }
    
    processed = img.sobel(processed);
    processed = img.invert(processed);

    // Apply edge threshold (Simplify logic)
    // threshold is 0.0 to 1.0. 
    // Inverted image: white (255) is background, black (0) is edge. 
    // Noise (weak edges) are light grays.
    // We want to turn pixels > (255 - t) into white.
    if (threshold > 0.0) {
      int t = (threshold * 255).toInt();
      int cutoff = 255 - t;
      for (var p in processed) {
        if (p.r > cutoff) {
          p.setRgb(255, 255, 255);
        }
      }
    }

    return img.encodePng(processed);
  }

  /// Processes an image for a high-contrast tattoo stencil
  static Future<Uint8List?> processForTattooStencil(
      Uint8List imageBytes, int threshold) async {
    return compute(_processForTattooStencilSync, {
      'bytes': imageBytes,
      'threshold': threshold,
    });
  }

  static Uint8List? _processForTattooStencilSync(
      Map<String, dynamic> params) {
    final Uint8List imageBytes = params['bytes'];
    final int threshold = params['threshold'];

    final image = img.decodeImage(imageBytes);
    if (image == null) return null;

    final processed = img.grayscale(image);
    var darkPixels = 0;
    for (final p in processed) {
      if (p.r < threshold) {
        p.setRgb(0, 0, 0);
        darkPixels++;
      } else {
        p.setRgb(255, 255, 255);
      }
    }
    // A stencil must be dark lines on light paper. A light-on-dark source
    // (e.g. neon art) thresholds to mostly black, so flip it to keep ink low.
    if (darkPixels * 2 > processed.width * processed.height) {
      img.invert(processed);
    }
    return img.encodePng(processed);
  }

  // ── Sketch Generation ──────────────────────────────────────────────────

  /// Processes an image into a realistic pencil sketch
  static Future<Uint8List?> processForPencilSketch(Uint8List imageBytes) async {
    return compute(_processForPencilSketchSync, imageBytes);
  }

  static Uint8List? _processForPencilSketchSync(Uint8List imageBytes) {
    final original = img.decodeImage(imageBytes);
    if (original == null) return null;

    // 1. Grayscale the image
    final grayscale = img.grayscale(original);
    
    // 2. Create an inverted copy
    // We clone it first so we don't mutate the original grayscale image
    final inverted = img.invert(img.Image.from(grayscale));

    // 3. Apply Gaussian blur to the inverted image
    final blurred = img.gaussianBlur(inverted, radius: 10);

    // 4. Color Dodge blend: grayscale (bottom layer) + blurred inverted (top layer)
    final sketch = img.Image.from(grayscale);
    for (int y = 0; y < sketch.height; y++) {
      for (int x = 0; x < sketch.width; x++) {
        final pBase = grayscale.getPixel(x, y);
        final pBlend = blurred.getPixel(x, y);
        
        final base = pBase.r;
        final blend = pBlend.r;
        
        int result;
        if (blend == 255) {
          result = 255;
        } else {
          result = ((base.toInt() << 8) ~/ (255 - blend));
          if (result > 255) result = 255;
        }
        
        sketch.setPixelRgb(x, y, result, result, result);
      }
    }

    return img.encodePng(sketch);
  }

  // ── Pre-AR edit transforms ────────────────────────────────────────────────

  /// Apply user edits (flip, rotate, brightness, contrast) to raw bytes.
  /// All transforms run in a compute isolate so the UI stays responsive.
  static Future<Uint8List?> applyEdits(
      Uint8List imageBytes, ImageEditParams params) async {
    return compute(_applyEditsSync, {
      'bytes': imageBytes,
      'params': params,
    });
  }

  static Uint8List? _applyEditsSync(Map<String, dynamic> args) {
    final Uint8List bytes = args['bytes'];
    final ImageEditParams p = args['params'];

    img.Image? image = img.decodeImage(bytes);
    if (image == null) return null;

    // Flip
    if (p.flipHorizontal) image = img.flipHorizontal(image);
    if (p.flipVertical) image = img.flipVertical(image);

    // Rotate (clockwise steps of 90°)
    if (p.rotation90Steps != 0) {
      image = img.copyRotate(image, angle: p.rotation90Steps * 90.0);
    }

    // Brightness & Contrast
    // adjustColor expects values: brightness -1..1, contrast 0..2
    if (p.brightness != 0.0 || p.contrast != 1.0) {
      image = img.adjustColor(
        image,
        brightness: p.brightness, // 0 = no change, ±1 = full
        contrast: p.contrast,     // 1 = no change, 2 = double
      );
    }

    return img.encodePng(image);
  }
}

/// Holds all user-chosen edit params — cheap to pass to an isolate.
class ImageEditParams {
  final bool flipHorizontal;
  final bool flipVertical;
  final int rotation90Steps; // 0, 1, 2, 3 → 0°, 90°, 180°, 270°
  final double brightness;   // -1 .. 1, default 0
  final double contrast;     // 0.5 .. 2, default 1

  const ImageEditParams({
    this.flipHorizontal = false,
    this.flipVertical = false,
    this.rotation90Steps = 0,
    this.brightness = 0.0,
    this.contrast = 1.0,
  });

  ImageEditParams copyWith({
    bool? flipHorizontal,
    bool? flipVertical,
    int? rotation90Steps,
    double? brightness,
    double? contrast,
  }) {
    return ImageEditParams(
      flipHorizontal: flipHorizontal ?? this.flipHorizontal,
      flipVertical: flipVertical ?? this.flipVertical,
      rotation90Steps: rotation90Steps ?? this.rotation90Steps,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
    );
  }

  bool get isDefault =>
      !flipHorizontal &&
      !flipVertical &&
      rotation90Steps == 0 &&
      brightness == 0.0 &&
      contrast == 1.0;
}
