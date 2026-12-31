import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';

/// Minus and plus buttons around a number, sized for easy tapping.
/// A button turns itself off at [min] or [max].
class QuantityStepper extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  /// Set to false when a text field next to the buttons shows the number.
  final bool showValue;

  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 9999,
    this.showValue = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filledTonal(
          tooltip: 'Remove one',
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_rounded),
        ),
        if (showValue)
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 40),
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: AppTextStyles.number,
            ),
          ),
        IconButton.filledTonal(
          tooltip: 'Add one',
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}
