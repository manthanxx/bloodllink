class GeoapifyConfig {
  static const String apiKey = '693daa6c728e46cb802f964fdf6cc8b5';

  // Map Tiles
  static const String mapTileUrl =
      'https://maps.geoapify.com/v1/tile/carto/{z}/{x}/{y}.png?apiKey=693daa6c728e46cb802f964fdf6cc8b5';

  // APIs
  static const String geocodingUrl =
      'https://api.geoapify.com/v1/geocode/search';

  static const String reverseGeocodingUrl =
      'https://api.geoapify.com/v1/geocode/reverse';

  static const String autocompleteUrl =
      'https://api.geoapify.com/v1/geocode/autocomplete';

  static const String routingUrl =
      'https://api.geoapify.com/v1/routing';
}
