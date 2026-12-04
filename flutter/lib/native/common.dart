import 'package:rustviewer/native/bridge/flutter_ffi.dart'
    if (dart.library.html) 'package:rustviewer/web/bridge.dart'
    as bind;
import 'dart:io';

String importPeerAddress(String input) =>
    bind.mainImportPeerAddress(address: input);
String makePeerInvitation(String id) => bind.mainMakeInvitation(id: id);
Future<List<String>> getDirectQuicAddresses() async =>
    (await bind.mainGetDirectQuicAddresses())
        .split('\n')
        .where((address) => address.isNotEmpty)
        .toList(growable: false);
Future<String> getPublicQuicInvitation({bool ipv6Only = false}) =>
    bind.mainGetCommon(
      key: ipv6Only ? 'public-ipv6-quic-invitation' : 'public-quic-invitation',
    );

final isAndroid_ = Platform.isAndroid;
final isIOS_ = Platform.isIOS;
final isWindows_ = Platform.isWindows;
final isMacOS_ = Platform.isMacOS;
final isLinux_ = Platform.isLinux;
final isWeb_ = false;
final isWebDesktop_ = false;

final isDesktop_ = Platform.isWindows || Platform.isMacOS || Platform.isLinux;

final isWebOnWindows_ = false;
final isWebOnLinux_ = false;
final isWebOnMacOS_ = false;
