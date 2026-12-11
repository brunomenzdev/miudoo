import 'package:material_ui/material_ui.dart';

import '../content/strings.dart';
import '../models/learning.dart';
import '../state/prototype_state.dart';
import '../theme/app_theme.dart';
import '../widgets/editorial.dart';
import 'application_screen.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.state, required this.lesson});
  final PrototypeState state;
  final Lesson lesson;
  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final draft = widget.state.draft(widget.lesson.id);
  late final recall = TextEditingController(text: draft.recall);
  bool showSupport = false;
  int? reward;
  bool submitting = false;
  final scroll = ScrollController();
  bool get recallCorrect =>
      normalizeAnswer(draft.recall) == normalizeAnswer(widget.lesson.answer);
  bool get choiceCorrect => draft.choice == widget.lesson.correctIndex;
  @override
  void dispose() {
    recall.dispose();
    scroll.dispose();
    super.dispose();
  }

  void advance([int? nextStep]) {
    FocusScope.of(context).unfocus();
    setState(() => draft.step = nextStep ?? draft.step + 1);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void finish() {
    if (submitting) return;
    submitting = true;
    final earned = widget.state.completeLesson(widget.lesson.id);
    setState(() => reward = earned);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final theme = Theme.of(context).textTheme;
    final completed = reward != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
        leading: IconButton(
          tooltip: S.back,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 688),
            child: SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!completed) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            S.stages[draft.step],
                            style: theme.labelSmall,
                          ),
                        ),
                        Text(
                          S.lessonStep(draft.step + 1, 5),
                          style: theme.bodyMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: (draft.step + 1) / 5,
                      minHeight: 4,
                      semanticsLabel: S.lessonStep(draft.step + 1, 5),
                      color: T.forest,
                      backgroundColor: T.line,
                    ),
                    const SizedBox(height: 24),
                  ],
                  if (!completed && draft.step == 0) ...[
                    const LivingIllustration(height: 165),
                    EditorialTitle(lesson.title),
                    const Eyebrow(S.objective),
                    Text(lesson.objective, style: theme.bodyLarge),
                    const Divider(),
                    const Eyebrow(S.conceptLabel),
                    Text(lesson.concept, style: theme.bodyLarge),
                    PrimaryAction(
                      widget.state.englishLevel == EnglishLevel.confident
                          ? S.verifyKnowledge
                          : S.continueLabel,
                      onPressed: () => advance(
                        widget.state.englishLevel == EnglishLevel.confident
                            ? 2
                            : 1,
                      ),
                      icon: Icons.arrow_forward,
                    ),
                    if (widget.state.englishLevel == EnglishLevel.confident)
                      TextButton(
                        onPressed: () => advance(1),
                        child: const Text(S.reviewExpressions),
                      ),
                  ],
                  if (!completed && draft.step == 1) ...[
                    EditorialTitle(
                      S.expressions,
                      body: switch (widget.state.englishLevel) {
                        EnglishLevel.beginner => S.basicSupport,
                        EnglishLevel.intermediate => S.contextualSupport,
                        EnglishLevel.confident => S.advancedSupport,
                      },
                    ),
                    for (final expression in lesson.expressions) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              expression.english,
                              style: theme.headlineMedium,
                            ),
                            if (widget.state.englishLevel ==
                                    EnglishLevel.beginner ||
                                showSupport) ...[
                              const SizedBox(height: 8),
                              Text(
                                expression.translation,
                                style: theme.bodyLarge,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                    ],
                    if (widget.state.englishLevel != EnglishLevel.beginner)
                      TextButton(
                        onPressed: () =>
                            setState(() => showSupport = !showSupport),
                        child: Text(
                          showSupport ? S.hideSupport : S.showSupport,
                        ),
                      ),
                    PrimaryAction(S.continueLabel, onPressed: advance),
                  ],
                  if (!completed && draft.step == 2) ...[
                    EditorialTitle(lesson.question, large: false),
                    for (final (index, choice) in lesson.choices.indexed)
                      SelectionRow(
                        title: choice,
                        selected: draft.choice == index,
                        onTap: () => setState(() {
                          draft.choice = index;
                          draft.choiceChecked = false;
                        }),
                      ),
                    if (draft.choiceChecked)
                      _Feedback(
                        correct: choiceCorrect,
                        explanation: lesson.feedback,
                      ),
                    if (!draft.choiceChecked)
                      PrimaryAction(
                        S.check,
                        onPressed: draft.choice == null
                            ? null
                            : () => setState(() => draft.choiceChecked = true),
                      )
                    else if (choiceCorrect)
                      PrimaryAction(S.continueLabel, onPressed: advance)
                    else
                      PrimaryAction(
                        S.retry,
                        onPressed: () => setState(() {
                          draft.choiceChecked = false;
                          draft.choice = null;
                        }),
                      ),
                  ],
                  if (!completed && draft.step == 3) ...[
                    const EditorialTitle(S.recallTitle, body: S.recallBody),
                    Text(lesson.recallPrompt, style: theme.titleLarge),
                    const SizedBox(height: 24),
                    TextField(
                      controller: recall,
                      key: const Key('recall-input'),
                      autocorrect: false,
                      enableSuggestions: false,
                      textCapitalization: TextCapitalization.none,
                      decoration: const InputDecoration(
                        labelText: S.answerLabel,
                      ),
                      onChanged: (value) => setState(() {
                        draft.recall = value;
                        draft.recallChecked = false;
                      }),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => setState(() => draft.usedHint = true),
                        child: const Text(S.hint),
                      ),
                    ),
                    if (draft.usedHint)
                      Text(lesson.hint, style: theme.titleMedium),
                    if (draft.recallChecked)
                      _Feedback(
                        correct: recallCorrect,
                        explanation: recallCorrect
                            ? '${lesson.answer}. — ${lesson.expressions.firstWhere((e) => normalizeAnswer(e.english) == normalizeAnswer(lesson.answer)).translation}'
                            : '${lesson.hint} ${S.recallBody}',
                      ),
                    if (!draft.recallChecked)
                      PrimaryAction(
                        S.check,
                        onPressed: draft.recall.trim().isEmpty
                            ? null
                            : () {
                                FocusScope.of(context).unfocus();
                                setState(() => draft.recallChecked = true);
                              },
                      )
                    else if (recallCorrect)
                      PrimaryAction(S.continueLabel, onPressed: advance)
                    else
                      PrimaryAction(
                        S.retry,
                        onPressed: () =>
                            setState(() => draft.recallChecked = false),
                      ),
                  ],
                  if (!completed && draft.step == 4) ...[
                    const LivingIllustration(growth: 1, height: 170),
                    const EditorialTitle(S.completeTitle, body: S.completeBody),
                    for (final expression in lesson.expressions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          '${expression.english}  —  ${expression.translation}',
                          style: theme.bodyLarge,
                        ),
                      ),
                    PrimaryAction(
                      S.finish,
                      onPressed: submitting ? null : finish,
                      icon: Icons.check,
                    ),
                  ],
                  if (completed) ...[
                    const LivingIllustration(growth: 1, height: 185),
                    const EditorialTitle(S.learned, body: S.completeBody),
                    QuietPanel(
                      child: Text(
                        reward! > 0 ? S.reward(reward!) : S.alreadyRewarded,
                        style: theme.titleLarge,
                      ),
                    ),
                    PrimaryAction(
                      S.prepare,
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => ApplicationScreen(
                            state: widget.state,
                            lesson: lesson,
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(S.later),
                    ),
                  ],
                  const DraftNotice(expanded: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.correct, required this.explanation});
  final bool correct;
  final String explanation;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.only(top: 16),
      child: QuietPanel(
        color: correct ? T.sage : const Color(0xFFEEDDD2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  correct ? Icons.check_circle_outline : Icons.info_outline,
                  color: correct ? T.forest : T.error,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    correct ? S.correct : S.incorrect,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(explanation, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    ),
  );
}
