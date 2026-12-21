import 'package:google_maps_flutter/google_maps_flutter.dart';

class RideRoute {
  const RideRoute({
    required this.encodedPolyline,
    required this.distanceMeters,
    this.fromLabel,
    this.toLabel,
  });

  final String encodedPolyline;
  final int distanceMeters;
  final String? fromLabel;
  final String? toLabel;

  factory RideRoute.fromJson(Map<String, dynamic> json) => RideRoute(
        encodedPolyline: json['encoded_polyline'] as String,
        distanceMeters: (json['distance_meters'] as num).toInt(),
        fromLabel: json['from_label'] as String?,
        toLabel: json['to_label'] as String?,
      );

  static List<LatLng> decode(String encoded) {
    final points = <LatLng>[];
    var index = 0;
    var latitude = 0;
    var longitude = 0;
    while (index < encoded.length) {
      var result = 0;
      var shift = 0;
      int value;
      do {
        value = encoded.codeUnitAt(index++) - 63;
        result |= (value & 0x1f) << shift;
        shift += 5;
      } while (value >= 0x20 && index < encoded.length);
      latitude += (result & 1) != 0 ? ~(result >> 1) : result >> 1;

      result = 0;
      shift = 0;
      do {
        value = encoded.codeUnitAt(index++) - 63;
        result |= (value & 0x1f) << shift;
        shift += 5;
      } while (value >= 0x20 && index < encoded.length);
      longitude += (result & 1) != 0 ? ~(result >> 1) : result >> 1;
      points.add(LatLng(latitude / 1e5, longitude / 1e5));
    }
    return points;
  }
}
