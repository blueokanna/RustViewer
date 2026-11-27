import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';

const _windowChannel = MethodChannel('window_manager');

// The frame coordinates of secondary windows use the same native units as
// saved geometry. Keep the conversion at the window_manager boundary.
Future<void> setWindowFrame(Rect frame) =>
    setSavedWindowBounds(position: frame.topLeft, size: frame.size);

class SessionWindowResizeArea extends StatelessWidget {
  const SessionWindowResizeArea({
    super.key,
    required this.child,
    required this.resizeEdgeSize,
    this.enableResizeEdges,
    this.childPadding = EdgeInsets.zero,
  });

  final Widget child;
  final double resizeEdgeSize;
  final List<ResizeEdge>? enableResizeEdges;
  final EdgeInsets childPadding;

  @override
  Widget build(BuildContext context) => DragToResizeArea(
        resizeEdgeSize: resizeEdgeSize,
        enableResizeEdges: enableResizeEdges,
        child: Padding(padding: childPadding, child: child),
      );
}

// The existing saved geometry uses physical pixels on Windows. GTK and
// AppKit already return coordinates in their native logical units.
Future<Rect> getSavedWindowBounds() async {
  final bounds = await _windowChannel.invokeMapMethod<String, num>(
    'getBounds',
    const {'devicePixelRatio': 1.0},
  );
  if (bounds == null || bounds.isEmpty) {
    throw StateError('Window bounds are unavailable');
  }
  return Rect.fromLTWH(
    bounds['x']!.toDouble(),
    bounds['y']!.toDouble(),
    bounds['width']!.toDouble(),
    bounds['height']!.toDouble(),
  );
}

Future<void> setSavedWindowBounds({Offset? position, Size? size}) async {
  await _windowChannel.invokeMethod<void>('setBounds', {
    'devicePixelRatio': 1.0,
    if (position != null) ...{'x': position.dx, 'y': position.dy},
    if (size != null) ...{'width': size.width, 'height': size.height},
    'animate': false,
  });
}

Future<void> resizeAndAlignWindow(Size size, Alignment alignment) async {
  final position = await calcWindowPosition(size, alignment);
  await windowManager.setSize(size);
  await windowManager.setPosition(position);
}
