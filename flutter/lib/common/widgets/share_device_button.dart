import 'package:rustviewer/common/viewer_symbols.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../common.dart';
import '../../native/common.dart'
    if (dart.library.html) '../../web/common.dart';

class ShareDeviceButton extends StatelessWidget {
  const ShareDeviceButton({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: '${translate("Copy to clipboard")} · ${translate("ID")} (RV1)',
      icon: const Icon(Symbols.share, size: 18),
      onPressed: () async {
        final invite = makePeerInvitation(controller.text.replaceAll(' ', ''));
        if (invite.isEmpty) {
          showToast(translate('Invalid ID'));
          return;
        }
        try {
          await Clipboard.setData(ClipboardData(text: invite));
          showToast(translate('Copied'));
        } on PlatformException {
          showToast(translate('Failed'));
        }
      },
    );
  }
}
