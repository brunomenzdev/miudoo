import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'catalog.dart';

typedef Validation = ({String raw, DateTime verified});

class ServiceFailure implements Exception {
  const ServiceFailure(this.status, [this.reason]);
  final String? reason;
  final int status;
}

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
    String certificate, {
    Json? payload,
    String? token,
  }) async {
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
          .openUrl(payload == null ? 'GET' : 'POST', uri)
          .timeout(const Duration(seconds: 3));
      request.followRedirects = false;
      if (token != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      if (payload != null) {
        request.headers.contentType = ContentType.json;
        request.add(utf8.encode(jsonEncode(payload)));
      }
      final response = await request.close().timeout(
        const Duration(seconds: 3),
      );
      if (response.statusCode != 200) {
        if (payload != null) {
          String? reason;
          try {
            final raw = await response
                .transform(utf8.decoder)
                .join()
                .timeout(const Duration(seconds: 3));
            reason = (jsonDecode(raw) as Json)['error'] as String?;
          } catch (_) {
            // Preserve the HTTP status even when the error body is absent.
          }
          throw ServiceFailure(response.statusCode, reason);
        }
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

  Future<Json> post(String path, Json payload, {String? token}) async {
    final certificate = await readCertificate();
    if (certificate == null) throw const ServiceFailure(0);
    return get(path, {}, certificate, payload: payload, token: token);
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
