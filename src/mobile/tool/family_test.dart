import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/family.dart';
import 'package:caderno/journal.dart';
import 'package:caderno/test_service.dart';
import 'package:flutter_test/flutter_test.dart';

class Memory implements Storage {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> replace(String? expected, String next) async {
    if (expected != value) throw StateError('Concurrent write');
    value = next;
  }
}

class Loss extends TestService {
  Loss(super.readCertificate, {super.clock});
  String? drop;
  @override
  Future<Json> post(String path, Json payload, {String? token}) async {
    final result = await super.post(path, payload, token: token);
    if (path == drop) {
      drop = null;
      throw const ServiceFailure(0);
    }
    return result;
  }
}

Future<String> identify(FamilyClient client) async {
  await client.load();
  final email = '${operationId().substring(0, 16)}@example.test';
  await client.call('code', {'email': email});
  final process = await Process.start('dotnet', [
    '../server/bin/Debug/net8.0/Miudoo.dll',
    'mailbox',
  ], workingDirectory: Directory.current.path);
  process.stdin.writeln(email);
  await process.stdin.close();
  final code = await process.stdout.transform(systemEncoding.decoder).join();
  if (await process.exitCode != 0) throw StateError('Mailbox unavailable');
  await client.login({
    'email': email,
    'adult': true,
    'authority': true,
    'code': code.trim(),
  });
  return email;
}

void main() {
  test('lost receipts survive client replacement and revocation purges stale grants', () async {
    DateTime? clock;
    final service = Loss(
      () async =>
          File('../../.scratch/astra-server/public.pem').readAsStringSync(),
      clock: () => clock ?? DateTime.now(),
    );
    final entry = Catalog.parse((await service.catalog())!.raw).entries
        .firstWhere((e) => e.id == 100);
    final disk = Memory();
    var owner = FamilyClient(disk, service);
    await identify(owner);
    final remote = FamilyClient(Memory(), service);
    final address = await identify(remote);
    final now = DateTime.now().toUtc();
    service.drop = '/v1/create';
    await expectLater(
      owner.transfer('Jardim', {
        'name': 'Lua',
        'phase': '6-11',
        'events': [
          for (var i = 1; i <= 10; i++)
            {
              'intent': operationId(),
              'activity': entry.id,
              'version': entry.version,
              'recorded': now.toIso8601String(),
              'day': calendarDay(now.subtract(Duration(days: i))),
              'variation': false,
            },
        ],
      }),
      throwsA(isA<ServiceFailure>()),
    );
    owner = FamilyClient(disk, service);
    await owner.load();
    await owner.resumeTransfer();
    expect((await owner.call('list', {})).list('families').length, 1);
    final ref = {'family': owner.currentId};
    final ids = [owner.selected!];
    final invite = await owner.call('invite', {
      ...ref,
      'email': address,
      'children': ids,
      'admin': false,
    });
    await remote.call('reply', {
      ...ref,
      'invite': invite['id'],
      'accept': true,
    });
    await remote.refresh(owner.currentId!);
    await remote.select(ids.single);
    await remote.record(entry, ids);
    service.drop = '/v1/practice';
    await expectLater(remote.sync(), throwsA(isA<ServiceFailure>()));
    final resumed = FamilyClient(remote.storage, service);
    await resumed.load();
    expect(resumed.queue.length, 1);
    await resumed.sync();
    expect(resumed.pending.length, 0);
    await owner.sync();
    expect(owner.snapshot!.list('children').single.list('events').length, 11);
    final validated = DateTime.fromMillisecondsSinceEpoch(
      resumed.snapshot!['validated'],
      isUtc: true,
    );
    clock = validated
        .add(const Duration(hours: 24))
        .subtract(const Duration(microseconds: 1));
    expect(resumed.snapshot != null, isTrue);
    clock = clock.add(const Duration(microseconds: 1));
    expect(resumed.snapshot == null, isTrue);
    clock = validated.subtract(const Duration(seconds: 1));
    expect(resumed.snapshot == null, isTrue);
    clock = null;
    await resumed.record(entry, ids);
    await owner.call('revoke', {
      ...ref,
      'member': owner.snapshot!
          .list('members')
          .singleWhere((m) => !m['mine'])['id'],
    });
    await expectLater(
      resumed.sync(),
      throwsA(isA<ServiceFailure>().having((e) => e.status, 'status', 403)),
    );
    expect(resumed.snapshot == null, isTrue);
    expect(resumed.pending.length, 0);
  });
}
