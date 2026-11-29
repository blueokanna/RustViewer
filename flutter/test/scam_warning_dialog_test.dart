import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustviewer/common/viewer_theme.dart';
import 'package:rustviewer/mobile/pages/server_page.dart';
import 'package:rustviewer/models/server_model.dart';
import 'package:rustviewer/native/bridge/frb_generated.dart';

class _CoreApi extends Fake implements RustViewerCoreApi {
  final options = <String, String>{};

  @override
  bool crateFlutterFfiIsCustomClient() => false;

  @override
  String crateFlutterFfiTranslate({
    required String name,
    required String locale,
  }) => switch (name) {
    'scam_title' => 'You May Be Being SCAMMED!',
    'scam_text1' =>
      "If you are on the phone with someone you DON'T know AND TRUST who has "
          'asked you to use RustViewer and start the service, do not proceed '
          'and hang up immediately.',
    'scam_text2' =>
      'They are likely a scammer trying to steal your money or other private '
          'information.',
    _ => name,
  };

  @override
  Future<void> crateFlutterFfiMainSetLocalOption({
    required String key,
    required String value,
  }) async {
    options[key] = value;
  }
}

class _ServerModel extends Fake implements ServerModel {
  int serviceToggles = 0;

  @override
  Future<void> toggleService() async {
    serviceToggles++;
  }
}

void main() {
  testWidgets(
    'service warning keeps the confirmation gate in a narrow dialog',
    (tester) async {
      final api = _CoreApi();
      final server = _ServerModel();
      RustViewerCore.initMock(api: api);
      addTearDown(RustViewerCore.dispose);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 360);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: viewerTheme(
            Brightness.light,
            extensions: const [],
            scrollbarTheme: const ScrollbarThemeData(),
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return TextButton(
                  onPressed: () => showScamWarning(context, server),
                  child: const Text('Start service'),
                );
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Start service'));
      await tester.pumpAndSettle();

      final agree = find.byType(FilledButton);
      expect(tester.widget<FilledButton>(agree).onPressed, isNull);
      expect(find.text('I Agree (12s)'), findsOneWidget);
      final surfaces = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(Material),
      );
      expect(
        tester.widgetList<Material>(surfaces).map((surface) => surface.shape),
        contains(viewerPanelShape),
      );

      final skip = find.byType(CheckboxListTile);
      final dialogScroll = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(Scrollable),
      );
      expect(
        tester.state<ScrollableState>(dialogScroll).position.maxScrollExtent,
        greaterThan(0),
      );
      await tester.ensureVisible(skip);
      await tester.tap(skip);
      await tester.pump(const Duration(seconds: 11));
      expect(tester.widget<FilledButton>(agree).onPressed, isNull);
      expect(server.serviceToggles, 0);
      expect(api.options, isEmpty);

      await tester.pump(const Duration(seconds: 1));
      await tester.tap(agree);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(server.serviceToggles, 1);
      expect(api.options['show-scam-warning'], 'N');
      expect(tester.takeException(), isNull);
    },
  );
}
