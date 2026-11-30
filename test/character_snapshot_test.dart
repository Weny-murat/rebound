import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rebound/character_snapshot.dart';
import 'package:rebound/game_library.dart';
import 'package:rebound/model.dart';

String fixture({String name = 'Mürat', int spec = 267}) =>
    'ReboundCharacterSnapshot = "${macroHex(['REBOUND_CHARACTER:1', 'NAME:${macroHex(name)}', 'REALM:${macroHex('Test Realm')}', 'CLASS:${macroHex('WARLOCK')}', 'SPEC:$spec', 'TIME:1700000000', 'TALENT:1:196406', 'KNOWN:196586', 'EQUIP:16:${macroHex('[Scepter of Sargeras]')}', 'MACRO:131:${macroHex('RBImm')}:${macroHex('#showtooltip\n/petattack [harm]\n/cast Immolate')}', 'MACRO:1:${macroHex('Burst')}:${macroHex('/use 13\n/use 14')}'].join('\n'))}"\n';

void main() {
  test('New account character without macro files is discoverable', () async {
    final root = await Directory.systemTemp.createTemp('rebound-new-account-');
    addTearDown(() => root.delete(recursive: true));
    await Directory('${root.path}/WTF/Account/new/realm/Newbie')
        .create(recursive: true);
    await Directory('${root.path}/WTF/Account/new/SavedVariables/ignore')
        .create(recursive: true);
    final scan = await readCharacters(root.path);
    expect(scan.characters.single.name, 'Newbie');
    expect(scan.characters.single.realm, 'realm');
    expect(scan.characters.single.spec, isNull);
    expect(scan.characters.single.macros, isEmpty);
  });

  testWidgets(
    'Cached character offers macros while build import stays disabled',
    (tester) async {
      final scan = CharacterScan()
        ..characters.add(
          CharacterSnapshot.cached(
            'cache',
            'Character',
            'Realm',
            DateTime(2026),
            [const GameMacro(121, 'Imm', '/cast Immolate', fromCache: true)],
          ),
        );
      await tester.pumpWidget(
        MaterialApp(
          home: GameLibrary(
            scan: scan,
            profile: Profile('Warlock · Destruction')..suggest(),
            onLoad: (_) async => throw StateError('No build data'),
            onChanged: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Use character build'),
      );
      expect(button.onPressed, isNull);
      expect(find.text('Character macro · saved cache'), findsOneWidget);
      expect(find.textContaining('Cached macros'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  test('Legacy VER 3 caches preserve bodies and combine account/character macros', () async {
    final root = await Directory.systemTemp.createTemp('rebound-cache-');
    addTearDown(() => root.delete(recursive: true));
    Future<void> save(String path, String data) async {
      final file = File('${root.path}/WTF/Account/$path/macros-cache.txt');
      await file.parent.create(recursive: true);
      await file.writeAsString(data);
    }

    await save(
      'ACCOUNT',
      'VER 3 0001 "Burst" "INV_MISC_QUESTIONMARK"\r\n/use 13\r\n/use 14\r\nEND\r\n',
    );
    await save(
      'ACCOUNT/Realm/Character',
      'VER 3 010001 "Immolate" "Icon"\n#showtooltip\n/petattack [harm]\n/cast Immolate\nEND\n',
    );
    final scan = await readCharacters(root.path);
    final character = scan.characters.single;
    expect(scan.errors, isEmpty);
    expect(character.name, 'Character');
    expect(character.spec, isNull);
    expect(character.macros.map((m) => m.name), ['Burst', 'Immolate']);
    expect(character.macros.first.body, '/use 13\n/use 14');
    expect(character.macros.last.characterOnly, isTrue);
    expect(character.macros.last.fromCache, isTrue);
    expect(
      () => character.buildProfile(Profile('Warlock · Destruction')),
      throwsFormatException,
    );
    expect(
      () => parseMacroCache(
        'VER 3 01 "Bad" "Icon"\n/no end',
        characterOnly: true,
      ),
      throwsFormatException,
    );
    final snapshot = File(
      '${root.path}/WTF/Account/ACCOUNT/Realm/Character/SavedVariables/ReboundBridge.lua',
    );
    await snapshot.parent.create();
    await snapshot.writeAsString(fixture());
    final refreshed = await readCharacters(root.path);
    expect(refreshed.characters.length, 1);
    expect(refreshed.characters.single.spec, 'Warlock · Destruction');
    expect(refreshed.characters.single.macros.first.fromCache, isFalse);
  });

  test('Optional read-only check of selected client directory', () async {
    const path = String.fromEnvironment('REBOUND_WOW_READ');
    if (path.isEmpty) return;
    final scan = await readCharacters(path);
    expect(scan.characters, isNotEmpty);
    expect(scan.errors, isEmpty);
    for (final character in scan.characters) {
      // Counts only; macro bodies are not written to logs or fixtures.
      // ignore: avoid_print
      print(
        '${character.name}: ${character.macros.length} macros; full snapshot=${character.spec != null}',
      );
    }
  });
  test('Snapshot imports actual spec and talents while retaining same-spec macro and key edits', () {
    final snapshot = CharacterSnapshot('fixture', fixture());
    expect(snapshot.name, 'Mürat');
    expect(snapshot.spec, 'Warlock · Destruction');
    expect(snapshot.macros.first.characterOnly, isTrue);
    expect(snapshot.macros.last.characterOnly, isFalse);
    expect(snapshot.equipment[16], '[Scepter of Sargeras]');
    final before = Profile(snapshot.spec!)..suggest();
    before.upsertMacro(
      CustomMacro(
        id: before.nextMacroId,
        label: 'Other',
        macroName: 'Other',
        body: '/use 13',
      ),
    );
    before.assignSpell(29722, 'R');
    final after = snapshot.buildProfile(before);
    expect(after.selectedTalents[0], 196406);
    expect(
      after.available.any((a) => a.id == artifactAbilities[after.spec]),
      isTrue,
    );
    expect(after.bindings[29722], 'R');
    expect(after.macros.single.macroName, 'Other');
    expect(before.selectedTalents, isEmpty);
    final different = Profile('Death Knight · Blood')..sideButtons = true;
    expect(snapshot.buildProfile(different).sideButtons, isTrue);
    expect(
      () => CharacterSnapshot(
        'bad',
        'ReboundCharacterSnapshot = os.execute("bad")',
      ),
      throwsFormatException,
    );
    expect(
      () => CharacterSnapshot('bad', fixture(spec: 999)),
      throwsFormatException,
    );
  });

  test('Folder scan finds character snapshots, skips account settings and isolates malformed files', () async {
    final root = await Directory.systemTemp.createTemp('rebound-snapshot-');
    addTearDown(() => root.delete(recursive: true));
    Future<void> save(String path, String text) async {
      final file = File(
        '${root.path}/WTF/Account/$path/SavedVariables/ReboundBridge.lua',
      );
      await file.parent.create(recursive: true);
      await file.writeAsString(text);
    }

    await save('account/realm/char', fixture());
    await save('account', 'ReboundSettings = {}');
    await save('account/realm/bad', 'ReboundCharacterSnapshot = "00"');
    final scan = await readCharacters(root.path);
    expect(scan.characters.single.macros.length, 2);
    expect(scan.errors.length, 1);
  });

  testWidgets(
    'Game macro picker supplies exact name and text without chat or manual copying',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final scan = CharacterScan()
        ..characters.add(CharacterSnapshot('fixture', fixture()));
      final p = Profile('Warlock · Destruction')..suggest();
      await tester.pumpWidget(
        MaterialApp(
          home: GameLibrary(
            scan: scan,
            profile: p,
            onLoad: (_) async => false,
            onChanged: () {},
          ),
        ),
      );
      await tester.tap(find.text('RBImm'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('macro-name')))
            .controller!
            .text,
        'RBImm',
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('macro-body')))
            .controller!
            .text,
        contains('/petattack [harm]'),
      );
      await tester.tap(find.text('Save macro'));
      await tester.pumpAndSettle();
      expect(p.macros.single.macroName, 'RBImm');
      expect(find.text('RBImm'), findsNothing);
      expect(find.text('Burst'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
