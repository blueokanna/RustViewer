import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:rustviewer/common.dart'
    show
        CustomAlertDialog,
        OverlayDialogManager,
        OverlayKeyState,
        flatButtonStyle;
import 'package:rustviewer/common/viewer_motion.dart';
import 'package:rustviewer/common/viewer_symbols.dart';
import 'package:rustviewer/common/viewer_theme.dart';
import 'package:rustviewer/common/widgets/animated_rotation_widget.dart';
import 'package:rustviewer/desktop/widgets/kb_layout_type_chooser.dart';
import 'package:rustviewer/desktop/widgets/popup_menu.dart'
    show PopupMenuChildrenItem;
import 'package:rustviewer/desktop/widgets/tabbar_widget.dart' show ActionIcon;
import 'package:rustviewer/common/widgets/viewer_popup_menu.dart' as popup;
import 'package:rustviewer/mobile/pages/file_manager_page.dart'
    show BottomSheetBody;
import 'package:rustviewer/mobile/widgets/dialog.dart' show buildDisplayPicker;
import 'package:rustviewer/native/bridge/frb_generated.dart';

class _TranslationApi extends Fake implements RustViewerCoreApi {
  @override
  String crateFlutterFfiTranslate({
    required String name,
    required String locale,
  }) => name;
}

void main() {
  testWidgets('window actions use Material error colors and keyboard activation', (
    tester,
  ) async {
    RustViewerCore.initMock(api: _TranslationApi());
    addTearDown(RustViewerCore.dispose);
    var activations = 0;
    for (final brightness in Brightness.values) {
      final theme = viewerTheme(
        brightness,
        extensions: const [],
        scrollbarTheme: const ScrollbarThemeData(),
      );
      await tester.pumpWidget(MaterialApp(
        key: ValueKey(brightness),
        theme: theme,
        home: Scaffold(
          body: ActionIcon(
            message: 'Close',
            icon: Symbols.close,
            isClose: true,
            boxSize: 36,
            onTap: () => activations++,
          ),
        ),
      ));
      final button = find.byType(IconButton);
      final style = tester.widget<IconButton>(button).style!;
      expect(tester.getSize(button), const Size.square(36));
      expect(style.backgroundColor!.resolve({WidgetState.hovered}),
          theme.colorScheme.errorContainer);
      expect(style.foregroundColor!.resolve({WidgetState.hovered}),
          theme.colorScheme.onErrorContainer);
      final previous = activations;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(activations, previous + 1);
    }
  });

  testWidgets('keyboard layout previews are single selectable buttons', (
    tester,
  ) async {
    final choice = 'ISO'.obs;
    final requests = <String>[];
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KBLayoutTypeChooser(
              chosenType: choice,
              width: 360,
              height: 200,
              dividerWidth: 4,
              cb: (layout) async {
                requests.add(layout);
                return layout == 'Not ISO';
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final iso = find.widgetWithText(OutlinedButton, 'ISO');
      final notIso = find.widgetWithText(OutlinedButton, 'Not ISO');
      expect(find.byType(OutlinedButton), findsNWidgets(2));
      expect(
        tester.getSemantics(iso).flagsCollection.isSelected,
        ui.Tristate.isTrue,
      );
      expect(
        tester.getSemantics(notIso).flagsCollection.isSelected,
        ui.Tristate.isFalse,
      );
      final shape = tester.widget<OutlinedButton>(iso).style!.shape!;
      expect(shape.resolve({WidgetState.pressed}), viewerSmallShape);
      expect(
        shape.resolve({WidgetState.focused}),
        viewerToggleButtonShape.resolve({WidgetState.selected}),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(requests, ['Not ISO']);
      expect(choice.value, 'Not ISO');
      expect(
        tester.getSemantics(notIso).flagsCollection.isSelected,
        ui.Tristate.isTrue,
      );

      await tester.tap(iso);
      await tester.pumpAndSettle();
      expect(requests, ['Not ISO', 'ISO']);
      expect(choice.value, 'Not ISO');
    } finally {
      semantics.dispose();
    }
  });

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
        final (left, right) = direction == TextDirection.ltr
            ? (13, 122)
            : (38, 147);
        expect(painted, [for (var x = left; x < right; x++) x]);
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

  testWidgets('selection interpolates the variable icon axes', (tester) async {
    final progress = ValueNotifier(0.0);
    addTearDown(progress.dispose);
    const glyph = Icon(Symbols.settings);
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: ViewerSelectionIcon(
            position: progress,
            index: 1,
            child: glyph,
          ),
        ),
      ),
    );
    IconThemeData style() => IconTheme.of(tester.element(find.byWidget(glyph)));
    expect(style().fill, 0);
    progress.value = .5;
    await tester.pump();
    expect(style().fill, .5);
    expect(style().weight, 450);
    progress.value = 1;
    await tester.pump();
    expect(style().fill, 1);
    expect(style().weight, 500);
  });

  testWidgets('mobile destinations retain state through a redirected fade', (
    tester,
  ) async {
    final firstPaint = _PaintCounter();
    final secondPaint = _PaintCounter();
    final first = CustomPaint(
      key: const ValueKey('first'),
      painter: firstPaint,
    );
    final second = CustomPaint(
      key: const ValueKey('second'),
      painter: secondPaint,
    );
    Future<void> open(int index, {bool reduced = false}) => tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: AuroraSelection(
            index: index,
            builder: (_, position) => AuroraTabDeck(
              position: position,
              index: index,
              children: [first, second],
            ),
          ),
        ),
      ),
    );
    final firstFinder = find.byWidget(first);
    final secondFinder = find.byWidget(second);
    await open(0);
    final firstElement = tester.element(firstFinder);
    final rest = tester.getTopLeft(firstFinder);
    await open(1);
    expect(tester.getTopLeft(secondFinder).dx, lessThan(rest.dx));
    await tester.pump(const Duration(milliseconds: 80));
    final during = tester.getTopLeft(firstFinder);
    List<int?> opacityLayers() => tester.layers
        .whereType<OpacityLayer>()
        .map((layer) => layer.alpha)
        .toList();
    final opacity = opacityLayers();
    expect(opacity, hasLength(2));
    expect(firstPaint.count, 1);
    await open(0);
    expect(tester.getTopLeft(firstFinder), during);
    expect(opacityLayers(), opacity);
    await open(0, reduced: true);
    expect(tester.element(firstFinder), same(firstElement));
    expect(tester.getTopLeft(firstFinder), rest);
    expect(secondFinder, findsOneWidget);
    expect(opacityLayers(), isEmpty);
    expect(secondPaint.count, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('programmatic dismissal reverses an entering dialog', (
    tester,
  ) async {
    final key = OverlayKeyState();
    final manager = OverlayDialogManager()..setOverlayState(key);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final semantics = tester.ensureSemantics();
    var backgroundTaps = 0;
    Future<void> showOverlay({bool reduced = false}) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Overlay(key: key.key),
        ),
      ),
    );
    await showOverlay();
    final background = OverlayEntry(
      builder: (_) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          child: TextButton(
            onPressed: () => backgroundTaps++,
            child: const Text('Background action'),
          ),
        ),
      ),
    );
    key.state!.insert(background);
    addTearDown(() {
      background.remove();
      background.dispose();
    });
    final result = manager.show<int>(
      (_, close, _) => CustomAlertDialog(
        content: TextButton(
          autofocus: true,
          focusNode: focus,
          onPressed: close,
          child: const Text('Dialog body'),
        ),
      ),
      tag: 'test',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final findDialog = find.text('Dialog body');
    final entering = tester.getSize(findDialog);
    expect(tester.hasRunningAnimations, isTrue);
    expect(focus.hasFocus, isTrue);
    final dialogSemantics = find.semantics.byLabel('Dialog body');
    expect(dialogSemantics, findsOne);
    final backgroundAction = find.text('Background action');
    await tester.tap(backgroundAction, warnIfMissed: false);
    expect(backgroundTaps, 0);
    manager.dismissByTag('test');
    await tester.pump();
    expect(await result, isNull);
    expect(manager.existing('test'), isFalse);
    expect(tester.getSize(findDialog), entering);
    expect(focus.hasFocus, isFalse);
    expect(dialogSemantics, findsNothing);
    semantics.dispose();
    await tester.tap(backgroundAction);
    expect(backgroundTaps, 1);
    await showOverlay(reduced: true);
    await tester.pumpAndSettle();
    expect(findDialog, findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('replacing a tagged dialog keeps the new close callback', (
    tester,
  ) async {
    final key = OverlayKeyState();
    final manager = OverlayDialogManager()..setOverlayState(key);
    await tester.pumpWidget(MaterialApp(home: Overlay(key: key.key)));
    final first = manager.show<int>(
      (_, _, _) => const CustomAlertDialog(content: Text('First dialog')),
      tag: 'shared',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final second = manager.show<int>(
      (_, close, _) => CustomAlertDialog(
        content: TextButton(
          onPressed: () => close(42),
          child: const Text('OK'),
        ),
      ),
      tag: 'shared',
    );
    await tester.pumpAndSettle();
    expect(await first, isNull);
    expect(find.text('First dialog'), findsNothing);
    expect(manager.existing('shared'), isTrue);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(await second, 42);
    expect(manager.existing('shared'), isFalse);
    expect(find.text('OK'), findsNothing);
  });

  testWidgets('popup selection can dismiss a menu during entrance', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        home: Builder(
          builder: (current) {
            context = current;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    final result = popup.showMenu<int>(
      context: context,
      position: const RelativeRect.fromLTRB(40, 40, 0, 0),
      items: const [popup.PopupMenuItem(value: 42, child: Text('Select'))],
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    final label = find.text('Select');
    expect(
      find.ancestor(
        of: label,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Material &&
              widget.shape == viewerMenuShape &&
              widget.clipBehavior == Clip.antiAlias,
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: label,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Material &&
              widget.shape == viewerVerticalMenuItemShape(0, 1) &&
              widget.clipBehavior == Clip.antiAlias,
        ),
      ),
      findsOneWidget,
    );
    final render = tester.renderObject<RenderBox>(label);
    final before = render.getTransformTo(null);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.tap(label);
    await tester.pump();
    expect(render.getTransformTo(null), before);
    expect(await result, 42);
    await tester.pumpAndSettle();
    expect(label, findsNothing);
  });

  testWidgets(
    'popup button and pointer overlay clip their first and last rows',
    (tester) async {
      const items = <popup.PopupMenuEntry<int>>[
        popup.PopupMenuItem(value: 1, child: Text('First action')),
        popup.PopupMenuDivider(),
        popup.PopupMenuItem(value: 2, child: Text('Last action')),
      ];

      void checkShapes() {
        for (final (label, shape) in [
          ('First action', viewerVerticalMenuItemShape(0, 3)),
          ('Last action', viewerVerticalMenuItemShape(2, 3)),
        ]) {
          final text = find.text(label);
          for (final border in [viewerMenuShape, shape]) {
            expect(
              find.ancestor(
                of: text,
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is Material &&
                      widget.shape == border &&
                      widget.clipBehavior == Clip.antiAlias,
                ),
              ),
              findsOneWidget,
            );
          }
        }
      }

      int? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: popup.ViewerPopupMenuButton<int>(
              itemBuilder: (_) => items,
              onSelected: (value) => selected = value,
              icon: const Icon(Icons.more_vert),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(popup.ViewerPopupMenuButton<int>));
      await tester.pumpAndSettle();
      checkShapes();
      await tester.tap(find.text('Last action'));
      await tester.pumpAndSettle();
      expect(selected, 2);

      await tester.pumpWidget(
        const MaterialApp(
          home: Center(child: popup.PopupMenu<int>(items: items)),
        ),
      );
      checkShapes();
    },
  );

  testWidgets('submenu fits the viewport and supports keyboard and pointer', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          builder: (_, child) =>
              Directionality(textDirection: direction, child: child!),
          home: Builder(
            builder: (current) {
              context = current;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      final result = popup.showMenu<int>(
        context: context,
        position: direction == TextDirection.ltr
            ? const RelativeRect.fromLTRB(40, 40, 740, 540)
            : const RelativeRect.fromLTRB(740, 40, 40, 540),
        items: [
          PopupMenuChildrenItem<int>(
            itemBuilder: (_) => const [
              popup.PopupMenuItem(value: 42, child: Text('Select child')),
            ],
            child: const Text('Open submenu'),
          ),
        ],
      );
      await tester.pumpAndSettle();
      final parent = find.byType(PopupMenuChildrenItem<int>);
      final item = find.byType(popup.PopupMenuItem<int>);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(item, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(item, findsNothing);
      expect(parent, findsOneWidget);

      await tester.tap(parent);
      await tester.pumpAndSettle();
      final parentRect = tester.getRect(parent);
      final itemRect = tester.getRect(item);
      final viewport = tester.getRect(find.byType(Navigator));
      expect(itemRect.left, greaterThanOrEqualTo(viewport.left));
      expect(itemRect.right, lessThanOrEqualTo(viewport.right));
      if (direction == TextDirection.ltr) {
        expect(itemRect.left, greaterThanOrEqualTo(parentRect.right));
      } else {
        expect(itemRect.right, lessThanOrEqualTo(parentRect.left));
      }
      await tester.tap(item);
      await tester.pumpAndSettle();
      expect(await result, 42);
      expect(parent, findsNothing);
    }
  });

  testWidgets('vertical menu clips pointer and focus effects to rounded rows', (
    tester,
  ) async {
    final states = WidgetStatesController();
    addTearDown(states.dispose);
    final triggerFocus = FocusNode();
    addTearDown(triggerFocus.dispose);
    final firstItemFocus = FocusNode();
    addTearDown(firstItemFocus.dispose);
    var selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: Center(
            child: MenuAnchor(
              childFocusNode: triggerFocus,
              style: viewerVerticalMenuStyle,
              clipBehavior: Clip.antiAlias,
              menuChildren: [
                MenuItemButton(
                  style: viewerVerticalMenuItemStyle(0, 2),
                  autofocus: true,
                  focusNode: firstItemFocus,
                  child: const Text('Copy invitation'),
                  onPressed: () {},
                ),
                MenuItemButton(
                  style: viewerVerticalMenuItemStyle(1, 2),
                  statesController: states,
                  child: const Text('Copy direct address'),
                  onPressed: () => selected++,
                ),
              ],
              builder: (_, menu, _) => TextButton(
                focusNode: triggerFocus,
                onPressed: menu.open,
                child: const Text('Share'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(triggerFocus.hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(firstItemFocus.hasPrimaryFocus, isTrue);
    final item = find.widgetWithText(MenuItemButton, 'Copy direct address');
    final ink = find.descendant(of: item, matching: find.byType(InkWell));
    const rowShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(4),
        bottom: Radius.circular(12),
      ),
    );
    final mouse = await tester.createGesture(kind: ui.PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(item));
    await tester.pumpAndSettle();
    expect(states.value, contains(WidgetState.hovered));
    expect(tester.widget<InkWell>(ink).customBorder, rowShape);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(states.value, contains(WidgetState.focused));
    expect(tester.widget<InkWell>(ink).customBorder, rowShape);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(item, findsNothing);
    expect(triggerFocus.hasPrimaryFocus, isTrue);

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();

    await mouse.down(tester.getCenter(item));
    await tester.pumpAndSettle();
    expect(states.value, contains(WidgetState.pressed));
    expect(tester.widget<InkWell>(ink).customBorder, rowShape);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(selected, 1);
    expect(item, findsNothing);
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

  testWidgets(
    'display picker marks the active display and switches to another',
    (tester) async {
      RustViewerCore.initMock(api: _TranslationApi());
      addTearDown(RustViewerCore.dispose);
      final selections = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: viewerTheme(
            Brightness.light,
            extensions: const [],
            scrollbarTheme: const ScrollbarThemeData(),
          ),
          home: Scaffold(
            body: buildDisplayPicker(
              count: 2,
              selected: 0,
              onSelected: selections.add,
            ),
          ),
        ),
      );
      final buttons = find.byType(IconButton);
      expect(buttons, findsNWidgets(2));
      expect(tester.widget<IconButton>(buttons.first).isSelected, isTrue);
      expect(tester.widget<IconButton>(buttons.last).isSelected, isFalse);
      OutlinedBorder buttonShape(String label) {
        final surface = find
            .ancestor(of: find.text(label), matching: find.byType(Material))
            .first;
        return tester.widget<Material>(surface).shape! as OutlinedBorder;
      }

      expect(
        (buttonShape('1') as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(12),
      );
      expect(buttonShape('2'), isA<StadiumBorder>());
      await tester.tap(buttons.first);
      expect(selections, isEmpty);
      final press = await tester.startGesture(tester.getCenter(find.text('2')));
      await tester.pump(const Duration(milliseconds: 150));
      expect(
        buttonShape('2'),
        isA<RoundedRectangleBorder>().having(
          (shape) => shape.borderRadius,
          'border radius',
          viewerSmallShape.borderRadius,
        ),
      );
      await press.up();
      expect(selections, [1]);
    },
  );

  testWidgets('file action sheet clips to the shared shape across rebuilds', (
    tester,
  ) async {
    final theme = viewerTheme(
      Brightness.light,
      extensions: const [],
      scrollbarTheme: const ScrollbarThemeData(),
    );
    var cancels = 0;
    Future<void> showSheet(String text) => tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          bottomSheet: BottomSheetBody(
            leading: const Icon(Symbols.check),
            title: 'Selected',
            text: text,
            actions: const [
              IconButton(icon: Icon(Symbols.delete), onPressed: null),
            ],
            onCanceled: () => cancels++,
          ),
        ),
      ),
    );
    await showSheet('1 item');
    await showSheet('2 items');
    final cancel = find.byIcon(Symbols.cancel);
    expect(cancel, findsOneWidget);
    final material = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Material && widget.shape == theme.bottomSheetTheme.shape,
      ),
    );
    expect(material, findsOneWidget);
    expect(tester.widget<Material>(material).clipBehavior, Clip.antiAlias);
    await tester.tap(cancel);
    await tester.pump();
    expect(cancels, 1);
  });

  testWidgets('compact menu button opens at the same anchor by key and tap', (
    tester,
  ) async {
    final anchors = <RelativeRect>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: popup.ViewerMenuIconButton(
              tooltip: 'More',
              compact: true,
              onOpen: anchors.add,
            ),
          ),
        ),
      ),
    );
    final button = find.byType(IconButton);
    final bounds = tester.getRect(button);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.tap(button);

    expect(anchors, hasLength(2));
    expect(anchors.first.left, bounds.left);
    expect(anchors.first.top, bounds.bottom);
    expect(anchors.last, anchors.first);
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
      final notificationStyle = theme.textButtonTheme.style!.merge(
        flatButtonStyle,
      );
      expect(notificationStyle.shape!.resolve({}), const StadiumBorder());
      expect(
        notificationStyle.shape!.resolve({WidgetState.pressed}),
        viewerSmallShape,
      );
      expect(
        theme.textTheme.titleLarge?.fontFamilyFallback,
        containsAll(viewerFontFallback),
      );
    }
  });
}

class _PaintCounter extends CustomPainter {
  int count = 0;

  @override
  void paint(Canvas canvas, Size size) {
    count++;
  }

  @override
  bool shouldRepaint(_PaintCounter oldDelegate) => false;
}
