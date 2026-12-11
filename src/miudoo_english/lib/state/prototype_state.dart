import 'package:flutter/foundation.dart';

import '../content/catalog.dart';
import '../models/learning.dart';

class PrototypeState extends ChangeNotifier {
  PrototypeState({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;
  final DateTime Function() _clock;
  FamilyPhase phase = FamilyPhase.prenatal;
  EnglishLevel englishLevel = EnglishLevel.beginner;
  bool onboarded = false;
  int goal = 2;
  String activeJourneyId = 'before-arrival';
  int xp = 0;
  final Set<String> _completed = {};
  final Map<String, LessonDraft> _drafts = {};
  final Map<String, Set<String>> _reviewDays = {};
  final Set<DateTime> _activeDates = {};
  final List<FamilyExperience> _experiences = [];
  int _nextRecordId = 0;
  int get level => 1 + xp ~/ 75;
  Set<String> get completed => Set.unmodifiable(_completed);
  List<FamilyExperience> get experiences =>
      List.unmodifiable(_experiences.reversed);
  Journey get activeJourney =>
      journeys.firstWhere((j) => j.id == activeJourneyId);
  int get activeDays => _activeDates.length;
  int get activeWeeks => _activeDates.map(_weekStart).toSet().length;
  int get longestWeeklySequence {
    final weeks = _activeDates.map(_weekStart).toSet().toList()..sort();
    var longest = 0;
    var current = 0;
    DateTime? previous;
    for (final week in weeks) {
      current = previous != null && week.difference(previous).inDays == 7
          ? current + 1
          : 1;
      if (current > longest) longest = current;
      previous = week;
    }
    return longest;
  }

  int get weekDays =>
      _activeDates.where((d) => _weekStart(d) == _weekStart(_clock())).length;
  List<Lesson> get pendingApplications => journeys
      .expand((j) => j.lessons)
      .where(
        (l) =>
            _completed.contains(l.id) &&
            !_experiences.any((e) => e.lessonId == l.id),
      )
      .toList();
  Lesson get nextLesson => activeJourney.lessons.firstWhere(
    (l) => !_completed.contains(l.id),
    orElse: () => activeJourney.lessons.first,
  );
  LessonDraft draft(String id) => _drafts.putIfAbsent(id, LessonDraft.new);
  bool isComplete(String id) => _completed.contains(id);

  static DateTime _day(DateTime date) =>
      DateTime(date.year, date.month, date.day);
  static DateTime _weekStart(DateTime date) =>
      _day(date).subtract(Duration(days: date.weekday - 1));

  void configure({
    FamilyPhase? familyPhase,
    EnglishLevel? level,
    int? weeklyGoal,
  }) {
    if (weeklyGoal != null && (weeklyGoal < 1 || weeklyGoal > 7)) {
      throw ArgumentError.value(weeklyGoal, 'weeklyGoal');
    }
    if (familyPhase != null) phase = familyPhase;
    if (level != null) englishLevel = level;
    if (weeklyGoal != null) goal = weeklyGoal;
    notifyListeners();
  }

  void finishOnboarding() {
    activeJourneyId = phase == FamilyPhase.prenatal
        ? 'before-arrival'
        : 'first-conversations';
    onboarded = true;
    notifyListeners();
  }

  void activateJourney(String id) {
    if (!journeys.any((j) => j.id == id)) throw ArgumentError.value(id, 'id');
    activeJourneyId = id;
    notifyListeners();
  }

  void startLesson(String id) {
    lessonById(id);
    if (isComplete(id)) _drafts[id] = LessonDraft();
    notifyListeners();
  }

  void checkpointLesson() => notifyListeners();

  /// Reward a completed learning attempt only after both exercises are correct.
  /// Reviews earn at most once per lesson/day; first completion is idempotent.
  int completeLesson(String id) {
    final lesson = lessonById(id);
    final attempt = draft(id);
    if (attempt.step < 4 ||
        !attempt.choiceChecked ||
        attempt.choice != lesson.correctIndex ||
        !attempt.recallChecked ||
        normalizeAnswer(attempt.recall) != normalizeAnswer(lesson.answer)) {
      throw StateError('Both exercises must be completed correctly.');
    }
    final today = _day(_clock());
    final dayKey = today.toIso8601String();
    final reviewDates = _reviewDays.putIfAbsent(id, () => {});
    var reward = 0;
    if (_completed.add(id)) {
      reward = 25;
      reviewDates.add(dayKey);
    } else if (reviewDates.add(dayKey)) {
      reward = 5;
    }
    xp += reward;
    _activeDates.add(today);
    notifyListeners();
    return reward;
  }

  FamilyExperience recordExperience(
    String lessonId,
    ExperienceKind kind,
    String note,
  ) {
    if (!_completed.contains(lessonId))
      throw StateError('Learn the lesson before recording its application.');
    if (phase == FamilyPhase.prenatal && kind == ExperienceKind.withChild) {
      throw StateError('Prenatal applications are rehearsals.');
    }
    final record = FamilyExperience(
      id: _nextRecordId++,
      lessonId: lessonId,
      kind: kind,
      phase: phase,
      createdAt: _clock(),
      note: note.trim(),
    );
    _experiences.add(record);
    notifyListeners();
    return record;
  }

  void removeExperience(int id) {
    _experiences.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}
