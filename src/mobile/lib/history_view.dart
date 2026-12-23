import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'field.dart';
import 'diary.dart';
import 'history_window.dart';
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

Future<bool> confirmCorrection(
  BuildContext context,
  ProgressSummary before,
  ProgressSummary after,
  DateTime? date,
) async {
  final remove = date == null;
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: paper,
          scrollable: true,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          title: heading(LocalPt.correctionTitle(date), 22),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(LocalPt.recalculation),
              gap,
              Text(LocalPt.beforeCorrection(before)),
              const SizedBox(height: 8),
              label(LocalPt.afterCorrection(after)),
              gap,
              Text(LocalPt.totals(after)),
              gap,
              Text(LocalPt.changedAwards(before, after)),
            ],
          ),
          actions: [
            control(LocalPt.cancel, () => Navigator.pop(context, false)),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: remove ? rust : green,
                minimumSize: const Size(48, 48),
              ),
              icon: Icon(remove ? Icons.delete_outline : Icons.event_available),
              label: Text(
                remove ? LocalPt.confirmRemoval : LocalPt.confirmChange,
              ),
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ) ??
      false;
}

class HistoryView extends StatelessWidget {
  const HistoryView({
    super.key,
    required this.book,
    required this.reading,
    required this.explore,
    required this.now,
    required this.entries,
    required this.open,
    required this.correct,
    required this.assess,
  });
  final LocalBook book;
  final DiaryReading reading;
  final VoidCallback explore;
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
    if (!context.mounted ||
        !book.events.contains(event) ||
        !remove && date == null) {
      return;
    }
    final preview = ProgressSummary(
      book.preview(event, date, now()),
      book.plan,
    );
    final yes = await confirmCorrection(context, book.summary, preview, date);
    if (yes && context.mounted && book.events.contains(event)) {
      correct(event, date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = now();
    final data = HistoryWindow(book.events, book.plan, today, HistorySpan.all);
    final byId = {
      for (final item in entries)
        if (item.available) item.id: item,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DiaryHeader(empty: data.rows.isEmpty, explore: explore),
        if (data.rows.isNotEmpty) ...[
          DiarySummary(book.summary),
          DiaryTimeline(
            reading: reading,
            rows: data.rows.reversed.toList(),
            now: today,
            row: (event) {
              final item = byId[event.activity];
              final rating = book.ratings[event.intent];
              return DiaryEntry(
                event: event,
                first: data.first.contains(event.intent),
                item: item,
                reading: reading,
                assessment: rating,
                read: item == null ? null : () => open(item),
                assess: event.author != 'adult'
                    ? null
                    : () async {
                        final answer = await editAssessment(context, rating);
                        if (context.mounted &&
                            answer != null &&
                            book.events.contains(event)) {
                          assess(event, answer);
                        }
                      },
                correct: (remove) => change(context, event, remove: remove),
              );
            },
          ),
        ],
      ],
    );
  }
}
