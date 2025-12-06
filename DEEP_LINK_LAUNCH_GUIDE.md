# Deep Link Launch Guide

## Issue: Cannot Launch EGS from Invest App

The error "Cannot launch EGS: https://aavak.retail.com/deeplink?..." occurs because Universal Links require server-side configuration.

## Solution: Implement Fallback Pattern

The Invest app should use the same fallback pattern as EGS uses for launching Invest:

### Pattern to Launch EGS from Invest:

1. **Primary Method (Universal Link):**
   ```
   https://aavak.retail.com/deeplink?action=process_data&from_app=invest&data=...
   ```

2. **Fallback Method (Custom URL Scheme):**
   ```
   egs://deeplink?action=process_data&from_app=invest&data=...
   ```

### Implementation in Invest App:

```dart
Future<bool> launchEgs(Map<String, String> data, {bool useAppLink = false}) async {
  try {
    Uri uri;
    Uri? fallbackUri;

    if (useAppLink) {
      // Use Universal Link first
      uri = Uri(
        scheme: 'https',
        host: 'aavak.retail.com',
        path: '/deeplink',
        queryParameters: data,
      );
      // Fallback to custom URL scheme
      fallbackUri = Uri(scheme: 'egs', host: 'deeplink', queryParameters: data);
    } else {
      // Use Custom URL Scheme directly
      uri = Uri(scheme: 'egs', host: 'deeplink', queryParameters: data);
    }

    // Try Universal Link first
    try {
      if (await canLaunchUrl(uri)) {
        final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (launched) {
          print('✅ Successfully launched EGS via Universal Link');
          return true;
        }
      }
    } catch (e) {
      print('⚠️ Universal Link failed: $e');
    }

    // Fallback to custom URL scheme if Universal Link failed
    if (fallbackUri != null) {
      print('🔄 Falling back to custom URL scheme');
      try {
        if (await canLaunchUrl(fallbackUri)) {
          final launched = await launchUrl(
            fallbackUri,
            mode: LaunchMode.externalApplication,
          );
          if (launched) {
            print('✅ Successfully launched EGS via custom URL scheme');
            return true;
          }
        }
      } catch (e) {
        print('❌ Custom URL scheme also failed: $e');
      }
    }

    print('❌ Cannot launch EGS: ${uri.toString()}');
    return false;
  } catch (e) {
    print('❌ Error launching EGS: $e');
    return false;
  }
}
```

### Usage Example:

```dart
// Launch EGS with data processing
final data = {
  'action': 'process_data',
  'from_app': 'invest',
  'data': 'Data from Aavak Invest',
};

final success = await launchEgs(data, useAppLink: true);
if (success) {
  print('EGS app launched successfully');
} else {
  print('Failed to launch EGS app');
}
```

## Universal Link Requirements

For Universal Links to work, the following server configuration is required:

### iOS:
- File: `https://aavak.retail.com/.well-known/apple-app-site-association`
- Content-Type: `application/json`
- Content should include app bundle ID and paths

### Android:
- File: `https://aavak.retail.com/.well-known/assetlinks.json`
- Content-Type: `application/json`
- Content should include package name, SHA-256 fingerprints, and paths

## Current EGS Configuration

### Android (AndroidManifest.xml):
- ✅ Custom URL Scheme: `egs://deeplink`
- ✅ Universal Link: `https://aavak.retail.com` (requires server config)

### iOS (Info.plist):
- ✅ Custom URL Scheme: `egs://`
- ✅ Universal Link: `applinks:aavak.retail.com` (requires server config)

## Testing

1. **Test Custom URL Scheme (works immediately):**
   ```
   adb shell am start -W -a android.intent.action.VIEW -d "egs://deeplink?action=process_data&from_app=invest&data=test" com.aavak.egs
   ```

2. **Test Universal Link (requires server config):**
   ```
   adb shell am start -W -a android.intent.action.VIEW -d "https://aavak.retail.com/deeplink?action=process_data&from_app=invest&data=test" com.aavak.egs
   ```

## Summary

- ✅ Custom URL Scheme (`egs://deeplink`) works immediately
- ⚠️ Universal Link (`https://aavak.retail.com/deeplink`) requires server configuration
- ✅ Always implement fallback pattern for reliability
- ✅ Test both methods to ensure compatibility

