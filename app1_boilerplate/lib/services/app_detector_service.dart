import 'package:url_launcher/url_launcher.dart';

class AppDetectorService {
  // Check if App 2 is installed by checking package name
  static Future<bool> isApp2Installed() async {
    try {
      // Try to launch the app using its deep link scheme
      // This is the most reliable cross-platform method
      final uri = Uri(scheme: 'app2', host: 'deeplink');

      // canLaunchUrl checks if the URL can be handled by an installed app
      final canLaunch = await canLaunchUrl(uri);

      if (canLaunch) {
        return true;
      }

      // Additional check: Try launching without parameters
      final simpleUri = Uri(scheme: 'app2');
      return await canLaunchUrl(simpleUri);
    } catch (e) {
      // If any error occurs, assume app is not installed
      return false;
    }
  }

  // Check if App 1 is installed (for App 2)
  static Future<bool> isApp1Installed() async {
    try {
      // Try to launch the app using its deep link scheme
      final uri = Uri(scheme: 'app1', host: 'deeplink');

      // canLaunchUrl checks if the URL can be handled by an installed app
      final canLaunch = await canLaunchUrl(uri);

      if (canLaunch) {
        return true;
      }

      // Additional check: Try launching without parameters
      final simpleUri = Uri(scheme: 'app1');
      return await canLaunchUrl(simpleUri);
    } catch (e) {
      // If any error occurs, assume app is not installed
      return false;
    }
  }
}
