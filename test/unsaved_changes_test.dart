import 'dart:io';
import 'dart:ui' show AppExitResponse;

import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rebound/binding_editor.dart';
import 'package:rebound/main.dart';
import 'package:rebound/model.dart';
import 'package:rebound/wow_connection.dart';
import 'package:rebound/character_snapshot.dart';

class ProfilePicker extends FileSelectorPlatform {
  String? path;
  @override
  Future<XFile?> openFile({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async => path == null ? null : XFile(path!);
}

Future<void> press(WidgetTester tester, String label) async {
  await tester.runAsync(() async {
    await tester.tap(find.text(label));
    await Future<void>.delayed(const Duration(milliseconds: 100));
  });
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
  });
  await tester.pumpAndSettle();
}

Profile current(WidgetTester tester) => tester
    .widget<BindingEditor>(find.byType(BindingEditor, skipOffstage: false))
    .profile;

Future<void> switchSpec(WidgetTester tester) async {
  await tester.runAsync(() async {
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
  });
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    await tester.tap(find.text('Death Knight · Blood').last);
  });
  await tester.pumpAndSettle();
}

Future<({Future<AppExitResponse> response})> requestExit(
  WidgetTester tester,
) async {
  late Future<AppExitResponse> response;
  await tester.runAsync(() async {
    response = tester.binding.handleRequestAppExit();
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  return (response: response);
}

void main() {
  late Directory folder;
  late File original;
  late File other;
  late ProfilePicker picker;

  Future<void> setup(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    folder = Directory.systemTemp.createTempSync('rebound-unsaved-');
    addTearDown(() => folder.deleteSync(recursive: true));
    original = File('${folder.path}/original.json')
      ..writeAsStringSync((Profile(catalogs.keys.first)..suggest()).toJson());
    other = File(
      '${folder.path}/other.json',
    )..writeAsStringSync((Profile('Death Knight · Frost')..suggest()).toJson());
    final previous = FileSelectorPlatform.instance;
    picker = ProfilePicker()..path = original.path;
    FileSelectorPlatform.instance = picker;
    addTearDown(() => FileSelectorPlatform.instance = previous);
    await tester.pumpWidget(const ReboundApp());
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    await press(tester, 'Load profile');
  }

  testWidgets(
    'Character snapshot loading respects unsaved cancel and save guards',
    (tester) async {
      await setup(tester);
      current(tester).sideButtons = true;
      final snapshot = CharacterSnapshot(
        'fixture',
        'ReboundCharacterSnapshot = "${macroHex('REBOUND_CHARACTER:1\nNAME:54657374\nREALM:5265616C6D\nSPEC:251\nTIME:1700000000')}"',
      );
      Future<bool>? pending;
      Future<void> load() async {
        final connection = tester.widget<WowConnection>(
          find.byType(WowConnection, skipOffstage: false),
        );
        await tester.runAsync(() async {
          pending = connection.onLoad(snapshot);
        });
        await tester.pumpAndSettle();
      }

      await load();
      expect(find.text('Unsaved changes'), findsOneWidget);
      await press(tester, 'Cancel');
      expect(await tester.runAsync(() => pending!), isFalse);
      expect(current(tester).spec, catalogs.keys.first);
      await load();
      await press(tester, 'Save');
      expect(await tester.runAsync(() => pending!), isTrue);
      expect(current(tester).spec, 'Death Knight · Frost');
      expect(Profile.fromJson(original.readAsStringSync()).sideButtons, isTrue);
      expect(find.text('● Unsaved changes'), findsOneWidget);
    },
  );

  testWidgets('Spec change can cancel, save the old spec, and discard', (
    tester,
  ) async {
    await setup(tester);
    current(tester).sideButtons = true;
    await switchSpec(tester);
    expect(find.text('Unsaved changes'), findsOneWidget);
    await press(tester, 'Cancel');
    expect(current(tester).spec, catalogs.keys.first);
    expect(
      tester
          .state<FormFieldState<String>>(
            find.byType(DropdownButtonFormField<String>).first,
          )
          .value,
      catalogs.keys.first,
    );
    expect(current(tester).sideButtons, isTrue);
    await switchSpec(tester);
    await press(tester, 'Save');
    expect(current(tester).spec, 'Death Knight · Blood');
    final saved = Profile.fromJson(original.readAsStringSync());
    expect(saved.spec, catalogs.keys.first);
    expect(saved.sideButtons, isTrue);
    picker.path = other.path;
    await press(tester, 'Load profile');
    expect(find.text('Unsaved changes'), findsOneWidget);
    await press(tester, 'Continue without saving');
    expect(current(tester).spec, 'Death Knight · Frost');
    expect(
      Profile.fromJson(original.readAsStringSync()).spec,
      catalogs.keys.first,
    );
  });

  testWidgets(
    'Opening another profile preserves edits on cancel or bad input',
    (tester) async {
      await setup(tester);
      current(tester).sideButtons = true;
      picker.path = other.path;
      await press(tester, 'Load profile');
      await press(tester, 'Cancel');
      expect(current(tester).sideButtons, isTrue);
      other.writeAsStringSync('{broken');
      await press(tester, 'Load profile');
      await press(tester, 'Continue without saving');
      expect(current(tester).sideButtons, isTrue);
      expect(
        find.textContaining('The current layout was preserved.'),
        findsOneWidget,
      );
      final exit = (await requestExit(tester)).response;
      await tester.pumpAndSettle();
      expect(find.text('Unsaved changes'), findsOneWidget);
      await press(tester, 'Cancel');
      expect(await tester.runAsync(() => exit), AppExitResponse.cancel);
    },
  );

  testWidgets(
    'Close checks edits even from trainer; cancel discard and save work',
    (tester) async {
      await setup(tester);
      expect(await tester.binding.handleRequestAppExit(), AppExitResponse.exit);
      current(tester).sideButtons = true;
      current(tester).sideButtons = false;
      expect(await tester.binding.handleRequestAppExit(), AppExitResponse.exit);
      final profile = current(tester)..sideButtons = true;
      Navigator.of(
        tester.element(find.byType(BindingEditor, skipOffstage: false)),
      ).push(
        MaterialPageRoute<void>(builder: (_) => Trainer(profile: profile)),
      );
      await tester.pumpAndSettle();
      for (final choice in ['Cancel', 'Continue without saving', 'Save']) {
        final exit = (await requestExit(tester)).response;
        await tester.pumpAndSettle();
        expect(find.text('Unsaved changes'), findsOneWidget);
        await press(tester, choice);
        expect(
          await tester.runAsync(() => exit),
          choice == 'Cancel' ? AppExitResponse.cancel : AppExitResponse.exit,
        );
      }
      expect(Profile.fromJson(original.readAsStringSync()).sideButtons, isTrue);
      expect(await tester.binding.handleRequestAppExit(), AppExitResponse.exit);
    },
  );

  testWidgets(
    'Failed save blocks closing, spec change and profile replacement',
    (tester) async {
      await setup(tester);
      current(tester).sideButtons = true;
      // An existing directory at the destination reliably prevents replacement.
      original.deleteSync();
      Directory(original.path).createSync();
      final exit = (await requestExit(tester)).response;
      await tester.pumpAndSettle();
      await press(tester, 'Save');
      expect(await tester.runAsync(() => exit), AppExitResponse.cancel);
      await switchSpec(tester);
      await press(tester, 'Save');
      expect(current(tester).spec, catalogs.keys.first);
      picker.path = other.path;
      await press(tester, 'Load profile');
      await press(tester, 'Save');
      expect(current(tester).spec, catalogs.keys.first);
      expect(current(tester).sideButtons, isTrue);
      expect(find.textContaining('Save failed:'), findsOneWidget);
    },
  );
}
