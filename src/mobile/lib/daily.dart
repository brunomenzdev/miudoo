import 'catalog.dart';
import 'practice.dart';
import 'suggestion.dart';

enum ReturnPrompt { none, yesterday, planning }

enum ReturnAnswer {
  completed,
  declined,
  skipped,
  continued,
  reviewed,
  replanned,
}

class Daily {
  const Daily(
    this.day, {
    this.shown,
    this.previous,
    this.prompt = ReturnPrompt.none,
    this.answer,
    this.moment = const Moment(),
    this.undo,
    this.undoId,
  });
  final DateTime day;
  final int? shown, previous, undoId;
  final ReturnPrompt prompt;
  final ReturnAnswer? answer;
  final Moment moment;
  final Moment? undo;

  static Daily arrive(Daily? last, DateTime now, List<Practice> events) {
    final day = civilDay(now);
    if (last == null) return Daily(day);
    final days = day.difference(last.day).inDays;
    final yesterday = day.subtract(const Duration(days: 1));
    if (days == 0) {
      if (last.prompt == ReturnPrompt.yesterday &&
          events.any(
            (e) => e.day == yesterday && e.activity == last.previous,
          )) {
        return last.respond(ReturnAnswer.completed);
      }
      return last;
    }
    if (days >= 7) {
      return Daily(day, prompt: ReturnPrompt.planning, previous: last.shown);
    }
    if (days != 1) return Daily(day);
    final unknown =
        last.shown != null &&
        !events.any((e) => e.day == last.day && e.activity == last.shown);
    return Daily(
      day,
      previous: last.shown,
      prompt: unknown ? ReturnPrompt.yesterday : ReturnPrompt.none,
    );
  }

  Daily respond(ReturnAnswer choice) => Daily(
    day,
    shown: shown,
    previous: previous,
    answer: choice,
    moment: moment,
  );
  Daily show(int? id) => Daily(
    day,
    shown: id,
    previous: previous,
    prompt: prompt,
    answer: answer,
    moment: moment,
    undo: undo,
    undoId: undoId,
  );
  Daily adjust(Moment next) => Daily(
    day,
    previous: previous,
    answer: answer,
    moment: next,
    undo: moment,
    undoId: shown,
  );
  Daily restore() => Daily(
    day,
    previous: previous,
    answer: answer,
    moment: undo ?? const Moment(),
    shown: undoId,
  );
  Json toJson() => {
    'day': day.toIso8601String(),
    'shown': ?shown,
    'previous': ?previous,
    'prompt': prompt.name,
    'answer': ?answer?.name,
    'moment': moment.toJson(),
    'undo': ?undo?.toJson(),
    'undoId': ?undoId,
  };
  factory Daily.decode(Json data) {
    final result = Daily(
      DateTime.parse(data['day']),
      shown: data['shown'],
      previous: data['previous'],
      prompt: ReturnPrompt.values.byName(data['prompt']),
      answer: data['answer'] == null
          ? null
          : ReturnAnswer.values.byName(data['answer']),
      moment: Moment.decode(data['moment']),
      undo: data['undo'] == null ? null : Moment.decode(data['undo']),
      undoId: data['undoId'],
    );
    if (result.day != civilDay(result.day)) {
      throw const FormatException('Invalid visit date');
    }
    return result;
  }
}
