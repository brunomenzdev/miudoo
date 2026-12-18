import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/help_inbox.dart';
import 'package:caderno/test_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/rehearsal.dart';

void main() {
  test('offline ticket is delivered once, survives reload and is routed without child fields', () async {
    final item = Catalog.parse(
      File('android/app/src/debug/assets/internal.json').readAsStringSync(),
    ).find(100)!;
    final storage = FakeDevice();
    String? pem;
    final service = TestService(() async => pem);
    final box = HelpInbox(storage, service);
    await box.load();
    await box.create('content', item);
    await expectLater(box.sync(), throwsA(isA<ServiceFailure>()));
    expect(box.tickets.single['state'], 'queued');
    expect(box.tickets.single.keys.toSet(), {
      'activity',
      'version',
      'receipt',
      'state',
      'category',
    });
    final reopened = HelpInbox(storage, service);
    await reopened.load();
    pem = File('../../.scratch/astra-server/public.pem').readAsStringSync();
    await reopened.sync();
    expect(reopened.tickets.single['state'], 'received');
    await reopened.sync();
    final request = {...reopened.tickets.first}..remove('state');
    for (final invalid in [
      {...request, 'child': 'synthetic'},
      {...request, 'category': 'access'},
      {...request, 'activity': 1},
    ]) {
      await expectLater(
        service.post('/v1/help', invalid),
        throwsA(
          isA<ServiceFailure>().having(
            (e) => e.status,
            'status',
            anyOf(400, 409),
          ),
        ),
      );
    }
    final result = await Process.run('dotnet', [
      '../server/bin/Debug/net8.0/Miudoo.dll',
      'triage',
    ]);
    expect(result.exitCode, 0);
    await reopened.sync();
    expect(reopened.tickets.single['state'], 'editorial');
  });
}
