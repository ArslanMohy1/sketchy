import re

with open('lib/features/tracing/tracing_workspace_view.dart', 'r') as f:
    content = f.read()

# Find the start of the Align block for Layer 6
start_marker = "          // ── Layer 6: Bottom control panel + lock FAB ──────────"
if start_marker not in content:
    print("Could not find Layer 6")
    exit(1)

# The FAB row is part of this chunk. Let's find:
#                   // ── FAB row: Undo + Lock ───────────────────────────
fab_marker = "                  // ── FAB row: Undo + Lock ───────────────────────────"

chunk1 = content.split(start_marker)[0]
rest = content.split(start_marker)[1]

# We need to extract the sliders code which starts around line 352 // Camera Zoom row
# and ends around line 720 (after Action row)
zoom_marker = "                                  // Camera Zoom row"
action_row_end_marker = "                                      ),"

sliders_chunk = rest.split(zoom_marker)[1].split("                                    ],")[0]
# Add the action row closing back
sliders_chunk = "                                  // Camera Zoom row" + sliders_chunk + "                                    ],\n                                  ),"

fab_chunk = fab_marker + rest.split(fab_marker)[1].split("              ),\n            );\n          }),")[0] + "              ),\n            );\n          }),"

after_fab = rest.split(fab_chunk)[1]

# Let's clean up the fab_chunk so it uses Align properly, because it was in a Column before.
new_layer6 = """          // ── Layer 6: Side menu & Toggle ──────────
          Obx(() {
            if (controller.processedImageBytes.value == null) {
              return const SizedBox.shrink();
            }
            final isLocked = controller.isLocked.value;
            final isMenuOpen = controller.isSideMenuOpen.value;

            return Positioned(
              top: 100,
              right: 16,
              bottom: 120,
              child: AnimatedOpacity(
                opacity: isLocked ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 300),
                child: IgnorePointer(
                  ignoring: isLocked,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Toggle Button
                      GestureDetector(
                        onTap: () => controller.isSideMenuOpen.toggle(),
                        child: Container(
                          width: 48,
                          height: 48,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(150),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white.withAlpha(25)),
                          ),
                          child: Icon(
                            isMenuOpen ? Icons.close : Icons.tune_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      
                      // Side Panel
                      const _SideMenu(),
                    ],
                  ),
                ),
              ),
            );
          }),

          // ── Layer 7: Bottom FAB row (Undo + Lock) ──────────
          Obx(() {
            if (controller.processedImageBytes.value == null) {
              return const SizedBox.shrink();
            }
            return Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: 24 + MediaQuery.of(context).viewPadding.bottom,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: ["""

# Extracted the children of the FAB row
fab_children = fab_chunk.split("                      children: [")[1]

# Fix closing brackets
new_layer7 = new_layer6 + fab_children

side_menu_class = """

class _SideMenu extends GetView<TracingController> {
  const _SideMenu();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final theme = ThemeService.to.currentTheme.value;
      if (!controller.isSideMenuOpen.value) {
        return const SizedBox.shrink();
      }
      return Container(
        width: 280,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(15),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
""" + sliders_chunk + """
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
"""

final_content = chunk1 + new_layer7 + after_fab + side_menu_class
with open('lib/features/tracing/tracing_workspace_view.dart', 'w') as f:
    f.write(final_content)

print("Rewrite successful")
