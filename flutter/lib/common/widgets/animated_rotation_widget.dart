import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../viewer_motion.dart';

class AnimatedRotationWidget extends StatefulWidget {
  final VoidCallback onPressed;
  final ValueChanged<bool>? onHover;
  final Widget child;
  final RxBool? spinning;
  const AnimatedRotationWidget(
      {super.key,
      required this.onPressed,
      required this.child,
      this.spinning,
      this.onHover});

  @override
  State<AnimatedRotationWidget> createState() => AnimatedRotationWidgetState();
}

class AnimatedRotationWidgetState extends State<AnimatedRotationWidget> {
  double turns = 0.0;
  StreamSubscription<bool>? _subscription;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    _subscription = widget.spinning?.listen((v) {
      if (v && mounted && !MediaQuery.disableAnimationsOf(context)) {
        setState(() => turns += 1);
      }
    });
  }

  @override
  void didUpdateWidget(AnimatedRotationWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.spinning, widget.spinning)) {
      _subscription?.cancel();
      _listen();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          if (!MediaQuery.disableAnimationsOf(context))
            setState(() => turns += 1);
          widget.onPressed();
        },
        onHover: widget.onHover,
        child: Padding(
            padding: const EdgeInsets.all(4),
            child: AnimatedRotation(
                turns: turns,
                duration: ViewerMotion.interaction(context),
                curve: ViewerMotion.curve,
                onEnd: () {
                  if (mounted &&
                      widget.spinning?.value == true &&
                      !MediaQuery.disableAnimationsOf(context)) {
                    setState(() => turns += 1.0);
                  }
                },
                child: widget.child)));
  }
}
