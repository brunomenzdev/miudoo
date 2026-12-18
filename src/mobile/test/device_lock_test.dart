import 'package:caderno/device.dart';
import 'package:caderno/device_lock.dart';
import 'package:caderno/privacy_pt.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'locked at launch and on resume, denied credentials never reveal data',
    (tester) async {
      bool allowed = false;
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(Device.channel, (call) async {
        if (call.method == 'lockState') {
          return {'enabled': true, 'available': true};
        }
        if (call.method == 'confirmCredential') return allowed;
        throw StateError('Unexpected method');
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(Device.channel, null),
      );
      await tester.pumpWidget(
        MaterialApp(
          builder: (_, child) => DeviceLock(child: child!),
          home: const Scaffold(body: Text('synthetic')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('synthetic'), findsNothing);
      await tester.tap(find.text(PrivacyPt.credential));
      await tester.pumpAndSettle();
      expect(find.text(PrivacyPt.notConfirmed), findsOneWidget);
      expect(find.text('synthetic'), findsNothing);
      allowed = true;
      await tester.tap(find.text(PrivacyPt.credential));
      await tester.pumpAndSettle();
      expect(find.text('synthetic'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('synthetic'), findsNothing);
      expect(find.text(PrivacyPt.credential), findsOneWidget);
    },
  );
}
