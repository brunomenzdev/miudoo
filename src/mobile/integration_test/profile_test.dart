import 'dart:io';
import 'dart:ui' as ui;

import 'package:caderno/catalog.dart';
import 'package:caderno/device.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/family_pt.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_notebook.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/main.dart' show notebookTheme;
import 'package:caderno/practice.dart';
import 'package:caderno/preferences.dart';
import 'package:caderno/privacy_pt.dart';
import 'package:caderno/profile_view.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/rehearsal.dart' show FakeDevice;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'local profile edits, recovery and confirmed removal on Android',
    (t) async {
      final raw = (await Device.channel.invokeMethod<String>('internalSeed'))!;
      final now = DateTime(2026, 12, 23);
      final device = FakeDevice();
      final book = LocalBook(device);
      await book.load();
      await book.profile(
        'Lua',
        '12-23',
        options: const Preferences(
          minutes: 5,
          level: EnglishLevel.basic,
          routines: ['Chegada', 'Despedida'],
          suspended: [109],
        ),
      );
      await book.confirm(
        Practice.confirm(
          intent: 'first',
          child: 'local',
          author: 'adult',
          entry: Catalog.parse(raw).find(108)!,
          day: now,
          now: now,
        ),
      );
      const key = ValueKey('profile-screen');
      await t.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: notebookTheme(),
          debugShowCheckedModeBanner: false,
          builder: (_, child) => RepaintBoundary(key: key, child: child),
          home: LocalNotebook(
            book: book,
            legacy: const SizedBox(),
            feed: Distribution(
              cache: FakeDevice(),
              internal: true,
              clock: () => now,
              seed: () async => raw,
              source: () async => null,
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      Future<void> tap(String label) async {
        final f = find.text(label).last;
        if (f.hitTestable().evaluate().isEmpty) {
          await Scrollable.ensureVisible(t.element(f), alignment: .5);
          await t.pumpAndSettle();
        }
        await t.tap(f);
        await t.pumpAndSettle();
      }

      Future<void> shot(String name) async {
        if (!const bool.fromEnvironment('CAPTURE')) return;
        final layer = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
        final image = await layer.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('${Directory.systemTemp.path}/vis11-$name.png')
            .writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      }

      await shot('today');
      await tap(LocalPt.explore);
      await shot('explore');
      await tap(LocalPt.band('24-35'));
      await tap(LocalPt.profile);
      await tap(LocalPt.myEnglish);
      await tap(LocalPt.cancel);
      await tap(LocalPt.explore);
      expect(find.text(LocalPt.visit), findsOneWidget);
      await shot('return');
      await tap(LocalPt.journey);
      await shot('journey');
      await tap(LocalPt.profile);
      await shot('profile');
      await tap(LocalPt.myEnglish);
      await shot('english');
      await tap(LocalPt.levels.last);
      await tap(LocalPt.save);
      expect(book.preferences.level, EnglishLevel.fluent);
      expect(find.byType(ProfileView), findsOneWidget);
      await tap(LocalPt.dailyTime);
      await tap(LocalPt.custom);
      await t.enterText(find.byType(TextField), '47');
      device.unavailable = true;
      await tap(LocalPt.save);
      expect(find.text(LocalPt.uncertainProfile), findsOneWidget);
      device.unavailable = false;
      await tap(LocalPt.retry);
      expect(book.preferences.minutes, 47);
      await tap(LocalPt.editProfile);
      await tap(LocalPt.band('24-35'));
      await tap(LocalPt.band('12-23'));
      await t.enterText(find.byType(TextField), 'Sol');
      await tap(LocalPt.save);
      expect(book.preferences.routines, ['Chegada', 'Despedida']);
      expect(book.events, hasLength(1));
      expect(book.name, 'Sol');
      await tap(LocalPt.pausedCount(1));
      await tap(Catalog.parse(raw).find(109)!.name);
      expect(book.preferences.suspended, [109]);
      await tap(LocalPt.save);
      expect(book.preferences.suspended, isEmpty);
      expect(
        Focus.of(t.element(find.text(LocalPt.manageProfile))).hasFocus,
        isTrue,
      );
      await shot('focus');
      await tap(FamilyPt.localOnly);
      expect(book.offerAccount, isFalse);
      for (final title in [
        PrivacyPt.title,
        LocalPt.reminders,
        LocalPt.help,
        FamilyPt.title,
      ]) {
        await tap(title);
        expect(find.byType(ProfileView), findsNothing);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect(find.byType(ProfileView), findsOneWidget);
      }
      await tap(LocalPt.reset);
      await tap(LocalPt.reset);
      expect(book.preferences.minutes, 0);
      expect(book.events, hasLength(1));
      await tap(LocalPt.clear);
      await tap(LocalPt.cancel);
      expect(book.events, hasLength(1));
      await tap(LocalPt.clear);
      await tap(LocalPt.clear);
      expect(find.text(LocalPt.begin), findsOneWidget);
      expect(book.events, isEmpty);
    },
  );
}
