import 'package:rustviewer/common/viewer_symbols.dart';
import 'package:rustviewer/native/bridge/flutter_ffi.dart'
    if (dart.library.html) 'package:rustviewer/web/bridge.dart'
    as bind;
import 'package:flutter/material.dart';
import 'package:rustviewer/mobile/pages/server_page.dart';
import 'package:rustviewer/mobile/pages/settings_page.dart';
import 'package:rustviewer/web/settings_page.dart';
import 'package:get/get.dart';
import '../../common.dart';
import '../../common/viewer_motion.dart';
import '../../common/widgets/chat_page.dart';
import '../../models/state_model.dart';
import 'connection_page.dart';

abstract class PageShape extends Widget {
  final String title = "";
  final Widget icon = Icon(null);
  final List<Widget> appBarActions = [];
}

class HomePage extends StatefulWidget {
  static final homeKey = GlobalKey<HomePageState>();

  HomePage() : super(key: homeKey);

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  var _selectedIndex = 0;
  int get selectedIndex => _selectedIndex;
  final List<PageShape> _pages = [];
  int _chatPageTabIndex = -1;
  bool get isChatPageCurrentTab => isAndroid
      ? _selectedIndex == _chatPageTabIndex
      : false; // change this when ios have chat page

  void refreshPages() {
    setState(() {
      initPages();
    });
  }

  @override
  void initState() {
    super.initState();
    initPages();
  }

  void initPages() {
    _pages.clear();
    _chatPageTabIndex = -1;
    if (!bind.isIncomingOnly()) {
      _pages.add(ConnectionPage(appBarActions: []));
    }
    if (isAndroid && !bind.isOutgoingOnly()) {
      _chatPageTabIndex = _pages.length;
      _pages.addAll([ChatPage(type: ChatPageType.mobileMain), ServerPage()]);
    }
    _pages.add(SettingsPage());
    if (_selectedIndex >= _pages.length) _selectedIndex = 0;
  }

  void openChat() {
    if (_chatPageTabIndex >= 0) _select(_chatPageTabIndex);
  }

  void _select(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
    if (isChatPageCurrentTab) {
      gFFI.chatModel.hideChatIconOverlay();
      gFFI.chatModel.hideChatWindowOverlay();
      gFFI.chatModel.mobileClearClientUnread(gFFI.chatModel.currentKey.connId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: AuroraSelection(
        index: _selectedIndex,
        builder: (context, position) {
          final colors = Theme.of(context).colorScheme;
          return Scaffold(
            appBar: AppBar(
              centerTitle: true,
              title: appTitle(),
              actions: _pages[_selectedIndex].appBarActions,
            ),
            bottomNavigationBar: _pages.length < 2
                ? null
                : ColoredBox(
                    color: colors.surfaceContainer,
                    child: AuroraTabStrip(
                      ids: [for (final page in _pages) page.runtimeType],
                      progress: position,
                      color: colors.secondaryContainer,
                      builder: (anchors) => NavigationBar(
                        backgroundColor: Colors.transparent,
                        indicatorColor: Colors.transparent,
                        animationDuration: Duration.zero,
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: _select,
                        destinations: [
                          for (var i = 0; i < _pages.length; i++)
                            NavigationDestination(
                              label: _pages[i].title,
                              icon: SizedBox(
                                key: anchors[i],
                                width: 64,
                                height: 32,
                                child: Center(
                                  child: ValueListenableBuilder<double>(
                                    valueListenable: position,
                                    child: _pages[i].icon,
                                    builder: (_, value, icon) {
                                      final fill =
                                          1.0 -
                                          (value - i).abs().clamp(0.0, 1.0);
                                      return IconTheme.merge(
                                        data: IconThemeData(
                                          fill: fill,
                                          color: Color.lerp(
                                            colors.onSurfaceVariant,
                                            colors.onSecondaryContainer,
                                            fill,
                                          ),
                                        ),
                                        child: icon!,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
            body: ViewerTabTransition(
              position: position,
              index: _selectedIndex,
              child: _pages[_selectedIndex],
            ),
          );
        },
      ),
    );
  }

  Widget appTitle() {
    final currentUser = gFFI.chatModel.currentUser;
    final currentKey = gFFI.chatModel.currentKey;
    if (isChatPageCurrentTab &&
        currentUser != null &&
        currentKey.peerId.isNotEmpty) {
      final connected = gFFI.serverModel.clients.any(
        (e) => e.id == currentKey.connId,
      );
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Tooltip(
            message: currentKey.isOut
                ? translate('Outgoing connection')
                : translate('Incoming connection'),
            child: Icon(
              currentKey.isOut ? Symbols.call_made : Symbols.call_received,
            ),
          ),
          Expanded(
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("${currentUser.firstName}   ${currentUser.id}"),
                  if (connected)
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color.fromARGB(255, 133, 246, 199),
                      ),
                    ).marginSymmetric(horizontal: 2),
                ],
              ),
            ),
          ),
        ],
      );
    }
    return Text(bind.mainGetAppNameSync());
  }
}

class WebHomePage extends StatelessWidget {
  final connectionPage = ConnectionPage(
    appBarActions: <Widget>[const WebSettingsPage()],
  );

  @override
  Widget build(BuildContext context) {
    stateGlobal.isInMainPage = true;
    handleWebLink(context);
    return Scaffold(
      // backgroundColor: MyTheme.grayBg,
      appBar: AppBar(
        centerTitle: true,
        title: Text("${bind.mainGetAppNameSync()} (Preview)"),
        actions: connectionPage.appBarActions,
      ),
      body: connectionPage,
    );
  }

  handleWebLink(BuildContext context) {
    if (webInitialLink.isEmpty) {
      return;
    }
    final link = webInitialLink;
    webInitialLink = '';
    final splitter = ["/#/", "/#", "#/", "#"];
    var fakelink = '';
    for (var s in splitter) {
      if (link.contains(s)) {
        var list = link.split(s);
        if (list.length < 2 || list[1].isEmpty) {
          return;
        }
        list.removeAt(0);
        fakelink = "rustviewer://${list.join(s)}";
        break;
      }
    }
    if (fakelink.isEmpty) {
      return;
    }
    final uri = Uri.tryParse(fakelink);
    if (uri == null) {
      return;
    }
    final args = urlLinkToCmdArgs(uri);
    if (args == null || args.isEmpty) {
      return;
    }
    bool isFileTransfer = false;
    bool isViewCamera = false;
    bool isTerminal = false;
    String? id;
    String? password;
    for (int i = 0; i < args.length; i++) {
      switch (args[i]) {
        case '--connect':
        case '--play':
          id = args[i + 1];
          i++;
          break;
        case '--file-transfer':
          isFileTransfer = true;
          id = args[i + 1];
          i++;
          break;
        case '--view-camera':
          isViewCamera = true;
          id = args[i + 1];
          i++;
          break;
        case '--terminal':
          isTerminal = true;
          id = args[i + 1];
          i++;
          break;
        case '--terminal-admin':
          setEnvTerminalAdmin();
          isTerminal = true;
          id = args[i + 1];
          i++;
          break;
        case '--password':
          password = args[i + 1];
          i++;
          break;
        default:
          break;
      }
    }
    if (id != null) {
      connect(
        context,
        id,
        isFileTransfer: isFileTransfer,
        isViewCamera: isViewCamera,
        isTerminal: isTerminal,
        password: password,
      );
    }
  }
}
