import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/test_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'paired TLS service returns a fresh catalog and rejects invalid challenges',
    () async {
      final pem = File('../../.scratch/astra-server/public.pem')
          .readAsStringSync();
      final service = TestService(() async => pem);
      final response = await service.catalog();
      expect(Catalog.parse(response!.raw).entries, hasLength(32));
      await expectLater(
        service.get('/v1/catalog', {'challenge': 'old'}, pem),
        throwsA(isA<HttpException>()),
      );
      final invalid = TestService(
        () async => pem,
        clock: () => DateTime.utc(2000),
      );
      await expectLater(invalid.catalog(), throwsFormatException);
    },
  );
}
