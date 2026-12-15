import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:miudoo_internal/journey.dart';
import 'package:miudoo_internal/main.dart';
import 'package:miudoo_internal/notebook.dart';
import 'package:miudoo_internal/platform.dart';
import 'package:miudoo_internal/pt.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Manual phase and reading survive storage round trip without progress',
    (tester) async {
      const device = DeviceStore();
      final before = await device.read();
      await tester.pumpWidget(const Notebook(Guide()));
      Future<void> waitFor(String label) async {
        for (int i = 0; i < 50 && find.text(label).evaluate().isEmpty; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(find.text(label), findsWidgets);
      }

      Future<void> tap(String label) async {
        await waitFor(label);
        final target = find.text(label).first;
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      if (before == null) await tap('Brisa');
      if (before == null) await waitFor(Pt.suggested);
      final initial = Journey.decode((await device.read())!);
      await waitFor(Pt.available(initial.minutes));
      final shortRoutine = initial.phase == 'Brisa' ? 'Despedida' : 'Descanso';
      final addRoutine = !initial.routines.contains(shortRoutine);
      await tap(
        find.text(Pt.noMatch).evaluate().isEmpty
            ? Pt.available(initial.minutes)
            : Pt.edit,
      );
      await tap('1 min');
      if (addRoutine) await tap(shortRoutine);
      await tap(Pt.apply);
      await tap(Pt.open);
      await tap('Passo a passo');
      await tap('Expressões');
      await tap(Pt.back);
      await waitFor(Pt.available(1));
      final restored = Journal(device);
      await restored.load();
      expect(restored.value!.minutes, 1);
      expect(restored.value!.practices, initial.practices);
      await tap(Pt.available(1));
      await tap(Pt.duration(initial.minutes));
      if (addRoutine) await tap(shortRoutine);
      await tap(Pt.apply);
      await waitFor(Pt.available(initial.minutes));
      expect(await device.read(), initial.encode());
      await expectLater(
        device.write(
          initial
              .plan(
                minutes: initial.minutes == 5 ? 4 : 5,
                routines: initial.routines,
              )
              .encode(),
          expected: null,
        ),
        throwsA(
          isA<PlatformException>().having((e) => e.code, 'code', 'stale'),
        ),
      );
      expect(await device.read(), initial.encode());
    },
  );
}
