import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/clay_icon.dart';
import '../../../core/widgets/soft_card.dart';
import '../data/shipment_repository.dart';
import 'shipment_detail_screen.dart';
import 'shipment_list_tab.dart';
import 'create_shipment_screen.dart';
import '../../receipts/presentation/receipts_screen.dart';

/// Shipments screen - view and manage shipment history
/// Shows list of shipments with search and filter capabilities
/// Includes a Receipts tab for viewing all generated receipts
class ShipmentsScreen extends StatefulWidget {
  const ShipmentsScreen({super.key});

  @override
  State<ShipmentsScreen> createState() => _ShipmentsScreenState();
}

class _ShipmentsScreenState extends State<ShipmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ShipmentRepository _repository = ShipmentRepository();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shipments'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(_tabBarHeight),
          child: _SegmentedTabs(controller: _tabController),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          ShipmentListTab(
            watch: _repository.watchShipments,
            delete: _repository.deleteShipment,
            noun: 'shipment',
            icon: ClayIcons.shipments,
            emptyMessage: 'Tap New shipment to send your first order.',
            deleteMessage:
                'The receipts are deleted too. Stock is not added back.',
            subtitleOf: (shipment) =>
                formatCount(shipment.items.length, 'product'),
            detailBuilder: (shipment) =>
                ShipmentDetailScreen(shipment: shipment),
          ),
          const ReceiptsScreen(),
        ],
      ),
      // The one "create" action on this screen.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateShipmentScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('New shipment'),
      ),
    );
  }
}

const double _tabBarHeight = 60;

/// Rounded two-option switch for the Shipments / Receipts tabs.
class _SegmentedTabs extends StatelessWidget {
  final TabController controller;

  const _SegmentedTabs({required this.controller});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Container(
        height: 48,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: SoftCard.softShadow(
            Theme.of(context).brightness == Brightness.dark,
          ),
        ),
        child: TabBar(
          controller: controller,
          dividerColor: Colors.transparent,
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          labelColor: colorScheme.onPrimary,
          unselectedLabelColor: colorScheme.onSurfaceVariant,
          labelStyle: AppTextStyles.button.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: AppTextStyles.button.copyWith(fontSize: 15),
          splashBorderRadius: BorderRadius.circular(20),
          tabs: const [
            Tab(text: 'Shipments'),
            Tab(text: 'Receipts'),
          ],
        ),
      ),
    );
  }
}
