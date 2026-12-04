import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:rustviewer/common.dart';
import 'package:rustviewer/common/viewer_theme.dart';
import 'package:rustviewer/desktop/pages/connection_page.dart';
import 'package:rustviewer/native/bridge/frb_generated.dart';

const _invitation =
    'RV2_203.0.113.10_30000+2001-db8--10_21118_'
    '12D3KooWQK1wnefoLrcVHbbnf5tLzbopUd3K3bFAoJpA7YJgL5pV';

class _ConnectionApi extends Fake implements RustViewerCoreApi {
  final submitted = <String>[];

  @override
  bool crateFlutterFfiIsOutgoingOnly() => false;
  @override
  bool crateFlutterFfiIsIncomingOnly() => false;
  @override
  bool crateFlutterFfiMainIsOptionFixed({required String key}) => false;
  @override
  String crateFlutterFfiGetLocalFlutterOption({required String k}) => '';
  @override
  String crateFlutterFfiMainGetBuildinOption({required String key}) => '';
  @override
  String crateFlutterFfiMainGetLocalOption({required String key}) => '';
  @override
  Future<String> crateFlutterFfiMainGetLastRemoteId() async => '';
  @override
  Future<String> crateFlutterFfiMainGetConnectStatus() async =>
      '{"status_num":1}';
  @override
  Future<void> crateFlutterFfiMainLoadRecentPeers() async {}
  @override
  Future<void> crateFlutterFfiMainLoadFavPeers() async {}
  @override
  Future<void> crateFlutterFfiSetLocalFlutterOption({
    required String k,
    required String v,
  }) async {}
  @override
  String crateFlutterFfiTranslate({
    required String name,
    required String locale,
  }) => name;

  @override
  String crateFlutterFfiMainImportPeerAddress({required String address}) {
    submitted.add(address);
    // Observe the real connection action without starting a native window.
    return '';
  }
}

void main() {
  testWidgets(
    'compact desktop direct connection panel supports paste, submit and navigation',
    (tester) async {
      final api = _ConnectionApi();
      RustViewerCore.initMock(api: api);
      addTearDown(RustViewerCore.dispose);
      final wasTest = isTest;
      isTest = true;
      addTearDown(() => isTest = wasTest);
      await initGlobalFFI();
      Get.put(false.obs, tag: 'stop-service');
      addTearDown(() => Get.delete<RxBool>(tag: 'stop-service', force: true));

      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.getData')
          return {'text': '  $_invitation\n'};
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: viewerTheme(
            Brightness.light,
            extensions: const [],
            scrollbarTheme: const ScrollbarThemeData(),
          ),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 420,
                height: 380,
                child: ChangeNotifierProvider.value(
                  value: gFFI.peerTabModel,
                  child: const ConnectionPage(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final field = find.widgetWithText(TextField, 'Remote invitation');
      expect(field.hitTestable(), findsOneWidget);
      expect(find.text('Direct sharing is ready'), findsOneWidget);

      await tester.tap(find.byTooltip('Paste'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(field).controller!.text, _invitation);
      await tester.tap(find.widgetWithText(FilledButton, 'Connect'));
      await tester.pumpAndSettle();
      expect(api.submitted, [_invitation]);

      await tester.tap(find.byTooltip('Show menu'));
      await tester.pumpAndSettle();
      for (final label in [
        'Transfer file',
        'View camera',
        'Terminal (beta)',
        'TCP tunneling',
      ]) {
        expect(find.text(label).hitTestable(), findsOneWidget);
      }
      await tester.tap(find.text('Transfer file'));
      await tester.pumpAndSettle();
      expect(api.submitted, [_invitation, _invitation]);

      await tester.tap(find.byTooltip('Favorites'));
      await tester.pumpAndSettle();
      expect(gFFI.peerTabModel.currentTab, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
