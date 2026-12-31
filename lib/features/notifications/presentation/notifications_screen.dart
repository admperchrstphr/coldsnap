import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/clay_icon.dart';
import '../../../core/widgets/product_avatar.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../core/widgets/state_message.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/product.dart';
import '../../inventory/data/product_repository.dart';
import '../../inventory/presentation/product_detail_screen.dart';

/// Live list of products that are low or out of stock.
///
/// The list comes straight from the inventory, so it clears itself once a
/// product is restocked. The limit is set in `Product.stockStatus`.
class NotificationsScreen extends StatefulWidget {
  final ProductRepository? repository;

  const NotificationsScreen({super.key, this.repository});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final ProductRepository _repository =
      widget.repository ?? ProductRepository();
  late Stream<List<Product>> _products = _repository.watchProducts();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: SafeArea(
        child: StreamBuilder<List<Product>>(
          stream: _products,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              debugPrint('Notifications stream error: ${snapshot.error}');
              return StateMessage(
                icon: ClayIcons.warning,
                title: 'Your notifications did not load',
                message: 'Check your connection and try again.',
                action: OutlinedButton(
                  onPressed: () =>
                      setState(() => _products = _repository.watchProducts()),
                  child: const Text('Try again'),
                ),
              );
            }
            final products = snapshot.data;
            if (products == null) {
              return const Center(child: CircularProgressIndicator());
            }

            // Emptiest first: those need attention soonest.
            final lowStock =
                products
                    .where((p) => p.stockStatus != StockStatus.inStock)
                    .toList()
                  ..sort((a, b) => a.quantity.compareTo(b.quantity));
            if (lowStock.isEmpty) {
              return const StateMessage(
                icon: ClayIcons.success,
                title: 'Nothing to restock',
                message: 'Products that run low will show up here.',
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: lowStock.length,
              itemBuilder: (context, index) => _LowStockCard(lowStock[index]),
            );
          },
        ),
      ),
    );
  }
}

class _LowStockCard extends StatelessWidget {
  final Product product;

  const _LowStockCard(this.product);

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ProductDetailScreen(product: product),
        ),
      ),
      child: Row(
        children: [
          ProductAvatar(name: product.name),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: AppTextStyles.productName),
                const SizedBox(height: 2),
                Text(
                  '${formatCount(product.quantity, 'box', 'boxes')} left',
                  style: AppTextStyles.bodySecondary.muted(context),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge.stock(product.stockStatus),
        ],
      ),
    );
  }
}
