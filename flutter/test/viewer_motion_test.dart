import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:rustviewer/common/viewer_motion.dart';
import 'package:rustviewer/common/viewer_theme.dart';
import 'package:rustviewer/common/widgets/animated_rotation_widget.dart';

void main() {
  testWidgets(
    'one moving indicator follows unequal tab widths in both directions',
    (tester) async {
      final boundary = GlobalKey();
      final scroll = ScrollController();
      final position = AnimationController.unbounded(vsync: tester);
      addTearDown(scroll.dispose);
      addTearDown(position.dispose);

      for (final direction in TextDirection.values) {
        position.value = 0;
        await tester.pumpWidget(
          Directionality(
            textDirection: direction,
            child: Center(
              child: RepaintBoundary(
                key: boundary,
                child: SizedBox(
                  width: 160,
                  height: 32,
                  child: AuroraTabStrip(
                    ids: const ['home', 'settings'],
                    progress: position,
                    scroll: scroll,
                    color: const Color(0xffff0000),
                    builder: (anchors) => Row(
                      children: [
                        SizedBox(key: anchors[0], width: 40, height: 32),
                        SizedBox(key: anchors[1], width: 120, height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        position.value = 0.5;
        await tester.pump();
        final render =
            boundary.currentContext!.findRenderObject()
                as RenderRepaintBoundary;
        final pixels = await tester.runAsync(() async {
          final image = await render.toImage();
          try {
            return await image.toByteData(format: ui.ImageByteFormat.rawRgba);
          } finally {
            image.dispose();
          }
        });
        final painted = [
          for (var x = 0; x < 160; x++)
            if (pixels!.getUint8((16 * 160 + x) * 4 + 3) >= 128) x,
        ];
        final left = direction == TextDirection.ltr ? 20 : 60;
        expect(painted, [for (var x = left; x < left + 80; x++) x]);
      }
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'selection redirects in flight and settles when motion is reduced',
    (tester) async {
      var childBuilds = 0;
      final page = Builder(
        builder: (_) {
          childBuilds++;
          return const SizedBox.square(dimension: 48);
        },
      );
      late ValueListenable<double> position;
      Future<void> openTab(int index, {bool reduced = false}) =>
          tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: AuroraSelection(
                  index: index,
                  builder: (_, animation) {
                    position = animation;
                    return ViewerTabTransition(
                      position: animation,
                      index: index,
                      child: page,
                    );
                  },
                ),
              ),
            ),
          );

      await openTab(0);
      final rest = tester.getTopLeft(find.byWidget(page));
      await openTab(1);
      expect(tester.getTopLeft(find.byWidget(page)).dx, greaterThan(rest.dx));
      await tester.pump(const Duration(milliseconds: 80));
      final midway = position.value;
      expect(midway, inExclusiveRange(0, 1));
      await openTab(0);
      expect(position.value, midway);
      expect(childBuilds, 1);

      await openTab(0, reduced: true);
      expect(position.value, 0);
      expect(tester.getTopLeft(find.byWidget(page)), rest);
      expect(tester.hasRunningAnimations, isFalse);
    },
  );

  testWidgets('desktop pages redirect continuously and stop when detached', (
    tester,
  ) async {
    final pages = AuroraPageController();
    addTearDown(pages.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: PageView(
          controller: pages,
          physics: const NeverScrollableScrollPhysics(),
          children: const [SizedBox(), SizedBox()],
        ),
      ),
    );
    pages.moveToPage(1, animate: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final position = pages.page;
    expect(position, inExclusiveRange(0, 1));
    pages.moveToPage(0, animate: true);
    expect(pages.page, position);
    await tester.pumpAndSettle();
    expect(pages.page, 0);
    pages.moveToPage(1, animate: false);
    expect(pages.page, 1);
    pages.moveToPage(0, animate: true);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(pages.hasClients, isFalse);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('refresh rotation follows the reduced motion setting', (
    tester,
  ) async {
    final spinning = true.obs;
    addTearDown(spinning.close);
    var presses = 0;
    Future<void> showRefresh({required bool reducedMotion}) =>
        tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reducedMotion),
              child: Material(
                child: Center(
                  child: AnimatedRotationWidget(
                    onPressed: () => presses++,
                    spinning: spinning,
                    child: const Icon(Icons.refresh),
                  ),
                ),
              ),
            ),
          ),
        );

    await showRefresh(reducedMotion: false);
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
    await showRefresh(reducedMotion: true);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
    await tester.tap(find.byIcon(Icons.refresh));
    expect(presses, 1);
    await showRefresh(reducedMotion: false);
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
    spinning.value = false;
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  test('light and dark themes use the same route motion and Material 3', () {
    for (final brightness in Brightness.values) {
      final theme = viewerTheme(
        brightness,
        extensions: const [],
        scrollbarTheme: const ScrollbarThemeData(),
      );
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, brightness);
      expect(theme.pageTransitionsTheme, ViewerMotion.pages);
      expect(theme.colorScheme.surface, isNot(theme.colorScheme.onSurface));
      expect(theme.textTheme.bodyMedium?.fontFamily, viewerFontFamily);
      expect(
        theme.textTheme.titleLarge?.fontFamilyFallback,
        containsAll(viewerFontFallback),
      );
    }
  });
}
