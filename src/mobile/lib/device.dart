import 'package:flutter/services.dart';

import 'journal.dart';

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
