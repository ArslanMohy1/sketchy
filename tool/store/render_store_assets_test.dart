// Renders App Store & Play Store icons and real App Store mockup screenshots
// for iPhone (1206x2622) and 13" iPad (2064x2752) using Sketchy's actual views.
//
//   flutter test tool/store/render_store_assets_test.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sketchy/core/theme/app_theme.dart';
import 'package:sketchy/core/theme/theme_service.dart';
import 'package:sketchy/core/utils/image_processing.dart';
import 'package:sketchy/features/calligraphy/calligraphy_controller.dart';
import 'package:sketchy/features/calligraphy/calligraphy_editor_view.dart';
import 'package:sketchy/features/digital_sketch/digital_sketch_controller.dart';
import 'package:sketchy/features/digital_sketch/digital_sketch_view.dart';
import 'package:sketchy/features/digital_sketch/stroke_model.dart';
import 'package:sketchy/features/home/home_controller.dart';
import 'package:sketchy/features/main/main_wrapper_controller.dart';
import 'package:sketchy/features/main/main_wrapper_view.dart';
import 'package:sketchy/features/settings/settings_controller.dart';
import 'package:sketchy/features/sketch/sketch_controller.dart';
import 'package:sketchy/features/sketch/sketch_view.dart';
import 'package:sketchy/features/stencil/stencil_controller.dart';
import 'package:sketchy/features/stencil/stencil_editor_view.dart';
import 'package:sketchy/features/tracing/tracing_controller.dart';
import 'package:sketchy/features/tracing/tracing_workspace_view.dart';

// ── Output Dimensions (App Store Connect exact sizes) ─────────────────────────
const int _iphoneW = 1206;
const int _iphoneH = 2622;
const double _iphoneDpr = 3.0;
const Size _iphoneScreenLogical = Size(402, 874);

const int _ipadW = 2064;
const int _ipadH = 2752;
const double _ipadDpr = 2.0;
const Size _ipadScreenLogical = Size(1032, 1376);

const int _androidW = 1080;
const int _androidH = 1920;
const double _androidDpr = 3.0;
const Size _androidScreenLogical = Size(360, 780);

enum _MockupDevice { iphone, ipad, android }

final GlobalKey _shotKey = GlobalKey();

// ── Font Loading ──────────────────────────────────────────────────────────────

Future<void> _loadFonts() async {
  // Load MaterialIcons from Flutter engine artifacts so all Material icons draw.
  var d = File(Platform.resolvedExecutable).parent;
  while (!Directory('${d.path}/material_fonts').existsSync()) {
    d = d.parent;
  }
  final matDir = '${d.path}/material_fonts';
  final icons = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(
        File('$matDir/materialicons-regular.otf').readAsBytesSync())));
  await icons.load();

  // Load bundled Space Grotesk & Inter into explicit families for mockup frames
  // and fallback text.
  final spaceGrotesk = FontLoader('MockupSpaceGrotesk');
  for (final file in [
    'assets/google_fonts/SpaceGrotesk-Regular.ttf',
    'assets/google_fonts/SpaceGrotesk-Medium.ttf',
    'assets/google_fonts/SpaceGrotesk-SemiBold.ttf',
    'assets/google_fonts/SpaceGrotesk-Bold.ttf',
  ]) {
    spaceGrotesk.addFont(
        Future.value(ByteData.sublistView(File(file).readAsBytesSync())));
  }
  await spaceGrotesk.load();

  final inter = FontLoader('MockupInter');
  for (final file in [
    'assets/google_fonts/Inter-Regular.ttf',
    'assets/google_fonts/Inter-Medium.ttf',
    'assets/google_fonts/Inter-SemiBold.ttf',
    'assets/google_fonts/Inter-Bold.ttf',
    'assets/google_fonts/Inter-ExtraBold.ttf',
  ]) {
    inter.addFont(
        Future.value(ByteData.sublistView(File(file).readAsBytesSync())));
  }
  await inter.load();

  final fallback = FontLoader('FlutterTest');
  for (final file in [
    'assets/google_fonts/Inter-Regular.ttf',
    'assets/google_fonts/Inter-Bold.ttf',
  ]) {
    fallback.addFont(
        Future.value(ByteData.sublistView(File(file).readAsBytesSync())));
  }
  await fallback.load();

  GoogleFonts.config.allowRuntimeFetching = false;
}

// ── Icon Export (24-bit RGB PNG, zero alpha) ──────────────────────────────────

Future<void> _exportIcons() async {
  final raw = File('assets/images/logo.png').readAsBytesSync();
  final decoded = img.decodeImage(raw);
  if (decoded == null) {
    throw StateError('Failed to decode assets/images/logo.png');
  }
  final rgb1024 = img
      .copyResize(
        decoded,
        width: 1024,
        height: 1024,
        interpolation: img.Interpolation.cubic,
      )
      .convert(numChannels: 3);
  final rgb512 = img
      .copyResize(
        decoded,
        width: 512,
        height: 512,
        interpolation: img.Interpolation.cubic,
      )
      .convert(numChannels: 3);

  File('store/icons/app_icon_1024.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(img.encodePng(rgb1024));
  File('store/icons/play_store_icon_512.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(img.encodePng(rgb512));
}

Future<void> _writeRgbPng(ui.Image image, int w, int h, String outPath) async {
  final rgbaData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final rgbaBytes = Uint8List.fromList(rgbaData!.buffer.asUint8List(
    rgbaData.offsetInBytes,
    rgbaData.lengthInBytes,
  ));
  final rgbImage = img.Image.fromBytes(
    width: w,
    height: h,
    bytes: rgbaBytes.buffer,
    numChannels: 4,
    order: img.ChannelOrder.rgba,
  ).convert(numChannels: 3);

  File(outPath)
    ..createSync(recursive: true)
    ..writeAsBytesSync(img.encodePng(rgbImage));
}

Future<void> _exportFeatureGraphic() async {
  const int outW = 1024;
  const int outH = 500;
  final rawIcon = File('assets/images/logo.png').readAsBytesSync();
  final codec = await ui.instantiateImageCodec(
    rawIcon,
    targetWidth: 512,
    targetHeight: 512,
  );
  final iconImg = (await codec.getNextFrame()).image;

  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  const w = 1024.0;
  const h = 500.0;

  // Dark studio background + cyan/magenta radial glows
  c.drawRect(
    const Rect.fromLTWH(0, 0, w, h),
    Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        const Offset(w, h),
        const [Color(0xFF000000), Color(0xFF0D1017), Color(0xFF131313)],
        const [0.0, 0.52, 1.0],
      ),
  );
  c.drawCircle(
    const Offset(230, 250),
    360,
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(230, 250),
        360,
        const [Color(0x4200F2FF), Color(0x0000F2FF)],
      ),
  );
  c.drawCircle(
    const Offset(870, 390),
    340,
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(870, 390),
        340,
        const [Color(0x36FE00FE), Color(0x00FE00FE)],
      ),
  );
  final dotPaint = Paint()..color = const Color(0x16FFFFFF);
  for (double x = 32; x < w; x += 48) {
    for (double y = 26; y < h; y += 48) {
      c.drawCircle(Offset(x, y), 1.3, dotPaint);
    }
  }

  // App icon card on left
  const iconRect = Rect.fromLTWH(96, 110, 280, 280);
  final iconRRect = RRect.fromRectAndRadius(iconRect, const Radius.circular(62));
  c.drawRRect(
    iconRRect,
    Paint()
      ..color = const Color(0x5000F2FF)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28),
  );
  c.save();
  c.clipRRect(iconRRect);
  c.drawImageRect(
    iconImg,
    Rect.fromLTWH(0, 0, iconImg.width.toDouble(), iconImg.height.toDouble()),
    iconRect,
    Paint()..filterQuality = FilterQuality.high,
  );
  c.restore();
  c.drawRRect(
    iconRRect,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = const Color(0x5500F2FF),
  );

  // Left-aligned typography block on right
  ui.Paragraph leftPara(
    String text, {
    required String family,
    required double size,
    required Color color,
    required FontWeight weight,
    required double maxW,
    double height = 1.15,
    double letterSpacing = 0.0,
    List<Shadow>? shadows,
  }) {
    final pb = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textAlign: TextAlign.left,
        fontFamily: family,
        fontSize: size,
        fontWeight: weight,
        height: height,
      ),
    )
      ..pushStyle(
        ui.TextStyle(
          color: color,
          letterSpacing: letterSpacing,
          shadows: shadows,
        ),
      )
      ..addText(text);
    return pb.build()..layout(ui.ParagraphConstraints(width: maxW));
  }

  const textX = 432.0;
  const maxTextW = 510.0;

  final badge = leftPara(
    'OFFLINE AR ART STUDIO',
    family: 'MockupSpaceGrotesk',
    size: 14,
    color: AppColors.primaryCyan,
    weight: FontWeight.w700,
    maxW: maxTextW,
    letterSpacing: 2.2,
  );
  final badgeW = badge.maxIntrinsicWidth + 32;
  final badgeRect = RRect.fromRectAndRadius(
    Rect.fromLTWH(textX, 108, badgeW, 34),
    const Radius.circular(999),
  );
  c.drawRRect(badgeRect, Paint()..color = const Color(0x1A00F2FF));
  c.drawRRect(
    badgeRect,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0x6600F2FF),
  );
  c.drawParagraph(badge, Offset(textX + 16, 108 + (34 - badge.height) / 2));

  final title = leftPara(
    'Sketchy',
    family: 'MockupSpaceGrotesk',
    size: 86,
    color: AppColors.primaryOnDark,
    weight: FontWeight.w700,
    maxW: maxTextW,
    height: 1.0,
    letterSpacing: -2.0,
    shadows: [const Shadow(color: Color(0x6600F2FF), blurRadius: 22)],
  );
  c.drawParagraph(title, const Offset(textX, 158));

  final subtitle = leftPara(
    'AR camera tracing, thermal tattoo stencils, calligraphy outlines & digital sketching.',
    family: 'MockupInter',
    size: 24,
    color: AppColors.onSurfaceVariant,
    weight: FontWeight.w500,
    maxW: maxTextW,
    height: 1.35,
  );
  c.drawParagraph(subtitle, const Offset(textX, 260));

  // Feature chips row
  double chipX = textX;
  for (final label in ['100% OFFLINE', 'NO ADS', 'PDF EXPORT']) {
    final p = leftPara(
      label,
      family: 'MockupSpaceGrotesk',
      size: 13,
      color: AppColors.primaryOnDark,
      weight: FontWeight.w700,
      maxW: 200,
      letterSpacing: 1.1,
    );
    final cw = p.maxIntrinsicWidth + 28;
    final cr = RRect.fromRectAndRadius(
      Rect.fromLTWH(chipX, 354, cw, 34),
      const Radius.circular(999),
    );
    c.drawRRect(cr, Paint()..color = const Color(0x14FFFFFF));
    c.drawRRect(
      cr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0x33FFFFFF),
    );
    c.drawParagraph(p, Offset(chipX + 14, 354 + (34 - p.height) / 2));
    chipX += cw + 12;
  }

  final fgImg = await rec.endRecording().toImage(outW, outH);
  await _writeRgbPng(fgImg, outW, outH, 'store/feature_graphic.png');
}

// ── Sample Artwork Generators (fed into Sketchy's real image processors) ──────

Future<Uint8List> _renderCanvasPng(
    int w, int h, void Function(Canvas c, Size s) draw) async {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  draw(c, Size(w.toDouble(), h.toDouble()));
  final image = await rec.endRecording().toImage(w, h);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  return byteData!.buffer.asUint8List();
}

/// High-contrast botanical rose & butterfly illustration for AR Tracing.
Future<Uint8List> _buildTracingSamplePhoto() {
  return _renderCanvasPng(900, 900, (c, s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFF6F4EE));
    final cx = s.width * 0.48;
    final cy = s.height * 0.48;

    // Leaves
    void leaf(Offset base, double angle, double len, double wid, Color fill) {
      c.save();
      c.translate(base.dx, base.dy);
      c.rotate(angle);
      final p = Path()
        ..moveTo(0, 0)
        ..cubicTo(wid, -len * 0.3, wid * 0.9, -len * 0.78, 0, -len)
        ..cubicTo(-wid * 0.9, -len * 0.78, -wid, -len * 0.3, 0, 0);
      c.drawPath(p, Paint()..color = fill);
      c.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = const Color(0xFF1A2820),
      );
      c.drawLine(
        Offset.zero,
        Offset(0, -len * 0.85),
        Paint()
          ..strokeWidth = 4
          ..color = const Color(0xFF1A2820),
      );
      c.restore();
    }

    leaf(Offset(cx - 18, cy + 160), -0.88, 240, 88, const Color(0xFF3E6B48));
    leaf(Offset(cx + 14, cy + 210), 0.85, 220, 82, const Color(0xFF4D8057));
    leaf(Offset(cx - 10, cy + 320), -0.68, 170, 62, const Color(0xFF3E6B48));

    // Stem
    final stem = Path()
      ..moveTo(cx, cy + 80)
      ..quadraticBezierTo(cx - 22, cy + 210, cx + 8, cy + 340);
    c.drawPath(
      stem,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF2D5336),
    );

    // Rose bloom layers
    final outerColors = [
      const Color(0xFFA62639),
      const Color(0xFFC8374D),
      const Color(0xFFE05268),
      const Color(0xFFF0788A),
    ];
    for (int ring = 0; ring < 4; ring++) {
      final count = 7 - ring;
      final rad = 185.0 - ring * 38.0;
      for (int i = 0; i < count; i++) {
        final a = (i / count) * math.pi * 2 + ring * 0.42;
        final px = cx + math.cos(a) * (rad * 0.42);
        final py = cy + math.sin(a) * (rad * 0.42);
        c.save();
        c.translate(px, py);
        c.rotate(a);
        final rect = Rect.fromCenter(
            center: Offset.zero, width: rad * 1.15, height: rad * 0.88);
        c.drawOval(rect, Paint()..color = outerColors[ring]);
        c.drawOval(
          rect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..color = const Color(0xFF3B0C14),
        );
        c.restore();
      }
    }
    // Center spiral
    c.drawCircle(Offset(cx, cy), 44, Paint()..color = const Color(0xFF7B1626));
    c.drawCircle(
      Offset(cx, cy),
      26,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = const Color(0xFFFAD2D8),
    );

    // Butterfly upper right
    final bx = cx + 210;
    final by = cy - 230;
    void wing(bool upper, double sign) {
      final p = Path()
        ..moveTo(bx, by)
        ..cubicTo(
          bx + sign * (upper ? 120 : 88),
          by + (upper ? -110 : 12),
          bx + sign * (upper ? 150 : 96),
          by + (upper ? -10 : 98),
          bx + sign * 12,
          by + (upper ? 8 : 54),
        )
        ..close();
      c.drawPath(p, Paint()..color = const Color(0xFF284B63));
      c.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = const Color(0xFF101820),
      );
    }

    wing(true, -1);
    wing(true, 1);
    wing(false, -1);
    wing(false, 1);
    c.drawLine(
      Offset(bx, by - 26),
      Offset(bx, by + 44),
      Paint()
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF101820),
    );
  });
}

/// Bold sacred-geometry tattoo rose & dagger illustration for Stencil generator.
Future<Uint8List> _buildStencilSamplePhoto() {
  return _renderCanvasPng(900, 1200, (c, s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFFFFFFF));
    final cx = s.width / 2;
    final cy = s.height / 2;

    // Halo rings
    for (final r in [310.0, 286.0, 215.0]) {
      c.drawCircle(
        Offset(cx, cy),
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r == 286.0 ? 8 : 4
          ..color = const Color(0xFF111111),
      );
    }
    // Star rays
    for (int i = 0; i < 16; i++) {
      final a = (i / 16) * math.pi * 2;
      final rIn = i.isEven ? 215.0 : 245.0;
      final rOut = i.isEven ? 345.0 : 300.0;
      c.drawLine(
        Offset(cx + math.cos(a) * rIn, cy + math.sin(a) * rIn),
        Offset(cx + math.cos(a) * rOut, cy + math.sin(a) * rOut),
        Paint()
          ..strokeWidth = 5
          ..color = const Color(0xFF111111),
      );
    }

    // Dagger vertical axis
    final blade = Path()
      ..moveTo(cx, cy - 420)
      ..lineTo(cx + 34, cy - 110)
      ..lineTo(cx + 22, cy + 250)
      ..lineTo(cx, cy + 370)
      ..lineTo(cx - 22, cy + 250)
      ..lineTo(cx - 34, cy - 110)
      ..close();
    c.drawPath(blade, Paint()..color = const Color(0xFFDFDFDF));
    c.drawPath(
      blade,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = const Color(0xFF101010),
    );
    c.drawLine(
      Offset(cx, cy - 410),
      Offset(cx, cy + 360),
      Paint()
        ..strokeWidth = 5
        ..color = const Color(0xFF101010),
    );

    // Crossguard
    final guard = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy - 120), width: 220, height: 28),
      const Radius.circular(14),
    );
    c.drawRRect(guard, Paint()..color = const Color(0xFF222222));
    // Hilt & pommel
    c.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy - 220), width: 32, height: 180),
          const Radius.circular(12)),
      Paint()..color = const Color(0xFF333333),
    );
    c.drawCircle(Offset(cx, cy - 335), 26, Paint()..color = const Color(0xFF111111));

    // Mandala rose centerpiece
    for (int ring = 0; ring < 3; ring++) {
      final petals = 8 - ring * 2;
      final rad = 148.0 - ring * 38.0;
      for (int i = 0; i < petals; i++) {
        final a = (i / petals) * math.pi * 2 + ring * 0.35;
        c.save();
        c.translate(cx, cy + 30);
        c.rotate(a);
        final p = Path()
          ..moveTo(0, 0)
          ..cubicTo(rad * 0.6, -rad * 0.35, rad * 0.65, -rad * 0.9, 0, -rad)
          ..cubicTo(-rad * 0.65, -rad * 0.9, -rad * 0.6, -rad * 0.35, 0, 0);
        c.drawPath(
            p,
            Paint()
              ..color = ring == 0
                  ? const Color(0xFFC8C8C8)
                  : ring == 1
                      ? const Color(0xFF969696)
                      : const Color(0xFF555555));
        c.drawPath(
          p,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 7
            ..color = const Color(0xFF101010),
        );
        c.restore();
      }
    }
    c.drawCircle(
        Offset(cx, cy + 30), 26, Paint()..color = const Color(0xFF101010));
    c.drawCircle(
        Offset(cx, cy + 30), 11, Paint()..color = const Color(0xFFFFFFFF));
  });
}

/// Smoothly shaded botanical portrait & vase still-life photo for Pencil Sketch.
Future<Uint8List> _buildSketchSamplePhoto() {
  return _renderCanvasPng(900, 1200, (c, s) {
    // Soft warm studio backdrop
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(s.width * 0.42, s.height * 0.35),
          s.height * 0.75,
          const [Color(0xFFECE6DC), Color(0xFFC8BFB2), Color(0xFF8C8276)],
          const [0.0, 0.55, 1.0],
        ),
    );
    final cx = s.width * 0.5;

    // Studio surface shadow
    c.drawOval(
      Rect.fromCenter(center: Offset(cx + 24, 965), width: 420, height: 74),
      Paint()
        ..color = const Color(0x66221C16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );

    // Ceramic vase with 3D lighting gradient
    final vase = Path()
      ..moveTo(cx - 72, 520)
      ..cubicTo(cx - 56, 610, cx - 180, 680, cx - 155, 845)
      ..cubicTo(cx - 140, 935, cx - 90, 965, cx, 965)
      ..cubicTo(cx + 90, 965, cx + 140, 935, cx + 155, 845)
      ..cubicTo(cx + 180, 680, cx + 56, 610, cx + 72, 520)
      ..close();
    c.drawPath(
      vase,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(cx - 160, 560),
          Offset(cx + 165, 900),
          const [
            Color(0xFFF5F1EB),
            Color(0xFFC2B7A8),
            Color(0xFF7B6F63),
            Color(0xFF3E352D),
          ],
          const [0.0, 0.35, 0.72, 1.0],
        ),
    );
    c.drawPath(
      vase,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = const Color(0xFF3A3028),
    );

    // Branches & blossoms emerging from the vase
    void branch(Offset p0, Offset ctrl, Offset p1, double w) {
      final path = Path()
        ..moveTo(p0.dx, p0.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, p1.dx, p1.dy);
      c.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF3E3228),
      );
    }

    branch(Offset(cx - 10, 525), Offset(cx - 90, 390), Offset(cx - 170, 230), 10);
    branch(Offset(cx + 4, 525), Offset(cx + 30, 340), Offset(cx + 10, 170), 11);
    branch(Offset(cx + 16, 525), Offset(cx + 115, 410), Offset(cx + 190, 265), 9);

    void blossom(Offset center, double r) {
      for (int i = 0; i < 6; i++) {
        final a = (i / 6) * math.pi * 2;
        final pc = Offset(
            center.dx + math.cos(a) * r * 0.52,
            center.dy + math.sin(a) * r * 0.52);
        c.drawCircle(
          pc,
          r * 0.54,
          Paint()
            ..shader = ui.Gradient.radial(
              pc - Offset(r * 0.18, r * 0.18),
              r * 0.7,
              const [Color(0xFFFFFFFF), Color(0xFFD9C3C3), Color(0xFF8E6E74)],
              const [0.0, 0.55, 1.0],
            ),
        );
        c.drawCircle(
          pc,
          r * 0.54,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = const Color(0xFF4A383C),
        );
      }
      c.drawCircle(center, r * 0.24, Paint()..color = const Color(0xFF4F3B27));
    }

    blossom(Offset(cx + 10, 185), 76);
    blossom(Offset(cx - 165, 255), 62);
    blossom(Offset(cx + 185, 285), 58);
    blossom(Offset(cx - 65, 385), 52);
    blossom(Offset(cx + 88, 410), 46);
  });
}

/// Subtle ghosted template image for Digital Sketch canvas.
Future<Uint8List> _buildDigitalTemplatePhoto() {
  return _renderCanvasPng(900, 1200, (c, s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFFAFAFC));
    final cx = s.width / 2;
    final cy = s.height / 2;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = const Color(0xFFD2D8E0);
    // Faint geometric construction guides
    c.drawCircle(Offset(cx, cy), 260, p);
    c.drawCircle(Offset(cx, cy), 170, p);
    c.drawLine(Offset(cx, cy - 340), Offset(cx, cy + 340), p);
    c.drawLine(Offset(cx - 300, cy), Offset(cx + 300, cy), p);
  });
}

/// Realistic sketchbook paper on a warm wooden desk for the AR Camera layer.
Widget _buildRealisticCameraPaperFeed() {
  return CustomPaint(
    painter: _CameraDeskPainter(),
    child: const SizedBox.expand(),
  );
}

class _CameraDeskPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Warm wooden studio desk
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(size.width, size.height),
          const [Color(0xFF4A3324), Color(0xFF362419), Color(0xFF281A12)],
          const [0.0, 0.5, 1.0],
        ),
    );
    final grain = Paint()
      ..color = const Color(0x18000000)
      ..strokeWidth = 2;
    for (double y = 16; y < size.height; y += 22) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 8), grain);
    }

    // White sketchbook sheet
    final pad = Rect.fromLTWH(
      size.width * 0.08,
      size.height * 0.14,
      size.width * 0.84,
      size.height * 0.72,
    );
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.025);
    canvas.translate(-size.width / 2, -size.height / 2);

    canvas.drawRRect(
      RRect.fromRectAndRadius(pad.shift(const Offset(6, 12)), const Radius.circular(8)),
      Paint()
        ..color = const Color(0x70000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(pad, const Radius.circular(6)),
      Paint()..color = const Color(0xFFF3EFE6),
    );

    // Spiral rings on left edge
    for (double y = pad.top + 28; y < pad.bottom - 20; y += 28) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(pad.left, y), width: 16, height: 7),
            const Radius.circular(3.5)),
        Paint()..color = const Color(0xFF6A6E75),
      );
    }

    // Subtle hand-sketched graphite guide strokes on the paper
    final pencil = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = const Color(0x45404248);
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(pad.center.dx, pad.center.dy - 10),
          width: pad.width * 0.42,
          height: pad.width * 0.42),
      pencil,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Expressive multi-color freehand strokes for Digital Sketch canvas.
List<Stroke> _buildDigitalSketchStrokes(Size logicalSize, bool isIpad) {
  final cx = logicalSize.width * 0.50;
  final cy = logicalSize.height * 0.46;
  final scale = isIpad ? 1.55 : 0.92;

  List<Offset> arcPoints(
      double rx, double ry, double startA, double endA, int steps,
      {double wobble = 0, Offset offset = Offset.zero}) {
    final pts = <Offset>[];
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final a = startA + (endA - startA) * t;
      final rMod = 1.0 + math.sin(t * math.pi * 3) * wobble;
      pts.add(Offset(
        cx + offset.dx * scale + math.cos(a) * rx * scale * rMod,
        cy + offset.dy * scale + math.sin(a) * ry * scale * rMod,
      ));
    }
    return pts;
  }

  List<Offset> waveRibbon(
      double x0, double y0, double x1, double y1, double amp, double freq) {
    final pts = <Offset>[];
    const steps = 42;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = cx + (x0 + (x1 - x0) * t) * scale;
      final y = cy +
          (y0 + (y1 - y0) * t + math.sin(t * math.pi * freq) * amp) * scale;
      pts.add(Offset(x, y));
    }
    return pts;
  }

  return [
    // Soft airbrush aura
    Stroke(
      points: arcPoints(118, 118, 0, math.pi * 1.92, 48, wobble: 0.04),
      color: AppColors.primaryCyan,
      strokeWidth: 26 * scale,
      brushType: BrushType.airbrush,
      opacity: 0.22,
    ),
    Stroke(
      points: arcPoints(84, 84, 0.3, math.pi * 2.1, 44, wobble: 0.06),
      color: AppColors.magenta,
      strokeWidth: 22 * scale,
      brushType: BrushType.airbrush,
      opacity: 0.18,
    ),
    // Stylized lotus petals (cyan & magenta ink)
    for (int i = 0; i < 6; i++)
      Stroke(
        points: arcPoints(
          115,
          62,
          (i / 6) * math.pi * 2 - 0.5,
          (i / 6) * math.pi * 2 + 1.15,
          28,
          wobble: 0.09,
        ),
        color: i.isEven ? const Color(0xFF00B8D4) : const Color(0xFFD500F9),
        strokeWidth: 9.5 * scale,
        brushType: BrushType.pen,
        opacity: 0.92,
      ),
    // Inner dark graphite & ink contour flourishes
    Stroke(
      points: arcPoints(68, 68, -0.4, math.pi * 1.75, 42, wobble: 0.08),
      color: const Color(0xFF151922),
      strokeWidth: 6.5 * scale,
      brushType: BrushType.pen,
      opacity: 0.95,
    ),
    Stroke(
      points: waveRibbon(-135, 95, 135, 95, 22, 2.5),
      color: const Color(0xFF151922),
      strokeWidth: 7.5 * scale,
      brushType: BrushType.pen,
      opacity: 0.90,
    ),
    Stroke(
      points: waveRibbon(-120, -110, 125, -105, 18, 2.0),
      color: const Color(0xFF00E5FF),
      strokeWidth: 6.0 * scale,
      brushType: BrushType.pen,
      opacity: 0.90,
    ),
    Stroke(
      points: waveRibbon(-95, 125, 105, 128, 14, 3.0),
      color: const Color(0xFFFE00FE),
      strokeWidth: 5.0 * scale,
      brushType: BrushType.pencil,
      opacity: 0.85,
    ),
  ];
}

// ── Screen Capture & Mockup Compositor ────────────────────────────────────────

Future<ui.Image> _captureScreen(
  WidgetTester t,
  Size logicalSize,
  double dpr,
  EdgeInsets safePadding,
  Widget child,
) async {
  t.view.physicalSize = logicalSize * dpr;
  t.view.devicePixelRatio = dpr;
  t.view.padding = FakeViewPadding(
    top: safePadding.top * dpr,
    bottom: safePadding.bottom * dpr,
  );
  t.view.viewPadding = FakeViewPadding(
    top: safePadding.top * dpr,
    bottom: safePadding.bottom * dpr,
  );

  await t.pumpWidget(
    RepaintBoundary(
      key: _shotKey,
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.baseTheme,
        home: Stack(
          fit: StackFit.expand,
          children: [
            child,
            // Authentic iOS status bar inside top safe area
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: safePadding.top,
              child: IgnorePointer(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: logicalSize.width > 600 ? 28 : 26,
                    vertical: safePadding.top >= 40 ? 14 : 5,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '9:41',
                        style: TextStyle(
                          fontFamily: 'MockupInter',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.signal_cellular_alt,
                              color: Colors.white, size: 15),
                          SizedBox(width: 5),
                          Icon(Icons.wifi, color: Colors.white, size: 15),
                          SizedBox(width: 5),
                          Icon(Icons.battery_full,
                              color: Colors.white, size: 17),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  await t.runAsync(() async {
    await GoogleFonts.pendingFonts();
    await Future<void>.delayed(const Duration(milliseconds: 120));
  });
  await t.pump();
  await t.pump(const Duration(milliseconds: 250));
  await t.pump(const Duration(milliseconds: 250));

  final ro =
      _shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await t.runAsync(() => ro.toImage(pixelRatio: dpr)))!;
}

ui.Paragraph _buildParagraph(
  String text, {
  required String family,
  required double size,
  required Color color,
  required FontWeight weight,
  required double maxWidth,
  double height = 1.12,
  double letterSpacing = 0.0,
  List<Shadow>? shadows,
}) {
  final pb = ui.ParagraphBuilder(
    ui.ParagraphStyle(
      textAlign: TextAlign.center,
      fontFamily: family,
      fontSize: size,
      fontWeight: weight,
      height: height,
    ),
  )
    ..pushStyle(
      ui.TextStyle(
        color: color,
        letterSpacing: letterSpacing,
        shadows: shadows,
      ),
    )
    ..addText(text);
  return pb.build()..layout(ui.ParagraphConstraints(width: maxWidth));
}

Future<void> _composeAndSaveRgbPng({
  required ui.Image capturedScreen,
  required int outW,
  required int outH,
  required _MockupDevice device,
  required String badge,
  required String headline,
  required String subtitle,
  required String outPath,
}) async {
  final isIpad = device == _MockupDevice.ipad;
  final isAndroid = device == _MockupDevice.android;
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  final w = outW.toDouble();
  final h = outH.toDouble();
  final size = Size(w, h);

  // 1. Dark atmospheric gradient background matching AppTheme
  c.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(w, h),
        const [Color(0xFF000000), Color(0xFF0D1017), Color(0xFF131313)],
        const [0.0, 0.52, 1.0],
      ),
  );
  // Cyan top-left glow orb
  c.drawCircle(
    Offset(w * 0.16, h * 0.14),
    w * 0.62,
    Paint()
      ..shader = ui.Gradient.radial(
        Offset(w * 0.16, h * 0.14),
        w * 0.62,
        [const Color(0x3600F2FF), const Color(0x0000F2FF)],
      ),
  );
  // Magenta mid-right glow orb
  c.drawCircle(
    Offset(w * 0.88, h * 0.58),
    w * 0.65,
    Paint()
      ..shader = ui.Gradient.radial(
        Offset(w * 0.88, h * 0.58),
        w * 0.65,
        [const Color(0x2EFE00FE), const Color(0x00FE00FE)],
      ),
  );
  // Subtle studio dots grid
  final dotPaint = Paint()..color = const Color(0x16FFFFFF);
  final spacing = isIpad ? 88.0 : (isAndroid ? 58.0 : 68.0);
  for (double x = spacing / 2; x < w; x += spacing) {
    for (double y = spacing / 2; y < h; y += spacing) {
      c.drawCircle(Offset(x, y), 1.6, dotPaint);
    }
  }

  // 2. Top caption block (badge pill + Space Grotesk headline + Inter subtitle)
  final topMargin = isIpad ? 82.0 : (isAndroid ? 58.0 : 94.0);
  final sidePad = isIpad ? 170.0 : (isAndroid ? 72.0 : 76.0);
  final textMaxW = w - sidePad * 2;

  final badgePara = _buildParagraph(
    badge,
    family: 'MockupSpaceGrotesk',
    size: isIpad ? 24 : (isAndroid ? 19 : 22),
    color: AppColors.primaryCyan,
    weight: FontWeight.w700,
    maxWidth: textMaxW,
    letterSpacing: isAndroid ? 2.4 : 3.0,
  );
  final badgeW = badgePara.maxIntrinsicWidth + (isIpad ? 56 : (isAndroid ? 42 : 48));
  final badgeH = isIpad ? 52.0 : (isAndroid ? 40.0 : 48.0);
  final badgeRect = RRect.fromRectAndRadius(
    Rect.fromLTWH((w - badgeW) / 2, topMargin, badgeW, badgeH),
    const Radius.circular(999),
  );
  c.drawRRect(badgeRect, Paint()..color = const Color(0x1A00F2FF));
  c.drawRRect(
    badgeRect,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0x6600F2FF),
  );
  c.drawParagraph(
    badgePara,
    Offset((w - textMaxW) / 2, topMargin + (badgeH - badgePara.height) / 2),
  );

  final headlineY = topMargin + badgeH + (isIpad ? 30 : (isAndroid ? 20 : 32));
  final headlinePara = _buildParagraph(
    headline,
    family: 'MockupSpaceGrotesk',
    size: isIpad ? 92 : (isAndroid ? 70 : 84),
    color: AppColors.primaryOnDark,
    weight: FontWeight.w700,
    maxWidth: textMaxW,
    height: 1.06,
    letterSpacing: -1.6,
    shadows: [
      const Shadow(color: Color(0x5500F2FF), blurRadius: 24),
    ],
  );
  c.drawParagraph(headlinePara, Offset(sidePad, headlineY));

  final subtitleY = headlineY + headlinePara.height + (isIpad ? 22 : (isAndroid ? 16 : 24));
  final subtitlePara = _buildParagraph(
    subtitle,
    family: 'MockupInter',
    size: isIpad ? 38 : (isAndroid ? 28 : 34),
    color: AppColors.onSurfaceVariant,
    weight: FontWeight.w500,
    maxWidth: textMaxW,
    height: 1.3,
  );
  c.drawParagraph(subtitlePara, Offset(sidePad, subtitleY));

  // 3. Device frame & clipped live app screenshot
  final screenW = isIpad ? 1540.0 : (isAndroid ? 640.0 : 860.0);
  final screenH = screenW * capturedScreen.height / capturedScreen.width;
  final bezel = isIpad ? 30.0 : (isAndroid ? 16.0 : 22.0);
  final cornerOut = isIpad ? 56.0 : (isAndroid ? 60.0 : 108.0);
  final cornerIn = isIpad ? 32.0 : (isAndroid ? 46.0 : 88.0);
  final frameTop = subtitleY + subtitlePara.height + (isIpad ? 48 : (isAndroid ? 34 : 54));
  final screenX = (w - screenW) / 2;
  final screenY = frameTop + bezel;

  final frameRRect = RRect.fromRectAndRadius(
    Rect.fromLTWH(
        screenX - bezel, frameTop, screenW + bezel * 2, screenH + bezel * 2),
    Radius.circular(cornerOut),
  );

  // Subtle ambient glow & deep shadow behind device
  c.drawRRect(
    frameRRect.shift(const Offset(0, 26)),
    Paint()
      ..color = const Color(0xBB000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 48),
  );
  c.drawRRect(
    frameRRect,
    Paint()
      ..color = const Color(0x3000F2FF)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 36),
  );
  // Device chassis
  c.drawRRect(frameRRect, Paint()..color = const Color(0xFF0A0B0F));
  c.drawRRect(
    frameRRect.deflate(2),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..color = const Color(0xFF343B46),
  );

  // Screen content
  final screenRect = Rect.fromLTWH(screenX, screenY, screenW, screenH);
  c.save();
  c.clipRRect(
      RRect.fromRectAndRadius(screenRect, Radius.circular(cornerIn)));
  c.drawImageRect(
    capturedScreen,
    Rect.fromLTWH(
      0,
      0,
      capturedScreen.width.toDouble(),
      capturedScreen.height.toDouble(),
    ),
    screenRect,
    Paint()..filterQuality = FilterQuality.high,
  );
  c.restore();

  // Camera hardware detail
  if (device == _MockupDevice.iphone) {
    final diW = 240.0;
    final diH = 66.0;
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH((w - diW) / 2, screenY + 22, diW, diH),
        const Radius.circular(999),
      ),
      Paint()..color = const Color(0xFF030406),
    );
  } else if (device == _MockupDevice.android) {
    c.drawCircle(
      Offset(w / 2, screenY + 24),
      9,
      Paint()..color = const Color(0xFF050608),
    );
  } else {
    c.drawCircle(
      Offset(w / 2, frameTop + bezel / 2),
      6,
      Paint()..color = const Color(0xFF222730),
    );
  }

  final outImg = await rec.endRecording().toImage(outW, outH);
  await _writeRgbPng(outImg, outW, outH, outPath);
}

// ── Test Runner ───────────────────────────────────────────────────────────────

void main() {
  testWidgets('render App Store & Play Store icons, feature graphic, and mockups',
      (t) async {
    await t.runAsync(_loadFonts);
    await t.runAsync(_exportIcons);
    await t.runAsync(_exportFeatureGraphic);

    // Pre-generate realistic sample photos & run Sketchy's real processors.
    late Uint8List tracingProcessed;
    late Uint8List stencilRaw;
    late Uint8List stencilProcessed;
    late Uint8List sketchRaw;
    late Uint8List sketchProcessed;
    late Uint8List digitalTemplate;

    await t.runAsync(() async {
      final tracingRaw = await _buildTracingSamplePhoto();
      tracingProcessed = (await ImageProcessingUtils.processForTracing(
        tracingRaw,
        filter: TracingFilter.edgeNormal,
        edgeThreshold: 0.12,
      ))!;

      stencilRaw = await _buildStencilSamplePhoto();
      stencilProcessed =
          (await ImageProcessingUtils.processForTattooStencil(stencilRaw, 128))!;

      sketchRaw = await _buildSketchSamplePhoto();
      sketchProcessed =
          (await ImageProcessingUtils.processForPencilSketch(sketchRaw))!;

      digitalTemplate = await _buildDigitalTemplatePhoto();
    });

    Future<void> resetGet() async {
      Get.reset();
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({});
      await Get.putAsync(() => ThemeService().init());
    }

    Future<void> renderTarget({
      required _MockupDevice device,
      required Size logicalSize,
      required double dpr,
      required EdgeInsets safePadding,
      required int outW,
      required int outH,
      required String folder,
    }) async {
      final isIpad = device == _MockupDevice.ipad;
      // Slide 1: HOME
      await resetGet();
      Get.put(MainWrapperController());
      Get.put(HomeController());
      Get.put(SettingsController());
      final homeImg = await _captureScreen(
          t, logicalSize, dpr, safePadding, const MainWrapperView());
      await t.runAsync(() => _composeAndSaveRgbPng(
            capturedScreen: homeImg,
            outW: outW,
            outH: outH,
            device: device,
            badge: 'OFFLINE AR STUDIO',
            headline: isIpad
                ? 'Your Offline AR Art Studio'
                : 'Your Offline\nAR Art Studio',
            subtitle:
                'Five precision tools for tracing, tattoo stencils, calligraphy & sketching',
            outPath: '$folder/01_home.png',
          ));

      // Slide 2: AR TRACING
      await resetGet();
      final tracingCtrl = Get.put(
        TracingController(previewOverride: _buildRealisticCameraPaperFeed()),
      );
      tracingCtrl.processedImageBytes.value = tracingProcessed;
      tracingCtrl.opacity.value = 0.65;
      tracingCtrl.isGridVisible.value = true;
      tracingCtrl.isRecording.value = true;
      tracingCtrl.activeTool.value = TracingTool.opacity;
      final tracingImg = await _captureScreen(
          t, logicalSize, dpr, safePadding, const TracingWorkspaceView());
      await t.runAsync(() => _composeAndSaveRgbPng(
            capturedScreen: tracingImg,
            outW: outW,
            outH: outH,
            device: device,
            badge: 'AR CAMERA TRACING',
            headline: isIpad
                ? 'Trace Any Photo Onto Paper'
                : 'Trace Any Photo\nOnto Paper',
            subtitle:
                'Fine-tune opacity, grid alignment, perspective tilt & timelapse recording',
            outPath: '$folder/02_ar_tracing.png',
          ));

      // Slide 3: TATTOO STENCIL
      await resetGet();
      final stencilCtrl = Get.put(StencilController());
      stencilCtrl.originalImageBytes.value = stencilRaw;
      stencilCtrl.processedImageBytes.value = stencilProcessed;
      stencilCtrl.activeTool.value = 2;
      stencilCtrl.isProcessing.value = false;
      final stencilImg = await _captureScreen(
          t, logicalSize, dpr, safePadding, const StencilEditorView());
      await t.runAsync(() => _composeAndSaveRgbPng(
            capturedScreen: stencilImg,
            outW: outW,
            outH: outH,
            device: device,
            badge: 'THERMAL STENCIL LAB',
            headline: isIpad
                ? 'Instant Tattoo Stencils'
                : 'Instant Tattoo\nStencils',
            subtitle:
                'Dial in crisp black-and-white contrast and export print-ready PDFs',
            outPath: '$folder/03_tattoo_stencil.png',
          ));

      // Slide 4: CALLIGRAPHY
      await resetGet();
      final calligraphyCtrl = Get.put(CalligraphyController());
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 120));
      });
      calligraphyCtrl.textController.text = 'Stay Wild\n& Create';
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 120));
      });
      calligraphyCtrl.setFont('Great Vibes');
      await t.runAsync(() async {
        await GoogleFonts.pendingFonts();
        // Wait for CalligraphyController's PictureRecorder outline render
        for (int i = 0; i < 40; i++) {
          if (calligraphyCtrl.generatedImageBytes.value != null &&
              !calligraphyCtrl.isGenerating.value) {
            break;
          }
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
      final calligraphyImg = await _captureScreen(
          t, logicalSize, dpr, safePadding, const CalligraphyEditorView());
      await t.runAsync(() => _composeAndSaveRgbPng(
            capturedScreen: calligraphyImg,
            outW: outW,
            outH: outH,
            device: device,
            badge: 'CALLIGRAPHY MASTER',
            headline: isIpad
                ? 'Traceable Calligraphy Outlines'
                : 'Traceable\nCalligraphy Outlines',
            subtitle:
                'Generate hollow script lettering offline for AR tracing or instant export',
            outPath: '$folder/04_calligraphy.png',
          ));

      // Slide 5: PENCIL SKETCH
      await resetGet();
      final sketchCtrl = Get.put(SketchController());
      sketchCtrl.originalImageBytes.value = sketchRaw;
      sketchCtrl.sketchImageBytes.value = sketchProcessed;
      final sketchImg = await _captureScreen(
          t, logicalSize, dpr, safePadding, const SketchView());
      await t.runAsync(() => _composeAndSaveRgbPng(
            capturedScreen: sketchImg,
            outW: outW,
            outH: outH,
            device: device,
            badge: 'GRAPHITE ENGINE',
            headline: isIpad
                ? 'Photo to Pencil Sketch'
                : 'Photo to\nPencil Sketch',
            subtitle:
                'Convert portraits and still-life photos into realistic graphite shading',
            outPath: '$folder/05_pencil_sketch.png',
          ));

      // Slide 6: DIGITAL SKETCH
      await resetGet();
      final digitalCtrl = Get.put(DigitalSketchController());
      digitalCtrl.backgroundImageBytes.value = digitalTemplate;
      digitalCtrl.currentBrushType.value = BrushType.pen;
      digitalCtrl.selectedColor.value = AppColors.primaryCyan;
      digitalCtrl.strokeWidth.value = 10.0;
      digitalCtrl.brushOpacity.value = 0.92;
      digitalCtrl.strokes.assignAll(
        _buildDigitalSketchStrokes(logicalSize, isIpad),
      );
      final digitalImg = await _captureScreen(
          t, logicalSize, dpr, safePadding, const DigitalSketchView());
      await t.runAsync(() => _composeAndSaveRgbPng(
            capturedScreen: digitalImg,
            outW: outW,
            outH: outH,
            device: device,
            badge: 'DIGITAL CANVAS',
            headline: isIpad
                ? 'Draw & Shade Offline'
                : 'Draw & Shade\nOffline',
            subtitle:
                'Sketch over reference images with stabilized pens, markers & color picker',
            outPath: '$folder/06_digital_sketch.png',
          ));
    }

    await renderTarget(
      device: _MockupDevice.iphone,
      logicalSize: _iphoneScreenLogical,
      dpr: _iphoneDpr,
      safePadding: const EdgeInsets.only(top: 54, bottom: 34),
      outW: _iphoneW,
      outH: _iphoneH,
      folder: 'store/screenshots/ios/iphone',
    );

    await renderTarget(
      device: _MockupDevice.ipad,
      logicalSize: _ipadScreenLogical,
      dpr: _ipadDpr,
      safePadding: const EdgeInsets.only(top: 24, bottom: 20),
      outW: _ipadW,
      outH: _ipadH,
      folder: 'store/screenshots/ios/ipad',
    );

    await renderTarget(
      device: _MockupDevice.android,
      logicalSize: _androidScreenLogical,
      dpr: _androidDpr,
      safePadding: const EdgeInsets.only(top: 28, bottom: 16),
      outW: _androidW,
      outH: _androidH,
      folder: 'store/screenshots/android',
    );

    addTearDown(t.view.reset);
  });
}
