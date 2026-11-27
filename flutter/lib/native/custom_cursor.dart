import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:rustviewer/common.dart' show isLinux, isWindows;
import 'package:rustviewer/models/model.dart';
import 'package:image/image.dart' as img;

MethodChannel get _cursorChannel => isWindows
    ? SystemChannels.mouseCursor
    : const MethodChannel('com.blue.rustviewer/cursor');

String _cursorMethod(String method) => isWindows ? '$method/windows' : method;

Future<void> deleteCustomCursor(String key) => _cursorChannel
    .invokeMethod<void>(_cursorMethod('deleteCustomCursor'), {'name': key});

resetSystemCursor() {}

MouseCursor buildCursorOfCache(
  CursorModel cursor,
  double scale,
  CursorData? cache,
) {
  if (cache == null) {
    return MouseCursor.defer;
  } else {
    final key = cache.updateGetKey(scale);
    if (!cursor.cachedKeys.contains(key)) {
      // data should be checked here, because it may be changed after `updateGetKey()`
      final data = cache.data;
      if (data == null) {
        return MouseCursor.defer;
      }
      // Square canvases avoid clipping or stray edge pixels on Linux.
      final width = isLinux && cache.rasterWidth < cache.rasterHeight
          ? cache.rasterHeight
          : cache.rasterWidth;
      final height = isLinux ? width : cache.rasterHeight;
      final pixels = isLinux ? _linuxCursorPixels(data, width) : data;
      if (pixels == null) return SystemMouseCursors.basic;

      // The platform channel receives creation before activation.
      unawaited(_registerCursor(key, pixels, width, height, cache));
      cursor.addKey(key);
    }
    return _RemoteMouseCursor(key);
  }
}

Future<void> _registerCursor(
  String key,
  Uint8List pixels,
  int width,
  int height,
  CursorData cache,
) async {
  try {
    await _cursorChannel
        .invokeMethod<String>(_cursorMethod('createCustomCursor'), {
          'name': key,
          'buffer': pixels,
          'width': width,
          'height': height,
          'hotX': cache.hotx,
          'hotY': cache.hoty,
        });
  } on PlatformException catch (error) {
    debugPrint('Could not create the remote mouse cursor (${error.code})');
  }
}

Uint8List? _linuxCursorPixels(Uint8List data, int size) {
  final bitmap = img.decodePng(data);
  if (bitmap == null) return null;
  final square = bitmap.width == size && bitmap.height == size
      ? bitmap
      : img.copyExpandCanvas(
          bitmap,
          newWidth: size,
          newHeight: size,
          position: img.ExpandCanvasPosition.topLeft,
          toImage: img.Image(width: size, height: size, numChannels: 4),
        );
  return square.getBytes(order: img.ChannelOrder.rgba);
}

class _RemoteMouseCursor extends MouseCursor {
  const _RemoteMouseCursor(this.key);

  final String key;

  @override
  MouseCursorSession createSession(int device) =>
      _RemoteCursorSession(this, device);

  @override
  String get debugDescription => 'Remote mouse cursor';

  @override
  bool operator ==(Object other) =>
      other is _RemoteMouseCursor && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

class _RemoteCursorSession extends MouseCursorSession {
  _RemoteCursorSession(_RemoteMouseCursor super.cursor, super.device);

  bool _disposed = false;

  @override
  Future<void> activate() async {
    try {
      await _cursorChannel.invokeMethod<void>(
        _cursorMethod('setCustomCursor'),
        {'name': (cursor as _RemoteMouseCursor).key},
      );
    } on PlatformException {
      if (!_disposed) {
        await SystemMouseCursors.basic.createSession(device).activate();
      }
    }
  }

  @override
  void dispose() => _disposed = true;
}
