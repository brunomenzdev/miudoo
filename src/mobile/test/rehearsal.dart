import 'package:flutter/services.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/device.dart';
import 'package:caderno/main.dart';
import 'package:caderno/pt.dart';
import 'package:caderno/journal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class FakeDevice extends Device {
  String? raw;
  bool unavailable = false;
  @override
  Future<bool> speak(String phrase) async => false;
  @override
  Future<String?> read() async => raw;
  @override
  Future<void> replace(String? expected, String value) async {
    if (unavailable || expected != raw) throw StateError('cannot write');
    raw = value;
  }

  Journal get data => Journal.decode(raw!);
}

class Walk {
  final WidgetTester t;
  final device = FakeDevice();
  Walk(this.t);
  final cache = FakeDevice();
  String? candidate;
  DateTime now = DateTime.utc(2026, 12, 15);
  Future<void> launch({bool empty = false}) async {
    final raw = empty
        ? '{"schema":1,"version":1,"mode":"synthetic","entries":[]}'
        : (await t.runAsync(
            () => rootBundle.loadString('assets/catalog.json'),
          ))!;
    final feed = Distribution(
      cache: empty ? FakeDevice() : cache,
      clock: () => now,
      seed: () async => raw,
      source: () async => candidate,
    );
    await t.pumpWidget(
      RepaintBoundary(
        key: const Key('capture'),
        child: Caderno(key: UniqueKey(), device: device, distribution: feed),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(String text) async {
    final target = find.text(text).first;
    await Scrollable.ensureVisible(t.element(target), alignment: 0.45);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  }

  Future<void> start(int i, {bool history = true}) async {
    await launch();
    await tap(phases[i]);
    if (!history) await tap('Sem histórico');
    await tap('Começar');
  }

  Future<void> shorten(int i, {bool none = false}) async {
    await tap(adjust);
    await tap('1 min');
    await tap(moments[i]);
    if (none) {
      await tap(moments[1]);
      await tap(moments[3]);
    }
    await tap('Ver opções');
  }
}

Future<void> journey(WidgetTester t, Future<void> Function(String) shot) async {
  final w = Walk(t);
  await w.launch();
  await shot('01-entry');
  await w.tap('Brisa');
  await w.tap('Começar');
  await shot('02-today');
  await w.tap('Ver atividade');
  await shot('03-reading');
  await w.tap(supports[1]);
  await shot('04-steps');
  await w.tap(supports[2]);
  await shot('19-expressions');
  await w.tap('Ouvir');
  await shot('05-audio');
  expect(find.text(audioError), findsOneWidget);
  await w.tap(retry);
  await w.tap(adjust);
  await w.tap('1 min');
  await w.tap(moments[0]);
  await shot('06-change');
  await w.tap('Ver opções');
  await shot('07-short');
  await w.tap('Ver atividade');
  await w.tap('Voltar à escolha anterior');
  await shot('08-return');
  expect(w.device.data.count(2), 1);
  await w.tap('Trocar');
  await w.tap('Ver atividade');
  await w.tap(again);
  await shot('09-confirm');
  await w.tap(confirm);
  await shot('10-recorded');
  await w.tap(summary);
  await shot('11-summary');
  expect(
    find.text('2 práticas · 1 repetição · 1 de 2 capítulos'),
    findsOneWidget,
  );
  await w.launch();
  expect(w.device.data.count(2), 2);
  await w.tap(adjust);
  await w.tap(moments[1]);
  await w.tap(moments[3]);
  await w.tap('Ver opções');
  await shot('12-none');
  await w.tap(explore);
  await shot('13-visit');
  await w.tap('Casa quieta');
  await shot('14-condition');
  await w.tap(origin);
  await w.tap(later);
  await shot('15-defer');
  expect(w.device.data.count(2), 2);
  final s = Walk(t);
  await s.start(1);
  await shot('16-story');
  await s.tap('Ver atividade');
  await s.launch();
  await shot('17-resume');
  await s.tap('Retomar Onde está a lua?');
  await s.tap('Ouvir');
  await s.shorten(2);
  await s.tap('Ver atividade');
  await shot('18-rest');
  await s.tap('Voltar à escolha anterior');
  expect(s.device.data.selection, 4);
  expect(s.device.data.count(6), 1);
  await s.tap(cancel);
  expect(s.device.data.selection, isNull);
}
