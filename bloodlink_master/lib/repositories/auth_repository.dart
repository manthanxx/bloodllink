import 'package:bloodlink/core/constants/app_constants.dart';
import 'package:bloodlink/models/user_model.dart';
import 'package:bloodlink/repositories/user_repository.dart';
import 'package:bloodlink/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  final AuthService _authService;
  final UserRepository _userRepository;

  AuthRepository(this._authService, this._userRepository);

  Stream<User?> get authStateChanges => _authService.authStateChanges;
  User? get currentUser => _authService.currentUser;

  Future<UserCredential> login(String email, String password) async {
    try {
      final userCredential = await _authService.login(email, password);
      if (userCredential.user != null) {
        final fcmToken = await _authService.getFcmToken();
        final user = await _userRepository.getUser(userCredential.user!.uid);
        if (user != null) {
          await _userRepository.updateUser(user.copyWith(
            lastLoginAt: DateTime.now(),
            fcmToken: fcmToken,
          ));
        }
      }
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw AppConstants.unknownError;
    }
  }

  Future<UserCredential> register(String email, String password, String name) async {
    try {
      final userCredential = await _authService.register(email, password);
      if (userCredential.user != null) {
        final fcmToken = await _authService.getFcmToken();
        final userModel = UserModel(
          uid: userCredential.user!.uid,
          name: name,
          email: email,
          role: 'user', // Default role for app signups
          isActive: true,
          isVerified: false,
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
          fcmToken: fcmToken,
        );
        await _userRepository.createUser(userModel);
      }
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw AppConstants.unknownError;
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      final userCredential = await _authService.signInWithGoogle();
      if (userCredential != null && userCredential.user != null) {
        final user = userCredential.user!;
        final fcmToken = await _authService.getFcmToken();
        
        // Check if user document exists in Firestore
        final existingUser = await _userRepository.getUser(user.uid);
        
        if (existingUser == null) {
          // Create new user document
          final userModel = UserModel(
            uid: user.uid,
            name: user.displayName ?? 'New Donor',
            email: user.email ?? '',
            profileImage: user.photoURL,
            provider: 'google',
            role: 'user',
            isActive: true,
            isVerified: false,
            createdAt: DateTime.now(),
            lastLoginAt: DateTime.now(),
            fcmToken: fcmToken,
          );
          await _userRepository.createUser(userModel);
        } else {
          // Update login info
          await _userRepository.updateUser(existingUser.copyWith(
            lastLoginAt: DateTime.now(),
            fcmToken: fcmToken,
            profileImage: user.photoURL ?? existingUser.profileImage,
          ));
        }
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw AppConstants.unknownError;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
  }

  Future<void> resetPassword(String email) async {
    try {
      await _authService.resetPassword(email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw AppConstants.unknownError;
    }
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return AppConstants.emailAlreadyInUse;
      case 'invalid-email':
        return AppConstants.invalidEmail;
      case 'weak-password':
        return AppConstants.weakPassword;
      case 'user-not-found':
      case 'wrong-password':
        return AppConstants.wrongPassword;
      case 'network-request-failed':
        return AppConstants.networkError;
      default:
        return e.message ?? AppConstants.unknownError;
    }
  }
}
