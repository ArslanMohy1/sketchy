import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import '../../core/utils/image_processing.dart';
import '../../core/theme/app_theme.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:flutter_screen_recording/flutter_screen_recording.dart';
import 'package:gal/gal.dart';

enum TracingTool { none, opacity, perspective, camera, filters, simplify }

/// One entry in the AR tracing undo history — captures all user-adjustable state
class _TracingSnapshot {
  final Offset position;
  final double scale;
  final double rotation;
  final double opacity;
  final double pitch;
  final double yaw;

  const _TracingSnapshot({
    required this.position,
    required this.scale,
    required this.rotation,
    required this.opacity,
    required this.pitch,
    required this.yaw,
  });
}

class TracingController extends GetxController {
  TracingController({Widget? previewOverride}) {
    if (previewOverride != null) {
      this.previewOverride.value = previewOverride;
    }
  }

  static const int _maxHistory = 20;
  static const MethodChannel _permissionsChannel =
      MethodChannel('pk.rextech.sketchy/permissions');

  final Rxn<Widget> previewOverride = Rxn<Widget>();
  CameraController? cameraController;
  RxBool isCameraInitialized = false.obs;
  RxBool isLocked = false.obs;
  RxDouble opacity = 0.5.obs;
  RxBool isProcessing = false.obs;

  Rx<Uint8List?> rawImageBytes = Rx<Uint8List?>(null);
  Rx<Uint8List?> processedImageBytes = Rx<Uint8List?>(null);
  Rx<TracingFilter> currentFilter = TracingFilter.edgeNormal.obs;
  RxDouble edgeThreshold = 0.0.obs;

  // Blink Mode State
  RxBool isBlinkActive = false.obs;
  RxBool blinkVisible = true.obs;
  final Rx<TracingTool> activeTool = TracingTool.none.obs;
  Timer? _blinkTimer;

  final ImagePicker _picker = ImagePicker();
  RxBool isRecording = false.obs;
  RxBool isTogglingRecording = false.obs;

  RxDouble cameraZoom = 1.0.obs;
  double minCameraZoom = 1.0;
  double maxCameraZoom = 1.0;

  /// Starts or stops AR tracing timelapse screen recording.
  Future<void> toggleRecording() async {
    if (isTogglingRecording.value) return;
    isTogglingRecording.value = true;
    try {
      if (isRecording.value) {
        await _stopRecording();
      } else {
        await _startRecording();
      }
    } finally {
      isTogglingRecording.value = false;
    }
  }

  /// Stops active recording (if any) before closing the AR tracing screen.
  Future<void> handleBack() async {
    if (isRecording.value && !isTogglingRecording.value) {
      isTogglingRecording.value = true;
      try {
        await _stopRecording();
      } finally {
        isTogglingRecording.value = false;
      }
    }
    Get.back();
  }

  Future<void> _requestAndroidNotificationPermissionIfNeeded() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _permissionsChannel.invokeMethod<bool>(
        'requestNotificationPermission',
      );
    } on MissingPluginException {
      // Ignored in tests or platforms without the channel handler.
    } catch (_) {
      // Notification denial does not prevent MediaProjection startup.
    }
  }

  Future<void> _startRecording() async {
    try {
      final fileName =
          "sketchy_timelapse_${DateTime.now().millisecondsSinceEpoch}";

      // Ensure Android 13+ foreground service notification can be displayed visibly.
      await _requestAndroidNotificationPermissionIfNeeded();

      // Request storage access upfront so timelapse export to Gallery succeeds.
      final hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) {
        await Gal.requestAccess(toAlbum: true);
      }

      final started = await FlutterScreenRecording.startRecordScreen(
        fileName,
        titleNotification: "Sketchy Recording",
        messageNotification: "Recording your sketch...",
      );

      if (started) {
        isRecording.value = true;
      } else {
        Get.snackbar(
          "Recording Not Started",
          "Screen recording permission was declined or is unavailable.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.black87,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Recording Error",
        "Could not start screen recording: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black87,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _stopRecording() async {
    if (!isRecording.value) return;
    try {
      final path = await FlutterScreenRecording.stopRecordScreen;
      isRecording.value = false;

      if (path.isNotEmpty) {
        await Gal.putVideo(path);
        Get.snackbar(
          "Success",
          "Timelapse saved to Gallery!",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.black87,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      isRecording.value = false;
      Get.snackbar(
        "Error",
        "Failed to save timelapse video: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black87,
        colorText: Colors.white,
      );
    }
  }

  // ── Undo history ──────────────────────────────────────────────────────────
  final List<_TracingSnapshot> _history = [];
  final RxBool canUndo = false.obs;

  void _pushSnapshot() {
    _history.add(_TracingSnapshot(
      position: position.value,
      scale: scale.value,
      rotation: rotation.value,
      opacity: opacity.value,
      pitch: pitch.value,
      yaw: yaw.value,
    ));
    if (_history.length > _maxHistory) _history.removeAt(0);
    canUndo.value = true;
  }

  void undo() {
    if (_history.isEmpty) {
      Get.snackbar(
        'Undo',
        'Nothing to undo',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black54,
        colorText: Colors.white70,
        duration: const Duration(seconds: 2),
      );
      return;
    }
    final snap = _history.removeLast();
    position.value = snap.position;
    scale.value = snap.scale;
    rotation.value = snap.rotation;
    opacity.value = snap.opacity;
    pitch.value = snap.pitch;
    yaw.value = snap.yaw;
    canUndo.value = _history.isNotEmpty;
  }

  @override
  void onInit() {
    super.onInit();
    if (previewOverride.value == null) {
      _initCamera();
    }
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
      
      try {
        minCameraZoom = await cameraController!.getMinZoomLevel();
        maxCameraZoom = await cameraController!.getMaxZoomLevel();
      } catch (_) {
        minCameraZoom = 1.0;
        maxCameraZoom = 1.0;
      }
      // Auto-fix perspective distortion by zooming in by default (e.g. 1.5x)
      double optimalZoom = 1.5;
      if (optimalZoom < minCameraZoom) optimalZoom = minCameraZoom;
      if (optimalZoom > maxCameraZoom) optimalZoom = maxCameraZoom;
      
      cameraZoom.value = optimalZoom;
      try {
        await cameraController!.setZoomLevel(optimalZoom);
      } catch (_) {}
      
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

    final rawBytes = await croppedFile.readAsBytes();
    await _processImageBytes(rawBytes);
  }

  Future<void> _processImageBytes(Uint8List bytes) async {
    isProcessing.value = true;
    try {
      try {
        final palette = await PaletteGenerator.fromImageProvider(MemoryImage(bytes));
        dominantColors.value = palette.colors.take(5).toList();
      } catch (_) {}

      rawImageBytes.value = bytes;
      final processedBytes = await ImageProcessingUtils.processForTracing(
        bytes,
        filter: currentFilter.value,
        edgeThreshold: edgeThreshold.value,
      );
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
  
  Future<void> setFilter(TracingFilter filter) async {
    if (rawImageBytes.value != null && currentFilter.value != filter) {
      currentFilter.value = filter;
      await _processImageBytes(rawImageBytes.value!);
    }
  }

  Future<void> setEdgeThreshold(double threshold) async {
    if (rawImageBytes.value != null && edgeThreshold.value != threshold) {
      edgeThreshold.value = threshold;
      await _processImageBytes(rawImageBytes.value!);
    }
  }

  void toggleBlink() {
    isBlinkActive.value = !isBlinkActive.value;
    if (isBlinkActive.value) {
      _blinkTimer = Timer.periodic(const Duration(milliseconds: 700), (_) {
        blinkVisible.toggle();
      });
    } else {
      _blinkTimer?.cancel();
      blinkVisible.value = true;
    }
  }


  void updatePitch(double value) {
    _pushSnapshot();
    pitch.value = value;
  }

  void updateYaw(double value) {
    _pushSnapshot();
    yaw.value = value;
  }

  // Gesture Transform State
  Rx<Offset> position = Offset.zero.obs;
  RxDouble scale = 1.0.obs;
  RxDouble rotation = 0.0.obs;

  double _baseScale = 1.0;
  double _baseRotation = 0.0;

  /// Called when a gesture starts — snapshot is taken here so undo restores the
  /// state from BEFORE the gesture began.
  void onScaleStart() {
    _pushSnapshot();
    _baseScale = scale.value;
    _baseRotation = rotation.value;
  }

  void onScaleUpdate(ScaleUpdateDetails details) {
    if (isLocked.value) return;
    position.value += details.focalPointDelta;
    scale.value = _baseScale * details.scale;
    rotation.value = _baseRotation + details.rotation;
  }

  Future<void> toggleLock() async {
    isLocked.value = !isLocked.value;
    if (cameraController != null && cameraController!.value.isInitialized) {
      try {
        if (isLocked.value) {
          await cameraController!.setFocusMode(FocusMode.locked);
        } else {
          await cameraController!.setFocusMode(FocusMode.auto);
        }
      } catch (e) {
        // Some devices might not support focus locking, just catch and ignore.
      }
    }
  }

  void setOpacity(double value) {
    _pushSnapshot();
    opacity.value = value;
  }

  void setCameraZoom(double value) {
    if (cameraController != null && cameraController!.value.isInitialized) {
      cameraZoom.value = value;
      cameraController!.setZoomLevel(value);
    }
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
    _blinkTimer?.cancel();
    if (isRecording.value) {
      isRecording.value = false;
      unawaited(FlutterScreenRecording.stopRecordScreen.catchError((_) => ''));
    }
    cameraController?.dispose();
    processedImageBytes.value = null; // Free up memory
    super.onClose();
  }
}
