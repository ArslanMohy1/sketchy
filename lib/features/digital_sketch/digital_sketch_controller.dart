import 'dart:ui' as ui;
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gal/gal.dart';
import 'package:image/image.dart' as img;

import 'stroke_model.dart';
import 'sketch_storage_service.dart';
import '../../core/theme/app_theme.dart';

enum CurveState { idle, drawingLine, bending }

class DigitalSketchController extends GetxController {
  // ── Canvas State ──────────────────────────────────────────────────────────
  final RxList<Stroke> strokes = <Stroke>[].obs;
  final RxList<Stroke> _undoHistory = <Stroke>[].obs;
  
  Rx<Stroke?> currentStroke = Rx<Stroke?>(null);

  // ── Tool State ────────────────────────────────────────────────────────────
  Rx<Color> selectedColor = AppColors.primaryCyan.obs;
  RxDouble strokeWidth = 5.0.obs;
  RxDouble smoothness = 5.0.obs; // Line smoothing/simplifier distance
  RxDouble brushOpacity = 1.0.obs; // Brush opacity (0.0 to 1.0)
  RxDouble stabilizer = 0.5.obs; // Streamline/stabilization (0.0 to 1.0)
  Rx<BrushType> currentBrushType = BrushType.pan.obs; // Default to Pan tool for zooming
  BrushType? _previousBrushType;

  // ── Pointer & Gesture Tracking State ──────────────────────────────────────
  final Set<int> _activePointerIds = <int>{};
  RxInt activePointers = 0.obs;
  bool _isDrawing = false;
  bool _isWarping = false;

  // ── Tweak Line State ──────────────────────────────────────────────────────
  Rx<Stroke?> tweakingStroke = Rx<Stroke?>(null);
  Offset? _tweakStartTouch;
  List<Offset>? _tweakOriginalPoints;
  int _tweakClosestIdx = -1;

  // ── Eyedropper State ──────────────────────────────────────────────────────
  RxBool isEyedropperActive = false.obs;
  Rx<Offset> eyedropperPosition = Offset.zero.obs; // screen global coordinate
  Rx<Offset> lastCanvasTouchPosition = Offset.zero.obs; // canvas local coordinate
  Rx<Color?> eyedropperColor = Rx<Color?>(null);
  img.Image? _decodedImage;

  // ── Curve Tool State ──────────────────────────────────────────────────────
  CurveState _curveState = CurveState.idle;
  Offset? _curveStart;
  Offset? _curveEnd;

  // ── Background Image State ────────────────────────────────────────────────
  Rx<Uint8List?> backgroundImageBytes = Rx<Uint8List?>(null);
  RxBool showBackgroundImage = true.obs;
  final ImagePicker _picker = ImagePicker();

  // ── Export State ──────────────────────────────────────────────────────────
  final GlobalKey canvasKey = GlobalKey();
  final GlobalKey stackKey = GlobalKey();
  RxBool isSaving = false.obs;
  RxBool isExporting = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Decode image when background image is loaded/modified
    ever(backgroundImageBytes, (bytes) {
      if (bytes != null) {
        try {
          _decodedImage = img.decodeImage(bytes);
        } catch (e) {
          debugPrint("Failed to decode background image: $e");
          _decodedImage = null;
        }
      } else {
        _decodedImage = null;
      }
    });
  }

  // ── Pointer Events Handlers ────────────────────────────────────────────────
  void handlePointerDown(PointerDownEvent event) {
    _activePointerIds.add(event.pointer);
    activePointers.value = _activePointerIds.length;

    if (currentBrushType.value == BrushType.eyedropper) {
      isEyedropperActive.value = true;
      eyedropperPosition.value = event.position; // Save global position
      lastCanvasTouchPosition.value = event.localPosition; // Save local canvas coordinate
      sampleColorAt(event.localPosition);
      return;
    }

    if (currentBrushType.value == BrushType.tweak) {
      if (tweakingStroke.value == null) {
        if (activePointers.value == 1) {
          _isDrawing = true;
          _tweakStartTouch = event.localPosition;
          currentStroke.value = Stroke(
            points: [event.localPosition],
            color: selectedColor.value,
            strokeWidth: strokeWidth.value,
            brushType: BrushType.tweak,
            opacity: brushOpacity.value,
          );
        }
      } else {
        if (activePointers.value == 1) {
          _isWarping = true;
          _tweakStartTouch = event.localPosition;
          _tweakOriginalPoints = List<Offset>.from(tweakingStroke.value!.points);
          
          int closestIdx = 0;
          double minDist = double.infinity;
          for (int i = 0; i < _tweakOriginalPoints!.length; i++) {
            double d = (event.localPosition - _tweakOriginalPoints![i]).distance;
            if (d < minDist) {
              minDist = d;
              closestIdx = i;
            }
          }
          _tweakClosestIdx = closestIdx;
        } else if (activePointers.value >= 2) {
          _isWarping = false;
        }
      }
      return;
    }

    if (activePointers.value == 1 && currentBrushType.value != BrushType.pan) {
      _isDrawing = true;
      startStroke(event.localPosition);
    } else if (activePointers.value >= 2) {
      // Transition to zoom/pan: cancel current drawing stroke immediately
      if (_isDrawing) {
        _isDrawing = false;
        endStroke();
      }
    }
  }

  void handlePointerMove(PointerMoveEvent event) {
    if (currentBrushType.value == BrushType.eyedropper) {
      if (isEyedropperActive.value) {
        eyedropperPosition.value = event.position; // Save global position
        lastCanvasTouchPosition.value = event.localPosition; // Save local canvas coordinate
        sampleColorAt(event.localPosition);
      }
      return;
    }

    if (currentBrushType.value == BrushType.tweak) {
      if (tweakingStroke.value == null) {
        if (_isDrawing && activePointers.value == 1 && currentStroke.value != null && _tweakStartTouch != null) {
          final current = event.localPosition;

          final points = currentStroke.value!.points;
          if (points.isNotEmpty && smoothness.value > 0) {
            final lastPoint = points.last;
            if ((current - lastPoint).distance < smoothness.value) {
              return;
            }
          }
          points.add(current);
          currentStroke.refresh();
        }
      } else {
        if (_isWarping && activePointers.value == 1 && _tweakStartTouch != null && _tweakOriginalPoints != null && _tweakClosestIdx != -1) {
          final Offset delta = event.localPosition - _tweakStartTouch!;
          final double sigma = math.max(12.0, _tweakOriginalPoints!.length * 0.25);
          final double sigmaSq2 = 2 * sigma * sigma;

          List<Offset> newPoints = [];
          for (int i = 0; i < _tweakOriginalPoints!.length; i++) {
            final double diff = (i - _tweakClosestIdx).toDouble();
            final double weight = math.exp(-(diff * diff) / sigmaSq2);
            newPoints.add(_tweakOriginalPoints![i] + delta * weight);
          }
          tweakingStroke.value!.points.clear();
          tweakingStroke.value!.points.addAll(newPoints);
          tweakingStroke.refresh();
        }
      }
      return;
    }

    if (_isDrawing && activePointers.value == 1) {
      updateStroke(event.localPosition);
    }
  }

  void handlePointerUp(PointerUpEvent event) {
    _activePointerIds.remove(event.pointer);
    activePointers.value = _activePointerIds.length;

    if (currentBrushType.value == BrushType.eyedropper) {
      if (activePointers.value == 0) {
        isEyedropperActive.value = false;
        if (eyedropperColor.value != null) {
          setToolColor(eyedropperColor.value!);
          setBrushType(_previousBrushType ?? BrushType.pen);
        }
      }
      return;
    }

    if (currentBrushType.value == BrushType.tweak) {
      if (tweakingStroke.value == null) {
        if (_isDrawing && activePointers.value == 0) {
          _isDrawing = false;
          if (currentStroke.value != null && currentStroke.value!.points.length > 1) {
            tweakingStroke.value = currentStroke.value;
          }
          currentStroke.value = null;
        }
      } else {
        if (_isWarping && activePointers.value == 0) {
          _isWarping = false;
          _tweakStartTouch = null;
          _tweakOriginalPoints = null;
          _tweakClosestIdx = -1;
        }
      }
      return;
    }

    if (_isDrawing && activePointers.value == 0) {
      _isDrawing = false;
      endStroke();
    }
  }

  void handlePointerCancel(PointerCancelEvent event) {
    _activePointerIds.remove(event.pointer);
    activePointers.value = _activePointerIds.length;

    if (currentBrushType.value == BrushType.eyedropper) {
      if (activePointers.value == 0) {
        isEyedropperActive.value = false;
      }
      return;
    }

    if (currentBrushType.value == BrushType.tweak) {
      _isDrawing = false;
      _isWarping = false;
      _tweakStartTouch = null;
      _tweakOriginalPoints = null;
      _tweakClosestIdx = -1;
      return;
    }

    if (_isDrawing && activePointers.value == 0) {
      _isDrawing = false;
      endStroke();
    }
  }

  // ── Eyedropper Color Sampling ──────────────────────────────────────────────
  void sampleColorAt(Offset localPosition) {
    if (backgroundImageBytes.value == null || _decodedImage == null) return;
    
    final RenderBox? box = canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    
    final double canvasW = box.size.width;
    final double canvasH = box.size.height;
    final double imgW = _decodedImage!.width.toDouble();
    final double imgH = _decodedImage!.height.toDouble();
    
    // Scale and offsets for contain fit
    final double scale = math.min(canvasW / imgW, canvasH / imgH);
    final double offsetX = (canvasW - imgW * scale) / 2;
    final double offsetY = (canvasH - imgH * scale) / 2;
    
    final int imgX = ((localPosition.dx - offsetX) / scale).round().clamp(0, _decodedImage!.width - 1);
    final int imgY = ((localPosition.dy - offsetY) / scale).round().clamp(0, _decodedImage!.height - 1);
    
    try {
      final pixel = _decodedImage!.getPixel(imgX, imgY);
      final num r = pixel.r;
      final num g = pixel.g;
      final num b = pixel.b;
      final num a = pixel.a;
      eyedropperColor.value = Color.fromARGB(a.toInt(), r.toInt(), g.toInt(), b.toInt());
    } catch (e) {
      debugPrint("Failed to sample color at pixel ($imgX, $imgY): $e");
    }
  }

  img.Image? get decodedImage => _decodedImage;

  // ── Methods ───────────────────────────────────────────────────────────────

  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final bytes = await image.readAsBytes();
        backgroundImageBytes.value = bytes;
        try {
          _decodedImage = img.decodeImage(bytes);
        } catch (e) {
          _decodedImage = null;
        }
        clearCanvas(); // Reset canvas when new image is loaded
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick image: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    }
  }

  void startStroke(Offset position) {
    if (currentBrushType.value == BrushType.pan) return;

    if (currentBrushType.value == BrushType.curve) {
      if (_curveState == CurveState.idle) {
        _curveStart = position;
        _curveEnd = position;
        _curveState = CurveState.drawingLine;
        currentStroke.value = Stroke(
          points: [position, position],
          color: selectedColor.value,
          strokeWidth: strokeWidth.value,
          brushType: BrushType.curve,
          opacity: brushOpacity.value,
        );
      } else if (_curveState == CurveState.drawingLine) {
        // Tapped again to start bending the straight line
        _curveState = CurveState.bending;
        _updateCurvePoints(position);
      }
      return;
    }

    currentStroke.value = Stroke(
      points: [position],
      color: currentBrushType.value == BrushType.eraser ? Colors.transparent : selectedColor.value,
      strokeWidth: strokeWidth.value,
      brushType: currentBrushType.value,
      opacity: currentBrushType.value == BrushType.eraser ? 1.0 : brushOpacity.value,
    );
  }

  void _updateCurvePoints(Offset controlPoint) {
    if (_curveStart == null || _curveEnd == null || currentStroke.value == null) return;
    
    List<Offset> bezierPoints = [];
    const int segments = 40;
    for (int i = 0; i <= segments; i++) {
      double t = i / segments;
      double u = 1 - t;
      double x = u * u * _curveStart!.dx + 2 * u * t * controlPoint.dx + t * t * _curveEnd!.dx;
      double y = u * u * _curveStart!.dy + 2 * u * t * controlPoint.dy + t * t * _curveEnd!.dy;
      bezierPoints.add(Offset(x, y));
    }
    
    currentStroke.value!.points.clear();
    currentStroke.value!.points.addAll(bezierPoints);
    currentStroke.refresh();
  }

  void updateStroke(Offset position) {
    if (currentBrushType.value == BrushType.pan) return;

    if (currentBrushType.value == BrushType.curve) {
      if (_curveState == CurveState.drawingLine && currentStroke.value != null) {
        _curveEnd = position;
        currentStroke.value!.points.clear();
        currentStroke.value!.points.add(_curveStart!);
        currentStroke.value!.points.add(_curveEnd!);
        currentStroke.refresh();
      } else if (_curveState == CurveState.bending) {
        _updateCurvePoints(position);
      }
      return;
    }
    if (currentStroke.value != null) {
      final points = currentStroke.value!.points;
      
      // If smoothness is enabled, filter out micro-jitters
      if (points.isNotEmpty && smoothness.value > 0) {
        final lastPoint = points.last;
        // Map the 0-10 smoothness slider to a 0-1.0 pixel distance filter
        // This ensures fine details aren't discarded when zoomed in
        final double distanceThreshold = smoothness.value / 10.0;
        if ((position - lastPoint).distance < distanceThreshold) {
          return;
        }
      }

      points.add(position);
      // Trigger a UI update by re-assigning the observable
      currentStroke.refresh();
    }
  }



  void endStroke() {
    if (currentBrushType.value == BrushType.pan) return;

    if (currentBrushType.value == BrushType.curve) {
      if (_curveState == CurveState.drawingLine) {
        // Finished drawing the straight line, now wait for bend tap
        return;
      } else if (_curveState == CurveState.bending) {
        // Finished bending, finalize the curve
        if (currentStroke.value != null) {
          strokes.add(currentStroke.value!);
        }
        currentStroke.value = null;
        _curveState = CurveState.idle;
      }
      return;
    }

    if (currentStroke.value != null) {
      strokes.add(currentStroke.value!);
      currentStroke.value = null;
      _undoHistory.clear(); // Clear redo history when a new stroke is added
    }
  }

  void undo() {
    if (strokes.isNotEmpty) {
      final lastStroke = strokes.removeLast();
      _undoHistory.add(lastStroke);
    }
  }

  void redo() {
    if (_undoHistory.isNotEmpty) {
      final restoredStroke = _undoHistory.removeLast();
      strokes.add(restoredStroke);
    }
  }

  void clearCanvas() {
    strokes.clear();
    _undoHistory.clear();
    currentStroke.value = null;
    tweakingStroke.value = null;
  }

  void setToolColor(Color color) {
    selectedColor.value = color;
    if (currentBrushType.value == BrushType.eraser) {
      currentBrushType.value = BrushType.pen;
    }
  }

  void confirmTweakedStroke() {
    if (tweakingStroke.value != null) {
      strokes.add(tweakingStroke.value!);
      tweakingStroke.value = null;
      _undoHistory.clear();
    }
  }

  void discardTweakedStroke() {
    tweakingStroke.value = null;
  }

  void setBrushType(BrushType type) {
    // If switching tools while drawing a curve, finalize the straight line
    if (currentBrushType.value == BrushType.curve && _curveState == CurveState.drawingLine && currentStroke.value != null) {
      strokes.add(currentStroke.value!);
      currentStroke.value = null;
    }
    // If switching away from tweak tool, confirm any active tweaked stroke
    if (currentBrushType.value == BrushType.tweak && type != BrushType.tweak) {
      confirmTweakedStroke();
    }
    _curveState = CurveState.idle;
    
    if (type == BrushType.eyedropper) {
      if (currentBrushType.value != BrushType.eyedropper) {
        _previousBrushType = currentBrushType.value;
      }
    }
    currentBrushType.value = type;
  }

  Future<void> saveToGallery() async {
    if (isSaving.value) return;

    try {
      isSaving.value = true;
      isExporting.value = true;

      // Ensure Gal has permission
      if (!await Gal.hasAccess()) {
        await Gal.requestAccess();
      }

      // Wait for UI to update with white background
      await Future.delayed(const Duration(milliseconds: 100));

      // Capture the canvas
      final boundary = canvasKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) throw Exception("Cannot find canvas boundary");

      // Render the boundary to an image
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      // Save to gallery
      await Gal.putImageBytes(pngBytes, name: 'sketchy_digital_${DateTime.now().millisecondsSinceEpoch}');

      Get.snackbar(
        'Success',
        'Sketch saved to gallery!',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save sketch: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    } finally {
      isExporting.value = false;
      isSaving.value = false;
    }
  }

  Future<void> saveProgress() async {
    try {
      isSaving.value = true;
      await SketchStorageService.saveProgress(strokes.toList(), backgroundImageBytes.value);
      Get.snackbar(
        'Progress Saved',
        'Your progress has been saved.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    } catch (e) {
      debugPrint('Failed to save progress: $e');
      Get.snackbar(
        'Error',
        'Failed to save progress.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> loadProgress() async {
    try {
      final (loadedStrokes, loadedBgImageBytes) = await SketchStorageService.loadProgress();
      if (loadedStrokes.isNotEmpty || loadedBgImageBytes != null) {
        clearCanvas();
        strokes.assignAll(loadedStrokes);
        backgroundImageBytes.value = loadedBgImageBytes;
        Get.snackbar(
          'Progress Loaded',
          'Your saved progress has been restored.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.blue.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'No Progress Found',
          'There is no saved progress to load.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.orange.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('Failed to load progress: $e');
    }
  }
}
