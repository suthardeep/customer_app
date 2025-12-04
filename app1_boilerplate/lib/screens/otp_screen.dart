import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/deep_link_service.dart';
import '../services/app_detector_service.dart';
import 'home_screen.dart';

class OtpScreen extends StatefulWidget {
  final String phoneNumber;

  const OtpScreen({super.key, required this.phoneNumber});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isLoading = false;
  bool _testMode = false; // Set to false to use real API calls

  Future<void> _verifyOtp() async {
    if (_otpController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter OTP')));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    if (_testMode) {
      await Future.delayed(const Duration(seconds: 1));

      // Save login state BEFORE navigation
      await AuthService.setLoggedIn(widget.phoneNumber);
      print('Login state saved: ${widget.phoneNumber}');

      setState(() {
        _isLoading = false;
      });

      // Check if there's a pending login request from App 2
      final hasPendingRequest = await AuthService.hasPendingLoginRequest();

      if (hasPendingRequest) {
        // Clear the pending flag
        await AuthService.setPendingLoginRequest(false);

        // Send token to App 2 and open it
        await _sendTokenToApp2();
      } else {
        // Normal login flow - navigate to home screen
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
          );
        }
      }
    } else {
      final response = await ApiService.verifyOtp(
        phone: widget.phoneNumber,
        otp: _otpController.text,
      );

      setState(() {
        _isLoading = false;
      });

      if (response.isSuccess && response.data != null && mounted) {
        // Store tokens from response
        final authResponse = response.data!;
        await AuthService.saveTokens(
          accessToken: authResponse.accessToken,
          refreshToken: authResponse.refreshToken,
          hashToken: authResponse.hashToken,
        );

        await AuthService.setLoggedIn(widget.phoneNumber);

        // Check if there's a pending login request from App 2
        final hasPendingRequest = await AuthService.hasPendingLoginRequest();

        if (hasPendingRequest) {
          // Clear the pending flag
          await AuthService.setPendingLoginRequest(false);

          // Send token to App 2 and open it
          await _sendTokenToApp2();
        } else {
          // Normal login flow - navigate to home screen
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(response.message ?? 'Invalid OTP')));
      }
    }
  }

  Future<void> _sendTokenToApp2() async {
    final isApp2Installed = await AppDetectorService.isApp2Installed();

    if (!isApp2Installed) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Aavak Finance is not installed')));
        // Navigate to home screen if App 2 is not installed
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
        );
      }
      return;
    }

    // Refresh token before sending hashToken to ensure it's valid
    print('Refreshing token before sending hashToken to app2...');
    final tokenRefreshed = await ApiService.refreshTokenIfNeeded();
    if (!tokenRefreshed) {
      print('⚠️ Failed to refresh token, using stored hashToken');
    } else {
      print('✅ Token refreshed successfully');
    }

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
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
        );
      }
      return;
    }

    final deepLinkService = DeepLinkService();
    // Send hashToken to app2 for cross-app login
    final data = {
      'hashToken': hashToken,
      'sourceApp': 'aavak-retail',
      'targetApp': 'aavak-finance',
      'from_app': 'app1',
    };

    final launched = await deepLinkService.launchApp2(data);

    if (mounted) {
      if (launched) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Login credentials sent to Aavak Finance. Opening Aavak Finance...',
            ),
            backgroundColor: Colors.green,
          ),
        );
        // Don't navigate to home screen - App 2 will open
        // The app will stay in background
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to open Aavak Finance')));
        // Navigate to home screen if failed to open App 2
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify OTP'), backgroundColor: Colors.blue),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 80, color: Colors.blue),
            const SizedBox(height: 32),
            const Text(
              'Enter OTP',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'OTP sent to ${widget.phoneNumber}',
              style: const TextStyle(color: Colors.grey),
            ),
            if (_testMode) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info, color: Colors.orange, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Test Mode: Enter any 6-digit OTP (e.g., 123456)',
                        style: TextStyle(fontSize: 12, color: Colors.orange),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'OTP',
                hintText: 'Enter 6-digit OTP',
                prefixIcon: Icon(Icons.pin),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _verifyOtp,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Verify OTP',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

