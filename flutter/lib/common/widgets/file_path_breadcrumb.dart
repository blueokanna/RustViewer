import 'package:flutter/material.dart';

import '../viewer_symbols.dart';

class FilePathBreadcrumb extends StatelessWidget {
  const FilePathBreadcrumb({
    super.key,
    required this.controller,
    required this.items,
  });

  final ScrollController controller;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: controller,
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (index, item) in items.indexed) ...[
            if (index > 0)
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Symbols.chevron_left
                    : Symbols.chevron_right,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            item,
          ],
        ],
      ),
    );
  }
}
