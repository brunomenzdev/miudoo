import 'package:material_ui/material_ui.dart';

import '../content/strings.dart';
import '../models/learning.dart';
import '../state/prototype_state.dart';
import '../theme/app_theme.dart';
import '../widgets/editorial.dart';

class ApplicationScreen extends StatefulWidget {
  const ApplicationScreen({
    super.key,
    required this.state,
    required this.lesson,
  });
  final PrototypeState state;
  final Lesson lesson;
  @override
  State<ApplicationScreen> createState() => _ApplicationScreenState();
}

class _ApplicationScreenState extends State<ApplicationScreen> {
  bool away = false;
  bool registering = false;
  bool saved = false;
  ExperienceKind? kind;
  final note = TextEditingController();
  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prenatal = widget.state.phase == FamilyPhase.prenatal;
    return Scaffold(
      appBar: AppBar(title: const Text(S.prepare)),
      body: SafeArea(
        child: PageBody(
          children: [
            LivingIllustration(height: 155, growth: saved ? 1 : 0),
            if (saved) ...[
              const EditorialTitle(S.saved, body: S.familyHelp),
              PrimaryAction(S.back, onPressed: () => Navigator.pop(context)),
            ] else if (registering) ...[
              const EditorialTitle(S.recordTitle, body: S.recordBody),
              if (!prenatal)
                SelectionRow(
                  title: S.experienced,
                  selected: kind == ExperienceKind.withChild,
                  onTap: () => setState(() => kind = ExperienceKind.withChild),
                ),
              SelectionRow(
                title: S.rehearsed,
                selected: kind == ExperienceKind.rehearsal,
                onTap: () => setState(() => kind = ExperienceKind.rehearsal),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: note,
                maxLength: 280,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: S.note,
                  helperText: S.noteHelp,
                  helperMaxLines: 3,
                ),
              ),
              PrimaryAction(
                S.save,
                onPressed: kind == null
                    ? null
                    : () {
                        if (saved) return;
                        widget.state.recordExperience(
                          widget.lesson.id,
                          kind!,
                          note.text,
                        );
                        setState(() => saved = true);
                      },
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(S.later),
              ),
            ] else if (away) ...[
              const EditorialTitle(S.putAway, body: S.putAwayBody),
              PrimaryAction(
                S.record,
                onPressed: () => setState(() => registering = true),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(S.later),
              ),
            ] else ...[
              EditorialTitle(
                prenatal ? S.prenatalApplicationTitle : S.applicationTitle,
              ),
              Text(
                widget.lesson.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Text(
                prenatal
                    ? widget.lesson.prenatalApplication
                    : widget.lesson.application,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const Divider(),
              for (final expression in widget.lesson.expressions) ...[
                Text(
                  expression.english,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(expression.translation),
                const SizedBox(height: 16),
              ],
              QuietPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Eyebrow(S.safety),
                    Text(
                      prenatal
                          ? widget.lesson.prenatalApplication
                          : S.safetyBody,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              PrimaryAction(
                S.putAway,
                onPressed: () => setState(() => away = true),
                icon: Icons.arrow_outward,
              ),
              TextButton(
                onPressed: () => setState(() => registering = true),
                child: const Text(S.record),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(S.later),
              ),
            ],
            const SizedBox(height: T.gap),
            const DraftNotice(expanded: true),
          ],
        ),
      ),
    );
  }
}
