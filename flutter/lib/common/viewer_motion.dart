import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

class ViewerMotion extends PageTransitionsBuilder {
  const ViewerMotion();

  static const duration = Durations.medium2;
  static const curve = Easing.emphasizedDecelerate;
  static Duration interaction(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Durations.short4;
  static const pages = PageTransitionsTheme(builders: {
    TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.windows: ViewerMotion(),
    TargetPlatform.linux: ViewerMotion(),
    TargetPlatform.fuchsia: ViewerMotion(),
  });

  @override
  Widget buildTransitions<T>(
      PageRoute<T> route,
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return SlideTransition(
      position: secondaryAnimation.drive(
          Tween(begin: Offset.zero, end: const Offset(-.035, 0))
              .chain(CurveTween(curve: curve))),
      child: SlideTransition(
        position: animation.drive(
            Tween(begin: const Offset(.07, 0), end: Offset.zero)
                .chain(CurveTween(curve: curve))),
        child: child,
      ),
    );
  }
}

/// One selection animation drives both the moving control and its destination.
class AuroraSelection extends StatefulWidget {
  const AuroraSelection(
      {super.key, required this.index, required this.builder});

  final int index;
  final Widget Function(BuildContext, Animation<double>) builder;

  @override
  State<AuroraSelection> createState() => _AuroraSelectionState();
}

class _AuroraSelectionState extends State<AuroraSelection>
    with SingleTickerProviderStateMixin {
  late final _position = AnimationController.unbounded(
      vsync: this, value: widget.index.toDouble());

  @override
  void didUpdateWidget(AuroraSelection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    if (MediaQuery.disableAnimationsOf(context) || !TickerMode.of(context)) {
      _position.value = widget.index.toDouble();
    } else {
      _position.animateTo(widget.index.toDouble(),
          duration: ViewerMotion.duration, curve: ViewerMotion.curve);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) || !TickerMode.of(context)) {
      _position.value = widget.index.toDouble();
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _position.view);

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }
}

class ViewerTabTransition extends StatelessWidget {
  const ViewerTabTransition(
      {super.key,
      required this.position,
      required this.index,
      required this.child});
  final Animation<double> position;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    return ClipRect(
        child: AnimatedBuilder(
      animation: position,
      child: child,
      builder: (_, page) => Transform.translate(
        offset: Offset(
            (index - position.value).clamp(-1.0, 1.0) * direction * 12, 0),
        child: page,
      ),
    ));
  }
}

/// Draws one indicator between the actual bounds of the two adjacent tabs.
/// The viewport and the page animation can move independently.
class AuroraTabStrip extends StatefulWidget {
  const AuroraTabStrip({super.key, required this.ids, required this.progress,
    required this.scroll, required this.color, required this.builder,
    this.underline = false});

  final List<Object> ids;
  final Listenable progress;
  final ScrollController scroll;
  final Color color;
  final bool underline;
  final Widget Function(List<GlobalKey> anchors) builder;

  @override
  State<AuroraTabStrip> createState() => _AuroraTabStripState();
}

class _AuroraTabStripState extends State<AuroraTabStrip> {
  final _viewport = GlobalKey();
  final _anchors = <Object, GlobalKey>{};

  @override
  Widget build(BuildContext context) {
    _anchors.removeWhere((id, _) => !widget.ids.contains(id));
    final anchors = [for (final id in widget.ids)
      _anchors.putIfAbsent(id, () => GlobalKey())];
    final indicator = _TabIndicator(_viewport, anchors, widget.progress,
        widget.scroll, widget.color, widget.underline);
    return CustomPaint(key: _viewport,
        painter: widget.underline ? null : indicator,
        foregroundPainter: widget.underline ? indicator : null,
        child: widget.builder(anchors));
  }
}

class _TabIndicator extends CustomPainter {
  _TabIndicator(this.viewport, this.anchors, this.progress, this.scroll,
      this.color, this.underline) : super(repaint: Listenable.merge([progress, scroll]));

  final GlobalKey viewport;
  final List<GlobalKey> anchors;
  final Listenable progress;
  final ScrollController scroll;
  final Color color;
  final bool underline;

  Rect? bounds(int index, RenderBox parent) {
    final tab = anchors[index].currentContext?.findRenderObject();
    if (tab is! RenderBox || !tab.attached || !tab.hasSize) return null;
    return MatrixUtils.transformRect(tab.getTransformTo(parent), Offset.zero & tab.size);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final parent = viewport.currentContext?.findRenderObject();
    if (parent is! RenderBox || anchors.isEmpty) return;
    final source = progress;
    final double position;
    if (source is PageController) {
      position = source.hasClients && source.position.hasContentDimensions
          ? source.page ?? source.initialPage.toDouble()
          : source.initialPage.toDouble();
    } else {
      position = (source as Animation<double>).value;
    }
    if (position < 0 || position > anchors.length - 1) return;
    final lower = position.floor();
    final from = bounds(lower, parent);
    final to = lower == position ? from : bounds(position.ceil(), parent);
    if (from == null && to == null) return;
    final tab = Rect.lerp(from ?? to, to ?? from, position - lower)!;
    final rect = underline
        ? Rect.fromLTRB(tab.left + 8, tab.bottom - 3, tab.right - 8, tab.bottom)
        : tab;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)),
        Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TabIndicator old) => true;
}
