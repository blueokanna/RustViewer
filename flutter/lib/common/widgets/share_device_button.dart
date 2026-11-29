import 'package:rustviewer/common/viewer_symbols.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../common.dart';
import '../../native/common.dart'
    if (dart.library.html) '../../web/common.dart';
import '../formatter/id_formatter.dart';
import '../viewer_motion.dart';
import '../viewer_theme.dart';

class ShareDeviceButton extends StatefulWidget {
  const ShareDeviceButton({super.key, required this.controller});

  final IDTextEditingController controller;

  @override
  State<ShareDeviceButton> createState() => _ShareDeviceButtonState();
}

class _ShareDeviceButtonState extends State<ShareDeviceButton> {
  final _menuFocus = FocusNode();

  @override
  void dispose() {
    _menuFocus.dispose();
    super.dispose();
  }

  Future<void> _copy(String invitation) async {
    if (invitation.isEmpty) {
      showToast(translate('Invalid ID'));
      return;
    }
    try {
      await Clipboard.setData(ClipboardData(text: invitation));
      showToast(translate('Copied'));
    } on PlatformException {
      showToast(translate('Failed'));
    }
  }

  Future<void> _copyDirectAddress(BuildContext context) async {
    final addresses = await getDirectQuicAddresses();
    if (!context.mounted) return;
    if (addresses.isEmpty) {
      showToast(translate('Enable direct IP access'));
      return;
    }
    if (addresses.length == 1) {
      await _copy(addresses.single);
      return;
    }
    final duration = ViewerMotion.interaction(context);
    final address = await showDialog<String>(
      context: context,
      animationStyle: duration == Duration.zero
          ? AnimationStyle.noAnimation
          : AnimationStyle(duration: duration, reverseDuration: duration),
      builder: (context) => AlertDialog(
        title: Text('${translate('Direct IP Access')} · QUIC'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final address in addresses)
              TextButton(
                onPressed: () => Navigator.pop(context, address),
                style: TextButton.styleFrom(
                  alignment: AlignmentDirectional.centerStart,
                ),
                child: Text(address.split('/')[2]),
              ),
          ],
        ),
      ),
    );
    if (address != null) await _copy(address);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.controller,
      builder: (context, _, _) => _buildMenu(context, widget.controller.id),
    );
  }

  Widget _buildMenu(BuildContext context, String id) {
    final copyId = id.isEmpty ? null : () => _copy(makePeerInvitation(id));
    const icon = Icon(Symbols.share, size: 18);
    final copyLabel = translate('Share');
    if (isWeb) {
      return IconButton(tooltip: copyLabel, icon: icon, onPressed: copyId);
    }
    return MenuAnchor(
      childFocusNode: _menuFocus,
      style: viewerVerticalMenuStyle,
      clipBehavior: Clip.antiAlias,
      alignmentOffset: const Offset(0, 4),
      menuChildren: [
        MenuItemButton(
          style: viewerVerticalMenuItemStyle(0, 2),
          autofocus: id.isNotEmpty,
          onPressed: copyId,
          child: Text('${translate('Device ID')} (RV1)'),
        ),
        MenuItemButton(
          style: viewerVerticalMenuItemStyle(1, 2),
          autofocus: id.isEmpty,
          onPressed: () => _copyDirectAddress(context),
          child: Text('${translate('Direct IP Access')} · QUIC'),
        ),
      ],
      builder: (context, menu, _) => IconButton(
        focusNode: _menuFocus,
        tooltip: copyLabel,
        icon: icon,
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
  }
}
