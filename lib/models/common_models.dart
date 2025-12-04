import 'package:flutter/foundation.dart';
import '../utils/safe_parsing.dart';

/// Common date/time formatting utilities
class DateTimeFormatter {
  static const List<String> weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  static const List<String> months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];

  static const List<String> monthsFull = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC'
  ];

  /// Format DateTime to display format: "Mon, Jan 01 - 12:45 PM"
  static String formatDateTime(DateTime dateTime) {
    try {
      final weekday = weekdays[dateTime.weekday - 1];
      final month = months[dateTime.month - 1];
      final day = dateTime.day.toString().padLeft(2, '0');
      final hour = dateTime.hour;
      final minute = dateTime.minute.toString().padLeft(2, '0');
      final ampm = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

      return '$weekday, $month $day - $displayHour:$minute $ampm';
    } catch (e) {
      debugPrint('Error formatting DateTime: $e');
      return 'N/A';
    }
  }

  /// Format DateTime from epoch time
  static String formatEpochTime(int epochTime) {
    try {
      final dateTime = DateTime.fromMillisecondsSinceEpoch(epochTime);
      return formatDateTime(dateTime);
    } catch (e) {
      debugPrint('Error formatting epoch time: $e');
      return 'N/A';
    }
  }

  /// Get day name from weekday number
  static String getDayName(int weekday) {
    if (weekday >= 1 && weekday <= 7) {
      return weekdays[weekday - 1];
    }
    return '';
  }

  /// Get month name from month number
  static String getMonthName(int month) {
    if (month >= 1 && month <= 12) {
      return months[month - 1];
    }
    return '';
  }

  /// Get full month name from month number
  static String getFullMonthName(int month) {
    if (month >= 1 && month <= 12) {
      return monthsFull[month - 1];
    }
    return '';
  }
}

/// Base class for entities with unique identifier
abstract class BaseEntity {
  final String id;
  final String uniqueId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BaseEntity({
    required this.id,
    required this.uniqueId,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Parse DateTime from epoch milliseconds
  static DateTime parseEpochTime(int epochTime) {
    return DateTime.fromMillisecondsSinceEpoch(epochTime);
  }

  /// Parse DateTime from epoch seconds
  static DateTime parseEpochSeconds(int epochSeconds) {
    return DateTime.fromMillisecondsSinceEpoch(epochSeconds * 1000);
  }
}

/// Common response wrapper for API responses
class ApiResponse<T> {
  final T? data;
  final String? message;
  final bool success;
  final int? statusCode;

  const ApiResponse({
    this.data,
    this.message,
    this.success = true,
    this.statusCode,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return ApiResponse<T>(
      data: json['data'] != null ? fromJsonT(json['data']) : null,
      message: json['message'],
      success: json['success'] ?? true,
      statusCode: json['statusCode'],
    );
  }

  Map<String, dynamic> toJson() => {
        'data': data,
        'message': message,
        'success': success,
        'statusCode': statusCode,
      };
}

/// Pagination metadata
class PaginationMeta {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPreviousPage;

  const PaginationMeta({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.hasNextPage,
    required this.hasPreviousPage,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      currentPage: SafeParsing.parseInt(json['currentPage'], defaultValue: 1),
      totalPages: SafeParsing.parseInt(json['totalPages'], defaultValue: 1),
      totalItems:
          SafeParsing.parseInt(json['totalRows'] ?? json['totalItems'], defaultValue: 0),
      itemsPerPage: SafeParsing.parseInt(json['pageSize'] ?? json['itemsPerPage'],
          defaultValue: 10),
      hasNextPage: SafeParsing.parseBool(json['hasNextPage']),
      hasPreviousPage:
          SafeParsing.parseBool(json['hasPrevPage'] ?? json['hasPreviousPage']),
    );
  }

  Map<String, dynamic> toJson() => {
        'currentPage': currentPage,
        'totalPages': totalPages,
        'totalItems': totalItems,
        'itemsPerPage': itemsPerPage,
        'hasNextPage': hasNextPage,
        'hasPreviousPage': hasPreviousPage,
      };
}

