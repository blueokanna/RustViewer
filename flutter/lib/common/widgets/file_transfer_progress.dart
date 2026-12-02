import 'package:flutter/material.dart';

class FileTransferProgress extends StatelessWidget {
  const FileTransferProgress({
    super.key,
    required this.value,
    required this.label,
  });

  final double value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: ExcludeSemantics(
            child: Text(label, style: theme.textTheme.labelMedium),
          ),
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: value.isFinite ? value.clamp(0.0, 1.0) : null,
          semanticsValue: label,
        ),
      ],
    );
  }
}
