import 'package:caderno/device.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('debug catalog persists separately from the rehearsal', (
    t,
  ) async {
    await t.runAsync(() async {
      final legacy = await const CatalogCache().read();
      final journal = await Device().read();
      final feed = internalDistribution();
      await feed.check();
      expect(feed.entries, hasLength(16));
      const cache = CatalogCache(internal: true);
      final snapshot = await cache.read();
      expect(snapshot, isNotNull);
      await expectLater(
        cache.replace('stale', 'invalid'),
        throwsA(isA<Exception>()),
      );
      final reopened = internalDistribution();
      await reopened.check();
      expect(reopened.entries.map((e) => e.id), feed.entries.map((e) => e.id));
      expect(await cache.read(), snapshot);
      expect(await const CatalogCache().read(), legacy);
      expect(await Device().read(), journal);
    });
  });
}
