import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart'
    show ExternalLibrary;
import 'package:flutter_test/flutter_test.dart';
import 'package:rustviewer/common/viewer_theme.dart';
import 'package:rustviewer/common/widgets/autocomplete.dart';
import 'package:rustviewer/models/peer_model.dart';
import 'package:rustviewer/native/bridge/frb_generated.dart';

Peer _peer({
  required String id,
  String alias = '',
  String username = '',
  String hostname = '',
  bool online = false,
}) {
  final peer = Peer(
    id: id,
    username: username,
    hostname: hostname,
    alias: alias,
    platform: '',
    tags: [],
    hash: '',
    password: '',
    forceAlwaysRelay: false,
    rdpPort: '',
    rdpUsername: '',
    loginName: '',
    device_group_name: '',
    note: '',
  );
  peer.online = online;
  return peer;
}

void main() {
  final core = Platform.environment['RUSTVIEWER_TEST_CORE'];
  testWidgets('peer suggestions show the keyboard highlight and select a peer',
      (tester) async {
    await tester.runAsync(() async {
      await RustViewerCore.init(externalLibrary: ExternalLibrary.open(core!));
    });
    addTearDown(RustViewerCore.dispose);
    final theme = viewerTheme(
      Brightness.dark,
      extensions: const [],
      scrollbarTheme: const ScrollbarThemeData(),
    );
    final peers = [_peer(id: '1010'), _peer(id: '2020')];
    Peer? selected;
    await tester.pumpWidget(MaterialApp(
      theme: theme,
      home: Scaffold(
        body: RawAutocomplete<Peer>(
          displayStringForOption: (peer) => peer.id,
          optionsBuilder: (value) => value.text.isEmpty ? [] : peers,
          onSelected: (peer) => selected = peer,
          fieldViewBuilder: (_, controller, focusNode, onSubmitted) => TextField(
            controller: controller,
            focusNode: focusNode,
            onSubmitted: (_) => onSubmitted(),
          ),
          optionsViewBuilder: (_, onSelected, options) => PeerAutocompleteMenu(
            options: options,
            onSelected: onSelected,
            loading: false,
          ),
        ),
      ),
    ));

    await tester.enterText(find.byType(TextField), '0');
    await tester.pumpAndSettle();
    final highlight = find.byWidgetPredicate((widget) =>
        widget is Material &&
        widget.color == theme.colorScheme.secondaryContainer);
    expect(find.descendant(of: highlight, matching: find.text('1 010')),
        findsOneWidget);
    expect(tester.widget<Material>(highlight).shape,
        viewerVerticalMenuItemShape(0, 2));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.descendant(of: highlight, matching: find.text('2 020')),
        findsOneWidget);
    expect(tester.widget<Material>(highlight).shape,
        viewerVerticalMenuItemShape(1, 2));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(selected, same(peers[1]));
    expect(find.byType(PeerAutocompleteMenu), findsNothing);
  }, skip: core == null);

  test('merged autocomplete peers keep address book metadata and online state',
      () {
    final peers = mergeAutocompletePeers(
      addressBookPeers: [
        _peer(id: '123456789', alias: 'Office PC', username: 'ab-user'),
      ],
      lanPeers: [
        _peer(id: '123456789', username: 'lan-user', online: true),
      ],
    );

    expect(peers, hasLength(1));
    expect(peers.single.id, '123456789');
    expect(peers.single.alias, 'Office PC');
    expect(peers.single.username, 'ab-user');
    expect(peers.single.online, isTrue);
  });

  test('peer copies preserve online state', () {
    final peer = _peer(id: '987654321', online: true);

    expect(Peer.copy(peer).online, isTrue);
  });

  test('online callbacks update autocomplete-only peers', () {
    final peers = mergeAutocompletePeers(restRecentPeerIds: ['112233445']);

    final changed = updateAutocompletePeerOnlineStates(
      peers,
      onlines: {'112233445'},
      offlines: {},
    );

    expect(changed, isTrue);
    expect(peers.single.online, isTrue);
  });

  test('online query ids are deduplicated and limited', () {
    final peers = List.generate(
      25,
      (index) => _peer(id: index.toString()),
    )..insert(1, _peer(id: '0'));

    final ids = autocompleteOnlineQueryIds(peers, limit: 20);

    expect(ids, hasLength(20));
    expect(ids.first, '0');
    expect(ids.where((id) => id == '0'), hasLength(1));
    expect(ids.last, '19');
  });

  test('empty online query ids cancel pending debounce', () async {
    final queriedIds = <List<String>>[];
    final loader = AllPeersLoader(
      queryOnlines: (ids) async {
        queriedIds.add(ids);
      },
      queryOnlineDebounce: Duration(milliseconds: 1),
    );

    loader.queryOnlines([_peer(id: '123456789')]);
    loader.queryOnlines([]);
    await Future.delayed(Duration(milliseconds: 2));

    expect(queriedIds, isEmpty);
  });

  test('failed online query enqueue does not suppress retry', () async {
    var queryCount = 0;
    final loader = AllPeersLoader(
      queryOnlines: (ids) {
        queryCount += 1;
        return Future<void>.error(Exception('queue full'));
      },
      queryOnlineDebounce: Duration(milliseconds: 1),
    );

    loader.queryOnlines([_peer(id: '123456789')]);
    await Future.delayed(Duration(milliseconds: 2));

    loader.queryOnlines([_peer(id: '123456789')]);
    await Future.delayed(Duration(milliseconds: 2));

    expect(queryCount, 2);
  });

  test('online callback updates currently displayed options', () async {
    final loader = AllPeersLoader(
      queryOnlines: (ids) async {},
      queryOnlineDebounce: Duration(milliseconds: 1),
    );
    final displayedOptions = [_peer(id: '123456789')];

    loader.queryOnlines(displayedOptions);
    loader.updateOnlineStateForTesting({
      'onlines': '123456789',
      'offlines': '',
    });

    expect(displayedOptions.single.online, isTrue);
    await Future.delayed(Duration(milliseconds: 2));
  });

  test('cached online callback state is reapplied after peers merge', () {
    final loader = AllPeersLoader();
    loader.updateOnlineStateForTesting({
      'onlines': '123456789',
      'offlines': '',
    });

    final mergedPeers = [_peer(id: '123456789')];
    loader.applyLastOnlineStateForTesting(mergedPeers);

    expect(mergedPeers.single.online, isTrue);
  });
}
