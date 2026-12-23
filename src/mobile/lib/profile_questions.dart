import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'field.dart';
import 'local_pt.dart';
import 'preferences.dart';

class DurationChoice {
  DurationChoice(int? initial)
    : selected = initial,
      input = TextEditingController() {
    if (initial != null && !presets.contains(initial) && initial != 0) {
      selected = custom;
      input.text = initial.toString();
    }
  }
  static const presets = [5, 15, 30];
  static const custom = -1;
  final TextEditingController input;
  int? selected;
  int? get value {
    if (selected != custom) return selected;
    final n = int.tryParse(input.text);
    return n != null && n > 0 && n <= 2147483647 ? n : null;
  }
}

class NicknameInput extends StatelessWidget {
  const NicknameInput(this.controller, this.changed, {super.key, this.submit});
  final VoidCallback? submit;
  final TextEditingController controller;
  final VoidCallback changed;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    maxLength: 48,
    autocorrect: false,
    enableSuggestions: false,
    cursorColor: submit == null ? null : green,
    onSubmitted: submit == null ? null : (_) => submit!(),
    decoration: InputDecoration(
      labelText: LocalPt.name,
      counterText: '',
      prefixIcon: const Icon(Icons.chat_bubble_outline),
    ),
    onChanged: (_) => changed(),
  );
}

class BirthChoice {
  BirthChoice(BirthMonth? birth) : month = birth?.month, year = birth?.year;
  int? month, year;
  BirthMonth read(DateTime now) => BirthMonth.parse(
    '${month.toString().padLeft(2, "0")}/${year.toString().padLeft(4, "0")}',
    now,
  );
}

class BirthInput extends StatelessWidget {
  const BirthInput(
    this.choice,
    this.now,
    this.changed, {
    super.key,
    this.showCheck = false,
  });
  final bool showCheck;
  final BirthChoice choice;
  final DateTime now;
  final VoidCallback changed;
  @override
  Widget build(BuildContext context) {
    Widget picker(
      String label,
      int? value,
      int Function(int) numberAt,
      int count,
      String Function(int) title,
      ValueChanged<int> select,
    ) => control(value == null ? label : '$label · ${title(value)}', () async {
      final selected = await showModalBottomSheet<int>(
        context: context,
        useSafeArea: true,
        sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
            ? AnimationStyle.noAnimation
            : null,
        builder: (context) => SafeArea(
          child: ListView.builder(
            itemCount: count,
            itemBuilder: (context, i) {
              final number = numberAt(i);
              return ListTile(
                title: Text(title(number)),
                selected: number == value,
                trailing: showCheck && number == value
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.pop(context, number),
              );
            },
          ),
        ),
      );
      if (context.mounted && selected != null) {
        select(selected);
        changed();
      }
    }, selected: value != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        picker(
          LocalPt.month,
          choice.month,
          (i) => i + 1,
          12,
          (n) => LocalPt.months[n - 1],
          (n) => choice.month = n,
        ),
        gap,
        picker(
          LocalPt.year,
          choice.year,
          (i) => now.year - i,
          now.year,
          (n) => n.toString(),
          (n) => choice.year = n,
        ),
      ],
    );
  }
}

class TimeInput extends StatelessWidget {
  const TimeInput(
    this.choice,
    this.changed, {
    super.key,
    this.compact = false,
    this.submit,
  });
  final VoidCallback? submit;
  final bool compact;
  final DurationChoice choice;
  final VoidCallback changed;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (compact && choice.selected == DurationChoice.custom) ...[
        minutesField(),
        control(LocalPt.otherTime, () {
          FocusScope.of(context).unfocus();
          choice.selected = null;
          changed();
        }),
      ] else
        for (final n in [
          ...DurationChoice.presets,
          DurationChoice.custom,
          0,
        ]) ...[
          _choice(
            context,
            compact,
            switch (n) {
              0 => LocalPt.any,
              DurationChoice.custom => LocalPt.custom,
              _ => LocalPt.duration(n),
            },
            () {
              FocusScope.of(context).unfocus();
              choice.selected = n;
              changed();
            },
            selected: choice.selected == n,
          ),
          if (n == DurationChoice.custom && choice.selected == n)
            minutesField(),
          const SizedBox(height: 8),
        ],
    ],
  );
  Widget minutesField() => TextField(
    controller: choice.input,
    autofocus: compact,
    onSubmitted: submit == null ? null : (_) => submit!(),
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: const InputDecoration(labelText: LocalPt.minutes),
    onChanged: (_) => changed(),
  );
}

class LevelInput extends StatelessWidget {
  const LevelInput(
    this.level,
    this.changed, {
    super.key,
    this.onboarding = false,
  });
  final bool onboarding;
  final EnglishLevel? level;
  final ValueChanged<EnglishLevel> changed;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final option in EnglishLevel.values) ...[
        _choice(
          context,
          onboarding,
          LocalPt.levels[option.index],
          () => changed(option),
          selected: level == option,
        ),
        const SizedBox(height: 8),
      ],
    ],
  );
}

Widget _choice(
  BuildContext context,
  bool onboarding,
  String title,
  VoidCallback select, {
  required bool selected,
}) {
  if (!onboarding) return control(title, select, selected: selected);
  return choiceRow(context, title, select, selected: selected);
}

Widget choiceRow(
  BuildContext context,
  String title,
  VoidCallback select, {
  required bool selected,
  bool multiple = false,
  Widget? art,
  String? detail,
}) {
  final still = MediaQuery.disableAnimationsOf(context);
  final large = multiple && MediaQuery.textScalerOf(context).scale(16) > 22;
  return MergeSemantics(
    child: Semantics(
      selected: multiple ? null : selected,
      checked: multiple ? selected : null,
      inMutuallyExclusiveGroup: !multiple,
      child: TextButton(
        onPressed: () {
          if (!still && (multiple || !selected)) {
            HapticFeedback.selectionClick();
          }
          select();
        },
        style:
            TextButton.styleFrom(
              animationDuration: still
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              enableFeedback: !still,
              splashFactory: NoSplash.splashFactory,
              foregroundColor: green,
              backgroundColor: selected
                  ? const Color(0xffdde5cd)
                  : const Color(0xfffffdf5),
              minimumSize: const Size(48, 52),
              padding: EdgeInsets.symmetric(
                horizontal: large ? 8 : 16,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ).copyWith(
              side: WidgetStateProperty.resolveWith(
                (states) =>
                    states.contains(WidgetState.focused) ||
                        states.contains(WidgetState.pressed)
                    ? const BorderSide(
                        color: ink,
                        width: 2,
                        strokeAlign: BorderSide.strokeAlignOutside,
                      )
                    : selected
                    ? const BorderSide(color: green, width: 2)
                    : const BorderSide(color: rule),
              ),
            ),
        child: Row(
          children: [
            if (art != null && !large) ...[
              SizedBox(width: 42, child: art),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: large ? 16 : 17,
                      height: 1.25,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                  if (detail != null)
                    Text(
                      detail,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                        color: ink,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              multiple
                  ? (selected
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded)
                  : selected
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              size: 22,
            ),
          ],
        ),
      ),
    ),
  );
}
