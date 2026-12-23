import 'package:material_ui/material_ui.dart';

import 'field.dart';
import 'history_view.dart';
import 'local_pt.dart';
import 'practice.dart';

enum Registration { today, yesterday, calendar }

typedef PracticeDate = ({Registration choice, DateTime day});

Future<PracticeDate?> choosePracticeDate(
  BuildContext context,
  DateTime Function() now, {
  required bool yesterday,
}) async {
  final choice = await showModalBottomSheet<Registration>(
    context: context,
    sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    backgroundColor: paper,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Focus(autofocus: true, child: heading(LocalPt.when, 26)),
            gap,
            for (final (type, title) in [
              (Registration.today, LocalPt.today),
              if (yesterday) (Registration.yesterday, LocalPt.yesterday),
              (Registration.calendar, LocalPt.previousDate),
            ]) ...[line(), control(title, () => Navigator.pop(context, type))],
            gap,
            control(LocalPt.cancel, () => Navigator.pop(context)),
          ],
        ),
      ),
    ),
  );
  if (choice == null || !context.mounted) return null;
  final today = civilDay(now());
  final day = switch (choice) {
    Registration.today => today,
    Registration.yesterday => today.subtract(const Duration(days: 1)),
    Registration.calendar => await pickPracticeDate(context, today),
  };
  return day == null ? null : (choice: choice, day: day);
}

class PracticeConfirmation extends StatelessWidget {
  const PracticeConfirmation({
    super.key,
    required this.date,
    required this.participants,
    required this.confirm,
    required this.cancel,
  });
  final PracticeDate date;
  final List<Widget> participants;
  final ValueChanged<PracticeDate>? confirm;
  final VoidCallback cancel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      gap,
      label(LocalPt.registrationDate(date.day)),
      ...participants,
      space,
      control(
        date.choice == Registration.calendar ? LocalPt.accept : LocalPt.confirm,
        confirm == null ? null : () => confirm!(date),
        primary: true,
      ),
      control(LocalPt.notYet, cancel),
    ],
  );
}
