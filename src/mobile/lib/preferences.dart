import 'catalog.dart';

const ageBands = ['6-11', '12-23', '24-35', '36-47'];
const outside = 'outside';

/// Month resolution is intentional. No day of birth is collected or inferred.
class BirthMonth {
  const BirthMonth._(this.year, this.month);
  final int year, month;
  factory BirthMonth.parse(String text, DateTime now) {
    final match = RegExp(r'^(0[1-9]|1[0-2])/(\d{4})$').firstMatch(text.trim());
    if (match == null) throw const FormatException('Expected MM/YYYY');
    final birth = BirthMonth._(int.parse(match[2]!), int.parse(match[1]!));
    if (birth.year < 1 || birth.months(now) < 0) {
      throw const FormatException('Invalid month');
    }
    return birth;
  }
  int months(DateTime now) => (now.year - year) * 12 + now.month - month;
  String phase(DateTime now) => switch (months(now)) {
    >= 6 && < 12 => ageBands[0],
    >= 12 && < 24 => ageBands[1],
    >= 24 && < 36 => ageBands[2],
    >= 36 && < 48 => ageBands[3],
    _ => outside,
  };
  @override
  String toString() =>
      '${month.toString().padLeft(2, "0")}/${year.toString().padLeft(4, "0")}';
}

enum EnglishLevel { none, basic, intermediate, advanced, fluent }

class Preferences {
  const Preferences({
    this.birth,
    this.automatic = false,
    Support? support,
    this.level,
    this.minutes = 0,
    this.reduced = false,
    this.routines = const [],
    this.suspended = const [],
    this.resetAt,
  }) : _legacySupport = support;
  static const limits = [0, 5, 10, 15, 30];
  final BirthMonth? birth;
  final bool automatic, reduced;
  final EnglishLevel? level;
  final Support? _legacySupport;
  Support? get support => switch (level) {
    EnglishLevel.none || EnglishLevel.basic => Support.steps,
    EnglishLevel.intermediate => Support.expressions,
    EnglishLevel.advanced || EnglishLevel.fluent => Support.direct,
    null => _legacySupport,
  };
  final int minutes;
  final List<String> routines;
  final List<int> suspended;
  final DateTime? resetAt;
  Preferences pause(int id, bool paused) => Preferences(
    birth: birth,
    resetAt: resetAt,
    automatic: automatic,
    support: _legacySupport,
    level: level,
    minutes: minutes,
    reduced: reduced,
    routines: routines,
    suspended: [...suspended.where((e) => e != id), if (paused) id],
  );
  String phase(String manual, DateTime now) =>
      automatic ? birth!.phase(now) : manual;

  Json get personal => toJson()
    ..remove('automatic')
    ..remove('birth')
    ..remove('level')
    ..addAll({'support': ?support?.name});
  factory Preferences.shared(Json child, {bool allowed = true}) {
    final Json? data = child['options'];
    if (data == null) return Preferences(reduced: !allowed);
    return Preferences.decode({
      ...data,
      'automatic': false,
      'reduced': !allowed || data['reduced'] == true,
    });
  }
  Json toJson() => {
    'birth': ?birth?.toString(),
    'automatic': automatic,
    'support': ?_legacySupport?.name,
    'level': ?level?.name,
    'minutes': minutes,
    'reduced': reduced,
    'routines': routines,
    'suspended': suspended,
    'resetAt': ?resetAt?.toUtc().toIso8601String(),
  };
  factory Preferences.decode(Json data) {
    final p = Preferences(
      birth: data['birth'] == null
          ? null
          : BirthMonth.parse(data['birth'], DateTime.utc(9999, 12)),
      automatic: data['automatic'],
      resetAt: data['resetAt'] == null
          ? null
          : DateTime.parse(data['resetAt']).toUtc(),
      level: data['level'] == null
          ? null
          : EnglishLevel.values.byName(data['level']),
      support: data['support'] == null
          ? null
          : Support.values.byName(data['support']),
      minutes: data['minutes'],
      reduced: data['reduced'],
      routines: List<String>.unmodifiable(data['routines']),
      suspended: List<int>.unmodifiable(data['suspended']),
    );
    if (p.automatic && p.birth == null ||
        p.minutes < 0 ||
        p.minutes > 2147483647 ||
        p.routines.any((r) => r.trim().isEmpty) ||
        p.suspended.any((id) => id < 100 || id > 131)) {
      throw const FormatException('Invalid profile preferences');
    }
    return p;
  }
}
