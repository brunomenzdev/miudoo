import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:caderno/device.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_notebook.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/main.dart' show notebookTheme;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/rehearsal.dart' show FakeDevice;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('onboarding to first suggestion on Android', (t) async {
    final book = LocalBook(FakeDevice());
    const key = ValueKey('journey');
    await t.pumpWidget(
      MaterialApp(
        theme: notebookTheme(),
        debugShowCheckedModeBanner: false,
        builder: (_, child) => RepaintBoundary(key: key, child: child),
        home: LocalNotebook(
          book: book,
          legacy: const SizedBox(),
          feed: Distribution(
            internal: true,
            cache: FakeDevice(),
            clock: () => DateTime(2026, 12, 17),
            source: () async => null,
            seed: () => Device.channel.invokeMethod<String>('internalSeed'),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    Future<void> capture(int i) async {
      if (!const bool.fromEnvironment('CAPTURE')) return;
      final layer = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
      final image = await layer.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('${Directory.systemTemp.path}/onboard-$i.png')
          .writeAsBytes(data!.buffer.asUint8List());
      image.dispose();
    }

    Future<void> tap(String text) async {
      final target = find.text(text);
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    await capture(1);
    await tap(LocalPt.begin);
    await t.enterText(find.byType(TextField), 'Lua');
    await t.pumpAndSettle();
    await capture(2);
    await tap(LocalPt.next);
    await tap(LocalPt.month);
    await tap(LocalPt.months[3]);
    await tap(LocalPt.year);
    await tap('2026');
    await capture(3);
    await tap(LocalPt.next);
    await tap(LocalPt.custom);
    await t.enterText(find.byType(TextField), '45');
    await t.pumpAndSettle();
    await capture(4);
    await tap(LocalPt.next);
    await tap(LocalPt.levels[1]);
    await capture(5);
    await tap(LocalPt.next);
    await capture(6);
    await tap(LocalPt.finish);
    await capture(7);
    await tap(LocalPt.swap);
    await capture(8);
    await t.tap(find.byTooltip(LocalPt.actions));
    await t.pumpAndSettle();
    await capture(9);
    await tap(LocalPt.previous);
    await tap(LocalPt.read);
    await tap(LocalPt.alreadyDone);
    await tap(LocalPt.today);
    await tap(LocalPt.confirm);
    await tap(LocalPt.back);
    await capture(10);
    expect(book.events, hasLength(1));
    expect(book.preferences.minutes, 45);
    expect(find.text(LocalPt.read), findsOneWidget);
  });
}
