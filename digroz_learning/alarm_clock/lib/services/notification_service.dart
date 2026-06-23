import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/alarm_model.dart';
import '../config/constants.dart';
import '../config/routes.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  factory NotificationService() => instance;
  NotificationService._internal();
  
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  
  Future<void> initialize() async {
    // 🔴 Request Permissions for Android 13+ explicitly
    await _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    
    // 🔴 UPDATED: Wire up tap execution payload response handling
    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
      onDidReceiveBackgroundNotificationResponse: _onBackgroundNotificationTapped,
    );
  }

  // 🔴 Handle click behavior when app is open or in background
  void _onNotificationTapped(NotificationResponse response) {
    final String? payload = response.payload;
    if (payload != null && payload.isNotEmpty) {
      final int? alarmId = int.tryParse(payload);
      if (alarmId != null) {
        // Use global navigation key to jump safely directly to dismiss layout
        AppRoutes.navigatorKey.currentState?.pushNamed(
          AppRoutes.alarmDismiss,
          arguments: alarmId,
        );
      }
    }
  }

  // Required top-level background signature reference
  static void _onBackgroundNotificationTapped(NotificationResponse response) {
    // Background taps are systematically routed via onNotificationTapped upon wake lifecycle hooks
  }
  
  Future<void> showAlarmNotification(AlarmModel alarm) async {
    const androidDetails = AndroidNotificationDetails(
      AppConstants.notificationChannelId,
      AppConstants.notificationChannelName,
      channelDescription: AppConstants.notificationChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      ongoing: true,
      autoCancel: false,
      fullScreenIntent: true,
    );
    
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.critical,
    );
    
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _plugin.show(
      alarm.id.hashCode,
      '⏰ Alarm Active!',
      '${alarm.timeString12} - ${alarm.label.isNotEmpty ? alarm.label : "Time to wake up your brain!"}',
      details,
      payload: alarm.id.toString(), // 🔴 FIX: Added tracking ID payload configuration string here
    );
  }
  
  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id);
  }
}