import 'dart:typed_data';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../firebase_config.dart';

final FlutterLocalNotificationsPlugin _ln = FlutterLocalNotificationsPlugin();
const int _callNotifId = 1001;

const AndroidNotificationChannel _channel = AndroidNotificationChannel(
  'louder_calls',
  'Incoming calls',
  description: 'Rings when someone calls you',
  importance: Importance.max,
  playSound: true,
  enableVibration: true,
);

Future<void> _initLocal() async {
  await _ln.initialize(const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')));
  final a = _ln.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  await a?.createNotificationChannel(_channel);
}

/// Shows the ringing "incoming call" notification (sound + vibration + full screen on a locked phone).
Future<void> showCallNotification(String caller, String kind) async {
  await _ln.show(
    _callNotifId,
    'Incoming $kind call',
    '$caller is calling you',
    NotificationDetails(
      android: AndroidNotificationDetails(
        'louder_calls',
        'Incoming calls',
        channelDescription: 'Rings when someone calls you',
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.call,
        fullScreenIntent: true,
        ongoing: true,
        autoCancel: true,
        timeoutAfter: 40000,
        playSound: true,
        enableVibration: true,
        vibrationPattern: Int64List.fromList([0, 900, 500, 900, 500, 900]),
        additionalFlags: Int32List.fromList([4]), // FLAG_INSISTENT: keep ringing until answered
        visibility: NotificationVisibility.public,
      ),
    ),
  );
}

/// Runs when a push arrives while the app is in the background or closed.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage m) async {
  try {
    await Firebase.initializeApp(options: firebaseOptions);
  } catch (_) {}
  await _initLocal();
  final d = m.data;
  if (d['type'] == 'incoming_call') {
    await showCallNotification(d['caller'] ?? 'Someone', d['kind'] ?? 'voice');
  }
}

class Push {
  static bool fb = false;

  static Future<void> init() async {
    try {
      await _initLocal();
      final a = _ln.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await a?.requestNotificationsPermission();
    } catch (_) {}
    if (!firebaseReady) return;
    try {
      await Firebase.initializeApp(options: firebaseOptions);
      FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
      fb = true;
    } catch (_) {}
  }

  static Future<String?> token() async {
    if (!fb) return null;
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (_) {
      return null;
    }
  }

  static void onTokenRefresh(void Function(String) f) {
    if (fb) FirebaseMessaging.instance.onTokenRefresh.listen(f);
  }

  static Future<void> ring(String caller, String kind) async {
    try {
      await showCallNotification(caller, kind);
    } catch (_) {}
  }

  static Future<void> stopRing() async {
    try {
      await _ln.cancel(_callNotifId);
    } catch (_) {}
  }
}
