import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miudoo_internal/platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('dev.miudoo.internal/device');
  const store = DeviceStore();
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test(
    'write sends the exact prior snapshot and propagates stale conflicts',
    () async {
      final attempts = <Object?>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'write');
        attempts.add(call.arguments);
        if (attempts.length == 2) throw PlatformException(code: 'stale');
        return null;
      });
      const prior = '{"id":1}';
      await store.write('next', expected: prior);
      await expectLater(
        store.write('other', expected: prior),
        throwsA(
          isA<PlatformException>().having((e) => e.code, 'code', 'stale'),
        ),
      );
      expect(attempts, [
        {'snapshot': 'next', 'expected': prior},
        {'snapshot': 'other', 'expected': prior},
      ]);
    },
  );
  test(
    'distinguishes initial state from read failure and preserves UTF-8',
    () async {
      String? snapshot;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'read') return snapshot;
        expect(call.method, 'write');
        final args = call.arguments as Map;
        expect(args.containsKey('expected'), isTrue);
        expect(args['expected'], snapshot);
        snapshot = args['snapshot'] as String;
        return null;
      });
      expect(await store.read(), isNull);
      const value = '{"routine":"Olá, manhã"}';
      await store.write(value, expected: null);
      expect(await store.read(), value);
      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: call.method);
      });
      await expectLater(store.read(), throwsA(isA<PlatformException>()));
      await expectLater(
        store.write(value, expected: null),
        throwsA(isA<PlatformException>()),
      );
    },
  );

  test(
    'audio can fail, retry and stop without changing the snapshot',
    () async {
      final methods = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        methods.add(call.method);
        if (call.method == 'stop') return null;
        expect(call.arguments, 'Bye-bye!');
        if (methods.length == 1) throw PlatformException(code: 'unavailable');
        return true;
      });
      expect(await store.speak(' '), isFalse);
      expect(await store.speak('Bye-bye!'), isFalse);
      expect(await store.speak('Bye-bye!'), isTrue);
      await store.stop();
      expect(methods, ['speak', 'speak', 'stop']);
    },
  );

  test(
    'missing speech service does not prevent reading instructions',
    () async {
      expect(await store.speak('Hello!'), isFalse);
      await store.stop();
    },
  );
}
