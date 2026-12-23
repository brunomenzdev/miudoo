import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'local_book.dart';
import 'local_pt.dart';
import 'preferences.dart';
import 'profile_questions.dart';
import 'pt.dart' show supports;

enum ProfileTopic {
  child,
  time,
  english,
  routines,
  personalization,
  paused,
  reset,
}

String profileBand(String phase, BirthMonth? birth) =>
    phase == outside && birth == null ? LocalPt.unsetAge : LocalPt.band(phase);

String profileEnglish(Preferences p) {
  if (p.level != null) return LocalPt.levels[p.level!.index];
  if (p.support == null) return LocalPt.unsetLevel;
  return '${LocalPt.unsetLevel} · ${LocalPt.currentSupport(supports[p.support!.index])}';
}

/// Only the active topic is applied to the latest confirmed snapshot.
class ProfileDraft {
  ProfileDraft(this.topic, LocalBook book, DateTime now)
    : originalName = book.name,
      original = book.preferences,
      name = TextEditingController(text: book.name),
      birth = BirthChoice(book.preferences.birth),
      useBirth = book.preferences.birth != null,
      automatic = book.preferences.automatic,
      phase = book.phaseAt(now),
      initialPhase = book.phaseAt(now),
      time = DurationChoice(book.preferences.minutes),
      level = book.preferences.level,
      reduced = book.preferences.reduced {
    byPhase[phase] = book.preferences.routines.toSet();
  }

  String originalName;
  Preferences original;
  final ProfileTopic topic;
  final TextEditingController name;
  final BirthChoice birth;
  final DurationChoice time;
  bool useBirth, automatic, reduced;
  String phase, initialPhase;
  EnglishLevel? level;
  final byPhase = <String, Set<String>>{};
  Set<String> get routines => byPhase.putIfAbsent(phase, () => <String>{});
  final reactivated = <int>{};

  void dispose() {
    name.dispose();
    time.input.dispose();
  }

  void toggleBirth() {
    useBirth = !useBirth;
    automatic = useBirth;
    if (!useBirth) {
      birth.month = null;
      birth.year = null;
    }
  }

  void updateBirth(DateTime now) {
    automatic = true;
    if (birth.month != null && birth.year != null) {
      phase = birth.read(now).phase(now);
    }
  }

  // After a conflict, keep the user's changes and refresh untouched identity fields.
  void reconcile(LocalBook book, DateTime now) {
    final p = book.preferences;
    if (child) {
      if (name.text.trim() == originalName) name.text = book.name;
      if (!ageChanged(original)) {
        birth.month = p.birth?.month;
        birth.year = p.birth?.year;
        useBirth = p.birth != null;
        automatic = p.automatic;
        phase = book.phaseAt(now);
      }
      initialPhase = book.phaseAt(now);
      byPhase[initialPhase] = p.routines.toSet();
    } else {
      refreshPhase(book, now);
    }
    originalName = book.name;
    original = p;
  }

  bool ageChanged(Preferences p) =>
      useBirth != (p.birth != null) ||
      automatic != p.automatic ||
      useBirth &&
          (birth.month != p.birth?.month || birth.year != p.birth?.year) ||
      phase != initialPhase;

  // A calendar rollover alone never clears the saved routines.
  bool refreshPhase(LocalBook book, DateTime now) {
    final next = book.phaseAt(now);
    if (initialPhase == next) return false;
    final previous = initialPhase;
    initialPhase = next;
    if (topic == ProfileTopic.routines ||
        (topic == ProfileTopic.child &&
            useBirth &&
            automatic &&
            birth.month == book.preferences.birth?.month &&
            birth.year == book.preferences.birth?.year)) {
      phase = next;
      byPhase.putIfAbsent(next, () => byPhase[previous]!.toSet());
    }
    return true;
  }

  bool get child => topic == ProfileTopic.child;
  bool get editsRoutines =>
      topic == ProfileTopic.routines || child && phase != initialPhase;
  String nickname(LocalBook book) => child ? name.text.trim() : book.name;

  bool changed(LocalBook book) {
    final p = book.preferences;
    return switch (topic) {
      ProfileTopic.child => nickname(book) != book.name || ageChanged(p),
      ProfileTopic.time => time.value != p.minutes,
      ProfileTopic.english => level != p.level,
      ProfileTopic.routines => !setEquals(routines, p.routines.toSet()),
      ProfileTopic.personalization => reduced != p.reduced,
      ProfileTopic.paused => p.suspended.any(reactivated.contains),
      ProfileTopic.reset => true,
    };
  }

  Preferences options(LocalBook book, DateTime now) {
    final p = book.preferences;
    if (topic == ProfileTopic.reset) {
      return Preferences(
        birth: p.birth,
        automatic: p.automatic,
        resetAt: now.toUtc(),
      );
    }
    final selectedLevel = topic == ProfileTopic.english ? level : p.level;
    return Preferences(
      birth: child ? (useBirth ? birth.read(now) : null) : p.birth,
      automatic: child ? useBirth && automatic : p.automatic,
      minutes: topic == ProfileTopic.time ? time.value! : p.minutes,
      level: selectedLevel,
      support: selectedLevel == null ? p.support : null,
      reduced: topic == ProfileTopic.personalization ? reduced : p.reduced,
      resetAt: p.resetAt,
      routines: editsRoutines ? routines.toList() : p.routines,
      suspended: topic == ProfileTopic.paused
          ? p.suspended.where((id) => !reactivated.contains(id)).toList()
          : p.suspended,
    );
  }
}
