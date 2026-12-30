import 'package:url_launcher/url_launcher.dart';

abstract final class Launcher {
  static Future<bool> call(String phone) =>
      _open(Uri(scheme: 'tel', path: phone));

  static Future<bool> directions(double latitude, double longitude) => _open(
        Uri.https('www.google.com', '/maps/dir/', {
          'api': '1',
          'destination': '$latitude,$longitude',
        }),
      );

  static Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
