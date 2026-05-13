import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as lat_lng;
import '../theme/app_theme.dart';
import '../models/alert_model.dart';
import '../models/device_location.dart';
import 'alert_details_screen.dart';

class MapScreen extends StatefulWidget {
  final List<Alert> alerts;
  final List<DeviceLocation> deviceLocations;
  final String? focusAlertId;
  final bool simulateNavigation;

  const MapScreen({
    super.key,
    required this.alerts,
    this.deviceLocations = const [],
    this.focusAlertId,
    this.simulateNavigation = false,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  Set<AlertType> _enabledFilters = {
    AlertType.gunshot,
    AlertType.vehicleMovement,
    AlertType.humanPresence,
    AlertType.animalSound,
    AlertType.other,
  };

  List<Alert> get _filteredAlerts {
    return widget.alerts.where((alert) => _enabledFilters.contains(alert.type)).toList();
  }

  List<DeviceLocation> get _latestDeviceLocations {
    final list = List<DeviceLocation>.from(widget.deviceLocations);
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  lat_lng.LatLng _getInitialCenter() {
    final locs = _latestDeviceLocations;
    if (locs.isEmpty) {
      return const lat_lng.LatLng(0, 0);
    }
    final avgLat = locs.map((a) => a.latitude).reduce((a, b) => a + b) / locs.length;
    final avgLng = locs.map((a) => a.longitude).reduce((a, b) => a + b) / locs.length;
    return lat_lng.LatLng(avgLat, avgLng);
  }

  @override
  void initState() {
    super.initState();

    if (widget.simulateNavigation && widget.focusAlertId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final alert = widget.alerts.firstWhere(
          (a) => a.id == widget.focusAlertId && a.latitude != null && a.longitude != null,
          orElse: () => widget.alerts.first,
        );
        if (alert.latitude == null || alert.longitude == null) return;

        final target = lat_lng.LatLng(alert.latitude!, alert.longitude!);
        _mapController.move(target, 14);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Navigating to alert detection point...'),
            backgroundColor: AppTheme.primaryColor,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );

        Future.delayed(const Duration(seconds: 5), () {
          if (!mounted) return;
          Navigator.pop(context, true);
        });
      });
    }
  }

  Future<void> _centerOnCurrentLocation() async {
    // Note: This is a placeholder implementation for the current map placeholder.
    // When integrating a real map widget (e.g., google_maps_flutter), use:
    // 1. Add geolocator package to pubspec.yaml
    // 2. Request location permissions
    // 3. Get current position: Position position = await Geolocator.getCurrentPosition()
    // 4. Center map: mapController.animateCamera(CameraUpdate.newLatLng(...))
    
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.my_location, color: Colors.white, size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Centering on current location...',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Color _getMarkerColor(AlertType type) {
    switch (type) {
      case AlertType.gunshot:
        return AppTheme.warningColor;
      case AlertType.vehicleMovement:
        return AppTheme.accentColor;
      case AlertType.humanPresence:
        return AppTheme.primaryColor;
      case AlertType.animalSound:
        return AppTheme.successColor;
      default:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _centerOnCurrentLocation,
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterOptions,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Leaflet Map (flutter_map)
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _getInitialCenter(),
              initialZoom: 11,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.wild_guard',
              ),
              MarkerLayer(
                markers: _latestDeviceLocations
                    .map(
                      (loc) => Marker(
                        point: lat_lng.LatLng(loc.latitude, loc.longitude),
                        width: 40,
                        height: 40,
                        child: GestureDetector(
                          onTap: () {
                            // Best-effort: open the most recent alert we have for that device.
                            final byDevice = _filteredAlerts.where((a) => a.deviceId == loc.deviceId).toList()
                              ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
                            if (byDevice.isNotEmpty) {
                              _showAlertInfo(context, byDevice.first);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Device ${loc.deviceId} @ ${loc.latitude}, ${loc.longitude}'),
                                  backgroundColor: AppTheme.primaryColor,
                                  behavior: SnackBarBehavior.floating,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.location_on,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          // Map Controls
          Positioned(
            bottom: 100,
            right: 16,
            child: Column(
              children: [
                FloatingActionButton(
                  mini: true,
                  heroTag: 'compass',
                  onPressed: () {
                    _mapController.rotate(0);
                  },
                  child: const Icon(Icons.explore),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  mini: true,
                  heroTag: 'zoom_in',
                  onPressed: () {},
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  mini: true,
                  heroTag: 'zoom_out',
                  onPressed: () {},
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),
          // Legend
          Positioned(
            top: 80,
            left: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Legend',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    _buildLegendItem('Gunshot', AppTheme.warningColor),
                    _buildLegendItem('Vehicle', AppTheme.accentColor),
                    _buildLegendItem('Human', AppTheme.primaryColor),
                    _buildLegendItem('Animal', AppTheme.successColor),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Alerts',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Show alert types:',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            ...AlertType.values.map((type) {
              final isEnabled = _enabledFilters.contains(type);
              return CheckboxListTile(
                title: Row(
                  children: [
                    Icon(
                      _getAlertTypeIcon(type),
                      color: _getMarkerColor(type),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(_getAlertTypeLabel(type)),
                  ],
                ),
                value: isEnabled,
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      _enabledFilters.add(type);
                    } else {
                      _enabledFilters.remove(type);
                    }
                  });
                },
              );
            }),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _enabledFilters = Set.from(AlertType.values);
                      });
                    },
                    child: const Text('Select All'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _enabledFilters.clear();
                      });
                    },
                    child: const Text('Clear All'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _getAlertTypeLabel(AlertType type) {
    switch (type) {
      case AlertType.gunshot:
        return 'Gunshot';
      case AlertType.vehicleMovement:
        return 'Vehicle Movement';
      case AlertType.humanPresence:
        return 'Human Presence';
      case AlertType.animalSound:
        return 'Animal Sound';
      case AlertType.other:
        return 'Other';
    }
  }

  IconData _getAlertTypeIcon(AlertType type) {
    switch (type) {
      case AlertType.gunshot:
        return Icons.gps_fixed;
      case AlertType.vehicleMovement:
        return Icons.directions_car;
      case AlertType.humanPresence:
        return Icons.person;
      case AlertType.animalSound:
        return Icons.pets;
      case AlertType.other:
        return Icons.warning;
    }
  }

  void _showAlertInfo(BuildContext context, Alert alert) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _getMarkerColor(alert.type).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    alert.typeIcon,
                    color: _getMarkerColor(alert.type),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        alert.typeLabel,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        alert.location,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AlertDetailsScreen(alert: alert),
                  ),
                );
              },
              child: const Text('View Details'),
            ),
          ],
        ),
      ),
    );
  }
}

