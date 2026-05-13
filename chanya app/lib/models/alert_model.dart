import 'package:flutter/material.dart';

enum AlertType {
  gunshot,
  vehicleMovement,
  humanPresence,
  animalSound,
  other,
}

enum AlertStatus {
  pending,
  confirmed,
  falseAlarm,
}

class Evidence {
  final String id;
  final String type; // 'image', 'document', 'video'
  final String filePath;
  final String fileName;
  final DateTime uploadedAt;
  final String? description;

  Evidence({
    required this.id,
    required this.type,
    required this.filePath,
    required this.fileName,
    required this.uploadedAt,
    this.description,
  });
}

class Alert {
  final String id;
  final String deviceId;
  final AlertType type;
  AlertStatus status; // Made mutable
  final DateTime timestamp;
  final String location;
  final double? latitude;
  final double? longitude;
  final String? audioUrl;
  final String? description;
  final List<Evidence> evidence; // Added evidence list

  Alert({
    required this.id,
    required this.deviceId,
    required this.type,
    required this.status,
    required this.timestamp,
    required this.location,
    this.latitude,
    this.longitude,
    this.audioUrl,
    this.description,
    List<Evidence>? evidence,
  }) : evidence = evidence ?? [];

  // Copy with method for updating status
  Alert copyWith({
    AlertStatus? status,
    List<Evidence>? evidence,
    String? audioUrl,
    String? description,
  }) {
    return Alert(
      id: id,
      deviceId: deviceId,
      type: type,
      status: status ?? this.status,
      timestamp: timestamp,
      location: location,
      latitude: latitude,
      longitude: longitude,
      audioUrl: audioUrl ?? this.audioUrl,
      description: description ?? this.description,
      evidence: evidence ?? this.evidence,
    );
  }

  String get typeLabel {
    switch (type) {
      case AlertType.gunshot:
        return 'Gunshot Sound Detected';
      case AlertType.vehicleMovement:
        return 'Vehicle Movement Detected';
      case AlertType.humanPresence:
        return 'Human Presence Detected';
      case AlertType.animalSound:
        return 'Animal Sound Detected';
      case AlertType.other:
        return 'Other Detection';
    }
  }

  String get statusLabel {
    switch (status) {
      case AlertStatus.pending:
        return 'Pending';
      case AlertStatus.confirmed:
        return 'Confirmed';
      case AlertStatus.falseAlarm:
        return 'False Alarm';
    }
  }

  IconData get typeIcon {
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
}

