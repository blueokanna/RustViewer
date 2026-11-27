import 'package:rustviewer/native/bridge/flutter_ffi.dart'
    if (dart.library.html) 'package:rustviewer/web/bridge.dart' as bind;
import 'package:flutter/material.dart';
import 'package:rustviewer/common/shared_state.dart';
import 'package:rustviewer/consts.dart';
import 'package:rustviewer/models/model.dart';
import 'package:get/get.dart';
import 'package:texture_rgba_renderer/d3d11_texture_renderer.dart';

import '../../common.dart';
import './platform_model.dart';

import 'package:texture_rgba_renderer/texture_rgba_renderer.dart'
    if (dart.library.html) 'package:rustviewer/web/texture_rgba_renderer.dart';

class _PixelbufferTexture {
  int _textureKey = -1;
  int _display = 0;
  SessionID? _sessionId;
  Future<void>? _creation;
  bool _registered = false;
  bool _destroying = false;
  int? _id;

  final textureRenderer = TextureRgbaRenderer();

  int get display => _display;

  void create(int d, SessionID sessionId, FFI ffi) {
    _display = d;
    _textureKey = bind.getNextTextureKey();
    _sessionId = sessionId;

    _creation = _createTexture(ffi);
  }

  Future<void> _createTexture(FFI ffi) async {
    try {
      final id = await textureRenderer.createTexture(_textureKey);
      _id = id;
      if (id == -1 || _destroying) return;
      final handle = await textureRenderer.getTexturePtr(_textureKey);
      if (handle == 0 || _destroying) return;
      platformFFI.registerPixelbufferTexture(_sessionId!, display, handle);
      _registered = true;
      ffi.textureModel.setRgbaTextureId(display: display, id: id);
      debugPrint(
        'create pixelbuffer texture: peerId: ${ffi.id} display:$display, textureId:$id',
      );
    } catch (error) {
      debugPrint('Failed to create pixelbuffer texture: $error');
    }
  }

  Future<void> destroy(bool unregisterTexture, FFI ffi) async {
    if (_destroying || _textureKey == -1 || _sessionId == null) return;
    _destroying = true;
    try {
      if (unregisterTexture && _registered) {
        platformFFI.registerPixelbufferTexture(_sessionId!, display, 0);
      }
      await _creation;
      if (_id != null && _id != -1) {
        await textureRenderer.closeTexture(_textureKey);
        debugPrint(
          'destroy pixelbuffer texture: peerId: ${ffi.id} display:$display, textureId:$_id',
        );
      }
    } catch (error) {
      debugPrint('Failed to close pixelbuffer texture: $error');
    } finally {
      _textureKey = -1;
      _registered = false;
      _destroying = false;
    }
  }
}

class _GpuTexture {
  SessionID? _sessionId;
  final support = bind.mainHasGpuTextureRender();
  Future<void>? _creation;
  bool _registered = false;
  bool _destroying = false;
  int _display = 0;
  int? _id;

  final gpuTextureRenderer = D3d11TextureRenderer();

  void create(int d, SessionID sessionId, FFI ffi) {
    if (!support) return;
    _sessionId = sessionId;
    _display = d;
    _creation = _createTexture(ffi);
  }

  Future<void> _createTexture(FFI ffi) async {
    try {
      final texture = await gpuTextureRenderer.registerTexture();
      _id = texture.id;
      if (_destroying) return;
      platformFFI.registerGpuTexture(_sessionId!, _display, texture.handle);
      _registered = true;
      ffi.textureModel.setGpuTextureId(display: _display, id: texture.id);
    } catch (error) {
      debugPrint('Failed to create D3D11 texture: $error');
    }
  }

  Future<void> destroy(bool unregisterTexture) async {
    if (_destroying || _sessionId == null) return;
    _destroying = true;
    try {
      if (unregisterTexture && _registered) {
        platformFFI.registerGpuTexture(_sessionId!, _display, 0);
      }
      await _creation;
      final id = _id;
      if (id != null) await gpuTextureRenderer.unregisterTexture(id);
    } catch (error) {
      debugPrint('Failed to close D3D11 texture: $error');
    } finally {
      _sessionId = null;
      _destroying = false;
    }
  }
}

class _Control {
  RxInt textureID = (-1).obs;

  int _rgbaTextureId = -1;
  int get rgbaTextureId => _rgbaTextureId;
  int _gpuTextureId = -1;
  int get gpuTextureId => _gpuTextureId;
  bool _isGpuTexture = false;
  bool get isGpuTexture => _isGpuTexture;

  setTextureType({bool gpuTexture = false}) {
    _isGpuTexture = gpuTexture;
    textureID.value = _isGpuTexture ? gpuTextureId : rgbaTextureId;
  }

  setRgbaTextureId(int id) {
    _rgbaTextureId = id;
    textureID.value = _isGpuTexture ? gpuTextureId : rgbaTextureId;
  }

  setGpuTextureId(int id) {
    _gpuTextureId = id;
    textureID.value = _isGpuTexture ? gpuTextureId : rgbaTextureId;
  }
}

class TextureModel {
  final WeakReference<FFI> parent;
  final Map<int, _Control> _control = {};
  final Map<int, _PixelbufferTexture> _pixelbufferRenderTextures = {};
  final Map<int, _GpuTexture> _gpuRenderTextures = {};

  TextureModel(this.parent);

  setTextureType({required int display, required bool gpuTexture}) {
    debugPrint("setTextureType: display=$display, isGpuTexture=$gpuTexture");
    ensureControl(display);
    _control[display]?.setTextureType(gpuTexture: gpuTexture);
    // For versions that do not support multiple displays, the display parameter is always 0, need set type of current display
    final ffi = parent.target;
    if (ffi == null) return;
    if (!ffi.ffiModel.pi.isSupportMultiDisplay) {
      final currentDisplay = CurrentDisplayState.find(ffi.id).value;
      if (currentDisplay != display) {
        debugPrint(
            "setTextureType: currentDisplay=$currentDisplay, isGpuTexture=$gpuTexture");
        ensureControl(currentDisplay);
        _control[currentDisplay]?.setTextureType(gpuTexture: gpuTexture);
      }
    }
  }

  setRgbaTextureId({required int display, required int id}) {
    ensureControl(display);
    _control[display]?.setRgbaTextureId(id);
  }

  setGpuTextureId({required int display, required int id}) {
    ensureControl(display);
    _control[display]?.setGpuTextureId(id);
  }

  RxInt getTextureId(int display) {
    ensureControl(display);
    return _control[display]!.textureID;
  }

  updateCurrentDisplay(int curDisplay) {
    if (isWeb) return;
    final ffi = parent.target;
    if (ffi == null) return;
    tryCreateTexture(int idx) {
      if (!_pixelbufferRenderTextures.containsKey(idx)) {
        final renderTexture = _PixelbufferTexture();
        _pixelbufferRenderTextures[idx] = renderTexture;
        renderTexture.create(idx, ffi.sessionId, ffi);
      }
      if (!_gpuRenderTextures.containsKey(idx)) {
        final renderTexture = _GpuTexture();
        _gpuRenderTextures[idx] = renderTexture;
        renderTexture.create(idx, ffi.sessionId, ffi);
      }
    }

    tryRemoveTexture(int idx) {
      _control.remove(idx);
      if (_pixelbufferRenderTextures.containsKey(idx)) {
        _pixelbufferRenderTextures[idx]!.destroy(true, ffi);
        _pixelbufferRenderTextures.remove(idx);
      }
      if (_gpuRenderTextures.containsKey(idx)) {
        _gpuRenderTextures[idx]!.destroy(true);
        _gpuRenderTextures.remove(idx);
      }
    }

    if (curDisplay == kAllDisplayValue) {
      final displays = ffi.ffiModel.pi.getCurDisplays();
      for (var i = 0; i < displays.length; i++) {
        tryCreateTexture(i);
      }
    } else {
      tryCreateTexture(curDisplay);
      for (var i = 0; i < ffi.ffiModel.pi.displays.length; i++) {
        if (i != curDisplay) {
          tryRemoveTexture(i);
        }
      }
    }
  }

  onRemotePageDispose(bool closeSession) async {
    final ffi = parent.target;
    if (ffi == null) return;
    for (final texture in _pixelbufferRenderTextures.values) {
      await texture.destroy(closeSession, ffi);
    }
    for (final texture in _gpuRenderTextures.values) {
      await texture.destroy(closeSession);
    }
  }

  onViewCameraPageDispose(bool closeSession) async {
    final ffi = parent.target;
    if (ffi == null) return;
    for (final texture in _pixelbufferRenderTextures.values) {
      await texture.destroy(closeSession, ffi);
    }
    for (final texture in _gpuRenderTextures.values) {
      await texture.destroy(closeSession);
    }
  }

  ensureControl(int display) {
    var ctl = _control[display];
    if (ctl == null) {
      ctl = _Control();
      _control[display] = ctl;
    }
  }
}
