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

class CatalogCache implements Storage {
  @override
  Future<String?> read() => Device.channel.invokeMethod<String>('readCatalog');
  @override
  Future<void> replace(String? expected, String value) => Device.channel
      .invokeMethod('replaceCatalog', {'expected': expected, 'value': value});
}

Distribution localDistribution() => Distribution(
  cache: CatalogCache(),
  seed: () => rootBundle.loadString('assets/catalog.json'),
  source: () => Device.channel.invokeMethod<String>('readCandidate'),
);
