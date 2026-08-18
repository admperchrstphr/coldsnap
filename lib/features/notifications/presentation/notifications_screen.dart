import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/notification_model.dart';

/// Notifications screen - view notification history (low-stock alerts, shipment reminders)
/// Shows list of notifications with type-based filtering
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> _notifications = [];
  bool _isLoading = true;
  String _activeFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    // In a real implementation, this would load from a repository/Firestore.
    // For now, we populate with sample notifications to demonstrate the UI.
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) {
      setState(() {
        _notifications = _getSampleNotifications();
        _isLoading = false;
      });
    }
  }

  List<AppNotification> _getSampleNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: '1',
        type: NotificationType.lowStock,
        title: 'Low Stock Alert ⚠️',
        body: 'Vanilla Ice Cream is running low (5 left). Time to reorder!',
        timestamp: now.subtract(const Duration(hours: 2)),
        isRead: false,
      ),
      AppNotification(
        id: '2',
        type: NotificationType.shipmentReminder,
        title: 'Shipment Reminder 📦',
        body: 'Shipment to Sweet Treats Cafe scheduled for 16/8/2026',
        timestamp: now.subtract(const Duration(hours: 5)),
        isRead: false,
      ),
      AppNotification(
        id: '3',
        type: NotificationType.lowStock,
        title: 'Low Stock Alert ⚠️',
        body: 'Chocolate Bar is running low (3 left). Time to reorder!',
        timestamp: now.subtract(const Duration(days: 1)),
        isRead: true,
      ),
      AppNotification(
        id: '4',
        type: NotificationType.shipmentReminder,
        title: 'Shipment Reminder 📦',
        body: 'Shipment to Beach Resort scheduled for 15/8/2026',
        timestamp: now.subtract(const Duration(days: 2)),
        isRead: true,
      ),
    ];
  }

  List<AppNotification> _filterNotifications(
    List<AppNotification> notifications,
  ) {
    if (_activeFilter == 'All') return notifications;
    final type = _activeFilter == 'Low Stock'
        ? NotificationType.lowStock
        : NotificationType.shipmentReminder;
    return notifications.where((n) => n.type == type).toList();
  }

  void _applyFilter(String filter) {
    setState(() {
      _activeFilter = filter;
    });
  }

  void _markAsRead(AppNotification notification) {
    setState(() {
      final index = _notifications.indexWhere((n) => n.id == notification.id);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
      }
    });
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
    final filteredNotifications = _filterNotifications(_notifications);
    final unreadCount = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: AppColors.softLavenderBackground,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppColors.softLavenderBackground,
        elevation: 0,
        actions: [
          if (unreadCount > 0)
            Center(
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryLavender,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$unreadCount new',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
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
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryLavender,
              ),
            )
          : filteredNotifications.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredNotifications.length,
              itemBuilder: (context, index) {
                return _NotificationCard(
                  notification: filteredNotifications[index],
                  onTap: () => _markAsRead(filteredNotifications[index]),
                );
              },
            ),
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
                Icons.notifications_none_rounded,
                size: 50,
                color: AppColors.primaryLavender,
              ),
            ),
            const SizedBox(height: 24),
            Text('No notifications', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            Text(
              _activeFilter == 'All'
                  ? 'You\'re all caught up!'
                  : 'No $_activeFilter notifications yet',
              style: AppTextStyles.bodySecondary,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Notification card widget
class _NotificationCard extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const _NotificationCard({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isLowStock = notification.type == NotificationType.lowStock;
    final iconColor = isLowStock
        ? AppColors.warning
        : AppColors.primaryLavender;
    final iconBg = isLowStock ? AppColors.softYellow : AppColors.softLavender;
    final icon = isLowStock
        ? Icons.warning_amber_rounded
        : Icons.local_shipping_rounded;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: notification.isRead ? AppColors.white : AppColors.softLavender,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Notification icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 24, color: iconColor),
              ),
              const SizedBox(width: 16),

              // Notification content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: AppTextStyles.productName.copyWith(
                              fontWeight: notification.isRead
                                  ? FontWeight.w600
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryLavender,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(notification.body, style: AppTextStyles.bodySecondary),
                    const SizedBox(height: 8),
                    Text(
                      _formatTimestamp(notification.timestamp),
                      style: AppTextStyles.bodySecondary.copyWith(
                        fontSize: 12,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}

/// Filter bottom sheet for notifications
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
          Text('Filter Notifications', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(
              Icons.all_inbox_rounded,
              color: AppColors.primaryLavender,
            ),
            title: const Text('All'),
            selected: activeFilter == 'All',
            selectedTileColor: AppColors.softLavender.withValues(alpha: 0.3),
            onTap: () {
              onFilterSelected('All');
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.warning,
            ),
            title: const Text('Low Stock'),
            selected: activeFilter == 'Low Stock',
            selectedTileColor: AppColors.softLavender.withValues(alpha: 0.3),
            onTap: () {
              onFilterSelected('Low Stock');
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.local_shipping_rounded,
              color: AppColors.primaryLavender,
            ),
            title: const Text('Shipment Reminders'),
            selected: activeFilter == 'Shipment Reminders',
            selectedTileColor: AppColors.softLavender.withValues(alpha: 0.3),
            onTap: () {
              onFilterSelected('Shipment Reminders');
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
