import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart'
    show ExternalLibrary;
import 'package:flutter_test/flutter_test.dart';
import 'package:rustviewer/common.dart';
import 'package:rustviewer/common/viewer_symbols.dart';
import 'package:rustviewer/common/widgets/chat_page.dart';
import 'package:rustviewer/models/chat_model.dart';
import 'package:rustviewer/native/bridge/frb_generated.dart';

void main() {
  final core = Platform.environment['RUSTVIEWER_TEST_CORE'];

  testWidgets('chat input tracks the keyboard and the message list scrolls', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await RustViewerCore.init(externalLibrary: ExternalLibrary.open(core!));
      isTest = true;
      desktopType = DesktopType.cm;
      await initGlobalFFI();
    });
    addTearDown(RustViewerCore.dispose);
    final chat = gFFI.chatModel;
    final peer = ChatUser(id: 'peer', firstName: 'Peer');
    chat.messages[chat.currentKey] = MessageBody(peer, [
      for (var index = 0; index < 50; index++)
        ChatMessage(
          user: peer,
          createdAt: DateTime.utc(2026, 1, 1, 12, 0, 50 - index),
          text: 'Message $index',
        ),
    ]);

    Future<void> showChat(double keyboardHeight) => tester.pumpWidget(
      MaterialApp(
        theme: MyTheme.lightTheme,
        home: MediaQuery(
          data: MediaQueryData(
            size: tester.view.physicalSize / tester.view.devicePixelRatio,
            viewPadding: const EdgeInsets.only(bottom: 24),
            padding: EdgeInsets.only(bottom: keyboardHeight == 0 ? 24 : 0),
            viewInsets: EdgeInsets.only(bottom: keyboardHeight),
          ),
          child: Scaffold(body: ChatPage()),
        ),
      ),
    );

    await showChat(0);
    final input = find.byType(EditableText);
    final restingBottom = tester.getBottomLeft(input).dy;
    await tester.enterText(input, 'Reply');
    await tester.pump();
    expect(find.byIcon(Symbols.send).hitTestable(), findsOneWidget);
    await showChat(200);
    await tester.pumpAndSettle();
    // The open keyboard replaces the 24 px safe area with the 8 px minimum.
    expect(
      tester.getBottomLeft(input).dy,
      closeTo(restingBottom - 200 + 16, 1),
    );
    expect(chat.textController.text, 'Reply');

    final messages = find.byType(ListView).first;
    await tester.drag(messages, const Offset(0, 260));
    await tester.pumpAndSettle();
    expect(find.byIcon(Symbols.arrow_downward).hitTestable(), findsOneWidget);
    await tester.tap(find.byIcon(Symbols.arrow_downward));
    await tester.pumpAndSettle();
    expect(find.text('Message 0').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, skip: core == null);
}
