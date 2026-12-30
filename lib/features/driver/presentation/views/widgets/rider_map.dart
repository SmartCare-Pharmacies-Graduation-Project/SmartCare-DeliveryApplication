import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../../core/theme/brand.dart';
import '../../../../../core/widgets/ui_kit.dart';
import '../../../data/repositories/location_reporter.dart';

class RiderMap extends StatelessWidget {
  const RiderMap({super.key, required this.position, this.destination});

  final Position? position;
  final LatLng? destination;

  @override
  Widget build(BuildContext context) {
    final rider = position == null
        ? null
        : LatLng(position!.latitude, position!.longitude);
    final center = destination ?? rider;
    if (center == null) {
      return const EmptyState(
        icon: Icons.location_searching_rounded,
        text: 'موقعك هيظهر هنا أول ما تبقى متاح.',
      );
    }
    return Container(
      height: 240,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: Brand.shadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: GoogleMap(
          key: ValueKey(destination),
          initialCameraPosition: CameraPosition(target: center, zoom: 15),
          myLocationEnabled: rider != null,
          markers: {
            if (destination != null)
              Marker(
                markerId: const MarkerId('destination'),
                position: destination!,
              ),
          },
        ),
      ),
    );
  }
}
