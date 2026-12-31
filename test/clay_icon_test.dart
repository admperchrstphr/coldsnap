import 'package:coldsnap/core/widgets/clay_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Catches a renamed or missing SVG before it ships as a blank icon.
  testWidgets('every clay icon asset loads', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Wrap(
          children: [
            for (final icon in ClayIcons.values) ClayIcon(icon, size: 32),
          ],
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SvgPicture), findsNWidgets(ClayIcons.values.length));
    expect(tester.takeException(), isNull);
  });

  testWidgets('muted icon is wrapped in Opacity', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: ClayIcon(ClayIcons.home, muted: true),
      ),
    );
    expect(find.byType(Opacity), findsOneWidget);
  });
}
