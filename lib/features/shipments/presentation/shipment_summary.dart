import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/clay_icon.dart';
import '../../../core/widgets/product_avatar.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../models/shipment.dart';

/// Customer, products, and total for a shipment.
///
/// Shared by the review screen (before saving) and the detail screen (after),
/// so both always show the same information.
class ShipmentSummary extends StatelessWidget {
  final String customerName;
  final List<ShipmentItem> items;
  final double totalAmount;

  const ShipmentSummary({
    super.key,
    required this.customerName,
    required this.items,
    required this.totalAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle('Customer'),
        SoftCard(
          child: Row(
            children: [
              const ClayIcon(ClayIcons.user, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Text(customerName, style: AppTextStyles.productName),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _SectionTitle(formatCount(items.length, 'product')),
        SoftCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              for (final (index, item) in items.indexed) ...[
                if (index > 0) const Divider(height: 1),
                _ItemRow(item),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        SoftCard(child: TotalRow(totalAmount)),
      ],
    );
  }
}

/// "Total" on the left and the amount on the right.
class TotalRow extends StatelessWidget {
  final double amount;

  const TotalRow(this.amount, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text('Total', style: AppTextStyles.sectionTitle),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            formatPeso(amount),
            textAlign: TextAlign.end,
            style: AppTextStyles.number.copyWith(
              fontSize: 24,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(text, style: AppTextStyles.sectionTitle),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final ShipmentItem item;

  const _ItemRow(this.item);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          ProductAvatar(name: item.product.name, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.product.name, style: AppTextStyles.productName),
                Text(
                  '${item.quantity} × ${formatPeso(item.product.price)}',
                  style: AppTextStyles.body.muted(context),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatPeso(item.lineTotal),
            style: AppTextStyles.number.copyWith(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
