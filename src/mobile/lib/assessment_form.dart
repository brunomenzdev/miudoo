import 'package:material_ui/material_ui.dart';

import 'assessment.dart';
import 'field.dart';
import 'local_pt.dart';

Future<Assessment?> editAssessment(BuildContext context, Assessment? value) {
  int? score = value?.score,
      leading = value?.leading,
      participation = value?.participation;
  bool? useful = value?.useful, fun = value?.fun;
  return showDialog<Assessment>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, update) {
        final large = MediaQuery.textScalerOf(context).scale(16) >= 26;
        Widget question(
          String title,
          List<String> labels,
          int? current,
          ValueChanged<int?> change,
        ) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            space,
            line(),
            gap,
            heading(title, large ? 19 : 21),
            gap,
            choices(
              labels,
              current == null ? null : current - 1,
              (index) =>
                  update(() => change(current == index + 1 ? null : index + 1)),
            ),
          ],
        );
        int? valueOf(bool? answer) => answer == null
            ? null
            : answer
            ? 1
            : 2;
        return AlertDialog(
          backgroundColor: paper,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          contentPadding: EdgeInsets.all(large ? 14 : 20),
          scrollable: true,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Focus(
                autofocus: true,
                child: heading(LocalPt.evaluate, large ? 21 : 27),
              ),
              gap,
              const Text(LocalPt.visibility),
              gap,
              const Text(LocalPt.unselect),
              question(
                LocalPt.score,
                const ['1', '2', '3', '4', '5'],
                score,
                (v) => score = v,
              ),
              question(
                LocalPt.leading,
                LocalPt.difficulties,
                leading,
                (v) => leading = v,
              ),
              question(
                LocalPt.participationQuestion,
                const [...LocalPt.difficulties, LocalPt.unknown],
                participation,
                (v) => participation = v,
              ),
              question(
                LocalPt.useful,
                LocalPt.yesNo,
                valueOf(useful),
                (v) => useful = v == null ? null : v == 1,
              ),
              question(
                LocalPt.fun,
                LocalPt.yesNo,
                valueOf(fun),
                (v) => fun = v == null ? null : v == 1,
              ),
              space,
              control(
                LocalPt.saveAssessment,
                () => Navigator.pop(
                  context,
                  Assessment(
                    score: score,
                    leading: leading,
                    participation: participation,
                    useful: useful,
                    fun: fun,
                  ),
                ),
                primary: true,
              ),
              if (value != null)
                control(
                  LocalPt.removeAssessment,
                  () => Navigator.pop(context, const Assessment()),
                ),
              control(LocalPt.cancel, () => Navigator.pop(context)),
            ],
          ),
        );
      },
    ),
  );
}
