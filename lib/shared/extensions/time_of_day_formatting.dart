import 'package:flutter/material.dart';

extension TimeOfDayFormatting on TimeOfDay {
  String get formatted {
    final hours = hour.toString().padLeft(2, '0');
    final mins = minute.toString().padLeft(2, '0');
    return '$hours:$mins';
  }
}