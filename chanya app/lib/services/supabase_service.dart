import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/alert_model.dart';
import '../models/device_location.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // Real-time stream for device events
  Stream<List<Alert>> streamDeviceEvents() {
    return _client
        .from('device_events')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        // Filter out rows without audio so UI never shows non-audio events.
        .map((events) => events
            .where((e) {
              final v = e['audio_path'];
              if (v == null) return false;
              final s = v.toString().trim();
              return s.isNotEmpty;
            })
            .map((e) => _mapDeviceEventToAlert(e))
            .toList());
  }

  // Fetch initial events (if stream is not used, or for history)
  Future<List<Alert>> fetchDeviceEvents() async {
    final response = await _client
        .from('device_events')
        .select()
        .not('audio_path', 'is', null)
        .neq('audio_path', '')
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((e) => _mapDeviceEventToAlert(e as Map<String, dynamic>))
        .toList();
  }

  /// Stream latest GPS location per device.
  ///
  /// IMPORTANT: This intentionally does NOT require `audio_path` so the Map can
  /// show the most recent device location even when the latest event has no audio.
  Stream<List<DeviceLocation>> streamLatestDeviceLocations() {
    return _client
        .from('device_events')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) {
          final Map<String, DeviceLocation> latestByDevice = {};
          for (final r in rows) {
            final gpsValid = r['gps_valid'] == true;
            if (!gpsValid) continue;
            final lat = _asDouble(r['lat']);
            final lon = _asDouble(r['lon']);
            if (lat == null || lon == null) continue;
            final deviceId = (r['device_id'] ?? 'Unknown').toString();
            final ts = DateTime.tryParse((r['created_at'] ?? '').toString());
            if (ts == null) continue;

            final key = deviceId.trim().isEmpty ? 'Unknown' : deviceId.trim();
            final candidate = DeviceLocation(
              deviceId: key,
              latitude: lat,
              longitude: lon,
              timestamp: ts,
            );
            final existing = latestByDevice[key];
            if (existing == null || candidate.timestamp.isAfter(existing.timestamp)) {
              latestByDevice[key] = candidate;
            }
          }
          return latestByDevice.values.toList()
            ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
        });
  }

  /// Updates [device_events.status], [resolved_at], and [resolved_by] (current user when not pending).
  Future<void> updateAlertStatus(String id, AlertStatus status) async {
    final uid = _client.auth.currentUser?.id;
    final payload = <String, dynamic>{
      'status': status.name,
      'resolved_at': status == AlertStatus.pending
          ? null
          : DateTime.now().toUtc().toIso8601String(),
      'resolved_by': status == AlertStatus.pending ? null : uid,
    };
    try {
      await _client.from('device_events').update(payload).eq('id', int.parse(id));
    } catch (e) {
      // ignore: avoid_print
      print('Error updating status: $e');
    }
  }

  /// Same threshold as GModel `inference_service` default (GUNSHOT_THRESHOLD).
  static const double _gunshotProbThreshold = 0.5;

  // Map Supabase table record to the app's Alert model
  Alert _mapDeviceEventToAlert(Map<String, dynamic> event) {
    // Priority: AI gunshot score > PIR > generic high sound
    AlertType type = AlertType.other;
    String description = '';

    final gunshotProb = _asDouble(event['gunshot_probability']);
    final isGunshot =
        gunshotProb != null && gunshotProb >= _gunshotProbThreshold;

    if (isGunshot) {
      type = AlertType.gunshot;
      description +=
          'Possible gunshot (AI ${(gunshotProb * 100).toStringAsFixed(0)}%). ';
    } else if (event['pir'] == true) {
      type = AlertType.humanPresence;
      description += 'Motion detected (PIR). ';
    } else if (event['sound_high'] == true) {
      type = AlertType.animalSound;
      description += 'High sound detected. ';
    }
    if (isGunshot && event['pir'] == true) {
      description += 'Motion detected (PIR). ';
    }

    // Default values if no sensor triggered it (shouldn't happen ideally)
    if (type == AlertType.other && description.isEmpty) {
      description = 'Unknown triggered event. ';
    }

    // Parse status from string
    AlertStatus parsedStatus = AlertStatus.pending;
    if (event['status'] != null) {
      final statusStr = event['status'].toString();
      try {
        parsedStatus = AlertStatus.values.firstWhere((e) => e.name == statusStr);
      } catch (_) {
        parsedStatus = AlertStatus.pending;
      }
    }

    final lat = _asDouble(event['lat']);
    final lon = _asDouble(event['lon']);
    final deviceId = (event['device_id'] ?? 'Unknown').toString();
    final location = (event['gps_valid'] == true && lat != null && lon != null)
        ? 'Device: $deviceId (Lat: $lat, Lon: $lon)'
        : 'Device: $deviceId (No GPS)';

    return Alert(
      id: event['id'].toString(),
      deviceId: deviceId,
      type: type,
      status: parsedStatus,
      timestamp: DateTime.parse(event['created_at']),
      location: location,
      latitude: lat,
      longitude: lon,
      audioUrl: event['audio_path'] as String?,
      description: description.trim(),
    );
  }

  static double? _asDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
