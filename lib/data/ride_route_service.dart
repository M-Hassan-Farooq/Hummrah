import '../models/ride_route.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'supabase_service.dart';

class RideRouteService {
  static Future<RideRoute> calculate(
    String from,
    String to, {
    LatLng? fromPoint,
    LatLng? toPoint,
  }) async {
    final response = await SupabaseService.client.functions.invoke(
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
    if (response.status < 200 || response.status >= 300 ||
        response.data is! Map<String, dynamic>) {
      throw StateError('Could not calculate this route. Check the locations and try again.');
    }
    return RideRoute.fromJson(response.data as Map<String, dynamic>);
  }
}
