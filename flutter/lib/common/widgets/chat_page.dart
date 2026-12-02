import 'package:rustviewer/common/viewer_symbols.dart';
import 'package:flutter/material.dart';
import 'package:rustviewer/common.dart';
import 'package:rustviewer/models/chat_model.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../mobile/pages/home_page.dart';
import 'viewer_popup_menu.dart' show ViewerPopupMenuButton;

enum ChatPageType { mobileMain, desktopCM }

class ChatPage extends StatelessWidget implements PageShape {
  late final ChatModel chatModel;
  final ChatPageType? type;

  ChatPage({ChatModel? chatModel, this.type}) {
    this.chatModel = chatModel ?? gFFI.chatModel;
  }

  @override
  final title = translate("Chat");

  @override
  final icon = unreadTopRightBuilder(gFFI.chatModel.mobileUnreadSum);

  @override
  final appBarActions = [
    ViewerPopupMenuButton<MessageKey>(
      tooltip: "",
      icon: unreadTopRightBuilder(
        gFFI.chatModel.mobileUnreadSum,
        icon: Icon(Symbols.group),
      ),
      itemBuilder: (context) {
        // only mobile need [appBarActions], just bind gFFI.chatModel
        final chatModel = gFFI.chatModel;
        return chatModel.messages.entries.map((entry) {
          final key = entry.key;
          final user = entry.value.chatUser;
          final client = gFFI.serverModel.clients.firstWhereOrNull(
            (e) => e.id == key.connId,
          );
          final connected = gFFI.serverModel.clients.any(
            (e) => e.id == key.connId,
          );
          return PopupMenuItem<MessageKey>(
            child: Row(
              children: [
                Icon(
                  key.isOut ? Symbols.call_made : Symbols.call_received,
                  color: MyTheme.accent,
                ).marginOnly(right: 6),
                Text("${user.firstName}   ${user.id}"),
                if (connected)
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.fromARGB(255, 46, 205, 139),
                    ),
                  ).marginSymmetric(horizontal: 2),
                if (client != null)
                  unreadMessageCountBuilder(
                    client.unreadChatMessageCount,
                  ).marginOnly(left: 4),
              ],
            ),
            value: key,
          );
        }).toList();
      },
      onSelected: (key) {
        gFFI.chatModel.changeCurrentKey(key);
      },
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: chatModel,
      child: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Consumer<ChatModel>(
          builder: (context, chatModel, child) {
            final readOnly =
                type == ChatPageType.mobileMain &&
                    (chatModel.currentKey.connId == ChatModel.clientModeID ||
                        gFFI.serverModel.clients.every(
                          (e) =>
                              e.id != chatModel.currentKey.connId ||
                              chatModel.currentUser == null,
                        )) ||
                type == ChatPageType.desktopCM &&
                    gFFI.serverModel.clients
                            .firstWhereOrNull(
                              (e) => e.id == chatModel.currentKey.connId,
                            )
                            ?.disconnected ==
                        true;
            return _Conversation(
              key: ValueKey(chatModel.currentKey),
              chat: chatModel,
              readOnly: readOnly,
            );
          },
        ),
      ),
    );
  }
}

class _Conversation extends StatefulWidget {
  const _Conversation({super.key, required this.chat, required this.readOnly});

  final ChatModel chat;
  final bool readOnly;

  @override
  State<_Conversation> createState() => _ConversationState();
}

class _ConversationState extends State<_Conversation> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _showLatest() {
    if (!_scroll.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final chat = widget.chat;
    final messages = chat.messages[chat.currentKey]?.chatMessages ?? [];
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  SelectionArea(
                    child: ListView.builder(
                      controller: _scroll,
                      reverse: true,
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        return _bubble(
                          context,
                          message,
                          message.user.id == chat.me.id,
                          constraints.maxWidth * .78,
                        );
                      },
                    ),
                  ),
                  PositionedDirectional(
                    end: 12,
                    bottom: 8,
                    child: ListenableBuilder(
                      listenable: _scroll,
                      builder: (context, child) =>
                          _scroll.hasClients && _scroll.offset > 72
                          ? child!
                          : const SizedBox.shrink(),
                      child: IconButton.filledTonal(
                        tooltip: translate('Latest message'),
                        onPressed: _showLatest,
                        icon: const Icon(Symbols.arrow_downward),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        if (!widget.readOnly)
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: chat.textController,
                    focusNode: chat.inputNode,
                    minLines: 1,
                    maxLines: 4,
                    keyboardType: TextInputType.multiline,
                    decoration: InputDecoration(
                      hintText: translate('Write a message'),
                      isDense: true,
                    ),
                  ).workaroundFreezeLinuxMint(),
                ),
                const SizedBox(width: 8),
                ValueListenableBuilder(
                  valueListenable: chat.textController,
                  builder: (context, draft, icon) => IconButton.filled(
                    tooltip: translate('Send'),
                    onPressed: draft.text.trim().isEmpty
                        ? null
                        : () {
                            chat.sendDraft();
                            _showLatest();
                          },
                    icon: icon!,
                  ),
                  child: const Icon(Symbols.send),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _bubble(
    BuildContext context,
    ChatMessage message,
    bool sent,
    double maxWidth,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ink = sent ? colors.onPrimaryContainer : colors.onSurface;
    final localizations = MaterialLocalizations.of(context);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(message.createdAt),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return Align(
      alignment: sent
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: sent
                  ? colors.primaryContainer
                  : colors.surfaceContainerHigh,
              borderRadius: BorderRadiusDirectional.only(
                topStart: const Radius.circular(18),
                topEnd: const Radius.circular(18),
                bottomStart: Radius.circular(sent ? 18 : 5),
                bottomEnd: Radius.circular(sent ? 5 : 18),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: sent
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: theme.textTheme.bodyMedium?.copyWith(color: ink),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    time,
                    style: theme.textTheme.labelSmall?.copyWith(color: ink),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
