import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'core/theme/theme_service.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Fonts ship in assets/google_fonts, so never download them at runtime.
  GoogleFonts.config.allowRuntimeFetching = false;
  _registerFontLicenses();
  await Get.putAsync(() => ThemeService().init());
  runApp(const SketchyApp());
}

/// Font family name -> suffix of its bundled OFL license file.
const Map<String, String> _bundledFontLicenses = {
  'Inter': 'inter',
  'Space Grotesk': 'spacegrotesk',
  'Roboto': 'roboto',
  'Dancing Script': 'dancingscript',
  'Great Vibes': 'greatvibes',
  'Pacifico': 'pacifico',
  'Caveat': 'caveat',
};

void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final entry in _bundledFontLicenses.entries) {
      final license = await rootBundle
          .loadString('assets/google_fonts/OFL-${entry.value}.txt');
      yield LicenseEntryWithLineBreaks([entry.key], license);
    }
  });
}

class SketchyApp extends StatelessWidget {
  const SketchyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Sketchy',
      theme: AppTheme.baseTheme,
      initialRoute: Routes.SPLASH,
      getPages: AppPages.pages,
    );
  }
}
