import 'package:flutter/services.dart';

class D3d11TextureRenderer {
  static const _channel = MethodChannel('com.blue.rustviewer/d3d11_texture');

  Future<({int id, int handle})> registerTexture() async {
    final values = await _channel.invokeListMethod<int>('registerTexture');
    if (values == null || values.length != 2 || values[1] == 0) {
      throw StateError('Invalid D3D11 texture registration');
    }
    return (id: values[0], handle: values[1]);
  }

  Future<void> unregisterTexture(int id) =>
      _channel.invokeMethod<void>('unregisterTexture', id);
}
