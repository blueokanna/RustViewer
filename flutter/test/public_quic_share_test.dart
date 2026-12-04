import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustviewer/common/widgets/share_device_button.dart';
import 'package:rustviewer/native/bridge/frb_generated.dart';

const _peerId = '12D3KooWQK1wnefoLrcVHbbnf5tLzbopUd3K3bFAoJpA7YJgL5pV';
const _localQuicAddress = '/ip4/192.168.1.10/udp/21118/quic-v1/p2p/$_peerId';
const _localTcpAddress = '/ip6/fd00::10/tcp/21118/p2p/$_peerId';
const _localInvitation = 'RV2_192.168.1.10_21118_$_peerId';
const _localTcpInvitation = 'RV2_fd00--10_21118_$_peerId';
const _publicInvitation = 'RV2_203.0.113.10_30000+2001-db8--10_21118_$_peerId';
const _ipv6Invitation = 'RV2_2001-db8--10_21118+2001-db8--20_21118_$_peerId';
const _forwardedInvitation = 'RV2_203.0.113.10_30000_$_peerId';
const _internetLabel = 'Share internet invitation';
const _ipv6Label = 'Share IPv6-only invitation';
const _forwardedLabel = 'Share forwarded UDP address';

class _ShareApi extends Fake implements RustViewerCoreApi {
  var publicResult = Completer<String>();
  String ipv6Result = '';
  String localAddresses = _localQuicAddress;

  @override
  Future<String> crateFlutterFfiMainGetCommon({required String key}) {
    if (key == 'public-ipv6-quic-invitation') return Future.value(ipv6Result);
    expect(key, 'public-quic-invitation');
    return publicResult.future;
  }

  @override
  Future<String> crateFlutterFfiMainGetDirectQuicAddresses() async =>
      localAddresses;

  @override
  String crateFlutterFfiMainImportPeerAddress({required String address}) =>
      switch (address) {
        _localQuicAddress => _localInvitation,
        _localTcpAddress => _localTcpInvitation,
        '/ip4/203.0.113.10/udp/30000/quic-v1/p2p/$_peerId' =>
          _forwardedInvitation,
        '/ip6/2001:db8::10/udp/30000/quic-v1/p2p/$_peerId' =>
          'RV2_2001-db8--10_30000_$_peerId',
        _ => '',
      };

  @override
  String crateFlutterFfiTranslate({
    required String name,
    required String locale,
  }) => name;
}

void main() {
  testWidgets(
    'internet sharing copies the generated routes and preserves LAN sharing',
    (tester) async {
      final api = _ShareApi();
      RustViewerCore.initMock(api: api);
      addTearDown(RustViewerCore.dispose);
      final messenger = tester.binding.defaultBinaryMessenger;
      String? copied;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: DirectQuicShareTile())),
      );
      Future<void> selectShareAction(String action) async {
        await tester.tap(find.byTooltip('Share'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(action));
        await tester.pump();
      }

      await selectShareAction(_internetLabel);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      final copy = find.widgetWithText(FilledButton, 'Copy to clipboard');
      expect(copy, findsNothing);
      api.publicResult.complete(_publicInvitation);
      await tester.pumpAndSettle();
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(copied, _publicInvitation);

      api.publicResult = Completer<String>()..complete('');
      await selectShareAction(_internetLabel);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('No public QUIC address found'),
        findsOneWidget,
      );
      expect(copy, findsNothing);
      expect(copied, _publicInvitation);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await selectShareAction(_ipv6Label);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('No public IPv6 address found'),
        findsOneWidget,
      );
      expect(copy, findsNothing);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      api.ipv6Result = _ipv6Invitation;
      await selectShareAction(_ipv6Label);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Both devices need IPv6 connectivity'),
        findsOneWidget,
      );
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(copied, _ipv6Invitation);

      await selectShareAction('Share local invitation');
      await tester.pumpAndSettle();
      expect(copied, _localInvitation);

      api.localAddresses = '$_localQuicAddress\n$_localTcpAddress';
      await selectShareAction(_forwardedLabel);
      await tester.pumpAndSettle();
      final ip = find.byType(TextFormField).first;
      final port = find.byType(TextFormField).last;
      expect(tester.widget<TextFormField>(port).initialValue, '21118');
      await tester.enterText(port, '65536');
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(find.text('Invalid port'), findsOneWidget);
      expect(copied, _localInvitation);

      await tester.enterText(port, '30000');
      await tester.enterText(ip, '192.168.1.10');
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(
        find.text('Enter the external IP address for UDP forwarding.'),
        findsOneWidget,
      );

      await tester.enterText(ip, '[2001:db8::10]');
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(
        find.text('The receiver has no available IPv6 address.'),
        findsOneWidget,
      );
      expect(copied, _localInvitation);

      await tester.enterText(ip, '203.0.113.10');
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(copied, _forwardedInvitation);

      api.localAddresses = _localTcpAddress;
      await selectShareAction('Share local invitation');
      await tester.pumpAndSettle();
      expect(copied, _localTcpInvitation);

      await selectShareAction(_forwardedLabel);
      await tester.pumpAndSettle();
      expect(copy, findsNothing);
      expect(find.byType(TextFormField), findsNothing);
      expect(copied, _localTcpInvitation);
      expect(tester.takeException(), isNull);
    },
  );
}
