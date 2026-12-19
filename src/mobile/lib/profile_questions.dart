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
  const NicknameInput(this.controller, this.changed, {super.key});
  final TextEditingController controller;
  final VoidCallback changed;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    maxLength: 48,
    autocorrect: false,
    enableSuggestions: false,
    decoration: const InputDecoration(
      labelText: LocalPt.name,
      counterText: '',
      prefixIcon: Icon(Icons.spa_outlined),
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
  const BirthInput(this.choice, this.now, this.changed, {super.key});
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
        builder: (context) => SafeArea(
          child: ListView.builder(
            itemCount: count,
            itemBuilder: (context, i) {
              final number = numberAt(i);
              return ListTile(
                title: Text(title(number)),
                selected: number == value,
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
  const TimeInput(this.choice, this.changed, {super.key, this.compact = false});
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
          control(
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
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: const InputDecoration(labelText: LocalPt.minutes),
    onChanged: (_) => changed(),
  );
}

class LevelInput extends StatelessWidget {
  const LevelInput(this.level, this.changed, {super.key});
  final EnglishLevel? level;
  final ValueChanged<EnglishLevel> changed;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final option in EnglishLevel.values) ...[
        control(
          LocalPt.levels[option.index],
          () => changed(option),
          selected: level == option,
        ),
        const SizedBox(height: 8),
      ],
    ],
  );
}
