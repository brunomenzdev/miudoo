import 'package:flutter/services.dart';

import 'journal.dart';
import 'distribution.dart';

class Device implements Storage {
  static const channel = MethodChannel('caderno');
  @override
  Future<String?> read() => channel.invokeMethod<String>('read');
  @override
  Future<void> replace(String? expected, String value) =>
      channel.invokeMethod('replace', {'expected': expected, 'value': value});
  Future<bool> speak(String phrase) async {
    try {
      return await channel.invokeMethod<bool>('speak', phrase) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await channel.invokeMethod('stop');
    } on MissingPluginException {
      return;
    }
  }
}

class BookStorage implements Storage {
  @override
  Future<String?> read() => Device.channel.invokeMethod<String>('readBook');
  @override
  Future<void> replace(String? expected, String value) => Device.channel
      .invokeMethod('replaceBook', {'expected': expected, 'value': value});
}

class CatalogCache implements Storage {
  const CatalogCache({this.internal = false});
  final bool internal;
  @override
  Future<String?> read() => Device.channel.invokeMethod<String>(
    internal ? 'readInternal' : 'readCatalog',
  );
  @override
  Future<void> replace(String? expected, String value) =>
      Device.channel.invokeMethod(
        internal ? 'replaceInternal' : 'replaceCatalog',
        {'expected': expected, 'value': value},
      );
}

Distribution internalDistribution() => Distribution(
  cache: const CatalogCache(internal: true),
  seed: () => Device.channel.invokeMethod<String>('internalSeed'),
  source: () async => null,
  internal: true,
);

Distribution localDistribution() => Distribution(
  cache: CatalogCache(),
  seed: () => rootBundle.loadString('assets/catalog.json'),
  source: () => Device.channel.invokeMethod<String>('readCandidate'),
);
