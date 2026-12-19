import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/family.dart';
import 'package:caderno/daily.dart';
import 'package:caderno/practice.dart';
import 'package:caderno/weekly.dart';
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

Future<String> identify(FamilyClient client, [String? known]) async {
  await client.load();
  final email = known ?? '${operationId().substring(0, 16)}@example.test';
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
  test('paid gate rechecks history after lost receipt, restart, cancellation and refund', () async {
    final service = Loss(
      () async =>
          File('../../.scratch/astra-server/public.pem').readAsStringSync(),
    );
    final entries = Catalog.parse((await service.catalog())!.raw).entries;
    final free = entries.firstWhere((e) => e.id == 100);
    final extra = entries.firstWhere((e) => e.id == 104);
    final disk = Memory();
    final c = FamilyClient(disk, service);
    final address = await identify(c);
    await c.transfer('Bosque', {'name': 'Lua', 'phase': '6-11', 'events': []});
    expect(await c.allow(extra), isFalse);
    final offer = await c.plan();
    expect(offer['canBuy'], true);
    await expectLater(c.purchase(offer, 'lost'), throwsA(isA<IOException>()));
    final reopened = FamilyClient(disk, service);
    await reopened.load();
    expect(reopened.checkingPurchase, isTrue);
    final restored = await reopened.plan(restore: true);
    expect(reopened.checkingPurchase, isFalse);
    expect(restored['active'], true);
    expect(await reopened.allow(extra), isTrue);
    final extraIntent = await reopened.record(extra, [reopened.selected!]);
    SharedHistory latest() =>
        SharedHistory(reopened.snapshot!.list('children').single);
    expect(latest().receipt(extraIntent), isNull);
    await reopened.sync();
    expect(latest().receipt(extraIntent)?.seeds, 8);
    expect(latest().receipt(extraIntent)?.earned, contains(Milestone.together));
    await reopened.simulate(restored, 'cancel');
    expect(await reopened.allow(extra), isTrue);
    final other = FamilyClient(Memory(), service);
    await identify(other, address);
    await other.refresh(reopened.currentId!);
    Json profile(FamilyClient client) =>
        client.snapshot!.list('children').single;
    await other.select(reopened.selected!);
    final day = civilDay(DateTime.now());
    await other.remember(profile(other), Daily(day, shown: free.id));
    await reopened.remember(profile(reopened), Daily(day, shown: extra.id));
    await other.sync();
    await reopened.sync();
    expect(reopened.arrival(profile(reopened), day).shown, free.id);
    expect(profile(reopened)['visitRevision'], 1);
    final refused = await reopened.record(extra, [reopened.selected!]);
    await other.simulate(await other.plan(), 'refund');
    expect(await reopened.allow(extra), isFalse);
    expect(reopened.entitled, isFalse);
    expect(await reopened.allow(free), isTrue);
    expect(
      SharedHistory(reopened.snapshot!.list('children').single)
          .events
          .single
          .activity,
      extra.id,
    );
    await expectLater(
      reopened.record(extra, [reopened.selected!]),
      throwsStateError,
    );
    await reopened.record(free, [reopened.selected!]);
    await expectLater(
      reopened.sync(),
      throwsA(isA<PendingFailure>().having((e) => e.status, 'denied', 403)),
    );
    final recovered = FamilyClient(disk, service);
    await recovered.load();
    expect(recovered.queue.single['event']['activity'], extra.id);
    expect(SharedHistory(profile(recovered)).receipt(refused), isNull);
    expect(
      SharedHistory(profile(recovered)).events.map((e) => e.activity),
      unorderedEquals([free.id, extra.id]),
    );
    await recovered.resolve(separate: false);
    await recovered.sync();
    expect(recovered.pending, isEmpty);
    expect(SharedHistory(profile(recovered)).events.length, 2);
    expect((await c.call('payments', {})).list('payments').length, 1);
    final previous = recovered.currentId!;
    await recovered.logout();
    expect(await disk.read(), '{}');
    final replacement = FamilyClient(disk, service);
    await identify(replacement);
    await replacement.load();
    expect(replacement.signedIn, isTrue);
    expect(replacement.snapshot, isNull);
    expect(replacement.selected, isNull);
    expect(replacement.pending, isEmpty);
    expect((await replacement.call('payments', {})).list('payments'), isEmpty);
    await expectLater(
      replacement.refresh(previous),
      throwsA(isA<ServiceFailure>().having((e) => e.status, 'status', 403)),
    );
  });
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
    final now = service.now();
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
              'recorded': now.toUtc().toIso8601String(),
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
    Json only(FamilyClient c) => c.snapshot!.list('children').single;
    final today = civilDay(now);
    expect(
      Daily.arrive(
        Daily(civilDay(now).subtract(const Duration(days: 1)), shown: entry.id),
        now,
        SharedHistory(only(owner)).events,
      ).prompt,
      ReturnPrompt.none,
    );
    final tomorrow = today.add(const Duration(days: 1));
    await owner.remember(only(owner), Daily(today, shown: entry.id));
    service.drop = '/v1/visit';
    await expectLater(owner.sync(), throwsA(isA<ServiceFailure>()));
    owner = FamilyClient(disk, service);
    await owner.load();
    await owner.sync();
    expect(only(owner)['visitRevision'], 1);
    expect(owner.arrival(only(owner), tomorrow).prompt, ReturnPrompt.yesterday);
    await remote.sync();
    expect(only(remote)['visit'], isNull);
    final remoteIntent = await remote.record(entry, ids);
    service.drop = '/v1/practice';
    await expectLater(remote.sync(), throwsA(isA<ServiceFailure>()));
    final resumed = FamilyClient(remote.storage, service);
    await resumed.load();
    expect(resumed.queue.length, 1);
    await resumed.sync();
    expect(resumed.pending.length, 0);
    await owner.sync();
    expect(owner.snapshot!.list('children').single.list('events').length, 11);
    Json child(FamilyClient client) => client.snapshot!.list('children').single;
    expect(SharedHistory(child(owner)).events.length, 11);
    expect(SharedHistory(child(owner)).receipt(remoteIntent), isNull);
    expect(SharedHistory(child(resumed)).receipt(remoteIntent)?.seeds, 3);
    expect(owner.arrival(only(owner), tomorrow).prompt, ReturnPrompt.none);
    await owner.enqueue('target', {
      'revision': 1,
      'days': 4,
      'week': calendarDay(monday(now)),
    });
    await owner.sync();
    expect(SharedHistory(child(owner)).plan.goal(now), 4);
    final intent = child(resumed)
        .list('events')
        .singleWhere((e) => e['mine'])['intent'];
    await resumed.enqueue('change', {
      'intent': intent,
      'action': 'assess',
      'revision': 1,
      'assessment': {'score': 4, 'leading': 3},
    });
    service.drop = '/v1/change';
    await expectLater(resumed.sync(), throwsA(isA<ServiceFailure>()));
    await resumed.sync();
    await owner.sync();
    Json current(FamilyClient c) =>
        child(c).list('events').singleWhere((e) => e['intent'] == intent);
    expect(current(resumed)['revision'], 2);
    expect(current(resumed)['assessment']['leading'], 3);
    expect(current(owner)['assessment']['leading'], isNull);
    await owner.enqueue('change', {
      'intent': intent,
      'action': 'date',
      'revision': 2,
      'day': calendarDay(now.subtract(const Duration(days: 1))),
    });
    await resumed.enqueue('change', {
      'intent': intent,
      'action': 'delete',
      'revision': 2,
    });
    await owner.sync();
    await expectLater(
      resumed.sync(),
      throwsA(
        isA<ServiceFailure>().having((e) => e.reason, 'reason', 'conflict'),
      ),
    );
    expect(resumed.queue.length, 1);
    await resumed.resolve(separate: false);
    await resumed.enqueue('change', {
      'intent': intent,
      'action': 'delete',
      'revision': 3,
    });
    await resumed.sync();
    await owner.sync();
    expect(SharedHistory(child(owner)).events.length, 10);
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
    final copy = Memory()..value = await resumed.storage.read();
    final opening = FamilyClient(copy, service);
    await opening.load();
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
    await expectLater(
      opening.call('open', ref),
      throwsA(isA<ServiceFailure>().having((e) => e.status, 'status', 403)),
    );
    await opening.load();
    expect(opening.snapshot, isNull);
    expect(opening.pending, isEmpty);
  });
}
