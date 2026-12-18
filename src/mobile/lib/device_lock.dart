import 'package:material_ui/material_ui.dart';

import 'device.dart';
import 'field.dart';
import 'local_pt.dart';
import 'privacy_pt.dart';

class DeviceLock extends StatefulWidget {
  const DeviceLock({super.key, required this.child});
  final Widget child;
  @override
  State<DeviceLock> createState() => DeviceLockState();
}

class LockScope extends InheritedNotifier<ValueNotifier<int>> {
  const LockScope(
    this.guard, {
    super.key,
    required super.child,
    required super.notifier,
  });
  final DeviceLockState guard;
}

class DeviceLockState extends State<DeviceLock> with WidgetsBindingObserver {
  bool ready = false,
      enabled = true,
      available = false,
      locked = true,
      waiting = false,
      failed = false;
  final revision = ValueNotifier(0);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    read();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    revision.dispose();
    super.dispose();
  }

  Future<void> read({bool confirmed = false}) async {
    try {
      final state = await Device.channel.invokeMapMethod<String, bool>(
        'lockState',
      );
      if (!mounted) return;
      setState(() {
        enabled = state!['enabled']!;
        available = state['available']!;
        locked = enabled && !confirmed;
        ready = true;
      });
      revision.value++;
    } catch (_) {
      if (mounted) {
        setState(() {
          ready = false;
          locked = true;
          failed = true;
        });
      }
    }
  }

  Future<void> confirm([bool? change]) async {
    if (waiting) return;
    setState(() {
      waiting = true;
      failed = false;
    });
    revision.value++;
    try {
      final ok =
          await Device.channel.invokeMethod<bool>('confirmCredential', {
            'enabled': ?change,
            'title': PrivacyPt.credential,
          }) ==
          true;
      if (!mounted) return;
      if (ok) {
        await read(confirmed: true);
      } else {
        failed = true;
      }
    } catch (_) {
      failed = true;
    } finally {
      if (mounted) {
        setState(() => waiting = false);
        revision.value++;
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (enabled &&
        (state == AppLifecycleState.hidden ||
            state == AppLifecycleState.paused)) {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() => locked = true);
    }
    if (state == AppLifecycleState.resumed && locked && !waiting) {
      read();
    }
  }

  @override
  Widget build(BuildContext context) => LockScope(
    this,
    notifier: revision,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(
          excluding: locked,
          child: Offstage(offstage: locked, child: widget.child),
        ),
        if (locked)
          Scaffold(
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      heading(PrivacyPt.lock),
                      gap,
                      if (failed) live(PrivacyPt.notConfirmed),
                      if (ready && available)
                        control(
                          PrivacyPt.credential,
                          waiting ? null : () => confirm(),
                          primary: true,
                        )
                      else if (failed || ready) ...[
                        if (ready) const Text(PrivacyPt.noCredential),
                        control(LocalPt.retry, () => read()),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class LockSettings extends StatelessWidget {
  const LockSettings({super.key});
  @override
  Widget build(BuildContext context) {
    final guard = context
        .dependOnInheritedWidgetOfExactType<LockScope>()
        ?.guard;
    if (guard == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(PrivacyPt.lock, 24),
        gap,
        Text(guard.available ? PrivacyPt.lockHint : PrivacyPt.noCredential),
        if (guard.failed) live(PrivacyPt.notConfirmed),
        if (guard.available)
          control(
            guard.enabled ? PrivacyPt.disableLock : PrivacyPt.enableLock,
            guard.waiting ? null : () => guard.confirm(!guard.enabled),
          ),
        gap,
      ],
    );
  }
}
