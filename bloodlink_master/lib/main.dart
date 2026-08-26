import 'package:bloodlink/config/firebase/firebase_options.dart';
import 'package:bloodlink/core/theme/app_theme.dart';
import 'package:bloodlink/repositories/auth_repository.dart';
import 'package:bloodlink/repositories/blood_inventory_repository.dart';
import 'package:bloodlink/repositories/blood_request_repository.dart';
import 'package:bloodlink/repositories/hospital_repository.dart';
import 'package:bloodlink/repositories/user_repository.dart';
import 'package:bloodlink/routes/app_router.dart';
import 'package:bloodlink/services/auth_service.dart';
import 'package:bloodlink/services/firestore_service.dart';
import 'package:bloodlink/services/geoapify_service.dart';
import 'package:bloodlink/services/location_service.dart';
import 'package:bloodlink/services/notification_service.dart';
import 'package:bloodlink/services/qr_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint("Handling a background message: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Initialize FCM
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
  }

  // Initialize Services
  final authService = AuthService();
  final firestoreService = FirestoreService();
  final locationService = LocationService();
  final geoapifyService = GeoapifyService();
  final notificationService = NotificationService(firestoreService);
  final qrService = QRService(firestoreService);

  // Initialize Repositories
  final userRepository = UserRepository(firestoreService);
  final authRepository = AuthRepository(authService, userRepository);
  final bloodRequestRepository = BloodRequestRepository(firestoreService);
  final hospitalRepository = HospitalRepository(firestoreService);
  final bloodInventoryRepository = BloodInventoryRepository(firestoreService);

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: authRepository),
        Provider<UserRepository>.value(value: userRepository),
        Provider<BloodRequestRepository>.value(value: bloodRequestRepository),
        Provider<HospitalRepository>.value(value: hospitalRepository),
        Provider<BloodInventoryRepository>.value(value: bloodInventoryRepository),
        Provider<LocationService>.value(value: locationService),
        Provider<GeoapifyService>.value(value: geoapifyService),
        Provider<NotificationService>.value(value: notificationService),
        Provider<QRService>.value(value: qrService),
      ],
      child: const BloodLinkApp(),
    ),
  );
}

class BloodLinkApp extends StatelessWidget {
  const BloodLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Blood Link',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      initialRoute: AppRouter.splash,
      onGenerateRoute: AppRouter.generateRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}
