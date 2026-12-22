import 'package:caderno/local_book.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/onboarding.dart';
import 'package:caderno/onboarding_art.dart';
import 'package:caderno/preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'rehearsal.dart';

void main() {
  final now = DateTime(2026, 4, 10);
  for (final still in [false, true]) {
    testWidgets(
      'one focused step, pending draft and single submission, reduced motion $still',
      (t) async {
        final storage = FakeDevice();
        final book = LocalBook(storage);
        await book.load();
        var saves = 0;
        Preferences? saved;
        const nickname = 'Lua do Mar Azul das Pequenas Descobertas Longas';
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = const Size(320, 600);
        addTearDown(t.view.reset);
        await t.pumpWidget(
          MaterialApp(
            builder: (ctx, child) => MediaQuery(
              data: MediaQuery.of(ctx).copyWith(
                disableAnimations: still,
                textScaler: TextScaler.linear(still ? 2 : 1),
              ),
              child: child!,
            ),
            home: Scaffold(
              body: Onboarding(
                book: book,
                now: () => now,
                account: const SizedBox(),
                save: (name, phase, options) {
                  expect(name, nickname);
                  expect(phase, outside);
                  saves++;
                  saved = options;
                },
              ),
            ),
          ),
        );
        Future<void> tap(String text) async {
          final target = find.text(text);
          await t.ensureVisible(target);
          await t.pumpAndSettle();
          await t.tap(target);
          await t.pumpAndSettle();
        }

        void checkStep(int step, String title) {
          expect(find.bySemanticsLabel(LocalPt.progress(step)), findsOneWidget);
          expect(
            t.getSemantics(find.text(title)),
            isSemantics(isHeader: true, isLiveRegion: true),
          );
          expect(find.byType(OnboardingArt), findsOneWidget);
        }

        checkStep(1, LocalPt.welcome);
        final art = find.descendant(
          of: find.byType(OnboardingArt),
          matching: find.byType(CustomPaint),
        );
        final first = t.widget<CustomPaint>(art).painter;
        await t.pump(const Duration(milliseconds: 250));
        expect(identical(t.widget<CustomPaint>(art).painter, first), still);
        await tap(LocalPt.begin);
        checkStep(2, LocalPt.nickname);
        expect(find.byType(TextField), findsOneWidget);
        await t.showKeyboard(find.byType(TextField));
        t.view.viewInsets = const FakeViewPadding(bottom: 285);
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextField), '  ');
        await tap(LocalPt.next);
        expect(find.text(LocalPt.invalid).hitTestable(), findsOneWidget);
        await t.enterText(find.byType(TextField), nickname);
        expect(
          t.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
          isTrue,
        );
        await t.testTextInput.receiveAction(TextInputAction.done);
        t.view.resetViewInsets();
        await t.pumpAndSettle();
        checkStep(3, LocalPt.born(nickname));
        expect(find.byType(TextField), findsNothing);
        await tap(LocalPt.month);
        await tap(LocalPt.months[4]);
        await tap(LocalPt.year);
        await tap('2026');
        await tap(LocalPt.next);
        expect(find.text(LocalPt.invalidBirth), findsOneWidget);
        await tap(LocalPt.skipBirth);
        checkStep(4, LocalPt.availability);
        await tap(LocalPt.duration(15));
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect(find.text('Mês · Maio'), findsOneWidget);
        await tap(LocalPt.skipBirth);
        await t.ensureVisible(find.text(LocalPt.duration(15)));
        await t.pumpAndSettle();
        expect(
          t.getSemantics(find.text(LocalPt.duration(15))),
          isSemantics(isSelected: true, isButton: true, hasTapAction: true),
        );
        await tap(LocalPt.next);
        checkStep(5, LocalPt.yourEnglish);
        await tap(LocalPt.next);
        expect(find.text(LocalPt.pick), findsOneWidget);
        storage.unavailable = true;
        await tap(LocalPt.levels[2]);
        expect(find.text(LocalPt.draftError), findsOneWidget);
        await tap(LocalPt.next);
        checkStep(6, LocalPt.complete);
        expect(find.text(LocalPt.celebration(nickname)), findsOneWidget);
        await tap(LocalPt.finish);
        expect(saves, 0);
        expect(find.text(LocalPt.draftError), findsOneWidget);
        storage.unavailable = false;
        await t.tap(find.text(LocalPt.finish));
        await t.tap(find.text(LocalPt.finish));
        await t.pumpAndSettle();
        expect(saves, 1);
        expect(saved!.minutes, 15);
        expect(saved!.level, EnglishLevel.intermediate);
        expect(saved!.birth, isNull);
        expect(book.events, isEmpty);
      },
    );
  }
}
