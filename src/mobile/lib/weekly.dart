import 'dart:math';

import 'practice.dart';

DateTime monday(DateTime day) =>
    civilDay(day).subtract(Duration(days: day.weekday - 1));

enum Milestone {
  together,
  repeat,
  firstSteps,
  discoveries,
  rhythm,
  roots,
  chapter,
  flower,
}

typedef Target = ({int days, int protectedDays});

/// A goal change applies from this Monday forward. Credit already earned
/// under a lower target is protected only within that particular week.
class WeeklyPlan {
  const WeeklyPlan._(this.changes);
  static const initial = WeeklyPlan._({});
  final Map<DateTime, Target> changes;
  int goal(DateTime day) {
    final start = monday(day);
    for (final week in changes.keys.toList().reversed) {
      if (!week.isAfter(start)) return changes[week]!.days;
    }
    return 2;
  }

  int threshold(DateTime day) {
    final preserved = changes[monday(day)]?.protectedDays ?? 0;
    final target = goal(day);
    if (preserved == 0) return target;
    return target == 0 ? preserved : min(preserved, target);
  }

  WeeklyPlan update(DateTime now, int days, int completed) {
    final start = monday(now);
    if (days < 0 ||
        days > 7 ||
        changes.keys.any((week) => week.isAfter(start))) {
      throw ArgumentError('Invalid weekly goal');
    }
    final previous = threshold(now);
    final keep = previous > 0 && completed >= previous ? previous : 0;
    return WeeklyPlan._(
      Map.unmodifiable({...changes, start: (days: days, protectedDays: keep)}),
    );
  }

  List<Object> toJson() => [
    for (final e in changes.entries)
      [e.key.toIso8601String(), e.value.days, e.value.protectedDays],
  ];

  factory WeeklyPlan.decode(List<dynamic> data) {
    final changes = <DateTime, Target>{};
    for (final row in data) {
      final week = DateTime.parse(row[0]);
      final int days = row[1], protected = row[2];
      if (week != monday(week) ||
          changes.isNotEmpty && !week.isAfter(changes.keys.last) ||
          days < 0 ||
          days > 7 ||
          protected < 0 ||
          protected > 7) {
        throw const FormatException('Invalid week');
      }
      changes[week] = (days: days, protectedDays: protected);
    }
    return WeeklyPlan._(Map.unmodifiable(changes));
  }
}

class ProgressSummary {
  ProgressSummary(List<Practice> history, this.plan)
    : garden = Garden(history, 'local') {
    final identities = <int>{};
    final uniqueDates = <(int, DateTime)>{};
    for (final e in history.where((e) => e.child == 'local')) {
      weeks.putIfAbsent(monday(e.day), () => {}).add(e.day);
      identities.add(e.activity);
      uniqueDates.add((e.activity, e.day));
    }
    awards = {
      if (history.any((e) => e.child == 'local')) Milestone.together,
      if (uniqueDates.length > identities.length) Milestone.repeat,
      if (identities.length >= 2) Milestone.firstSteps,
      if (identities.length >= 3) Milestone.discoveries,
      if (achievedWeeks > 0) Milestone.rhythm,
      if (weeks.length >= 4) Milestone.roots,
      if (garden.chapters > 0) Milestone.chapter,
      if (garden.journeys > 0) Milestone.flower,
    };
  }
  final Garden garden;
  final WeeklyPlan plan;
  final weeks = <DateTime, Set<DateTime>>{};
  late final Set<Milestone> awards;
  int days(DateTime day) => weeks[monday(day)]?.length ?? 0;
  int get achievedWeeks => weeks.keys.where((week) {
    final target = plan.threshold(week);
    return target > 0 && days(week) >= target;
  }).length;
}
