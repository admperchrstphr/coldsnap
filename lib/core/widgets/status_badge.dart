import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../models/shipment.dart';
import '../theme/status_tone.dart';

/// Small rounded label for a stock level or a shipment status.
class StatusBadge extends StatelessWidget {
  final String label;
  final StatusTone tone;

  const StatusBadge({super.key, required this.label, required this.tone});

  factory StatusBadge.stock(StockStatus status, {Key? key}) => switch (status) {
    StockStatus.inStock => StatusBadge(
      key: key,
      label: 'In stock',
      tone: StatusTone.success,
    ),
    StockStatus.lowStock => StatusBadge(
      key: key,
      label: 'Low stock',
      tone: StatusTone.warning,
    ),
    StockStatus.outOfStock => StatusBadge(
      key: key,
      label: 'Out of stock',
      tone: StatusTone.danger,
    ),
  };

  factory StatusBadge.shipment(ShipmentStatus status, {Key? key}) =>
      switch (status) {
        ShipmentStatus.completed => StatusBadge(
          key: key,
          label: 'Completed',
          tone: StatusTone.success,
        ),
        ShipmentStatus.pending => StatusBadge(
          key: key,
          label: 'Pending',
          tone: StatusTone.warning,
        ),
        ShipmentStatus.cancelled => StatusBadge(
          key: key,
          label: 'Cancelled',
          tone: StatusTone.danger,
        ),
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tone.background(context),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: tone.foreground(context),
        ),
      ),
    );
  }
}
