// Turns the SVG logo into the PNG files that app icons need.
//
// Run after editing assets/brand/*.svg:
//   flutter test tool/render_brand_test.dart
//   dart run flutter_launcher_icons
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = 1024.0;
const _lavender = Color(0xFF7F5FA6);

void main() {
  Future<void> render(
    WidgetTester tester,
    String svg,
    String png, {
    required double scale,
    double size = _size,
    Color? background,
  }) async {
    await tester.runAsync(() async {
      final loader = SvgStringLoader(
        File('assets/brand/$svg').readAsStringSync(),
      );
      final info = await vg.loadPicture(loader, null);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      if (background != null) {
        canvas.drawRect(
          Offset.zero & Size.square(size),
          Paint()..color = background,
        );
      }
      final drawn = size * scale;
      canvas
        ..translate((size - drawn) / 2, (size - drawn) / 2)
        ..scale(drawn / info.size.width)
        ..drawPicture(info.picture);
      final image = await recorder.endRecording().toImage(
        size.toInt(),
        size.toInt(),
      );
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File(png).writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('renders brand PNGs', (tester) async {
    // Full-bleed square: iOS and stores apply their own rounded mask.
    await render(
      tester,
      'coldsnap_logo.svg',
      'assets/brand/icon_full.png',
      scale: 1,
      background: _lavender,
    );
    // Android masks adaptive icons, so the mark stays in the center safe zone.
    await render(
      tester,
      'coldsnap_mark.svg',
      'assets/brand/icon_foreground.png',
      scale: 0.68,
    );
    // White-on-transparent silhouette for the Android status bar.
    await render(
      tester,
      'coldsnap_mark.svg',
      'android/app/src/main/res/drawable/ic_notification.png',
      scale: 1,
      size: 96,
    );
  });
}
