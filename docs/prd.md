


# Product Requirements Document (PRD)

**Product Name:** Trace-to-Sketch (Working Title)
**Document Version:** 1.1
**Product Owner / Lead Developer:** Arslan Jafer
**Target Platforms:** iOS & Android
**Tech Stack:** Flutter / Dart (GetX recommended for reactive state)

---

## 1. Product Overview

### 1.1 Vision

To provide a fast, offline-capable, and completely free-to-use utility application that empowers artists, hobbyists, and tattoo professionals to create, generate, and trace complex line art using only their smartphone hardware.

### 1.2 Target Audience

* **Hobbyist Artists & Students:** Looking to practice drawing proportions by tracing real-world photos.
* **Tattoo Artists & Enthusiasts:** Needing rapid, high-contrast thermal stencil generation without expensive desktop software.
* **Calligraphy Enthusiasts:** Wanting to trace complex typography for physical journals, cards, or artwork.

### 1.3 Value Proposition

A zero-subscription, zero-cloud utility that processes images instantly on-device. It replaces multiple premium tracing, typography, and stencil-maker apps with one lightweight, privacy-first tool.

---

## 2. Technical Architecture & Constraints

* **Infrastructure:** 100% Client-Side / On-Device. **Zero cloud backend or API dependencies.**
* **Image Processing:** Executed locally via Dart CPU/GPU manipulation (e.g., the `image` package).
* **Camera Integration:** Direct OS camera feed using the Flutter `camera` package (No heavy AR SDKs like ARCore/ARKit).
* **Storage:** Local device storage only (using `path_provider` and gallery saver plugins).
* **Offline Capability:** The app must retain 100% core functionality without an internet connection (excluding ad networks).

---

## 3. Core Modules & Feature Requirements

### Module A: The Tracing Engine (Edge Detection)

* **Objective:** Convert gallery photos into thin-line sketches and overlay them on the live camera.
* **Processing Pipeline:** Grayscale Conversion → Gaussian Blur (Noise Reduction) → Sobel/Canny Edge Detection → Color Inversion (White background, black lines).
* **UI/UX Requirements:**
* **Z-Stack Layout:** Live camera feed at the bottom, transparent image overlay on top.
* **Viewport Controls:** `InteractiveViewer` for pinch-to-zoom and drag-to-pan of the reference image.
* **Screen Lock (Crucial):** A toggle that disables the `InteractiveViewer` gestures, freezing the stencil perfectly in place while the user draws.
* **Opacity Slider:** Real-time adjustment of the reference image transparency.
* **Hardware Toggle:** Button to activate the device flashlight.



### Module B: The Tattoo Stencil Generator

* **Objective:** Convert photos into solid, high-contrast binarized stencils for thermal printing.
* **Processing Pipeline:** Grayscale Conversion → Contrast Boost → Hard Thresholding (Pixels forced to #000000 or #FFFFFF).
* **UI/UX Requirements:**
* **Detail/Threshold Slider:** Allows the user to adjust the binarization cutoff value (e.g., 0 to 255) in real-time to control the darkness/thickness of the stencil shading.
* **Export Flow:** No camera view required. Pure "Upload → Edit → Download" pipeline.
* **PDF Wrapper (Optional but ideal):** Wrap the final image in a standard A4/Letter size PDF using the `pdf` package for accurate physical printing.



### Module C: Calligraphy Generator

* **Objective:** Allow users to type text and generate traceable hollow outlines.
* **Processing Pipeline:** Input Text → Native Canvas Render (`CustomPainter` with `PaintingStyle.stroke`) → Export to PNG bytes.
* **UI/UX Requirements:**
* **Character Limit:** Maximum 500 characters.
* **Typography:** Bundled, open-source (`.ttf`/`.otf`) fonts.
* **Routing:** Once generated, the user can either route the text image to the Tracing Engine (Module A) or the Print Export (Module B).



---

## 4. Monetization Strategy

The app utilizes a frictionless Freemium model, avoiding hard paywalls to maximize the user base and retention.

* **Rewarded Video Ads:** * *Premium Fonts:* Basic fonts are free; highly intricate calligraphy fonts require watching a short ad to unlock for the session.
* *Watermark Removal:* Free exports include a small "Created by [App Name]" watermark. Users can watch an ad to download a clean, unwatermarked high-resolution file.


* **Banner Ads (Optional):** Placed unobtrusively at the bottom of the main menu or settings screens (never on the active drawing canvas).

---

## 5. Growth & Marketing Loop

* **Time-Lapse Recording:** Include a feature to record the user's screen during the tracing process.
* **Viral Mechanism:** The app automatically speeds up the recording and appends a subtle watermark. When users share their drawing process on platforms like TikTok or Instagram Reels, it acts as zero-cost, organic user acquisition.

---

## 6. Project Phasing (MVP Rollout)

**Phase 1: The Core**

* Setup Flutter project, GetX controllers, and basic UI navigation.
* Implement Module A (Camera overlay, opacity, Z-stack, and screen lock).
* Implement basic edge-detection processing.

**Phase 2: The Utilities**

* Implement Module B (Tattoo thresholding pipeline and detail slider).
* Implement Module C (Text-to-canvas stroke rendering).

**Phase 3: Polish & Launch**

* Integrate Google Mobile Ads SDK for rewarded videos.
* Implement local gallery saving and PDF exporting.
* Final QA, App Store / Play Store asset generation, and submission.