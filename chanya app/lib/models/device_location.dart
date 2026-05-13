class DeviceLocation {
  final String deviceId;
  final double latitude;
  final double longitude;
  final DateTime timestamp;

  const DeviceLocation({
    required this.deviceId,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
  });
}

