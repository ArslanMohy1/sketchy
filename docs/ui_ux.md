UI/UX Design Document

Project: Trace-to-Sketch AR Utility
Lead Developer / Product Owner: Malik Ehsan Awan
Platform: iOS & Android (Flutter)
Architecture: 100% On-Device / Zero-Cloud

1. Design Philosophy
The design language focuses on maximizing the canvas area. Since the app is a utility for artists and
creators, the UI must be minimal, unobtrusive, and dark-themed by default to reduce eye strain when
looking at bright screens in varied lighting conditions.
2. Color Palette & Typography
Background: Deep Charcoal ( #121212 )
Surface/Cards: Dark Gray ( #1E1E1E )
Primary Accent: Neon Cyan ( #00E5FF ) - Used sparingly for active sliders, toggles, and the
"Download" call-to-action.
Text/Icons: Pure White ( #FFFFFF ) and Light Gray ( #B3B3B3 ).
Typography: Inter or Roboto (Clean, sans-serif, highly legible).
3. Core Screens & Layouts
3.1 Home Dashboard
Layout: A simple grid or list presenting three large, distinct entry cards: "AR Tracing", "Tattoo
Stencils", and "Calligraphy Generator".
UX: A bottom app bar houses a minimal settings icon and a gallery icon to view past generated
stencils.
3.2 The AR Tracing Workspace (Module A)
Layout: Full-screen immersive view. No app bars.
Floating UI (Bottom):
Opacity Slider (Controls visibility of the overlaid stencil).
Flashlight Toggle Button.
•
•
•

•
•

•

•

•
•
◦
◦

Lock Button (Crucial): A large floating action button (FAB) that turns red when activated,
indicating the canvas is frozen.
Floating UI (Top): A simple "Back" chevron and a "Change Image" icon.
3.3 Stencil Editor (Module B)
Layout: Top 70% of the screen displays the live-updating binarized image preview.
Bottom Sheet Controls:
Detail Slider: Adjusts the threshold value (0-255).
Contrast Toggle: A simple switch to boost the base contrast of the image.
Export Button: A wide, solid Primary Accent button spanning the bottom edge.

3.4 Calligraphy Editor (Module C)
Layout: A central text input field that auto-expands.
Font Picker: A horizontally scrolling ribbon below the text input displaying preview chips of the
available fonts. Premium fonts display a small lock icon.
Routing Buttons: Two prominent buttons below the font picker: "Trace on Camera" or "Export
as Stencil".