import 'dart:developer';
import 'dart:io';


import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';




class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  late AndroidNotificationChannel channel;
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
  final _kTestingCrashlytics = true;
  final fatalError = true;

  bool isFlutterLocalNotificationsInitialized = false;
  Future<String?> getToken() async {
    String? token =
        isIOS() ? await _requestPermission() : await _fcm.getToken();
    print("fcm token ${token}");
    return token;
  }

  Future<String?> _requestPermission() async {
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: true,
      sound: true,
    );
// You may set the permission requests to "provisional" which allows the user to choose what type
// of notifications they would like to receive once the user receives a notification.


// For apple platforms, ensure the APNS token is available before making any FCM plugin API calls
final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
print('apns token---------------------------------------------$apnsToken');
if (apnsToken != null) {
 // APNS token is available, make FCM plugin API requests...

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      log('User granted permission');
      //  String? fcm= _fcm.toString();
      // print('fcm----------------------------$fcm' );
      return _fcm.getToken();
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      log('User granted provisional permission');
      return _fcm.getToken();
    } else {
      log('User declined or has not accepted permission');
      return "";
    }}
  }


  bool isIOS() {
    return Platform.isIOS;
  }

  bool isAndroid() {
    return Platform.isAndroid;
  }

  Future<void> setupFlutterNotifications() async {

    /// Update the iOS foreground notification presentation options to allow
    /// heads up notifications.
   FirebaseMessaging.instance.requestPermission(
  alert: true,
  announcement: false,
  badge: true,
  carPlay: false,
  criticalAlert: false,
  provisional: false,
  sound: true,
);
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    
    if (isFlutterLocalNotificationsInitialized) {
      return;
    }
    channel = const AndroidNotificationChannel(
      '1', // id
      'High Importance Notifications', // title
      description:
          'This channel is used for important notifications.', // description
      importance: Importance.high,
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

    
    isFlutterLocalNotificationsInitialized = true;
  }

//   void showFlutterNotification(RemoteMessage message) {
//     RemoteNotification? notification = message.notification;
//     AndroidNotification? android = message.notification?.android;
//  if (notification != null && android != null && !kIsWeb) {
//       Data notificationModel = Data(
//           title: notification.title,
//           image: notification.android?.imageUrl,
//          content: notification.body);

//       flutterLocalNotificationsPlugin.show(
//         notification.hashCode,
//         notification.title,
//         notification.body,
//         NotificationDetails(
//           android: AndroidNotificationDetails(
//             channel.id,
//             channel.name,
//             channelDescription: channel.description,
//             icon: 'launch_background',
//             playSound: true,
//           ),
//         ),
//         // payload: notificationModel.toJsonString(),
//       );
//     }
//   }

  // Future<void> crashReport() async {
  //   // Non-async exceptions
  //   FlutterError.onError = (errorDetails) {
  //     if (fatalError) {
  //       // If you want to record a "fatal" exception
  //       FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  //       // ignore: dead_code
  //     } else {
  //       // If you want to record a "non-fatal" exception
  //       FirebaseCrashlytics.instance.recordFlutterError(errorDetails);
  //     }
  //   };
  //   // Async exceptions
  //   PlatformDispatcher.instance.onError = (error, stack) {
  //     if (fatalError) {
  //       // If you want to record a "fatal" exception
  //       FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  //       // ignore: dead_code
  //     } else {
  //       // If you want to record a "non-fatal" exception
  //       FirebaseCrashlytics.instance.recordError(error, stack);
  //     }
  //     return true;
  //   };
  //   if (_kTestingCrashlytics) {
  //     // Force enable crashlytics collection enabled if we're testing it.
  //     await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
  //   } else {
  //     // Else only enable it in non-debug builds.
  //     // You could additionally extend this to allow users to opt-in.
  //     await FirebaseCrashlytics.instance
  //         .setCrashlyticsCollectionEnabled(!kDebugMode);
  //   }
  // }

  Future<RemoteMessage?> checkForUnOpenedNotifications() async {
    return await FirebaseMessaging.instance.getInitialMessage();
  }
}
