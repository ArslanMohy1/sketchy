Application Flow Document

Project: Trace-to-Sketch AR Utility
Lead Developer / Product Owner:Arslan Jafer
Platform: iOS & Android (Flutter)
Architecture: 100% On-Device / Zero-Cloud

1. Overview
This outlines the step-by-step journey the user takes through the application's distinct functional
pathways.
2. Tracing Flow (Module A)
User selects "AR Tracing" from the Home Dashboard.
OS native image picker opens. User selects a photo from the device gallery.
Loading State: App routes to an intermediate screen showing a spinner while a background
isolate runs the Canny/Sobel edge detection algorithm.
App requests Camera Permission (if it is the first time launching the module).
Workspace opens: Live camera feed initializes in the background. Processed image overlays on
top.
User pinches/drags the image to align it perfectly with their physical paper.
User taps the Lock Button. Pan/zoom gestures are disabled to prevent accidental shifts.
User traces the outline. When finished, user taps "Back" to return to Home.
3. Tattoo Stencil Flow (Module B)
User selects "Tattoo Stencils" from the Home Dashboard.
OS native image picker opens. User selects a photo.
Editor opens: Image is instantly converted to grayscale and a default threshold (e.g., 128) is
applied.
User drags the "Detail Slider" left or right. The preview image updates reactively (debounced by
300ms to prevent UI freezing).
User taps "Export".
Monetization Gate: A bottom sheet presents two options:
"Download (Watermarked)"
"Watch Ad to Remove Watermark" (Triggers Google AdMob Rewarded Video).
1.
2.
3.
4.
5.
6.
7.
8.

1.
2.
3.
4.

5.
6.
◦
◦

Post-selection, the image is passed to the gal package and saved directly to the OS camera
roll.

4. Calligraphy Flow (Module C)
User selects "Calligraphy Generator" from the Home Dashboard.
User types text (max 500 characters) into the active field.
User taps a font chip.
If premium: Ad trigger executes before applying the font.
The canvas natively renders the hollow text outline using Flutter's custom painter.
User selects destination:
Tap "Trace": Routes directly to Step 5 of the Tracing Flow.
Tap "Export": Routes directly to Step 6 of the Tattoo Stencil Flow.