import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/clay_icon.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/product_avatar.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../core/widgets/state_message.dart';
import '../../../models/product.dart';
import '../../inventory/data/product_repository.dart';

/// Bottom sheet for picking in-stock products to ship.
/// Closes with the picked products, or null when dismissed.
class ProductPickerSheet extends StatefulWidget {
  final ProductRepository repository;

  /// Products already in the shipment, which are left out of the list.
  final Set<String> excludedIds;

  const ProductPickerSheet({
    super.key,
    required this.repository,
    required this.excludedIds,
  });

  static Future<List<Product>?> show(
    BuildContext context, {
    required ProductRepository repository,
    required Set<String> excludedIds,
  }) {
    return showModalBottomSheet<List<Product>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (_) =>
          ProductPickerSheet(repository: repository, excludedIds: excludedIds),
    );
  }

  @override
  State<ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<ProductPickerSheet> {
  late final Stream<List<Product>> _products = widget.repository
      .watchProducts();
  final Map<String, Product> _picked = {};

  void _toggle(Product product) {
    setState(() {
      if (_picked.remove(product.id) == null) _picked[product.id] = product;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Choose products', style: AppTextStyles.sectionTitle),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: _products,
              builder: (context, snapshot) =>
                  _buildList(snapshot, scrollController),
            ),
          ),
          if (_picked.isNotEmpty)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: PrimaryButton(
                  label: 'Add ${formatCount(_picked.length, 'product')}',
                  onPressed: () =>
                      Navigator.pop(context, _picked.values.toList()),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildList(
    AsyncSnapshot<List<Product>> snapshot,
    ScrollController scrollController,
  ) {
    if (snapshot.hasError) {
      return const StateMessage(
        icon: ClayIcons.warning,
        title: 'Could not load products',
        message: 'Close this and try again.',
      );
    }
    final inventory = snapshot.data;
    if (inventory == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final inStock = inventory.where((p) => p.quantity > 0).toList();
    if (inStock.isEmpty) {
      return const StateMessage(
        icon: ClayIcons.inventory,
        title: 'No stock to ship',
        message: 'Scan a supply receipt or add a product first.',
      );
    }
    final available = inStock
        .where((p) => !widget.excludedIds.contains(p.id))
        .toList();
    if (available.isEmpty) {
      return const StateMessage(
        icon: ClayIcons.success,
        title: 'Everything is added',
        message: 'All products in stock are already in this shipment.',
      );
    }
    return ListView.separated(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: available.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final product = available[index];
        return _PickerTile(
          product: product,
          isPicked: _picked.containsKey(product.id),
          onTap: () => _toggle(product),
        );
      },
    );
  }
}

class _PickerTile extends StatelessWidget {
  final Product product;
  final bool isPicked;
  final VoidCallback onTap;

  const _PickerTile({
    required this.product,
    required this.isPicked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: isPicked,
      child: SoftCard(
        onTap: onTap,
        color: isPicked
            ? Color.alphaBlend(
                colorScheme.primary.withValues(alpha: 0.12),
                colorScheme.surface,
              )
            : null,
        child: Row(
          children: [
            ProductAvatar(name: product.name, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: AppTextStyles.productName),
                  const SizedBox(height: 2),
                  Text(
                    '${formatPeso(product.price)} · '
                    '${product.quantity} in stock',
                    style: AppTextStyles.body.muted(context),
                  ),
                ],
              ),
            ),
            Icon(
              isPicked ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: isPicked
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
