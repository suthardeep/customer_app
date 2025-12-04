import 'dart:io';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:aavak_egs/const/asset_const.dart';
import 'package:aavak_egs/utils/enum.dart';

extension NumExtension on num {
  Gap get g => Gap(toDouble());
}

extension DateTimeStringAPI on DateTime {
  String get apiDateString =>
      "$year${month.toString().length == 1 ? "0$month" : "$month"}${day.toString().length == 1 ? "0$day" : "$day"}";

  String get formatDateTime => DateFormat("dd MMM,yyyy hh:mm a").format(this);

  String get formatDate => DateFormat("MMM, yyyy").format(this);
  String get formatDateWithDay => DateFormat("MMM dd, yyyy").format(this);

  String get getWeekDay => DateFormat("EEE").format(this);
}

extension FileExtensions on File {
  String get filename => path.split(Platform.pathSeparator).last;
}

extension IntExtension on int {
  ScheduleType get scheduleType {
    switch (this) {
      case 0:
        return ScheduleType.event;
      case 1:
        return ScheduleType.event;
      case 2:
        return ScheduleType.audioCall;
      case 3:
        return ScheduleType.videoCall;
      default:
        return ScheduleType.event;
    }
  }
}

extension ImageName on String {
  String get getImageName =>
      trim().split(" ").first.substring(0, 1) +
      (trim().split(" ").length > 1 &&
              RegExp(r'^[A-Za-z0-9_.]+$').hasMatch(trim().split(" ")[1].substring(0, 1))
          ? trim().split(" ")[1].substring(0, 1)
          : "");

  bool get showBlackBgChat =>
      contains("schedule") || contains("task") || contains("followup");
}

// Add your custom extensions here based on your project needs

