import 'package:material_ui/material_ui.dart';

import '../content/strings.dart';
import '../models/learning.dart';
import '../state/prototype_state.dart';
import '../widgets/editorial.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.state});
  final PrototypeState state;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text(S.profile, maxLines: 2)),
      body: SafeArea(
        child: PageBody(
          children: [
            const EditorialTitle(S.profileTitle),
            Text(S.demoAdult, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text(S.demoFamily),
            const Divider(),
            const Eyebrow(S.individual),
            Text(
              '${S.level(state.level)} · ${state.xp} ${S.xp}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text(S.levelHelp),
            const SizedBox(height: 16),
            Text(S.weekProgress(state.weekDays, state.goal)),
            Text(S.activeDays(state.activeDays)),
            Text(S.activeWeeks(state.activeWeeks)),
            Text(S.longestSequence(state.longestWeeklySequence)),
            const Divider(),
            Text(S.preferences, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            DropdownButtonFormField<FamilyPhase>(
              initialValue: state.phase,
              isExpanded: true,
              decoration: const InputDecoration(labelText: S.phase),
              items: [
                for (final phase in FamilyPhase.values)
                  DropdownMenuItem(
                    value: phase,
                    child: Text(S.phases[phase.index]),
                  ),
              ],
              onChanged: (value) => state.configure(familyPhase: value),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<EnglishLevel>(
              initialValue: state.englishLevel,
              isExpanded: true,
              decoration: const InputDecoration(labelText: S.englishLevel),
              items: [
                for (final level in EnglishLevel.values)
                  DropdownMenuItem(
                    value: level,
                    child: Text(S.levels[level.index]),
                  ),
              ],
              onChanged: (value) => state.configure(level: value),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<int>(
              initialValue: state.goal,
              isExpanded: true,
              decoration: const InputDecoration(labelText: S.goal),
              items: [
                for (final days in [1, 2, 3, 4, 5, 6, 7])
                  DropdownMenuItem(value: days, child: Text(S.goalDays(days))),
              ],
              onChanged: (value) => state.configure(weeklyGoal: value),
            ),
            const SizedBox(height: 12),
            const Text(S.goalHelp),
            const Divider(),
            const Text(S.familyHelp),
            const SizedBox(height: 20),
            const Text(S.localHelp),
            const DraftNotice(expanded: true),
          ],
        ),
      ),
    ),
  );
}
