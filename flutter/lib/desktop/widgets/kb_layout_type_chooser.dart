import 'package:rustviewer/native/bridge/flutter_ffi.dart'
    if (dart.library.html) 'package:rustviewer/web/bridge.dart'
    as bind;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rustviewer/consts.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../common.dart';
import '../../common/viewer_symbols.dart';
import '../../common/viewer_theme.dart';

typedef KBChosenCallback = Future<bool> Function(String);

const String _kKBLayoutTypeISO = 'ISO';
const String _kKBLayoutTypeNotISO = 'Not ISO';

const _kKBLayoutImageMap = {
  _kKBLayoutTypeISO: 'kb_layout_iso',
  _kKBLayoutTypeNotISO: 'kb_layout_not_iso',
};

class _KBChooser extends StatelessWidget {
  final String kbLayoutType;
  final double imageWidth;
  final RxString chosenType;
  final KBChosenCallback cb;
  const _KBChooser({
    required this.kbLayoutType,
    required this.imageWidth,
    required this.chosenType,
    required this.cb,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Obx(() {
      final selected = chosenType.value == kbLayoutType;
      return SizedBox(
        width: imageWidth,
        child: MergeSemantics(
          child: Semantics(
            selected: selected,
            inMutuallyExclusiveGroup: true,
            child: OutlinedButton(
              clipBehavior: Clip.antiAlias,
              style:
                  OutlinedButton.styleFrom(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    backgroundColor: selected
                        ? colors.secondaryContainer
                        : colors.surfaceContainerHigh,
                    foregroundColor: selected
                        ? colors.onSecondaryContainer
                        : colors.onSurface,
                    side: BorderSide(
                      color: selected ? colors.primary : colors.outlineVariant,
                    ),
                  ).copyWith(
                    shape: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.pressed)) {
                        return viewerSmallShape;
                      }
                      if (selected) {
                        return viewerToggleButtonShape.resolve({
                          WidgetState.selected,
                        });
                      }
                      return viewerMenuShape;
                    }),
                  ),
              onPressed: () async {
                if (await cb(kbLayoutType)) chosenType.value = kbLayoutType;
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: SvgPicture.asset(
                      'assets/${_kKBLayoutImageMap[kbLayoutType]}.svg',
                      width: double.infinity,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        selected ? Symbols.check_circle : Symbols.circle,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(kbLayoutType),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

class KBLayoutTypeChooser extends StatelessWidget {
  final RxString chosenType;
  final double width;
  final double height;
  final double dividerWidth;
  final KBChosenCallback cb;
  KBLayoutTypeChooser({
    Key? key,
    required this.chosenType,
    required this.width,
    required this.height,
    required this.dividerWidth,
    required this.cb,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final imageWidth = width / 2 - dividerWidth;
    return SizedBox(
      width: width,
      height: height,
      child: Center(
        child: Row(
          children: [
            _KBChooser(
              kbLayoutType: _kKBLayoutTypeISO,
              imageWidth: imageWidth,
              chosenType: chosenType,
              cb: cb,
            ),
            VerticalDivider(width: dividerWidth * 2),
            _KBChooser(
              kbLayoutType: _kKBLayoutTypeNotISO,
              imageWidth: imageWidth,
              chosenType: chosenType,
              cb: cb,
            ),
          ],
        ),
      ),
    );
  }
}

RxString KBLayoutType = ''.obs;

String getLocalPlatformForKBLayoutType(String peerPlatform) {
  String localPlatform = '';
  if (peerPlatform != kPeerPlatformMacOS) {
    return localPlatform;
  }

  if (isWindows) {
    localPlatform = kPeerPlatformWindows;
  } else if (isLinux) {
    localPlatform = kPeerPlatformLinux;
  } else if (isWebOnWindows || isWebOnLinux) {
    localPlatform = kPeerPlatformWebDesktop;
  }
  return localPlatform;
}

showKBLayoutTypeChooserIfNeeded(
  String peerPlatform,
  OverlayDialogManager dialogManager,
) async {
  final localPlatform = getLocalPlatformForKBLayoutType(peerPlatform);
  if (localPlatform == '') {
    return;
  }
  KBLayoutType.value = bind.getLocalKbLayoutType();
  if (KBLayoutType.value == _kKBLayoutTypeISO ||
      KBLayoutType.value == _kKBLayoutTypeNotISO) {
    return;
  }
  showKBLayoutTypeChooser(localPlatform, dialogManager);
}

showKBLayoutTypeChooser(
  String localPlatform,
  OverlayDialogManager dialogManager,
) {
  dialogManager.show((setState, close, context) {
    return CustomAlertDialog(
      title: Text(
        '${translate('Select local keyboard type')} ($localPlatform)',
      ),
      content: KBLayoutTypeChooser(
        chosenType: KBLayoutType,
        width: 360,
        height: 200,
        dividerWidth: 4.0,
        cb: (String v) async {
          await bind.setLocalKbLayoutType(kbLayoutType: v);
          KBLayoutType.value = bind.getLocalKbLayoutType();
          return v == KBLayoutType.value;
        },
      ),
      actions: [dialogButton('Close', onPressed: close)],
      onCancel: close,
    );
  });
}
