import 'package:flutter/material.dart';

class MenuButton extends StatelessWidget {
  final GestureTapCallback? onPressed;
  final Color color;
  final Color hoverColor;
  final Color? splashColor;
  final Widget child;
  final String? tooltip;
  final EdgeInsetsGeometry padding;
  final bool enableFeedback;
  const MenuButton({
    super.key,
    required this.onPressed,
    required this.color,
    required this.hoverColor,
    required this.child,
    this.splashColor,
    this.tooltip = "",
    this.padding = const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
    this.enableFeedback = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: padding,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        enableFeedback: enableFeedback,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.square(32)),
          backgroundColor: WidgetStatePropertyAll(color),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled))
              return Colors.transparent;
            if (states.contains(WidgetState.pressed)) {
              return splashColor ?? colors.onSurface.withValues(alpha: .10);
            }
            if (states.contains(WidgetState.hovered)) return hoverColor;
            return null;
          }),
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: child,
      ),
    );
  }
}
