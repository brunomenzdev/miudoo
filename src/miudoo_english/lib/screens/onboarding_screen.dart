import 'package:material_ui/material_ui.dart';

import '../content/catalog.dart';
import '../content/strings.dart';
import '../models/learning.dart';
import '../state/prototype_state.dart';
import '../widgets/editorial.dart';
import '../theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.state});
  final PrototypeState state;
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int step = 0;
  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Scaffold(
      appBar: AppBar(
        leading: step > 0
            ? IconButton(
                tooltip: S.back,
                onPressed: () => setState(() => step--),
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        title: const BrandTitle(),
      ),
      body: SafeArea(
        child: PageBody(
          children: [
            if (step == 0) ...[
              const LivingIllustration(height: 240),
              const EditorialTitle(S.welcomeTitle, body: S.welcomeBody),
              PrimaryAction(
                S.start,
                onPressed: () => setState(() => step = 1),
                icon: Icons.arrow_forward,
              ),
              const SizedBox(height: 16),
              const Text(S.noAccount),
            ],
            if (step == 1) ...[
              const Eyebrow('01 / 03'),
              const EditorialTitle(S.phaseTitle, body: S.phaseBody),
              for (final phase in FamilyPhase.values)
                SelectionRow(
                  title: S.phases[phase.index],
                  subtitle: S.phaseDetails[phase.index],
                  selected: state.phase == phase,
                  onTap: () => state.configure(familyPhase: phase),
                ),
              PrimaryAction(
                S.continueLabel,
                onPressed: () => setState(() => step = 2),
              ),
            ],
            if (step == 2) ...[
              const Eyebrow('02 / 03'),
              const EditorialTitle(S.levelTitle, body: S.levelBody),
              for (final level in EnglishLevel.values)
                SelectionRow(
                  title: S.levels[level.index],
                  subtitle: S.levelDetails[level.index],
                  selected: state.englishLevel == level,
                  onTap: () => state.configure(level: level),
                ),
              PrimaryAction(
                S.continueLabel,
                onPressed: () => setState(() => step = 3),
              ),
            ],
            if (step == 3) ...[
              const Eyebrow('03 / 03'),
              const LivingIllustration(height: 155),
              const EditorialTitle(S.recommendation, body: S.recommendedBody),
              QuietPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Eyebrow(S.yourPath),
                    Text(
                      (state.phase == FamilyPhase.prenatal
                              ? journeys[1]
                              : journeys[0])
                          .title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 16),
                    Text(S.phases[state.phase.index]),
                    Text(S.levels[state.englishLevel.index]),
                  ],
                ),
              ),
              PrimaryAction(
                S.beginJourney,
                onPressed: state.finishOnboarding,
                icon: Icons.arrow_forward,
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
