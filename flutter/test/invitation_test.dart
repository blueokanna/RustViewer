import 'package:flutter_test/flutter_test.dart';
import 'package:rustviewer/web/invitation.dart';

void main() {
  test('browser invitations use the RV1 wire format shared with Rust', () {
    const invitation = 'RV1:CwkCaWQJCWRlc2stMDA0Mv8=';
    expect(makePeerInvitation('desk-0042'), invitation);
    expect(importPeerAddress(invitation), 'desk-0042');
    expect(importPeerAddress(invitation.replaceAll('=', '')), isEmpty);
    expect(importPeerAddress(invitation.replaceAll('=', '%3D')), isEmpty);
    for (final size in [250, 251, 253]) {
      final id = 'a' * size;
      expect(importPeerAddress(makePeerInvitation(id)), id);
    }
    expect(makePeerInvitation('a' * 254), isEmpty);
    expect(importPeerAddress('RV1:CwkCaWQJ+/8='), isEmpty);
    expect(importPeerAddress('RV1:CwkCaWQJCWRlc2stMDA0Mv8A'), isEmpty);
    expect(importPeerAddress('RV1:***'), isEmpty);
    expect(makePeerInvitation('42@server'), isEmpty);
  });
}
