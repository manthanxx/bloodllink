class AppConfig {
  static const String appName = 'Blood Link';
  static const String teamName = 'Hibe Code';
  
  // API Keys - Prefer --dart-define=GEOAPIFY_API_KEY=...
  static const String geoapifyApiKey = String.fromEnvironment(
    'GEOAPIFY_API_KEY',
    defaultValue: 'ed62cdcc52a5429e87230af5bd97b275',
  );
  
  // Geoapify Base URLs
  static const String geoapifyBaseUrl = 'https://api.geoapify.com/v1';
  static const String geoapifyPlacesUrl = 'https://api.geoapify.com/v2/places';
  
  // Default Location (e.g., Delhi, India)
  static const double defaultLat = 28.6139;
  static const double defaultLng = 77.2090;
}
