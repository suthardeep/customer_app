import 'package:url_launcher/url_launcher.dart';

class AppDetectorService {
  // Check if invest app is installed by checking package name
  static Future<bool> isInvestInstalled() async {
    try {
      final uri = Uri(scheme: 'invest', host: 'deeplink');
      final canLaunch = await canLaunchUrl(uri);

      if (canLaunch) {
        return true;
      }

      final simpleUri = Uri(scheme: 'invest');
      return await canLaunchUrl(simpleUri);
    } catch (e) {
      return false;
    }
  }

  // Check if egs app is installed (for invest app)
  static Future<bool> isEgsInstalled() async {
    try {
      final uri = Uri(scheme: 'egs', host: 'deeplink');
      final canLaunch = await canLaunchUrl(uri);

      if (canLaunch) {
        return true;
      }

      final simpleUri = Uri(scheme: 'egs');
      return await canLaunchUrl(simpleUri);
    } catch (e) {
      return false;
    }
  }
}
