import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';
import '../theme/status_tone.dart';

/// Replaces the search box while the user is picking several rows.
class SelectionBar extends StatelessWidget {
  final int count;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  const SelectionBar({
    super.key,
    required this.count,
    required this.onCancel,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Cancel selection',
          onPressed: onCancel,
          icon: const Icon(Icons.close_rounded),
        ),
        Expanded(
          child: Text('$count selected', style: AppTextStyles.productName),
        ),
        TextButton.icon(
          onPressed: onDelete,
          style: TextButton.styleFrom(
            foregroundColor: StatusTone.danger.foreground(context),
          ),
          icon: const Icon(Icons.delete_outline_rounded),
          label: const Text('Delete'),
        ),
      ],
    );
  }
}
