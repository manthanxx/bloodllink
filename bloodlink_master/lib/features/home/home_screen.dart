import 'package:bloodlink/core/theme/app_colors.dart';
import 'package:bloodlink/core/theme/app_sizes.dart';
import 'package:bloodlink/core/theme/app_text_styles.dart';
import 'package:bloodlink/models/user_model.dart';
import 'package:bloodlink/repositories/auth_repository.dart';
import 'package:bloodlink/repositories/user_repository.dart';
import 'package:bloodlink/routes/app_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authRepo = context.read<AuthRepository>();
    final userRepo = context.watch<UserRepository>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder<UserModel?>(
        stream: userRepo.watchUser(authRepo.currentUser!.uid),
        builder: (context, snapshot) {
          final user = snapshot.data;
          final displayName = user?.name ?? 'Donor';

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Custom Header / AppBar - Restoration of Visual Identity
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                stretch: true,
                backgroundColor: AppColors.primary,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: Stack(
                    children: [
                      Positioned(
                        top: -40,
                        right: -40,
                        child: Icon(
                          Icons.favorite,
                          color: Colors.white.withValues(alpha: 0.1),
                          size: 220,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 24, top: 80, right: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Welcome back,',
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: Colors.white.withValues(alpha: 0.8),
                                      ),
                                    ),
                                    Text(
                                      displayName,
                                      style: AppTextStyles.headlineLarge.copyWith(color: Colors.white),
                                    ),
                                  ],
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                                    onPressed: () => Navigator.pushNamed(context, AppRouter.notifications),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            if (user?.bloodGroup != null)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Blood Group: ${user!.bloodGroup}',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                leadingWidth: 0,
                leading: const SizedBox(),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.l),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Emergency CTA Card - High Visibility
                      _buildEmergencyCard(context),
                      
                      const SizedBox(height: AppSizes.xl),
                      Text('Quick Actions', style: AppTextStyles.headlineMedium),
                      const SizedBox(height: AppSizes.m),
                      
                      // Action Grid
                      GridView.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.3,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _buildActionCard(
                            context,
                            'Search Donors',
                            Icons.search_rounded,
                            Colors.blue,
                            () => Navigator.pushNamed(context, AppRouter.bloodFinder),
                          ),
                          _buildActionCard(
                            context,
                            'Active Requests',
                            Icons.history_rounded,
                            Colors.orange,
                            () => Navigator.pushNamed(context, AppRouter.myRequests),
                          ),
                          _buildActionCard(
                            context,
                            'Blood Banks',
                            Icons.business_rounded,
                            Colors.green,
                            () => Navigator.pushNamed(context, AppRouter.bloodBanks),
                          ),
                          _buildActionCard(
                            context,
                            'My Profile',
                            Icons.person_rounded,
                            Colors.purple,
                            () => Navigator.pushNamed(context, AppRouter.profile),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSizes.xl),
                      Text('Need Help?', style: AppTextStyles.headlineMedium),
                      const SizedBox(height: AppSizes.m),
                      _buildActionCard(
                        context,
                        'Frequently Asked Questions',
                        Icons.help_outline_rounded,
                        AppColors.primary,
                        () => Navigator.pushNamed(context, AppRouter.faq),
                        isFullWidth: true,
                      ),
                      
                      const SizedBox(height: AppSizes.xxl),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bloodtype_outlined),
            activeIcon: Icon(Icons.bloodtype_rounded),
            label: 'Requests',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 1) Navigator.pushNamed(context, AppRouter.myRequests);
          if (index == 2) Navigator.pushNamed(context, AppRouter.profile);
        },
      ),
    );
  }

  Widget _buildEmergencyCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need Blood Urgently?',
                  style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'Connect with nearby donors and hospitals instantly.',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, AppRouter.requestBlood),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(120, 40),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('REQUEST BLOOD', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Icon(Icons.emergency_share_outlined, color: Colors.white54, size: 64),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap, {
    bool isFullWidth = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isFullWidth ? double.infinity : null,
        padding: isFullWidth ? const EdgeInsets.all(20) : null,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(title, style: AppTextStyles.titleMedium),
          ],
        ),
      ),
    );
  }
}
