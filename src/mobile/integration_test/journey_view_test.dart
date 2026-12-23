import 'dart:io';
import 'dart:ui' as ui;

import 'package:caderno/catalog.dart';
import 'package:caderno/device.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/journey_view.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_notebook.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/main.dart' show notebookTheme;
import 'package:caderno/practice.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/rehearsal.dart' show FakeDevice;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'internal Journey preserves optional choices, position and credit on Android',
    (t) async {
      final raw = (await Device.channel.invokeMethod<String>('internalSeed'))!;
      final catalog = Catalog.parse(raw);
      final first = catalog.find(108)!;
      final other = catalog.find(109)!;
      final date = DateTime(2026, 12, 17);
      final book = LocalBook(FakeDevice());
      await book.load();
      await book.profile('Lua', '12-23');
      await book.confirm(
        Practice.confirm(
          intent: 'first',
          child: 'local',
          author: 'adult',
          entry: first,
          day: date,
          now: date,
        ),
      );
      const key = ValueKey('journey-screen');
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
              clock: () => date,
              seed: () async => raw,
              source: () async => null,
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      Future<void> tap(String text) async {
        final target = find.text(text).last;
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      Future<void> capture(String name) async {
        if (!const bool.fromEnvironment('CAPTURE')) return;
        final layer = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
        final image = await layer.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('${Directory.systemTemp.path}/vis08-$name.png')
            .writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      }

      await tap(LocalPt.explore);
      await capture('explore');
      await tap(LocalPt.journey);
      expect(find.text(LocalPt.advance(1)), findsOneWidget);
      expect(find.text(LocalPt.anotherOption), findsOneWidget);
      await capture('one');
      await tap(first.journey);
      expect(find.text(first.name), findsNothing);
      await capture('closed');
      await tap(first.journey);
      await tap(other.name);
      expect(book.open, other.id);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(JourneyView), findsOneWidget);
      expect(find.text(other.name).hitTestable(), findsOneWidget);
      expect(book.events, hasLength(1));
      await capture('return');
      await tap(catalog.find(111)!.name);
      await tap(LocalPt.alreadyDone);
      await tap(LocalPt.today);
      await tap(LocalPt.confirm);
      expect(book.summary.garden.flowered(first.journey), isTrue);
      expect(book.events, hasLength(2));
      await tap(LocalPt.journey);
      expect(find.text(LocalPt.finished(first.journey)), findsOneWidget);
      await capture('complete');
      await tap(LocalPt.history);
      expect(book.events, hasLength(2));
      expect(find.text(LocalPt.remove), findsNothing);
      await tap(first.name);
      await tap(LocalPt.reviewActivity);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text(first.name).hitTestable(), findsOneWidget);
      await tap(LocalPt.changeDate);
      await tap('16');
      await tap('OK');
      await tap(LocalPt.confirmChange);
      expect(
        book.events.singleWhere((e) => e.intent == 'first').day,
        DateTime.utc(2026, 12, 16),
      );
      expect(find.text(LocalPt.yesterday), findsOneWidget);
      await tap(LocalPt.remove);
      await tap(LocalPt.cancel);
      expect(book.events, hasLength(2));
      expect(book.summary.garden.flowered(first.journey), isTrue);
    },
  );
}
