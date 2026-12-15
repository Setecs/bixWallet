import 'dart:convert';
import 'dart:math';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:wallet/utils/logger/app_logger.dart';

late AndroidNotificationChannel channel;

late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    // await initializeApp();
  } catch (e) {
    AppLogger.logMessage(e);
  }

  flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  channel = const AndroidNotificationChannel(
    'high_importance_channel', // id
    'High Importance Notifications', // title
    importance: Importance.high,
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(
        channel,
      );
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('app_icon',);

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );
  flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
  );
  //if(Platform.isAndroid){
  // FirebaseNotifications.showNotification(message, false);
  //}
  /// Update the iOS foreground notification presentation options to allow
  /// heads up notifications.
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );
}

class FirebaseNotifications {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static checkAppOpencheckAppOpen() async {
    final notificationAppLaunchDetails =
        await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
    if (notificationAppLaunchDetails?.didNotificationLaunchApp ?? false) {
      // await onSelectNotification(notificationAppLaunchDetails.payload);
    }
  }

  static init() async {
    await _messaging.requestPermission(alert: true, sound: true, badge: true);
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    AppLogger.logMessage(await _messaging.getAPNSToken());
    if (!kIsWeb) {
      channel = const AndroidNotificationChannel(
        'high_importance_channel', // id
        'High Importance Notifications', // title
        importance: Importance.high,

        //sound: RawResourceAndroidNotificationSound("alarm"),
        playSound: true,

        enableLights: true,
      );
      flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

      /// Create an Android Notification Channel.
      ///
      /// We use this channel in the `AndroidManifest.xml` file to override the
      /// default FCM channel to enable heads up notifications.
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);

// initialise the plugin. app_icon needs to be a added as a drawable resource to the Android head project
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('app_icon');

      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: DarwinInitializationSettings()
      );
      flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
      );

      /// Update the iOS foreground notification presentation options to allow
      /// heads up notifications.
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
    
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      AppLogger.logMessage("${message.toMap()}");
      // createDeliver(message);
      // showNotification(message, true);
    });
  }

  static initialiseHandlers(BuildContext context) async {
    AppLogger.logMessage("initialiseHandlers");
    Future.delayed(
      const Duration(seconds: 2),
      () async {
        var message = await FirebaseMessaging.instance.getInitialMessage();

        if (message != null) {
          _handleNotificationOpen2(message);
        }
      },
    );

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationOpen2(message);
    });
  }

  static _handleNotificationOpen2(RemoteMessage message) async {
    if (message.data['d_screen_url'] == "chat_notification") {
      // Route route = MaterialPageRoute(
      //     builder: (_) => ChatScreen(
      //       appGroupModel: AppGroupModel.fromChatMap(message.data),
      //       user: ChatUserModel.fromChatMap(message.data),
      //     ));
      
      // await navigatorKey.currentState!.push(route);
    }

    if (message.data['d_screen_url'] == "notifications") {
      // Route route = MaterialPageRoute(
      //     builder: (_) => NotificationS());
      // await navigatorKey.currentState!.push(route);
    }
  }

  static showNotification(RemoteMessage message, bool showForce) {
    RemoteNotification? notification = message.notification;
    AppLogger.logMessage("Notification ");
    int id = Random().nextInt(1000);
    flutterLocalNotificationsPlugin.show(
        id,
        "message.notification?.title",
        message.notification?.body,
        NotificationDetails(
          android: AndroidNotificationDetails(channel.id, channel.name,
              icon: 'res_app_icon',
               sound: const RawResourceAndroidNotificationSound("sound"),
              playSound: true,
              importance: Importance.high),
        ),
        payload: jsonEncode(message.toMap()));

    return;

  }

  static Future<String?> getToken() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        String? apns = await _messaging.getAPNSToken();
        for (int i = 0; apns == null && i < 20; i++) {
          await Future.delayed(const Duration(milliseconds: 500));
          apns = await _messaging.getAPNSToken();
        }
        if (apns == null) return null;
      }
      return await _messaging.getToken();
    } catch (e) {
      AppLogger.logMessage("Firebase token not available: $e");
      return null;
    }
  }
}
