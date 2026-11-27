import 'package:flutter/services.dart';

class DesktopScreen {
  const DesktopScreen({
    required this.frame,
    required this.visibleFrame,
    required this.scaleFactor,
  });

  static const _channel = MethodChannel('com.blue.rustviewer/screens');

  final Rect frame;
  final Rect visibleFrame;
  final double scaleFactor;

  factory DesktopScreen._decode(Map<Object?, Object?> value) {
    Rect bounds(String key) {
      final edges = (value[key] as List).cast<num>();
      return Rect.fromLTRB(
        edges[0].toDouble(),
        edges[1].toDouble(),
        edges[2].toDouble(),
        edges[3].toDouble(),
      );
    }

    return DesktopScreen(
      frame: bounds('frame'),
      visibleFrame: bounds('visibleFrame'),
      scaleFactor: (value['scaleFactor'] as num).toDouble(),
    );
  }

  static Future<List<DesktopScreen>> getAll() async {
    final screens = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'getScreens',
    );
    return screens?.map(DesktopScreen._decode).toList() ?? [];
  }

  static Future<DesktopScreen?> forWindow() async {
    final screen = await _channel.invokeMapMethod<Object?, Object?>(
      'getWindowScreen',
    );
    return screen == null ? null : DesktopScreen._decode(screen);
  }
}
