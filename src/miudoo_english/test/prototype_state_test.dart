import 'package:flutter_test/flutter_test.dart';
import 'package:miudoo_english/content/catalog.dart';
import 'package:miudoo_english/models/learning.dart';
import 'package:miudoo_english/state/prototype_state.dart';

void solve(PrototypeState state, String id) {
  final lesson = lessonById(id);
  final attempt = state.draft(id);
  attempt.step = 4;
  attempt.choice = lesson.correctIndex;
  attempt.choiceChecked = true;
  attempt.recall = lesson.answer;
  attempt.recallChecked = true;
}

void main() {
  test('Prenatal recommendation and English support are independent', () {
    final state = PrototypeState();
    state.configure(
      familyPhase: FamilyPhase.prenatal,
      level: EnglishLevel.confident,
    );
    state.finishOnboarding();
    expect(state.activeJourneyId, 'before-arrival');
    expect(state.englishLevel, EnglishLevel.confident);
    state.configure(familyPhase: FamilyPhase.infant);
    expect(state.englishLevel, EnglishLevel.confident);
    expect(state.completed, isEmpty);
  });

  test('Opening or partially solving a lesson cannot grant XP', () {
    final state = PrototypeState();
    state.startLesson('hello');
    expect(state.xp, 0);
    expect(() => state.completeLesson('hello'), throwsStateError);
    solve(state, 'hello');
    state.draft('hello').recall = 'incorrect';
    expect(() => state.completeLesson('hello'), throwsStateError);
    state.draft('hello').recall = "I'm here";
    state.draft('hello').choice = 0;
    expect(() => state.completeLesson('hello'), throwsStateError);
    expect(state.completed, isEmpty);
  });

  test('Learning and family records remain independent, including removal', () {
    final state = PrototypeState();
    solve(state, 'hello');
    expect(state.completeLesson('hello'), 25);
    expect(state.experiences, isEmpty);
    expect(state.pendingApplications.map((l) => l.id), contains('hello'));
    final record = state.recordExperience(
      'hello',
      ExperienceKind.rehearsal,
      'Ensaio fictício',
    );
    expect(state.xp, 25);
    expect(state.pendingApplications, isEmpty);
    state.removeExperience(record.id);
    expect(state.xp, 25);
    expect(state.completed, contains('hello'));
    expect(state.pendingApplications.map((l) => l.id), contains('hello'));
  });

  test('Applications require learning, and prenatal records cannot involve a child', () {
    final state = PrototypeState();
    expect(
      () => state.recordExperience('hello', ExperienceKind.rehearsal, ''),
      throwsStateError,
    );
    solve(state, 'hello');
    state.completeLesson('hello');
    expect(
      () => state.recordExperience('hello', ExperienceKind.withChild, ''),
      throwsStateError,
    );
    expect(state.experiences, isEmpty);
    state.configure(familyPhase: FamilyPhase.newborn);
    final record = state.recordExperience(
      'hello',
      ExperienceKind.withChild,
      '',
    );
    state.configure(familyPhase: FamilyPhase.prenatal);
    expect(record.phase, FamilyPhase.newborn);
  });

  test('XP is idempotent on first completion and capped per review day', () {
    var now = DateTime(2026, 12, 10);
    final state = PrototypeState(clock: () => now);
    solve(state, 'hello');
    expect(state.completeLesson('hello'), 25);
    expect(state.completeLesson('hello'), 0);
    state.startLesson('hello');
    solve(state, 'hello');
    expect(state.completeLesson('hello'), 0);
    now = now.add(const Duration(days: 1));
    state.startLesson('hello');
    solve(state, 'hello');
    expect(state.completeLesson('hello'), 5);
    expect(state.completeLesson('hello'), 0);
    expect(state.xp, 30);
    expect(state.activeDays, 2);
  });

  test('Breaks preserve XP, achievements and cumulative weeks', () {
    var now = DateTime(2026, 12, 10);
    final state = PrototypeState(clock: () => now);
    solve(state, 'hello');
    state.completeLesson('hello');
    state.recordExperience('hello', ExperienceKind.rehearsal, '');
    now = now.add(const Duration(days: 60));
    expect(state.weekDays, 0);
    expect(state.activeWeeks, 1);
    expect(state.activeDays, 1);
    expect(state.xp, 25);
    expect(state.experiences, hasLength(1));
    solve(state, 'invitation');
    state.completeLesson('invitation');
    expect(state.activeWeeks, 2);
  });

  test('Drafts resume and goal input is bounded', () {
    final state = PrototypeState();
    state.startLesson('hello');
    state.draft('hello').step = 3;
    state.draft('hello').recall = 'I am';
    state.startLesson('hello');
    expect(state.draft('hello').step, 3);
    expect(state.draft('hello').recall, 'I am');
    expect(() => state.configure(weeklyGoal: 0), throwsArgumentError);
    expect(() => state.configure(weeklyGoal: 8), throwsArgumentError);
  });

  test('The longest weekly sequence survives a later absence', () {
    var now = DateTime(2026, 12, 10);
    final state = PrototypeState(clock: () => now);
    for (var week = 0; week < 3; week++) {
      state.startLesson('hello');
      solve(state, 'hello');
      state.completeLesson('hello');
      now = now.add(const Duration(days: 7));
    }
    expect(state.longestWeeklySequence, 3);
    now = now.add(const Duration(days: 60));
    state.startLesson('hello');
    solve(state, 'hello');
    state.completeLesson('hello');
    expect(state.longestWeeklySequence, 3);
    expect(state.activeWeeks, 4);
  });

  test('Answer validation accepts punctuation and rejects unrelated text', () {
    expect(normalizeAnswer(' I’m here. '), normalizeAnswer("I'm here"));
    expect(normalizeAnswer('I am here.'), normalizeAnswer("I'm here"));
    expect(normalizeAnswer('hello   again!'), normalizeAnswer('Hello again'));
    expect(normalizeAnswer("not I'm here"), isNot(normalizeAnswer("I'm here")));
  });
}
