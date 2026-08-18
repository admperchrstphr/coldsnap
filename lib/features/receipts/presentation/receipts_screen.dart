import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/shipment.dart';
import '../data/receipt_repository.dart';
import 'receipt_detail_screen.dart';

/// Receipts screen - view and manage all generated receipts
/// Shows list of receipts with search and filter capabilities
/// Accessed via the Receipts tab in the Shipments screen
class ReceiptsScreen extends StatefulWidget {
  const ReceiptsScreen({super.key});

  @override
  State<ReceiptsScreen> createState() => _ReceiptsScreenState();
}

class _ReceiptsScreenState extends State<ReceiptsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ReceiptRepository _repository = ReceiptRepository();
  String _searchQuery = '';
  String _activeFilter = 'All';

  // Multi-select state
  final Set<String> _selectedReceiptIds = {};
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

  List<Shipment> _filterReceipts(List<Shipment> receipts) {
    // Apply search filter (customer name)
    var filtered = _searchQuery.isEmpty
        ? receipts
        : receipts
              .where(
                (r) => r.customerName.toLowerCase().contains(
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
        filtered = filtered.where((r) {
          final receiptDay = DateTime(
            r.shipmentDate.year,
            r.shipmentDate.month,
            r.shipmentDate.day,
          );
          return receiptDay.isAfter(
            weekStart.subtract(const Duration(days: 1)),
          );
        }).toList();
        break;
      case 'This Month':
        filtered = filtered.where((r) {
          return r.shipmentDate.year == now.year &&
              r.shipmentDate.month == now.month;
        }).toList();
        break;
      case 'All':
      default:
        break;
    }

    return filtered;
  }

  void _toggleSelection(String receiptId) {
    setState(() {
      if (_selectedReceiptIds.contains(receiptId)) {
        _selectedReceiptIds.remove(receiptId);
      } else {
        _selectedReceiptIds.add(receiptId);
      }
      _isSelectionMode = _selectedReceiptIds.isNotEmpty;
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedReceiptIds.clear();
      _isSelectionMode = false;
    });
  }

  Future<void> _deleteSelectedReceipts() async {
    final receipts = await _repository.watchReceipts().first;
    final selectedReceipts = receipts
        .where((r) => _selectedReceiptIds.contains(r.id))
        .toList();
    if (selectedReceipts.isEmpty) return;

    // Capture context before the async gap so we never use a stale BuildContext
    final dialogContext = context;
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: dialogContext,
      builder: (_) => AlertDialog(
        title: const Text('Delete Selected Receipts'),
        content: Text(
          'Are you sure you want to delete ${selectedReceipts.length} receipt(s)?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      for (final receipt in selectedReceipts) {
        await _repository.deleteReceipt(receipt.id);
      }
      _clearSelection();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${selectedReceipts.length} receipt(s) deleted'),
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
          builder: (context) => ReceiptDetailScreen(shipment: shipment),
        ),
      );
    }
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
                  '${_selectedReceiptIds.length} selected',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.darkLavender,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _deleteSelectedReceipts,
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
          ),

        // Search bar (hidden in selection mode)
        if (!_isSelectionMode)
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search receipts...',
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

        // Receipts list from Firestore
        Expanded(
          child: StreamBuilder<List<Shipment>>(
            stream: _repository.watchReceipts(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _buildErrorState(snapshot.error.toString());
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final receipts = snapshot.data ?? [];
              final filteredReceipts = _filterReceipts(receipts);

              if (filteredReceipts.isEmpty) {
                return _searchQuery.isEmpty && _activeFilter == 'All'
                    ? _buildEmptyState()
                    : _buildNoResultsState();
              }

              return Column(
                children: [
                  // Receipt count
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Text(
                          '${filteredReceipts.length} receipt${filteredReceipts.length == 1 ? '' : 's'}',
                          style: AppTextStyles.bodySecondary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Receipts list
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredReceipts.length,
                      itemBuilder: (context, index) {
                        final receipt = filteredReceipts[index];
                        final isSelected = _selectedReceiptIds.contains(
                          receipt.id,
                        );
                        return _ReceiptCard(
                          shipment: receipt,
                          isSelected: isSelected,
                          onTap: () => _navigateToDetail(receipt),
                          onSelectionToggle: _isSelectionMode
                              ? () => _toggleSelection(receipt.id)
                              : null,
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
                Icons.receipt_long_outlined,
                size: 50,
                color: AppColors.primaryLavender,
              ),
            ),
            const SizedBox(height: 24),
            Text('No receipts yet', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            Text(
              'Create a shipment to generate your first receipt',
              style: AppTextStyles.bodySecondary,
              textAlign: TextAlign.center,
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
          Text('No receipts found', style: AppTextStyles.sectionTitle),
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

/// Receipt card widget displaying receipt summary
class _ReceiptCard extends StatelessWidget {
  final Shipment shipment;
  final VoidCallback onTap;
  final bool isSelected;
  final VoidCallback? onSelectionToggle;

  const _ReceiptCard({
    required this.shipment,
    required this.onTap,
    this.isSelected = false,
    this.onSelectionToggle,
  });

  String _generateReceiptNumber(Shipment shipment) {
    final date = shipment.shipmentDate;
    final suffix = shipment.id.isNotEmpty
        ? shipment.id.substring(0, shipment.id.length.clamp(0, 6))
        : date.millisecondsSinceEpoch.toString().substring(8);
    return 'CS-${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}-$suffix';
  }

  @override
  Widget build(BuildContext context) {
    final isSelectionMode = onSelectionToggle != null;
    final receiptNumber = _generateReceiptNumber(shipment);

    return Card(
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

              // Receipt icon
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.softLavender,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  size: 28,
                  color: AppColors.primaryLavender,
                ),
              ),
              const SizedBox(width: 16),

              // Receipt info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(receiptNumber, style: AppTextStyles.productName),
                    const SizedBox(height: 4),
                    Text(
                      shipment.customerName,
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
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final receiptDay = DateTime(date.year, date.month, date.day);

    if (receiptDay == today) {
      return 'Today';
    } else if (receiptDay == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
