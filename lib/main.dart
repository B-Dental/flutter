import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'firebase_options.dart';

import 'package:getx_b_dental/middlewares/auth_middleware.dart';
import 'package:getx_b_dental/pages/auth/login.dart';
import 'package:getx_b_dental/pages/auth/signup.dart';
import 'package:getx_b_dental/pages/creates/patient_create.dart';
import 'package:getx_b_dental/pages/creates/payment_create.dart';
import 'package:getx_b_dental/pages/creates/visit_create.dart';
import 'package:getx_b_dental/pages/details/patient_details.dart';
import 'package:getx_b_dental/pages/details/payment_details.dart';
import 'package:getx_b_dental/pages/details/visit_details.dart';
import 'package:getx_b_dental/pages/home.dart';
import 'package:getx_b_dental/themes.dart';
import 'package:getx_b_dental/utils/configured_url.dart';
import 'package:shared_preferences/shared_preferences.dart';

SharedPreferences? sharedPreferences;
const defaultUrl = "https://b-dental.albitar.dev";
var url = defaultUrl;

// Notification globals
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // Handle background message
  debugPrint("🔙 BG Message: ${message.notification?.title}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  sharedPreferences = await SharedPreferences.getInstance();
  url = configuredUrl ?? sharedPreferences!.getString('url') ?? defaultUrl;

  if (_supportsPush) {
    await _setUpNotifications();
  }

  runApp(const MyApp());
}

/// Firebase Messaging has no Windows plugin, and web push is not configured.
bool get _supportsPush =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

Future<void> _setUpNotifications() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Set background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize local notifications
  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initSettings =
      InitializationSettings(android: androidSettings);
  await flutterLocalNotificationsPlugin.initialize(initSettings);

  // Request permissions
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );
  print('🔔 Permission status: ${settings.authorizationStatus}');

  // Handle foreground messages
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    if (message.notification != null) {
      final notification = message.notification!;
      final android = message.notification?.android;

      flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'b_dental_channel',
            'B Dental Notifications',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
    }
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'B-Dental',
      themeMode: ThemeMode.system,
      theme: Themes.light,
      darkTheme: Themes.dark,
      getPages: [
        GetPage(
            name: "/", page: () => Login(), middlewares: [AuthMiddleware()]),
        GetPage(name: "/signup", page: () => SignUp()),
        GetPage(name: "/home", page: () => Home()),
        GetPage(name: "/patient/details", page: () => PatientDetails()),
        GetPage(name: "/patient/create", page: () => PatientCreate()),
        GetPage(name: "/payment/details", page: () => PaymentDetails()),
        GetPage(name: "/payment/create", page: () => PaymentCreate()),
        GetPage(name: "/visit/details", page: () => VisitDetails()),
        GetPage(name: "/visit/create", page: () => VisitCreate()),
      ],
      debugShowCheckedModeBanner: false,
    );
  }
}
