/// Utility functions for safe parsing of API data
/// Handles different data types gracefully to prevent crashes
class SafeParsing {
  /// Safely parse a value to double, handling int, string, and double inputs
  static double parseDouble(dynamic value, {double defaultValue = 0.0}) {
    if (value == null) return defaultValue;

    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      // Handle empty string
      if (value.trim().isEmpty) return defaultValue;

      // Try to parse the string
      final parsed = double.tryParse(value.trim());
      return parsed ?? defaultValue;
    }

    // For any other type, try to convert to string first
    try {
      final stringValue = value.toString().trim();
      if (stringValue.isEmpty) return defaultValue;

      final parsed = double.tryParse(stringValue);
      return parsed ?? defaultValue;
    } catch (e) {
      return defaultValue;
    }
  }

  /// Safely parse a value to int, handling double, string, and int inputs
  static int parseInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;

    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) {
      // Handle empty string
      if (value.trim().isEmpty) return defaultValue;

      // Try to parse the string
      final parsed = int.tryParse(value.trim());
      return parsed ?? defaultValue;
    }

    // For any other type, try to convert to string first
    try {
      final stringValue = value.toString().trim();
      if (stringValue.isEmpty) return defaultValue;

      final parsed = int.tryParse(stringValue);
      return parsed ?? defaultValue;
    } catch (e) {
      return defaultValue;
    }
  }

  /// Safely parse a value to string, handling all input types
  static String parseString(dynamic value, {String defaultValue = ''}) {
    if (value == null) return defaultValue;

    if (value is String) return value;

    // For any other type, convert to string
    try {
      return value.toString();
    } catch (e) {
      return defaultValue;
    }
  }

  /// Safely parse a value to bool, handling string, int, and bool inputs
  static bool parseBool(dynamic value, {bool defaultValue = false}) {
    if (value == null) return defaultValue;

    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is double) return value != 0.0;
    if (value is String) {
      final lowerValue = value.toLowerCase().trim();
      if (lowerValue == 'true' || lowerValue == '1' || lowerValue == 'yes') return true;
      if (lowerValue == 'false' || lowerValue == '0' || lowerValue == 'no') return false;
      return defaultValue;
    }

    // For any other type, try to convert to string first
    try {
      final stringValue = value.toString().toLowerCase().trim();
      if (stringValue == 'true' || stringValue == '1' || stringValue == 'yes') {
        return true;
      }
      if (stringValue == 'false' || stringValue == '0' || stringValue == 'no') {
        return false;
      }
      return defaultValue;
    } catch (e) {
      return defaultValue;
    }
  }

  /// Safely parse a list from dynamic input
  static List<T> parseList<T>(dynamic value, T Function(dynamic) parser,
      {List<T> defaultValue = const []}) {
    if (value == null) return defaultValue;

    if (value is List) {
      try {
        return value.map((item) => parser(item)).toList();
      } catch (e) {
        return defaultValue;
      }
    }

    return defaultValue;
  }

  /// Safely parse a map from dynamic input
  static Map<String, dynamic> parseMap(dynamic value,
      {Map<String, dynamic> defaultValue = const {}}) {
    if (value == null) return defaultValue;

    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      try {
        return Map<String, dynamic>.from(value);
      } catch (e) {
        return defaultValue;
      }
    }

    return defaultValue;
  }

  /// Safely parse a timestamp (int) from various input types
  static int parseTimestamp(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;

    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) {
      if (value.trim().isEmpty) return defaultValue;

      final parsed = int.tryParse(value.trim());
      return parsed ?? defaultValue;
    }

    // For DateTime objects
    if (value is DateTime) {
      return value.millisecondsSinceEpoch;
    }

    return defaultValue;
  }

  /// Safely parse latitude/longitude values
  static double parseLatLng(dynamic value, {double defaultValue = 0.0}) {
    if (value == null) return defaultValue;

    if (value is double) {
      // Validate latitude/longitude range
      if (value.isNaN || value.isInfinite) return defaultValue;
      return value;
    }

    if (value is int) return value.toDouble();
    if (value is String) {
      if (value.trim().isEmpty) return defaultValue;

      final parsed = double.tryParse(value.trim());
      if (parsed == null || parsed.isNaN || parsed.isInfinite) return defaultValue;
      return parsed;
    }

    return defaultValue;
  }
}

