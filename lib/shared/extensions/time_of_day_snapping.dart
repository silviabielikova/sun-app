import 'package:flutter/material.dart';

extension TimeOfDaySnapping on TimeOfDay {
  static const int minutesPerHour = 60;
  static const int hoursPerDay = 24;
  static const int minutesPerDay = hoursPerDay * minutesPerHour;

  int get totalMinutes => hour * minutesPerHour + minute;

  int toSlotIndex({int stepMinutes = 30}) {
    assert(stepMinutes > 0 && stepMinutes <= minutesPerDay);
    final slotCount = minutesPerDay ~/ stepMinutes;
    return (totalMinutes / stepMinutes).round().clamp(0, slotCount - 1);
  }

  TimeOfDay snapTo({int stepMinutes = 30}) {
    final index = toSlotIndex(stepMinutes: stepMinutes);
    return fromSlotIndex(index, stepMinutes: stepMinutes);
  }

  static TimeOfDay fromSlotIndex(int index, {int stepMinutes = 30}) {
    final total = index * stepMinutes;
    return TimeOfDay(
      hour: total ~/ minutesPerHour,
      minute: total % minutesPerHour,
    );
  }
}
