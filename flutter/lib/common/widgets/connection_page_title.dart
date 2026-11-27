import 'package:rustviewer/common/viewer_symbols.dart';
import 'package:flutter/material.dart';

import '../../common.dart';

Widget getConnectionPageTitle(BuildContext context, bool isWeb) {
  return Row(
    children: [
      Flexible(
          child: Text(
        translate('Control Remote Desktop'),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style:
            Theme.of(context).textTheme.titleLarge?.merge(TextStyle(height: 1)),
      )),
      const SizedBox(width: 6),
      Tooltip(
        waitDuration: Duration(milliseconds: 300),
        message: translate(isWeb ? "web_id_input_tip" : "id_input_tip"),
        child: Icon(
          Symbols.help,
          size: 16,
          color:
              Theme.of(context).textTheme.titleLarge?.color?.withOpacity(0.5),
        ),
      ),
    ],
  );
}
