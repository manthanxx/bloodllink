import 'dart:async';
import 'package:bloodlink/core/theme/app_colors.dart';
import 'package:bloodlink/core/theme/app_sizes.dart';
import 'package:bloodlink/core/theme/app_text_styles.dart';
import 'package:bloodlink/models/blood_bank_model.dart';
import 'package:bloodlink/models/hospital_model.dart';
import 'package:bloodlink/repositories/hospital_repository.dart';
import 'package:bloodlink/services/geoapify_service.dart';
import 'package:bloodlink/services/location_service.dart';
import 'package:bloodlink/widgets/buttons/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

class BloodFinderScreen extends StatefulWidget {
  const BloodFinderScreen({super.key});

  @override
  State<BloodFinderScreen> createState() => _BloodFinderScreenState();
}

class _BloodFinderScreenState extends State<BloodFinderScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  StreamSubscription<Position>? _locationSubscription;
  
  LatLng? _userLocation;
  LatLng? _selectedLocation;
  bool _isLoadingLocation = true;
  bool _isFirstLocation = true;
  List<Map<String, dynamic>> _searchResults = [];
  List<Marker> _nearbyMarkers = [];
  List<Polyline> _polylines = [];
  bool _isSearching = false;
  
  String? _routeDistance;
  String? _routeDuration;

  @override
  void initState() {
    super.initState();
    _initLocationTracking();
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initLocationTracking() async {
    final locationService = context.read<LocationService>();
    
    try {
      bool serviceEnabled = await locationService.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _isLoadingLocation = false);
        _showSnackBar('Please enable location services.');
        return;
      }

      LocationPermission permission = await locationService.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await locationService.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _isLoadingLocation = false);
          _showSnackBar('Location permission denied.');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() => _isLoadingLocation = false);
        _showSnackBar('Location permission permanently denied. Open settings to enable.', true);
        return;
      }

      // Initial position
      Position? pos = await locationService.getCurrentLocation();
      if (pos != null) {
        _updateUserLocation(pos);
      }

      // Live stream
      _locationSubscription = locationService.getLocationStream().listen(
        (Position position) {
          _updateUserLocation(position);
        },
        onError: (e) {
          debugPrint('Location stream error: $e');
        },
      );
    } catch (e) {
      debugPrint('Location init error: $e');
      setState(() => _isLoadingLocation = false);
    }
  }

  void _updateUserLocation(Position pos) {
    final latLng = LatLng(pos.latitude, pos.longitude);
    setState(() {
      _userLocation = latLng;
      _isLoadingLocation = false;
    });

    if (_isFirstLocation) {
      _mapController.move(latLng, 14.0);
      _isFirstLocation = false;
      _fetchNearbyFromGeoapify(latLng);
    }
  }

  void _showSnackBar(String message, [bool openSettings = false]) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: openSettings 
          ? SnackBarAction(label: 'Settings', onPressed: () => Geolocator.openAppSettings())
          : null,
      ),
    );
  }

  Future<void> _fetchNearbyFromGeoapify(LatLng location) async {
    final geoapify = context.read<GeoapifyService>();
    
    final hospitals = await geoapify.getNearbyPlaces(
      location.latitude, 
      location.longitude, 
      'healthcare.hospital'
    );
    
    final banks = await geoapify.getNearbyPlaces(
      location.latitude, 
      location.longitude, 
      'healthcare.blood_bank'
    );

    final markers = <Marker>[];
    
    for (var h in hospitals) {
      final props = h['properties'];
      final coords = h['geometry']['coordinates'];
      final latLng = LatLng(coords[1], coords[0]);
      markers.add(Marker(
        point: latLng,
        width: 40,
        height: 40,
        child: IconButton(
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.local_hospital, color: AppColors.primary, size: 30),
          onPressed: () => _showDetails(context, props['name'] ?? 'Hospital', props['address_line2'] ?? '', 'Hospital', latLng),
        ),
      ));
    }

    for (var b in banks) {
      final props = b['properties'];
      final coords = b['geometry']['coordinates'];
      final latLng = LatLng(coords[1], coords[0]);
      markers.add(Marker(
        point: latLng,
        width: 40,
        height: 40,
        child: IconButton(
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.business, color: Colors.green, size: 30),
          onPressed: () => _showDetails(context, props['name'] ?? 'Blood Bank', props['address_line2'] ?? '', 'Blood Bank', latLng),
        ),
      ));
    }

    if (mounted) {
      setState(() {
        _nearbyMarkers = markers;
      });
    }
  }

  Future<void> _searchLocation(String query) async {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (query.isEmpty) {
        setState(() => _searchResults = []);
        return;
      }
      
      setState(() => _isSearching = true);
      final geoapify = context.read<GeoapifyService>();
      final results = await geoapify.autocomplete(query);
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    });
  }

  Future<void> _calculateRoute(LatLng destination) async {
    final start = _userLocation;
    if (start == null) {
      _showSnackBar('Current location unavailable for routing.');
      return;
    }
    
    final geoapify = context.read<GeoapifyService>();
    final routeData = await geoapify.getRoute(
      start.latitude,
      start.longitude,
      destination.latitude,
      destination.longitude,
    );

    if (routeData != null && routeData['features'] != null && routeData['features'].isNotEmpty) {
      final feature = routeData['features'][0];
      final geometry = feature['geometry'];
      final properties = feature['properties'];
      
      if (geometry['type'] == 'LineString') {
        final coords = geometry['coordinates'] as List;
        final points = coords.map((c) => LatLng(c[1], c[0])).toList();
        
        setState(() {
          _polylines = [
            Polyline(
              points: points,
              strokeWidth: 4.0,
              color: AppColors.primary,
            ),
          ];
          
          final distance = properties['distance'] ?? 0;
          final time = properties['time'] ?? 0;
          
          if (distance > 1000) {
            _routeDistance = '${(distance / 1000).toStringAsFixed(1)} km';
          } else {
            _routeDistance = '${distance.toStringAsFixed(0)} m';
          }
          
          if (time > 3600) {
            _routeDuration = '${(time / 3600).toStringAsFixed(0)}h ${(time % 3600 / 60).toStringAsFixed(0)}m';
          } else {
            _routeDuration = '${(time / 60).toStringAsFixed(0)} min';
          }
        });

        final bounds = LatLngBounds.fromPoints([start, destination]);
        _mapController.fitCamera(CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(70)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hospitalRepo = context.watch<HospitalRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Blood Finder'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search for a city or area...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _isSearching 
                    ? const SizedBox(width: 20, height: 20, child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2)))
                    : IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchController.clear(); setState(() { _searchResults = []; _polylines = []; _routeDistance = null; _routeDuration = null; _selectedLocation = null; }); }),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
              ),
              onChanged: _searchLocation,
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          _isLoadingLocation
              ? const Center(child: CircularProgressIndicator())
              : StreamBuilder<List<HospitalModel>>(
                  stream: hospitalRepo.watchHospitals(),
                  builder: (context, hospitalSnapshot) {
                    return StreamBuilder<List<BloodBankModel>>(
                      stream: hospitalRepo.watchBloodBanks(),
                      builder: (context, bankSnapshot) {
                        final hospitals = hospitalSnapshot.data ?? [];
                        final banks = bankSnapshot.data ?? [];

                        return FlutterMap(
                          mapController: _mapController,
                          options: MapOptions(
                            initialCenter: _userLocation ?? const LatLng(23.0225, 72.5714),
                            initialZoom: 13.0,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate: context.read<GeoapifyService>().tileUrl,
                              userAgentPackageName: 'com.hibecode.bloodlink',
                            ),
                            RichAttributionWidget(
                              attributions: [
                                TextSourceAttribution(
                                  'OpenStreetMap contributors',
                                  onTap: () => {},
                                ),
                              ],
                            ),
                            if (_polylines.isNotEmpty)
                              PolylineLayer(polylines: _polylines),
                            MarkerLayer(
                              markers: [
                                if (_userLocation != null)
                                  Marker(
                                    point: _userLocation!,
                                    width: 50,
                                    height: 50,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.blue.withValues(alpha: 0.2),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Center(
                                        child: Icon(Icons.my_location, color: Colors.blue, size: 24),
                                      ),
                                    ),
                                  ),
                                if (_selectedLocation != null)
                                  Marker(
                                    point: _selectedLocation!,
                                    width: 40,
                                    height: 40,
                                    child: const Icon(Icons.location_on, color: Colors.orange, size: 40),
                                  ),
                                ...hospitals.map((h) => Marker(
                                      point: LatLng(h.location.latitude, h.location.longitude),
                                      width: 40,
                                      height: 40,
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(Icons.local_hospital, color: AppColors.primary, size: 30),
                                        onPressed: () => _showDetails(context, h.name, h.address, 'Hospital', LatLng(h.location.latitude, h.location.longitude)),
                                      ),
                                    )),
                                ...banks.map((b) => Marker(
                                      point: LatLng(b.location.latitude, b.location.longitude),
                                      width: 40,
                                      height: 40,
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(Icons.business, color: Colors.green, size: 30),
                                        onPressed: () => _showDetails(
                                          context, 
                                          b.name, 
                                          b.address, 
                                          'Blood Bank', 
                                          LatLng(b.location.latitude, b.location.longitude),
                                          stock: b.stock,
                                        ),
                                      ),
                                    )),
                                ..._nearbyMarkers,
                              ],
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
          
          if (_searchResults.isNotEmpty)
            Positioned(
              top: 0,
              left: 16,
              right: 16,
              child: Container(
                constraints: const BoxConstraints(maxHeight: 300),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)],
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final prop = _searchResults[index]['properties'];
                    final coords = _searchResults[index]['geometry']['coordinates'];
                    return ListTile(
                      title: Text(prop['formatted'] ?? 'Unknown'),
                      onTap: () {
                        final pos = LatLng(coords[1], coords[0]);
                        _mapController.move(pos, 14.0);
                        setState(() {
                           _searchResults = [];
                           _selectedLocation = pos;
                           _polylines = [];
                        });
                        _fetchNearbyFromGeoapify(pos);
                        _searchController.text = prop['formatted'] ?? '';
                        FocusScope.of(context).unfocus();
                      },
                    );
                  },
                ),
              ),
            ),
          
          if (_routeDistance != null)
            Positioned(
              top: 10,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 5)],
                  ),
                  child: Text(
                    '$_routeDistance • $_routeDuration',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),
              ),
            ),

          Positioned(
            bottom: 100,
            right: 16,
            child: FloatingActionButton.extended(
              heroTag: 'refreshNearby',
              onPressed: () {
                final center = _mapController.camera.center;
                setState(() {
                  _polylines = [];
                  _routeDistance = null;
                  _routeDuration = null;
                  _selectedLocation = null;
                });
                _fetchNearbyFromGeoapify(center);
              },
              backgroundColor: Colors.white,
              icon: const Icon(Icons.refresh, color: AppColors.primary),
              label: const Text('Search this area', style: TextStyle(color: AppColors.primary)),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        onPressed: () {
          if (_userLocation != null) {
            _mapController.move(_userLocation!, 15.0);
          } else {
            _initLocationTracking();
          }
        },
        child: const Icon(Icons.my_location, color: AppColors.primary),
      ),
    );
  }

  void _showDetails(BuildContext context, String name, String address, String type, LatLng location, {Map<String, int>? stock}) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSizes.l),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: type == 'Hospital' ? AppColors.primary.withValues(alpha: 0.1) : Colors.green.withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: Icon(type == 'Hospital' ? Icons.local_hospital : Icons.business, color: type == 'Hospital' ? AppColors.primary : Colors.green),
                  ),
                  const SizedBox(width: 12),
                  Text(type, style: AppTextStyles.labelSmall.copyWith(color: Colors.grey, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.directions, color: AppColors.primary),
                    onPressed: () {
                      Navigator.pop(context);
                      _calculateRoute(location);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(name, style: AppTextStyles.headlineMedium),
              const SizedBox(height: 8),
              Text(address, style: AppTextStyles.bodyMedium),
              if (stock != null && stock.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text('Available Stock', style: AppTextStyles.titleMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: stock.entries.map((entry) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${entry.key}: ${entry.value} Units',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  )).toList(),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'Contact',
                      isPrimary: false,
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      text: 'Request Blood',
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/request-blood');
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.l),
            ],
          ),
        ),
      ),
    );
  }
}
