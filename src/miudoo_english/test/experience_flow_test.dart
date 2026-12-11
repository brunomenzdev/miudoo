import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miudoo_english/app.dart';
import 'package:miudoo_english/content/strings.dart';
import 'package:miudoo_english/models/learning.dart';
import 'package:miudoo_english/state/prototype_state.dart';

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.pumpAndSettle();
  final target = find.text(text).hitTestable();
  if (target.evaluate().isEmpty) {
    await tester.ensureVisible(find.text(text).first);
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text(text).hitTestable().first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Confident adults can verify knowledge without basic explanation',
    (tester) async {
      final state = PrototypeState()..configure(level: EnglishLevel.confident);
      state.finishOnboarding();
      await tester.pumpWidget(MiudooApp(state: state));
      await tester.pumpAndSettle();
      await tapText(tester, S.openLesson);
      expect(find.text(S.conceptLabel), findsOneWidget);
      await tapText(tester, S.verifyKnowledge);
      expect(state.draft('rehearsal').step, 2);
      expect(state.completed, isEmpty);
      expect(state.xp, 0);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Onboarding adapts prenatal path without authentication', (
    tester,
  ) async {
    final state = PrototypeState();
    await tester.pumpWidget(MiudooApp(state: state));
    await tester.pumpAndSettle();
    await tapText(tester, S.start);
    await tapText(tester, S.phases[0]);
    await tapText(tester, S.continueLabel);
    await tapText(tester, S.levels[2]);
    await tapText(tester, S.continueLabel);
    expect(find.text('Antes de\nvocê chegar'), findsOneWidget);
    await tapText(tester, S.beginJourney);
    expect(state.onboarded, isTrue);
    expect(state.englishLevel, EnglishLevel.confident);
    expect(state.activeJourneyId, 'before-arrival');
    expect(find.text(S.learn), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Wrong answers, resume, learning completion and later recording',
    (tester) async {
      final state = PrototypeState()
        ..configure(familyPhase: FamilyPhase.newborn);
      state.finishOnboarding();
      await tester.pumpWidget(MiudooApp(state: state));
      await tester.pumpAndSettle();
      await tapText(tester, S.openLesson);
      await tapText(tester, S.continueLabel);
      await tapText(tester, S.continueLabel);
      await tapText(tester, 'Goodbye.');
      await tapText(tester, S.check);
      expect(find.text(S.incorrect), findsOneWidget);
      expect(state.xp, 0);
      await tapText(tester, S.retry);
      await tapText(tester, 'I’m here.');
      await tapText(tester, S.check);
      await tapText(tester, S.continueLabel);
      await tester.enterText(find.byKey(const Key('recall-input')), 'wrong');
      await tapText(tester, S.check);
      expect(state.draft('hello').recallChecked, isTrue);
      expect(find.text(S.incorrect), findsOneWidget);
      await tester.tap(find.byTooltip(S.back));
      await tester.pumpAndSettle();
      await tapText(tester, S.resume);
      expect(find.text('wrong'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('recall-input')),
        'I’m here.',
      );
      await tapText(tester, S.check);
      await tapText(tester, S.continueLabel);
      await tapText(tester, S.finish);
      expect(state.xp, 25);
      expect(state.experiences, isEmpty);
      await tapText(tester, S.later);
      expect(state.pendingApplications, hasLength(1));
      await tapText(tester, 'Hello, baby');
      // Completed lessons reopen as review, not as an automatically recorded application.
      await tester.tap(find.byTooltip(S.back));
      await tester.pumpAndSettle();
      final application = find.text(S.prepare).first;
      await tester.ensureVisible(application);
      await tester.tap(application);
      await tester.pumpAndSettle();
      await tapText(tester, S.putAway);
      expect(state.experiences, isEmpty);
      await tapText(tester, S.record);
      await tapText(tester, S.experienced);
      await tapText(tester, S.save);
      expect(state.experiences, hasLength(1));
      expect(state.xp, 25);
      await tapText(tester, S.back);
      await tapText(tester, S.garden);
      expect(find.text(S.firstSeed), findsOneWidget);
      expect(
        find.text(S.experienced),
        findsNothing,
      ); // History includes date and kind together.
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Narrow screen and large text remain usable', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = PrototypeState()..finishOnboarding();
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.7)),
        child: MiudooApp(state: state),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip(S.profile));
    await tester.pumpAndSettle();
    expect(find.text(S.demoAdult), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
