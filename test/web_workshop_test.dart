import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:rebound/main.dart';
import 'package:rebound/model.dart';
import 'package:rebound/profile_storage.dart';

class JsonPicker extends FileSelectorPlatform {
  String content = '';
  @override
  Future<XFile?> openFile({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async => XFile.fromData(
    utf8.encode(content),
    name: 'profile.json',
    mimeType: 'application/json',
  );
}

void main() {
  testWidgets(
    'One workspace fits narrow and wide screens; desktop actions are absent',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      for (final width in [390.0, 1440.0]) {
        tester.view.physicalSize = Size(width, 950);
        await tester.pumpWidget(ReboundApp(storage: MemoryProfileStorage()));
        await tester.pumpAndSettle();
        expect(width < 600 ? find.byTooltip('Copy to WoW') : find.text('Copy to WoW'), findsOneWidget);
        expect(
          find
              .byType(ChoiceChip)
              .evaluate()
              .where(
                (e) =>
                    (e.widget.key?.toString() ?? '').contains('workspace-tab'),
              ),
          isEmpty,
        );
        expect(find.text('Select WoW folder'), findsNothing);
        expect(find.text('Send to WoW'), findsNothing);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'Browser drafts autosave and Raid/M+ remain separate across reload',
    (tester) async {
      final storage = MemoryProfileStorage();
      await tester.pumpWidget(ReboundApp(storage: storage));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('set-name')),
        'Raid night',
      );
      await tester.pumpAndSettle();
      expect(storage.value, contains('Raid night'));
      await tester.tap(find.byKey(const ValueKey('mode-0')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dungeon / Mythic+').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('set-name')), 'My keys');
      await tester.pumpAndSettle();
      final data = jsonDecode(storage.value!) as Map;
      expect((data['drafts'] as Map).length, 2);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(ReboundApp(storage: storage));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('set-name')))
            .controller!
            .text,
        'My keys',
      );
      await tester.tap(find.byKey(const ValueKey('mode-0')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Raid').last);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('set-name')))
            .controller!
            .text,
        'Raid night',
      );
    },
  );

  testWidgets('Storage failure keeps edits; JSON download still works', (
    tester,
  ) async {
    final storage = MemoryProfileStorage()..failWrites = true;
    await tester.pumpWidget(ReboundApp(storage: storage));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('set-name')), 'Keep me');
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Browser storage is unavailable'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Profile & downloads'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Download JSON'));
    await tester.pumpAndSettle();
    expect(
      Profile.fromJson(utf8.decode(storage.downloadedBytes!)).setName,
      'Keep me',
    );
  });

  testWidgets(
    'JSON upload round trips profiles; malformed upload preserves current draft',
    (tester) async {
      final storage = MemoryProfileStorage();
      final prior = FileSelectorPlatform.instance;
      final picker = JsonPicker();
      FileSelectorPlatform.instance = picker;
      addTearDown(() => FileSelectorPlatform.instance = prior);
      picker.content =
          (Profile('Death Knight · Blood')
                ..setName = 'Blood raid'
                ..suggest())
              .toJson();
      await tester.pumpWidget(ReboundApp(storage: storage));
      await tester.pumpAndSettle();
      Future<void> upload() async {
        await tester.tap(find.byTooltip('Profile & downloads'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Import JSON'));
        await tester.pumpAndSettle();
      }

      await upload();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('set-name')))
            .controller!
            .text,
        'Blood raid',
      );
      final before = storage.value;
      picker.content = '{broken';
      await upload();
      expect(storage.value, before);
      expect(
        find.textContaining('current layout was preserved'),
        findsOneWidget,
      );
    },
  );

  test('Set names persist and export validates addon byte limit', () {
    final p = Profile('Warlock · Destruction')
      ..setName = 'My Raid'
      ..suggest();
    expect(Profile.fromJson(p.toJson()).setName, 'My Raid');
    expect(p.exportLoadout(), contains('NAME:${macroHex('My Raid')}'));
    p.setName = 'ü' * 41;
    expect(p.errors.any((e) => e.contains('80 UTF-8')), isTrue);
  });
}
