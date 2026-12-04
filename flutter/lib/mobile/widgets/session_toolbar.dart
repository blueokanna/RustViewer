import 'package:flutter/material.dart';

import '../../common.dart';
import '../../common/viewer_symbols.dart';
import '../../common/viewer_theme.dart';

class SessionToolbar extends StatelessWidget {
  const SessionToolbar({
    super.key,
    required this.actions,
    required this.onHide,
    required this.onDisconnect,
  });

  final List<Widget> actions;
  final VoidCallback? onHide;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return BottomAppBar(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 0,
      color: colors.surface,
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: colors.secondaryContainer,
              shape: viewerDockShape,
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(children: actions),
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton.filledTonal(
            tooltip: translate('Hide toolbar'),
            icon: const Icon(Symbols.expand_more),
            onPressed: onHide,
          ),
          IconButton.filledTonal(
            tooltip: translate('Disconnect'),
            style: IconButton.styleFrom(
              backgroundColor: colors.errorContainer,
              foregroundColor: colors.onErrorContainer,
            ),
            icon: const Icon(Symbols.close),
            onPressed: onDisconnect,
          ),
        ],
      ),
    );
  }
}
