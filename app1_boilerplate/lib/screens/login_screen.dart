import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/deep_link_service.dart';
import '../services/auth_service.dart';
import 'otp_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final DeepLinkService _deepLinkService = DeepLinkService();
  bool _isLoading = false;
  bool _testMode = false; // Set to false to use real API calls

  @override
  void initState() {
    super.initState();
    _checkOtherApp();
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
      // Handle login request from App 2
      if (params.containsKey('action') && params['action'] == 'request_login') {
        // Set pending flag so that after login, we send token to App 2
        AuthService.setPendingLoginRequest(true);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Aavak Finance requested login. Please login to share credentials.',
              ),
              backgroundColor: Colors.blue,
            ),
          );
        }
        // Clear deep link state after handling
        _deepLinkService.clearDeepLinkState();
      } else {
        // Unknown deep link - clear state
        _deepLinkService.clearDeepLinkState();
      }
    } catch (e) {
      // Clear deep link state on any error
      _deepLinkService.clearDeepLinkState();
      print('Error handling deep link: $e');
    }
  }

  Future<void> _checkOtherApp() async {
    // App 1 doesn't need to check for App 2 on login screen
    // Only App 2 can request login from App 1
  }

  Future<void> _sendOtp() async {
    if (_phoneController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter phone number')));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    if (_testMode) {
      await Future.delayed(const Duration(seconds: 1));
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OtpScreen(phoneNumber: _phoneController.text),
          ),
        );
      }
    } else {
      final response = await ApiService.sendOtp(_phoneController.text);
      setState(() {
        _isLoading = false;
      });

      if (response.isSuccess && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OtpScreen(phoneNumber: _phoneController.text),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(response.message ?? 'Failed to send OTP')));
      }
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _deepLinkService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aavak Retail - Login'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.phone_android, size: 80, color: Colors.blue),
            const SizedBox(height: 32),
            const Text(
              'Welcome to Aavak Retail',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                hintText: 'Enter your phone number',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _sendOtp,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Send OTP',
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

