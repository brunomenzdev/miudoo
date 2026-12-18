import 'package:caderno/device.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/reminders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Device extends Device {
  bool granted = false;
  int changes = 0;
  Map<String, dynamic> state = {'enabled': false, 'minute': 1080, 'mask': 127};
  @override
  Future<bool> permission() async => granted;
  @override
  Future<Map<String, dynamic>> reminders([Map<String, dynamic>? next]) async {
    if (next != null) {
      changes++;
      state = next;
    }
    return {...state, 'delivered': false};
  }
}

void main() {
  testWidgets(
    'denial does not enable reminders, accepted changes persist and pause',
    (t) async {
      final device = _Device();
      Future<void> launch() async {
        await t.pumpWidget(
          MaterialApp(
            home: ReminderPage(key: UniqueKey(), device: device),
          ),
        );
        await t.pumpAndSettle();
      }

      Future<void> tap(String label) async {
        final target = find.text(label);
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await launch();
      await tap(LocalPt.activateReminder);
      expect(find.text(LocalPt.permissionDenied), findsOneWidget);
      expect(device.changes, 0);
      device.granted = true;
      await tap(LocalPt.week.first);
      await tap(LocalPt.activateReminder);
      await launch();
      expect(device.state['mask'], 126);
      expect(find.text(LocalPt.reminderOn), findsOneWidget);
      await tap(LocalPt.pauseReminder);
      expect(device.state['enabled'], isFalse);
      expect(device.changes, 2);
    },
  );
}
