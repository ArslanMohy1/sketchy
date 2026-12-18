import 'package:get/get.dart';

import '../features/splash/splash_binding.dart';
import '../features/splash/splash_view.dart';
import '../features/main/main_wrapper_binding.dart';
import '../features/main/main_wrapper_view.dart';
import '../features/settings/settings_binding.dart';
import '../features/settings/settings_view.dart';
import '../features/home/home_binding.dart';
import '../features/home/home_view.dart';
import '../features/tracing/tracing_binding.dart';
import '../features/tracing/tracing_workspace_view.dart';
import '../features/stencil/stencil_binding.dart';
import '../features/stencil/stencil_editor_view.dart';
import '../features/calligraphy/calligraphy_binding.dart';
import '../features/calligraphy/calligraphy_editor_view.dart';
import '../features/sketch/sketch_binding.dart';
import '../features/sketch/sketch_view.dart';
import '../features/digital_sketch/digital_sketch_binding.dart';
import '../features/digital_sketch/digital_sketch_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: Routes.SPLASH,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Routes.MAIN,
      page: () => const MainWrapperView(),
      binding: MainWrapperBinding(),
    ),
    GetPage(
      name: Routes.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Routes.SETTINGS,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: Routes.TRACING,
      page: () => const TracingWorkspaceView(),
      binding: TracingBinding(),
    ),
    GetPage(
      name: Routes.STENCIL,
      page: () => const StencilEditorView(),
      binding: StencilBinding(),
    ),
    GetPage(
      name: Routes.CALLIGRAPHY,
      page: () => const CalligraphyEditorView(),
      binding: CalligraphyBinding(),
    ),
    GetPage(
      name: Routes.SKETCH,
      page: () => const SketchView(),
      binding: SketchBinding(),
    ),
    GetPage(
      name: Routes.DIGITAL_SKETCH,
      page: () => const DigitalSketchView(),
      binding: DigitalSketchBinding(),
    ),
  ];
}
