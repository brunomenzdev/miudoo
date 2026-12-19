import 'package:caderno/catalog.dart';
import 'package:caderno/family.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/privacy_page.dart';
import 'package:caderno/privacy_pt.dart';
import 'package:caderno/test_service.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'journal_test.dart' show Memory;

class ConsentClient extends FamilyClient {
  ConsentClient() : super(Memory(), TestService(() async => null));
  final evidence = <Json>[];
  @override
  Future<Json> call(String route, Json body) async {
    const at = '2026-12-18T00:00:00Z';
    if (route == 'sessions') return {'sessions': <Json>[]};
    if (route == 'privacy') {
      return {
        'email': 'test@example.test',
        'declared': at,
        'evidence': evidence,
      };
    }
    if (route == 'export') return {'id': 'synthetic'};
    if (route == 'permission') {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      evidence.add({...body, 'at': at});
      return {'evidence': evidence};
    }
    throw StateError('Unexpected route');
  }
}

void main() {
  testWidgets(
    'AP24 keyboard and semantic labels survive permission changes at 200%',
    (t) async {
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final semantics = t.ensureSemantics();
      try {
        final client = ConsentClient();
        await t.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(2),
                disableAnimations: true,
              ),
              child: PrivacyPage(LocalBook(Memory()), client: client),
            ),
          ),
        );
        await t.pumpAndSettle();
        final start = find.text(PrivacyPt.optional);
        await t.ensureVisible(start);
        await t.pumpAndSettle();
        final target = t
            .widget<TextButton>(
              find.ancestor(of: start, matching: find.byType(TextButton)),
            )
            .focusNode!;
        target.requestFocus();
        await t.pumpAndSettle();
        for (final enabled in [true, false]) {
          await t.sendKeyEvent(LogicalKeyboardKey.enter);
          await t.pumpAndSettle();
          expect(client.evidence.last['enabled'], enabled);
          expect(target.hasFocus, isTrue);
          expect(
            find
                .text(enabled ? PrivacyPt.withdraw : PrivacyPt.optional)
                .hitTestable(),
            findsOneWidget,
          );
        }
        await t.ensureVisible(find.text(PrivacyPt.next));
        await t.pumpAndSettle();
        expect(find.bySemanticsLabel(PrivacyPt.next), findsOneWidget);
        expect(t.getSize(find.text(PrivacyPt.next)).height, greaterThan(48));
        final prepare = find.text(PrivacyPt.prepare);
        await t.ensureVisible(prepare);
        await t.pumpAndSettle();
        await t.tap(prepare);
        await t.pumpAndSettle();
        final report = find.text(PrivacyPt.report);
        expect(report.hitTestable(), findsOneWidget);
        expect(
          t
              .widget<TextButton>(
                find.ancestor(of: report, matching: find.byType(TextButton)),
              )
              .focusNode!
              .hasFocus,
          isTrue,
        );
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox.shrink());
      } finally {
        semantics.dispose();
      }
    },
  );
}
