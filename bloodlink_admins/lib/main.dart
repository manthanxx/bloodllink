import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'models/user_model.dart';
import 'screens/auth/login_screen.dart';
import 'screens/blood_bank/blood_bank_dashboard.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/common/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase using the generated Firebase configuration.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => AuthService()),
        Provider(create: (_) => FirestoreService()),
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: const BloodLinkAdminApp(),
    ),
  );
}

class AppState extends ChangeNotifier {
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  bool _isSplashDone = false;
  bool get isSplashDone => _isSplashDone;

  void setCurrentUser(UserModel? user) {
    _currentUser = user;
    notifyListeners();
  }

  void finishSplash() {
    _isSplashDone = true;
    notifyListeners();
  }

  void logout() async {
    await FirebaseAuth.instance.signOut();
    _currentUser = null;
    notifyListeners();
  }
}

class BloodLinkAdminApp extends StatelessWidget {
  const BloodLinkAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Blood Link - Admin & Blood Bank',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Consumer<AppState>(
        builder: (context, appState, child) {
          if (!appState.isSplashDone) {
            return const SplashWrapper();
          }

          return StreamBuilder<User?>(
            stream: context.read<AuthService>().user,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (snapshot.hasData) {
                return FutureBuilder<UserModel?>(
                  future: context
                      .read<AuthService>()
                      .getUserData(snapshot.data!.uid),
                  builder: (context, userSnapshot) {
                    if (userSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Scaffold(
                        body: Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    if (userSnapshot.hasData &&
                        userSnapshot.data != null) {
                      UserModel user = userSnapshot.data!;

                      // Update AppState with the current user model.
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (appState.currentUser?.uid != user.uid) {
                          appState.setCurrentUser(user);
                        }
                      });

                      if (user.role == 'admin') {
                        return const AdminDashboard();
                      } else if (user.role == 'blood_bank') {
                        return const BloodBankDashboard();
                      } else {
                        return const Scaffold(
                          body: Center(
                            child: Text(
                              'Unauthorized role. Please contact support.',
                            ),
                          ),
                        );
                      }
                    }

                    return const LoginScreen();
                  },
                );
              }

              return const LoginScreen();
            },
          );
        },
      ),
    );
  }
}

class SplashWrapper extends StatefulWidget {
  const SplashWrapper({super.key});

  @override
  State<SplashWrapper> createState() => _SplashWrapperState();
}

class _SplashWrapperState extends State<SplashWrapper> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        context.read<AppState>().finishSplash();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const SplashScreen();
  }
}