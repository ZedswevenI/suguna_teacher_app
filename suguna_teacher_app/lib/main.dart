import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:suguna_teachers_app/core/routes/route_config.dart';
import 'package:suguna_teachers_app/core/services/service_locator.dart';
import 'package:suguna_teachers_app/core/theme/app_theme.dart';
import 'package:suguna_teachers_app/services/notification_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize GetStorage
  await GetStorage.init();

  try {
    await Firebase.initializeApp();
    // Must be registered before runApp — this is the hook Dart uses to wake a
    // background isolate when a push arrives while the app isn't in the foreground.
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await NotificationService.instance.initialize();
  } catch (e) {
    debugPrint('Firebase initialization skipped: $e');
  }


  // Initialize services
  ServiceLocator.setupServices();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp.router(
      title: 'Suguna Student App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      routerDelegate: RouteConfig.router.routerDelegate,
      routeInformationParser: RouteConfig.router.routeInformationParser,
      routeInformationProvider: RouteConfig.router.routeInformationProvider,
    );
  }
}
