import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/ride_route.dart';
import '../theme/app_theme.dart';

class RideRouteMap extends StatefulWidget {
  const RideRouteMap({super.key, required this.route, this.height = 210});
  final RideRoute route;
  final double height;

  @override
  State<RideRouteMap> createState() => _RideRouteMapState();
}

class _RideRouteMapState extends State<RideRouteMap> {
  GoogleMapController? _controller;
  late final List<LatLng> _points = RideRoute.decode(widget.route.encodedPolyline);

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _fitRoute() async {
    if (_points.isEmpty || _controller == null) return;
    var minLat = _points.first.latitude;
    var maxLat = minLat;
    var minLng = _points.first.longitude;
    var maxLng = minLng;
    for (final point in _points.skip(1)) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }
    await _controller!.animateCamera(CameraUpdate.newLatLngBounds(
      LatLngBounds(
        southwest: LatLng(minLat, minLng),
        northeast: LatLng(maxLat, maxLng),
      ),
      42,
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (_points.length < 2) {
      return SizedBox(height: widget.height, child: const Center(child: Text('Route unavailable')));
    }
    return SizedBox(
      height: widget.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        child: GoogleMap(
          initialCameraPosition: CameraPosition(target: _points.first, zoom: 9),
          onMapCreated: (controller) {
            _controller = controller;
            WidgetsBinding.instance.addPostFrameCallback((_) => _fitRoute());
          },
          polylines: {
            Polyline(
              polylineId: const PolylineId('ride_route'),
              points: _points,
              color: const Color(0xFF1976D2),
              width: 5,
            ),
          },
          markers: {
            Marker(markerId: const MarkerId('start'), position: _points.first),
            Marker(markerId: const MarkerId('end'), position: _points.last),
          },
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          myLocationButtonEnabled: false,
        ),
      ),
    );
  }
}
