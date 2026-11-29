import 'dart:convert';
import 'dart:io';

import 'legion_catalog.dart';
import 'model.dart';

String decodeSnapshotHex(String value) {
  if (value.length.isOdd || !RegExp(r'^[0-9A-Fa-f]*$').hasMatch(value)) {
    throw const FormatException('Invalid character snapshot encoding.');
  }
  return utf8.decode([
    for (var i = 0; i < value.length; i += 2)
      int.parse(value.substring(i, i + 2), radix: 16),
  ]);
}

class GameMacro {
  const GameMacro(this.slot, this.name, this.body, {this.fromCache = false});
  final int slot;
  final String name, body;
  final bool fromCache;
  bool get characterOnly => slot > 120;
}

List<GameMacro> parseMacroCache(String text, {required bool characterOnly}) {
  final result = <GameMacro>[];
  String? name;
  final body = <String>[];
  final header = RegExp(
    r'^VER 3 [0-9A-Fa-f]+ "((?:[^"\\]|\\.)*)" "(?:[^"\\]|\\.)*"$',
  );
  for (final line
      in text.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n')) {
    if (name == null) {
      if (line.trim().isEmpty) continue;
      final match = header.firstMatch(line);
      if (match == null) {
        throw const FormatException('Unsupported macro cache record.');
      }
      name = match[1]!.replaceAllMapped(RegExp(r'\\(["\\])'), (m) => m[1]!);
      body.clear();
    } else if (line == 'END') {
      // Cache record IDs are not live macro slots. Keep scope, label as cached.
      result.add(
        GameMacro(
          (characterOnly ? 121 : 1) + result.length,
          name,
          body.join('\n'),
          fromCache: true,
        ),
      );
      name = null;
    } else {
      body.add(line);
    }
  }
  if (name != null) {
    throw const FormatException('Incomplete macro cache record.');
  }
  return result;
}

class CharacterSnapshot {
  CharacterSnapshot.cached(
    this.source,
    this.name,
    this.realm,
    this.capturedAt,
    List<GameMacro> cachedMacros,
  ) {
    macros.addAll(cachedMacros);
  }
  CharacterSnapshot(this.source, String savedVariables) {
    // Read only our hex string, never evaluate Lua from game files.
    final match = RegExp(
      r'^\s*ReboundCharacterSnapshot\s*=\s*"([0-9A-Fa-f]+)"\s*;?\s*$',
      multiLine: true,
    ).firstMatch(savedVariables);
    if (match == null || match[1]!.length > 2000000) {
      throw const FormatException('No supported character snapshot.');
    }
    final lines = decodeSnapshotHex(match[1]!).split('\n');
    if (lines.first != 'REBOUND_CHARACTER:1') {
      throw const FormatException('Unknown snapshot version.');
    }
    for (final line in lines.skip(1)) {
      final fields = line.split(':');
      if (fields.length < 2) continue;
      switch (fields.first) {
        case 'NAME':
          name = decodeSnapshotHex(fields[1]);
        case 'REALM':
          realm = decodeSnapshotHex(fields[1]);
        case 'CLASS':
          classToken = decodeSnapshotHex(fields[1]);
        case 'SPEC':
          specId = int.parse(fields[1]);
        case 'TIME':
          capturedAt = DateTime.fromMillisecondsSinceEpoch(
            int.parse(fields[1]) * 1000,
          );
        case 'TALENT':
          talents[int.parse(fields[1]) - 1] = int.parse(fields[2]);
        case 'KNOWN':
          known.add(int.parse(fields[1]));
        case 'EQUIP':
          equipment[int.parse(fields[1])] = decodeSnapshotHex(fields[2]);
        case 'MACRO':
          macros.add(
            GameMacro(
              int.parse(fields[1]),
              decodeSnapshotHex(fields[2]),
              decodeSnapshotHex(fields[3]),
            ),
          );
      }
    }
    if (name.isEmpty ||
        realm.isEmpty ||
        spec == null ||
        capturedAt == null ||
        macros.length > 200) {
      throw const FormatException(
        'Incomplete or unsupported character snapshot.',
      );
    }
  }
  final String source;
  String name = '', realm = '', classToken = '';
  int specId = 0;
  DateTime? capturedAt;
  final talents = <int, int>{};
  final known = <int>{};
  final equipment = <int, String>{};
  final macros = <GameMacro>[];
  String? get spec => legionSpecs.entries
      .where((e) => e.value['id'] == specId)
      .firstOrNull
      ?.key;

  Profile buildProfile(Profile previous) {
    if (spec == null) {
      throw const FormatException(
        'Install Bridge 0.8 and /reload to read spec and talents. Cached macros can already be imported.',
      );
    }
    final p =
        spec == previous.spec
              ? Profile.fromJson(previous.toJson())
              : Profile(spec!)
          ..sideButtons = previous.sideButtons
          ..keyboardLayout = previous.keyboardLayout
          ..keyboardAppearance = previous.keyboardAppearance
          ..pveMode = previous.pveMode;
    // Character data updates talents/artifact; keep ergonomic preferences.
    p.movement
      ..clear()
      ..addAll(previous.movement);
    p.excludedKeys
      ..clear()
      ..addAll(previous.excludedKeys);
    p.movementLocked = previous.movementLocked;
    p.selectedTalents.clear();
    for (final entry in talents.entries) {
      if (entry.key < 0 ||
          entry.key >= 7 ||
          !p.talentRows[entry.key].any((t) => t.id == entry.value)) {
        throw const FormatException(
          'Snapshot talents do not match this Legion catalog.',
        );
      }
      p.selectedTalents[entry.key] = entry.value;
    }
    p.artifactAbilityEnabled = known.contains(artifactAbilities[p.spec]);
    p.suggest(preserveBindings: true);
    return p;
  }
}

class CharacterScan {
  final characters = <CharacterSnapshot>[];
  final errors = <String>[];
}

Future<CharacterScan> readCharacters(String root) async {
  final result = CharacterScan();
  final account = Directory('$root/WTF/Account');
  if (!await account.exists()) return result;
  final caches = <File>[];
  final characterFolders = <Directory>[];
  await for (final entry in account.list(recursive: true, followLinks: false)) {
    if (entry is Directory) {
      final relative = entry.path
          .substring(account.path.length + 1)
          .replaceAll('\\', '/')
          .split('/');
      if (relative.length == 3 &&
          !relative.any((part) => part.toLowerCase() == 'savedvariables')) {
        characterFolders.add(entry);
      }
    }
    if (entry is File &&
        entry.path.replaceAll('\\', '/').endsWith('/macros-cache.txt')) {
      caches.add(entry);
    }
    if (entry is! File ||
        !entry.path
            .replaceAll('\\', '/')
            .endsWith('/SavedVariables/ReboundBridge.lua')) {
      continue;
    }
    try {
      if (await entry.length() > 2500000) {
        throw const FormatException('Snapshot file too large.');
      }
      final text = await entry.readAsString();
      if (!text.contains('ReboundCharacterSnapshot')) continue;
      result.characters.add(CharacterSnapshot(entry.path, text));
    } catch (error) {
      result.errors.add('${entry.path}: $error');
    }
  }
  final normalizedRoot = account.absolute.path.replaceAll('\\', '/');
  final general = <String, List<GameMacro>>{};
  for (final file in caches) {
    final parts = file.absolute.path
        .replaceAll('\\', '/')
        .substring(normalizedRoot.length + 1)
        .split('/');
    if (parts.length != 2) continue;
    try {
      if (await file.length() > 2500000) {
        throw const FormatException('Macro cache too large.');
      }
      general[parts.first] = parseMacroCache(
        await file.readAsString(),
        characterOnly: false,
      );
    } catch (e) {
      result.errors.add('${file.path}: $e');
    }
  }
  for (final file in caches) {
    final parts = file.absolute.path
        .replaceAll('\\', '/')
        .substring(normalizedRoot.length + 1)
        .split('/');
    if (parts.length != 4) continue;
    final snapshotPath = '${file.parent.path}/SavedVariables/ReboundBridge.lua'
        .replaceAll('\\', '/')
        .toLowerCase();
    // A full addon snapshot is authoritative; don't merge stale cache records.
    if (result.characters.any(
      (c) => c.source.replaceAll('\\', '/').toLowerCase() == snapshotPath,
    )) {
      continue;
    }
    try {
      if (await file.length() > 2500000) {
        throw const FormatException('Macro cache too large.');
      }
      final macros = parseMacroCache(
        await file.readAsString(),
        characterOnly: true,
      );
      result.characters.add(
        CharacterSnapshot.cached(
          file.path,
          parts[2],
          parts[1],
          await file.lastModified(),
          [...?general[parts.first], ...macros],
        ),
      );
    } catch (e) {
      result.errors.add('${file.path}: $e');
    }
  }
  // A new character may have neither macros nor an addon snapshot yet.
  // Its folder still establishes identity; never infer a spec from it.
  for (final folder in characterFolders) {
    if (await File('${folder.path}/macros-cache.txt').exists() ||
        await File('${folder.path}/SavedVariables/ReboundBridge.lua')
            .exists()) {
      continue;
    }
    final parts = folder.path.replaceAll('\\', '/').split('/');
    result.characters.add(
      CharacterSnapshot.cached(
        folder.path,
        parts.last,
        parts[parts.length - 2],
        (await folder.stat()).modified,
        [...?general[parts[parts.length - 3]]],
      ),
    );
  }
  result.characters.sort((a, b) => b.capturedAt!.compareTo(a.capturedAt!));
  return result;
}
