import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/clay_icon.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../models/product.dart';
import '../../inventory/data/product_repository.dart';
import '../../scan_receipt/presentation/scan_screen.dart';
import '../../shipments/presentation/create_shipment_screen.dart';

/// Home screen - the main entry point after login.
///
/// Layout, top to bottom:
/// 1. Friendly greeting with today's date.
/// 2. Scan Receipt hero card (the most common daily task).
/// 3. Create Shipment card.
/// 4. A two-number inventory glance, streamed live from Firestore.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const double _pagePadding = 20;

  void _openScan(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ScanScreen()),
    );
  }

  void _openCreateShipment(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CreateShipmentScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(_pagePadding),
          children: [
            const _Greeting(),
            const SizedBox(height: 24),
            _ScanHeroCard(onTap: () => _openScan(context)),
            const SizedBox(height: 14),
            SoftCard(
              onTap: () => _openCreateShipment(context),
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const ClayIconTile(
                    ClayIcons.shipments,
                    size: 56,
                    tint: AppColors.softBlue,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Create Shipment',
                          style: AppTextStyles.productName.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Pick products, get a receipt',
                          style: AppTextStyles.bodySecondary.muted(context),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text('At a glance', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 12),
            const _InventoryGlance(),
          ],
        ),
      ),
    );
  }
}

/// Date line plus a time-of-day greeting.
class _Greeting extends StatelessWidget {
  const _Greeting();

  static String _greetingFor(DateTime now) {
    if (now.hour < 12) return 'Good morning';
    if (now.hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('EEEE, MMM d').format(now),
                style: AppTextStyles.friendlyAccent
                    .merge(textTheme.bodySmall)
                    .copyWith(fontSize: 14),
              ),
              const SizedBox(height: 2),
              Text(
                _greetingFor(now),
                style: AppTextStyles.pageTitle.merge(textTheme.headlineMedium),
              ),
            ],
          ),
        ),
        const ClayIcon(ClayIcons.snowflake, size: 44),
      ],
    );
  }
}

/// Lavender hero card for the primary daily action.
class _ScanHeroCard extends StatelessWidget {
  final VoidCallback onTap;

  const _ScanHeroCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderRadius = BorderRadius.circular(SoftCard.radius + 4);

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: SoftCard.softShadow(isDark),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.actionLavender, AppColors.darkLavender],
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Scan Receipt',
                        style: AppTextStyles.pageTitle.copyWith(
                          fontSize: 24,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Add stock from a supplier receipt',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const _HeroPill(label: 'Start scan'),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ClayIconTile(
                  ClayIcons.scan,
                  size: 92,
                  tint: AppColors.white.withValues(alpha: 0.92),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small white call-to-action pill inside the hero card.
class _HeroPill extends StatelessWidget {
  final String label;

  const _HeroPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTextStyles.button.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.darkLavender,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            Icons.arrow_forward_rounded,
            size: 18,
            color: AppColors.darkLavender,
          ),
        ],
      ),
    );
  }
}

/// Two live numbers: products on hand and items running low.
/// Kept deliberately small so Home doesn't become an analytics dashboard.
class _InventoryGlance extends StatefulWidget {
  const _InventoryGlance();

  @override
  State<_InventoryGlance> createState() => _InventoryGlanceState();
}

class _InventoryGlanceState extends State<_InventoryGlance> {
  final Stream<List<Product>> _products = ProductRepository().watchProducts();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Product>>(
      stream: _products,
      builder: (context, snapshot) {
        final products = snapshot.data;
        final total = products?.length;
        final needsRestock = products
            ?.where((p) => p.stockStatus != StockStatus.inStock)
            .length;

        return Row(
          children: [
            Expanded(
              child: _GlanceTile(
                icon: ClayIcons.inventory,
                tint: AppColors.softYellow,
                value: total,
                label: 'Products',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _GlanceTile(
                icon: ClayIcons.warning,
                tint: AppColors.softPink,
                value: needsRestock,
                label: 'Low stock',
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GlanceTile extends StatelessWidget {
  final ClayIcons icon;
  final Color tint;

  /// Null while loading; shows a dash instead of a misleading zero.
  final int? value;
  final String label;

  const _GlanceTile({
    required this.icon,
    required this.tint,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClayIconTile(icon, size: 44, tint: tint),
          const SizedBox(height: 14),
          Text(
            value?.toString() ?? '–',
            style: AppTextStyles.number
                .merge(textTheme.headlineSmall)
                .copyWith(fontWeight: FontWeight.w800),
          ),
          Text(label, style: AppTextStyles.bodySecondary.muted(context)),
        ],
      ),
    );
  }
}
