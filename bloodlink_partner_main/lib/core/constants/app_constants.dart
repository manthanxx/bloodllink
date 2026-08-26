class AppConstants {
  static const String appName = "Blood Link Partner";
  static const String appTagline = "Delivering hope when it matters most.";

  // Asset paths
  static const String splashLogo = "lib/assets/images/blood_link_logo.svg"; // Placeholder
  static const String welcomeImage = "lib/assets/images/welcome_image.png"; // Placeholder
  static const String profilePlaceholder = "lib/assets/images/profile_placeholder.png"; // Placeholder

  // Mock Data Delays
  static const Duration mockApiDelay = Duration(seconds: 2);

  // Partner Details
  static const String mockPartnerName = "Rahul Sharma";
  static const String mockPartnerEmail = "rahul.sharma@example.com";
  static const String mockPartnerPhone = "+91 98765 43210";
  static const String mockPartnerCity = "Mumbai";
  static const String mockPartnerAddress = "123, Linking Road, Bandra West";
  static const String mockPartnerVehicleType = "Bike";
  static const String mockPartnerVehicleNumber = "MH02AB1234";

  // Mock Delivery Details
  static const String mockBloodGroup = "O+";
  static const String mockBloodComponent = "Whole Blood";
  static const String mockQuantity = "2 Units";
  static const String mockPriorityUrgent = "URGENT";
  static const String mockPickupLocation = "City Care Blood Bank";
  static const String mockDestinationLocation = "Sunrise Hospital";
  static const String mockDistance = "4.2 km";
  static const String mockEstimatedTime = "12 min";
  static const String mockRequestId = "BLP-001-20260821";

  // Notifications
  static const String newDeliveryNotification = "New emergency delivery assigned.";
  static const String acceptedDeliveryNotification = "Your delivery request has been accepted.";
  static const String collectedBloodNotification = "Blood collection confirmed.";
  static const String completedDeliveryNotification = "Delivery completed successfully.";
  static const String cancelledRequestNotification = "Emergency request cancelled.";

  // Verification Statuses
  static const String verificationPending = "pending";
  static const String verificationVerified = "verified";
  static const String verificationRejected = "rejected";
}
