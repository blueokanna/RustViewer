import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustviewer/common/viewer_symbols.dart';
import 'package:rustviewer/mobile/widgets/session_toolbar.dart';
import 'package:rustviewer/native/bridge/frb_generated.dart';

class _ToolbarApi extends Fake implements RustViewerCoreApi {
  @override
  String crateFlutterFfiTranslate({
    required String name,
    required String locale,
  }) => name;
}

void main() {
  testWidgets(
    'mobile session actions scroll in compact view and remain reachable',
    (tester) async {
      RustViewerCore.initMock(api: _ToolbarApi());
      addTearDown(RustViewerCore.dispose);
      var more = 0;
      var closes = 0;
      var hides = 0;
      final toolbar = SessionToolbar(
        actions: [
          for (var index = 0; index < 5; index++)
            IconButton(icon: const Icon(Symbols.tv), onPressed: () {}),
          IconButton(
            tooltip: 'More actions',
            icon: const Icon(Symbols.more_vert),
            onPressed: () => more++,
          ),
        ],
        onHide: () => hides++,
        onDisconnect: () => closes++,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 280,
              child: Scaffold(bottomNavigationBar: toolbar),
            ),
          ),
        ),
      );
      final action = find.byTooltip('More actions');
      expect(action.hitTestable(), findsNothing);
      await tester.tap(find.byTooltip('Disconnect'));
      await tester.tap(find.byTooltip('Hide toolbar'));
      expect((closes, hides), (1, 1));
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(-260, 0),
      );
      await tester.pumpAndSettle();
      await tester.tap(action.hitTestable());
      expect(more, 1);

      await tester.pumpWidget(
        MaterialApp(home: Scaffold(bottomNavigationBar: toolbar)),
      );
      await tester.pumpAndSettle();
      expect(action.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
