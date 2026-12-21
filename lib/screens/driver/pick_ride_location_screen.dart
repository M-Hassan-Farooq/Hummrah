import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class PickRideLocationScreen extends StatefulWidget {
  const PickRideLocationScreen({super.key, required this.title});
  final String title;

  @override
  State<PickRideLocationScreen> createState() => _PickRideLocationScreenState();
}

class _PickRideLocationScreenState extends State<PickRideLocationScreen> {
  static const _islamabad = LatLng(33.6844, 73.0479);
  LatLng? _selected;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: _islamabad,
                zoom: 11,
              ),
              onTap: (point) => setState(() => _selected = point),
              markers: {
                if (_selected != null)
                  Marker(
                    markerId: const MarkerId('selected_location'),
                    position: _selected!,
                  ),
              },
              myLocationButtonEnabled: false,
              zoomControlsEnabled: true,
            ),
            const Positioned(
              top: 14,
              left: 16,
              right: 16,
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Tap the map to place a pin at the location.'),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 18,
              child: FilledButton.icon(
                onPressed: _selected == null
                    ? null
                    : () => Navigator.of(context).pop(_selected),
                icon: const Icon(Icons.check_location_alt_rounded),
                label: const Text('Use this location'),
              ),
            ),
          ],
        ),
      );
}
