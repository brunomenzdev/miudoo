import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/rehearsal.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('B T I N R on Android', (t) async {
    await journey(t, (name) async {
      if (!const bool.fromEnvironment('CAPTURE')) return;
      final layer = t.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('capture')),
      );
      final frame = await layer.toImage(pixelRatio: t.view.devicePixelRatio);
      final png = await frame.toByteData(format: ImageByteFormat.png);
      frame.dispose();
      await File('${Directory.systemTemp.path}/$name.png')
          .writeAsBytes(png!.buffer.asUint8List());
    });
  });
}
