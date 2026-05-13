import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/alert_model.dart';

/// Shows a local notification when the AI classifies an event as gunshot (see [AlertType.gunshot]).
///
/// Uses a baseline on first sync to avoid spamming historical rows. For push when the app is
/// killed, integrate Firebase Cloud Messaging separately.
class OfficerAlertNotificationService {
  OfficerAlertNotificationService._();
  static final OfficerAlertNotificationService instance = OfficerAlertNotificationService._();

  static const _prefsBaselineKey = 'gunshot_notify_baseline_event_id';
  static const _androidChannelId = 'gunshot_alerts';
  static const _androidChannelName = 'Gunshot alerts';

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(initSettings);

    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          _androidChannelId,
          _androidChannelName,
          description: 'Possible gunshots detected by AI',
          importance: Importance.high,
        ),
      );
    }

    _initialized = true;
  }

  /// Call whenever the `device_events` list updates (e.g. from Supabase realtime).
  Future<void> onAlertsUpdated(List<Alert> alerts) async {
    if (!_initialized || alerts.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final ids = alerts.map((a) => int.tryParse(a.id)).whereType<int>().toList();
    if (ids.isEmpty) return;

    final maxId = ids.reduce(max);
    final baseline = prefs.getInt(_prefsBaselineKey);

    if (baseline == null) {
      await prefs.setInt(_prefsBaselineKey, maxId);
      return;
    }

    for (final a in alerts) {
      final id = int.tryParse(a.id);
      if (id == null || id <= baseline) continue;
      if (a.type != AlertType.gunshot) continue;

      await _showGunshotNotification(a);
    }

    if (maxId > baseline) {
      await prefs.setInt(_prefsBaselineKey, maxId);
    }
  }

  Future<void> _showGunshotNotification(Alert alert) async {
    final androidDetails = AndroidNotificationDetails(
      _androidChannelId,
      _androidChannelName,
      channelDescription: 'Possible gunshots detected by AI',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final nid = int.tryParse(alert.id) ?? Random().nextInt(1 << 30);

    try {
      final desc = alert.description;
      await _plugin.show(
        nid,
        'Possible gunshot',
        (desc != null && desc.isNotEmpty)
            ? desc
            : 'Event #${alert.id} — review in Wild Guard.',
        details,
      );
    } catch (e, st) {
      debugPrint('OfficerAlertNotificationService.show failed: $e\n$st');
    }
  }
}
