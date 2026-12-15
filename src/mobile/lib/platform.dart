import 'package:flutter/services.dart';

/// Android storage failures must reach the controller for reconciliation.
/// Optional speech always leaves the written instructions available.
class DeviceStore {
  const DeviceStore();

  static const _channel = MethodChannel('dev.miudoo.internal/device');

  Future<String?> read() => _channel.invokeMethod<String>('read');

  Future<void> write(String snapshot, {required String? expected}) =>
      _channel.invokeMethod<void>('write', {
        'snapshot': snapshot,
        'expected': expected,
      });

  Future<bool> speak(String phrase) async {
    if (phrase.trim().isEmpty) return false;
    try {
      return await _channel.invokeMethod<bool>('speak', phrase) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } on PlatformException {
      // The engine may have already shut down during a lifecycle change.
    } on MissingPluginException {
      // No playback is possible on this host.
    }
  }
}
