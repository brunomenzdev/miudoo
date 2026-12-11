enum FamilyPhase { prenatal, newborn, infant }

enum EnglishLevel { beginner, intermediate, confident }

enum ExperienceKind { rehearsal, withChild }

class Expression {
  const Expression(this.english, this.translation);
  final String english;
  final String translation;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.objective,
    required this.concept,
    required this.expressions,
    required this.question,
    required this.choices,
    required this.correctIndex,
    required this.feedback,
    required this.recallPrompt,
    required this.answer,
    required this.hint,
    required this.application,
    required this.prenatalApplication,
  });
  final String id, title, objective, concept, question, feedback;
  final List<Expression> expressions;
  final List<String> choices;
  final int correctIndex;
  final String recallPrompt, answer, hint, application, prenatalApplication;
}

class Chapter {
  const Chapter(this.title, this.subtitle, this.lessons);
  final String title, subtitle;
  final List<Lesson> lessons;
}

class Journey {
  const Journey({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.objective,
    required this.phase,
    required this.chapters,
  });
  final String id, title, subtitle, objective;
  final FamilyPhase? phase;
  final List<Chapter> chapters;
  List<Lesson> get lessons => chapters.expand((c) => c.lessons).toList();
}

class LessonDraft {
  int step = 0;
  int? choice;
  bool choiceChecked = false;
  String recall = '';
  bool recallChecked = false;
  bool usedHint = false;
}

class FamilyExperience {
  const FamilyExperience({
    required this.id,
    required this.lessonId,
    required this.kind,
    required this.phase,
    required this.createdAt,
    required this.note,
  });
  final int id;
  final String lessonId;
  final ExperienceKind kind;
  final FamilyPhase phase;
  final DateTime createdAt;
  final String note;
}

/// Compare meaning-preserving punctuation/case variants, not arbitrary substrings.
String normalizeAnswer(String value) => value
    .toLowerCase()
    .replaceAll(RegExp('[’‘]'), "'")
    .replaceAll(RegExp(r'\bi am\b'), "i'm")
    .replaceAll(RegExp(r"[^a-z0-9'\s]"), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
