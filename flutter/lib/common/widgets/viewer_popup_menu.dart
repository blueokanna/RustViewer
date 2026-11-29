import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart' as material;
import 'package:flutter/material.dart' hide showMenu;

import '../viewer_motion.dart';
import '../viewer_symbols.dart';
import '../viewer_theme.dart';

export 'package:flutter/material.dart'
    show PopupMenuDivider, PopupMenuEntry, PopupMenuItem;

Future<T?> showMenu<T>({
  required BuildContext context,
  required RelativeRect position,
  required List<PopupMenuEntry<T>> items,
  double? elevation,
  bool useRootNavigator = false,
  BoxConstraints? constraints,
}) {
  if (items.isEmpty) return Future.value();
  return material.showMenu<T>(
    context: context,
    position: position,
    items: _shapedItems(items),
    elevation: elevation,
    useRootNavigator: useRootNavigator,
    constraints: constraints,
    shape: viewerMenuShape,
    menuPadding: viewerMenuPadding,
    clipBehavior: Clip.antiAlias,
    popUpAnimationStyle: _animationStyle(context),
  );
}

class ViewerPopupMenuButton<T> extends StatelessWidget {
  const ViewerPopupMenuButton({
    super.key,
    required this.itemBuilder,
    required this.onSelected,
    required this.icon,
    this.tooltip,
  });

  final PopupMenuItemBuilder<T> itemBuilder;
  final PopupMenuItemSelected<T> onSelected;
  final Widget icon;
  final String? tooltip;

  @override
  Widget build(BuildContext context) => PopupMenuButton<T>(
    itemBuilder: (context) => _shapedItems(itemBuilder(context)),
    onSelected: onSelected,
    icon: icon,
    tooltip: tooltip,
    shape: viewerMenuShape,
    menuPadding: viewerMenuPadding,
    clipBehavior: Clip.antiAlias,
    popUpAnimationStyle: _animationStyle(context),
  );
}

class ViewerMenuIconButton extends StatelessWidget {
  const ViewerMenuIconButton({
    super.key,
    required this.tooltip,
    required this.onOpen,
    this.compact = false,
  });

  final String tooltip;
  final ValueChanged<RelativeRect> onOpen;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    void open() {
      final button = context.findRenderObject()! as RenderBox;
      final overlay =
          Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
      final bounds = Rect.fromPoints(
        button.localToGlobal(
          button.size.bottomLeft(Offset.zero),
          ancestor: overlay,
        ),
        button.localToGlobal(
          button.size.bottomRight(Offset.zero),
          ancestor: overlay,
        ),
      );
      onOpen(RelativeRect.fromRect(bounds, Offset.zero & overlay.size));
    }

    const icon = Icon(Symbols.more_vert);
    if (compact) {
      return IconButton.filledTonal(
        tooltip: tooltip,
        icon: icon,
        onPressed: open,
        iconSize: 18,
        style: IconButton.styleFrom(
          minimumSize: const Size.square(28),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      );
    }
    return IconButton(tooltip: tooltip, onPressed: open, icon: icon);
  }
}

AnimationStyle _animationStyle(BuildContext context) {
  final duration = ViewerMotion.interaction(context);
  return duration == Duration.zero
      ? AnimationStyle.noAnimation
      : AnimationStyle(
          duration: duration,
          reverseDuration: duration,
          curve: ViewerMotion.curve,
        );
}

List<PopupMenuEntry<T>> _shapedItems<T>(List<PopupMenuEntry<T>> items) {
  final first = items.indexWhere((item) => item is! PopupMenuDivider);
  final last = items.lastIndexWhere((item) => item is! PopupMenuDivider);
  return [
    for (final (index, item) in items.indexed)
      if (item is PopupMenuDivider)
        item
      else
        _ShapedPopupMenuEntry<T>(
          entry: item,
          shape: viewerVerticalMenuItemShape(index - first, last - first + 1),
        ),
  ];
}

class _ShapedPopupMenuEntry<T> extends PopupMenuEntry<T> {
  const _ShapedPopupMenuEntry({required this.entry, required this.shape});

  final PopupMenuEntry<T> entry;
  final ShapeBorder shape;

  @override
  double get height => entry.height;

  @override
  bool represents(T? value) => entry.represents(value);

  @override
  State<_ShapedPopupMenuEntry<T>> createState() =>
      _ShapedPopupMenuEntryState<T>();
}

class _ShapedPopupMenuEntryState<T> extends State<_ShapedPopupMenuEntry<T>> {
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    shape: widget.shape,
    clipBehavior: Clip.antiAlias,
    child: widget.entry,
  );
}

/// Menu content for the tab and pointer overlays that own their own route.
class PopupMenu<T> extends StatelessWidget {
  const PopupMenu({super.key, required this.items});

  final List<PopupMenuEntry<T>> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final menu = theme.popupMenuTheme;
    return Material(
      color: menu.color ?? theme.colorScheme.surfaceContainer,
      elevation: menu.elevation ?? 3,
      shape: viewerMenuShape,
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 112, maxWidth: 280),
        child: IntrinsicWidth(
          child: Semantics(
            role: SemanticsRole.menu,
            explicitChildNodes: true,
            child: SingleChildScrollView(
              primary: false,
              padding: viewerMenuPadding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _shapedItems(items),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
