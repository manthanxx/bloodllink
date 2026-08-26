import 'package:bloodlink/features/auth/forgot_password/forgot_password_screen.dart';
import 'package:bloodlink/features/auth/login/login_screen.dart';
import 'package:bloodlink/features/auth/signup/signup_screen.dart';
import 'package:bloodlink/features/blood_finder/blood_finder_screen.dart';
import 'package:bloodlink/features/blood_request/request_blood_screen.dart';
import 'package:bloodlink/features/home/blood_banks_screen.dart';
import 'package:bloodlink/features/home/faq_screen.dart';
import 'package:bloodlink/features/home/home_screen.dart';
import 'package:bloodlink/features/notifications/notifications_screen.dart';
import 'package:bloodlink/features/profile/complete_profile_screen.dart';
import 'package:bloodlink/features/profile/profile_screen.dart';
import 'package:bloodlink/features/requests/my_requests_screen.dart';
import 'package:bloodlink/features/requests/qr_verification_screen.dart';
import 'package:bloodlink/features/requests/request_tracking_screen.dart';
import 'package:bloodlink/models/blood_request_model.dart';
import 'package:bloodlink/features/splash/splash_screen.dart';
import 'package:flutter/material.dart';

class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String requestBlood = '/request-blood';
  static const String bloodFinder = '/blood-finder';
  static const String myRequests = '/my-requests';
  static const String profile = '/profile';
  static const String completeProfile = '/complete-profile';
  static const String requestTracking = '/request-tracking';
  static const String notifications = '/notifications';
  static const String faq = '/faq';
  static const String bloodBanks = '/blood-banks';
  static const String qrVerification = '/qr-verification';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case signup:
        return MaterialPageRoute(builder: (_) => const SignupScreen());
      case forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case requestBlood:
        return MaterialPageRoute(builder: (_) => const RequestBloodScreen());
      case bloodFinder:
        return MaterialPageRoute(builder: (_) => const BloodFinderScreen());
      case myRequests:
        return MaterialPageRoute(builder: (_) => const MyRequestsScreen());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case completeProfile:
        return MaterialPageRoute(builder: (_) => const CompleteProfileScreen());
      case notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      case faq:
        return MaterialPageRoute(builder: (_) => const FAQScreen());
      case bloodBanks:
        return MaterialPageRoute(builder: (_) => const BloodBanksScreen());
      case qrVerification:
        final request = settings.arguments as BloodRequestModel;
        return MaterialPageRoute(builder: (_) => QRVerificationScreen(request: request));
      case requestTracking:
        final requestId = settings.arguments as String;
        return MaterialPageRoute(builder: (_) => RequestTrackingScreen(requestId: requestId));
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
