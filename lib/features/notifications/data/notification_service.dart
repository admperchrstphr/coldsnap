import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../../../core/theme/app_colors.dart';

/// Service for managing local notifications (low stock alerts, shipment reminders).
/// Uses flutter_local_notifications with timezone support for scheduling.
/// Updated for flutter_local_notifications v20+ API (all named parameters).
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Initialize the notification service.
  /// Must be called before showing/scheduling notifications.
  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone database
    tz_data.initializeTimeZones();

    // Android initialization settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('ic_launcher');

    // iOS initialization settings
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    // Linux/Windows/macOS (basic)
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
      onDidReceiveBackgroundNotificationResponse: _onNotificationTapped,
    );

    // Request permissions (iOS/Android 13+)
    await _requestPermissions();

    _initialized = true;
  }

  /// Request notification permissions.
  Future<void> _requestPermissions() async {
    // Android 13+ (API 33+)
    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    // iOS
    await _notifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Handle notification tap.
  void _onNotificationTapped(NotificationResponse response) {
    // Handle navigation based on payload
    final payload = response.payload;
    if (payload != null) {
      // Future: navigate to relevant screen based on payload
      // e.g., 'low_stock:product_id' or 'shipment:shipment_id'
    }
  }

  /// Show an immediate notification.
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_initialized) await initialize();

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'coldsnap_default',
          'ColdSnap Notifications',
          channelDescription: 'General notifications for ColdSnap',
          importance: Importance.high,
          priority: Priority.high,
          color: AppColors.primaryLavender,
          icon: 'ic_launcher',
          largeIcon: const DrawableResourceAndroidBitmap('ic_launcher'),
          styleInformation: BigTextStyleInformation(body),
        );

    final DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
  }

  /// Schedule a notification for a specific date/time.
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    if (!_initialized) await initialize();

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'coldsnap_scheduled',
          'ColdSnap Scheduled',
          channelDescription: 'Scheduled notifications for reminders',
          importance: Importance.high,
          priority: Priority.high,
          color: AppColors.primaryLavender,
          icon: 'ic_launcher',
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents:
          DateTimeComponents.time, // Repeat daily if needed
      payload: payload,
    );
  }

  /// Cancel a specific notification by ID.
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id: id);
  }

  /// Cancel all notifications.
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Show low stock notification for a product.
  Future<void> showLowStockAlert({
    required String productId,
    required String productName,
    required int currentQuantity,
  }) async {
    final id = productId.hashCode;
    await showNotification(
      id: id,
      title: 'Low Stock Alert ⚠️',
      body:
          '$productName is running low ($currentQuantity left). Time to reorder!',
      payload: 'low_stock:$productId',
    );
  }

  /// Show shipment reminder notification.
  Future<void> showShipmentReminder({
    required String shipmentId,
    required String customerName,
    required DateTime shipmentDate,
  }) async {
    final id = shipmentId.hashCode;
    final dateStr =
        '${shipmentDate.day}/${shipmentDate.month}/${shipmentDate.year}';
    await showNotification(
      id: id,
      title: 'Shipment Reminder 📦',
      body: 'Shipment to $customerName scheduled for $dateStr',
      payload: 'shipment_reminder:$shipmentId',
    );
  }

  /// Schedule daily low stock check (e.g., at 9 AM).
  Future<void> scheduleDailyLowStockCheck() async {
    if (!_initialized) await initialize();

    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, 9, 0);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      id: 999999, // Fixed ID for daily check
      title: 'Daily Stock Check',
      body: 'Tap to review low stock items',
      scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'coldsnap_daily',
          'ColdSnap Daily Check',
          channelDescription: 'Daily low stock check reminder',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily at 9 AM
    );
  }

  /// Check and notify for low stock products.
  /// Called from background or manual trigger.
  Future<void> checkAndNotifyLowStock({
    required List<String> lowStockProductNames,
    required List<int> lowStockQuantities,
    required List<String> lowStockProductIds,
  }) async {
    for (int i = 0; i < lowStockProductNames.length; i++) {
      await showLowStockAlert(
        productId: lowStockProductIds[i],
        productName: lowStockProductNames[i],
        currentQuantity: lowStockQuantities[i],
      );
    }
  }
}
