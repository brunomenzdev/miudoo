import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'family.dart';
import 'catalog.dart';

import 'device.dart';
import 'field.dart';
import 'local_pt.dart';

class ReminderPage extends StatefulWidget {
  const ReminderPage({super.key, required this.device, this.client});
  final FamilyClient? client;
  final Device device;
  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage>
    with WidgetsBindingObserver {
  List<Json> profiles = [];
  Timer? poll;
  bool visible = true;
  @override
  void dispose() {
    poll?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() => visible = state == AppLifecycleState.resumed);
    if (visible && !busy) refresh();
  }

  Future<void> refresh() async {
    if (busy || !visible || !mounted) return;
    try {
      final data = await widget.client!.reminders();
      if (!mounted || busy) return;
      final valid = data.list('profiles');
      for (final p in valid) {
        final current = profiles
            .where((x) => x['child'] == p['child'])
            .firstOrNull;
        if (current != null) {
          p['selected'] = current['selected'];
        }
      }
      setState(() {
        profiles = valid;
        delivered = data['delivered'];
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          profiles = [];
          delivered = false;
          error = LocalPt.reminderError;
        });
      }
    }
  }

  int minute = 1080, mask = 127;
  bool busy = false, enabled = false, delivered = false;
  String? error;
  @override
  void initState() {
    super.initState();
    if (widget.client != null) {
      WidgetsBinding.instance.addObserver(this);
      poll = Timer.periodic(const Duration(seconds: 15), (_) => refresh());
    }
    sync();
  }

  Future<void> sync([bool? activate]) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (activate == true) {
        if (widget.client != null && !profiles.any((p) => p['selected'])) {
          error = LocalPt.selectReminder;
          return;
        }
        if (mask == 0 || minute < 420 || minute >= 1260) {
          error = LocalPt.reminderInvalid;
          return;
        }
        if (!await widget.device.permission()) {
          error = LocalPt.permissionDenied;
          return;
        }
      }
      final Json? options = activate == null
          ? null
          : {
              'enabled': activate,
              'mask': mask == 0 ? 127 : mask,
              'minute': !activate && (minute < 420 || minute >= 1260)
                  ? 1080
                  : minute,
            };
      final data = widget.client == null
          ? await widget.device.reminders(options)
          : await widget.client!.reminders(
              options == null
                  ? null
                  : {
                      ...options,
                      'targets': [
                        for (final p in profiles)
                          if (p['selected'])
                            {'family': p['family'], 'child': p['child']},
                      ],
                    },
            );
      if (widget.client != null) {
        profiles = data.list('profiles');
      }
      minute = data['minute'];
      mask = data['mask'];
      enabled = data['enabled'];
      delivered = data['delivered'];
    } catch (_) {
      error = LocalPt.reminderError;
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay(hour: minute ~/ 60, minute: minute % 60);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading(LocalPt.reminders),
              space,
              const Text(LocalPt.reminderHint),
              gap,
              if (busy || !visible)
                const Center(child: CircularProgressIndicator())
              else ...[
                label(enabled ? LocalPt.reminderOn : LocalPt.reminderOff),
                gap,
                if (delivered) live(LocalPt.noticeToday),
                if (widget.client != null) ...[
                  if (delivered)
                    for (final p in profiles)
                      if (p['included'])
                        label(LocalPt.recipient(p['space'], p['name'])),
                  gap,
                  const Text(LocalPt.reminderProfiles),
                  for (final p in profiles)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(LocalPt.recipient(p['space'], p['name'])),
                      value: p['selected'],
                      onChanged: (v) =>
                          setState(() => p['selected'] = v == true),
                    ),
                ],
                if (error != null) ...[
                  live(error!),
                  control(LocalPt.retry, () => sync()),
                ],
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (i, title) in LocalPt.week.indexed)
                      control(
                        title,
                        () => setState(() {
                          mask ^= 1 << i;
                        }),
                        selected: mask & (1 << i) != 0,
                      ),
                  ],
                ),
                gap,
                control(LocalPt.reminderTime(time.format(context)), () async {
                  final selected = await showTimePicker(
                    context: context,
                    initialTime: time,
                  );
                  if (mounted && selected != null) {
                    setState(() {
                      minute = selected.hour * 60 + selected.minute;
                    });
                  }
                }),
                gap,
                control(
                  enabled ? LocalPt.saveReminder : LocalPt.activateReminder,
                  () => sync(true),
                  primary: true,
                ),
                if (enabled) control(LocalPt.pauseReminder, () => sync(false)),
              ],
              control(LocalPt.back, () => Navigator.pop(context)),
            ],
          ),
        ),
      ),
    );
  }
}
