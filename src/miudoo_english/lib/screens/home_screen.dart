import 'package:material_ui/material_ui.dart';

import '../content/catalog.dart';
import '../content/strings.dart';
import '../models/learning.dart';
import '../state/prototype_state.dart';
import '../theme/app_theme.dart';
import '../widgets/editorial.dart';
import 'lesson_screen.dart';
import 'application_screen.dart';
import 'profile_screen.dart';

Future<void> openLesson(
  BuildContext context,
  PrototypeState state,
  Lesson lesson,
) async {
  state.startLesson(lesson.id);
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => LessonScreen(state: state, lesson: lesson),
    ),
  );
  state.checkpointLesson();
}

void openApplication(
  BuildContext context,
  PrototypeState state,
  Lesson lesson,
) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ApplicationScreen(state: state, lesson: lesson),
    ),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});
  final PrototypeState state;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const BrandTitle(),
      actions: [
        IconButton(
          tooltip: S.profile,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProfileScreen(state: widget.state),
            ),
          ),
          icon: const Icon(Icons.person_outline),
        ),
        const SizedBox(width: 12),
      ],
    ),
    body: SafeArea(
      child: IndexedStack(
        index: tab,
        children: [
          LearnPage(state: widget.state),
          ExplorePage(state: widget.state),
          GardenPage(
            state: widget.state,
            onLearn: () => setState(() => tab = 0),
          ),
        ],
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: (value) => setState(() => tab = value),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined),
          selectedIcon: Icon(Icons.menu_book),
          label: S.learn,
        ),
        NavigationDestination(
          icon: Icon(Icons.explore_outlined),
          selectedIcon: Icon(Icons.explore),
          label: S.explore,
        ),
        NavigationDestination(
          icon: Icon(Icons.local_florist_outlined),
          selectedIcon: Icon(Icons.local_florist),
          label: S.garden,
        ),
      ],
    ),
  );
}

class LearnPage extends StatelessWidget {
  const LearnPage({super.key, required this.state});
  final PrototypeState state;
  @override
  Widget build(BuildContext context) {
    final journey = state.activeJourney;
    final lesson = state.nextLesson;
    final count = journey.lessons.where((l) => state.isComplete(l.id)).length;
    final complete = state.isComplete(lesson.id);
    return PageBody(
      children: [
        const EditorialTitle(S.learningTitle, body: S.learningBody),
        Row(
          children: [
            const Icon(Icons.auto_awesome_outlined, size: 18, color: T.clay),
            const SizedBox(width: 8),
            Flexible(
              child: Text('${state.xp} ${S.xp}  ·  ${S.level(state.level)}'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(S.weekProgress(state.weekDays, state.goal)),
        const SizedBox(height: 24),
        QuietPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Eyebrow(complete ? S.reviewTitle.toUpperCase() : S.nextLesson),
              Text(
                lesson.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(lesson.objective),
              PrimaryAction(
                complete
                    ? S.repeat
                    : state.draft(lesson.id).step > 0
                    ? S.resume
                    : S.openLesson,
                onPressed: () => openLesson(context, state, lesson),
                icon: Icons.arrow_forward,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Eyebrow(S.yourPath),
        Text(journey.title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        Text(S.completedCount(count, journey.lessons.length)),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: count / journey.lessons.length,
          minHeight: 4,
          semanticsLabel: S.completedCount(count, journey.lessons.length),
          color: T.forest,
          backgroundColor: T.line,
        ),
        const SizedBox(height: 24),
        JourneyChapters(journey: journey, state: state),
        if (state.pendingApplications.isNotEmpty) ...[
          const Divider(),
          const EditorialTitle(S.pending, body: S.pendingBody, large: false),
          for (final pending in state.pendingApplications)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(pending.title),
              subtitle: Text(
                state.phase == FamilyPhase.prenatal ? S.rehearsed : S.prepare,
              ),
              trailing: const Icon(Icons.arrow_forward),
              onTap: () => openApplication(context, state, pending),
            ),
        ],
        if (state.completed.isNotEmpty) ...[
          const Divider(),
          const EditorialTitle(S.reviewTitle, body: S.reviewBody, large: false),
          for (final id in state.completed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history),
              title: Text(lessonById(id).title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openLesson(context, state, lessonById(id)),
            ),
        ],
        const DraftNotice(),
      ],
    );
  }
}

class JourneyChapters extends StatelessWidget {
  const JourneyChapters({
    super.key,
    required this.journey,
    required this.state,
  });
  final Journey journey;
  final PrototypeState state;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (index, chapter) in journey.chapters.indexed)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Eyebrow(S.chapter(index + 1)),
            Text(chapter.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(chapter.subtitle),
            const SizedBox(height: 16),
            for (final (lessonIndex, lesson) in chapter.lessons.indexed)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 44,
                      child: Column(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: state.isComplete(lesson.id)
                                  ? T.forest
                                  : T.sage,
                              shape: BoxShape.circle,
                            ),
                            child: state.isComplete(lesson.id)
                                ? const Icon(
                                    Icons.check,
                                    size: 20,
                                    color: Colors.white,
                                  )
                                : Text(
                                    '${lessonIndex + 1}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                          Expanded(child: Container(width: 1, color: T.line)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => openLesson(context, state, lesson),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(0, 4, 8, 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lesson.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        state.isComplete(lesson.id)
                                            ? S.learned
                                            : lesson.objective,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.chevron_right, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
          ],
        ),
    ],
  );
}

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, required this.state});
  final PrototypeState state;
  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  bool relevantOnly = true;
  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      const EditorialTitle(S.exploreTitle, body: S.exploreBody),
      Wrap(
        spacing: 8,
        children: [
          ChoiceChip(
            label: Text(S.phases[widget.state.phase.index]),
            selected: relevantOnly,
            onSelected: (_) => setState(() => relevantOnly = true),
          ),
          ChoiceChip(
            label: const Text(S.allPhases),
            selected: !relevantOnly,
            onSelected: (_) => setState(() => relevantOnly = false),
          ),
        ],
      ),
      const SizedBox(height: 20),
      for (final journey in journeys.where(
        (j) =>
            !relevantOnly || j.phase == null || j.phase == widget.state.phase,
      )) ...[
        InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  JourneyScreen(journey: journey, state: widget.state),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LivingIllustration(
                  height: 140,
                  growth: journey.phase == null ? 1 : 0,
                ),
                Eyebrow(
                  journey.phase == null
                      ? S.allPhases
                      : S.phases[journey.phase!.index],
                ),
                Text(
                  journey.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text(journey.subtitle),
                const SizedBox(height: 12),
                Text(journey.objective),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Icon(Icons.arrow_forward, color: T.forest),
                ),
              ],
            ),
          ),
        ),
        const Divider(),
      ],
      const DraftNotice(expanded: true),
    ],
  );
}

class JourneyScreen extends StatelessWidget {
  const JourneyScreen({super.key, required this.journey, required this.state});
  final Journey journey;
  final PrototypeState state;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text(S.chapters)),
      body: SafeArea(
        child: PageBody(
          children: [
            LivingIllustration(
              height: 170,
              growth: journey.phase == null ? 1 : 0,
            ),
            EditorialTitle(journey.title, body: journey.subtitle),
            const Eyebrow(S.objective),
            Text(journey.objective),
            const SizedBox(height: 16),
            Text(
              journey.phase == null
                  ? S.allPhases
                  : S.phases[journey.phase!.index],
            ),
            PrimaryAction(
              state.activeJourneyId == journey.id ? S.active : S.activate,
              onPressed: state.activeJourneyId == journey.id
                  ? null
                  : () => state.activateJourney(journey.id),
            ),
            const Divider(),
            JourneyChapters(journey: journey, state: state),
            const DraftNotice(expanded: true),
          ],
        ),
      ),
    ),
  );
}

class GardenPage extends StatelessWidget {
  const GardenPage({super.key, required this.state, required this.onLearn});
  final PrototypeState state;
  final VoidCallback onLearn;
  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      const EditorialTitle(S.gardenTitle, body: S.gardenBody),
      LivingIllustration(growth: state.experiences.length, height: 220),
      Center(
        child: Text(
          S.moments(state.experiences.length),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      const SizedBox(height: 24),
      if (state.experiences.isEmpty) ...[
        const EditorialTitle(
          S.emptyGarden,
          body: S.emptyGardenBody,
          large: false,
        ),
        PrimaryAction(S.toLearn, onPressed: onLearn),
      ] else ...[
        const Eyebrow(S.familyHistory),
        for (final experience in state.experiences) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lessonById(experience.lessonId).title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${S.date(experience.createdAt)} · ${experience.kind == ExperienceKind.rehearsal ? S.rehearsed : S.experienced}',
                    ),
                    Text(S.phases[experience.phase.index]),
                    if (experience.note.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(experience.note),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: S.remove,
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final remove = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text(S.removeTitle),
                      content: const Text(S.removeBody),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text(S.cancel),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text(S.remove),
                        ),
                      ],
                    ),
                  );
                  if (remove == true) state.removeExperience(experience.id);
                },
              ),
            ],
          ),
          const Divider(),
        ],
      ],
      const SizedBox(height: 16),
      Text(S.achievements, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 12),
      _Achievement(
        title: S.firstSeed,
        body: S.firstSeedBody,
        earned: state.experiences.isNotEmpty,
      ),
      _Achievement(
        title: S.growingRoots,
        body: S.growingRootsBody,
        earned: state.experiences.length >= 3,
      ),
      const Divider(),
      const Text(S.familyHelp),
      const DraftNotice(),
    ],
  );
}

class _Achievement extends StatelessWidget {
  const _Achievement({
    required this.title,
    required this.body,
    required this.earned,
  });
  final String title, body;
  final bool earned;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(
      earned ? Icons.verified_outlined : Icons.spa_outlined,
      color: earned ? T.clay : T.muted,
    ),
    title: Text(title),
    subtitle: Text(body),
    trailing: earned ? const Icon(Icons.check, color: T.forest) : null,
  );
}
