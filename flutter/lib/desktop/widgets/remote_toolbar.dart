import 'package:rustviewer/common/viewer_motion.dart';
import 'package:rustviewer/common/viewer_symbols.dart';
import 'package:rustviewer/common/viewer_theme.dart';
import 'package:rustviewer/native/bridge/flutter_ffi.dart'
    if (dart.library.html) 'package:rustviewer/web/bridge.dart'
    as bind;
import 'dart:convert';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rustviewer/common/widgets/audio_input.dart';
import 'package:rustviewer/common/widgets/dialog.dart';
import 'package:rustviewer/common/widgets/toolbar.dart';
import 'package:rustviewer/models/chat_model.dart';
import 'package:rustviewer/models/state_model.dart';
import 'package:rustviewer/consts.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:debounce_throttle/debounce_throttle.dart';
import 'package:rustviewer/native/desktop_window.dart';
import 'package:window_manager/window_manager.dart';
import 'package:rustviewer/native/desktop_screen.dart';

import '../../common.dart';
import '../../models/model.dart';
import '../../common/shared_state.dart';
import './popup_menu.dart';
import './kb_layout_type_chooser.dart';
import 'package:rustviewer/utils/scale.dart';
import 'package:rustviewer/common/widgets/custom_scale_base.dart';

enum _ToolbarEdge { top, right, bottom, left }

_ToolbarEdge _parseToolbarEdge(String? s) {
  switch (s) {
    case 'right':
      return _ToolbarEdge.right;
    case 'bottom':
      return _ToolbarEdge.bottom;
    case 'left':
      return _ToolbarEdge.left;
    default:
      return _ToolbarEdge.top;
  }
}

String _toolbarEdgeToString(_ToolbarEdge e) {
  switch (e) {
    case _ToolbarEdge.top:
      return 'top';
    case _ToolbarEdge.right:
      return 'right';
    case _ToolbarEdge.bottom:
      return 'bottom';
    case _ToolbarEdge.left:
      return 'left';
  }
}

bool _isHorizontalEdge(_ToolbarEdge e) =>
    e == _ToolbarEdge.top || e == _ToolbarEdge.bottom;

const _legacyRemoteMenubarDragX = 'remote-menubar-drag-x';

double _clampToolbarFraction(double fraction, double left, double right) {
  if (fraction < left) fraction = left;
  if (fraction > right) fraction = right;
  return fraction;
}

Size _toolbarSizeForEdge(_ToolbarEdge edge, Size? measured) {
  final isHorizontal = _isHorizontalEdge(edge);
  final fallback = isHorizontal ? const Size(360, 40) : const Size(40, 360);
  final size = measured ?? fallback;
  final long = size.longestSide;
  final short = size.shortestSide;
  return Size(isHorizontal ? long : short, isHorizontal ? short : long);
}

Offset _toolbarOffsetForEdge({
  required _ToolbarEdge edge,
  required double fraction,
  required Size parentSize,
  required Size toolbarSize,
}) {
  final xTravel = parentSize.width - toolbarSize.width;
  final yTravel = parentSize.height - toolbarSize.height;
  switch (edge) {
    case _ToolbarEdge.top:
      return Offset(xTravel * fraction, 0);
    case _ToolbarEdge.bottom:
      return Offset(xTravel * fraction, yTravel);
    case _ToolbarEdge.left:
      return Offset(0, yTravel * fraction);
    case _ToolbarEdge.right:
      return Offset(xTravel, yTravel * fraction);
  }
}

double _fractionForAlignedDrag({
  required double cursor,
  required double grabOffset,
  required double parentExtent,
  required double toolbarExtent,
  required double left,
  required double right,
}) {
  final travelExtent = parentExtent - toolbarExtent;
  if (travelExtent <= 0) {
    return _clampToolbarFraction(0.5, left, right);
  }
  return _clampToolbarFraction(
    (cursor - grabOffset) / travelExtent,
    left,
    right,
  );
}

({double left, double right}) _fractionBoundsForEdge(
  _ToolbarEdge edge,
  double left,
  double right,
) {
  return _isHorizontalEdge(edge)
      ? (left: left, right: right)
      : (left: 0, right: 1);
}

String _toolbarRawFraction({
  required bool multiEdgeEnabled,
  required _ToolbarEdge edge,
  required String? savedFraction,
  required String? legacyFraction,
}) {
  if (!multiEdgeEnabled) {
    return (legacyFraction != null && legacyFraction.isNotEmpty)
        ? legacyFraction
        : '0.5';
  }
  if (savedFraction != null && savedFraction.isNotEmpty) {
    return savedFraction;
  }
  if (edge == _ToolbarEdge.top &&
      legacyFraction != null &&
      legacyFraction.isNotEmpty) {
    return legacyFraction;
  }
  return '0.5';
}

// Returns the alignment for the wrapper Align that positions the entire
// toolbar against the given edge at the given fraction along that edge.
// Alignment uses [-1, 1] coordinates (0 = center).
Alignment _alignmentForEdge(_ToolbarEdge edge, double fraction) {
  final f = fraction * 2 - 1;
  switch (edge) {
    case _ToolbarEdge.top:
      return Alignment(f, -1);
    case _ToolbarEdge.bottom:
      return Alignment(f, 1);
    case _ToolbarEdge.left:
      return Alignment(-1, f);
    case _ToolbarEdge.right:
      return Alignment(1, f);
  }
}

// The drag handle hangs off the side of the toolbar facing away from the
// docked edge, so the icons themselves sit flush against that edge.
BorderRadius _collapseHandleBorderRadius(_ToolbarEdge edge) {
  const r = Radius.circular(18);
  switch (edge) {
    case _ToolbarEdge.top:
      return const BorderRadius.vertical(bottom: r);
    case _ToolbarEdge.bottom:
      return const BorderRadius.vertical(top: r);
    case _ToolbarEdge.left:
      return const BorderRadius.horizontal(right: r);
    case _ToolbarEdge.right:
      return const BorderRadius.horizontal(left: r);
  }
}

int _monitorMenuQuarterTurns(_ToolbarEdge edge) {
  switch (edge) {
    case _ToolbarEdge.left:
      return 1;
    case _ToolbarEdge.right:
      return 3;
    case _ToolbarEdge.top:
    case _ToolbarEdge.bottom:
      return 0;
  }
}

class _ToolbarDockingOptions {
  _ToolbarDockingOptions({
    required this.edge,
    required this.fraction,
    required this.multiEdgeEnabled,
  });

  _ToolbarEdge edge;
  double fraction;
  bool multiEdgeEnabled;
}

final _toolbarDockingOptionsBySession = <String, _ToolbarDockingOptions>{};

String _toolbarDockingCacheKey(SessionID sessionId) => sessionId.toString();

_ToolbarDockingOptions? _cachedToolbarDockingOptions(SessionID sessionId) =>
    _toolbarDockingOptionsBySession[_toolbarDockingCacheKey(sessionId)];

void _cacheToolbarDockingOptions({
  required SessionID sessionId,
  required _ToolbarEdge edge,
  required double fraction,
  required bool multiEdgeEnabled,
}) {
  final key = _toolbarDockingCacheKey(sessionId);
  final cached = _toolbarDockingOptionsBySession[key];
  if (cached == null) {
    _toolbarDockingOptionsBySession[key] = _ToolbarDockingOptions(
      edge: edge,
      fraction: fraction,
      multiEdgeEnabled: multiEdgeEnabled,
    );
    return;
  }
  cached.edge = edge;
  cached.fraction = fraction;
  cached.multiEdgeEnabled = multiEdgeEnabled;
}

class ToolbarState {
  late RxBool _pin;

  RxBool collapse = false.obs;
  RxBool hide = false.obs;

  // Track initialization state to prevent flickering
  final RxBool initialized = false.obs;
  bool _isInitializing = false;

  ToolbarState() {
    _pin = RxBool(false);
    final s = bind.getLocalFlutterOption(k: kOptionRemoteMenubarState);
    if (s.isEmpty) {
      return;
    }

    try {
      final m = jsonDecode(s);
      if (m != null) {
        _pin = RxBool(m['pin'] ?? false);
      }
    } catch (e) {
      debugPrint('Failed to decode toolbar state ${e.toString()}');
    }
  }

  bool get pin => _pin.value;

  /// Initialize all toolbar states from session options.
  /// This should be called once when the toolbar is first created.
  Future<void> init(SessionID sessionId) async {
    if (initialized.value || _isInitializing) return;
    _isInitializing = true;

    try {
      // Load both states in parallel for better performance
      final results = await Future.wait([
        bind.sessionGetToggleOption(
          sessionId: sessionId,
          arg: kOptionCollapseToolbar,
        ),
        bind.sessionGetToggleOption(
          sessionId: sessionId,
          arg: kOptionHideToolbar,
        ),
      ]);

      collapse.value = results[0] ?? false;
      hide.value = results[1] ?? false;
    } finally {
      _isInitializing = false;
      initialized.value = true;
    }
  }

  switchCollapse(SessionID sessionId) async {
    bind.sessionToggleOption(
      sessionId: sessionId,
      value: kOptionCollapseToolbar,
    );
    collapse.value = !collapse.value;
  }

  // Switch hide state for entire toolbar visibility
  switchHide(SessionID sessionId) async {
    bind.sessionToggleOption(sessionId: sessionId, value: kOptionHideToolbar);
    hide.value = !hide.value;
  }

  switchPin() async {
    _pin.value = !_pin.value;
    // Save everytime changed, as this func will not be called frequently
    await _savePin();
  }

  setPin(bool v) async {
    if (_pin.value != v) {
      _pin.value = v;
      // Save everytime changed, as this func will not be called frequently
      await _savePin();
    }
  }

  _savePin() async {
    bind.setLocalFlutterOption(
      k: kOptionRemoteMenubarState,
      v: jsonEncode({'pin': _pin.value}),
    );
  }
}

class _ToolbarTheme {
  static const double handleSize = 36;
  static const double dividerHeight = 12.0;

  static const double buttonSize = 40;
  static const double buttonHMargin = 2;
  static const double buttonVMargin = 3;
  static const double iconRadius = 20;
  static const double elevation = 3;

  static double dividerSpaceToAction = isWindows ? 8 : 14;

  static Color borderColor(BuildContext context) =>
      Theme.of(context).colorScheme.outlineVariant;

  static Color dividerColor(BuildContext context) => borderColor(context);

  static MenuStyle defaultMenuStyle(BuildContext context) =>
      viewerVerticalMenuStyle.copyWith(
        backgroundColor: WidgetStatePropertyAll(
          Theme.of(context).colorScheme.surfaceContainerHigh,
        ),
        side: WidgetStatePropertyAll(
          BorderSide(width: 1, color: borderColor(context)),
        ),
      );

  static ButtonStyle iconButtonStyle(
    BuildContext context, {
    double selection = 0,
    bool destructive = false,
    bool animateStyle = true,
  }) {
    final colors = Theme.of(context).colorScheme;
    final foreground = destructive
        ? colors.onErrorContainer
        : Color.lerp(
            colors.onSurfaceVariant,
            colors.onSecondaryContainer,
            selection,
          )!;
    return ButtonStyle(
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      minimumSize: const WidgetStatePropertyAll(Size.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      animationDuration: animateStyle
          ? ViewerMotion.interaction(context)
          : Duration.zero,
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? colors.onSurface.withValues(alpha: .38)
            : foreground,
      ),
      iconColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? colors.onSurface.withValues(alpha: .38)
            : foreground,
      ),
      iconSize: const WidgetStatePropertyAll(22),
      backgroundColor: WidgetStatePropertyAll(
        destructive
            ? colors.errorContainer
            : colors.secondaryContainer.withValues(alpha: selection),
      ),
      overlayColor: WidgetStatePropertyAll(foreground.withValues(alpha: .10)),
      shape: WidgetStateProperty.resolveWith(
        (states) => RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            states.contains(WidgetState.pressed)
                ? 8
                : iconRadius + (12 - iconRadius) * selection,
          ),
        ),
      ),
    );
  }
}

typedef DismissFunc = void Function();

class RemoteMenuEntry {
  static MenuEntryButton<String> insertLock(
    SessionID sessionId,
    EdgeInsets? padding, {
    DismissFunc? dismissFunc,
    DismissCallback? dismissCallback,
  }) {
    return MenuEntryButton<String>(
      childBuilder: (TextStyle? style) =>
          Text(translate('Insert Lock'), style: style),
      proc: () {
        bind.sessionLockScreen(sessionId: sessionId);
        if (dismissFunc != null) {
          dismissFunc();
        }
      },
      padding: padding,
      dismissOnClicked: true,
      dismissCallback: dismissCallback,
    );
  }

  static insertCtrlAltDel(
    SessionID sessionId,
    EdgeInsets? padding, {
    DismissFunc? dismissFunc,
    DismissCallback? dismissCallback,
  }) {
    return MenuEntryButton<String>(
      childBuilder: (TextStyle? style) =>
          Text(translate("Insert Ctrl + Alt + Del"), style: style),
      proc: () {
        bind.sessionCtrlAltDel(sessionId: sessionId);
        if (dismissFunc != null) {
          dismissFunc();
        }
      },
      padding: padding,
      dismissOnClicked: true,
      dismissCallback: dismissCallback,
    );
  }
}

class RemoteToolbar extends StatefulWidget {
  final String id;
  final FFI ffi;
  final ToolbarState state;
  final Function(int, Function(bool)) onEnterOrLeaveImageSetter;
  final Function(int) onEnterOrLeaveImageCleaner;
  final Function(VoidCallback) setRemoteState;

  RemoteToolbar({
    Key? key,
    required this.id,
    required this.ffi,
    required this.state,
    required this.onEnterOrLeaveImageSetter,
    required this.onEnterOrLeaveImageCleaner,
    required this.setRemoteState,
  }) : super(key: key);

  @override
  State<RemoteToolbar> createState() => _RemoteToolbarState();
}

class _RemoteToolbarState extends State<RemoteToolbar> {
  late Debouncer<int> _debouncerHide;
  bool _isCursorOverImage = false;
  final _fraction = 0.5.obs;
  final _edge = _ToolbarEdge.top.obs;
  final _dragging = false.obs;
  // Live drag preview: where the toolbar would dock if the user dropped now.
  final _previewEdge = Rxn<_ToolbarEdge>();
  final _previewFraction = Rxn<double>();
  // Measured size of the live toolbar, so the preview ghost matches reality
  // (collapsed handle vs expanded toolbar). Updated after every layout pass.
  final _toolbarSize = Rxn<Size>();
  final _toolbarKey = GlobalKey(debugLabel: 'remote_toolbar_root');
  // When false (default), the toolbar stays on the top edge and the drag
  // handle just slides it horizontally — preserving long-standing UX while
  // still fixing the bug where dragging only moved the handle. When true,
  // the user has opted into multi-edge docking with nearest-edge snap.
  // Kept in sync after settings-triggered rebuilds.
  final _multiEdgeEnabled = false.obs;
  final _dockingOptionsInitialized = false.obs;
  bool _pendingDockingOptionSync = false;
  int _dockingOptionSyncSerial = 0;
  int _dragEpoch = 0;

  void _setFullscreen(bool v) {
    stateGlobal.setFullscreen(v);
    // stateGlobal.fullscreen is RxBool now, no need to call setState.
    // setState(() {});
  }

  RxBool get collapse => widget.state.collapse;
  RxBool get hide => widget.state.hide;
  bool get pin => widget.state.pin;

  PeerInfo get pi => widget.ffi.ffiModel.pi;
  FfiModel get ffiModel => widget.ffi.ffiModel;

  triggerAutoHide() => _debouncerHide.value = _debouncerHide.value + 1;

  void _minimize() async => await windowManager.minimize();

  Future<void> _syncDockingOptions({required bool force}) async {
    final syncSerial = ++_dockingOptionSyncSerial;
    if (_dragging.isTrue) {
      _deferDockingOptionsSync();
      return;
    }
    final dragEpoch = _dragEpoch;

    // Use the canonical helper so the option's documented default semantics
    // apply (allow-* prefix => default false). Keeping it raw-string would
    // diverge from how _OptionCheckBox displays the same key.
    final multiEdgeEnabled = mainGetLocalBoolOptionSync(
      kOptionAllowMultiEdgeToolbarDock,
    );
    final cached = _cachedToolbarDockingOptions(widget.ffi.sessionId);
    if (cached == null && pi.isSet.isFalse) {
      return;
    }
    final hadDockingOptions = cached != null;
    final wasMultiEdgeEnabled =
        cached?.multiEdgeEnabled ?? _multiEdgeEnabled.value;
    if (!force &&
        hadDockingOptions &&
        wasMultiEdgeEnabled == multiEdgeEnabled) {
      _pendingDockingOptionSync = false;
      return;
    }

    final savedFraction = await bind.sessionGetOption(
      sessionId: widget.ffi.sessionId,
      arg: kOptionRemoteMenubarFraction,
    );
    // Backward compat: legacy horizontal-only position.
    final legacyFraction = await bind.sessionGetOption(
      sessionId: widget.ffi.sessionId,
      arg: _legacyRemoteMenubarDragX,
    );
    if (!mounted || syncSerial != _dockingOptionSyncSerial) return;

    var nextEdge = _edge.value;
    var savedFractionForNextEdge = savedFraction;
    var keepCurrentPosition = false;
    if (!multiEdgeEnabled) {
      nextEdge = _ToolbarEdge.top;
    } else if (force || wasMultiEdgeEnabled || cached == null) {
      final edgeStr = await bind.sessionGetOption(
        sessionId: widget.ffi.sessionId,
        arg: kOptionRemoteMenubarEdge,
      );
      if (!mounted || syncSerial != _dockingOptionSyncSerial) return;
      nextEdge = _parseToolbarEdge(edgeStr);
    } else {
      // The setting changed from top-only to multi-edge while this toolbar is
      // already visible. Keep its current position instead of jumping to the
      // last saved multi-edge dock.
      nextEdge = cached.edge;
      savedFractionForNextEdge = cached.fraction.toString();
      keepCurrentPosition = true;
    }

    final rawFraction = _toolbarRawFraction(
      multiEdgeEnabled: multiEdgeEnabled,
      edge: nextEdge,
      savedFraction: savedFractionForNextEdge,
      legacyFraction: legacyFraction,
    );
    // Clamp to the saved drag-bound contract so a corrupted or out-of-range
    // saved value can't bypass it until the user drags again.
    final dragLeft =
        double.tryParse(
          bind.mainGetLocalOption(key: kOptionRemoteMenubarDragLeft),
        ) ??
        0.0;
    final dragRight =
        double.tryParse(
          bind.mainGetLocalOption(key: kOptionRemoteMenubarDragRight),
        ) ??
        1.0;
    final fractionBounds = _fractionBoundsForEdge(
      nextEdge,
      dragLeft,
      dragRight,
    );
    final nextFraction = (double.tryParse(rawFraction) ?? 0.5)
        .clamp(fractionBounds.left, fractionBounds.right)
        .toDouble();
    if (!mounted || syncSerial != _dockingOptionSyncSerial) return;
    if (_dragging.isTrue || dragEpoch != _dragEpoch) {
      _deferDockingOptionsSync();
      return;
    }
    _edge.value = nextEdge;
    _fraction.value = nextFraction;
    _multiEdgeEnabled.value = multiEdgeEnabled;
    _dockingOptionsInitialized.value = true;
    _cacheToolbarDockingOptions(
      sessionId: widget.ffi.sessionId,
      edge: nextEdge,
      fraction: nextFraction,
      multiEdgeEnabled: multiEdgeEnabled,
    );
    _pendingDockingOptionSync = false;
    if (!multiEdgeEnabled || keepCurrentPosition) {
      bind.sessionPeerOption(
        sessionId: widget.ffi.sessionId,
        name: kOptionRemoteMenubarEdge,
        value: _toolbarEdgeToString(nextEdge),
      );
      bind.sessionPeerOption(
        sessionId: widget.ffi.sessionId,
        name: kOptionRemoteMenubarFraction,
        value: nextFraction.toString(),
      );
    }
  }

  void _deferDockingOptionsSync() {
    _pendingDockingOptionSync = true;
    if (_dragging.isFalse) {
      _syncDockingOptionsAfterDragIfNeeded();
    }
  }

  void _markToolbarDragEpoch() {
    ++_dragEpoch;
  }

  void _syncDockingOptionsAfterDragIfNeeded() {
    if (!_pendingDockingOptionSync) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _syncDockingOptions(force: false);
    });
  }

  @override
  initState() {
    super.initState();

    final cached = _cachedToolbarDockingOptions(widget.ffi.sessionId);
    final multiEdgeEnabled = mainGetLocalBoolOptionSync(
      kOptionAllowMultiEdgeToolbarDock,
    );
    final shouldResetToTop =
        cached != null && cached.multiEdgeEnabled && !multiEdgeEnabled;
    if (cached != null && !shouldResetToTop) {
      _edge.value = cached.edge;
      _fraction.value = cached.fraction;
      _multiEdgeEnabled.value = multiEdgeEnabled;
      _dockingOptionsInitialized.value = true;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _syncDockingOptions(force: cached == null || shouldResetToTop);
      // Initialize toolbar states (collapse, hide) from session options
      widget.state.init(widget.ffi.sessionId);
    });

    _debouncerHide = Debouncer<int>(
      Duration(milliseconds: 5000),
      onChanged: _debouncerHideProc,
      initialValue: 0,
    );

    widget.onEnterOrLeaveImageSetter(identityHashCode(this), (enter) {
      if (enter) {
        triggerAutoHide();
        _isCursorOverImage = true;
      } else {
        _isCursorOverImage = false;
      }
    });
  }

  @override
  void didUpdateWidget(covariant RemoteToolbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _syncDockingOptions(force: false);
    });
  }

  _debouncerHideProc(int v) {
    if (!pin && collapse.isFalse && _isCursorOverImage && _dragging.isFalse) {
      collapse.value = true;
    }
  }

  @override
  dispose() {
    ++_dockingOptionSyncSerial;
    widget.onEnterOrLeaveImageCleaner(identityHashCode(this));
    super.dispose();
  }

  void _measureToolbar() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _dragging.isTrue) return;
      final renderBox = _toolbarKey.currentContext?.findRenderObject();
      if (renderBox is RenderBox && renderBox.hasSize) {
        _toolbarSize.value = renderBox.size;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Wait for initialization to complete to prevent flickering
      if (!widget.state.initialized.value ||
          !_dockingOptionsInitialized.value) {
        return const SizedBox.shrink();
      }
      // If toolbar is hidden, return empty widget
      if (hide.value) {
        return const SizedBox.shrink();
      }
      final edge = _edge.value;
      final isHorizontal = _isHorizontalEdge(edge);

      _measureToolbar();
      final toolbar = Align(
        alignment: _alignmentForEdge(edge, _fraction.value),
        child: NotificationListener<SizeChangedLayoutNotification>(
          onNotification: (_) {
            _measureToolbar();
            return false;
          },
          child: SizeChangedLayoutNotifier(
            key: _toolbarKey,
            child: _buildToolbar(context, edge, isHorizontal, collapse.isFalse),
          ),
        ),
      );

      // Always return the Stack — even when not dragging — so the toolbar's
      // position in the Element tree stays stable. Wrapping/unwrapping it
      // mid-drag was killing the Draggable's gesture state.
      return Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: Obx(() {
              final pe = _previewEdge.value;
              final pf = _previewFraction.value;
              if (!_dragging.isTrue || pe == null || pf == null) {
                return const SizedBox.shrink();
              }
              return _buildDragPreview(context, pe, pf, _toolbarSize.value);
            }),
          ),
          toolbar,
        ],
      );
    });
  }

  Widget _buildDragPreview(
    BuildContext context,
    _ToolbarEdge edge,
    double fraction,
    Size? measured,
  ) {
    final color = Theme.of(context).colorScheme.primary;
    // Use the measured live toolbar size so collapsed vs expanded looks
    // right. The current orientation may differ from the preview orientation
    // (e.g. dragging a top-docked toolbar toward the left edge), so swap the
    // long/short axes when previewing a different orientation.
    final previewSize = _toolbarSizeForEdge(edge, measured);
    return Align(
      alignment: _alignmentForEdge(edge, fraction),
      child: Container(
        width: previewSize.width,
        height: previewSize.height,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withValues(alpha: 0.7), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDraggableCollapse(
    BuildContext context,
    _ToolbarEdge edge,
    bool isHorizontal,
    ValueListenable<double> progress,
  ) {
    return Obx(() {
      if (collapse.isFalse && _dragging.isFalse) {
        triggerAutoHide();
      }
      final borderRadius = _collapseHandleBorderRadius(edge);
      return Offstage(
        offstage: _dragging.isTrue,
        child: Material(
          elevation: _ToolbarTheme.elevation,
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          shadowColor: Theme.of(context).colorScheme.shadow,
          borderRadius: borderRadius,
          child: _DraggableShowHide(
            id: widget.id,
            ffi: widget.ffi,
            sessionId: widget.ffi.sessionId,
            dragging: _dragging,
            fraction: _fraction,
            edge: _edge,
            previewEdge: _previewEdge,
            previewFraction: _previewFraction,
            toolbarSize: _toolbarSize,
            markDragEpoch: _markToolbarDragEpoch,
            syncDockingOptionsAfterDragIfNeeded:
                _syncDockingOptionsAfterDragIfNeeded,
            isHorizontal: isHorizontal,
            multiEdgeEnabled: _multiEdgeEnabled.value,
            toolbarState: widget.state,
            progress: progress,
            setFullscreen: _setFullscreen,
            setMinimize: _minimize,
            borderRadius: borderRadius,
          ),
        ),
      );
    });
  }

  Widget _buildToolbar(
    BuildContext context,
    _ToolbarEdge edge,
    bool isHorizontal,
    bool expanded,
  ) {
    final List<Widget> toolbarItems = [];
    toolbarItems.add(_PinMenu(state: widget.state));
    toolbarItems.add(
      Obx(() {
        final privacyModeState = PrivacyModeState.find(widget.id);
        if ((privacyModeState.isEmpty ||
                allowDisplaySwitchInPrivacyMode(pi, privacyModeState.value)) &&
            pi.displaysCount.value > 1 &&
            mainGetLocalBoolOptionSync(kOptionAllowMonitorSwitchMainToolbar)) {
          return _MainMonitorSwitchButton(id: widget.id, ffi: widget.ffi);
        } else {
          return const Offstage();
        }
      }),
    );
    if (!isWebDesktop) {
      toolbarItems.add(_MobileActionMenu(ffi: widget.ffi));
    }

    toolbarItems.add(
      Obx(() {
        final privacyModeState = PrivacyModeState.find(widget.id);
        if ((privacyModeState.isEmpty ||
                allowDisplaySwitchInPrivacyMode(pi, privacyModeState.value)) &&
            pi.displaysCount.value > 1) {
          return _MonitorMenu(
            id: widget.id,
            ffi: widget.ffi,
            edge: edge,
            setRemoteState: widget.setRemoteState,
          );
        } else {
          return Offstage();
        }
      }),
    );

    toolbarItems.add(
      _ControlMenu(id: widget.id, ffi: widget.ffi, state: widget.state),
    );
    toolbarItems.add(
      _DisplayMenu(
        id: widget.id,
        ffi: widget.ffi,
        state: widget.state,
        setFullscreen: _setFullscreen,
      ),
    );
    // Do not show keyboard for camera connection type.
    if (widget.ffi.connType == ConnType.defaultConn) {
      toolbarItems.add(_KeyboardMenu(id: widget.id, ffi: widget.ffi));
    }
    final sessionItems = <Widget>[_ChatMenu(id: widget.id, ffi: widget.ffi)];
    if (!isWeb) {
      sessionItems.add(_VoiceCallMenu(id: widget.id, ffi: widget.ffi));
      sessionItems.add(_RecordMenu());
    }
    // innerAxis: how the toolbar icons themselves flow.
    // outerAxis: how the toolbar block and the handle stack against each other
    // (perpendicular to the dock edge, so the handle hangs off the interior face).
    final innerAxis = isHorizontal ? Axis.horizontal : Axis.vertical;
    final outerAxis = isHorizontal ? Axis.vertical : Axis.horizontal;
    final colors = Theme.of(context).colorScheme;
    final toolbarMaterial = Material(
      elevation: _ToolbarTheme.elevation,
      shadowColor: colors.shadow,
      shape: viewerDockShape.copyWith(
        side: BorderSide(color: colors.outlineVariant),
      ),
      color: colors.surfaceContainerHigh,
      child: SingleChildScrollView(
        scrollDirection: innerAxis,
        padding: const EdgeInsets.all(4),
        child: Theme(
          data: themeData(),
          child: Flex(
            direction: innerAxis,
            mainAxisSize: MainAxisSize.min,
            children: [
              _toolGroup(innerAxis, colors.secondaryContainer, toolbarItems),
              _toolGroup(innerAxis, colors.surfaceContainer, sessionItems),
              _CloseMenu(id: widget.id, ffi: widget.ffi),
            ],
          ),
        ),
      ),
    );
    return AuroraSelection(
      index: expanded ? 1 : 0,
      builder: (context, motion) {
        final panel = Flexible(
          child: AnimatedBuilder(
            animation: motion,
            child: ExcludeFocus(
              excluding: !expanded,
              child: ExcludeSemantics(
                excluding: !expanded,
                child: IgnorePointer(
                  ignoring: !expanded,
                  child: toolbarMaterial,
                ),
              ),
            ),
            builder: (context, child) {
              final progress = motion.value.clamp(0.0, 1.0);
              if (progress == 0) return const SizedBox.shrink();
              return ClipRect(
                clipBehavior: progress == 1 ? Clip.none : Clip.hardEdge,
                child: Align(
                  alignment: _alignmentForEdge(edge, .5) * -1,
                  widthFactor: progress,
                  heightFactor: progress,
                  child: Opacity(opacity: progress, child: child),
                ),
              );
            },
          ),
        );
        final handle = _buildDraggableCollapse(
          context,
          edge,
          isHorizontal,
          motion,
        );
        return Flex(
          direction: outerAxis,
          mainAxisSize: MainAxisSize.min,
          children: edge == _ToolbarEdge.top || edge == _ToolbarEdge.left
              ? [panel, handle]
              : [handle, panel],
        );
      },
    );
  }

  Widget _toolGroup(Axis axis, Color color, List<Widget> controls) {
    return Container(
      margin: axis == Axis.horizontal
          ? const EdgeInsetsDirectional.only(end: 4)
          : const EdgeInsets.only(bottom: 4),
      decoration: ShapeDecoration(color: color, shape: viewerMenuShape),
      child: Flex(
        direction: axis,
        mainAxisSize: MainAxisSize.min,
        children: controls,
      ),
    );
  }

  ThemeData themeData() {
    return Theme.of(context).copyWith(
      menuButtonTheme: MenuButtonThemeData(
        style: ButtonStyle(
          minimumSize: MaterialStatePropertyAll(Size(64, 32)),
          textStyle: MaterialStatePropertyAll(
            TextStyle(fontWeight: FontWeight.normal),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        space: _ToolbarTheme.dividerSpaceToAction,
        color: _ToolbarTheme.dividerColor(context),
      ),
      menuBarTheme: const MenuBarThemeData(
        style: MenuStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
          elevation: WidgetStatePropertyAll(0),
          shape: WidgetStatePropertyAll(StadiumBorder()),
          backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
    );
  }
}

class _PinMenu extends StatelessWidget {
  final ToolbarState state;
  const _PinMenu({Key? key, required this.state}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _IconMenuButton(
        icon: Icon(state.pin ? Symbols.keep : Symbols.keep_off),
        tooltip: state.pin ? 'Unpin Toolbar' : 'Pin Toolbar',
        onPressed: state.switchPin,
        selected: state.pin,
      ),
    );
  }
}

class _MobileActionMenu extends StatelessWidget {
  final FFI ffi;
  const _MobileActionMenu({Key? key, required this.ffi}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!ffi.ffiModel.isPeerAndroid) return Offstage();
    return Obx(
      () => _IconMenuButton(
        icon: const Icon(Symbols.smartphone),
        tooltip: 'Mobile Actions',
        onPressed: () => ffi.dialogManager.setMobileActionsOverlayVisible(
          !ffi.dialogManager.mobileActionsOverlayVisible.value,
        ),
        selected: ffi.dialogManager.mobileActionsOverlayVisible.isTrue,
      ),
    );
  }
}

class _MonitorCycle {
  final String id;
  final FFI ffi;
  const _MonitorCycle(this.id, this.ffi);

  PeerInfo get _pi => ffi.ffiModel.pi;
  int get total => _pi.displays.length;
  int get _current => CurrentDisplayState.find(id).value;
  bool get _inRange => _current >= 0 && _current < total;

  String get label => _inRange ? '${_current + 1}' : '*';
  String get tooltip => '${translate('Switch display')} ($label/$total)';

  void next() {
    final t = total;
    if (t < 2) return;
    final from = _inRange ? _current : -1;
    final target = (from + 1) % t;
    final isChooseDisplayToOpenInNewWindow =
        _pi.isSupportMultiDisplay &&
        bind.sessionGetDisplaysAsIndividualWindows(sessionId: ffi.sessionId) ==
            'Y';
    if (isChooseDisplayToOpenInNewWindow) {
      openMonitorInNewTabOrWindow(target, ffi.id, _pi);
    } else {
      openMonitorInTheSameTab(target, ffi, _pi, updateCursorPos: false);
    }
  }
}

Widget _numberedMonitor(
  String label, {
  required double size,
  required Color color,
  required Color badgeColor,
}) {
  return SizedBox.square(
    dimension: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Icon(Symbols.desktop_windows, size: size - 3, color: color),
        PositionedDirectional(
          end: 0,
          bottom: 1,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: badgeColor,
              shape: const StadiumBorder(),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 9,
                  height: 1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _MainMonitorSwitchButton extends StatelessWidget {
  final String id;
  final FFI ffi;

  const _MainMonitorSwitchButton({
    Key? key,
    required this.id,
    required this.ffi,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cycle = _MonitorCycle(id, ffi);
    final colors = Theme.of(context).colorScheme;
    return Obx(() {
      if (cycle.total < 2) return const Offstage();
      final label = cycle.label;

      return _IconMenuButton(
        tooltip: cycle.tooltip,
        onPressed: cycle.next,
        icon: _numberedMonitor(
          label,
          size: 28,
          color: colors.onSurfaceVariant,
          badgeColor: colors.surfaceContainerHigh,
        ),
      );
    });
  }
}

class _MonitorMenu extends StatelessWidget {
  final String id;
  final FFI ffi;
  final _ToolbarEdge edge;
  final Function(VoidCallback) setRemoteState;
  const _MonitorMenu({
    Key? key,
    required this.id,
    required this.ffi,
    required this.edge,
    required this.setRemoteState,
  }) : super(key: key);

  bool get showMonitorsToolbar =>
      bind.mainGetUserDefaultOption(key: kKeyShowMonitorsToolbar) == 'Y';

  bool get supportIndividualWindows =>
      !isWeb && ffi.ffiModel.pi.isSupportMultiDisplay;

  @override
  Widget build(BuildContext context) {
    final child = showMonitorsToolbar
        ? buildMultiMonitorMenu(context)
        : Obx(() => buildMonitorMenu(context));
    final quarterTurns = _monitorMenuQuarterTurns(edge);
    if (quarterTurns == 0) return child;
    return RotatedBox(quarterTurns: quarterTurns, child: child);
  }

  Widget buildMonitorMenu(BuildContext context) {
    final width = SimpleWrapper<double>(0);
    final colors = Theme.of(context).colorScheme;
    final monitorsIcon = globalMonitorsWidget(width, colors);
    return _IconSubmenuButton(
      tooltip: 'Select Monitor',
      icon: monitorsIcon,
      ffi: ffi,
      width: width.value,
      menuChildrenGetter: (_) => [buildMonitorSubmenuWidget(context)],
    );
  }

  Widget buildMultiMonitorMenu(BuildContext context) {
    return Row(children: buildMonitorList(context, true));
  }

  Widget buildMonitorSubmenuWidget(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(children: buildMonitorList(context, false)),
        supportIndividualWindows ? Divider() : Offstage(),
        supportIndividualWindows ? chooseDisplayBehavior() : Offstage(),
      ],
    );
  }

  Widget chooseDisplayBehavior() {
    final value =
        bind.sessionGetDisplaysAsIndividualWindows(sessionId: ffi.sessionId) ==
        'Y';
    return CkbMenuButton(
      value: value,
      onChanged: (value) async {
        if (value == null) return;
        await bind.sessionSetDisplaysAsIndividualWindows(
          sessionId: ffi.sessionId,
          value: value ? 'Y' : 'N',
        );
      },
      ffi: ffi,
      child: Text(translate('Show displays as individual windows')),
    );
  }

  List<Widget> buildMonitorList(BuildContext context, bool isMulti) {
    final List<Widget> monitorList = [];
    final pi = ffi.ffiModel.pi;
    final colors = Theme.of(context).colorScheme;

    buildMonitorButton(int i) => Obx(() {
      RxInt display = CurrentDisplayState.find(id);

      final isAllMonitors = i == kAllDisplayValue;
      final selected = i == display.value;
      final width = SimpleWrapper<double>(0);
      final monitorIcon = isAllMonitors
          ? globalMonitorsWidget(width, colors)
          : _numberedMonitor(
              '${i + 1}',
              size: 28,
              color: selected
                  ? colors.onSecondaryContainer
                  : colors.onSurfaceVariant,
              badgeColor: selected
                  ? colors.secondaryContainer
                  : colors.surfaceContainerHigh,
            );
      return _IconMenuButton(
        tooltip: isMulti
            ? ''
            : isAllMonitors
            ? 'All monitors'
            : '#{${i + 1}} monitor',
        hMargin: isMulti ? null : 6,
        vMargin: isMulti ? null : 12,
        topLevel: false,
        selected: selected,
        width: isAllMonitors ? width.value : null,
        icon: monitorIcon,
        onPressed: () => onPressed(i, pi, isMulti),
      );
    });

    for (int i = 0; i < pi.displays.length; i++) {
      monitorList.add(buildMonitorButton(i));
    }
    if (supportIndividualWindows && pi.displays.length > 1) {
      monitorList.add(buildMonitorButton(kAllDisplayValue));
    }
    return monitorList;
  }

  globalMonitorsWidget(SimpleWrapper<double> width, ColorScheme colors) {
    getMonitors() {
      final pi = ffi.ffiModel.pi;
      RxInt display = CurrentDisplayState.find(id);
      final rect = ffi.ffiModel.globalDisplaysRect();
      if (rect == null) {
        return Offstage();
      }

      final scale = _ToolbarTheme.buttonSize / rect.height * 0.75;
      final height = rect.height * scale;
      final startY = (_ToolbarTheme.buttonSize - height) * 0.5;
      final startX = startY;

      final children = <Widget>[];
      for (var i = 0; i < pi.displays.length; i++) {
        final d = pi.displays[i];
        double s = d.scale;
        int dWidth = d.width.toDouble() ~/ s;
        int dHeight = d.height.toDouble() ~/ s;
        final fontSize =
            (dWidth * scale < dHeight * scale
                ? dWidth * scale
                : dHeight * scale) *
            0.65;
        children.add(
          Positioned(
            left: (d.x - rect.left) * scale + startX,
            top: (d.y - rect.top) * scale + startY,
            width: dWidth * scale,
            height: dHeight * scale,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: colors.outline, width: 1.0),
                borderRadius: BorderRadius.circular(3),
                color: display.value == i
                    ? colors.secondaryContainer
                    : colors.surface,
              ),
              child: Center(
                child: Text(
                  '${i + 1}',
                  style: TextStyle(
                    color: display.value == i
                        ? colors.onSecondaryContainer
                        : colors.onSurfaceVariant,
                    fontSize: fontSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        );
      }
      width.value = rect.width * scale + startX * 2;
      return SizedBox(
        width: width.value,
        height: height + startY * 2,
        child: Stack(children: children),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(height: _ToolbarTheme.buttonSize),
        getMonitors(),
      ],
    );
  }

  onPressed(int i, PeerInfo pi, bool isMulti) {
    if (!isMulti) {
      // If show monitors in toolbar(`buildMultiMonitorMenu()`), then the menu will dismiss automatically.
      _menuDismissCallback(ffi);
    }
    RxInt display = CurrentDisplayState.find(id);
    if (display.value != i) {
      final isChooseDisplayToOpenInNewWindow =
          pi.isSupportMultiDisplay &&
          bind.sessionGetDisplaysAsIndividualWindows(
                sessionId: ffi.sessionId,
              ) ==
              'Y';
      if (isChooseDisplayToOpenInNewWindow) {
        openMonitorInNewTabOrWindow(i, ffi.id, pi);
      } else {
        openMonitorInTheSameTab(i, ffi, pi, updateCursorPos: !isMulti);
      }
    }
  }
}

class _ControlMenu extends StatelessWidget {
  final String id;
  final FFI ffi;
  final ToolbarState state;
  _ControlMenu({
    Key? key,
    required this.id,
    required this.ffi,
    required this.state,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return _IconSubmenuButton(
      tooltip: 'Control Actions',
      icon: const Icon(Symbols.bolt),
      ffi: ffi,
      menuChildrenGetter: (_) => toolbarControls(context, id, ffi).map((e) {
        if (e.divider) {
          return Divider();
        } else {
          return MenuButton(
            child: e.child,
            onPressed: e.onPressed,
            ffi: ffi,
            trailingIcon: e.trailingIcon,
          );
        }
      }).toList(),
    );
  }
}

class ScreenAdjustor {
  final String id;
  final FFI ffi;
  final VoidCallback cbExitFullscreen;
  DesktopScreen? _screen;
  Size? _waylandMaximizedWorkAreaSize;
  Rect? _waylandWorkAreaScreenFrame;
  double? _waylandWorkAreaScaleFactor;
  Rect? _x11WorkArea;
  Rect? _x11WorkAreaScreenFrame;
  double? _x11WorkAreaScaleFactor;

  ScreenAdjustor({
    required this.id,
    required this.ffi,
    required this.cbExitFullscreen,
  });

  bool get isFullscreen => stateGlobal.fullscreen.isTrue;

  Future<bool?> isWindowMaximized() async {
    try {
      return await windowManager.isMaximized();
    } catch (_) {
      // The delayed resolution callback may run after the window is disposed.
      return null;
    }
  }

  // Linux screen and work-area coordinates can use different units or become
  // unreliable across Wayland/X11 state changes, so normalize reported frames
  // and cache usable work-area measurements before sizing the window.

  Future<void> _updateLinuxWorkAreaCache({
    required DesktopScreen screen,
    required Rect wndRect,
    required bool isWayland,
    required bool isX11,
    required bool forMenu,
  }) async {
    if (isWayland &&
        (_waylandWorkAreaScreenFrame != screen.frame ||
            _waylandWorkAreaScaleFactor != screen.scaleFactor)) {
      _waylandMaximizedWorkAreaSize = null;
      _waylandWorkAreaScreenFrame = screen.frame;
      _waylandWorkAreaScaleFactor = screen.scaleFactor;
    }
    if (isWayland &&
        forMenu &&
        !isFullscreen &&
        await isWindowMaximized() == true) {
      _waylandMaximizedWorkAreaSize = wndRect.size;
    }
    if (isX11 &&
        (_x11WorkAreaScreenFrame != screen.frame ||
            _x11WorkAreaScaleFactor != screen.scaleFactor)) {
      _x11WorkArea = null;
      _x11WorkAreaScreenFrame = screen.frame;
      _x11WorkAreaScaleFactor = screen.scaleFactor;
    }
    if (isX11 && forMenu && !isFullscreen) {
      _x11WorkArea = screen.visibleFrame;
    }
  }

  Future<Rect?> _getEffectiveScreenFrame({
    required DesktopScreen screen,
    required bool isWayland,
    required bool isX11,
    required bool forMenu,
  }) async {
    Rect frameRect = screen.visibleFrame;
    if (isMacOS && forMenu && isFullscreen) {
      List<double>? workArea;
      try {
        workArea = await kMacOSPermChannel.invokeListMethod<double>(
          'getMacOSWorkAreaSize',
        );
      } catch (_) {
        return null;
      }
      if (workArea == null || workArea.length != 2) {
        return null;
      }
      frameRect = Rect.fromLTWH(
        frameRect.left,
        frameRect.top,
        workArea[0] < frameRect.width ? workArea[0] : frameRect.width,
        workArea[1] < frameRect.height ? workArea[1] : frameRect.height,
      );
    }
    final x11WorkArea = _x11WorkArea;
    if (isX11 &&
        forMenu &&
        isFullscreen &&
        x11WorkArea != null &&
        (x11WorkArea.width < frameRect.width ||
            x11WorkArea.height < frameRect.height)) {
      frameRect = x11WorkArea;
    }
    final screenScale = screen.scaleFactor;
    if (isWayland && screenScale > 1.01) {
      String monitorLayoutMode;
      try {
        monitorLayoutMode = await bind.mainGetCommon(
          key: 'gnome-monitor-layout-mode',
        );
      } catch (_) {
        monitorLayoutMode = '';
      }
      if (monitorLayoutMode == 'physical') {
        frameRect = Rect.fromLTRB(
          frameRect.left / screenScale,
          frameRect.top / screenScale,
          frameRect.right / screenScale,
          frameRect.bottom / screenScale,
        );
      }
    }
    return frameRect;
  }

  Future<Rect?> _getAdjustedWindowFrame(
    Size mediaSize, {
    bool forMenu = false,
  }) async {
    final screen = _screen;
    if (screen != null) {
      // Windows window frames use physical pixels while Flutter view sizes are
      // logical. macOS and Linux window frames use the same units as Flutter.
      double scale = isWindows ? screen.scaleFactor : 1.0;
      final Rect wndRect;
      try {
        wndRect = await getSavedWindowBounds();
      } catch (e) {
        debugPrint("Failed to get the session window frame: $e");
        return null;
      }
      // On Windows, wndRect is GetWindowRect while mediaSize is GetClientRect.
      // https://stackoverflow.com/a/7561083
      double magicWidth =
          wndRect.right - wndRect.left - mediaSize.width * scale;
      double magicHeight =
          wndRect.bottom - wndRect.top - mediaSize.height * scale;
      final canvasModel = ffi.canvasModel;
      // canvasModel.scale is the rendered scale and already applies kIgnoreDpi.
      // Use it instead of the remote source resolution.
      final isWayland = isLinux && bind.mainCurrentIsWayland();
      final isX11 = isLinux && !isWayland;
      await _updateLinuxWorkAreaCache(
        screen: screen,
        wndRect: wndRect,
        isWayland: isWayland,
        isX11: isX11,
        forMenu: forMenu,
      );
      if (isWindows && forMenu && isFullscreen) {
        // desktop_multi_window's hidden title bar keeps 8 physical pixels on
        // each horizontal edge and at the bottom, plus up to 1px at the top.
        // Fullscreen removes these in WM_NCCALCSIZE, so predict the restored
        // frame's worst-case padding when deciding whether to show the menu.
        magicWidth = 16.0;
        magicHeight = 9.0;
      }
      double horizontalEdges;
      double verticalEdges;
      if (forMenu && (isLinux || ((isMacOS || isWindows) && isFullscreen))) {
        // Linux Adjust Window unmaximizes; macOS and Windows exit fullscreen
        // before resizing. Predict the restored normal-window edges when
        // deciding whether to show the menu item.
        final resizePadding = isLinux && !kUseCompatibleUiMode
            ? kDragToResizeAreaPaddingSize
            : 0.0;
        final windowEdge = kWindowBorderWidth + resizePadding;
        horizontalEdges = windowEdge * 2;
        verticalEdges = kDesktopRemoteTabBarHeight + windowEdge * 2;
      } else {
        horizontalEdges = CanvasModel.leftToEdge + CanvasModel.rightToEdge;
        verticalEdges = CanvasModel.topToEdge + CanvasModel.bottomToEdge;
      }
      final width =
          (canvasModel.getDisplayWidth() * canvasModel.scale +
                  horizontalEdges) *
              scale +
          magicWidth;
      final height =
          (canvasModel.getDisplayHeight() * canvasModel.scale + verticalEdges) *
              scale +
          magicHeight;
      double left = wndRect.left + (wndRect.width - width) / 2;
      double top = wndRect.top + (wndRect.height - height) / 2;

      final frameRect = await _getEffectiveScreenFrame(
        screen: screen,
        isWayland: isWayland,
        isX11: isX11,
        forMenu: forMenu,
      );
      if (frameRect == null) {
        return null;
      }
      var availableSize = frameRect.size;
      if (isWayland && forMenu && _waylandMaximizedWorkAreaSize != null) {
        final cachedSize = _waylandMaximizedWorkAreaSize!;
        availableSize = Size(
          cachedSize.width < availableSize.width
              ? cachedSize.width
              : availableSize.width,
          cachedSize.height < availableSize.height
              ? cachedSize.height
              : availableSize.height,
        );
      }
      // A window frame cannot be smaller than its client area. Tolerate small
      // floating-point differences; larger negative values mean the native
      // frame and Flutter view metrics are not synchronized.
      if (magicWidth < -0.1 || magicHeight < -0.1) {
        return null;
      }
      // Reject implausibly small targets to avoid hiding the window.
      if (width < 300 || height < 300) {
        return null;
      }
      // The remote size may change after the menu is built. Reject targets
      // that exceed the available area.
      final exceedsScreen =
          width > availableSize.width || height > availableSize.height;
      if (exceedsScreen) {
        return null;
      }
      if (left < frameRect.left) {
        left = frameRect.left;
      }
      if (top < frameRect.top) {
        top = frameRect.top;
      }
      if ((left + width) > frameRect.right) {
        left = frameRect.right - width;
      }
      if ((top + height) > frameRect.bottom) {
        top = frameRect.bottom - height;
      }
      return Rect.fromLTWH(left, top, width, height);
    }
    return null;
  }

  doAdjustWindow([BuildContext? context]) async {
    // A resolution change is adjusted after a delay, when the menu context may
    // already be disposed. Each desktop_multi_window window has its own engine,
    // so that engine's first view is the current window.
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (context == null && views.isEmpty) {
      return;
    }
    final view = context != null ? View.of(context) : views.first;
    await updateScreen();
    if (_screen != null) {
      final wasFullscreen = isFullscreen;
      cbExitFullscreen();
      if (wasFullscreen) {
        // Wait for the native fullscreen exit to update the window frame.
        await Future.delayed(Duration(milliseconds: 700));
        await updateScreen();
      }
      if (isLinux) {
        final isMaximized = await isWindowMaximized();
        if (isMaximized == null) {
          return;
        }
        if (isMaximized == true) {
          // setFrame may be ignored while the native window is maximized.
          try {
            await windowManager.unmaximize();
          } catch (_) {
            return;
          }
          stateGlobal.setMaximized(false);
          // Wait for the window manager and Flutter view metrics to reflect
          // the restored window before calculating and setting its frame.
          await Future.delayed(Duration(milliseconds: 300));
          await updateScreen();
        }
      }
      final mediaSize = MediaQueryData.fromView(view).size;
      final frame = await _getAdjustedWindowFrame(mediaSize);
      if (frame == null) {
        return;
      }
      try {
        await setWindowFrame(frame);
      } catch (_) {
        return;
      }
      stateGlobal.setMaximized(false);
    }
  }

  updateScreen() async {
    _screen = await _getCurrentScreen();
  }

  Future<DesktopScreen?> _getCurrentScreen() async {
    try {
      return await DesktopScreen.forWindow();
    } catch (e) {
      debugPrint('Failed to get current window screen: $e');
      return null;
    }
  }

  Future<bool> isWindowCanBeAdjusted([BuildContext? context]) async {
    if (isWeb) {
      return false;
    }
    // Capture the view before awaiting because the menu context may be disposed.
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (context == null && views.isEmpty) {
      return false;
    }
    final view = context != null ? View.of(context) : views.first;
    final mediaSize = MediaQueryData.fromView(view).size;
    final viewStyle =
        await bind.sessionGetViewStyle(sessionId: ffi.sessionId) ?? '';
    if (viewStyle != kRemoteViewStyleOriginal) {
      return false;
    }
    final remoteCount = RemoteCountState.find().value;
    if (remoteCount != 1) {
      return false;
    }
    await updateScreen();
    if (_screen == null) {
      return false;
    }
    return await _getAdjustedWindowFrame(mediaSize, forMenu: true) != null;
  }
}

class _DisplayMenu extends StatefulWidget {
  final String id;
  final FFI ffi;
  final ToolbarState state;
  final Function(bool) setFullscreen;
  const _DisplayMenu({
    required this.id,
    required this.ffi,
    required this.state,
    required this.setFullscreen,
  });

  @override
  State<_DisplayMenu> createState() => _DisplayMenuState();
}

class _DisplayMenuState extends State<_DisplayMenu> {
  final RxInt _customPercent = 100.obs;
  late final ScreenAdjustor _screenAdjustor = ScreenAdjustor(
    id: widget.id,
    ffi: widget.ffi,
    cbExitFullscreen: () => widget.setFullscreen(false),
  );

  Map<String, bool> get perms => widget.ffi.ffiModel.permissions;
  PeerInfo get pi => widget.ffi.ffiModel.pi;
  FfiModel get ffiModel => widget.ffi.ffiModel;
  FFI get ffi => widget.ffi;
  String get id => widget.id;

  @override
  void initState() {
    super.initState();
    // Initialize custom percent from stored option once
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final v = await getSessionCustomScalePercent(widget.ffi.sessionId);
        if (_customPercent.value != v) {
          _customPercent.value = v;
        }
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    List<Widget> menuChildrenGetter(_IconSubmenuButtonState state) {
      final menuChildren = <Widget>[
        windowAndViewStyle(),
        scrollStyle(state, colorScheme),
        imageQuality(),
        codec(),
        if (ffi.connType == ConnType.defaultConn)
          _ResolutionsMenu(
            id: widget.id,
            ffi: widget.ffi,
            screenAdjustor: _screenAdjustor,
          ),
        if (showVirtualDisplayMenu(ffi) && ffi.connType == ConnType.defaultConn)
          _SubmenuButton(
            ffi: widget.ffi,
            menuChildren: getVirtualDisplayMenuChildren(ffi, id, null),
            child: Text(translate("Virtual display")),
          ),
        if (ffi.connType == ConnType.defaultConn) cursorToggles(),
        Divider(),
      ];
      // privacy mode
      final privacyModeState = PrivacyModeState.find(id);
      final privacyModeList =
          ffi.connType == ConnType.defaultConn &&
              (pi.features.privacyMode || privacyModeState.isNotEmpty) &&
              (ffiModel.keyboard || privacyModeState.isNotEmpty)
          ? toolbarPrivacyMode(privacyModeState, context, id, ffi)
          : const <TToggleMenu>[];
      menuChildren.add(toggles(last: privacyModeList.isEmpty));
      if (privacyModeList.isNotEmpty) {
        if (privacyModeList.length == 1) {
          menuChildren.add(
            CkbMenuButton(
              value: privacyModeList[0].value,
              onChanged: privacyModeList[0].onChanged,
              child: privacyModeList[0].child,
              ffi: ffi,
            ),
          );
        } else if (privacyModeList.length > 1) {
          menuChildren.addAll([
            Divider(),
            _SubmenuButton(
              ffi: widget.ffi,
              child: Text(translate('Privacy mode')),
              menuChildren: privacyModeList
                  .map(
                    (e) => CkbMenuButton(
                      value: e.value,
                      onChanged: e.onChanged,
                      child: e.child,
                      ffi: ffi,
                    ),
                  )
                  .toList(),
            ),
          ]);
        }
      }
      return menuChildren;
    }

    return _IconSubmenuButton(
      tooltip: 'Display Settings',
      icon: const Icon(Symbols.display_settings),
      ffi: widget.ffi,
      menuChildrenGetter: menuChildrenGetter,
    );
  }

  Widget windowAndViewStyle() {
    return FutureBuilder<bool>(
      future: _screenAdjustor.isWindowCanBeAdjusted(context),
      builder: (menuContext, snapshot) {
        final canAdjustWindow = snapshot.data == true;
        return Column(
          children: _toolbarMenuChildren(
            menuContext,
            [
              if (canAdjustWindow) ...[
                MenuButton(
                  child: Text(translate('Adjust Window')),
                  onPressed: () => _screenAdjustor.doAdjustWindow(context),
                  ffi: ffi,
                ),
                const Divider(),
              ] else ...[
                // Keep the view-style controls mounted when adjustment is unavailable.
                const Offstage(),
                const Offstage(),
              ],
              viewStyle(customPercent: _customPercent, first: !canAdjustWindow),
            ],
            null,
            roundLast: false,
          ),
        );
      },
    );
  }

  viewStyle({required RxInt customPercent, required bool first}) {
    return futureBuilder(
      future: toolbarViewStyle(
        context,
        widget.id,
        widget.ffi,
        onCustomSelected: () {
          if (mounted) setState(() {});
        },
      ),
      hasData: (data) {
        final v = data as List<TRadioMenu<String>>;
        final isCustomSelected =
            v.isNotEmpty && v.first.groupValue == kRemoteViewStyleCustom;
        return Column(
          children: [
            ..._toolbarMenuChildren(
              context,
              [
                for (final item in v)
                  RdoMenuButton<String>(
                    value: item.value,
                    groupValue: item.groupValue,
                    onChanged: item.onChanged,
                    child: item.child,
                    ffi: ffi,
                    closeOnActivate:
                        item.value != kRemoteViewStyleCustom ||
                        isCustomSelected,
                  ),
              ],
              null,
              roundFirst: first,
              roundLast: false,
            ),
            if (!isCustomSelected) const Divider(),
            AuroraSelection(
              index: isCustomSelected ? 1 : 0,
              builder: (_, progress) => AnimatedBuilder(
                animation: progress,
                child: _CustomScaleMenuControls(
                  ffi: ffi,
                  onChanged: (v) => customPercent.value = v,
                ),
                builder: (_, child) {
                  final reveal = progress.value.clamp(0.0, 1.0);
                  if (reveal == 0 && !isCustomSelected) {
                    return const SizedBox.shrink();
                  }
                  return ExcludeFocus(
                    excluding: !isCustomSelected,
                    child: ExcludeSemantics(
                      excluding: !isCustomSelected,
                      child: IgnorePointer(
                        ignoring: !isCustomSelected,
                        child: ClipRect(
                          child: Align(
                            alignment: Alignment.topCenter,
                            heightFactor: reveal,
                            child: Opacity(opacity: reveal, child: child),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  scrollStyle(_IconSubmenuButtonState state, ColorScheme colorScheme) {
    return futureBuilder(
      future: () async {
        final viewStyle =
            await bind.sessionGetViewStyle(sessionId: ffi.sessionId) ?? '';
        final visible =
            viewStyle == kRemoteViewStyleOriginal ||
            viewStyle == kRemoteViewStyleCustom;
        final scrollStyle =
            await bind.sessionGetScrollStyle(sessionId: ffi.sessionId) ?? '';
        final edgeScrollEdgeThickness = await bind
            .sessionGetEdgeScrollEdgeThickness(sessionId: ffi.sessionId);
        return {
          'visible': visible,
          'scrollStyle': scrollStyle,
          'edgeScrollEdgeThickness': edgeScrollEdgeThickness,
        };
      }(),
      hasData: (data) {
        final visible = data['visible'] as bool;
        if (!visible) return Offstage();
        final groupValue = data['scrollStyle'] as String;
        final edgeScrollEdgeThickness = data['edgeScrollEdgeThickness'] as int;

        onChangeScrollStyle(String? value) async {
          if (value == null) return;
          await bind.sessionSetScrollStyle(
            sessionId: ffi.sessionId,
            value: value,
          );
          widget.ffi.canvasModel.updateScrollStyle();
          state.setState(() {});
        }

        onChangeEdgeScrollEdgeThickness(double? value) async {
          if (value == null) return;
          final newThickness = value.round();
          await bind.sessionSetEdgeScrollEdgeThickness(
            sessionId: ffi.sessionId,
            value: newThickness,
          );
          widget.ffi.canvasModel.updateEdgeScrollEdgeThickness(newThickness);
          state.setState(() {});
        }

        return Obx(
          () => Column(
            children: [
              RdoMenuButton<String>(
                child: Text(translate('ScrollAuto')),
                value: kRemoteScrollStyleAuto,
                groupValue: groupValue,
                onChanged: widget.ffi.canvasModel.imageOverflow.value
                    ? (value) => onChangeScrollStyle(value)
                    : null,
                closeOnActivate: groupValue != kRemoteScrollStyleEdge,
                ffi: widget.ffi,
              ),
              RdoMenuButton<String>(
                child: Text(translate('Scrollbar')),
                value: kRemoteScrollStyleBar,
                groupValue: groupValue,
                onChanged: widget.ffi.canvasModel.imageOverflow.value
                    ? (value) => onChangeScrollStyle(value)
                    : null,
                closeOnActivate: groupValue != kRemoteScrollStyleEdge,
                ffi: widget.ffi,
              ),
              if (!isWeb) ...[
                RdoMenuButton<String>(
                  child: Text(translate('ScrollEdge')),
                  value: kRemoteScrollStyleEdge,
                  groupValue: groupValue,
                  closeOnActivate: false,
                  onChanged: widget.ffi.canvasModel.imageOverflow.value
                      ? (value) => onChangeScrollStyle(value)
                      : null,
                  ffi: widget.ffi,
                ),
                // A mounted Slider can still create a value-indicator portal
                // while offstage. Build it only when its anchor is visible.
                if (groupValue == kRemoteScrollStyleEdge)
                  EdgeThicknessControl(
                    value: edgeScrollEdgeThickness.toDouble(),
                    onChanged: onChangeEdgeScrollEdgeThickness,
                    colorScheme: colorScheme,
                  ),
              ],
              Divider(),
            ],
          ),
        );
      },
    );
  }

  imageQuality() {
    return futureBuilder(
      future: toolbarImageQuality(context, widget.id, widget.ffi),
      hasData: (data) {
        final v = data as List<TRadioMenu<String>>;
        return _SubmenuButton(
          ffi: widget.ffi,
          child: Text(translate('Image Quality')),
          menuChildren: v
              .map(
                (e) => RdoMenuButton<String>(
                  value: e.value,
                  groupValue: e.groupValue,
                  onChanged: e.onChanged,
                  child: e.child,
                  ffi: ffi,
                ),
              )
              .toList(),
        );
      },
    );
  }

  codec() {
    return futureBuilder(
      future: toolbarCodec(context, id, ffi),
      hasData: (data) {
        final v = data as List<TRadioMenu<String>>;
        if (v.isEmpty) return Offstage();

        return _SubmenuButton(
          ffi: widget.ffi,
          child: Text(translate('Codec')),
          menuChildren: v
              .map(
                (e) => RdoMenuButton(
                  value: e.value,
                  groupValue: e.groupValue,
                  onChanged: e.onChanged,
                  child: e.child,
                  ffi: ffi,
                ),
              )
              .toList(),
        );
      },
    );
  }

  cursorToggles() {
    return futureBuilder(
      future: toolbarCursor(context, id, ffi),
      hasData: (data) {
        final v = data as List<TToggleMenu>;
        if (v.isEmpty) return Offstage();
        return Column(
          children: [
            Divider(),
            ...v
                .map(
                  (e) => CkbMenuButton(
                    value: e.value,
                    onChanged: e.onChanged,
                    child: e.child,
                    ffi: ffi,
                  ),
                )
                .toList(),
          ],
        );
      },
    );
  }

  toggles({required bool last}) {
    return futureBuilder(
      future: toolbarDisplayToggle(context, id, ffi),
      hasData: (data) {
        final v = data as List<TToggleMenu>;
        if (v.isEmpty) return Offstage();
        return Column(
          children: _toolbarMenuChildren(
            context,
            [
              for (final item in v)
                CkbMenuButton(
                  value: item.value,
                  onChanged: item.onChanged,
                  child: item.child,
                  ffi: ffi,
                ),
            ],
            null,
            roundFirst: false,
            roundLast: last,
          ),
        );
      },
    );
  }
}

class _CustomScaleMenuControls extends StatefulWidget {
  final FFI ffi;
  final ValueChanged<int>? onChanged;
  const _CustomScaleMenuControls({Key? key, required this.ffi, this.onChanged})
    : super(key: key);

  @override
  State<_CustomScaleMenuControls> createState() =>
      _CustomScaleMenuControlsState();
}

class _CustomScaleMenuControlsState
    extends CustomScaleControls<_CustomScaleMenuControls> {
  @override
  FFI get ffi => widget.ffi;

  @override
  ValueChanged<int>? get onScaleChanged => widget.onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const smallBtnConstraints = BoxConstraints(minWidth: 28, minHeight: 28);

    final sliderControl = Semantics(
      label: translate('Custom scale slider'),
      value: '$scaleValue%',
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          activeTrackColor: colorScheme.primary,
          thumbColor: colorScheme.primary,
          overlayColor: colorScheme.primary.withOpacity(0.1),
          showValueIndicator: ShowValueIndicator.never,
          thumbShape: _RectValueThumbShape(
            min: CustomScaleControls.minPercent.toDouble(),
            max: CustomScaleControls.maxPercent.toDouble(),
            width: 52,
            height: 24,
            radius: 4,
            displayValueForNormalized: (t) => mapPosToPercent(t),
          ),
        ),
        child: Slider(
          value: scalePos,
          min: 0.0,
          max: 1.0,
          // Use a wide range of divisions (calculated as (CustomScaleControls.maxPercent - CustomScaleControls.minPercent)) to provide ~1% precision increments.
          // This allows users to set precise scale values. Lower values would require more fine-tuning via the +/- buttons, which is undesirable for big ranges.
          divisions:
              (CustomScaleControls.maxPercent - CustomScaleControls.minPercent)
                  .round(),
          onChanged: onSliderChanged,
        ),
      ),
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Row(
            children: [
              Tooltip(
                message: translate('Decrease'),
                child: IconButton(
                  iconSize: 16,
                  padding: EdgeInsets.all(1),
                  constraints: smallBtnConstraints,
                  icon: const Icon(Symbols.remove),
                  onPressed: () => nudgeScale(-1),
                ),
              ),
              Expanded(child: sliderControl),
              Tooltip(
                message: translate('Increase'),
                child: IconButton(
                  iconSize: 16,
                  padding: EdgeInsets.all(1),
                  constraints: smallBtnConstraints,
                  icon: const Icon(Symbols.add),
                  onPressed: () => nudgeScale(1),
                ),
              ),
            ],
          ),
        ),
        Divider(),
      ],
    );
  }
}

// Lightweight rectangular thumb that paints the current percentage.
// Stateless and uses only SliderTheme colors; avoids allocations beyond a TextPainter per frame.
class _RectValueThumbShape extends SliderComponentShape {
  final double min;
  final double max;
  final double width;
  final double height;
  final double radius;
  final String unit;
  // Optional mapper to compute display value from normalized position [0,1]
  // If null, falls back to linear interpolation between min and max.
  final int Function(double normalized)? displayValueForNormalized;

  const _RectValueThumbShape({
    required this.min,
    required this.max,
    required this.width,
    required this.height,
    required this.radius,
    this.displayValueForNormalized,
    this.unit = '%',
  });

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size(width, height);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    // Resolve color based on enabled/disabled animation, with safe fallbacks.
    final ColorTween colorTween = ColorTween(
      begin: sliderTheme.disabledThumbColor,
      end: sliderTheme.thumbColor,
    );
    final Color? evaluatedColor = colorTween.evaluate(enableAnimation);
    final Color? thumbColor = sliderTheme.thumbColor;
    final Color fillColor = evaluatedColor ?? thumbColor ?? Colors.blueAccent;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: width, height: height),
      Radius.circular(radius),
    );
    final Paint paint = Paint()..color = fillColor;
    canvas.drawRRect(rrect, paint);

    // Compute displayed value from normalized slider value.
    final int displayValue = displayValueForNormalized != null
        ? displayValueForNormalized!(value)
        : (min + value * (max - min)).round();
    final TextSpan span = TextSpan(
      text: '$displayValue$unit',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
    final TextPainter tp = TextPainter(
      text: span,
      textAlign: TextAlign.center,
      textDirection: textDirection,
    );
    tp.layout(maxWidth: width - 4);
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }
}

class _ResolutionsMenu extends StatefulWidget {
  final String id;
  final FFI ffi;
  final ScreenAdjustor screenAdjustor;

  _ResolutionsMenu({
    Key? key,
    required this.id,
    required this.ffi,
    required this.screenAdjustor,
  }) : super(key: key);

  @override
  State<_ResolutionsMenu> createState() => _ResolutionsMenuState();
}

const double _kCustomResolutionEditingWidth = 42;
const _kCustomResolutionValue = 'custom';

class _ResolutionsMenuState extends State<_ResolutionsMenu> {
  String _groupValue = '';
  Resolution? _localResolution;

  late final TextEditingController _customWidth = TextEditingController(
    text: rect?.width.toInt().toString() ?? '',
  );
  late final TextEditingController _customHeight = TextEditingController(
    text: rect?.height.toInt().toString() ?? '',
  );

  FFI get ffi => widget.ffi;
  PeerInfo get pi => widget.ffi.ffiModel.pi;
  FfiModel get ffiModel => widget.ffi.ffiModel;
  Rect? get rect => scaledRect();
  List<Resolution> get resolutions => pi.resolutions;
  bool get isWayland => bind.mainCurrentIsWayland();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getLocalResolutionWayland();
    });
  }

  Rect? scaledRect() {
    final scale = pi.scaleOfDisplay(pi.currentDisplay);
    final rect = ffiModel.rect;
    if (rect == null) {
      return null;
    }
    return Rect.fromLTWH(
      rect.left,
      rect.top,
      rect.width / scale,
      rect.height / scale,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isVirtualDisplay = ffiModel.isVirtualDisplayResolution;
    final visible =
        ffiModel.keyboard &&
        (isVirtualDisplay || resolutions.length > 1) &&
        pi.currentDisplay != kAllDisplayValue;
    if (!visible) return Offstage();
    final showOriginalBtn =
        ffiModel.isOriginalResolutionSet && !ffiModel.isOriginalResolution;
    final showFitLocalBtn = !_isRemoteResolutionFitLocal();
    _setGroupValue();
    return _SubmenuButton(
      ffi: widget.ffi,
      menuChildren:
          <Widget>[
            _OriginalResolutionMenuButton(context, showOriginalBtn),
            _FitLocalResolutionMenuButton(context, showFitLocalBtn),
            _customResolutionMenuButton(context, isVirtualDisplay),
            _menuDivider(showOriginalBtn, showFitLocalBtn, isVirtualDisplay),
          ] +
          _supportedResolutionMenuButtons(),
      child: Text(translate("Resolution")),
    );
  }

  _setGroupValue() {
    if (pi.currentDisplay == kAllDisplayValue) {
      return;
    }
    final lastGroupValue = stateGlobal.getLastResolutionGroupValue(
      widget.id,
      pi.currentDisplay,
    );
    if (lastGroupValue == _kCustomResolutionValue) {
      _groupValue = _kCustomResolutionValue;
    } else {
      _groupValue =
          '${(rect?.width ?? 0).toInt()}x${(rect?.height ?? 0).toInt()}';
    }
  }

  _menuDivider(
    bool showOriginalBtn,
    bool showFitLocalBtn,
    bool isVirtualDisplay,
  ) {
    return Offstage(
      offstage: !(showOriginalBtn || showFitLocalBtn || isVirtualDisplay),
      child: Divider(),
    );
  }

  Future<void> _getLocalResolutionWayland() async {
    if (!isWayland) return _getLocalResolution();
    try {
      final screen = await DesktopScreen.forWindow();
      if (screen != null) {
        setState(() {
          _localResolution = Resolution(
            screen.frame.width.toInt(),
            screen.frame.height.toInt(),
          );
        });
      }
    } catch (e) {
      debugPrint('Failed to get local resolution on Wayland: $e');
    }
  }

  _getLocalResolution() {
    _localResolution = null;
    final String mainDisplay = bind.mainGetMainDisplay();
    if (mainDisplay.isNotEmpty) {
      try {
        final display = json.decode(mainDisplay);
        if (display['w'] != null && display['h'] != null) {
          _localResolution = Resolution(display['w'], display['h']);
          if (isWeb) {
            if (display['scaleFactor'] != null) {
              _localResolution = Resolution(
                (display['w'] / display['scaleFactor']).toInt(),
                (display['h'] / display['scaleFactor']).toInt(),
              );
            }
          }
        }
      } catch (e) {
        debugPrint('Failed to decode $mainDisplay, $e');
      }
    }
  }

  // This widget has been unmounted, so the State no longer has a context
  _onChanged(String? value) async {
    if (pi.currentDisplay == kAllDisplayValue) {
      return;
    }
    stateGlobal.setLastResolutionGroupValue(
      widget.id,
      pi.currentDisplay,
      value,
    );
    if (value == null) return;

    int? w;
    int? h;
    if (value == _kCustomResolutionValue) {
      w = int.tryParse(_customWidth.text);
      h = int.tryParse(_customHeight.text);
    } else {
      final list = value.split('x');
      if (list.length == 2) {
        w = int.tryParse(list[0]);
        h = int.tryParse(list[1]);
      }
    }

    if (w != null && h != null) {
      if (w != rect?.width.toInt() || h != rect?.height.toInt()) {
        await _changeResolution(w, h);
      }
    }
  }

  _changeResolution(int w, int h) async {
    if (pi.currentDisplay == kAllDisplayValue) {
      return;
    }
    await bind.sessionChangeResolution(
      sessionId: ffi.sessionId,
      display: pi.currentDisplay,
      width: w,
      height: h,
    );
    Future.delayed(Duration(seconds: 3), () async {
      final rect = ffiModel.rect;
      if (rect == null) {
        return;
      }
      if (w == rect.width.toInt() && h == rect.height.toInt()) {
        if (!await widget.screenAdjustor.isWindowCanBeAdjusted()) {
          return;
        }
        if (widget.screenAdjustor.isFullscreen) {
          return;
        }
        if ((await widget.screenAdjustor.isWindowMaximized()) == false) {
          // This delayed callback can outlive the menu State, so its context
          // is unsafe.
          widget.screenAdjustor.doAdjustWindow();
        }
      }
    });
  }

  Widget _OriginalResolutionMenuButton(
    BuildContext context,
    bool showOriginalBtn,
  ) {
    final display = pi.tryGetDisplayIfNotAllDisplay();
    if (display == null) {
      return Offstage();
    }
    if (!resolutions.any(
      (e) =>
          e.width == display.originalWidth &&
          e.height == display.originalHeight,
    )) {
      return Offstage();
    }
    return Offstage(
      offstage: !showOriginalBtn,
      child: MenuButton(
        onPressed: () =>
            _changeResolution(display.originalWidth, display.originalHeight),
        ffi: widget.ffi,
        child: Text(
          '${translate('resolution_original_tip')} ${display.originalWidth}x${display.originalHeight}',
        ),
      ),
    );
  }

  Widget _FitLocalResolutionMenuButton(
    BuildContext context,
    bool showFitLocalBtn,
  ) {
    return Offstage(
      offstage: !showFitLocalBtn,
      child: MenuButton(
        onPressed: () {
          final resolution = _getBestFitResolution();
          if (resolution != null) {
            _changeResolution(resolution.width, resolution.height);
          }
        },
        ffi: widget.ffi,
        child: Text(
          '${translate('resolution_fit_local_tip')} ${_localResolution?.width ?? 0}x${_localResolution?.height ?? 0}',
        ),
      ),
    );
  }

  Widget _customResolutionMenuButton(BuildContext context, isVirtualDisplay) {
    return Offstage(
      offstage: !isVirtualDisplay,
      child: RdoMenuButton(
        value: _kCustomResolutionValue,
        groupValue: _groupValue,
        onChanged: (String? value) => _onChanged(value),
        ffi: widget.ffi,
        child: Row(
          children: [
            Text('${translate('resolution_custom_tip')} '),
            SizedBox(
              width: _kCustomResolutionEditingWidth,
              child: _resolutionInput(_customWidth),
            ),
            Text(' x '),
            SizedBox(
              width: _kCustomResolutionEditingWidth,
              child: _resolutionInput(_customHeight),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resolutionInput(TextEditingController controller) {
    return TextField(
      decoration: InputDecoration(
        border: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.fromLTRB(3, 3, 3, 3),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
        FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
      ],
      controller: controller,
    ).workaroundFreezeLinuxMint();
  }

  List<Widget> _supportedResolutionMenuButtons() => resolutions
      .map(
        (e) => RdoMenuButton(
          value: '${e.width}x${e.height}',
          groupValue: _groupValue,
          onChanged: (String? value) => _onChanged(value),
          ffi: widget.ffi,
          child: Text('${e.width}x${e.height}'),
        ),
      )
      .toList();

  Resolution? _getBestFitResolution() {
    if (_localResolution == null) {
      return null;
    }

    if (ffiModel.isVirtualDisplayResolution) {
      return _localResolution!;
    }

    for (final r in resolutions) {
      if (r.width == _localResolution!.width &&
          r.height == _localResolution!.height) {
        return r;
      }
    }

    return null;
  }

  bool _isRemoteResolutionFitLocal() {
    if (_localResolution == null) {
      return true;
    }
    final bestFitResolution = _getBestFitResolution();
    if (bestFitResolution == null) {
      return true;
    }
    return bestFitResolution.width == rect?.width.toInt() &&
        bestFitResolution.height == rect?.height.toInt();
  }
}

class _KeyboardMenu extends StatelessWidget {
  final String id;
  final FFI ffi;
  _KeyboardMenu({Key? key, required this.id, required this.ffi})
    : super(key: key);

  PeerInfo get pi => ffi.ffiModel.pi;

  @override
  Widget build(BuildContext context) {
    var ffiModel = Provider.of<FfiModel>(context);
    if (!ffiModel.keyboard) return Offstage();
    toolbarToggles() {
      final toggles = toolbarKeyboardToggles(ffi)
          .map(
            (e) =>
                CkbMenuButton(
                      value: e.value,
                      onChanged: e.onChanged,
                      child: e.child,
                      ffi: ffi,
                    )
                    as Widget,
          )
          .toList();
      if (toggles.isNotEmpty) {
        toggles.add(Divider());
      }
      return toggles;
    }

    return _IconSubmenuButton(
      tooltip: 'Keyboard Settings',
      icon: const Icon(Symbols.keyboard),
      ffi: ffi,
      menuChildrenGetter: (_) => [
        keyboardMode(),
        localKeyboardType(),
        inputSource(),
        Divider(),
        viewMode(),
        if ([
          kPeerPlatformWindows,
          kPeerPlatformMacOS,
          kPeerPlatformLinux,
        ].contains(pi.platform))
          showMyCursor(),
        Divider(),
        ...toolbarToggles(),
        ...mouseSpeed(),
        ...mobileActions(),
      ],
    );
  }

  mouseSpeed() {
    final speedWidgets = [];
    final sessionId = ffi.sessionId;
    if (isDesktop) {
      if (ffi.ffiModel.keyboard) {
        final enabled = !ffi.ffiModel.viewOnly;
        final trackpad = MenuButton(
          child: Text(translate('Trackpad speed')).paddingOnly(left: 26.0),
          onPressed: enabled ? () => trackpadSpeedDialog(sessionId, ffi) : null,
          ffi: ffi,
        );
        speedWidgets.add(trackpad);
      }
    }
    return speedWidgets;
  }

  keyboardMode() {
    return futureBuilder(
      future: () async {
        return await bind.sessionGetKeyboardMode(sessionId: ffi.sessionId) ??
            kKeyLegacyMode;
      }(),
      hasData: (data) {
        final groupValue = data as String;
        List<InputModeMenu> modes = [
          InputModeMenu(key: kKeyLegacyMode, menu: 'Legacy mode'),
          InputModeMenu(key: kKeyMapMode, menu: 'Map mode'),
          InputModeMenu(key: kKeyTranslateMode, menu: 'Translate mode'),
        ];
        List<RdoMenuButton> list = [];
        final enabled = !ffi.ffiModel.viewOnly;
        onChanged(String? value) async {
          if (value == null) return;
          await bind.sessionSetKeyboardMode(
            sessionId: ffi.sessionId,
            value: value,
          );
          await ffi.inputModel.updateKeyboardMode();
        }

        // If use flutter to grab keys, we can only use one mode.
        // Map mode and Legacy mode, at least one of them is supported.
        String? modeOnly;
        // Keep both map and legacy mode on web at the moment.
        // TODO: Remove legacy mode after web supports translate mode on web.
        if (isInputSourceFlutter && isDesktop) {
          if (bind.sessionIsKeyboardModeSupported(
            sessionId: ffi.sessionId,
            mode: kKeyMapMode,
          )) {
            modeOnly = kKeyMapMode;
          } else if (bind.sessionIsKeyboardModeSupported(
            sessionId: ffi.sessionId,
            mode: kKeyLegacyMode,
          )) {
            modeOnly = kKeyLegacyMode;
          }
        }

        for (InputModeMenu mode in modes) {
          if (modeOnly != null && mode.key != modeOnly) {
            continue;
          } else if (!bind.sessionIsKeyboardModeSupported(
            sessionId: ffi.sessionId,
            mode: mode.key,
          )) {
            continue;
          }

          if (pi.isWayland && mode.key != kKeyMapMode) {
            continue;
          }

          var text = translate(mode.menu);
          if (mode.key == kKeyTranslateMode) {
            text = '$text beta';
          }
          list.add(
            RdoMenuButton<String>(
              child: Text(text),
              value: mode.key,
              groupValue: groupValue,
              onChanged: enabled ? onChanged : null,
              ffi: ffi,
            ),
          );
        }
        return Column(children: list);
      },
    );
  }

  localKeyboardType() {
    final localPlatform = getLocalPlatformForKBLayoutType(pi.platform);
    final visible = localPlatform != '';
    if (!visible) return Offstage();
    final enabled = !ffi.ffiModel.viewOnly;
    return Column(
      children: [
        Divider(),
        MenuButton(
          child: Text(
            '${translate('Local keyboard type')}: ${KBLayoutType.value}',
          ),
          trailingIcon: const Icon(Symbols.settings),
          ffi: ffi,
          onPressed: enabled
              ? () => showKBLayoutTypeChooser(localPlatform, ffi.dialogManager)
              : null,
        ),
      ],
    );
  }

  inputSource() {
    final supportedInputSource = bind.mainSupportedInputSource();
    if (supportedInputSource.isEmpty) return Offstage();
    late final List<dynamic> supportedInputSourceList;
    try {
      supportedInputSourceList = jsonDecode(supportedInputSource);
    } catch (e) {
      debugPrint('Failed to decode $supportedInputSource, $e');
      return;
    }
    if (supportedInputSourceList.length < 2) return Offstage();
    final inputSource = stateGlobal.getInputSource();
    final enabled = !ffi.ffiModel.viewOnly;
    final children = <Widget>[Divider()];
    children.addAll(
      supportedInputSourceList.map((e) {
        final d = e as List<dynamic>;
        return RdoMenuButton<String>(
          child: Text(translate(d[1] as String)),
          value: d[0] as String,
          groupValue: inputSource,
          onChanged: enabled
              ? (v) async {
                  if (v != null) {
                    await stateGlobal.setInputSource(ffi.sessionId, v);
                    // Release native input; see the macOS trade-offs in RemotePage.
                    if (isMacOS) ffi.inputModel.enterOrLeave(false);
                    await ffi.ffiModel.checkDesktopKeyboardMode();
                    await ffi.inputModel.updateKeyboardMode();
                  }
                }
              : null,
          ffi: ffi,
        );
      }),
    );
    return Column(children: children);
  }

  viewMode() {
    final ffiModel = ffi.ffiModel;
    final enabled = versionCmp(pi.version, '1.2.0') >= 0 && ffiModel.keyboard;
    return CkbMenuButton(
      value: ffiModel.viewOnly,
      onChanged: enabled
          ? (value) async {
              if (value == null) return;
              await bind.sessionToggleOption(
                sessionId: ffi.sessionId,
                value: kOptionToggleViewOnly,
              );
              final viewOnly = await bind.sessionGetToggleOption(
                sessionId: ffi.sessionId,
                arg: kOptionToggleViewOnly,
              );
              ffiModel.setViewOnly(id, viewOnly ?? value);
              final showMyCursor = await bind.sessionGetToggleOption(
                sessionId: ffi.sessionId,
                arg: kOptionToggleShowMyCursor,
              );
              ffiModel.setShowMyCursor(showMyCursor ?? value);
            }
          : null,
      ffi: ffi,
      child: Text(translate('View Mode')),
    );
  }

  showMyCursor() {
    final ffiModel = ffi.ffiModel;
    return CkbMenuButton(
      value: ffiModel.showMyCursor,
      onChanged: (value) async {
        if (value == null) return;
        await bind.sessionToggleOption(
          sessionId: ffi.sessionId,
          value: kOptionToggleShowMyCursor,
        );
        final showMyCursor =
            await bind.sessionGetToggleOption(
              sessionId: ffi.sessionId,
              arg: kOptionToggleShowMyCursor,
            ) ??
            value;
        ffiModel.setShowMyCursor(showMyCursor);

        // Also set view only if showMyCursor is enabled and viewOnly is not enabled.
        if (showMyCursor && !ffiModel.viewOnly) {
          await bind.sessionToggleOption(
            sessionId: ffi.sessionId,
            value: kOptionToggleViewOnly,
          );
          final viewOnly = await bind.sessionGetToggleOption(
            sessionId: ffi.sessionId,
            arg: kOptionToggleViewOnly,
          );
          ffiModel.setViewOnly(id, viewOnly ?? value);
        }
      },
      ffi: ffi,
      child: Text(translate('Show my cursor')),
    ).paddingOnly(left: 26.0);
  }

  mobileActions() {
    if (pi.platform != kPeerPlatformAndroid) return [];
    final enabled = versionCmp(pi.version, '1.2.7') >= 0;
    if (!enabled) return [];
    return [
      Divider(),
      MenuButton(
        child: Text(translate('Back')),
        onPressed: () => ffi.inputModel.onMobileBack(),
        ffi: ffi,
      ),
      MenuButton(
        child: Text(translate('Home')),
        onPressed: () => ffi.inputModel.onMobileHome(),
        ffi: ffi,
      ),
      MenuButton(
        child: Text(translate('Apps')),
        onPressed: () => ffi.inputModel.onMobileApps(),
        ffi: ffi,
      ),
      MenuButton(
        child: Text(translate('Volume up')),
        onPressed: () => ffi.inputModel.onMobileVolumeUp(),
        ffi: ffi,
      ),
      MenuButton(
        child: Text(translate('Volume down')),
        onPressed: () => ffi.inputModel.onMobileVolumeDown(),
        ffi: ffi,
      ),
      MenuButton(
        child: Text(translate('Power')),
        onPressed: () => ffi.inputModel.onMobilePower(),
        ffi: ffi,
      ),
    ];
  }
}

class _ChatMenu extends StatefulWidget {
  final String id;
  final FFI ffi;
  _ChatMenu({Key? key, required this.id, required this.ffi}) : super(key: key);

  @override
  State<_ChatMenu> createState() => _ChatMenuState();
}

class _ChatMenuState extends State<_ChatMenu> {
  // Using in StatelessWidget got `Looking up a deactivated widget's ancestor is unsafe`.
  final chatButtonKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    if (isWeb) {
      return buildTextChatButton();
    } else {
      return _IconSubmenuButton(
        tooltip: 'Chat',
        key: chatButtonKey,
        icon: const Icon(Symbols.forum),
        ffi: widget.ffi,
        menuChildrenGetter: (_) => [textChat(), voiceCall()],
      );
    }
  }

  buildTextChatButton() {
    return _IconMenuButton(
      icon: const Icon(Symbols.chat),
      tooltip: 'Text chat',
      key: chatButtonKey,
      onPressed: _textChatOnPressed,
    );
  }

  textChat() {
    return MenuButton(
      child: Text(translate('Text chat')),
      ffi: widget.ffi,
      onPressed: _textChatOnPressed,
    );
  }

  _textChatOnPressed() {
    RenderBox? renderBox =
        chatButtonKey.currentContext?.findRenderObject() as RenderBox?;
    Offset? initPos;
    if (renderBox != null) {
      final pos = renderBox.localToGlobal(Offset.zero);
      initPos = Offset(pos.dx, pos.dy + _ToolbarTheme.dividerHeight);
    }
    widget.ffi.chatModel.changeCurrentKey(
      MessageKey(widget.ffi.id, ChatModel.clientModeID),
    );
    widget.ffi.chatModel.toggleChatOverlay(chatInitPos: initPos);
  }

  voiceCall() {
    return MenuButton(
      child: Text(translate('Voice call')),
      ffi: widget.ffi,
      onPressed: () =>
          bind.sessionRequestVoiceCall(sessionId: widget.ffi.sessionId),
    );
  }
}

class _VoiceCallMenu extends StatelessWidget {
  final String id;
  final FFI ffi;
  _VoiceCallMenu({Key? key, required this.id, required this.ffi})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    menuChildrenGetter(_IconSubmenuButtonState state) {
      final audioInput = AudioInput(
        builder: (devices, currentDevice, setDevice) {
          return Column(
            children: devices
                .map(
                  (d) => RdoMenuButton<String>(
                    child: Container(
                      child: Text(d, overflow: TextOverflow.ellipsis),
                      constraints: BoxConstraints(maxWidth: 250),
                    ),
                    value: d,
                    groupValue: currentDevice,
                    onChanged: (v) {
                      if (v != null) setDevice(v);
                    },
                    ffi: ffi,
                  ),
                )
                .toList(),
          );
        },
        isCm: false,
        isVoiceCall: true,
      );
      return [
        audioInput,
        Divider(),
        MenuButton(
          child: Text(translate('End call')),
          onPressed: () => bind.sessionCloseVoiceCall(sessionId: ffi.sessionId),
          ffi: ffi,
        ),
      ];
    }

    return Obx(() {
      switch (ffi.chatModel.voiceCallStatus.value) {
        case VoiceCallStatus.waitingForResponse:
          return buildCallWaiting(context);
        case VoiceCallStatus.connected:
          return _IconSubmenuButton(
            tooltip: 'Voice call',
            icon: const Icon(Symbols.call),
            selected: true,
            menuChildrenGetter: menuChildrenGetter,
            ffi: ffi,
          );
        default:
          return Offstage();
      }
    });
  }

  Widget buildCallWaiting(BuildContext context) {
    return _IconMenuButton(
      icon: const Icon(Symbols.phone_in_talk),
      tooltip: "Waiting",
      onPressed: () => bind.sessionCloseVoiceCall(sessionId: ffi.sessionId),
      destructive: true,
    );
  }
}

class _RecordMenu extends StatelessWidget {
  const _RecordMenu({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var ffi = Provider.of<FfiModel>(context);
    var recordingModel = Provider.of<RecordingModel>(context);
    final hideRecordingButton =
        bind.mainGetLocalOption(key: kOptionHideRecordingButton) == 'Y';
    final visible =
        !hideRecordingButton &&
        (recordingModel.start || ffi.permissions['recording'] != false);
    if (!visible) return Offstage();
    return _IconMenuButton(
      icon: Icon(
        recordingModel.start
            ? Symbols.stop_circle
            : Symbols.fiber_manual_record,
      ),
      tooltip: recordingModel.start
          ? 'Stop session recording'
          : 'Start session recording',
      onPressed: () => recordingModel.toggle(),
      destructive: recordingModel.start,
    );
  }
}

class _CloseMenu extends StatelessWidget {
  final String id;
  final FFI ffi;
  const _CloseMenu({Key? key, required this.id, required this.ffi})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return _IconMenuButton(
      icon: const Icon(Symbols.close),
      tooltip: 'Close',
      onPressed: () async {
        if (await showConnEndAuditDialogCloseCanceled(ffi: ffi)) {
          return;
        }
        closeConnection(id: id);
      },
      destructive: true,
    );
  }
}

class _IconMenuButton extends StatelessWidget {
  final Widget icon;
  final String tooltip;
  final bool selected;
  final bool destructive;
  final VoidCallback? onPressed;
  final double? hMargin;
  final double? vMargin;
  final bool topLevel;
  final double? width;
  const _IconMenuButton({
    Key? key,
    required this.icon,
    required this.tooltip,
    this.selected = false,
    this.destructive = false,
    required this.onPressed,
    this.hMargin,
    this.vMargin,
    this.topLevel = true,
    this.width,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget button =
        SizedBox(
          width: width ?? _ToolbarTheme.buttonSize,
          height: _ToolbarTheme.buttonSize,
          child: AuroraSelection(
            index: selected ? 1 : 0,
            builder: (_, progress) => ValueListenableBuilder<double>(
              valueListenable: progress,
              child: Center(child: icon),
              builder: (context, value, child) {
                final selection = value.clamp(0.0, 1.0);
                return MenuItemButton(
                  style: _ToolbarTheme.iconButtonStyle(
                    context,
                    selection: selection,
                    destructive: destructive,
                    animateStyle: false,
                  ),
                  onPressed: onPressed,
                  child: IconTheme.merge(
                    data: IconThemeData(
                      fill: selection,
                      weight: 400 + 100 * selection,
                    ),
                    child: child!,
                  ),
                );
              },
            ),
          ),
        ).marginSymmetric(
          horizontal: hMargin ?? _ToolbarTheme.buttonHMargin,
          vertical: vMargin ?? _ToolbarTheme.buttonVMargin,
        );
    if (tooltip.isNotEmpty) {
      button = Tooltip(message: translate(tooltip), child: button);
    }
    return topLevel ? MenuBar(children: [button]) : button;
  }
}

class _IconSubmenuButton extends StatefulWidget {
  final String tooltip;
  final Widget icon;
  final bool selected;
  final List<Widget> Function(_IconSubmenuButtonState state) menuChildrenGetter;
  final FFI? ffi;
  final double? width;

  _IconSubmenuButton({
    Key? key,
    required this.icon,
    required this.tooltip,
    this.selected = false,
    required this.menuChildrenGetter,
    this.ffi,
    this.width,
  }) : super(key: key);

  @override
  State<_IconSubmenuButton> createState() => _IconSubmenuButtonState();
}

class _IconSubmenuButtonState extends State<_IconSubmenuButton> {
  bool _open = false;

  @override // discard @protected
  void setState(VoidCallback fn) {
    super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    final menuStyle = _ToolbarTheme.defaultMenuStyle(context);
    final menuChildren = _toolbarMenuChildren(
      context,
      widget.menuChildrenGetter(this),
      widget.ffi,
    );
    final button = SizedBox(
      width: widget.width ?? _ToolbarTheme.buttonSize,
      height: _ToolbarTheme.buttonSize,
      child: AuroraSelection(
        index: _open || widget.selected ? 1 : 0,
        builder: (_, progress) => AnimatedBuilder(
          animation: progress,
          child: widget.icon,
          builder: (context, icon) {
            final selection = progress.value.clamp(0.0, 1.0);
            return SubmenuButton(
              menuStyle: menuStyle,
              alignmentOffset: const Offset(0, 4),
              clipBehavior: Clip.antiAlias,
              style: _ToolbarTheme.iconButtonStyle(
                context,
                selection: selection,
                animateStyle: false,
              ),
              onOpen: () => setState(() => _open = true),
              onClose: () => setState(() => _open = false),
              menuChildren: menuChildren,
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(
                    fill: selection,
                    weight: 400 + 100 * selection,
                  ),
                  child: icon!,
                ),
              ),
            );
          },
        ),
      ),
    );
    return MenuBar(
      children: [
        // The Tooltip and SubmenuButton each need a traversal anchor for
        // their overlay. Keep them in separate semantics nodes.
        Semantics(
          container: true,
          child: Tooltip(
            message: translate(widget.tooltip),
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              child: button,
            ),
          ),
        ).marginSymmetric(
          horizontal: _ToolbarTheme.buttonHMargin,
          vertical: _ToolbarTheme.buttonVMargin,
        ),
      ],
    );
  }
}

class _SubmenuButton extends StatelessWidget {
  final List<Widget> menuChildren;
  final Widget? child;
  final FFI ffi;
  const _SubmenuButton({
    Key? key,
    required this.menuChildren,
    required this.child,
    required this.ffi,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SubmenuButton(
      key: key,
      child: child,
      menuChildren: _toolbarMenuChildren(context, menuChildren, ffi),
      menuStyle: _ToolbarTheme.defaultMenuStyle(context),
      clipBehavior: Clip.antiAlias,
    );
  }
}

class MenuButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget? trailingIcon;
  final Widget? child;
  final FFI? ffi;
  MenuButton({
    Key? key,
    this.onPressed,
    this.trailingIcon,
    required this.child,
    this.ffi,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MenuItemButton(
      key: key,
      onPressed: onPressed != null
          ? () {
              if (ffi != null) {
                _menuDismissCallback(ffi!);
              }
              onPressed?.call();
            }
          : null,
      trailingIcon: trailingIcon,
      child: child,
    );
  }
}

class CkbMenuButton extends StatelessWidget {
  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final Widget? child;
  final FFI? ffi;
  const CkbMenuButton({
    Key? key,
    required this.value,
    required this.onChanged,
    required this.child,
    this.ffi,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CheckboxMenuButton(
      key: key,
      value: value,
      child: child,
      onChanged: onChanged != null
          ? (bool? value) {
              if (ffi != null) {
                _menuDismissCallback(ffi!);
              }
              onChanged?.call(value);
            }
          : null,
    );
  }
}

class RdoMenuButton<T> extends StatelessWidget {
  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final Widget? child;
  final FFI? ffi;
  // When true, submenu will be dismissed on activate; when false, it stays open.
  final bool closeOnActivate;
  const RdoMenuButton({
    Key? key,
    required this.value,
    required this.groupValue,
    required this.child,
    this.ffi,
    this.onChanged,
    this.closeOnActivate = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RadioMenuButton(
      value: value,
      groupValue: groupValue,
      child: child,
      closeOnActivate: closeOnActivate,
      onChanged: onChanged != null
          ? (T? value) {
              if (ffi != null && closeOnActivate) {
                _menuDismissCallback(ffi!);
              }
              onChanged?.call(value);
            }
          : null,
    );
  }
}

class _DraggableShowHide extends StatefulWidget {
  final String id;
  final FFI ffi;
  final SessionID sessionId;
  final RxDouble fraction;
  final Rx<_ToolbarEdge> edge;
  final Rxn<_ToolbarEdge> previewEdge;
  final Rxn<double> previewFraction;
  final Rxn<Size> toolbarSize;
  final VoidCallback markDragEpoch;
  final VoidCallback syncDockingOptionsAfterDragIfNeeded;
  final bool isHorizontal;
  // Whether multi-edge docking is enabled for this session (toggled in
  // Settings -> Other). When false, the drag handle slides the toolbar
  // horizontally on the top edge and never switches edges.
  final bool multiEdgeEnabled;
  final RxBool dragging;
  final ToolbarState toolbarState;
  final BorderRadius borderRadius;
  final ValueListenable<double> progress;

  final Function(bool) setFullscreen;
  final Function() setMinimize;

  const _DraggableShowHide({
    Key? key,
    required this.id,
    required this.ffi,
    required this.sessionId,
    required this.fraction,
    required this.edge,
    required this.previewEdge,
    required this.previewFraction,
    required this.toolbarSize,
    required this.markDragEpoch,
    required this.syncDockingOptionsAfterDragIfNeeded,
    required this.isHorizontal,
    required this.multiEdgeEnabled,
    required this.dragging,
    required this.toolbarState,
    required this.progress,
    required this.setFullscreen,
    required this.setMinimize,
    required this.borderRadius,
  }) : super(key: key);

  @override
  State<_DraggableShowHide> createState() => _DraggableShowHideState();
}

class _DraggableShowHideState extends State<_DraggableShowHide> {
  double left = 0.0;
  double right = 1.0;
  Offset? _lastPointerDown;
  Offset? _dragGrabOffset;
  double? _dragLongAxisGrabOffset;
  Size? _dragToolbarSize;

  RxBool get collapse => widget.toolbarState.collapse;

  @override
  initState() {
    super.initState();

    final confLeft = double.tryParse(
      bind.mainGetLocalOption(key: kOptionRemoteMenubarDragLeft),
    );
    if (confLeft == null) {
      bind.mainSetLocalOption(
        key: kOptionRemoteMenubarDragLeft,
        value: left.toString(),
      );
    } else {
      left = confLeft;
    }
    final confRight = double.tryParse(
      bind.mainGetLocalOption(key: kOptionRemoteMenubarDragRight),
    );
    if (confRight == null) {
      bind.mainSetLocalOption(
        key: kOptionRemoteMenubarDragRight,
        value: right.toString(),
      );
    } else {
      right = confRight;
    }
  }

  // Bias applied to the currently-previewed edge so a drag hovering between
  // two edges doesn't flicker. Only relevant when multi-edge is enabled.
  static const double _switchHysteresisPx = 50.0;

  _ToolbarEdge _nearestToolbarEdge(Offset cursor, Size mediaSize) {
    if (!widget.multiEdgeEnabled) return widget.edge.value;

    double rawDist(_ToolbarEdge e) {
      switch (e) {
        case _ToolbarEdge.top:
          return cursor.dy;
        case _ToolbarEdge.bottom:
          return mediaSize.height - cursor.dy;
        case _ToolbarEdge.left:
          return cursor.dx;
        case _ToolbarEdge.right:
          return mediaSize.width - cursor.dx;
      }
    }

    final previewed = widget.previewEdge.value;
    var winner = widget.edge.value;
    var best = double.infinity;
    for (final e in _ToolbarEdge.values) {
      final biased = e == previewed
          ? rawDist(e) - _switchHysteresisPx
          : rawDist(e);
      if (biased < best) {
        best = biased;
        winner = e;
      }
    }
    return winner;
  }

  void _ensureDragGrabOffset(Offset cursor) {
    if (_dragGrabOffset != null) return;
    final mediaSize = MediaQueryData.fromView(View.of(context)).size;
    final toolbarSize = _toolbarSizeForEdge(
      widget.edge.value,
      widget.toolbarSize.value,
    );
    _dragToolbarSize = toolbarSize;
    final toolbarOffset = _toolbarOffsetForEdge(
      edge: widget.edge.value,
      fraction: widget.fraction.value,
      parentSize: mediaSize,
      toolbarSize: toolbarSize,
    );
    _dragGrabOffset = cursor - toolbarOffset;
    _dragLongAxisGrabOffset = _isHorizontalEdge(widget.edge.value)
        ? _dragGrabOffset?.dx
        : _dragGrabOffset?.dy;
  }

  double _dragGrabOffsetForEdge(_ToolbarEdge edge, Size toolbarSize) {
    final offset = _dragLongAxisGrabOffset ?? 0;
    final extent = _isHorizontalEdge(edge)
        ? toolbarSize.width
        : toolbarSize.height;
    return _clampToolbarFraction(offset, 0, extent);
  }

  void _updatePreview(Offset cursor) {
    _ensureDragGrabOffset(cursor);
    final mediaSize = MediaQueryData.fromView(View.of(context)).size;
    final winner = _nearestToolbarEdge(cursor, mediaSize);
    widget.previewEdge.value = winner;

    final toolbarSize = _toolbarSizeForEdge(winner, _dragToolbarSize);
    final grabOffset = _dragGrabOffsetForEdge(winner, toolbarSize);
    final double frac;
    if (winner == _ToolbarEdge.top || winner == _ToolbarEdge.bottom) {
      frac = _fractionForAlignedDrag(
        cursor: cursor.dx,
        grabOffset: grabOffset,
        parentExtent: mediaSize.width,
        toolbarExtent: toolbarSize.width,
        left: left,
        right: right,
      );
    } else {
      final fractionBounds = _fractionBoundsForEdge(winner, left, right);
      frac = _fractionForAlignedDrag(
        cursor: cursor.dy,
        grabOffset: grabOffset,
        parentExtent: mediaSize.height,
        toolbarExtent: toolbarSize.height,
        left: fractionBounds.left,
        right: fractionBounds.right,
      );
    }
    widget.previewFraction.value = frac;
  }

  void _resetDragTracking() {
    _lastPointerDown = null;
    _dragGrabOffset = null;
    _dragLongAxisGrabOffset = null;
    _dragToolbarSize = null;
  }

  void _commitPreview() {
    final newEdge = widget.previewEdge.value;
    final frac = widget.previewFraction.value;
    widget.previewEdge.value = null;
    widget.previewFraction.value = null;
    widget.dragging.value = false;
    widget.markDragEpoch();
    _resetDragTracking();
    widget.syncDockingOptionsAfterDragIfNeeded();
    if (newEdge == null || frac == null) return;
    widget.edge.value = newEdge;
    widget.fraction.value = frac;
    _cacheToolbarDockingOptions(
      sessionId: widget.sessionId,
      edge: newEdge,
      fraction: frac,
      multiEdgeEnabled: widget.multiEdgeEnabled,
    );
    bind.sessionPeerOption(
      sessionId: widget.sessionId,
      name: kOptionRemoteMenubarEdge,
      value: _toolbarEdgeToString(newEdge),
    );
    bind.sessionPeerOption(
      sessionId: widget.sessionId,
      name: kOptionRemoteMenubarFraction,
      value: frac.toString(),
    );
    if (widget.multiEdgeEnabled) {
      return;
    }
    bind.sessionPeerOption(
      sessionId: widget.sessionId,
      name: _legacyRemoteMenubarDragX,
      value: frac.toString(),
    );
  }

  Widget _buildDraggable(BuildContext context) {
    return Listener(
      onPointerDown: (event) => _lastPointerDown = event.position,
      child: Draggable(
        // When multi-edge docking is off the toolbar stays on the top edge,
        // so lock the feedback to horizontal motion — otherwise the handle
        // floats away from the top while dragging and the toolbar looks
        // unmoored. When multi-edge is on we need 2D drag for snap-to-edge.
        axis: widget.multiEdgeEnabled ? null : Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(
            widget.isHorizontal ? Symbols.drag_indicator : Symbols.drag_handle,
            size: 20,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        feedback: widget,
        onDragStarted: () {
          widget.markDragEpoch();
          final pointerDown = _lastPointerDown;
          if (pointerDown != null) {
            _ensureDragGrabOffset(pointerDown);
          }
          widget.dragging.value = true;
          // Seed the preview at the current docked edge/fraction so something
          // shows the instant the drag begins, before the first onDragUpdate.
          widget.previewEdge.value = widget.edge.value;
          widget.previewFraction.value = widget.fraction.value;
        },
        onDragUpdate: (details) {
          _updatePreview(details.globalPosition);
        },
        onDragEnd: (_) => _commitPreview(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFullscreen = stateGlobal.fullscreen;
    final colors = Theme.of(context).colorScheme;

    Widget buttonWrapper(
      VoidCallback? onPressed,
      Widget child, {
      bool destructive = false,
    }) {
      return SizedBox.square(
        dimension: _ToolbarTheme.handleSize,
        child: TextButton(
          onPressed: onPressed,
          style: _ToolbarTheme.iconButtonStyle(
            context,
            destructive: destructive,
          ).copyWith(iconSize: const WidgetStatePropertyAll(20)),
          child: child,
        ),
      );
    }

    final axis = widget.isHorizontal ? Axis.horizontal : Axis.vertical;
    final child = Flex(
      direction: axis,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildDraggable(context),
        Obx(
          () => collapse.isTrue
              ? _MinimizedMonitorSwitchButton(id: widget.id, ffi: widget.ffi)
              : const Offstage(),
        ),
        Obx(
          () => buttonWrapper(
            () {
              widget.setFullscreen(!isFullscreen.value);
            },
            Tooltip(
              message: translate(
                isFullscreen.isTrue ? 'Exit Fullscreen' : 'Fullscreen',
              ),
              child: Icon(
                isFullscreen.isTrue
                    ? Symbols.fullscreen_exit
                    : Symbols.fullscreen,
              ),
            ),
          ),
        ),
        if (!isMacOS && !isWebDesktop)
          Obx(
            () => Offstage(
              offstage: isFullscreen.isFalse,
              child: buttonWrapper(
                widget.setMinimize,
                Tooltip(
                  message: translate('Minimize'),
                  child: Icon(Symbols.remove),
                ),
              ),
            ),
          ),
        buttonWrapper(
          () => setState(() {
            widget.toolbarState.switchCollapse(widget.sessionId);
          }),
          Obx(
            (() => Tooltip(
              message: translate(
                collapse.isFalse ? 'Hide Toolbar' : 'Show Toolbar',
              ),
              child: ListenableBuilder(
                listenable: widget.progress,
                child: const Icon(Symbols.expand_more),
                builder: (_, child) {
                  final edgeAngle = switch (widget.edge.value) {
                    _ToolbarEdge.top => 0.0,
                    _ToolbarEdge.right => math.pi / 2,
                    _ToolbarEdge.bottom => math.pi,
                    _ToolbarEdge.left => -math.pi / 2,
                  };
                  return Transform.rotate(
                    angle: edgeAngle + math.pi * widget.progress.value,
                    child: child,
                  );
                },
              ),
            )),
          ),
        ),
        if (isWebDesktop)
          Obx(() {
            if (collapse.isFalse) {
              return Offstage();
            } else {
              return buttonWrapper(
                () => closeConnection(id: widget.id),
                Tooltip(
                  message: translate('Close'),
                  child: const Icon(Symbols.close),
                ),
                destructive: true,
              );
            }
          }),
      ],
    );
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        border: Border.all(color: _ToolbarTheme.borderColor(context), width: 1),
        borderRadius: widget.borderRadius,
      ),
      child: SizedBox(
        height: widget.isHorizontal ? _ToolbarTheme.handleSize + 2 : null,
        width: widget.isHorizontal ? null : _ToolbarTheme.handleSize + 2,
        child: child,
      ),
    );
  }
}

class InputModeMenu {
  final String key;
  final String menu;

  InputModeMenu({required this.key, required this.menu});
}

_menuDismissCallback(FFI ffi) => ffi.inputModel.refreshMousePos();

List<Widget> _toolbarMenuChildren(
  BuildContext context,
  List<Widget> children,
  FFI? ffi, {
  bool roundFirst = true,
  bool roundLast = true,
}) {
  bool isRow(Widget child) => switch (child) {
    Divider() => false,
    Offstage(:final offstage, :final child) => !offstage && child is! Divider,
    _ => true,
  };
  final first = children.indexWhere(isRow);
  final last = children.lastIndexWhere(isRow);
  final theme = MenuButtonTheme.of(context);
  return [
    for (final (index, child) in children.indexed)
      Listener(
        onPointerHover: ffi == null
            ? null
            : (event) => ffi.inputModel.lastMousePos = event.position,
        child: MouseRegion(
          child: MenuButtonTheme(
            data: MenuButtonThemeData(
              style: (theme.style ?? const ButtonStyle()).copyWith(
                shape: WidgetStatePropertyAll(
                  viewerMenuItemShape(
                    first: roundFirst && index == first,
                    last: roundLast && index == last,
                  ),
                ),
              ),
            ),
            child: child,
          ),
        ),
      ),
  ];
}

class EdgeThicknessControl extends StatelessWidget {
  final double value;
  final ValueChanged<double>? onChanged;
  final ColorScheme? colorScheme;

  const EdgeThicknessControl({
    Key? key,
    required this.value,
    this.onChanged,
    this.colorScheme,
  }) : super(key: key);

  static const double kMin = 20;
  static const double kMax = 150;

  @override
  Widget build(BuildContext context) {
    final colorScheme = this.colorScheme ?? Theme.of(context).colorScheme;

    final slider = SliderTheme(
      data: SliderTheme.of(context).copyWith(
        activeTrackColor: colorScheme.primary,
        thumbColor: colorScheme.primary,
        overlayColor: colorScheme.primary.withOpacity(0.1),
        showValueIndicator: ShowValueIndicator.never,
        thumbShape: _RectValueThumbShape(
          min: EdgeThicknessControl.kMin,
          max: EdgeThicknessControl.kMax,
          width: 52,
          height: 24,
          radius: 4,
          unit: 'px',
        ),
      ),
      child: Semantics(
        value: value.toInt().toString(),
        child: Slider(
          value: value,
          min: EdgeThicknessControl.kMin,
          max: EdgeThicknessControl.kMax,
          divisions: (EdgeThicknessControl.kMax - EdgeThicknessControl.kMin)
              .round(),
          semanticFormatterCallback: (double newValue) =>
              "${newValue.round()}px",
          onChanged: onChanged,
        ),
      ),
    );

    return slider;
  }
}

class _MinimizedMonitorSwitchButton extends StatelessWidget {
  final String id;
  final FFI ffi;

  const _MinimizedMonitorSwitchButton({
    Key? key,
    required this.id,
    required this.ffi,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cycle = _MonitorCycle(id, ffi);
    final colors = Theme.of(context).colorScheme;

    return Obx(() {
      final label = cycle.label;
      if (!mainGetLocalBoolOptionSync(kOptionAllowMonitorSwitchMainToolbar) ||
          !mainGetLocalBoolOptionSync(kOptionAllowMonitorSwitchMinToolbar)) {
        return const Offstage();
      }
      if (cycle.total < 2) return const Offstage();
      final privacyModeState = PrivacyModeState.find(id);
      if (privacyModeState.isNotEmpty &&
          !allowDisplaySwitchInPrivacyMode(
            ffi.ffiModel.pi,
            privacyModeState.value,
          )) {
        return const Offstage();
      }

      return Tooltip(
        message: cycle.tooltip,
        child: SizedBox.square(
          dimension: _ToolbarTheme.handleSize,
          child: TextButton(
            onPressed: cycle.next,
            style: _ToolbarTheme.iconButtonStyle(context),
            child: _numberedMonitor(
              label,
              size: 24,
              color: colors.onSurfaceVariant,
              badgeColor: colors.surfaceContainerHigh,
            ),
          ),
        ),
      );
    });
  }
}
