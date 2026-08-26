import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/welcome/welcome_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../models/partner_model.dart';
import '../screens/profile/profile_completion_screen.dart';
import '../screens/verification/verification_status_screen.dart';
import '../screens/home/home_dashboard_screen.dart';
import '../screens/deliveries/delivery_requests_screen.dart';
import '../screens/deliveries/delivery_details_screen.dart';
import '../screens/deliveries/delivery_history_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/support/help_support_screen.dart';
import '../screens/pickup/arrived_at_pickup_screen.dart';
import '../screens/pickup/blood_collection_screen.dart';
import '../screens/delivery/delivery_screen.dart';
import '../screens/delivery/delivery_completion_screen.dart';
import '../screens/hospitals/partner_hospitals_screen.dart';
import '../screens/hospitals/partner_facility_details_screen.dart';
import '../screens/hospital/hospital_dashboard_screen.dart';
import '../screens/hospital/create_request_screen.dart';
import '../screens/hospital/request_tracking_screen.dart';
import '../screens/hospital/requests_list_screen.dart';
import '../screens/hospital/hospital_request_details_screen.dart';
import '../widgets/bottom_nav_bar.dart';
import '../services/partner_service.dart';
import 'package:provider/provider.dart';

class AppRouter {
  final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) {
          final roleStr = state.uri.queryParameters['role'] ?? 'delivery_partner';
          final role = roleStr == 'hospital_partner'
              ? PartnerRole.hospitalPartner
              : PartnerRole.deliveryPartner;
          return SignupScreen(role: role);
        },
      ),
      GoRoute(
        path: '/profile-completion',
        builder: (context, state) => const ProfileCompletionScreen(),
      ),
      GoRoute(
        path: '/verification',
        builder: (context, state) => const VerificationStatusScreen(),
      ),

      // Main Application Shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: BottomNavBar(navigationShell: navigationShell),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => Consumer<PartnerService>(
                  builder: (context, partnerService, _) {
                    if (partnerService.isHospitalPartner) {
                      return const HospitalDashboardScreen();
                    }
                    return const HomeDashboardScreen();
                  },
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/requests',
                builder: (context, state) {
                  final priority = state.uri.queryParameters['priority'];
                  return Consumer<PartnerService>(
                    builder: (context, partnerService, _) {
                      if (partnerService.isHospitalPartner) {
                        return RequestsListScreen(initialPriority: priority);
                      }
                      return const DeliveryRequestsScreen();
                    },
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tracking',
                builder: (context, state) => const RequestTrackingScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/notifications',
                builder: (context, state) => const NotificationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        path: '/hospital/create-request',
        builder: (context, state) => const CreateRequestScreen(),
      ),

      GoRoute(
        path: '/hospital/request-details/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return HospitalRequestDetailsScreen(requestId: id);
        },
      ),

      GoRoute(
        path: '/delivery-details/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return DeliveryDetailsScreen(id: id);
        },
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const DeliveryHistoryScreen(),
      ),
      GoRoute(
        path: '/map',
        builder: (context, state) => const MapScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/support',
        builder: (context, state) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: '/pickup/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ArrivedAtPickupScreen(id: id);
        },
      ),
      GoRoute(
        path: '/collection/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return BloodCollectionScreen(id: id);
        },
      ),
      GoRoute(
        path: '/delivery-active/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return DeliveryScreen(id: id);
        },
      ),
      GoRoute(
        path: '/completion/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return DeliveryCompletionScreen(id: id);
        },
      ),
      GoRoute(
        path: '/partner-hospitals',
        builder: (context, state) => const PartnerHospitalsScreen(),
      ),
      GoRoute(
        path: '/partner-facility/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return PartnerFacilityDetailsScreen(id: id);
        },
      ),
    ],
  );
}
