import 'dart:io' show InternetAddress, InternetAddressType;

import 'package:rustviewer/common/viewer_symbols.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../common.dart';
import '../../native/common.dart'
    if (dart.library.html) '../../web/common.dart';
import '../formatter/id_formatter.dart';
import '../viewer_motion.dart';
import '../viewer_theme.dart';

const _publicInvitationLabel = 'Share internet invitation';
const _ipv6InvitationLabel = 'Share IPv6-only invitation';
const _forwardedInvitationLabel = 'Share forwarded UDP address';

class DirectQuicShareTile extends StatelessWidget {
  const DirectQuicShareTile({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ListTile(
      shape: viewerMenuShape,
      tileColor: colors.tertiaryContainer,
      textColor: colors.onTertiaryContainer,
      titleTextStyle: theme.textTheme.titleSmall?.copyWith(
        color: colors.onTertiaryContainer,
      ),
      contentPadding: const EdgeInsetsDirectional.fromSTEB(14, 4, 8, 4),
      title: Text(translate('Direct access')),
      trailing: const ShareDeviceButton(),
    );
  }
}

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
      showToast(translate('Enable Direct access on the receiving device.'));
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
        title: Text(translate('Share local invitation')),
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

  Future<void> _copyPublicAddress(
    BuildContext context, {
    bool ipv6Only = false,
  }) async {
    final invitation = getPublicQuicInvitation(ipv6Only: ipv6Only);
    final duration = ViewerMotion.interaction(context);
    final address = await showDialog<String>(
      context: context,
      animationStyle: duration == Duration.zero
          ? AnimationStyle.noAnimation
          : AnimationStyle(duration: duration, reverseDuration: duration),
      builder: (_) => _PublicQuicInvitationDialog(
        invitation: invitation,
        ipv6Only: ipv6Only,
      ),
    );
    if (address != null) await _copy(address);
  }

  Future<void> _copyForwardedAddress(BuildContext context) async {
    final addresses = (await getDirectQuicAddresses())
        .where((address) => address.contains('/quic-v1/'))
        .toList();
    if (!context.mounted) return;
    if (addresses.isEmpty) {
      showToast(
        translate('Enable Direct access and UDP on the receiving device.'),
      );
      return;
    }
    final listener = addresses.first.split('/');
    final duration = ViewerMotion.interaction(context);
    final invitation = await showDialog<String>(
      context: context,
      animationStyle: duration == Duration.zero
          ? AnimationStyle.noAnimation
          : AnimationStyle(duration: duration, reverseDuration: duration),
      builder: (_) => _ForwardedQuicInvitationDialog(
        peerId: listener.last,
        listenerPort: listener[4],
        families: addresses.map((address) => address.split('/')[1]).toSet(),
      ),
    );
    if (invitation != null) await _copy(invitation);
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
        translate('Share local invitation'),
        Symbols.lan,
        () => _copyDirectAddress(context),
      ),
      (
        translate(_publicInvitationLabel),
        Symbols.language,
        () => _copyPublicAddress(context),
      ),
      (
        translate(_ipv6InvitationLabel),
        Symbols.language,
        () => _copyPublicAddress(context, ipv6Only: true),
      ),
      (
        translate(_forwardedInvitationLabel),
        Symbols.alt_route,
        () => _copyForwardedAddress(context),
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

class _PublicQuicInvitationDialog extends StatelessWidget {
  const _PublicQuicInvitationDialog({
    required this.invitation,
    required this.ipv6Only,
  });

  final Future<String> invitation;
  final bool ipv6Only;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: invitation,
      builder: (context, snapshot) {
        final address = snapshot.data ?? '';
        final pending = snapshot.connectionState != ConnectionState.done;
        final ready = address.startsWith('RV2_');
        return AlertDialog(
          icon: const Icon(Symbols.language),
          title: Text(
            translate(ipv6Only ? _ipv6InvitationLabel : _publicInvitationLabel),
          ),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                translate(switch ((pending, ready, ipv6Only)) {
                  (true, _, _) => 'Looking for an internet route…',
                  (_, true, true) =>
                    'Send the invitation through a trusted channel. Both devices need IPv6 connectivity, and the receiver and router must allow inbound IPv6 UDP.',
                  (_, true, false) =>
                    'Send the invitation through a trusted channel. The receiving device and router must allow inbound UDP.',
                  (_, false, true) =>
                    'No public IPv6 address found. Enable Direct access and UDP, and check the receiver’s IPv6 network settings.',
                  (_, false, false) =>
                    'No public QUIC address found. Check for public IPv6 or automatic UDP mapping on the router. If you set up UDP forwarding, use Share forwarded UDP address.',
                }),
              ),
              if (pending) ...[
                const SizedBox(height: 16),
                const LinearProgressIndicator(),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(translate(ready || pending ? 'Cancel' : 'Close')),
            ),
            if (ready)
              FilledButton.icon(
                onPressed: () => Navigator.pop(context, address),
                icon: const Icon(Symbols.content_copy),
                label: Text(translate('Copy to clipboard')),
              ),
          ],
        );
      },
    );
  }
}

class _ForwardedQuicInvitationDialog extends StatefulWidget {
  const _ForwardedQuicInvitationDialog({
    required this.peerId,
    required this.listenerPort,
    required this.families,
  });

  final String peerId;
  final String listenerPort;
  final Set<String> families;

  @override
  State<_ForwardedQuicInvitationDialog> createState() =>
      _ForwardedQuicInvitationDialogState();
}

class _ForwardedQuicInvitationDialogState
    extends State<_ForwardedQuicInvitationDialog> {
  final _form = GlobalKey<FormState>();
  late String _port = widget.listenerPort;
  String _invitation = '';

  String? _validateAddress(String? value) {
    var ip = (value ?? '').trim();
    if (ip.startsWith('[') && ip.endsWith(']')) {
      ip = ip.substring(1, ip.length - 1);
    }
    final address = InternetAddress.tryParse(ip);
    if (address == null) return translate('Invalid IP');
    final bytes = address.rawAddress;
    final ipv4 = address.type == InternetAddressType.IPv4;
    final private = ipv4
        ? bytes[0] == 10 ||
              bytes[0] == 172 && bytes[1] >= 16 && bytes[1] <= 31 ||
              bytes[0] == 192 && bytes[1] == 168
        : (bytes[0] & 0xfe) == 0xfc;
    if (address.isLoopback || private) {
      return translate('Enter the external IP address for UDP forwarding.');
    }
    final family = ipv4 ? 'ip4' : 'ip6';
    // Use the listener port for address validation when the entered port is invalid.
    _invitation = importPeerAddress(
      '/$family/$ip/udp/${_validPort(_port) ? _port : widget.listenerPort}'
      '/quic-v1/p2p/${widget.peerId}',
    );
    if (!_invitation.startsWith('RV2_')) return translate('Invalid IP');
    if (widget.families.contains(family)) return null;
    return translate(
      family == 'ip6'
          ? 'The receiver has no available IPv6 address.'
          : 'The receiver has no available IPv4 address.',
    );
  }

  bool _validPort(String value) {
    final port = int.tryParse(value, radix: 10);
    return port != null && port > 0 && port <= 65535;
  }

  void _submit() {
    if (_form.currentState!.validate()) Navigator.pop(context, _invitation);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Symbols.alt_route),
      title: Text(translate(_forwardedInvitationLabel)),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              translate('share_forwarded_quic_tip {${widget.listenerPort}}'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              autofocus: true,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.next,
              validator: _validateAddress,
              decoration: InputDecoration(
                labelText: translate('Public IP address'),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: widget.listenerPort,
              onChanged: (value) => _port = value,
              validator: (value) =>
                  _validPort(value ?? '') ? null : translate('Invalid port'),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(5),
              ],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: translate('Public UDP port'),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(translate('Cancel')),
        ),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Symbols.content_copy),
          label: Text(translate('Copy to clipboard')),
        ),
      ],
    );
  }
}
