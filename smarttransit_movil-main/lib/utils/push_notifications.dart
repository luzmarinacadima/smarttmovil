// File: lib/utils/push_notifications.dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/services/api_service.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

/// --- 1) define el canal global ---
const AndroidNotificationChannel highImportanceChannel = AndroidNotificationChannel(
  'high_importance_channel',
  'Notificaciones',
  description: 'Canal de notificaciones de SmartTransit',
  importance: Importance.high,
  playSound: true,
);

Future<void> setupPushNotifications(BuildContext context) async {
  /// --- 2) permiso Android 13+ ---
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  /// --- 4) inicializa plugin local ---
  const initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  /// --- 5) decide qué hacer en 1.er plano ---
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    final notification = message.notification;
    final android = message.notification?.android;
    if (notification != null && android != null) {
      flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            highImportanceChannel.id,
            highImportanceChannel.name,
            channelDescription: highImportanceChannel.description,
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            playSound: true,
            sound: highImportanceChannel.sound,
          ),
        ),
      );
    }
  });

  /// --- 6) clic en notificación (app background/terminated) ---
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    debugPrint('App abierta desde una notificación: ${message.data}');
    // Navega o muestra diálogo según tu lógica
  });

  /// --- 7) token actualizado ---
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    debugPrint('Nuevo token FCM: $newToken');
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.isLoggedIn && auth.user != null) {
      await ApiService.updatePushToken(token: auth.token!, pushToken: newToken);
    }
  });
}