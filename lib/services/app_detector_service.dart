import 'package:url_launcher/url_launcher.dart';

class AppDetectorService {
  // Check if App 2 is installed by checking package name
  static Future<bool> isApp2Installed() async {
    try {
      final uri = Uri(scheme: 'app2', host: 'deeplink');
      final canLaunch = await canLaunchUrl(uri);

      if (canLaunch) {
        return true;
      }

      final simpleUri = Uri(scheme: 'app2');
      return await canLaunchUrl(simpleUri);
    } catch (e) {
      return false;
    }
  }

  // Check if App 1 is installed (for App 2)
  static Future<bool> isApp1Installed() async {
    try {
      final uri = Uri(scheme: 'app1', host: 'deeplink');
      final canLaunch = await canLaunchUrl(uri);

      if (canLaunch) {
        return true;
      }

      final simpleUri = Uri(scheme: 'app1');
      return await canLaunchUrl(simpleUri);
    } catch (e) {
      return false;
    }
  }
}
