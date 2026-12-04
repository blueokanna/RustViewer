import 'dart:js' as js;
// cycle imports, maybe we can improve this
import 'package:rustviewer/consts.dart';

export 'invitation.dart';

Future<List<String>> getDirectQuicAddresses() async => const [];
Future<String> getPublicQuicInvitation({bool ipv6Only = false}) async => '';

final isAndroid_ = false;
final isIOS_ = false;
final isWindows_ = false;
final isMacOS_ = false;
final isLinux_ = false;
final isWeb_ = true;
final isWebDesktop_ = !js.context.callMethod('isMobile');

final isDesktop_ = false;

final _localOs = js.context.callMethod('getByName', ['local_os', '']);
final isWebOnWindows_ = _localOs == kPeerPlatformWindows;
final isWebOnLinux_ = _localOs == kPeerPlatformLinux;
final isWebOnMacOS_ = _localOs == kPeerPlatformMacOS;
