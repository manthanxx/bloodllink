import 'package:bloodlink/core/theme/app_colors.dart';
import 'package:bloodlink/core/theme/app_text_styles.dart';
import 'package:bloodlink/repositories/user_repository.dart';
import 'package:bloodlink/routes/app_router.dart';
import 'package:bloodlink/widgets/common/blood_link_logo.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  void _navigateToNext() async {
    // Startup delay for branding
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final userRepo = context.read<UserRepository>();
        // Timeout for Firestore read to prevent infinite loading
        final userDoc = await userRepo.getUser(user.uid).timeout(
          const Duration(seconds: 5),
          onTimeout: () => null,
        );
        
        if (!mounted) return;
        
        if (userDoc == null || !userDoc.isProfileComplete) {
          Navigator.pushReplacementNamed(context, AppRouter.completeProfile);
        } else {
          Navigator.pushReplacementNamed(context, AppRouter.home);
        }
      } catch (e) {
        debugPrint('Error loading user profile at splash: $e');
        Navigator.pushReplacementNamed(context, AppRouter.login);
      }
    } else {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRouter.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          Positioned(
            top: -50,
            right: -50,
            child: Icon(
              Icons.favorite,
              color: Colors.white.withValues(alpha: 0.1),
              size: 250,
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const BloodLinkLogo(
                  size: 100,
                  showText: false,
                ),
                const SizedBox(height: 24),
                Text(
                  'BLOOD LINK',
                  style: AppTextStyles.displayLarge.copyWith(
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Connecting Blood. Saving Lives.',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 48),
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'Powered by Hibe Code',
                style: AppTextStyles.labelSmall.copyWith(
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
