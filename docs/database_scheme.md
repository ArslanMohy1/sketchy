Technical Implementation Document

Project: Trace-to-Sketch AR Utility
Lead Developer / Product Owner:Arslan Jafer
Platform: iOS & Android (Flutter)
Architecture: 100% On-Device / Zero-Cloud

1. Architecture Paradigm
The application relies entirely on GetX for reactive state management, dependency injection, and
route management to ensure high performance and clean separation of UI and business logic.
2. Folder Structure (Feature-First GetX Pattern)

lib/
│
├── core/
│ ├── theme/ # Color palettes, text styles
│ ├── utils/ # Image processing isolates, edge detection math
│ └── constants/ # Asset paths, ad unit IDs
│
├── data/
│ ├── local/ # Hive database initialization and DAOs
│ └── services/ # AdMob service initialization
│
├── features/
│ ├── home/
│ │ ├── controllers/ home_controller.dart
│ │ ├── bindings/ home_binding.dart
│ │ └── views/ home_view.dart
│ │
│ ├── tracing/
│ │ ├── controllers/ tracing_controller.dart
│ │ ├── bindings/ tracing_binding.dart
│ │ └── views/ tracing_workspace_view.dart
│ │
│ ├── stencil/
│ │ ├── controllers/ stencil_controller.dart
│ │ └── views/ stencil_editor_view.dart

│ │
│ └── calligraphy/
│ ├── controllers/ calligraphy_controller.dart
│ └── views/ calligraphy_editor_view.dart
│
├── routes/ # GetX app_pages.dart and app_routes.dart
│
└── main.dart # App entry point, Hive and AdMob initialization

3. State Management Implementation (GetX)
3.1 Tracing Controller ( tracing_controller.dart )
Manages the camera lifecycle, the UI locks, and the opacity state reactively without calling
setState .
Observables ( Rx ):
RxBool isLocked = false.obs;
RxDouble imageOpacity = 0.5.obs;
RxBool isFlashlightOn = false.obs;
Rx<Uint8List?> processedImageBytes = Rx<Uint8List?>(null);
Methods:
toggleLock() : Inverts isLocked.value . The UI wraps the InteractiveViewer in
a widget that listens to this boolean to disable gestures.
setOpacity(double val) : Updates imageOpacity.value .

3.2 Stencil Controller ( stencil_controller.dart )
Handles the intensive image manipulation without freezing the UI.
Observables ( Rx ):
RxInt thresholdValue = 128.obs;
RxBool isProcessing = false.obs;
Methods:
onSliderChanged(int val) : Updates thresholdValue.value . Uses a custom
debounce function before triggering the re-render.
processImage() : Calls Dart's compute() function to run the binarization loop on a
background isolate.
•
◦
◦
◦
◦
•
◦

◦

•
◦
◦
•
◦

◦

4. Key Hardware Handling Rules
Camera Disposal: The CameraController must be explicitly disposed of in the GetX
onClose() method of the tracing_controller.dart to release hardware resources when
the user navigates away from the view.
Memory Management: Processed image arrays ( Uint8List ) can become massive. When a
user exits the Stencil Editor or Tracing View, set the reactive byte variables to null and allow

Dart's garbage collector to clear the memory footprint to prevent out-of-memory crashes on low-
RAM Android devices.