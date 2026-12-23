import 'dart:convert';

import 'package:caderno/assessment.dart';
import 'package:caderno/practice.dart';
import 'package:caderno/profile_draft.dart';
import 'package:caderno/profile_form.dart';

import 'local_book_test.dart' show LostResponse;

import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/explore_view.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_notebook.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/main.dart' show notebookTheme;
import 'package:caderno/preferences.dart';
import 'package:caderno/profile_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'rehearsal.dart';

void main() {
  final raw = File('android/app/src/debug/assets/internal.json')
      .readAsStringSync();
  late FakeDevice storage;
  late LocalBook book;
  late DateTime now;
  const original = Preferences(
    minutes: 10,
    support: Support.expressions,
    routines: ['Chegada', 'Despedida'],
    suspended: [108, 109],
  );
  Future<void> launch(
    WidgetTester t, {
    Preferences preferences = original,
    FakeDevice? device,
  }) async {
    now = DateTime.utc(2026, 12, 23);
    storage = device ?? FakeDevice();
    book = LocalBook(storage);
    await book.load();
    await book.profile('Lua', '12-23', options: preferences);
    await t.pumpWidget(
      MaterialApp(
        theme: notebookTheme(),
        home: LocalNotebook(
          book: book,
          feed: Distribution(
            internal: true,
            seed: () async => raw,
            cache: FakeDevice(),
            clock: () => now,
            source: () async => null,
          ),
          legacy: const SizedBox(),
        ),
      ),
    );
    await t.pumpAndSettle();
    await tap(t, LocalPt.profile);
    expect(find.byType(ProfileView), findsOneWidget);
  }

  testWidgets(
    'Explore keeps a temporary band until the effective phase changes',
    (t) async {
      await launch(
        t,
        preferences: const Preferences(minutes: 5, level: EnglishLevel.basic),
      );
      await tap(t, LocalPt.explore);
      await tap(t, LocalPt.band('24-35'));
      Future<void> check([String expected = '24-35']) async {
        await tap(t, LocalPt.explore);
        expect(find.text(LocalPt.profileSaved), findsNothing);
        expect(t.widget<ExploreView>(find.byType(ExploreView)).band, expected);
        await tap(t, LocalPt.profile);
      }

      await tap(t, LocalPt.profile);
      for (final steps in [
        [LocalPt.myEnglish, LocalPt.cancel],
        [LocalPt.myEnglish, LocalPt.save],
        [
          LocalPt.dailyTime,
          LocalPt.duration(15),
          LocalPt.duration(5),
          LocalPt.save,
        ],
        [
          LocalPt.dailyTime,
          LocalPt.duration(15),
          LocalPt.cancel,
          LocalPt.discard,
        ],
        [LocalPt.dailyTime, LocalPt.duration(15), LocalPt.save],
        [LocalPt.myEnglish, LocalPt.levels.last, LocalPt.save],
      ]) {
        for (final step in steps) {
          await tap(t, step);
        }
        await check();
      }
      await tap(t, LocalPt.editProfile);
      await t.enterText(find.byType(TextField), 'Sol');
      await tap(t, LocalPt.save);
      await check();
      await tap(t, LocalPt.dailyTime);
      await tap(t, LocalPt.duration(30));
      final other = LocalBook(storage);
      await other.load();
      await other.profile(
        'Sol',
        '12-23',
        options: const Preferences(minutes: 5),
      );
      await tap(t, LocalPt.save);
      expect(find.text(LocalPt.profileConflict), findsOneWidget);
      await tap(t, LocalPt.save);
      await check();
      await tap(t, LocalPt.editProfile);
      await tap(t, LocalPt.band('6-11'));
      await tap(t, LocalPt.save);
      await check('6-11');
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'focus returns to pauses or the management heading after reactivation',
    (t) async {
      await launch(t);
      for (final id in [108, 109]) {
        await tap(t, LocalPt.pausedCount(book.preferences.suspended.length));
        await tap(t, Catalog.parse(raw).find(id)!.name);
        expect(book.preferences.suspended, contains(id));
        await tap(t, LocalPt.save);
        final target = find.text(
          id == 108 ? LocalPt.pausedCount(1) : LocalPt.manageProfile,
        );
        expect(
          Focus.of(t.element(target)).hasFocus,
          isTrue,
          reason: 'after $id: ${FocusManager.instance.primaryFocus}',
        );
      }
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'routine selections are staged, keyboard accessible and scoped to available entries',
    (t) async {
      final semantics = t.ensureSemantics();
      await launch(
        t,
        preferences: const Preferences(
          routines: ['Chegada', 'Despedida', 'Descanso'],
          suspended: [108, 112],
        ),
      );
      await tap(t, LocalPt.routine);
      final arrival = find.text('Chegada');
      expect(
        t.getSemantics(arrival),
        matchesSemantics(
          label: 'Chegada',
          hasCheckedState: true,
          hasFocusAction: true,
          isChecked: true,
          hasTapAction: true,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
        ),
      );
      semantics.dispose();
      Focus.of(t.element(arrival)).requestFocus();
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pumpAndSettle();
      await tap(t, 'Descanso');
      expect(book.preferences.routines, hasLength(3));
      await tap(t, LocalPt.save);
      expect(book.preferences.routines, ['Despedida']);
      await tap(t, LocalPt.routine);
      await tap(t, 'Despedida');
      await tap(t, LocalPt.save);
      expect(book.preferences.routines, isEmpty);
      await tap(t, LocalPt.pausedCount(2));
      expect(find.text(Catalog.parse(raw).find(112)!.name), findsNothing);
      expect(find.text(LocalPt.unavailablePaused), findsOneWidget);
      await tap(t, Catalog.parse(raw).find(108)!.name);
      await tap(t, LocalPt.save);
      expect(book.preferences.suspended, [112]);
      now = now.add(const Duration(days: 8));
      await tap(t, LocalPt.routine);
      expect(find.text(LocalPt.noRoutines), findsOneWidget);
      await tap(t, LocalPt.cancel);
      await tap(t, LocalPt.pausedCount(1));
      expect(find.text(LocalPt.unavailablePaused), findsOneWidget);
      await tap(t, LocalPt.save);
      expect(book.preferences.suspended, [112]);
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'top back protects edits and local removal recovers from failed writes',
    (t) async {
      await launch(t);
      await tap(t, LocalPt.customization);
      await tap(t, LocalPt.reduced);
      await t.tap(find.byTooltip(LocalPt.back));
      await t.pumpAndSettle();
      await tap(t, LocalPt.discard);
      expect(book.preferences.reduced, isFalse);
      await tap(t, LocalPt.clear);
      expect(
        Focus.of(t.element(find.text(LocalPt.clearTitle))).hasFocus,
        isTrue,
      );
      expect(find.text(LocalPt.irreversible), findsOneWidget);
      storage.unavailable = true;
      await tap(t, LocalPt.clear);
      expect(book.ready, isTrue);
      expect(find.text(LocalPt.error), findsOneWidget);
      storage.unavailable = false;
      await tap(t, LocalPt.retry);
      expect(find.text(LocalPt.begin), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'normalized no-ops preserve the exact revision, visit and legacy support',
    (t) async {
      await launch(t);
      final before = storage.raw;
      expect(book.visit, isNotNull);
      for (final steps in [
        [LocalPt.dailyTime],
        [
          LocalPt.dailyTime,
          LocalPt.otherTime,
          LocalPt.duration(5),
          LocalPt.custom,
        ],
        [LocalPt.routine, 'Chegada', 'Chegada'],
        [LocalPt.myEnglish],
        [LocalPt.customization, LocalPt.reduced, LocalPt.reduced],
        [
          LocalPt.editProfile,
          LocalPt.band('24-35'),
          LocalPt.band('36-47'),
          LocalPt.band('12-23'),
        ],
      ]) {
        for (final step in steps) {
          await tap(t, step);
        }
        if (steps.first == LocalPt.editProfile) {
          await t.enterText(find.byType(TextField), ' Lua ');
        }
        await tap(t, LocalPt.save);
        expect(storage.raw, before);
        expect(find.text(LocalPt.profileSaved), findsNothing);
        expect(find.byType(ProfileForm), findsNothing);
      }
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'temporary phases restore choices, confirmed change applies only the final group',
    (t) async {
      await launch(t);
      await tap(t, LocalPt.editProfile);
      await tap(t, LocalPt.band('24-35'));
      await tap(t, 'Descanso');
      await tap(t, LocalPt.band('36-47'));
      await tap(t, LocalPt.band('12-23'));
      await t.enterText(find.byType(TextField), 'Sol');
      await tap(t, LocalPt.save);
      expect(book.name, 'Sol');
      expect(book.preferences.toJson(), original.toJson());
      expect(book.visit, isNull);
      await tap(t, LocalPt.editProfile);
      await tap(t, LocalPt.band('24-35'));
      await tap(t, 'Brincadeira');
      await tap(t, LocalPt.band('6-11'));
      await tap(t, LocalPt.band('24-35'));
      await tap(t, LocalPt.save);
      expect(book.preferences.routines, ['Brincadeira']);
      expect(book.preferences.suspended, [108, 109]);
      await tap(t, LocalPt.today);
      expect(book.visit!.shown, isNotNull);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'birth removal, reinsertion and calendar rollover keep prior routines',
    (t) async {
      await launch(
        t,
        preferences: Preferences(
          automatic: true,
          birth: BirthMonth.parse('01/2025', DateTime.utc(2026, 12)),
          routines: original.routines,
        ),
      );
      final draft = ProfileDraft(ProfileTopic.child, book, now);
      addTearDown(draft.dispose);
      draft.toggleBirth();
      draft.phase = '36-47';
      draft.toggleBirth();
      draft.birth
        ..year = 2025
        ..month = 1;
      draft.updateBirth(now);
      expect(draft.changed(book), isFalse);
      expect(draft.routines, original.routines.toSet());
      await tap(t, LocalPt.editProfile);
      await t.enterText(find.byType(TextField), 'Sol');
      now = DateTime.utc(2027, 1, 1);
      await tap(t, LocalPt.save);
      expect(find.text(LocalPt.calendarChanged), findsOneWidget);
      await tap(t, LocalPt.save);
      expect(book.phase, '24-35');
      expect(book.preferences.routines, original.routines);
      expect(find.text(LocalPt.reviewRoutines), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets('back, discard and invalid duration do not write', (t) async {
    await launch(t);
    final before = storage.raw;
    await tap(t, LocalPt.dailyTime);
    for (final invalid in ['', '0', '2147483648']) {
      await t.enterText(find.byType(TextField), invalid);
      await tap(t, LocalPt.save);
      expect(find.text(LocalPt.invalidMinutes), findsOneWidget);
    }
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await tap(t, LocalPt.cancel);
    expect(find.text('2147483648'), findsOneWidget);
    await tap(t, LocalPt.cancel);
    await tap(t, LocalPt.discard);
    await tap(t, LocalPt.myEnglish);
    await tap(t, LocalPt.levels.last);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await tap(t, LocalPt.discard);
    expect(storage.raw, before);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets(
    'lost response blocks duplicate submit and dismissal until readback',
    (t) async {
      final device = LostResponse();
      await launch(t, device: device);
      final revision = jsonDecode(storage.raw!)['revision'] as int;
      await tap(t, LocalPt.dailyTime);
      await t.enterText(find.byType(TextField), '47');
      device.fail = true;
      final button = find.text(LocalPt.save);
      await t.ensureVisible(button);
      await t.pumpAndSettle();
      await t.tap(button);
      await t.tap(button);
      await t.pumpAndSettle();
      expect(find.text(LocalPt.uncertainProfile), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tap(t, LocalPt.retry);
      expect(find.text('47'), findsOneWidget);
      expect(book.preferences.minutes, 10);
      expect(find.text(LocalPt.cancel), findsNothing);
      device.unreadable = false;
      await tap(t, LocalPt.retry);
      expect(jsonDecode(storage.raw!)['revision'], revision + 1);
      expect(book.preferences.minutes, 47);
      expect(find.text(LocalPt.profileSaved), findsOneWidget);
      final reopened = LocalBook(device);
      await reopened.load();
      expect(reopened.preferences.support, Support.expressions);
      expect(reopened.preferences.minutes, 47);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'conflict reloads and requires explicit review before applying topic',
    (t) async {
      await launch(t);
      await tap(t, LocalPt.dailyTime);
      await t.enterText(find.byType(TextField), '75');
      final other = LocalBook(storage);
      await other.load();
      await other.profile(
        'Sol',
        '6-11',
        options: const Preferences(minutes: 30, reduced: true),
      );
      final newer = storage.raw;
      await tap(t, LocalPt.save);
      expect(find.text(LocalPt.profileConflict), findsOneWidget);
      expect(find.text('75'), findsOneWidget);
      expect(storage.raw, newer);
      await tap(t, LocalPt.save);
      expect(book.name, 'Sol');
      expect(book.phase, '6-11');
      expect(book.preferences.minutes, 75);
      expect(book.preferences.reduced, isTrue);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'editing a nickname on conflict preserves newer automatic birth and routines',
    (t) async {
      await launch(t);
      await tap(t, LocalPt.editProfile);
      await t.enterText(find.byType(TextField), 'Sol');
      final other = LocalBook(storage);
      await other.load();
      final options = Preferences(
        birth: BirthMonth.parse('06/2026', now),
        automatic: true,
        routines: const ['Descanso'],
      );
      await other.profile('Lua', '6-11', options: options);
      await tap(t, LocalPt.save);
      expect(find.text(LocalPt.profileConflict), findsOneWidget);
      await tap(t, LocalPt.save);
      expect(book.name, 'Sol');
      expect(book.preferences.toJson(), options.toJson());
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'signals follow eligible days and reset retains practices, assessments and progress',
    (t) async {
      await launch(t);
      final row = Catalog.parse(raw).find(108)!;
      for (final i in [1, 0]) {
        final event = Practice.confirm(
          intent: 'day-$i',
          child: 'local',
          author: 'adult',
          entry: row,
          day: now.subtract(Duration(days: i)),
          now: now,
        );
        await book.confirm(event);
        await book.assess(book.events.last, const Assessment(score: 4));
      }
      final seeds = book.summary.garden.seeds;
      await tap(t, LocalPt.customization);
      expect(find.text(LocalPt.signals), findsOneWidget);
      await tap(t, LocalPt.reduced);
      expect(find.text(LocalPt.signals), findsNothing);
      await tap(t, LocalPt.save);
      expect(book.preferences.reduced, isTrue);
      await tap(t, LocalPt.reset);
      await tap(t, LocalPt.reset);
      await tap(t, LocalPt.customization);
      expect(find.text(LocalPt.signals), findsNothing);
      expect(book.ratings, hasLength(2));
      expect(book.events, hasLength(2));
      expect(book.summary.garden.seeds, seeds);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'multiple bands can be discarded and a new edit clears old feedback',
    (t) async {
      await launch(t);
      final before = storage.raw;
      await tap(t, LocalPt.editProfile);
      for (final band in ['24-35', '6-11', '36-47']) {
        await tap(t, LocalPt.band(band));
      }
      await tap(t, LocalPt.cancel);
      await tap(t, LocalPt.discard);
      expect(storage.raw, before);
      await tap(t, LocalPt.dailyTime);
      await tap(t, LocalPt.otherTime);
      await tap(t, LocalPt.any);
      await tap(t, LocalPt.save);
      expect(book.preferences.minutes, 0);
      expect(find.text(LocalPt.profileSaved), findsOneWidget);
      await tap(t, LocalPt.myEnglish);
      expect(find.text(LocalPt.profileSaved), findsNothing);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets('reset and personal pauses remain explicit, scoped actions', (
    t,
  ) async {
    await launch(t);
    await tap(t, LocalPt.pausedCount(2));
    await tap(t, Catalog.parse(raw).find(108)!.name);
    await tap(t, LocalPt.save);
    expect(book.preferences.suspended, [109]);
    await tap(t, LocalPt.myEnglish);
    await tap(t, LocalPt.levels.last);
    await tap(t, LocalPt.save);
    expect(book.preferences.support, Support.direct);
    await tap(t, LocalPt.reset);
    await tap(t, LocalPt.cancel);
    expect(book.preferences.suspended, [109]);
    await tap(t, LocalPt.reset);
    await tap(t, LocalPt.reset);
    expect(book.preferences.toJson(), Preferences(resetAt: now).toJson());
    expect(book.name, 'Lua');
    await t.pumpWidget(const SizedBox());
  });
}

Future<void> tap(WidgetTester t, String text) async {
  final f = find.text(text).last;
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}
