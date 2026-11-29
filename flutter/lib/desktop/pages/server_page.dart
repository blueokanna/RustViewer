import 'package:rustviewer/common/viewer_symbols.dart';
import 'package:rustviewer/common/widgets/viewer_popup_menu.dart' as mod_menu;
// original cm window in Sciter version.

import 'package:rustviewer/native/bridge/flutter_ffi.dart'
    if (dart.library.html) 'package:rustviewer/web/bridge.dart' as bind;
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:rustviewer/common/widgets/audio_input.dart';
import 'package:rustviewer/consts.dart';
import 'package:rustviewer/desktop/widgets/tabbar_widget.dart';
import 'package:rustviewer/models/chat_model.dart';
import 'package:rustviewer/models/cm_file_model.dart';
import 'package:rustviewer/utils/platform_channel.dart';
import 'package:get/get.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';

import '../../common.dart';
import '../../common/widgets/chat_page.dart';
import '../../models/file_model.dart';
import '../../models/server_model.dart';

/// Set only by this window's own close control, and only once the user has confirmed. Any other
/// way the window can go - a session logout closing every window, the window manager, a native
/// title-bar button this app does not draw - leaves it false, which is the honest answer:
/// nothing in that close says who asked for it. It lives at file scope because the control that
/// sets it (`ConnectionManagerState`) and the handler that reads it (`_DesktopServerPageState`)
/// are different widgets.
bool _cmClosedByOperator = false;

class DesktopServerPage extends StatefulWidget {
  const DesktopServerPage({Key? key}) : super(key: key);

  @override
  State<DesktopServerPage> createState() => _DesktopServerPageState();
}

class _DesktopServerPageState extends State<DesktopServerPage>
    with WindowListener, AutomaticKeepAliveClientMixin {
  final tabController = gFFI.serverModel.tabController;

  _DesktopServerPageState() {
    gFFI.ffiModel.updateEventListener(gFFI.sessionId, "");
    Get.put<DesktopTabController>(tabController);
    tabController.onRemoved = (_, id) {
      onRemoveId(id);
    };
  }

  @override
  void initState() {
    windowManager.addListener(this);
    super.initState();
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowClose() {
    // Other platforms keep the old behaviour exactly: the ambiguity this guards against is a
    // Linux session logout, which closes every window in the session.
    final byOperator = _cmClosedByOperator || !isLinux;
    Future.wait([gFFI.serverModel.closeAll(byOperator: byOperator), gFFI.close()]).then((_) {
      if (isMacOS) {
        RdPlatformChannel.instance.terminate();
      } else {
        windowManager.setPreventClose(false);
        windowManager.close();
      }
    });
    super.onWindowClose();
  }

  void onRemoveId(String id) {
    if (tabController.state.value.tabs.isEmpty) {
      windowManager.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: gFFI.serverModel),
        ChangeNotifierProvider.value(value: gFFI.chatModel),
      ],
      child: Consumer<ServerModel>(
        builder: (context, serverModel, child) {
          final body = Scaffold(
            body: ConnectionManager(),
          );
          return isLinux
              ? buildVirtualWindowFrame(context, body)
              : workaroundWindowBorder(
                  context,
                  Container(
                    decoration: BoxDecoration(
                        border:
                            Border.all(color: MyTheme.color(context).border!)),
                    child: body,
                  ));
        },
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}

class ConnectionManager extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => ConnectionManagerState();
}

class ConnectionManagerState extends State<ConnectionManager>
    with WidgetsBindingObserver {
  final RxBool _controlPageBlock = false.obs;
  final RxBool _sidePageBlock = false.obs;

  ConnectionManagerState() {
    gFFI.serverModel.tabController.onSelected = (client_id_str) {
      final client_id = int.tryParse(client_id_str);
      if (client_id != null) {
        final client =
            gFFI.serverModel.clients.firstWhereOrNull((e) => e.id == client_id);
        if (client != null) {
          gFFI.chatModel.changeCurrentKey(MessageKey(client.peerId, client.id));
          if (client.unreadChatMessageCount.value > 0) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              client.unreadChatMessageCount.value = 0;
              gFFI.chatModel.showChatPage(MessageKey(client.peerId, client.id));
            });
          }
          windowManager.setTitle(getWindowNameWithId(client.peerId));
          gFFI.cmFileModel.updateCurrentClientId(client.id);
        }
      }
    };
    gFFI.chatModel.isConnManager = true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      if (!allowRemoteCMModification()) {
        shouldBeBlocked(_controlPageBlock, null);
        shouldBeBlocked(_sidePageBlock, null);
      }
    }
  }

  @override
  void initState() {
    gFFI.serverModel.updateClientState();
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final serverModel = Provider.of<ServerModel>(context);
    pointerHandler(PointerEvent e) {
      if (serverModel.cmHiddenTimer != null) {
        serverModel.cmHiddenTimer!.cancel();
        serverModel.cmHiddenTimer = null;
        debugPrint("CM hidden timer has been canceled");
      }
    }

    return serverModel.clients.isEmpty
        ? Column(
            children: [
              buildTitleBar(),
              Expanded(
                child: Center(
                  child: Text(translate("Waiting")),
                ),
              ),
            ],
          )
        : Listener(
            onPointerDown: pointerHandler,
            onPointerMove: pointerHandler,
            child: DesktopTab(
              showTitle: false,
              showMaximize: false,
              showMinimize: true,
              showClose: true,
              onWindowCloseButton: handleWindowCloseButton,
              controller: serverModel.tabController,
              selectedBorderColor: MyTheme.accent,
              maxLabelWidth: 100,
              tail: null, //buildScrollJumper(),
              tabBuilder: (key, icon, label, themeConf) {
                final client = serverModel.clients
                    .firstWhereOrNull((client) => client.id.toString() == key);
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Tooltip(
                        message: key,
                        waitDuration: Duration(seconds: 1),
                        child: label),
                    unreadMessageCountBuilder(client?.unreadChatMessageCount)
                        .marginOnly(left: 4),
                  ],
                );
              },
              pageViewBuilder: (pageView) => LayoutBuilder(
                builder: (context, constrains) {
                  var borderWidth = 0.0;
                  if (constrains.maxWidth >
                      kConnectionManagerWindowSizeClosedChat.width) {
                    borderWidth = kConnectionManagerWindowSizeOpenChat.width -
                        constrains.maxWidth;
                  } else {
                    borderWidth = kConnectionManagerWindowSizeClosedChat.width -
                        constrains.maxWidth;
                  }
                  if (borderWidth < 0 || borderWidth > 50) {
                    borderWidth = 0;
                  }
                  final realClosedWidth =
                      kConnectionManagerWindowSizeClosedChat.width -
                          borderWidth;
                  final realChatPageWidth =
                      constrains.maxWidth - realClosedWidth;
                  final row = Row(children: [
                    if (constrains.maxWidth >
                        kConnectionManagerWindowSizeClosedChat.width)
                      Consumer<ChatModel>(
                          builder: (_, model, child) => SizedBox(
                                width: realChatPageWidth,
                                child: allowRemoteCMModification()
                                    ? buildSidePage()
                                    : buildRemoteBlock(
                                        child: buildSidePage(),
                                        block: _sidePageBlock,
                                        mask: true),
                              )),
                    SizedBox(
                        width: realClosedWidth,
                        child: SizedBox(
                            width: realClosedWidth,
                            child: allowRemoteCMModification()
                                ? pageView
                                : buildRemoteBlock(
                                    child: _buildKeyEventBlock(pageView),
                                    block: _controlPageBlock,
                                    mask: false,
                                  ))),
                  ]);
                  return Container(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: row,
                  );
                },
              ),
            ),
          );
  }

  Widget buildSidePage() {
    final selected = gFFI.serverModel.tabController.state.value.selected;
    if (selected < 0 || selected >= gFFI.serverModel.clients.length) {
      return Offstage();
    }
    final clientType = gFFI.serverModel.clients[selected].type_();
    if (clientType == ClientType.file) {
      return _FileTransferLogPage();
    } else {
      return ChatPage(type: ChatPageType.desktopCM);
    }
  }

  Widget _buildKeyEventBlock(Widget child) {
    return ExcludeFocus(child: child, excluding: true);
  }

  Widget buildTitleBar() {
    return SizedBox(
      height: kDesktopRemoteTabBarHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const _AppIcon(),
          Expanded(
            child: GestureDetector(
              onPanStart: (d) {
                windowManager.startDragging();
              },
              child: Container(
                color: Theme.of(context).colorScheme.surface,
              ),
            ),
          ),
          const SizedBox(
            width: 4.0,
          ),
          const _CloseButton()
        ],
      ),
    );
  }

  Widget buildScrollJumper() {
    final offstage = gFFI.serverModel.clients.length < 2;
    final sc = gFFI.serverModel.tabController.state.value.scrollController;
    return Offstage(
        offstage: offstage,
        child: Row(
          children: [
            ActionIcon(
                icon: Symbols.arrow_left, iconSize: 22, onTap: sc.backward),
            ActionIcon(
                icon: Symbols.arrow_right, iconSize: 22, onTap: sc.forward),
          ],
        ));
  }

  Future<bool> handleWindowCloseButton() async {
    var tabController = gFFI.serverModel.tabController;
    final connLength = tabController.length;
    if (connLength <= 1) {
      _cmClosedByOperator = true;
      windowManager.close();
      return true;
    } else {
      final bool res;
      if (!option2bool(kOptionEnableConfirmClosingTabs,
          bind.mainGetLocalOption(key: kOptionEnableConfirmClosingTabs))) {
        res = true;
      } else {
        res = await closeConfirmDialog();
      }
      if (res) {
        // After the dialog, never before it: an external close while it is open must not
        // inherit an intent the user had not expressed yet.
        _cmClosedByOperator = true;
        windowManager.close();
      }
      return res;
    }
  }
}

Widget buildConnectionCard(Client client) {
  return Consumer<ServerModel>(
    builder: (context, value, child) => LayoutBuilder(
      key: ValueKey(client.id),
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CmHeader(client: client),
                  if (!client.disconnected &&
                      (client.type_() == ClientType.remote ||
                          client.type_() == ClientType.camera))
                    _PrivilegeBoard(client: client),
                ],
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: constraints.maxHeight),
            child: SingleChildScrollView(
              reverse: true,
              child: _CmControlPanel(client: client),
            ),
          ),
        ],
      ),
    ).paddingSymmetric(vertical: 4.0, horizontal: 8.0),
  );
}

class _AppIcon extends StatelessWidget {
  const _AppIcon({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.0),
      child: loadIcon(30),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ActionIcon(
      message: 'Close',
      icon: Symbols.close,
      onTap: windowManager.close,
      isClose: true,
    );
  }
}

class _CmHeader extends StatefulWidget {
  final Client client;

  const _CmHeader({Key? key, required this.client}) : super(key: key);

  @override
  State<_CmHeader> createState() => _CmHeaderState();
}

class _CmHeaderState extends State<_CmHeader>
    with AutomaticKeepAliveClientMixin {
  Client get client => widget.client;

  final _time = 0.obs;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(Duration(seconds: 1), (_) {
      if (client.authorized && !client.disconnected) {
        _time.value = _time.value + 1;
      }
    });
    // Call onSelected in post frame callback, since we cannot guarantee that the callback will not call setState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      gFFI.serverModel.tabController.onSelected?.call(client.id.toString());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final type = client.type_();
    final details = switch (type) {
      ClientType.terminal => translate('Terminal'),
      ClientType.file => translate('Transfer file'),
      ClientType.camera => translate('View camera'),
      ClientType.portForward => 'Port Forward: ${client.portForward}',
      _ => null,
    };
    final status = client.authorized
        ? translate(client.disconnected ? 'Disconnected' : 'Connected')
        : translate('Request access to your device');
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      color: colors.secondaryContainer,
      child: DefaultTextStyle(
        style: theme.textTheme.bodySmall!.copyWith(
          color: colors.onSecondaryContainer,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildClientAvatar(colors, theme.textTheme),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          client.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.onSecondaryContainer,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          client.peerId,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (details != null)
                          Text(
                            details,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  if (client.authorized &&
                      (type == ClientType.remote ||
                          type == ClientType.file ||
                          type == ClientType.camera))
                    IconButton(
                      tooltip: translate(
                        type == ClientType.file ? 'Transfer file' : 'Chat',
                      ),
                      onPressed: () => checkClickTime(client.id, () {
                        if (type == ClientType.file) {
                          gFFI.chatModel.toggleCMFilePage();
                        } else {
                          gFFI.chatModel.toggleCMChatPage(
                            MessageKey(client.peerId, client.id),
                          );
                        }
                      }),
                      icon: Icon(
                        type == ClientType.file
                            ? Symbols.swap_horiz
                            : Symbols.chat,
                      ),
                      color: colors.onSecondaryContainer,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  Text(status),
                  if (client.authorized)
                    Obx(
                      () => Text(
                        formatDurationToTime(Duration(seconds: _time.value)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;

  Widget _buildClientAvatar(ColorScheme colors, TextTheme textTheme) {
    const size = 48.0;
    final fallback = CircleAvatar(
      radius: size / 2,
      backgroundColor: colors.tertiaryContainer,
      foregroundColor: colors.onTertiaryContainer,
      child: Text(
        client.name.isEmpty ? '?' : client.name.characters.first,
        style: textTheme.titleLarge?.copyWith(
          color: colors.onTertiaryContainer,
        ),
      ),
    );
    return buildAvatarWidget(
          avatar: client.avatar,
          size: size,
          borderRadius: size / 2,
          fallback: fallback,
        ) ??
        fallback;
  }
}

class _PrivilegeBoard extends StatefulWidget {
  final Client client;

  const _PrivilegeBoard({Key? key, required this.client}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _PrivilegeBoardState();
}

class _PrivilegeBoardState extends State<_PrivilegeBoard> {
  @override
  Widget build(BuildContext context) {
    final client = widget.client;
    final canModify =
        bind.mainGetBuildinOption(key: kOptionEnablePermChangeInAcceptWindow) !=
        'N';
    final isCamera = client.type_() == ClientType.camera;

    Widget permission(
      String name,
      String label,
      IconData icon,
      bool enabled,
      ValueChanged<bool> update,
    ) {
      return IconButton.filledTonal(
        tooltip: '${translate(label)} (${enabled ? 'ON' : 'OFF'})',
        isSelected: enabled,
        icon: Icon(icon),
        selectedIcon: Icon(icon, fill: 1),
        onPressed: canModify
            ? () => checkClickTime(client.id, () {
                if (!mounted) return;
                bind.cmSwitchPermission(
                  connId: client.id,
                  name: name,
                  enabled: !enabled,
                );
                setState(() => update(!enabled));
              })
            : null,
      );
    }

    return Card(
      margin: const EdgeInsets.all(4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              translate("Permissions"),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 4,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                if (!isCamera) ...[
                  permission(
                    'keyboard',
                    'Enable keyboard/mouse',
                    Symbols.keyboard,
                    client.keyboard,
                    (value) => client.keyboard = value,
                  ),
                  permission(
                    'clipboard',
                    'Enable clipboard',
                    Symbols.assignment,
                    client.clipboard,
                    (value) => client.clipboard = value,
                  ),
                ],
                permission(
                  'audio',
                  'Enable audio',
                  Symbols.volume_up,
                  client.audio,
                  (value) => client.audio = value,
                ),
                if (!isCamera) ...[
                  permission(
                    'file',
                    'Enable file copy and paste',
                    Symbols.upload_file,
                    client.file,
                    (value) => client.file = value,
                  ),
                  permission(
                    'restart',
                    'Enable remote restart',
                    Symbols.restart_alt,
                    client.restart,
                    (value) => client.restart = value,
                  ),
                ],
                permission(
                  'recording',
                  'Enable recording session',
                  Symbols.videocam,
                  client.recording,
                  (value) => client.recording = value,
                ),
                if (!isCamera && isWindows)
                  permission(
                    'block_input',
                    'Enable blocking user input',
                    Symbols.block,
                    client.blockInput,
                    (value) => client.blockInput = value,
                  ),
                if (!isCamera && bind.mainSupportedPrivacyModeImpls() != '[]')
                  permission(
                    'privacy_mode',
                    'Enable privacy mode',
                    Symbols.visibility_off,
                    client.privacyMode,
                    (value) => client.privacyMode = value,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

const double buttonBottomMargin = 8;

class _CmControlPanel extends StatelessWidget {
  final Client client;

  const _CmControlPanel({Key? key, required this.client}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return client.authorized
        ? client.disconnected
              ? buildDisconnected(context)
              : buildAuthorized(context)
        : buildUnAuthorized(context);
  }

  Widget buildAuthorized(BuildContext context) {
    final bool canElevate = bind.cmCanElevate();
    final model = Provider.of<ServerModel>(context);
    final showElevation =
        canElevate &&
        model.showElevation &&
        client.type_() == ClientType.remote;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (client.inVoiceCall)
          Row(
            children: [
              Expanded(
                child: Builder(
                  builder: (context) => buildButton(
                    context,
                    onPressed: () => showAudioDevices(context),
                    icon: Symbols.call,
                    text: 'Audio input',
                  ),
                ),
              ),
              Expanded(
                child: buildButton(
                  context,
                  onPressed: closeVoiceCall,
                  icon: Symbols.call_end,
                  text: 'Stop voice call',
                  destructive: true,
                ),
              ),
            ],
          ),
        if (client.incomingVoiceCall)
          Row(
            children: [
              Expanded(
                child: buildButton(
                  context,
                  onPressed: () => handleVoiceCall(true),
                  icon: Symbols.call,
                  text: 'Accept',
                ),
              ),
              Expanded(
                child: buildButton(
                  context,
                  onPressed: () => handleVoiceCall(false),
                  icon: Symbols.phone_disabled,
                  text: 'Dismiss',
                  outlined: true,
                ),
              ),
            ],
          ),
        if (client.fromSwitch)
          buildButton(
            context,
            onPressed: () => handleSwitchBack(context),
            icon: Symbols.reply,
            text: 'Switch Sides',
          ),
        if (showElevation)
          buildButton(
            context,
            onPressed: () {
              handleElevate(context);
              windowManager.minimize();
            },
            icon: Symbols.security,
            text: 'Elevate',
          ),
        SizedBox(
          width: double.infinity,
          child: buildButton(
            context,
            onPressed: handleDisconnect,
            text: 'Disconnect',
            icon: Symbols.link_off,
            destructive: true,
          ),
        ),
      ],
    ).marginOnly(bottom: buttonBottomMargin);
  }

  Widget buildDisconnected(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: buildButton(context, onPressed: handleClose, text: 'Close'),
    ).marginOnly(bottom: buttonBottomMargin);
  }

  Widget buildUnAuthorized(BuildContext context) {
    final bool canElevate = bind.cmCanElevate();
    final model = Provider.of<ServerModel>(context);
    final showElevation =
        canElevate &&
        model.showElevation &&
        client.type_() == ClientType.remote &&
        bind.mainGetBuildinOption(
              key: kOptionHideElevateButtonInAcceptWindow,
            ) !=
            'Y';
    final showAccept = model.approveMode != 'password';
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (showElevation && showAccept)
          buildButton(
            context,
            onPressed: () {
              handleAccept(context);
              handleElevate(context);
              windowManager.minimize();
            },
            text: 'Accept and Elevate',
            icon: Symbols.security,
            outlined: true,
            tooltip: 'accept_and_elevate_btn_tooltip',
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showAccept)
              Expanded(
                child: buildButton(
                  context,
                  onPressed: () {
                    handleAccept(context);
                    windowManager.minimize();
                  },
                  text: 'Accept',
                ),
              ),
            Expanded(
              child: buildButton(
                context,
                onPressed: handleDisconnect,
                text: 'Cancel',
                outlined: true,
              ),
            ),
          ],
        ),
      ],
    ).marginOnly(bottom: buttonBottomMargin);
  }

  Widget buildButton(
    BuildContext context, {
    required VoidCallback onPressed,
    required String text,
    IconData? icon,
    bool outlined = false,
    bool destructive = false,
    String? tooltip,
  }) {
    final colors = Theme.of(context).colorScheme;
    final label = Text(translate(text), textAlign: TextAlign.center);
    final child = icon == null
        ? label
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16),
              const SizedBox(width: 6),
              Flexible(child: label),
            ],
          );
    void activate() => checkClickTime(client.id, () {
      if (context.mounted) onPressed();
    });
    const padding = EdgeInsets.symmetric(horizontal: 8, vertical: 4);
    final button = outlined
        ? OutlinedButton(
            onPressed: activate,
            style: OutlinedButton.styleFrom(padding: padding),
            child: child,
          )
        : FilledButton(
            onPressed: activate,
            style: FilledButton.styleFrom(
              padding: padding,
              backgroundColor: destructive ? colors.error : null,
              foregroundColor: destructive ? colors.onError : null,
            ),
            child: child,
          );
    return (tooltip == null
            ? button
            : Tooltip(message: translate(tooltip), child: button))
        .marginAll(4);
  }

  Future<void> showAudioDevices(BuildContext context) async {
    if (!context.mounted) return;
    final devicesInfo = await AudioInput.getDevicesInfo(true, true);
    if (!context.mounted) return;
    final devices = devicesInfo['devices'] as List<String>;
    if (devices.isEmpty) {
      msgBox(
        gFFI.sessionId,
        'custom-nocancel-info',
        'Prompt',
        'no_audio_input_device_tip',
        '',
        gFFI.dialogManager,
      );
      return;
    }

    final button = context.findRenderObject()! as RenderBox;
    final overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final position = button.localToGlobal(
      button.size.bottomLeft(Offset.zero),
      ancestor: overlay,
    );
    final selected = await mod_menu.showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        position & Size(button.size.width, 0),
        Offset.zero & overlay.size,
      ),
      items: [
        for (final device in devices)
          PopupMenuItem(
            value: device,
            child: Semantics(
              checked: device == devicesInfo['current'],
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: device == devicesInfo['current']
                        ? const Icon(Symbols.check, size: 18)
                        : null,
                  ),
                  Expanded(
                    child: Text(
                      device,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
    if (selected != null) AudioInput.setDevice(selected, true, true);
  }

  void handleDisconnect() {
    bind.cmCloseConnection(connId: client.id);
  }

  void handleAccept(BuildContext context) {
    final model = Provider.of<ServerModel>(context, listen: false);
    model.sendLoginResponse(client, true);
  }

  void handleElevate(BuildContext context) {
    final model = Provider.of<ServerModel>(context, listen: false);
    model.setShowElevation(false);
    bind.cmElevatePortable(connId: client.id);
  }

  void handleClose() async {
    await bind.cmRemoveDisconnectedConnection(connId: client.id);
    if (await bind.cmGetClientsLength() == 0) {
      windowManager.close();
    }
  }

  void handleSwitchBack(BuildContext context) {
    bind.cmSwitchBack(connId: client.id);
  }

  void handleVoiceCall(bool accept) {
    bind.cmHandleIncomingVoiceCall(id: client.id, accept: accept);
  }

  void closeVoiceCall() {
    bind.cmCloseVoiceCall(id: client.id);
  }
}

void checkClickTime(int id, Function() callback) async {
  if (allowRemoteCMModification()) {
    callback();
    return;
  }
  var clickCallbackTime = DateTime.now().millisecondsSinceEpoch;
  await bind.cmCheckClickTime(connId: id);
  Timer(const Duration(milliseconds: 120), () async {
    var d = clickCallbackTime - await bind.cmGetClickTime();
    if (d > 120) callback();
  });
}

bool allowRemoteCMModification() {
  return option2bool(kOptionAllowRemoteCmModification,
      bind.mainGetLocalOption(key: kOptionAllowRemoteCmModification));
}

class _FileTransferLogPage extends StatefulWidget {
  _FileTransferLogPage({Key? key}) : super(key: key);

  @override
  State<_FileTransferLogPage> createState() => __FileTransferLogPageState();
}

class __FileTransferLogPageState extends State<_FileTransferLogPage> {
  @override
  Widget build(BuildContext context) {
    return statusList();
  }

  Widget generateCard(Widget child) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.all(
          Radius.circular(15.0),
        ),
      ),
      child: child,
    );
  }

  iconLabel(CmFileLog item) {
    switch (item.action) {
      case CmFileAction.none:
        return Container();
      case CmFileAction.localToRemote:
      case CmFileAction.remoteToLocal:
        return Column(
          children: [
            Transform.rotate(
              angle: item.action == CmFileAction.remoteToLocal ? 0 : pi,
              child: Icon(Symbols.chevron_right, color: Theme.of(context).tabBarTheme.labelColor),
            ),
            Text(item.action == CmFileAction.remoteToLocal
                ? translate('Send')
                : translate('Receive'))
          ],
        );
      case CmFileAction.remove:
        return Column(
          children: [
            Icon(
              Symbols.delete,
              color: Theme.of(context).tabBarTheme.labelColor,
            ),
            Text(translate('Delete'))
          ],
        );
      case CmFileAction.createDir:
        return Column(
          children: [
            Icon(
              Symbols.create_new_folder,
              color: Theme.of(context).tabBarTheme.labelColor,
            ),
            Text(translate('Create Folder'))
          ],
        );
      case CmFileAction.rename:
        return Column(
          children: [
            Icon(
              Symbols.drive_file_move,
              color: Theme.of(context).tabBarTheme.labelColor,
            ),
            Text(translate('Rename'))
          ],
        );
    }
  }

  Widget statusList() {
    return PreferredSize(
      preferredSize: const Size(200, double.infinity),
      child: Container(
          padding: const EdgeInsets.all(12.0),
          child: Obx(
            () {
              final jobTable = gFFI.cmFileModel.currentJobTable;
              statusListView(List<CmFileLog> jobs) => ListView.builder(
                    controller: ScrollController(),
                    itemBuilder: (BuildContext context, int index) {
                      final item = jobs[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: generateCard(
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 50,
                                    child: iconLabel(item),
                                  ).paddingOnly(left: 15),
                                  const SizedBox(
                                    width: 16.0,
                                  ),
                                  Expanded(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.fileName,
                                        ).paddingSymmetric(vertical: 10),
                                        if (item.totalSize > 0)
                                          Text(
                                            '${translate("Total")} ${readableFileSize(item.totalSize.toDouble())}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: MyTheme.darkGray,
                                            ),
                                          ),
                                        if (item.totalSize > 0)
                                          Offstage(
                                            offstage: item.state !=
                                                JobState.inProgress,
                                            child: Text(
                                              '${translate("Speed")} ${readableFileSize(item.speed)}/s',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: MyTheme.darkGray,
                                              ),
                                            ),
                                          ),
                                        Offstage(
                                          offstage: !(item.isTransfer() &&
                                              item.state !=
                                                  JobState.inProgress),
                                          child: Text(
                                            translate(
                                              item.display(),
                                            ),
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: MyTheme.darkGray,
                                            ),
                                          ),
                                        ),
                                        if (item.totalSize > 0)
                                          Offstage(
                                            offstage: item.state !=
                                                JobState.inProgress,
                                            child: LinearPercentIndicator(
                                              padding:
                                                  EdgeInsets.only(right: 15),
                                              animateFromLastPercent: true,
                                              center: Text(
                                                '${(item.finishedSize / item.totalSize * 100).toStringAsFixed(0)}%',
                                              ),
                                              barRadius: Radius.circular(15),
                                              percent: item.finishedSize /
                                                  item.totalSize,
                                              progressColor: MyTheme.accent,
                                              backgroundColor:
                                                  Theme.of(context).hoverColor,
                                              lineHeight:
                                                  kDesktopFileTransferRowHeight,
                                            ).paddingSymmetric(vertical: 15),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [],
                                  ),
                                ],
                              ),
                            ],
                          ).paddingSymmetric(vertical: 10),
                        ),
                      );
                    },
                    itemCount: jobTable.length,
                  );

              return jobTable.isEmpty
                  ? generateCard(
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Symbols.swap_horiz, color: Theme.of(context).tabBarTheme.labelColor).paddingOnly(bottom: 10),
                            Text(
                              translate("No transfers in progress"),
                              textAlign: TextAlign.center,
                              textScaler: TextScaler.linear(1.20),
                              style: TextStyle(
                                  color:
                                      Theme.of(context).tabBarTheme.labelColor),
                            ),
                          ],
                        ),
                      ),
                    )
                  : statusListView(jobTable);
            },
          )),
    );
  }
}
