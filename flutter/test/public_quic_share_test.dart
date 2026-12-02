import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rustviewer/common/formatter/id_formatter.dart';
import 'package:rustviewer/common/widgets/share_device_button.dart';
import 'package:rustviewer/native/bridge/frb_generated.dart';

const _peerId = '12D3KooWQK1wnefoLrcVHbbnf5tLzbopUd3K3bFAoJpA7YJgL5pV';
const _ipv4Invitation = 'RV2_203.0.113.10_30000_$_peerId';
const _ipv6Invitation = 'RV2_2001-db8--10_21118_$_peerId';

class _ShareApi extends Fake implements RustViewerCoreApi {
  bool hasIpv6 = false;

  @override
  Future<String> crateFlutterFfiMainGetDirectQuicAddresses() async =>
      '/ip4/192.168.1.10/udp/21118/quic-v1/p2p/$_peerId'
      '${hasIpv6 ? '\n/ip6/2001:db8::10/udp/21118/quic-v1/p2p/$_peerId' : ''}';

  @override
  String crateFlutterFfiMainImportPeerAddress({required String address}) =>
      switch (address) {
        '/ip4/203.0.113.10/udp/30000/quic-v1/p2p/$_peerId' => _ipv4Invitation,
        '/ip6/2001:db8::10/udp/21118/quic-v1/p2p/$_peerId' => _ipv6Invitation,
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
    'public QUIC share pins the receiver identity and forwarded port',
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
      addTearDown(() {
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      });

      final controller = IDTextEditingController(text: '123456789');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ShareDeviceButton(controller: controller)),
        ),
      );
      Future<void> openShareDialog() async {
        await tester.tap(find.byTooltip('Share'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Share public QUIC address'));
        await tester.pumpAndSettle();
      }

      await openShareDialog();

      final ip = find.byType(TextField).first;
      final port = find.byType(TextField).last;
      final copy = find.widgetWithText(FilledButton, 'Copy to clipboard');
      expect(tester.widget<TextField>(port).controller!.text, '21118');
      await tester.enterText(port, '65536');
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(find.text('Invalid port'), findsOneWidget);
      expect(copied, isNull);

      await tester.enterText(port, '30000');
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(find.text('Invalid IP'), findsOneWidget);
      expect(copied, isNull);

      await tester.enterText(ip, '203.0.113.10');
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(copied, _ipv4Invitation);
      expect(find.byType(AlertDialog), findsNothing);

      await openShareDialog();
      await tester.enterText(ip, '[2001:db8::10]');
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(
        find.text('The receiver has no available IPv6 address.'),
        findsOneWidget,
      );
      expect(copied, _ipv4Invitation);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      api.hasIpv6 = true;
      await openShareDialog();
      await tester.enterText(ip, '[2001:db8::10]');
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(copied, _ipv6Invitation);
      expect(find.byType(AlertDialog), findsNothing);
    },
  );
}
