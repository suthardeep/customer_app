// Maps utility functions
// Add your maps-related utilities here

import 'package:url_launcher/url_launcher.dart';

class MapsUtils {
  MapsUtils._();

  /// Open location in Google Maps
  static Future<void> openInGoogleMaps(double latitude, double longitude) async {
    final url = 'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  /// Open location in Apple Maps (iOS) or Google Maps (Android)
  static Future<void> openInMaps(double latitude, double longitude) async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  /// Get directions to a location
  static Future<void> getDirections(double latitude, double longitude) async {
    final url = 'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }
}

