import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rebound/wow_install.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('rebound-wow-');
  });
  tearDown(() async => root.delete(recursive: true));

  Future<void> game() async {
    await File('${root.path}/Wow-64.exe').writeAsString('test fixture');
    await Directory('${root.path}/Data').create();
  }

  test(
    'Install, update and backup preserve game and unrelated addon files',
    () async {
      await game();
      final installer = WowInstaller(load: (name) async => 'original $name');
      final first = await installer.send(
        root.path,
        'REBOUND:4:70305\n29722=S',
        267,
      );
      expect(first.restartRequired, isTrue);
      expect(first.backupPath, isNull);
      final payloadFile = File('${first.path}/DesktopImport.lua');
      final original = await payloadFile.readAsString();
      expect(original, contains('specId = 267'));
      await File('${first.path}/user-notes.txt').writeAsString('keep');
      await Directory('${root.path}/WTF').create();
      final macros = File('${root.path}/WTF/macros-cache.txt');
      await macros.writeAsString('keep macros');
      final next = await installer.send(
        root.path,
        'REBOUND:4:70305\n29722=R',
        267,
      );
      expect(next.restartRequired, isFalse);
      expect(
        await File('${next.backupPath}/DesktopImport.lua').readAsString(),
        original,
      );
      expect(await payloadFile.readAsString(), isNot(original));
      expect(await macros.readAsString(), 'keep macros');
      expect(await File('${first.path}/user-notes.txt').readAsString(), 'keep');
      final changed = await WowInstaller(load: (name) async => 'updated $name')
          .send(root.path, 'new', 267);
      expect(changed.restartRequired, isTrue);
    },
  );

  test('An older desktop bundle cannot downgrade the addon or replace the payload', () async {
    await game();
    final latest = WowInstaller(load: (name) async => name == 'ReboundBridge.toc' ? '## Version: 0.10.3' : 'current $name');
    final result = await latest.send(root.path, 'disc payload', 256);
    final before = await File('${result.path}/DesktopImport.lua').readAsString();
    final stale = WowInstaller(load: (name) async => name == 'ReboundBridge.toc' ? '## Version: 0.8.2' : 'stale $name');
    await expectLater(stale.send(root.path, 'old payload', 258), throwsStateError);
    expect(await File('${result.path}/DesktopImport.lua').readAsString(), before);
    expect(await File('${result.path}/ReboundBridge.lua').readAsString(), 'current ReboundBridge.lua');
  });

  test(
    'Invalid root and unavailable assets do not partially install',
    () async {
      final installer = WowInstaller(
        load: (name) async => throw StateError('missing bundle'),
      );
      await expectLater(
        installer.send(root.path, 'data', 267),
        throwsFormatException,
      );
      expect(await Directory('${root.path}/Interface').exists(), isFalse);
      await game();
      await expectLater(
        installer.send(root.path, 'data', 267),
        throwsStateError,
      );
      expect(await Directory('${root.path}/Interface').exists(), isFalse);
    },
  );

  test(
    'Macro text is encoded entirely as data and bundled addon is complete',
    () async {
      const body = 'İmmolate\n"]]; error("oops") --\\123\r\n/use 13';
      final encoded = luaString(body);
      expect(encoded, matches(RegExp(r'^"(?:\\[0-9]{3})*"$')));
      final bytes = RegExp(r'\\([0-9]{3})')
          .allMatches(encoded)
          .map((m) => int.parse(m[1]!))
          .toList();
      expect(utf8.decode(bytes), body);
      await game();
      final result = await WowInstaller().send(
        root.path,
        'REBOUND:4:70305',
        267,
      );
      for (final name in bridgeFiles) {
        expect(await File('${result.path}/$name').exists(), isTrue);
      }
      final toc = await File('${result.path}/ReboundBridge.toc').readAsString();
      expect(
        toc.indexOf('DesktopImport.lua'),
        lessThan(toc.indexOf('ReboundBridge.lua')),
      );
    },
  );
}
