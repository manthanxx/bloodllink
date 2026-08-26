import 'dart:convert';
import 'package:bloodlink/config/maps/geoapify_config.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class GeoapifyService {
  final String _apiKey = GeoapifyConfig.apiKey;

  String get tileUrl => GeoapifyConfig.mapTileUrl;

  Future<List<Map<String, dynamic>>> searchAddress(String text) async {
    if (text.isEmpty) return [];
    
    final url = '${GeoapifyConfig.geocodingUrl}?text=${Uri.encodeComponent(text)}&apiKey=$_apiKey';
    
    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['features'] ?? []);
      }
    } catch (e) {
      debugPrint('Geocoding error: $e');
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> autocomplete(String text) async {
    if (text.isEmpty) return [];
    
    final url = '${GeoapifyConfig.autocompleteUrl}?text=${Uri.encodeComponent(text)}&apiKey=$_apiKey';
    
    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['features'] ?? []);
      }
    } catch (e) {
      debugPrint('Autocomplete error: $e');
    }
    return [];
  }

  Future<String?> getAddressFromLatLng(double lat, double lng) async {
    final url = '${GeoapifyConfig.reverseGeocodingUrl}?lat=$lat&lon=$lng&apiKey=$_apiKey';
    
    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['features'] != null && data['features'].isNotEmpty) {
          return data['features'][0]['properties']['formatted'];
        }
      }
    } catch (e) {
      debugPrint('Reverse geocoding error: $e');
    }
    return null;
  }

  Future<Map<String, dynamic>?> getRoute(double startLat, double startLng, double endLat, double endLng) async {
    final waypoints = '$startLat,$startLng|$endLat,$endLng';
    final url = '${GeoapifyConfig.routingUrl}?waypoints=$waypoints&mode=drive&apiKey=$_apiKey';
    
    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      debugPrint('Routing error: $e');
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> getNearbyPlaces(double lat, double lng, String category) async {
    // Note: Geoapify Places API might require a different base URL or endpoint.
    // Using the common pattern for Geoapify Places API.
    final url = 'https://api.geoapify.com/v2/places?categories=$category&filter=circle:$lng,$lat,5000&limit=20&apiKey=$_apiKey';
    
    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['features'] ?? []);
      }
    } catch (e) {
      debugPrint('Places API error: $e');
    }
    return [];
  }
}
