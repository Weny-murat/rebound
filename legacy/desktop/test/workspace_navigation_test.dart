import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rebound/main.dart';

void main() {
  testWidgets('Workspace sections stay reachable at desktop and narrow sizes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    const capture = bool.fromEnvironment('REBOUND_CAPTURE');
    if (capture) {
      await tester.runAsync(() async {
        final font = FontLoader('Roboto')
          ..addFont(
            File('C:/Windows/Fonts/segoeui.ttf')
                .readAsBytes()
                .then((b) => ByteData.sublistView(b)),
          );
        await font.load();
        final icons = FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
        await icons.load();
      });
    }
    for (final width in [1280.0, 640.0]) {
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpWidget(
        RepaintBoundary(
          key: const ValueKey('preview-root'),
          child: const ReboundApp(),
        ),
      );
      await tester.pumpAndSettle();
      for (var tab = 0; tab < 4; tab++) {
        final target = find.byKey(ValueKey('workspace-tab-$tab'));
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
        expect(find.text('Save profile'), findsOneWidget);
        expect(find.text('Load profile'), findsOneWidget);
        expect(tester.takeException(), isNull);
        if (tab == 2) expect(find.text('Add macro'), findsOneWidget);
        if (tab == 3) expect(find.text('Select WoW folder'), findsOneWidget);
        if (capture) {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('preview-root')),
          );
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            final data = await image.toByteData(format: ui.ImageByteFormat.png);
            await Directory('build/ui-preview').create(recursive: true);
            await File('build/ui-preview/workspace-${width.toInt()}-$tab.png')
                .writeAsBytes(data!.buffer.asUint8List());
            image.dispose();
          });
        }
      }
    }
  });
}
