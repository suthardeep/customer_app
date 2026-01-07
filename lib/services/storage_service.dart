import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for storing and retrieving UPI IDs (VPAs)
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  static const String _upiIdsKey = 'saved_upi_ids';
  static const int _maxUpiIds = 5; // Maximum number of UPI IDs to store

  /// Save a new UPI ID to local storage
  /// Prevents duplicates and maintains max limit
  Future<void> saveUpiId(String vpa) async {
    try {
      if (vpa.isEmpty) return;

      final prefs = await SharedPreferences.getInstance();
      List<String> savedIds = prefs.getStringList(_upiIdsKey) ?? [];

      // Remove if already exists (to move it to front)
      savedIds.remove(vpa);

      // Add to front of list
      savedIds.insert(0, vpa);

      // Keep only max number of IDs
      if (savedIds.length > _maxUpiIds) {
        savedIds = savedIds.sublist(0, _maxUpiIds);
      }

      await prefs.setStringList(_upiIdsKey, savedIds);
      log('UPI ID saved: $vpa');
    } catch (e) {
      log('Error saving UPI ID: $e');
    }
  }

  /// Get list of recently used UPI IDs
  Future<List<String>> getRecentUpiIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_upiIdsKey) ?? [];
    } catch (e) {
      log('Error getting UPI IDs: $e');
      return [];
    }
  }

  /// Remove a specific UPI ID
  Future<void> removeUpiId(String vpa) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> savedIds = prefs.getStringList(_upiIdsKey) ?? [];
      savedIds.remove(vpa);
      await prefs.setStringList(_upiIdsKey, savedIds);
      log('UPI ID removed: $vpa');
    } catch (e) {
      log('Error removing UPI ID: $e');
    }
  }

  /// Clear all saved UPI IDs
  Future<void> clearAllUpiIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_upiIdsKey);
      log('All UPI IDs cleared');
    } catch (e) {
      log('Error clearing UPI IDs: $e');
    }
  }

  /// Validate UPI ID format
  bool isValidUpiId(String vpa) {
    // Basic UPI ID validation: user@bank
    final regex = RegExp(r'^[\w.-]+@[\w.-]+$');
    return regex.hasMatch(vpa);
  }
}
