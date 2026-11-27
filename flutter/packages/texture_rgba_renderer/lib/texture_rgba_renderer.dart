import 'package:flutter/services.dart';

class TextureRgbaRenderer {
  static const _channel = MethodChannel('texture_rgba_renderer');

  Future<int> createTexture(int key) async =>
      await _channel.invokeMethod<int>('createTexture', {'key': key}) ?? -1;

  Future<int> getTexturePtr(int key) async =>
      await _channel.invokeMethod<int>('getTexturePtr', {'key': key}) ?? 0;

  Future<bool> closeTexture(int key) async =>
      await _channel.invokeMethod<bool>('closeTexture', {'key': key}) ?? false;
}
