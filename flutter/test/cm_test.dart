import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rustviewer/common.dart';
import 'package:rustviewer/common/viewer_theme.dart';
import 'package:rustviewer/desktop/pages/server_page.dart';
import 'package:rustviewer/mobile/pages/server_page.dart' as mobile;
import 'package:rustviewer/models/server_model.dart';
import 'package:rustviewer/native/bridge/frb_generated.dart';

import 'cm_demo.dart' as cm_demo;

class _ConnectionManagerApi extends Fake implements RustViewerCoreApi {
  @override
  bool crateFlutterFfiCmCanElevate() => false;

  @override
  String crateFlutterFfiGetLocalFlutterOption({required String k}) => '';

  @override
  bool crateFlutterFfiIsDisableAb() => true;

  @override
  bool crateFlutterFfiIsDisableGroupPanel() => true;

  @override
  String crateFlutterFfiMainGetBuildinOption({required String key}) => '';

  @override
  String crateFlutterFfiMainGetLocalOption({required String key}) => '';

  @override
  String crateFlutterFfiMainSupportedPrivacyModeImpls() => '[]';

  @override
  String crateFlutterFfiTranslate({
    required String name,
    required String locale,
  }) => switch (name) {
    'Request access to your device' => 'Запрос доступа к вашему устройству',
    'Stop voice call' => 'Завершить голосовой вызов',
    'Switch Sides' => 'Переключить стороны',
    _ => name,
  };
}

void main() {
  test('connection manager demo clients match the current Client API', () {
    expect(cm_demo.testClients, hasLength(4));
    expect(cm_demo.testClients.map((client) => client.name), [
      'UserAAAAAA',
      'UserBBBBB',
      'UserC',
      'UserDDDDDDDDDDDd',
    ]);
    expect(
      cm_demo.testClients.every(
        (client) => client.keyboard && !client.clipboard && !client.audio,
      ),
      isTrue,
    );
  });

  testWidgets('short connection cards keep session actions reachable', (
    tester,
  ) async {
    RustViewerCore.initMock(api: _ConnectionManagerApi());
    addTearDown(RustViewerCore.dispose);
    final wasTest = isTest;
    isTest = true;
    addTearDown(() => isTest = wasTest);
    await initGlobalFFI();
    final client = Client(
      1,
      false,
      false,
      false,
      'Test peer',
      '123123123',
      false,
      false,
      false,
    );

    Future<void> showCard(double height) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 260,
              height: height,
              child: MediaQuery(
                data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
                child: ChangeNotifierProvider.value(
                  value: gFFI.serverModel,
                  child: buildConnectionCard(client),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await showCard(185);
    final accept = find.widgetWithText(FilledButton, 'Accept').hitTestable();
    expect(accept, findsOneWidget);
    expect(
      find.widgetWithText(OutlinedButton, 'Cancel').hitTestable(),
      findsOneWidget,
    );
    final acceptPosition = tester.getCenter(accept);
    final requestDetails = find.byType(SingleChildScrollView).first;
    await tester.drag(requestDetails, const Offset(0, -180));
    await tester.pumpAndSettle();
    expect(find.text('Permissions').hitTestable(), findsOneWidget);
    expect(tester.getCenter(accept), acceptPosition);

    client.authorized = true;
    client.inVoiceCall = true;
    client.fromSwitch = true;
    await showCard(130);
    expect(
      find.widgetWithText(FilledButton, 'Disconnect').hitTestable(),
      findsOneWidget,
    );
    final sessionActions = find.byType(SingleChildScrollView).last;
    for (final action in ['Switch Sides', 'Stop voice call']) {
      final label = find.text(translate(action));
      final viewportCenter = tester.getCenter(sessionActions).dy;
      await tester.drag(
        sessionActions,
        Offset(0, viewportCenter - tester.getCenter(label).dy),
      );
      await tester.pumpAndSettle();
      expect(label.hitTestable(), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'narrow mobile receiver cards keep approval and session actions reachable',
    (tester) async {
      RustViewerCore.initMock(api: _ConnectionManagerApi());
      addTearDown(RustViewerCore.dispose);
      final wasTest = isTest;
      isTest = true;
      addTearDown(() => isTest = wasTest);
      await initGlobalFFI();
      final server = gFFI.serverModel;
      final client = Client(
        1,
        false,
        false,
        false,
        'Test peer',
        '123123123',
        false,
        false,
        false,
      );
      server.clients.add(client);
      addTearDown(() => server.clients.remove(client));

      Future<void> showCard() => tester.pumpWidget(
        MaterialApp(
          theme: viewerTheme(
            Brightness.light,
            extensions: const [],
            scrollbarTheme: const ScrollbarThemeData(),
          ),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 260,
                child: MediaQuery(
                  data: const MediaQueryData(textScaler: TextScaler.linear(2)),
                  child: ChangeNotifierProvider.value(
                    value: server,
                    child: SingleChildScrollView(
                      key: ValueKey(client.authorized),
                      child: const mobile.ConnectionManager(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      Future<void> expectReachable(Finder label) async {
        expect(label, findsOneWidget);
        await tester.ensureVisible(label);
        await tester.pumpAndSettle();
        expect(label.hitTestable(), findsOneWidget);
      }

      await showCard();
      await expectReachable(find.text('Accept'));
      await expectReachable(find.text('Dismiss'));
      expect(tester.takeException(), isNull);

      client.authorized = true;
      client.inVoiceCall = true;
      await showCard();
      await expectReachable(find.byTooltip('Chat'));
      await expectReachable(find.text('Disconnect'));
      await expectReachable(find.text('Stop'));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
