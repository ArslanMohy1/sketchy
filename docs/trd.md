

---

# Technical Requirements Document (TRD)

**Product Name:** Trace-to-Sketch (Working Title)
**Document Version:** 1.0
**Target Platforms:** iOS & Android
**Primary Framework:** Flutter
**Language:** Dart

---

## 1. System Architecture

The application operates on a **100% Client-Side Architecture**. There are no external database connections, no cloud storage integrations, and no third-party REST APIs.

* **Execution:** All image processing algorithms (edge detection, thresholding) and canvas rendering will be executed using the device’s local CPU/GPU.
* **Concurrency:** Heavy image manipulation tasks MUST be offloaded to background threads using Dart's `compute()` function or `Isolates` to prevent dropping frames or freezing the main UI thread.
* **State Management:** **GetX** will be used for reactive state management, dependency injection, and route management to ensure high performance and clean separation of UI and business logic.

---

## 2. Technology Stack & Dependencies

The following core open-source packages will be utilized in the `pubspec.yaml`:

| Functional Area | Primary Package / Technology | Purpose |
| --- | --- | --- |
| **Camera View** | `camera` | To render the live base layer for the tracing module. |
| **Image Processing** | `image` | For pure Dart manipulation (grayscale, edge detection, thresholding). |
| **State Management** | `get` | For managing app state (opacity, lock status, slider values). |
| **Local Storage** | `path_provider` | To locate temporary and application document directories. |
| **Asset Export** | `gal` or `image_gallery_saver` | To save generated JPG/PNG files directly to the OS camera roll. |
| **PDF Generation** | `pdf` | To wrap tattoo stencils into printable A4/Letter size documents. |
| **Monetization** | `google_mobile_ads` | For initializing and rendering Rewarded Video Ads. |

---

## 3. Module Specifications & Implementation

### 3.1 Tracing Engine (Module A)

* **View Hierarchy:** A `Stack` widget forms the core.
1. **Base:** `CameraPreview` controller initialized with low/medium resolution (high res is unnecessary for tracing and drains battery).
2. **Middle:** `InteractiveViewer` containing the processed `Image.memory` (the stencil).
3. **Top:** UI overlay (Sliders, Buttons).


* **The Lock Mechanism:** When the user toggles the lock state via GetX controller, the `InteractiveViewer` is wrapped in an `IgnorePointer` widget, or its `panEnabled` and `scaleEnabled` properties are reactively set to `false`.
* **Processing:** The Canny/Sobel edge detection must be executed via `compute()`.

### 3.2 Tattoo Stencil Generator (Module B)

* **Pipeline:** User selects an image via `image_picker`. The `image` package decodes the file.
* **Binarization Algorithm:**
```dart
// Conceptual logic executed in an Isolate
for (var pixel in image) {
    num luminance = getLuminance(pixel);
    if (luminance < userThreshold.value) {
        setPixel(black);
    } else {
        setPixel(white);
    }
}

```


* **Performance:** The `userThreshold` is controlled by a slider in the UI. To prevent UI lag, implement a **debounce** (e.g., 300ms) on the slider's `onChange` event before triggering the isolate to re-render the preview image.

### 3.3 Calligraphy Rendering (Module C)

* **Rendering Engine:** Utilizes Flutter's low-level `dart:ui` library.
* **Implementation:**
1. Initialize a `ui.PictureRecorder` and a `Canvas`.
2. Configure a `TextPainter` using a bundled asset font (e.g., `fontFamily: 'GreatVibes'`).
3. Set the `Paint` object to `style: PaintingStyle.stroke` and `strokeWidth: 1.5`.
4. Call `textPainter.paint(canvas, Offset.zero)`.
5. End recording and convert to image: `picture.toImage()`, then extract PNG bytes to pass to the Tracing Engine or Export pipeline.



---

## 4. Permissions & OS Requirements

To comply with App Store and Google Play guidelines (and prevent automated rejections), strictly request only the necessary permissions. Background location or network tracking permissions are **not** required and should be explicitly excluded.

### iOS (`Info.plist`)

* `NSCameraUsageDescription`: Required for the live AR tracing view.
* `NSPhotoLibraryUsageDescription`: Required to upload reference photos and save generated stencils.
* **Deployment Target:** Minimum iOS 14.0 (Recommended to avoid `camera` package compatibility issues). Ensure the Xcode build settings and Provisioning Profiles are aligned to this target SDK to prevent signing certificate errors during archiving.

### Android (`AndroidManifest.xml`)

* `<uses-permission android:name="android.permission.CAMERA" />`
* `<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />` (For API < 33)
* `<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />` (For API >= 33)
* `<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />` (For saving to gallery on API < 29. API 29+ uses Scoped Storage).
* `<uses-permission android:name="android.permission.INTERNET" />` (Required strictly for loading Google AdMob requests).

---

## 5. Security & Privacy

* **Data Locality:** All user photos, generated stencils, and typed text remain on the local file system.
* **Data Retention:** Processed image bytes (`Uint8List`) held in memory during the tracing session must be explicitly cleared/disposed of when the GetX controller is destroyed (`onClose()`) to prevent memory leaks, especially on lower-end Android devices.