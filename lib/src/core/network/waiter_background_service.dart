import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WaiterBackgroundService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return;
    }

    final service = FlutterBackgroundService();

    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings = InitializationSettings(android: androidSettings);
    await _notificationsPlugin.initialize(initSettings);

    if (Platform.isAndroid) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'kitchen_alerts',
        'Kitchen Alerts',
        description: 'Notifications for when food is ready',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      );

      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: 'kitchen_alerts',
        initialNotificationTitle: 'Boitex POS',
        initialNotificationContent: 'Connected to Kitchen...',
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );
  }

  static void showNotification(String title, String body) {
    if (!Platform.isAndroid && !Platform.isIOS) return;

    _notificationsPlugin.show(
      DateTime.now().millisecond,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'kitchen_alerts',
          'Kitchen Alerts',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  final prefs = await SharedPreferences.getInstance();
  final serverIp = prefs.getString('server_ip') ?? '127.0.0.1';
  final serverPort = prefs.getInt('server_port') ?? 8080;

  WebSocket? backgroundSocket;

  try {
    backgroundSocket = await WebSocket.connect('ws://$serverIp:$serverPort/ws');

    backgroundSocket.listen((message) {
      try {
        final data = jsonDecode(message);

        // We can simplify this to just 'order_updated' if it has a flag, 
        // or keep a specific notification message.
        if (data['type'] == 'order_ready' || (data['type'] == 'order_updated' && data['payload']?['order']?['isAllReady'] == true)) {
          final tableNum = data['tableNumber'] ?? data['payload']?['tableId'] ?? 'Unknown';

          WaiterBackgroundService.showNotification(
            '🔔 Commande Prête!',
            'Table $tableNum: La commande est prête en cuisine.',
          );
        }
      } catch (e) {
        // Ignore parse errors in background
      }
    }, onDone: () {
      // Handle disconnect
    });
  } catch (e) {
    print("Background Socket Error: $e");
  }

  service.on('stopService').listen((event) {
    backgroundSocket?.close();
    service.stopSelf();
  });
}
