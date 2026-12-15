import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miudoo_internal/main.dart';
import 'package:miudoo_internal/notebook.dart';
import 'package:miudoo_internal/catalog.dart';
import 'package:miudoo_internal/journey.dart';

import '../tool/gallery.dart';
import 'journey_test.dart' show Memory;

void main() {
  testWidgets('Selected and disabled controls expose accessible state', (
    tester,
  ) async {
    await tester.pumpWidget(const Notebook(Gallery()));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Direto')),
      matchesSemantics(
        label: 'Direto',
        textDirection: TextDirection.ltr,
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Registrando…')),
      matchesSemantics(
        label: 'Registrando…',
        textDirection: TextDirection.ltr,
        isButton: true,
        hasEnabledState: true,
      ),
    );
  });
  for (final width in [320.0, 390.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('Local selection at $width × $scale', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final memory = Memory();
        await tester.pumpWidget(Notebook(Guide(store: memory)));
        await tester.pumpAndSettle();
        Future<void> tap(String label) async {
          final match = find.text(label).first;
          await tester.ensureVisible(match);
          await tester.pumpAndSettle();
          await tester.tap(match);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        await tap('Brisa');
        expect(find.text('Bom dia, sol'), findsOneWidget);
        await tap('5 min disponíveis');
        await tap('1 min');
        await tap('Ao acordar');
        await tap('Aplicar');
        expect(find.text('1 prática'), findsOneWidget);
        await tap('Ver atividade');
        expect(find.text('1 prática'), findsOneWidget);
        expect(
          find.textContaining('Se houver mais tempo na despedida'),
          findsOneWidget,
        );
        await tap('Expressões');
        await tap('Voltar');
        expect(Journey.decode(memory.raw!).practices, hasLength(1));
        expect(tester.takeException(), isNull);
      });
    }
  }
  testWidgets('Failed save blocks further changes until verified retry', (
    tester,
  ) async {
    final store = Memory()..failBefore = true;
    await tester.pumpWidget(Notebook(Guide(store: store)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Trama'));
    await tester.tap(find.text('Trama'));
    await tester.pumpAndSettle();
    expect(find.text('Tentar de novo'), findsOneWidget);
    store.failBefore = false;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('Onde está a lua?'), findsOneWidget);
  });
  testWidgets('Gallery feedback and golden', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const Notebook(Gallery()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Gallery),
      matchesGoldenFile('goldens/gallery.png'),
    );
    await tester.tap(find.text('Confirmar exemplo'));
    await tester.pump();
    expect(find.text('Experiência vivida'), findsOneWidget);
    await tester.tap(find.text('Tentar de novo'));
    await tester.pump();
    expect(find.text('Exemplo recuperado.'), findsOneWidget);
  });
  testWidgets('Empty catalog keeps recovery separate from no match', (
    tester,
  ) async {
    var reloads = 0;
    await tester.pumpWidget(
      Notebook(
        Guide(
          store: Memory()..raw = Journey.start('Brisa').encode(),
          loadCatalog: () => reloads++ == 0 ? const [] : catalog,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(reloads, 2);
    expect(find.text('Bom dia, sol'), findsOneWidget);
  });
}
