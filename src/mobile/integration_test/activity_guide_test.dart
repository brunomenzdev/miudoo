import 'package:caderno/catalog.dart';
import 'package:caderno/device.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_notebook.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/main.dart' show notebookTheme;
import 'package:caderno/pt.dart' as pt;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/rehearsal.dart' show FakeDevice;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android pronunciation and variation leave the notebook uncredited',
    (t) async {
      final raw = (await Device.channel.invokeMethod<String>('internalSeed'))!;
      final catalog = Catalog.parse(raw);
      final first = catalog.find(108)!;
      final other = catalog.find(109)!;
      final date = DateTime(2026, 12, 17);
      final book = LocalBook(FakeDevice());
      await book.load();
      await book.profile('Lua', '12-23');
      await book.bookmark(first.id);
      await t.pumpWidget(
        MaterialApp(
          theme: notebookTheme(),
          debugShowCheckedModeBanner: false,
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
      expect(find.text(first.en).hitTestable(), findsOneWidget);
      expect(find.text(first.translation).hitTestable(), findsOneWidget);
      expect(find.text(LocalPt.pronunciation).hitTestable(), findsOneWidget);
      await t.tap(find.text(LocalPt.pronunciation));
      await t.pump();
      // A device without English voice data can immediately reject the request.
      for (
        var i = 0;
        i < 120 && find.text(pt.Pt.playingAudio).evaluate().isNotEmpty;
        i++
      ) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.pumpAndSettle();
      if (find.text(pt.audioError).evaluate().isNotEmpty) {
        debugPrint('Android voice unavailable, verifying recovery.');
        expect(find.text(pt.retry), findsOneWidget);
        expect(find.text(first.en), findsOneWidget);
      } else {
        debugPrint('Android voice completed playback.');
        expect(find.text(LocalPt.replay), findsOneWidget);
      }
      await t.ensureVisible(find.text(LocalPt.vary));
      await t.tap(find.text(LocalPt.vary));
      await t.pumpAndSettle();
      expect(find.text(other.en), findsOneWidget);
      expect(find.text(other.translation), findsOneWidget);
      expect(find.text(LocalPt.pronunciation), findsOneWidget);
      expect(find.text(first.care), findsOneWidget);
      await t.ensureVisible(find.text(LocalPt.beginMoment));
      await t.pumpAndSettle();
      await t.tap(find.text(LocalPt.beginMoment));
      await t.pumpAndSettle();
      expect(find.text(LocalPt.enjoy), findsOneWidget);
      expect(book.events, isEmpty);
      Future<void> tap(String title) async {
        final target = find.text(title);
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await tap(LocalPt.returnToRecord);
      expect(book.events, isEmpty);
      await tap(LocalPt.notYet);
      expect(book.events, isEmpty);
      await tap(LocalPt.beginMoment);
      await tap(LocalPt.returnToRecord);
      await tap(LocalPt.confirm);
      expect(book.events.single.variation, isTrue);
      expect(find.text(LocalPt.experienceTotal(1)), findsOneWidget);
      await tap(LocalPt.dismiss);
      expect(find.text(LocalPt.garden), findsOneWidget);
      expect(book.events, hasLength(1));
    },
  );
}
