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
  const ShareDeviceButton({super.key, this.controller});

  final IDTextEditingController? controller;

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
      showToast(
        translate('Enable direct QUIC access on the receiving device.'),
      );
      return;
    }
    if (addresses.length == 1) {
      await _copy(importPeerAddress(addresses.single));
      return;
    }
    final duration = ViewerMotion.interaction(context);
    final address = await showDialog<String>(
      context: context,
      animationStyle: duration == Duration.zero
          ? AnimationStyle.noAnimation
          : AnimationStyle(duration: duration, reverseDuration: duration),
      builder: (context) => AlertDialog(
        title: Text(translate('Share local QUIC address')),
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
    if (address != null) await _copy(importPeerAddress(address));
  }

  Future<void> _copyPublicAddress(BuildContext context) async {
    final addresses = await getDirectQuicAddresses();
    if (!context.mounted) return;
    if (addresses.isEmpty) {
      showToast(
        translate('Enable direct QUIC access on the receiving device.'),
      );
      return;
    }
    final listener = addresses.first.split('/');
    final duration = ViewerMotion.interaction(context);
    final address = await showDialog<String>(
      context: context,
      animationStyle: duration == Duration.zero
          ? AnimationStyle.noAnimation
          : AnimationStyle(duration: duration, reverseDuration: duration),
      builder: (_) => _PublicQuicAddressDialog(
        peerId: listener.last,
        listenerPort: listener[4],
        addressFamilies: addresses
            .map((address) => address.split('/')[1])
            .toSet(),
      ),
    );
    if (address != null) await _copy(address);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    if (controller == null) return _buildMenu(context, '');
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, _, _) => _buildMenu(context, controller.id),
    );
  }

  Widget _buildMenu(BuildContext context, String id) {
    final copyId = id.isEmpty ? null : () => _copy(makePeerInvitation(id));
    const icon = Icon(Symbols.share, size: 18);
    final copyLabel = translate('Share');
    if (isWeb) {
      return IconButton(tooltip: copyLabel, icon: icon, onPressed: copyId);
    }
    final actions = <(String, IconData, VoidCallback?)>[
      if (widget.controller != null)
        ('${translate('Device ID')} (RV1)', Symbols.perm_identity, copyId),
      (
        translate('Share local QUIC address'),
        Symbols.lan,
        () => _copyDirectAddress(context),
      ),
      (
        translate('Share public QUIC address'),
        Symbols.language,
        () => _copyPublicAddress(context),
      ),
    ];
    return MenuAnchor(
      childFocusNode: _menuFocus,
      style: viewerVerticalMenuStyle,
      clipBehavior: Clip.antiAlias,
      alignmentOffset: const Offset(0, 4),
      menuChildren: [
        for (final (index, (label, icon, action)) in actions.indexed)
          MenuItemButton(
            style: viewerVerticalMenuItemStyle(index, actions.length),
            autofocus:
                index == (widget.controller != null && id.isEmpty ? 1 : 0),
            onPressed: action,
            leadingIcon: Icon(icon),
            child: Text(label),
          ),
      ],
      builder: (context, menu, _) => IconButton.filledTonal(
        focusNode: _menuFocus,
        tooltip: copyLabel,
        icon: icon,
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
  }
}

class _PublicQuicAddressDialog extends StatefulWidget {
  const _PublicQuicAddressDialog({
    required this.peerId,
    required this.listenerPort,
    required this.addressFamilies,
  });

  final String peerId;
  final String listenerPort;
  final Set<String> addressFamilies;

  @override
  State<_PublicQuicAddressDialog> createState() =>
      _PublicQuicAddressDialogState();
}

class _PublicQuicAddressDialogState extends State<_PublicQuicAddressDialog> {
  final _ip = TextEditingController();
  late final _port = TextEditingController(text: widget.listenerPort);
  String? _ipError;
  String? _portError;

  @override
  void dispose() {
    _ip.dispose();
    _port.dispose();
    super.dispose();
  }

  void _submit() {
    final port = int.tryParse(_port.text.trim(), radix: 10);
    if (port == null || port < 1 || port > 65535) {
      setState(() => _portError = translate('Invalid port'));
      return;
    }

    var ip = _ip.text.trim();
    if (ip.startsWith('[') && ip.endsWith(']')) {
      ip = ip.substring(1, ip.length - 1);
    }
    final family = ip.contains(':') ? 'ip6' : 'ip4';
    final address = importPeerAddress(
      '/$family/$ip/udp/$port/quic-v1/p2p/${widget.peerId}',
    );
    if (!address.startsWith('RV2_')) {
      setState(() {
        _portError = null;
        _ipError = translate('Invalid IP');
      });
      return;
    }
    if (!widget.addressFamilies.contains(family)) {
      setState(() {
        _portError = null;
        _ipError = translate(
          family == 'ip6'
              ? 'The receiver has no available IPv6 address.'
              : 'The receiver has no available IPv4 address.',
        );
      });
      return;
    }
    Navigator.pop(context, address);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(translate('Share public QUIC address')),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(translate('share_public_quic_tip {${widget.listenerPort}}')),
          const SizedBox(height: 16),
          TextField(
            controller: _ip,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) {
              if (_ipError != null) setState(() => _ipError = null);
            },
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: translate('Public IP address'),
              errorText: _ipError,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _port,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(5),
            ],
            onChanged: (_) {
              if (_portError != null) setState(() => _portError = null);
            },
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: translate('Public UDP port'),
              errorText: _portError,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(translate('Cancel')),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(translate('Copy to clipboard')),
        ),
      ],
    );
  }
}
