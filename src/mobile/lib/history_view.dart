import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'field.dart';
import 'local_book.dart';
import 'local_pt.dart';
import 'practice.dart';
import 'weekly.dart';
import 'assessment.dart';
import 'assessment_form.dart';

Future<DateTime?> pickPracticeDate(
  BuildContext context,
  DateTime today, {
  DateTime? original,
}) {
  final last = DateTime(today.year, today.month, today.day);
  return showDatePicker(
    context: context,
    initialDate: original == null || original.isAfter(civilDay(today))
        ? last
        : DateTime(original.year, original.month, original.day),
    firstDate: DateTime(1),
    lastDate: last,
    currentDate: last,
  );
}

Future<bool> confirmAction(
  BuildContext context,
  String explanation,
  String action,
) async {
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          content: Text(explanation),
          actions: [
            control(LocalPt.cancel, () => Navigator.pop(context, false)),
            control(action, () => Navigator.pop(context, true)),
          ],
        ),
      ) ??
      false;
}

class HistoryView extends StatelessWidget {
  const HistoryView({
    super.key,
    required this.book,
    required this.now,
    required this.entries,
    required this.open,
    required this.correct,
    required this.assess,
  });
  final LocalBook book;
  final DateTime Function() now;
  final List<Entry> entries;
  final ValueChanged<Entry> open;
  final void Function(Practice, DateTime?) correct;
  final void Function(Practice, Assessment) assess;

  Future<void> change(
    BuildContext context,
    Practice event, {
    bool remove = false,
  }) async {
    final date = remove
        ? null
        : await pickPracticeDate(context, now(), original: event.day);
    if (!context.mounted || !remove && date == null) return;
    final preview = ProgressSummary(
      book.preview(event, date, now()),
      book.plan,
    );
    final yes = await confirmAction(
      context,
      LocalPt.effects(book.summary, preview, date),
      remove ? LocalPt.confirmRemoval : LocalPt.confirmChange,
    );
    if (yes && context.mounted) correct(event, date);
  }

  @override
  Widget build(BuildContext context) {
    final ordered = book.events.toList()
      ..sort((a, b) {
        final date = a.day.compareTo(b.day);
        if (date != 0) return date;
        final recorded = a.recorded.compareTo(b.recorded);
        return recorded != 0 ? recorded : a.intent.compareTo(b.intent);
      });
    final first = <int, Practice>{};
    for (final event in ordered) {
      first.putIfAbsent(event.activity, () => event);
    }
    final byId = {for (final item in entries) item.id: item};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(LocalPt.history),
        gap,
        if (ordered.isEmpty)
          const Text(LocalPt.emptyHistory)
        else ...[
          Text(LocalPt.total(book.summary.garden)),
          gap,
          Text(LocalPt.totals(book.summary)),
          space,
        ],
        for (final event in ordered.reversed) ...[
          line(true),
          gap,
          heading(LocalPt.activity(event, byId[event.activity]?.name), 24),
          gap,
          Text(LocalPt.eventInfo(event, first[event.activity] == event)),
          if (book.ratings[event.intent] case final assessment?)
            Text(LocalPt.answer(assessment)),
          control(
            book.ratings.containsKey(event.intent)
                ? LocalPt.editAssessment
                : LocalPt.evaluate,
            () async {
              final answer = await editAssessment(
                context,
                book.ratings[event.intent],
              );
              if (context.mounted && answer != null) assess(event, answer);
            },
          ),
          if (byId[event.activity] case final item?)
            control(LocalPt.read, () => open(item))
          else
            label(LocalPt.unavailable),
          control(LocalPt.changeDate, () => change(context, event)),
          control(LocalPt.remove, () => change(context, event, remove: true)),
          gap,
        ],
      ],
    );
  }
}
