import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart'
    show ExternalLibrary;
import 'package:flutter_test/flutter_test.dart';
import 'package:rustviewer/common.dart';
import 'package:rustviewer/common/widgets/address_book.dart';
import 'package:rustviewer/common/widgets/peers_view.dart';
import 'package:rustviewer/consts.dart';
import 'package:rustviewer/models/ab_model.dart';
import 'package:rustviewer/models/peer_model.dart';
import 'package:rustviewer/models/state_model.dart';
import 'package:rustviewer/native/bridge/frb_generated.dart';

void main() {
  final core = Platform.environment['RUSTVIEWER_TEST_CORE'];

  testWidgets('address book tags wrap, scroll, and remain selectable', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await RustViewerCore.init(externalLibrary: ExternalLibrary.open(core!));
      isTest = true;
      desktopType = DesktopType.cm;
      await initGlobalFFI();
    });
    addTearDown(RustViewerCore.dispose);
    gFFI.userModel.userName.value = 'tag-test';
    final model = gFFI.abModel;
    final addressBook = LegacyAb();
    model.legacyMode.value = true;
    model.addressbooks[addressBook.name()] = addressBook;
    model.currentName.value = addressBook.name();
    const firstLabel = 'Label 0 with a long name';
    final longLabel = 'Longest ${'label ' * 30}';
    model.currentAbTags.value = [
      for (var index = 0; index < 59; index++) 'Label $index with a long name',
      longLabel,
    ];
    final taggedPeer = Peer.fromJson({
      'id': '123456',
      'tags': [firstLabel],
    });
    final untaggedPeer = Peer.fromJson({'id': '654321'});

    for (final portrait in [true, false]) {
      stateGlobal.isPortrait.value = portrait;
      model.sortTags.value = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: MyTheme.lightTheme,
          home: const Scaffold(
            body: Center(
              child: SizedBox(width: 410, height: 510, child: AddressBook()),
            ),
          ),
        ),
      );
      await tester.pump();
      final tags = find.byType(AddressBookTag);
      final scrolling = find.ancestor(
        of: tags.first,
        matching: find.byType(Scrollable),
      );
      final first = find.text(firstLabel);
      final second = find.text('Label 1 with a long name');
      expect(
        tester.getTopLeft(second).dy,
        greaterThan(tester.getTopLeft(first).dy),
      );
      await tester.tap(first);
      expect(model.selectedTags, contains(firstLabel));
      final peersView = tester.widget<AddressBookPeersView>(
        find.byType(AddressBookPeersView),
      );
      expect(peersView.peerFilter!(taggedPeer), isTrue);
      expect(peersView.peerFilter!(untaggedPeer), isFalse);
      model.selectedTags.clear();

      await tester.longPress(first);
      await tester.pumpAndSettle();
      expect(find.text(translate('Rename')), findsOneWidget);
      expect(find.text(translate('Change Color')), findsOneWidget);
      expect(find.text(translate('Delete')), findsOneWidget);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pop();
      await tester.pumpAndSettle();

      model.sortTags.value = true;
      await tester.pumpAndSettle();
      expect(
        tester.widgetList<AddressBookTag>(tags).take(4).map((tag) => tag.name),
        [
          kUntagged,
          firstLabel,
          'Label 1 with a long name',
          'Label 10 with a long name',
        ],
      );
      final position = tester.state<ScrollableState>(scrolling.first).position;
      expect(position.maxScrollExtent, greaterThan(0));
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      final last = find.text(longLabel);
      expect(
        tester.getRect(scrolling.first).contains(tester.getCenter(last)),
        isTrue,
      );
      expect(
        tester.renderObject<RenderParagraph>(last).didExceedMaxLines,
        isTrue,
      );
      await tester.tap(last);
      expect(model.selectedTags, contains(longLabel));
      model.selectedTags.clear();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  }, skip: core == null);
}
