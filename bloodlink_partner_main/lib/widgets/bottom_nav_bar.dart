import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bloodlink_partner_1/core/theme/app_colors.dart';
import 'package:provider/provider.dart';
import '../services/partner_service.dart';

class BottomNavBar extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const BottomNavBar({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    final partnerService = Provider.of<PartnerService>(context);
    final isHospital = partnerService.isHospitalPartner;

    int displayIndex = navigationShell.currentIndex;
    if (!isHospital && displayIndex >= 3) {
      displayIndex -= 1;
    }

    return BottomNavigationBar(
      currentIndex: displayIndex,
      onTap: (index) => _onTap(context, index),
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      items: [
        const BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(isHospital ? Icons.assignment_outlined : Icons.local_shipping_outlined),
          activeIcon: Icon(isHospital ? Icons.assignment : Icons.local_shipping),
          label: isHospital ? 'Requests' : 'Deliveries',
        ),
        if (isHospital)
          const BottomNavigationBarItem(
            icon: Icon(Icons.track_changes_outlined),
            activeIcon: Icon(Icons.track_changes),
            label: 'Tracking',
          ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.notifications_outlined),
          activeIcon: const Icon(Icons.notifications),
          label: 'Notifications',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }

  void _onTap(BuildContext context, int index) {
    final partnerService = Provider.of<PartnerService>(context, listen: false);
    final isHospital = partnerService.isHospitalPartner;

    int branchIndex = index;
    if (!isHospital) {
      if (index >= 2) {
        branchIndex = index + 1; // Skip tracking branch for delivery partners
      }
    }

    navigationShell.goBranch(
      branchIndex,
      initialLocation: branchIndex == navigationShell.currentIndex,
    );
  }
}
