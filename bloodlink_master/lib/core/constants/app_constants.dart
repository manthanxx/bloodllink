class AppConstants {
  // Firestore Collection Names
  static const String usersCollection = 'users';
  static const String bloodRequestsCollection = 'blood_requests';
  static const String bloodBanksCollection = 'blood_banks';
  static const String hospitalsCollection = 'hospitals';

  // Auth Error Messages
  static const String emailAlreadyInUse = 'This email is already registered.';
  static const String invalidEmail = 'Please enter a valid email address.';
  static const String weakPassword = 'The password provided is too weak.';
  static const String wrongPassword = 'Incorrect email or password.';
  static const String userNotFound = 'No user found for that email.';
  static const String networkError = 'Please check your internet connection.';
  static const String unknownError = 'Something went wrong. Please try again.';
}
