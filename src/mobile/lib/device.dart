import 'dart:convert';

import 'package:flutter/services.dart';

import 'journal.dart';
import 'distribution.dart';
import 'test_service.dart';

class Device implements Storage {
  Future<bool> permission() async =>
      await channel.invokeMethod<bool>('noticePermission') ?? false;
  Future<Map<String, dynamic>> reminders([
    Map<String, dynamic>? changes,
  ]) async => jsonDecode(
    (await channel.invokeMethod<String>(
      'reminders',
      changes == null ? null : jsonEncode(changes),
    ))!,
  );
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

class FamilyStorage implements Storage {
  @override
  Future<String?> read() => Device.channel.invokeMethod<String>('readFamily');
  @override
  Future<void> replace(String? expected, String value) => Device.channel
      .invokeMethod('replaceFamily', {'expected': expected, 'value': value});
}

class HelpStorage implements Storage {
  @override
  Future<String?> read() => Device.channel.invokeMethod<String>('readHelp');
  @override
  Future<void> replace(String? expected, String value) => Device.channel
      .invokeMethod('replaceHelp', {'expected': expected, 'value': value});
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

class CatalogStage implements Storage {
  @override
  Future<String?> read() => Device.channel.invokeMethod<String>('readStage');
  @override
  Future<void> replace(String? expected, String value) => Device.channel
      .invokeMethod('replaceStage', {'expected': expected, 'value': value});
}

final localService = TestService(
  () => Device.channel.invokeMethod<String>('readService'),
);

Distribution internalDistribution() => Distribution(
  cache: const CatalogCache(internal: true),
  stage: CatalogStage(),
  validateOnline: localService.catalog,
  seed: () => Device.channel.invokeMethod<String>('internalSeed'),
  source: () async => null,
  internal: true,
);

Distribution localDistribution() => Distribution(
  cache: CatalogCache(),
  seed: () => rootBundle.loadString('assets/catalog.json'),
  source: () => Device.channel.invokeMethod<String>('readCandidate'),
);
