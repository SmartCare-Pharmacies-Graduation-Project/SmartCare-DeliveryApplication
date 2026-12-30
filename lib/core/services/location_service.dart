import 'package:geolocator/geolocator.dart';

import '../errors/app_failure.dart';

class LocationService {
  /// Returns the current position or throws an [AppFailure] explaining why not.
  Future<({double latitude, double longitude})> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const AppFailure('شغّل خدمة الموقع (GPS) علشان تستقبل طلبات.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const AppFailure('اسمح للتطبيق بالوصول للموقع من الإعدادات.');
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      return (latitude: position.latitude, longitude: position.longitude);
    } catch (_) {
      throw const AppFailure('مش قادرين نحدد موقعك دلوقتي. حاول تاني.');
    }
  }
}
