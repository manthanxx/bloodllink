import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../services/delivery_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_button.dart';
import '../../models/delivery_model.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  
  // Mock current partner location
  final LatLng _partnerLocation = const LatLng(12.9716, 77.5946); // Bangalore Center

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {
              _mapController.move(_partnerLocation, 14.0);
            },
          ),
        ],
      ),
      body: Consumer<DeliveryService>(
        builder: (context, deliveryService, child) {
          final activeDelivery = deliveryService.activeDelivery;
          
          if (activeDelivery == null) {
            return _buildEmptyMap();
          }

          final pickup = LatLng(
            activeDelivery.pickupLocation.latitude,
            activeDelivery.pickupLocation.longitude,
          );
          final destination = LatLng(
            activeDelivery.destinationLocation.latitude,
            activeDelivery.destinationLocation.longitude,
          );

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _partnerLocation,
                  initialZoom: 13.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.bloodlink.partner',
                  ),
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [_partnerLocation, pickup, destination],
                        color: AppColors.primary,
                        strokeWidth: 4.0,
                      ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      // Partner Marker
                      Marker(
                        point: _partnerLocation,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.navigation,
                          color: Colors.blue,
                          size: 30,
                        ),
                      ),
                      // Pickup Marker
                      Marker(
                        point: pickup,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_on,
                          color: AppColors.primary,
                          size: 40,
                        ),
                      ),
                      // Destination Marker
                      Marker(
                        point: destination,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.flag,
                          color: AppColors.success,
                          size: 40,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              _buildBottomControls(activeDelivery),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _partnerLocation,
        initialZoom: 13.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.bloodlink.partner',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: _partnerLocation,
              width: 40,
              height: 40,
              child: const Icon(
                Icons.navigation,
                color: Colors.blue,
                size: 30,
              ),
            ),
          ],
        ),
        const Center(
          child: Card(
            margin: EdgeInsets.all(16),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No active delivery to track'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomControls(DeliveryModel delivery) {
    final bool toPickup = delivery.status.index < DeliveryStatus.collected.index;

    return Positioned(
      bottom: 20,
      left: 16,
      right: 16,
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Icon(
                      toPickup ? Icons.bloodtype : Icons.local_hospital,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          toPickup ? 'Pickup: ${delivery.pickupLocation.name}' : 'Destination: ${delivery.destinationLocation.name}',
                          style: AppTextStyles.bodyText1.copyWith(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          toPickup ? delivery.pickupLocation.address : delivery.destinationLocation.address,
                          style: AppTextStyles.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppButton(
                text: toPickup ? 'Navigate to Pickup' : 'Navigate to Destination',
                icon: Icons.directions,
                onPressed: () {
                  // Simulate navigation
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Opening Google Maps...')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
