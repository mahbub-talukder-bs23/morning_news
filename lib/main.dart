import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/core/gen/l10n/app_localizations.dart';
import 'src/core/logger/riverpod_log.dart';
import 'src/presentation/core/application_state/localization_provider/localization_provider.dart';
import 'src/presentation/core/router/router.dart';
import 'src/presentation/core/theme/theme.dart';

import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you are going to use other Firebase services in the background, you will need to
  // initialize Firebase here again because this runs in a separate isolate.
  // await Firebase.initializeApp();
  if (kDebugMode) {
    print('Got a message whilst in the background!');
    print('Message data: \${message.data}');
  }
}

void runMainApp(FirebaseOptions firebaseOptions) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);

  // You may set the permission requests to "provisional" which allows the user
  // to choose what type of notifications they would like to receive.
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );

  // For apple platforms, make sure the APNS token is available before making
  // any FCM plugin API calls
  if (Platform.isIOS || Platform.isMacOS) {
    final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
    if (apnsToken != null) {
      // APNS token is available, get the FCM Token
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (kDebugMode) {
        print('FCM Token (Apple): $fcmToken');
      }
    } else {
      if (kDebugMode) {
        print('APNS token is null. You may need to run on a physical device.');
      }
    }
  } else {
    // For non-Apple platforms (like Android), directly request the FCM token
    final fcmToken = await FirebaseMessaging.instance.getToken();
    if (kDebugMode) {
      print('FCM Token (Android): $fcmToken');
    }
  }

  // Handle push notifications when the app is open in the foreground
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    if (kDebugMode) {
      print('Got a message whilst in the foreground!');
      print('Message data: \${message.data}');
    }

    if (message.notification != null) {
      if (kDebugMode) {
        print(
          'Message also contained a notification: '
          '\${message.notification?.title} - '
          '\${message.notification?.body}',
        );
      }
    }
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    if (kDebugMode) {
      print('Message clicked!');
      print('Message data: \${message.data}');
    }
    // You can navigate to a specific screen based on the message data
    // For example: context.go('/details', extra: message.data);
  });

  // Handle background messages
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Get the initial message if the app was opened from a terminated state
  final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
  if (initialMessage != null) {
    if (kDebugMode) {
      print('App opened from terminated state via notification!');
      print('Message data: \${initialMessage.data}');
    }
    // Handle the initial message
  }

  runApp(ProviderScope(observers: [RiverpodObserver()], child: const MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: ref.watch(localizationProvider),
        theme: context.lightTheme,
        darkTheme: context.darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: ref.read(goRouterProvider),
      ),
    );
  }
}
