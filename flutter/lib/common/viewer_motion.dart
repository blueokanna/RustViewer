import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

class ViewerMotion extends PageTransitionsBuilder {
  const ViewerMotion();

  static const duration = Durations.medium2;
  static const curve = Easing.emphasizedDecelerate;
  static Duration interaction(BuildContext context) =>
      enabled(context) ? Durations.short4 : Duration.zero;
  static bool enabled(BuildContext context) =>
      !MediaQuery.disableAnimationsOf(context) &&
      TickerMode.valuesOf(context).enabled;
  static const pages = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: ViewerMotion(),
      TargetPlatform.linux: ViewerMotion(),
      TargetPlatform.fuchsia: ViewerMotion(),
    },
  );

  static Widget surface(
    Widget child,
    Animation<double> progress, {
    AlignmentGeometry alignment = Alignment.center,
    Color backdrop = Colors.transparent,
  }) {
    return CustomPaint(
      painter: backdrop.a == 0 ? null : _AuroraBackdrop(progress, backdrop),
      child: FadeTransition(
        opacity: progress,
        child: _AuroraTransform(
          progress: progress,
          alignment: alignment,
          transform: (value) {
            final scale = .96 + .04 * value.clamp(0.0, 1.0);
            return Matrix4.diagonal3Values(scale, scale, 1);
          },
          child: RepaintBoundary(child: child),
        ),
      ),
    );
  }

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (!enabled(context)) return child;
    return SlideTransition(
      textDirection: Directionality.of(context),
      position: secondaryAnimation.drive(
        Tween(
          begin: Offset.zero,
          end: const Offset(-.035, 0),
        ).chain(CurveTween(curve: curve)),
      ),
      child: SlideTransition(
        textDirection: Directionality.of(context),
        position: animation.drive(
          Tween(
            begin: const Offset(.07, 0),
            end: Offset.zero,
          ).chain(CurveTween(curve: curve)),
        ),
        child: FadeTransition(
          opacity: animation.drive(CurveTween(curve: const Interval(0, .55))),
          child: child,
        ),
      ),
    );
  }
}

class _AuroraBackdrop extends CustomPainter {
  _AuroraBackdrop(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final _paint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    _paint.color = color.withValues(
      alpha: color.a * progress.value.clamp(0.0, 1.0),
    );
    canvas.drawRect(Offset.zero & size, _paint);
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_AuroraBackdrop old) =>
      old.progress != progress || old.color != color;
}

class _AuroraTransform extends SingleChildRenderObjectWidget {
  const _AuroraTransform({
    required this.progress,
    required this.transform,
    this.alignment = Alignment.center,
    required super.child,
  });

  final ValueListenable<double> progress;
  final Matrix4 Function(double) transform;
  final AlignmentGeometry alignment;

  @override
  _RenderAuroraTransform createRenderObject(BuildContext context) =>
      _RenderAuroraTransform(
        progress,
        transform,
        alignment,
        Directionality.maybeOf(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderAuroraTransform renderObject,
  ) {
    renderObject
      ..alignment = alignment
      ..textDirection = Directionality.maybeOf(context)
      ..update(progress, transform);
  }
}

class _RenderAuroraTransform extends RenderTransform {
  _RenderAuroraTransform(
    this._progress,
    this._map,
    AlignmentGeometry alignment,
    TextDirection? direction,
  ) : super(
        transform: _map(_progress.value),
        alignment: alignment,
        textDirection: direction,
      );

  ValueListenable<double> _progress;
  Matrix4 Function(double) _map;

  void update(ValueListenable<double> progress, Matrix4 Function(double) map) {
    if (progress != _progress) {
      if (attached) _progress.removeListener(_updateTransform);
      _progress = progress;
      if (attached) _progress.addListener(_updateTransform);
    }
    _map = map;
    _updateTransform();
  }

  void _updateTransform() => transform = _map(_progress.value);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(_updateTransform);
    _updateTransform();
  }

  @override
  void detach() {
    _progress.removeListener(_updateTransform);
    super.detach();
  }
}

/// Schedules active springs on one Flutter ticker per isolate. Progress can
/// drive paint and layout directly without rebuilding the app on every frame.
class _AuroraScheduler {
  static final instance = _AuroraScheduler();
  final _active = <AuroraProgress>{};
  final _frame = <AuroraProgress>[];
  late final _ticker = Ticker(_tick, debugLabel: 'Aurora motion');
  double time = 0;

  void start(AuroraProgress progress) {
    _active.add(progress);
    if (!_ticker.isActive) _ticker.start();
  }

  void remove(AuroraProgress progress) {
    _active.remove(progress);
    if (_active.isEmpty && _ticker.isActive) {
      _ticker.stop();
      time = 0;
    }
  }

  void _tick(Duration elapsed) {
    time = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    _frame.addAll(_active);
    try {
      for (final progress in _frame) {
        if (_active.contains(progress)) progress._tick(time);
      }
    } finally {
      _frame.clear();
    }
  }
}

/// Redirecting an in-flight transition preserves its current velocity.
class AuroraProgress extends ValueNotifier<double> {
  AuroraProgress(double value) : _target = value, super(value);

  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 440,
    ratio: 1,
  );
  final _scheduler = _AuroraScheduler.instance;
  SpringSimulation? _simulation;
  double _target;
  double _started = 0;

  bool get isMoving => _simulation != null;

  void moveTo(double target, {required bool animate}) {
    if (!animate) {
      _target = target;
      _stop();
      value = target;
      return;
    }
    if (target == _target) return;
    final velocity = _simulation?.dx(_scheduler.time - _started) ?? 0;
    _target = target;
    _started = _scheduler.time;
    _simulation = SpringSimulation(_spring, value, target, velocity);
    _scheduler.start(this);
  }

  void _tick(double now) {
    final simulation = _simulation!;
    final elapsed = now - _started;
    if (simulation.isDone(elapsed)) {
      _stop();
      value = _target;
    } else {
      value = simulation.x(elapsed);
    }
  }

  void _stop() {
    _simulation = null;
    _scheduler.remove(this);
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}

/// Drives a non-gesture PageView and its tab indicator from the same spring.
class AuroraPageController extends PageController {
  AuroraPageController() {
    _progress.addListener(_updatePage);
  }

  final _progress = AuroraProgress(0);

  ValueListenable<double> get progress => _progress;

  void moveToPage(int index, {required bool animate}) {
    final target = index.toDouble();
    final current = position.hasContentDimensions ? page : null;
    if (!animate || current == null) {
      _progress.moveTo(target, animate: false);
      jumpToPage(index);
      return;
    }
    if (!_progress.isMoving) _progress.moveTo(current, animate: false);
    _progress.moveTo(target, animate: true);
  }

  void _updatePage() {
    if (!hasClients || !position.hasContentDimensions) return;
    final pixels = (_progress.value * position.viewportDimension).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (pixels != position.pixels) jumpTo(pixels);
  }

  @override
  void detach(ScrollPosition position) {
    _progress.moveTo(_progress.value, animate: false);
    super.detach(position);
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }
}

/// One selection animation drives both the moving control and its destination.
class AuroraSelection extends StatefulWidget {
  const AuroraSelection({
    super.key,
    required this.index,
    required this.builder,
  });

  final int index;
  final Widget Function(BuildContext, ValueListenable<double>) builder;

  @override
  State<AuroraSelection> createState() => _AuroraSelectionState();
}

class _AuroraSelectionState extends State<AuroraSelection> {
  late final _position = AuroraProgress(widget.index.toDouble());

  @override
  void didUpdateWidget(AuroraSelection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    _position.moveTo(
      widget.index.toDouble(),
      animate: ViewerMotion.enabled(context),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!ViewerMotion.enabled(context)) {
      _position.moveTo(widget.index.toDouble(), animate: false);
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _position);

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }
}

/// Shares the scheduler with selections while the enclosing overlay owns its
/// focus, hit testing and removal.
class AuroraEntrance extends StatefulWidget {
  const AuroraEntrance({
    super.key,
    this.visible = true,
    this.onDismissed,
    required this.builder,
  });

  final bool visible;
  final VoidCallback? onDismissed;
  final Widget Function(BuildContext, ValueListenable<double>) builder;

  @override
  State<AuroraEntrance> createState() => _AuroraEntranceState();
}

class _AuroraEntranceState extends State<AuroraEntrance> {
  late final _progress = AuroraProgress(0)..addListener(_notifyDismissed);
  bool _dismissed = false;

  void _notifyDismissed() {
    if (widget.visible || _progress.value != 0 || _progress.isMoving) return;
    // Also handles an immediate dismissal during an accessibility change.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          !_dismissed &&
          !widget.visible &&
          !_progress.isMoving &&
          _progress.value == 0) {
        _dismissed = true;
        widget.onDismissed?.call();
      }
    });
  }

  void _update() {
    if (widget.visible) _dismissed = false;
    _progress.moveTo(
      widget.visible ? 1 : 0,
      animate: ViewerMotion.enabled(context),
    );
    _notifyDismissed();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(AuroraEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visible != widget.visible) _update();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !widget.visible,
    child: ExcludeFocus(
      excluding: !widget.visible,
      child: ExcludeSemantics(
        excluding: !widget.visible,
        child: widget.builder(context, _progress),
      ),
    ),
  );

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }
}

/// Keeps visited destinations mounted so a change of tabs can animate both
/// surfaces without discarding scroll positions or form state.
class AuroraTabDeck extends StatefulWidget {
  const AuroraTabDeck({
    super.key,
    required this.position,
    required this.index,
    required this.children,
  });

  final ValueListenable<double> position;
  final int index;
  final List<Widget> children;

  @override
  State<AuroraTabDeck> createState() => _AuroraTabDeckState();
}

class _AuroraTabDeckState extends State<AuroraTabDeck> {
  Object _identity(Widget page) => page.key ?? page.runtimeType;
  Object get _active => _identity(widget.children[widget.index]);
  late final _visibility = {_active: AuroraProgress(1)};

  void _updateVisibility() {
    final animate = ViewerMotion.enabled(context);
    final active = _active;
    final identities = widget.children.map(_identity).toSet();
    _visibility.removeWhere((identity, progress) {
      if (identities.contains(identity)) return false;
      // The previous Flow can still be listening until it is updated.
      progress.moveTo(0, animate: false);
      SchedulerBinding.instance.addPostFrameCallback((_) => progress.dispose());
      return true;
    });
    _visibility.putIfAbsent(active, () => AuroraProgress(0));
    for (final entry in _visibility.entries) {
      entry.value.moveTo(entry.key == active ? 1 : 0, animate: animate);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateVisibility();
  }

  @override
  void didUpdateWidget(AuroraTabDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateVisibility();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      for (final (index, page) in widget.children.indexed)
        if (_visibility[_identity(page)] case final visibility?)
          (index: index, page: page, visibility: visibility),
    ];
    return Flow(
      delegate: _AuroraTabCompositor(
        position: widget.position,
        direction: Directionality.of(context),
        pages: [for (final page in pages) (page.index, page.visibility)],
      ),
      children: [
        for (final page in pages)
          TickerMode(
            key: ValueKey(_identity(page.page)),
            enabled: page.index == widget.index,
            child: ExcludeFocus(
              excluding: page.index != widget.index,
              child: ExcludeSemantics(
                excluding: page.index != widget.index,
                child: IgnorePointer(
                  ignoring: page.index != widget.index,
                  child: page.page,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    for (final progress in _visibility.values) {
      progress.dispose();
    }
    super.dispose();
  }
}

/// Flutter's render flow composites cached page layers on spring ticks.
class _AuroraTabCompositor extends FlowDelegate {
  _AuroraTabCompositor({
    required this.position,
    required this.direction,
    required this.pages,
  }) : super(repaint: Listenable.merge([position, ...pages.map((p) => p.$2)]));

  final ValueListenable<double> position;
  final TextDirection direction;
  final List<(int, AuroraProgress)> pages;

  @override
  BoxConstraints getConstraintsForChild(
    int index,
    BoxConstraints constraints,
  ) => BoxConstraints.tight(constraints.biggest);

  @override
  void paintChildren(FlowPaintingContext context) {
    final sign = direction == TextDirection.ltr ? 1.0 : -1.0;
    final current = position.value;
    for (final (child, (index, visibility)) in pages.indexed) {
      final opacity = visibility.value.clamp(0.0, 1.0);
      if (opacity == 0 && !visibility.isMoving) continue;
      final dx = (index - current).clamp(-1.0, 1.0) * sign * 24;
      final scale = 0.985 + 0.015 * opacity;
      final inset = context.size.center(Offset.zero) * (1 - scale);
      context.paintChild(
        child,
        transform: Matrix4.diagonal3Values(scale, scale, 1)
          ..setTranslationRaw(dx + inset.dx, inset.dy, 0),
        opacity: opacity,
      );
    }
  }

  @override
  bool shouldRepaint(_AuroraTabCompositor oldDelegate) => true;
}

/// Morphs the glyph and its color with the same progress as the indicator.
class ViewerSelectionIcon extends StatelessWidget {
  const ViewerSelectionIcon({
    super.key,
    required this.position,
    required this.index,
    required this.child,
    this.selectedColor,
  });

  final ValueListenable<double> position;
  final int index;
  final Widget child;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ValueListenableBuilder<double>(
      valueListenable: position,
      child: child,
      builder: (_, value, icon) {
        final selected = 1 - (value - index).abs().clamp(0.0, 1.0);
        return IconTheme.merge(
          data: IconThemeData(
            fill: selected,
            weight: 400 + selected * 100,
            color: Color.lerp(
              colors.onSurfaceVariant,
              selectedColor ?? colors.onSecondaryContainer,
              selected,
            ),
          ),
          child: icon!,
        );
      },
    );
  }
}

class ViewerTabTransition extends StatelessWidget {
  const ViewerTabTransition({
    super.key,
    required this.position,
    required this.index,
    required this.child,
  });
  final ValueListenable<double> position;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    return ClipRect(
      child: _AuroraTransform(
        progress: position,
        transform: (value) => Matrix4.translationValues(
          (index - value).clamp(-1.0, 1.0) * direction * 12,
          0,
          0,
        ),
        child: RepaintBoundary(child: child),
      ),
    );
  }
}

/// Draws one indicator between the actual bounds of the two adjacent tabs.
/// The viewport and the page animation can move independently.
class AuroraTabStrip extends StatefulWidget {
  const AuroraTabStrip({
    super.key,
    required this.ids,
    required this.progress,
    this.scroll,
    required this.color,
    required this.builder,
    this.underline = false,
  });

  final List<Object> ids;
  final Listenable progress;
  final ScrollController? scroll;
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
    final anchors = [
      for (final id in widget.ids) _anchors.putIfAbsent(id, () => GlobalKey()),
    ];
    final indicator = _TabIndicator(
      _viewport,
      anchors,
      widget.progress,
      widget.scroll,
      widget.color,
      widget.underline,
    );
    return CustomPaint(
      key: _viewport,
      painter: widget.underline ? null : indicator,
      foregroundPainter: widget.underline ? indicator : null,
      child: RepaintBoundary(child: widget.builder(anchors)),
    );
  }
}

class _TabIndicator extends CustomPainter {
  _TabIndicator(
    this.viewport,
    this.anchors,
    this.progress,
    this.scroll,
    this.color,
    this.underline,
  ) : super(repaint: Listenable.merge([progress, scroll]));

  final GlobalKey viewport;
  final List<GlobalKey> anchors;
  final Listenable progress;
  final ScrollController? scroll;
  final Color color;
  final bool underline;
  late final _paint = Paint()..color = color;

  Rect? bounds(int index, RenderBox parent) {
    final tab = anchors[index].currentContext?.findRenderObject();
    if (tab is! RenderBox || !tab.attached || !tab.hasSize) return null;
    return MatrixUtils.transformRect(
      tab.getTransformTo(parent),
      Offset.zero & tab.size,
    );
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
      position = (source as ValueListenable<double>).value;
    }
    if (position < 0) return;
    final selected = position.clamp(0.0, (anchors.length - 1).toDouble());
    final lower = selected.floor();
    final from = bounds(lower, parent);
    final to = lower == selected ? from : bounds(selected.ceil(), parent);
    if (from == null && to == null) return;
    final start = from ?? to!;
    final end = to ?? start;
    final fraction = selected - lower;
    final tab = Rect.lerp(start, end, fraction)!;
    // Move each edge at a different rate so the indicator stretches between
    // destinations and settles to the exact tab bounds at either end.
    final wave = math.sin(math.pi * fraction);
    final stretch = wave * wave * .18;
    final left = tab.left - (end.left - start.left).abs() * stretch;
    final right = tab.right + (end.right - start.right).abs() * stretch;
    final rect = underline
        ? Rect.fromLTRB(left + 8, tab.bottom - 3, right - 8, tab.bottom)
        : Rect.fromLTRB(left, tab.top, right, tab.bottom);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)),
      _paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TabIndicator old) => true;
}
