import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/shipment.dart';
import '../data/shipment_repository.dart';
import 'shipment_detail_screen.dart';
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
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Shipments', icon: Icon(Icons.local_shipping_outlined)),
            Tab(text: 'Receipts', icon: Icon(Icons.receipt_long_outlined)),
          ],
          labelColor: AppColors.primaryLavender,
          unselectedLabelColor: AppColors.secondaryText,
          indicatorColor: AppColors.primaryLavender,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ShipmentsTab(repository: _repository),
          const ReceiptsScreen(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateShipmentScreen(),
            ),
          );
        },
        backgroundColor: AppColors.primaryLavender,
        tooltip: 'Create Shipment',
        child: const Icon(Icons.add, color: AppColors.white),
      ),
    );
  }
}

/// Shipments tab - shows list of shipments with search and filter
class _ShipmentsTab extends StatefulWidget {
  final ShipmentRepository repository;

  const _ShipmentsTab({required this.repository});

  @override
  State<_ShipmentsTab> createState() => _ShipmentsTabState();
}

class _ShipmentsTabState extends State<_ShipmentsTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _activeFilter = 'All';

  // Multi-select state
  final Set<String> _selectedShipmentIds = {};
  bool _isSelectionMode = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  void _applyFilter(String filter) {
    setState(() {
      _activeFilter = filter;
    });
  }

  void _toggleSelection(String shipmentId) {
    setState(() {
      if (_selectedShipmentIds.contains(shipmentId)) {
        _selectedShipmentIds.remove(shipmentId);
      } else {
        _selectedShipmentIds.add(shipmentId);
      }
      _isSelectionMode = _selectedShipmentIds.isNotEmpty;
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedShipmentIds.clear();
      _isSelectionMode = false;
    });
  }

  Future<void> _deleteSelectedShipments() async {
    final shipments = await widget.repository.watchShipments().first;
    final selectedShipments = shipments
        .where((s) => _selectedShipmentIds.contains(s.id))
        .toList();
    if (selectedShipments.isEmpty) return;

    // Capture context before the async gap so we never use a stale BuildContext
    final dialogContext = context;
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: dialogContext,
      builder: (_) => AlertDialog(
        title: const Text('Delete Selected Shipments'),
        content: Text(
          'Are you sure you want to delete ${selectedShipments.length} shipment(s)?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      for (final shipment in selectedShipments) {
        await widget.repository.deleteShipment(shipment.id);
      }
      _clearSelection();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${selectedShipments.length} shipment(s) deleted'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  void _navigateToDetail(Shipment shipment) {
    if (_isSelectionMode) {
      _toggleSelection(shipment.id);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ShipmentDetailScreen(shipment: shipment),
        ),
      );
    }
  }

  List<Shipment> _filterShipments(List<Shipment> shipments) {
    // Apply search filter (customer name)
    var filtered = _searchQuery.isEmpty
        ? shipments
        : shipments
              .where(
                (s) => s.customerName.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ),
              )
              .toList();

    // Apply date filter
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (_activeFilter) {
      case 'This Week':
        final weekStart = today.subtract(Duration(days: today.weekday - 1));
        filtered = filtered.where((s) {
          final shipDay = DateTime(
            s.shipmentDate.year,
            s.shipmentDate.month,
            s.shipmentDate.day,
          );
          return shipDay.isAfter(weekStart.subtract(const Duration(days: 1)));
        }).toList();
        break;
      case 'This Month':
        filtered = filtered.where((s) {
          return s.shipmentDate.year == now.year &&
              s.shipmentDate.month == now.month;
        }).toList();
        break;
      case 'All':
      default:
        break;
    }

    return filtered;
  }

  Future<void> _confirmDeleteShipment(Shipment shipment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Shipment'),
        content: Text(
          'Are you sure you want to delete the shipment for "${shipment.customerName}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await widget.repository.deleteShipment(shipment.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Shipment for "${shipment.customerName}" deleted'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete: $e'),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      }
    }
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => _FilterSheet(
        activeFilter: _activeFilter,
        onFilterSelected: _applyFilter,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Selection mode banner
        if (_isSelectionMode)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: AppColors.primaryLavender.withValues(alpha: 0.1),
            child: Row(
              children: [
                Text(
                  '${_selectedShipmentIds.length} selected',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.darkLavender,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _deleteSelectedShipments,
                  icon: const Icon(
                    Icons.delete,
                    color: AppColors.danger,
                    size: 20,
                  ),
                  label: const Text(
                    'Delete',
                    style: TextStyle(color: AppColors.danger),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: _clearSelection,
                  child: const Text('Cancel'),
                ),
              ],
            ),
          )
        else
          // Search bar + filter button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    enabled: !_isSelectionMode,
                    decoration: InputDecoration(
                      hintText: 'Search shipments...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.secondaryText,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.clear,
                                color: AppColors.secondaryText,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                _onSearchChanged('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(
                    Icons.filter_list,
                    color: AppColors.primaryLavender,
                  ),
                  tooltip: 'Filter',
                  onPressed: _showFilterSheet,
                ),
              ],
            ),
          ),

        // Active filter chip
        if (_activeFilter != 'All')
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                label: Text(_activeFilter),
                onDeleted: () => _applyFilter('All'),
                backgroundColor: AppColors.softLavender,
                deleteIconColor: AppColors.primaryLavender,
                labelStyle: const TextStyle(color: AppColors.darkLavender),
              ),
            ),
          ),

        // Shipments list from Firestore
        Expanded(
          child: StreamBuilder<List<Shipment>>(
            stream: widget.repository.watchShipments(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _buildErrorState(snapshot.error.toString());
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final shipments = snapshot.data ?? [];
              final filteredShipments = _filterShipments(shipments);

              if (filteredShipments.isEmpty) {
                return _searchQuery.isEmpty && _activeFilter == 'All'
                    ? _buildEmptyState()
                    : _buildNoResultsState();
              }

              return Column(
                children: [
                  // Shipment count
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Text(
                          '${filteredShipments.length} shipment${filteredShipments.length == 1 ? '' : 's'}',
                          style: AppTextStyles.bodySecondary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Shipments list
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredShipments.length,
                      itemBuilder: (context, index) {
                        final shipment = filteredShipments[index];
                        final isSelected = _selectedShipmentIds.contains(
                          shipment.id,
                        );
                        return _ShipmentCard(
                          shipment: shipment,
                          isSelected: isSelected,
                          onTap: () => _navigateToDetail(shipment),
                          onSelectionToggle: _isSelectionMode
                              ? () => _toggleSelection(shipment.id)
                              : null,
                          onDelete: _isSelectionMode
                              ? null
                              : () => _confirmDeleteShipment(shipment),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.softLavender,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.local_shipping_outlined,
                size: 50,
                color: AppColors.primaryLavender,
              ),
            ),
            const SizedBox(height: 24),
            Text('No shipments yet', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            Text(
              'Create your first shipment to see it here',
              style: AppTextStyles.bodySecondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateShipmentScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Create Shipment'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 64,
            color: AppColors.secondaryText,
          ),
          const SizedBox(height: 16),
          Text('No shipments found', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 8),
          Text(
            'Try a different search term',
            style: AppTextStyles.bodySecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.danger),
            const SizedBox(height: 16),
            Text('Something went wrong', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            Text(
              'Please check your connection and try again.',
              style: AppTextStyles.bodySecondary,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Shipment card widget displaying shipment summary
class _ShipmentCard extends StatelessWidget {
  final Shipment shipment;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final bool isSelected;
  final VoidCallback? onSelectionToggle;

  const _ShipmentCard({
    required this.shipment,
    required this.onTap,
    this.onDelete,
    this.isSelected = false,
    this.onSelectionToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isSelectionMode = onSelectionToggle != null;

    final cardContent = Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: isSelectionMode ? onSelectionToggle : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Selection checkbox (shown in selection mode)
              if (isSelectionMode) ...[
                Checkbox(
                  value: isSelected,
                  onChanged: (_) => onSelectionToggle?.call(),
                  activeColor: AppColors.primaryLavender,
                ),
                const SizedBox(width: 8),
              ],

              // Shipment icon
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.softLavender,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_shipping_rounded,
                  size: 28,
                  color: AppColors.primaryLavender,
                ),
              ),
              const SizedBox(width: 16),

              // Shipment info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shipment.customerName,
                      style: AppTextStyles.productName,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${shipment.items.length} item${shipment.items.length == 1 ? '' : 's'}',
                      style: AppTextStyles.bodySecondary,
                    ),
                  ],
                ),
              ),

              // Date and total
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatDate(shipment.shipmentDate),
                    style: AppTextStyles.bodySecondary,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₱${shipment.totalAmount.toStringAsFixed(2)}',
                    style: AppTextStyles.number.copyWith(
                      fontSize: 16,
                      color: AppColors.primaryLavender,
                    ),
                  ),
                ],
              ),

              if (!isSelectionMode)
                const Icon(Icons.chevron_right, color: AppColors.secondaryText),
            ],
          ),
        ),
      ),
    );

    // Wrap with Dismissible for swipe-to-delete if onDelete is provided (not in selection mode)
    if (onDelete != null && !isSelectionMode) {
      return Dismissible(
        key: Key(shipment.id),
        direction: DismissDirection.endToStart,
        background: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.danger.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          child: const Icon(Icons.delete_outline, color: AppColors.danger),
        ),
        confirmDismiss: (direction) async {
          // Trigger the confirmation dialog via onDelete callback
          onDelete!();
          return false; // We handle deletion in the dialog, always return false
        },
        child: cardContent,
      );
    }

    return cardContent;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final shipmentDay = DateTime(date.year, date.month, date.day);

    if (shipmentDay == today) {
      return 'Today';
    } else if (shipmentDay == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

/// Filter bottom sheet for shipments
class _FilterSheet extends StatelessWidget {
  final String activeFilter;
  final Function(String) onFilterSelected;

  const _FilterSheet({
    required this.activeFilter,
    required this.onFilterSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: AppColors.lightLavender,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text('Filter Shipments', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(
              Icons.date_range,
              color: AppColors.primaryLavender,
            ),
            title: const Text('This Week'),
            selected: activeFilter == 'This Week',
            selectedTileColor: AppColors.softLavender.withValues(alpha: 0.3),
            onTap: () {
              onFilterSelected('This Week');
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.calendar_month,
              color: AppColors.primaryLavender,
            ),
            title: const Text('This Month'),
            selected: activeFilter == 'This Month',
            selectedTileColor: AppColors.softLavender.withValues(alpha: 0.3),
            onTap: () {
              onFilterSelected('This Month');
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.clear_all,
              color: AppColors.secondaryText,
            ),
            title: const Text('Clear Filters'),
            selected: activeFilter == 'All',
            selectedTileColor: AppColors.softLavender.withValues(alpha: 0.3),
            onTap: () {
              onFilterSelected('All');
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
