import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../viewer_motion.dart';

class AnimatedRotationWidget extends StatefulWidget {
  final VoidCallback onPressed;
  final ValueChanged<bool>? onHover;
  final Widget child;
  final RxBool? spinning;
  const AnimatedRotationWidget({
    super.key,
    required this.onPressed,
    required this.child,
    this.spinning,
    this.onHover,
  });

  @override
  State<AnimatedRotationWidget> createState() => AnimatedRotationWidgetState();
}

class AnimatedRotationWidgetState extends State<AnimatedRotationWidget> {
  final _turns = AuroraProgress(0);
  bool _motionEnabled = false;
  StreamSubscription<bool>? _subscription;

  @override
  void initState() {
    super.initState();
    _turns.addListener(_continueSpinning);
    _listen();
  }

  void _listen() {
    _subscription = widget.spinning?.listen((v) {
      if (v) _rotate();
    });
  }

  void _rotate() {
    if (_motionEnabled && !_turns.isMoving) {
      _turns.moveTo(_turns.value.floorToDouble() + 1, animate: true);
    }
  }

  void _continueSpinning() {
    if (widget.spinning?.value == true) _rotate();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motionEnabled = ViewerMotion.enabled(context);
    if (!_motionEnabled) _turns.moveTo(0, animate: false);
    _continueSpinning();
  }

  @override
  void didUpdateWidget(AnimatedRotationWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.spinning, widget.spinning)) {
      _subscription?.cancel();
      _listen();
      _continueSpinning();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _turns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: () {
        _rotate();
        widget.onPressed();
      },
      onHover: widget.onHover,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: AnimatedBuilder(
          animation: _turns,
          child: widget.child,
          builder: (_, child) =>
              Transform.rotate(angle: _turns.value * 2 * math.pi, child: child),
        ),
      ),
    );
  }
}
