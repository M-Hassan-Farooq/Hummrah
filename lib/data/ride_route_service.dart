import '../models/ride_route.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class RideRouteService {
  static Future<String> labelForPoint(LatLng point) async {
    try {
      final response = await SupabaseService.client.functions.invoke(
        'google-route',
        body: {
          'action': 'reverse-geocode',
          'point': {
            'latitude': point.latitude,
            'longitude': point.longitude,
          },
        },
      );
      final data = response.data;
      if (response.status < 200 || response.status >= 300 ||
          data is! Map<String, dynamic> || data['label'] is! String) {
        throw StateError('Could not find a readable address for this map pin.');
      }
      return data['label'] as String;
    } on FunctionException catch (error) {
      final details = error.details;
      final message = details is Map && details['error'] is String
          ? details['error'] as String
          : 'Location lookup failed (HTTP ${error.status}).';
      throw Exception(message);
    }
  }

  static Future<RideRoute> calculate(
    String from,
    String to, {
    LatLng? fromPoint,
    LatLng? toPoint,
  }) async {
    late final FunctionResponse response;
    try {
      response = await SupabaseService.client.functions.invoke(
        'google-route',
        body: {
          'from': from.trim(),
          'to': to.trim(),
          if (fromPoint != null)
            'origin': {
              'latitude': fromPoint.latitude,
              'longitude': fromPoint.longitude,
            },
          if (toPoint != null)
            'destination': {
              'latitude': toPoint.latitude,
              'longitude': toPoint.longitude,
            },
        },
      );
    } on FunctionException catch (error) {
      final details = error.details;
      final message = details is Map && details['error'] is String
          ? details['error'] as String
          : 'Route service failed (HTTP ${error.status}).';
      throw Exception(message);
    }
    if (response.status < 200 || response.status >= 300 ||
        response.data is! Map<String, dynamic>) {
      throw StateError('Could not calculate this route. Check the locations and try again.');
    }
    return RideRoute.fromJson(response.data as Map<String, dynamic>);
  }
}
