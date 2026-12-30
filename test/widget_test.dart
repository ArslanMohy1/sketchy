import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:sketchy/features/tracing/tracing_controller.dart';
import 'package:sketchy/features/tracing/tracing_workspace_view.dart';

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets('AR Tracing shows REC TIMELAPSE pill and updates on recording state',
      (WidgetTester tester) async {
    final controller = Get.put(
      TracingController(previewOverride: const ColoredBox(color: Colors.black)),
    );

    await tester.pumpWidget(
      const GetMaterialApp(
        home: TracingWorkspaceView(),
      ),
    );

    expect(find.text('REC TIMELAPSE'), findsOneWidget);
    expect(find.text('TIMELAPSE REC'), findsNothing);

    controller.isRecording.value = true;
    await tester.pumpAndSettle();

    expect(find.text('TIMELAPSE REC'), findsOneWidget);
    expect(find.byIcon(Icons.stop_rounded), findsOneWidget);
  });
}
