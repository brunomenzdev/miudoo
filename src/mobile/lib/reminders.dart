import 'package:material_ui/material_ui.dart';

import 'device.dart';
import 'field.dart';
import 'local_pt.dart';

class ReminderPage extends StatefulWidget {
  const ReminderPage({super.key, required this.device});
  final Device device;
  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  int minute = 1080, mask = 127;
  bool busy = false, enabled = false, delivered = false;
  String? error;
  @override
  void initState() {
    super.initState();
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
        if (mask == 0 || minute < 420 || minute >= 1260) {
          error = LocalPt.reminderInvalid;
          return;
        }
        if (!await widget.device.permission()) {
          error = LocalPt.permissionDenied;
          return;
        }
      }
      final data = await widget.device.reminders(
        activate == null
            ? null
            : {
                'enabled': activate,
                'mask': mask == 0 ? 127 : mask,
                'minute': minute,
              },
      );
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
              if (busy)
                const Center(child: CircularProgressIndicator())
              else ...[
                label(enabled ? LocalPt.reminderOn : LocalPt.reminderOff),
                gap,
                if (delivered) live(LocalPt.noticeToday),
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
