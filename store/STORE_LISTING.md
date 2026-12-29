# Sketchy — Play Store & App Store Listing Reference

Use these values when creating the store listings in Google Play Console and App Store Connect.

- **App Name:** Sketchy
- **Subtitle (App Store, 30 chars max):** AR Tracing & Tattoo Stencils
- **Short Description (Google Play, 80 chars max):** Trace photos with AR camera, make tattoo stencils, calligraphy & pencil sketches.
- **Category:**
  - Google Play: Art & Design
  - App Store: Graphics & Design (secondary: Utilities or Education)
- **Contact Email:** `support@rextech.pk`
- **Privacy Policy URL:** `https://atifjaveid.github.io/sketchy-legal/privacy-policy.html`
- **Terms URL:** `https://atifjaveid.github.io/sketchy-legal/terms.html`

## Full Description

Sketchy is a fast, offline art studio built for artists, tattoo designers, calligraphy lovers, and learners.

MODULES
• AR Tracing: Overlay any reference photo over your live camera feed with adjustable opacity, perspective tilt, zoom/pan, grid lines, blink mode, screen lock, and optional timelapse screen recording.
• Tattoo Stencil Generator: Convert photos into high-contrast black-and-white thermal stencils with an interactive threshold slider and A4/Letter PDF print export.
• Calligraphy Master: Type custom text in bundled calligraphy fonts, render traceable hollow outlines, send them straight to AR Tracing, or save them to your gallery.
• Pencil Sketch: Transform photos into graphite-style pencil sketches on device.
• Digital Sketch: Draw directly on your screen over any imported photo with pressure/stabilized strokes, color picker, eyedropper, curve/tweak tools, and local progress saving.

100% ON-DEVICE
No account, no sign-up, no cloud uploads, no ads, and no tracking. Your photos, stencils, and sketches stay on your phone.

---

## Google Play App Content Declarations

- **Ads:** No, the app does not contain ads.
- **App Access:** All functionality is available without special access or login.
- **Target Audience:** 13 and over (or 18+ / 13–15, 16–17, 18+; avoid under-13 unless intentionally targeting Families).
- **Content Rating (IARC):** General utility / Art & Design app (no violence, no UGC sharing, no purchases, no location sharing).
- **Data Safety:**
  - Does your app collect or share any user data? **No** (all image processing and progress storage stays on device).
  - Data deletion: Uninstalling or clearing app data removes all locally saved preferences and sketches.

## App Store Connect App Privacy & Review Notes

- **App Privacy:** Data Not Collected.
- **Export Compliance:** `ITSAppUsesNonExemptEncryption` is set to `false` in `ios/Runner/Info.plist`.
- **App Review Notes:**
  - No login or demo credentials are required.
  - Camera permission is used solely for the live background feed in AR Tracing.
  - Photo Library permissions are used solely to pick reference/profile images and save exported stencils, sketches, calligraphy, or timelapse recordings locally.
  - Please test AR Tracing camera feed and timelapse recording on a physical iOS device.
