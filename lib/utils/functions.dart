import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:aavak_egs/theme/app_colors.dart';

void hideKeyBoard() {
  FocusManager.instance.primaryFocus!.unfocus();
}

Future<String?> getDeviceId() async {
  var deviceInfo = DeviceInfoPlugin();
  if (Platform.isIOS) {
    var iosDeviceInfo = await deviceInfo.iosInfo;
    return iosDeviceInfo.identifierForVendor;
  } else if (Platform.isAndroid) {
    var androidDeviceInfo = await deviceInfo.androidInfo;
    return androidDeviceInfo.id;
  }
  return "";
}

Future<DateTime?> showDateTimePicker({
  required BuildContext context,
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  initialDate ??= DateTime.now();
  firstDate ??= initialDate.subtract(const Duration(days: 365 * 100));
  lastDate ??= firstDate.add(const Duration(days: 365 * 200));

  final DateTime? selectedDate = await showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
    builder: (context, child) {
      return Theme(
        data: ThemeData.light().copyWith(
          primaryColor: context.secondoryColor,
          colorScheme: ColorScheme.light(primary: context.secondoryColor),
          buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.primary),
        ),
        child: child!,
      );
    },
  );

  if (selectedDate == null) return null;

  if (!context.mounted) return selectedDate;

  final TimeOfDay? selectedTime = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initialDate),
    builder: (context, child) {
      return Theme(
        data: ThemeData.light().copyWith(
          primaryColor: context.secondoryColor,
          colorScheme: ColorScheme.light(primary: context.secondoryColor),
          buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.primary),
        ),
        child: child!,
      );
    },
  );

  return selectedTime == null
      ? selectedDate
      : DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
          selectedTime.hour,
          selectedTime.minute,
        );
}

/// Convert DateTime to epoch time in seconds
int dateTimeToEpochSeconds(DateTime dateTime) {
  return dateTime.millisecondsSinceEpoch ~/ 1000;
}

/// Convert DateTime to epoch time in milliseconds
int dateTimeToEpochMilliseconds(DateTime dateTime) {
  return dateTime.millisecondsSinceEpoch;
}

/// Get start of day epoch time for a given date
int getStartOfDayEpoch(DateTime date) {
  final startOfDay = DateTime(date.year, date.month, date.day);
  return dateTimeToEpochMilliseconds(startOfDay);
}

/// Get end of day epoch time for a given date
int getEndOfDayEpoch(DateTime date) {
  final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);
  return dateTimeToEpochMilliseconds(endOfDay);
}

/// Get start of week epoch time (Monday)
int getStartOfWeekEpoch(DateTime date) {
  final daysFromMonday = date.weekday - 1;
  final startOfWeek = date.subtract(Duration(days: daysFromMonday));
  return getStartOfDayEpoch(startOfWeek);
}

/// Get end of week epoch time (Sunday)
int getEndOfWeekEpoch(DateTime date) {
  final daysToSunday = 7 - date.weekday;
  final endOfWeek = date.add(Duration(days: daysToSunday));
  return getEndOfDayEpoch(endOfWeek);
}

