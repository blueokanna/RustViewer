import 'package:rustviewer/common/viewer_symbols.dart';
// main window right pane

import 'package:rustviewer/native/bridge/flutter_ffi.dart'
    if (dart.library.html) 'package:rustviewer/web/bridge.dart'
    as bind;
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rustviewer/consts.dart';
import 'package:rustviewer/models/state_model.dart';
import 'package:get/get.dart';
import '../../mobile/widgets/dialog.dart' show showServerSettings;
import 'package:window_manager/window_manager.dart';
import 'package:rustviewer/models/peer_model.dart';

import '../../common.dart';
import '../../common/formatter/id_formatter.dart';
import '../../common/viewer_motion.dart';
import '../../common/viewer_theme.dart';
import '../../common/widgets/peer_tab_page.dart';
import '../../common/widgets/autocomplete.dart';

class OnlineStatusWidget extends StatefulWidget {
  const OnlineStatusWidget({Key? key, this.onSvcStatusChanged})
    : super(key: key);

  final VoidCallback? onSvcStatusChanged;

  @override
  State<OnlineStatusWidget> createState() => _OnlineStatusWidgetState();
}

/// State for the connection page.
class _OnlineStatusWidgetState extends State<OnlineStatusWidget> {
  final _svcStopped = Get.find<RxBool>(tag: 'stop-service');
  final _svcIsUsingPublicServer = true.obs;
  Timer? _updateTimer;

  double get em => 14.0;

  void onUsePublicServerGuide() {
    showServerSettings(gFFI.dialogManager, setState);
  }

  @override
  void initState() {
    super.initState();
    _updateTimer = periodic_immediate(Duration(seconds: 1), () async {
      updateStatus();
    });
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isIncomingOnly = bind.isIncomingOnly();
    startServiceWidget() => Offstage(
      offstage: !_svcStopped.value,
      child: InkWell(
        onTap: () async {
          await start_service(true);
        },
        child: Text(
          translate("Start service"),
          style: TextStyle(decoration: TextDecoration.underline, fontSize: em),
        ),
      ).marginOnly(left: em),
    );

    setupServerWidget() => Flexible(
      flex: 2,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(', ', style: TextStyle(fontSize: em)),
          Flexible(
            child: InkWell(
              onTap:
                  bind.isDisableSettings() ||
                      bind.mainGetBuildinOption(
                            key: kOptionHideNetworkSetting,
                          ) ==
                          'Y'
                  ? null
                  : onUsePublicServerGuide,
              child: Text(
                translate('setup_server_tip'),
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  fontSize: em,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    basicWidget() => Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Symbols.circle,
          size: 10,
          fill:
              !_svcStopped.value &&
                  stateGlobal.svcStatus.value == SvcStatus.ready
              ? 1
              : 0,
          color:
              _svcStopped.value ||
                  stateGlobal.svcStatus.value != SvcStatus.ready
              ? Theme.of(context).colorScheme.onSurfaceVariant
              : Theme.of(context).colorScheme.primary,
        ).marginSymmetric(horizontal: em),
        Flexible(child: _buildConnStatusMsg()),
        if (!isIncomingOnly && _svcStopped.value)
          Flexible(child: startServiceWidget()),
        if (!isIncomingOnly &&
            usesLegacySessionNetwork &&
            !_svcStopped.value &&
            stateGlobal.svcStatus.value == SvcStatus.ready &&
            _svcIsUsingPublicServer.value)
          setupServerWidget(),
      ],
    );

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: isIncomingOnly ? 0 : em * 3),
      child: Obx(
        () => isIncomingOnly
            ? Column(
                children: [
                  basicWidget(),
                  Align(
                    child: startServiceWidget(),
                    alignment: Alignment.centerLeft,
                  ).marginOnly(top: 2.0, left: 22.0),
                ],
              )
            : basicWidget(),
      ),
    ).paddingOnly(right: isIncomingOnly ? 8 : 0);
  }

  _buildConnStatusMsg() {
    widget.onSvcStatusChanged?.call();
    return Text(
      _svcStopped.value
          ? translate("Service is not running")
          : translate(switch (stateGlobal.svcStatus.value) {
              SvcStatus.connecting => 'connecting_status',
              SvcStatus.notReady => 'not_ready_status',
              SvcStatus.unconfigured =>
                usesLegacySessionNetwork
                    ? 'ID server not configured'
                    : 'Direct sharing is unavailable',
              SvcStatus.ready =>
                usesLegacySessionNetwork ? 'Ready' : 'Direct sharing is ready',
            }),
      style: TextStyle(fontSize: em),
    );
  }

  updateStatus() async {
    final status =
        jsonDecode(await bind.mainGetConnectStatus()) as Map<String, dynamic>;
    final statusNum = status['status_num'] as int;
    stateGlobal.svcStatus.value = switch (statusNum) {
      -2 => SvcStatus.unconfigured,
      0 => SvcStatus.connecting,
      1 => SvcStatus.ready,
      _ => SvcStatus.notReady,
    };
    _svcIsUsingPublicServer.value =
        usesLegacySessionNetwork && await bind.mainIsUsingPublicServer();
    try {
      stateGlobal.videoConnCount.value = status['video_conn_count'] as int;
    } catch (_) {}
  }
}

/// Connection page for connecting to a remote peer.
class ConnectionPage extends StatefulWidget {
  const ConnectionPage({Key? key}) : super(key: key);

  @override
  State<ConnectionPage> createState() => _ConnectionPageState();
}

/// State for the connection page.
class _ConnectionPageState extends State<ConnectionPage> with WindowListener {
  /// Controller for the id input bar.
  final _idController = IDTextEditingController();

  final FocusNode _idFocusNode = FocusNode();
  final FocusNode _connectMenuFocus = FocusNode();
  final TextEditingController _idEditingController = TextEditingController();

  bool isWindowMinimized = false;

  final AllPeersLoader _allPeersLoader = AllPeersLoader();

  // https://github.com/flutter/flutter/issues/157244
  List<Peer> _autocompleteOpts = [];

  @override
  void initState() {
    super.initState();
    _allPeersLoader.init(setState);
    _idFocusNode.addListener(onFocusChanged);
    if (_idController.text.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final lastRemoteId = await bind.mainGetLastRemoteId();
        if (mounted &&
            _idController.id.isEmpty &&
            lastRemoteId.isNotEmpty &&
            (usesLegacySessionNetwork || lastRemoteId.startsWith('RV2_'))) {
          setState(() {
            _idController.id = lastRemoteId;
          });
        }
      });
    }
    Get.put<TextEditingController>(_idEditingController);
    Get.put<IDTextEditingController>(_idController);
    windowManager.addListener(this);
  }

  @override
  void dispose() {
    _idController.dispose();
    windowManager.removeListener(this);
    _allPeersLoader.clear();
    _idFocusNode.removeListener(onFocusChanged);
    _idFocusNode.dispose();
    _connectMenuFocus.dispose();
    _idEditingController.dispose();
    if (Get.isRegistered<IDTextEditingController>()) {
      Get.delete<IDTextEditingController>();
    }
    if (Get.isRegistered<TextEditingController>()) {
      Get.delete<TextEditingController>();
    }
    super.dispose();
  }

  @override
  void onWindowEvent(String eventName) {
    super.onWindowEvent(eventName);
    if (eventName == 'minimize') {
      isWindowMinimized = true;
    } else if (eventName == 'maximize' || eventName == 'restore') {
      if (isWindowMinimized && isWindows) {
        // windows can't update when minimized.
        Get.forceAppUpdate();
      }
      isWindowMinimized = false;
    }
  }

  @override
  void onWindowEnterFullScreen() {
    // Remove edge border by setting the value to zero.
    stateGlobal.resizeEdgeSize.value = 0;
  }

  @override
  void onWindowLeaveFullScreen() {
    // Restore edge border to default edge size.
    stateGlobal.resizeEdgeSize.value = stateGlobal.isMaximized.isTrue
        ? kMaximizeEdgeSize
        : windowResizeEdgeSize;
  }

  @override
  void onWindowClose() {
    super.onWindowClose();
    bind.mainOnMainWindowClose();
  }

  void onFocusChanged() {
    if (_idFocusNode.hasFocus) {
      if (_allPeersLoader.needLoad) {
        _allPeersLoader.getAllPeers();
      }

      final textLength = _idEditingController.value.text.length;
      // Select all to facilitate removing text, just following the behavior of address input of chrome.
      _idEditingController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: textLength,
      );
    }
  }

  Future<void> _pasteInvitation() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      if (!mounted) return;
      final text = data?.text?.trim();
      if (text == null || text.isEmpty) return;
      _idController.id = text;
      updateTextAndPreserveSelection(_idEditingController, _idController.text);
      _idFocusNode.requestFocus();
    } on PlatformException {
      if (mounted) showToast(translate('Failed'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOutgoingOnly = bind.isOutgoingOnly();
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 0),
            child: Column(
              children: [
                _buildRemoteIDTextField(context),
                const SizedBox(height: 16),
                Expanded(child: PeerTabPage()),
              ],
            ),
          ),
        ),
        if (!isOutgoingOnly) const Divider(height: 1),
        if (!isOutgoingOnly) OnlineStatusWidget(),
      ],
    );
  }

  /// Callback for the connect button.
  /// Connects to the selected peer.
  void onConnect({
    bool isFileTransfer = false,
    bool isViewCamera = false,
    bool isTerminal = false,
    bool isTcpTunneling = false,
    bool forceRelay = false,
  }) {
    var id = _idController.id;
    connect(
      context,
      id,
      forceRelay: forceRelay,
      isFileTransfer: isFileTransfer,
      isViewCamera: isViewCamera,
      isTerminal: isTerminal,
      isTcpTunneling: isTcpTunneling,
    );
  }

  /// UI for the remote ID TextField.
  /// Search for a peer.
  Widget _buildRemoteIDTextField(BuildContext context) {
    final legacyNetwork = usesLegacySessionNetwork;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    var selectedSuggestion = false;
    final menuActions = <(String, IconData, VoidCallback)>[
      if (legacyNetwork)
        (
          translate('Connect via relay'),
          Symbols.alt_route,
          () => onConnect(forceRelay: true),
        ),
      (
        translate('Transfer file'),
        Symbols.folder,
        () => onConnect(isFileTransfer: true),
      ),
      (
        translate('View camera'),
        Symbols.videocam,
        () => onConnect(isViewCamera: true),
      ),
      (
        '${translate('Terminal')} (beta)',
        Symbols.terminal,
        () => onConnect(isTerminal: true),
      ),
      if (isDesktop)
        (
          translate('TCP tunneling'),
          Symbols.lan,
          () => onConnect(isTcpTunneling: true),
        ),
    ];
    return Material(
      color: colors.primaryContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(32),
          topEnd: Radius.circular(32),
          bottomStart: Radius.circular(12),
          bottomEnd: Radius.circular(32),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colors.primary,
                    shape: viewerMenuShape,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Symbols.cast_connected,
                      color: colors.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    translate('Control Remote Desktop'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
                Tooltip(
                  message: translate(
                    legacyNetwork
                        ? 'id_input_tip'
                        : 'Paste a direct invitation shared by the remote device.',
                  ),
                  child: Icon(
                    Symbols.help,
                    size: 18,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: RawAutocomplete<Peer>(
                    displayStringForOption: (peer) => peer.id,
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      final input = textEditingValue.text.trimLeft();
                      if (input.isEmpty ||
                          (!legacyNetwork &&
                              (input.startsWith('RV2_') ||
                                  input.startsWith('/')))) {
                        _autocompleteOpts = const [];
                      } else if (_allPeersLoader.peers.isEmpty &&
                          !_allPeersLoader.isPeersLoaded) {
                        Peer emptyPeer = Peer(
                          id: '',
                          username: '',
                          hostname: '',
                          alias: '',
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
                        _autocompleteOpts = [emptyPeer];
                      } else {
                        String textWithoutSpaces = textEditingValue.text
                            .replaceAll(" ", "");
                        if (int.tryParse(textWithoutSpaces) != null) {
                          textEditingValue = TextEditingValue(
                            text: textWithoutSpaces,
                            selection: textEditingValue.selection,
                          );
                        }
                        String textToFind = textEditingValue.text.toLowerCase();
                        _autocompleteOpts = _allPeersLoader.peers
                            .where(
                              (peer) =>
                                  peer.id.toLowerCase().contains(textToFind) ||
                                  peer.username.toLowerCase().contains(
                                    textToFind,
                                  ) ||
                                  peer.hostname.toLowerCase().contains(
                                    textToFind,
                                  ) ||
                                  peer.alias.toLowerCase().contains(textToFind),
                            )
                            .toList();
                        if (legacyNetwork) {
                          _allPeersLoader.queryOnlines(_autocompleteOpts);
                        }
                      }
                      return _autocompleteOpts;
                    },
                    focusNode: _idFocusNode,
                    textEditingController: _idEditingController,
                    fieldViewBuilder:
                        (
                          BuildContext context,
                          TextEditingController fieldTextEditingController,
                          FocusNode fieldFocusNode,
                          VoidCallback onFieldSubmitted,
                        ) {
                          updateTextAndPreserveSelection(
                            fieldTextEditingController,
                            _idController.text,
                          );
                          return ListenableBuilder(
                            listenable: fieldFocusNode,
                            builder: (context, _) => TextField(
                              autocorrect: false,
                              enableSuggestions: false,
                              keyboardType: TextInputType.visiblePassword,
                              focusNode: fieldFocusNode,
                              style: theme.textTheme.titleLarge,
                              maxLines: 1,
                              cursorColor: Theme.of(
                                context,
                              ).textTheme.titleLarge?.color,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: colors.surface,
                                suffixIcon: IconButton(
                                  tooltip: translate('Paste'),
                                  icon: const Icon(Symbols.content_paste),
                                  onPressed: _pasteInvitation,
                                ),
                                counterText: '',
                                hintStyle: theme.textTheme.bodyLarge?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                                hintText: !legacyNetwork
                                    ? translate('Remote invitation')
                                    : fieldFocusNode.hasFocus
                                    ? null
                                    : translate(
                                        isWeb
                                            ? 'Enter Remote ID'
                                            : 'Enter remote ID or address',
                                      ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 13,
                                ),
                              ),
                              controller: fieldTextEditingController,
                              inputFormatters: [IDTextInputFormatter()],
                              onChanged: (v) {
                                _idController.id = v;
                              },
                              onEditingComplete: () {
                                fieldTextEditingController.clearComposing();
                                selectedSuggestion = false;
                                if (_autocompleteOpts.any(
                                  (peer) => peer.id.isNotEmpty,
                                )) {
                                  onFieldSubmitted();
                                }
                                if (!selectedSuggestion) {
                                  fieldFocusNode.unfocus();
                                  onConnect();
                                }
                              },
                            ).workaroundFreezeLinuxMint(),
                          );
                        },
                    onSelected: (option) {
                      selectedSuggestion = true;
                      setState(() {
                        _idController.id = option.id;
                        FocusScope.of(context).unfocus();
                      });
                    },
                    optionsViewBuilder:
                        (
                          BuildContext context,
                          AutocompleteOnSelected<Peer> onSelected,
                          Iterable<Peer> options,
                        ) {
                          return PeerAutocompleteMenu(
                            options: options,
                            onSelected: onSelected,
                            loading:
                                _allPeersLoader.peers.isEmpty &&
                                !_allPeersLoader.isPeersLoaded,
                          );
                        },
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 13.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SizedBox(
                    height: 40.0,
                    child: FilledButton.icon(
                      icon: const Icon(Symbols.arrow_outward, size: 18),
                      style: ButtonStyle(
                        shape: viewerSplitButtonShape(leading: true),
                        animationDuration: ViewerMotion.interaction(context),
                      ),
                      onPressed: () {
                        onConnect();
                      },
                      label: Text(translate("Connect")),
                    ),
                  ),
                  const SizedBox(width: 2),
                  MenuAnchor(
                    childFocusNode: _connectMenuFocus,
                    style: viewerVerticalMenuStyle,
                    clipBehavior: Clip.antiAlias,
                    alignmentOffset: const Offset(0, 4),
                    menuChildren: [
                      for (final (index, (label, icon, connect))
                          in menuActions.indexed)
                        MenuItemButton(
                          style: viewerVerticalMenuItemStyle(
                            index,
                            menuActions.length,
                          ),
                          autofocus: index == 0,
                          leadingIcon: Icon(icon),
                          onPressed: connect,
                          child: Text(label),
                        ),
                    ],
                    builder: (context, controller, _) => IconButton.filledTonal(
                      focusNode: _connectMenuFocus,
                      isSelected: controller.isOpen,
                      style: ButtonStyle(
                        animationDuration: ViewerMotion.interaction(context),
                        shape: viewerSplitButtonShape(
                          leading: false,
                          expanded: controller.isOpen,
                        ),
                      ),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).showMenuTooltip,
                      onPressed: () => controller.isOpen
                          ? controller.close()
                          : controller.open(),
                      icon: const Icon(Symbols.expand_more),
                      selectedIcon: const Icon(Symbols.expand_less),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
