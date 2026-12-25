import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class ParkingAlertService {
  final DatabaseReference _usersRef = FirebaseDatabase.instance.ref("Users");
  Timer? _timer;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  final Set<String> _warnedSessions = {};
  final Set<String> _expiredSessions = {};

  Future<void> start() async {
    // Cancel existing timer before starting new one
    _timer?.cancel();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    await _localNotifications.initialize(
      settings: const InitializationSettings(android: androidSettings),
    );

    await _requestPermissionIfNeeded();
    await _loadSentAlerts();

    _checkParkingTimes();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      _checkParkingTimes();
    });

    print('🅿️ ParkingAlertService started');
  }

  void stop() {
    _timer?.cancel();
  }

  Future<void> _loadSentAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    _warnedSessions.addAll(prefs.getStringList('warned_sessions') ?? []);
    _expiredSessions.addAll(prefs.getStringList('expired_sessions') ?? []);
  }

  Future<void> _saveSentAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('warned_sessions', _warnedSessions.toList());
    await prefs.setStringList('expired_sessions', _expiredSessions.toList());
  }

  Future<void> _requestPermissionIfNeeded() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _localNotifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        await androidPlugin?.requestNotificationsPermission();
      }
    } catch (_) {}
  }

  Future<void> _checkParkingTimes() async {
    final snapshot = await _usersRef
        .orderByChild('isParking')
        .equalTo(true)
        .once();

    final users = snapshot.snapshot.value as Map<dynamic, dynamic>?;
    if (users == null) {
      print('🔍 No parked users');
      return;
    }

    final now = DateTime.now();
    print('🔍 Checking at ${now.toString().substring(11, 19)}');

    for (final userId in users.keys) {
      final user = users[userId];
      if (user == null) continue;

      final name = user['Name'] ?? 'Unknown';
      final timeStampStr = user['time_stamp']?.toString();
      final durationRaw = user['time_of_subscribe'];

      if (timeStampStr == null || durationRaw == null) {
        print('⚠️ Missing data for $name');
        continue;
      }

      final totalMinutes = double.tryParse(durationRaw.toString());
      if (totalMinutes == null) {
        print('⚠️ Invalid time_of_subscribe for $name: $durationRaw');
        continue;
      }

      DateTime entryTime;
      try {
        final parts = timeStampStr.split(' ');
        if (parts.length != 2) continue;
        final date = parts[0].split('-');
        final time = parts[1].split(':');
        if (date.length != 3 || time.length != 3) continue;

        entryTime = DateTime(
          int.parse(date[0]),
          int.parse(date[1]),
          int.parse(date[2]),
          int.parse(time[0]),
          int.parse(time[1]),
          int.parse(time[2]),
        );
      } catch (e) {
        print('⚠️ Error parsing timestamp for $name: $e');
        continue;
      }

      // Unique key per user + session
      final sessionKey = '${userId}_${entryTime.millisecondsSinceEpoch}';

      final elapsed = now.difference(entryTime);
      final totalAllowed = Duration(minutes: totalMinutes.toInt());
      final timeLeft = totalAllowed - elapsed;
      final elapsedFraction = totalAllowed.inSeconds == 0
          ? 0.0
          : (elapsed.inSeconds / totalAllowed.inSeconds);

      print(
        '🚗 $name: allowed=${totalMinutes}min, elapsed=${elapsed.inMinutes}min, left=${timeLeft.inMinutes}min',
      );

      // 75% WARNING — only once per session
      if (elapsedFraction >= 0.75 &&
          !timeLeft.isNegative &&
          !_warnedSessions.contains(sessionKey)) {
        await _showNotification(
          id: userId.hashCode + 1,
          title: '⏳ Parking Almost Over',
          body:
              '$name: 75% of your time is used '
              '(${elapsed.inMinutes} min elapsed, '
              '${timeLeft.inMinutes} min remaining)',
        );
        _warnedSessions.add(sessionKey);
        await _saveSentAlerts();
        print('🔔 75% warning sent for $name');
      }

      // EXPIRED ALERT — only once per session
      if (timeLeft.isNegative && !_expiredSessions.contains(sessionKey)) {
        await _showNotification(
          id: userId.hashCode + 2,
          title: '❗ Parking Expired',
          body: '$name: your parking time has ended.',
        );
        _expiredSessions.add(sessionKey);
        await _saveSentAlerts();
        print('🔔 Expired alert sent for $name');
      }
    }
  }

  Future<void> _showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    await _localNotifications.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'parking_alerts',
          'Parking Alerts',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}
