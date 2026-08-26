import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'core/theme/app_theme.dart';
import 'navigation/app_router.dart';
import 'repositories/firebase/firebase_partner_repository_impl.dart';
import 'repositories/firebase/firebase_delivery_repository_impl.dart';
import 'repositories/firebase/firebase_notification_repository_impl.dart';
import 'repositories/firebase/firebase_partner_facility_repository_impl.dart';
import 'services/partner_service.dart';
import 'services/delivery_service.dart';
import 'services/notification_service.dart';
import 'services/partner_facility_service.dart';
import 'services/auth_service.dart';

import 'repositories/firebase/firebase_blood_request_repository_impl.dart';
import 'services/blood_request_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final partnerRepo = FirebasePartnerRepositoryImpl();
  final deliveryRepo = FirebaseDeliveryRepositoryImpl();
  final notificationRepo = FirebaseNotificationRepositoryImpl();
  final facilityRepo = FirebasePartnerFacilityRepositoryImpl();
  final bloodRequestRepo = FirebaseBloodRequestRepositoryImpl();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => PartnerService(partnerRepo)),
        ChangeNotifierProvider(create: (_) => DeliveryService(deliveryRepo)),
        ChangeNotifierProvider(create: (_) => NotificationService(notificationRepo)),
        ChangeNotifierProvider(create: (_) => PartnerFacilityService(facilityRepo)),
        ChangeNotifierProvider(create: (_) => BloodRequestService(bloodRequestRepo)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GoRouter _router = AppRouter().router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Blood Link Partner',
      theme: AppTheme.lightTheme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}