import 'package:flutter/material.dart';
import '../services/deep_link_service.dart';
import '../services/app_detector_service.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../services/data_processing_service.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DeepLinkService _deepLinkService = DeepLinkService();
  String? _responseFromApp2;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  void _initDeepLinks() {
    _deepLinkService.initDeepLinks();
    _deepLinkService.onDeepLinkReceived = (Map<String, String> params) {
      _handleDeepLinkResponse(params);
    };
  }

  void _handleDeepLinkResponse(Map<String, String> params) {
    try {
      // Handle login request
      if (params.containsKey('action') && params['action'] == 'request_login') {
        _handleLoginRequest();
        _deepLinkService.clearDeepLinkState();
        return;
      }

      // Handle data from App 2
      if (params.containsKey('action') && params['action'] == 'process_data') {
        final data = params['data'] ?? '';
        _processDataFromApp2(data);
        _deepLinkService.clearDeepLinkState();
        return;
      }

      // Handle response/token from App 2
      if (params.containsKey('token') || params.containsKey('response')) {
        final response = params['token'] ?? params['response'] ?? '';
        setState(() {
          _responseFromApp2 = response;
        });
        _showResponseDialog(response);

        if (!DataProcessingService.testMode) {
          _callFinalApi(response);
        }
        _deepLinkService.clearDeepLinkState();
        return;
      }

      // Unknown deep link - clear state
      _deepLinkService.clearDeepLinkState();
    } catch (e) {
      // Clear deep link state on any error
      _deepLinkService.clearDeepLinkState();
      print('Error handling deep link: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error processing deep link: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleLoginRequest() async {
    final isLoggedIn = await AuthService.isLoggedIn();

    if (isLoggedIn) {
      // Refresh token before sending hashToken to ensure it's valid
      print('Refreshing token before sending hashToken to app2...');
      final tokenRefreshed = await ApiService.refreshTokenIfNeeded();
      if (!tokenRefreshed) {
        print('⚠️ Failed to refresh token, using stored hashToken');
      } else {
        print('✅ Token refreshed successfully');
      }

      // User is already logged in, send hashToken immediately
      // Get the hashToken from stored tokens (may have been updated by refresh)
      final hashToken = await AuthService.getHashToken();

      if (hashToken == null || hashToken.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No hash token available. Please login again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Send hashToken to app2 for cross-app login
      final data = {
        'hashToken': hashToken,
        'sourceApp': 'aavak-retail',
        'targetApp': 'aavak-invest',
        'from_app': 'app1',
      };
      _sendToApp2(data);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login credentials sent to Aavak Finance'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      // User is not logged in, set pending flag and navigate to login screen
      await AuthService.setPendingLoginRequest(true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please login to share credentials with Aavak Finance'),
            backgroundColor: Colors.blue,
          ),
        );

        // Navigate to login screen
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  Future<void> _processDataFromApp2(String data) async {
    setState(() {
      _responseFromApp2 = data;
    });

    // Wait for user to close the dialog before processing
    final shouldProcess = await _showDataReceivedDialog(data);

    if (!shouldProcess) {
      // User cancelled or closed dialog without sending response
      return;
    }

    try {
      // Process data using the service
      final token = await DataProcessingService.processDataFromApp2(data);
      _sendToApp2({'token': token, 'response': token});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error processing data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _sendDataToApp2() async {
    final isApp2Installed = await AppDetectorService.isApp2Installed();

    if (!isApp2Installed) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Aavak Finance is not installed')));
      }
      return;
    }

    final data = {
      'action': 'process_data',
      'from_app': 'app1',
      'data': 'Data from Aavak Retail',
    };

    // Use App Link for data exchange
    final launched = await _deepLinkService.launchApp2(data, useAppLink: true);
    if (launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Opening Aavak Finance...'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _sendToApp2(Map<String, String> data) async {
    final isApp2Installed = await AppDetectorService.isApp2Installed();

    if (!isApp2Installed) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Aavak Finance is not installed')));
      }
      return;
    }

    final deepLinkData = {...data, 'from_app': 'app1'};

    // Use App Link for data exchange
    final launched = await _deepLinkService.launchApp2(deepLinkData, useAppLink: true);
    if (launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Response sent to Aavak Finance!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<bool> _showDataReceivedDialog(String data) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.info, color: Colors.blue, size: 28),
                SizedBox(width: 8),
                Text('Data from Aavak Finance'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Aavak Finance has sent you data via deep link:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: Text(data, style: const TextStyle(fontFamily: 'monospace')),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Do you want to send a response back to Aavak Finance?',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                child: const Text('Send Response', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showResponseDialog(String response) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 8),
            Text('Response from Aavak Finance'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Aavak Finance has sent you a response via deep link:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green),
              ),
              child: Text(response, style: const TextStyle(fontFamily: 'monospace')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _callFinalApi(String token) async {
    try {
      final response = await DataProcessingService.processFinalApiCall(token);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.isSuccess
                  ? 'Final API call successful!'
                  : response.message ?? 'Failed',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error in final API call: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  void dispose() {
    _deepLinkService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aavak Retail'),
        backgroundColor: Colors.blue,
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: _logout)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Icon(Icons.check_circle, size: 64, color: Colors.green),
                    const SizedBox(height: 16),
                    const Text(
                      'Logged In',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    FutureBuilder<String?>(
                      future: AuthService.getPhoneNumber(),
                      builder: (context, snapshot) {
                        return Text(
                          snapshot.data ?? '',
                          style: const TextStyle(color: Colors.grey),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _sendDataToApp2,
              icon: const Icon(Icons.send),
              label: const Text('Send Data to Aavak Finance'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.green,
              ),
            ),
            if (_responseFromApp2 != null) ...[
              const SizedBox(height: 24),
              Card(
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green),
                          SizedBox(width: 8),
                          Text(
                            'Response from Aavak Finance:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(_responseFromApp2!),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

