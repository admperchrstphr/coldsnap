import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/status_tone.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/clay_icon.dart';
import '../../../core/widgets/search_field.dart';
import '../../../core/widgets/selection_bar.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../core/widgets/state_message.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/shipment.dart';

/// Which shipments the list shows, by date.
enum ShipmentPeriod {
  all('All'),
  week('This week'),
  month('This month');

  final String label;
  const ShipmentPeriod(this.label);

  /// Weeks start on Monday.
  bool contains(DateTime date, {DateTime? today}) {
    final now = today ?? DateTime.now();
    return switch (this) {
      ShipmentPeriod.all => true,
      ShipmentPeriod.week => !date.isBefore(
        DateTime(now.year, now.month, now.day - (now.weekday - 1)),
      ),
      ShipmentPeriod.month => date.year == now.year && date.month == now.month,
    };
  }
}

/// Searchable list used by both the Shipments tab and the Receipts tab.
///
/// Tap a row to open it. Hold a row to select several and delete them.
class ShipmentListTab extends StatefulWidget {
  final Stream<List<Shipment>> Function() watch;
  final Future<void> Function(String id) delete;

  /// What one row is called: "shipment" or "receipt".
  final String noun;
  final ClayIcons icon;
  final String emptyMessage;

  /// Explains what else happens on delete.
  final String deleteMessage;
  final String Function(Shipment shipment) subtitleOf;
  final Widget Function(Shipment shipment) detailBuilder;

  const ShipmentListTab({
    super.key,
    required this.watch,
    required this.delete,
    required this.noun,
    required this.icon,
    required this.emptyMessage,
    required this.deleteMessage,
    required this.subtitleOf,
    required this.detailBuilder,
  });

  @override
  State<ShipmentListTab> createState() => _ShipmentListTabState();
}

class _ShipmentListTabState extends State<ShipmentListTab> {
  final TextEditingController _searchController = TextEditingController();

  // Kept in state so typing in the search box does not restart the stream.
  late Stream<List<Shipment>> _shipments = widget.watch();

  final Set<String> _selectedIds = {};
  String _searchQuery = '';
  ShipmentPeriod _period = ShipmentPeriod.all;

  bool get _isSelecting => _selectedIds.isNotEmpty;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _open(Shipment shipment) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => widget.detailBuilder(shipment)),
    );
  }

  void _toggleSelection(String id) {
    setState(() {
      if (!_selectedIds.remove(id)) _selectedIds.add(id);
    });
  }

  Future<void> _deleteSelected() async {
    final ids = _selectedIds.toList();
    final label = formatCount(ids.length, widget.noun);
    final confirmed = await confirmDestructive(
      context,
      title: 'Delete $label?',
      message: widget.deleteMessage,
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;

    try {
      await Future.wait(ids.map(widget.delete));
      if (!mounted) return;
      setState(_selectedIds.clear);
      showAppMessage(context, '$label deleted', tone: StatusTone.success);
    } catch (error) {
      debugPrint('Deleting ${widget.noun}s failed: $error');
      if (!mounted) return;
      showAppMessage(
        context,
        'Some ${widget.noun}s could not be deleted. Please try again.',
        tone: StatusTone.danger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: _isSelecting
              ? SelectionBar(
                  count: _selectedIds.length,
                  onCancel: () => setState(_selectedIds.clear),
                  onDelete: _deleteSelected,
                )
              : SearchField(
                  controller: _searchController,
                  hint: 'Search by customer',
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
        ),
        Expanded(
          child: StreamBuilder<List<Shipment>>(
            stream: _shipments,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                debugPrint('${widget.noun} stream error: ${snapshot.error}');
                return StateMessage(
                  icon: ClayIcons.warning,
                  title: 'Your ${widget.noun}s did not load',
                  message: 'Check your connection and try again.',
                  action: OutlinedButton(
                    onPressed: () =>
                        setState(() => _shipments = widget.watch()),
                    child: const Text('Try again'),
                  ),
                );
              }
              final shipments = snapshot.data;
              if (shipments == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (shipments.isEmpty) {
                return StateMessage(
                  icon: widget.icon,
                  title: 'No ${widget.noun}s yet',
                  message: widget.emptyMessage,
                );
              }
              return Column(
                children: [
                  _buildPeriodChips(),
                  Expanded(child: _buildList(shipments)),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPeriodChips() {
    final dividerColor = Theme.of(context).dividerTheme.color;

    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
        child: Row(
          children: [
            for (final period in ShipmentPeriod.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(period.label),
                  side: BorderSide(color: dividerColor ?? Colors.transparent),
                  selected: _period == period,
                  onSelected: (_) => setState(() => _period = period),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<Shipment> shipments) {
    final query = _searchQuery.trim().toLowerCase();
    final visible = shipments
        .where((s) => s.customerName.toLowerCase().contains(query))
        .where((s) => _period.contains(s.shipmentDate))
        .toList();
    if (visible.isEmpty) {
      return StateMessage(
        icon: widget.icon,
        title: 'No ${widget.noun}s found',
        message: 'Try another name or time period.',
      );
    }

    return ListView.builder(
      // Bottom space keeps the last row clear of the New shipment button.
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
      itemCount: visible.length,
      itemBuilder: (context, index) {
        final shipment = visible[index];
        return _ShipmentCard(
          key: ValueKey(shipment.id),
          shipment: shipment,
          icon: widget.icon,
          subtitle: widget.subtitleOf(shipment),
          isSelecting: _isSelecting,
          isSelected: _selectedIds.contains(shipment.id),
          onTap: () =>
              _isSelecting ? _toggleSelection(shipment.id) : _open(shipment),
          onLongPress: () => _toggleSelection(shipment.id),
        );
      },
    );
  }
}

/// One row: customer, details, date, and total.
class _ShipmentCard extends StatelessWidget {
  final Shipment shipment;
  final ClayIcons icon;
  final String subtitle;
  final bool isSelecting;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _ShipmentCard({
    super.key,
    required this.shipment,
    required this.icon,
    required this.subtitle,
    required this.isSelecting,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
  });

  static String _dayLabel(DateTime date) {
    final now = DateTime.now();
    final day = DateTime(date.year, date.month, date.day);
    if (day == DateTime(now.year, now.month, now.day)) return 'Today';
    if (day == DateTime(now.year, now.month, now.day - 1)) return 'Yesterday';
    return formatDate(date);
  }

  @override
  Widget build(BuildContext context) {
    final secondary = AppTextStyles.bodySecondary.muted(context);
    return SoftCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Row(
        children: [
          if (isSelecting)
            Checkbox(value: isSelected, onChanged: (_) => onTap()),
          ClayIconTile(icon, size: 52),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shipment.customerName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.productName,
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: secondary),
                // Completed is the normal case, so only label the others.
                if (shipment.status != ShipmentStatus.completed) ...[
                  const SizedBox(height: 6),
                  StatusBadge.shipment(shipment.status),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatPeso(shipment.totalAmount),
                style: AppTextStyles.number,
              ),
              const SizedBox(height: 2),
              Text(_dayLabel(shipment.shipmentDate), style: secondary),
            ],
          ),
        ],
      ),
    );
  }
}
