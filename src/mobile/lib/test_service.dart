import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'catalog.dart';

typedef Validation = ({String raw, DateTime verified});

/// Only the paired local service can renew a catalog, even at the same version.
class TestService {
  TestService(this.readCertificate, {DateTime Function()? clock})
    : now = clock ?? DateTime.now;

  final Future<String?> Function() readCertificate;
  final DateTime Function() now;
  static const port = int.fromEnvironment('MIUDOO_PORT', defaultValue: 17843);

  Future<Json> get(
    String path,
    Map<String, String> query,
    String certificate,
  ) async {
    final context = SecurityContext(withTrustedRoots: false)
      ..setTrustedCertificatesBytes(utf8.encode(certificate));
    final client = HttpClient(context: context)
      ..connectionTimeout = const Duration(seconds: 2)
      ..findProxy = (_) => 'DIRECT';
    try {
      final uri = Uri(
        scheme: 'https',
        host: '127.0.0.1',
        port: port,
        path: path,
        queryParameters: query,
      );
      final request = await client
          .getUrl(uri)
          .timeout(const Duration(seconds: 3));
      request.followRedirects = false;
      final response = await request.close().timeout(
        const Duration(seconds: 3),
      );
      if (response.statusCode != 200) {
        throw HttpException('Service unavailable');
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 3));
      return jsonDecode(body) as Json;
    } finally {
      client.close(force: true);
    }
  }

  Future<Validation?> catalog() async {
    final certificate = await readCertificate();
    if (certificate == null) return null;
    final random = Random.secure();
    final challenge = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final data = await get('/v1/catalog', {
      'challenge': challenge,
    }, certificate);
    final verified = DateTime.fromMillisecondsSinceEpoch(
      data['verified'],
      isUtc: true,
    );
    final local = now().toUtc();
    if (data['challenge'] != challenge ||
        verified.difference(local).abs() > const Duration(minutes: 2)) {
      throw const FormatException('Invalid validation receipt');
    }
    return (
      raw: data['raw'] as String,
      verified: verified.isAfter(local) ? local : verified,
    );
  }
}
