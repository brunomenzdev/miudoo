import 'package:caderno/profile_print.dart';
import 'package:caderno/family_pt.dart';

import 'dart:io';

import 'package:caderno/distribution.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_notebook.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/main.dart' show notebookTheme;
import 'package:caderno/preferences.dart';
import 'package:caderno/profile_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'rehearsal.dart';

void main() {
  testWidgets('the pencil stops immediately and does not restart', (t) async {
    Future<void> show(bool still) => t.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: const Center(child: ProfileIllustration()),
        ),
      ),
    );
    await show(false);
    await t.pump(const Duration(milliseconds: 300));
    expect(t.hasRunningAnimations, isTrue);
    await show(true);
    await t.pump();
    expect(t.hasRunningAnimations, isFalse);
    await show(false);
    await t.pump();
    expect(t.hasRunningAnimations, isFalse);
  });

  for (final width in [320, 360, 390, 430]) {
    for (final scale in [1, 2]) {
      testWidgets('profile labels, long values and focus at $width x $scale', (
        t,
      ) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width.toDouble(), width == 320 ? 600 : 740);
        addTearDown(t.view.reset);
        const name = 'Lua do Mar Azul das Pequenas Descobertas Longas';
        final book = LocalBook(FakeDevice());
        await book.load();
        await book.profile(
          name,
          '12-23',
          options: const Preferences(
            minutes: 47,
            routines: ['Chegada', 'Despedida', 'Descanso'],
            reduced: true,
          ),
        );
        final raw = File('android/app/src/debug/assets/internal.json')
            .readAsStringSync();
        await t.pumpWidget(
          MaterialApp(
            theme: notebookTheme(),
            builder: (_, child) => MediaQuery(
              data: MediaQueryData.fromView(t.view).copyWith(
                textScaler: TextScaler.linear(scale.toDouble()),
                disableAnimations: scale == 2,
              ),
              child: child!,
            ),
            home: LocalNotebook(
              book: book,
              feed: Distribution(
                internal: true,
                clock: () => DateTime.utc(2026, 12, 23),
                cache: FakeDevice(),
                seed: () async => raw,
                source: () async => null,
              ),
              legacy: const SizedBox(),
            ),
          ),
        );
        await t.pumpAndSettle();
        await t.tap(find.byTooltip(LocalPt.settings));
        await t.pumpAndSettle();
        expect(find.byType(ProfileView), findsOneWidget);
        expect(find.text(name), findsOneWidget);
        expect(find.text(LocalPt.reminders), findsNothing);
        expect(find.text(FamilyPt.accountOffer), findsNothing);
        expect(find.text(FamilyPt.title), findsOneWidget);
        expect(find.text(LocalPt.reviewRoutines), findsOneWidget);
        for (final (title, value) in [
          (LocalPt.dailyTime, LocalPt.timePerDay(47)),
          (LocalPt.myEnglish, LocalPt.unsetLevel),
          (LocalPt.routine, 'Chegada, Despedida, Descanso'),
          (LocalPt.customization, LocalPt.reducedMode),
        ]) {
          final row = find.ancestor(
            of: find.text(title),
            matching: find.byType(TextButton),
          );
          await Scrollable.ensureVisible(t.element(row), alignment: .5);
          await t.pumpAndSettle();
          expect(t.getSize(row).height, greaterThanOrEqualTo(48));
          expect(t.getSemantics(row).label, LocalPt.editValue(title, value));
        }
        final trigger = find.ancestor(
          of: find.text(LocalPt.myEnglish),
          matching: find.byType(TextButton),
        );
        await Scrollable.ensureVisible(t.element(trigger), alignment: .5);
        await t.pumpAndSettle();
        await t.tap(trigger);
        await t.pumpAndSettle();
        expect(find.text(LocalPt.levels.first), findsOneWidget);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect(t.widget<TextButton>(trigger).focusNode!.hasFocus, isTrue);
        expect(find.byType(Scaffold), findsOneWidget);
        await t.pumpWidget(const SizedBox());
      });
    }
  }
}
