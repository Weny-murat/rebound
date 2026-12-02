import 'dart:convert';

import 'model.dart';
import 'legion_catalog.dart';

class CharacterSpell {
  const CharacterSpell(this.id, this.name, this.source, this.pet);
  final int id;
  final String name, source;
  final bool pet;
}

class CharacterSpellbook {
  CharacterSpellbook(this.specId, this.spells);
  final int specId;
  final List<CharacterSpell> spells;

  factory CharacterSpellbook.parse(String input) {
    if (input.length > 200000) {
      throw const FormatException('Spellbook is too large.');
    }
    final lines = input.replaceAll('\r', '').trim().split('\n');
    if (lines.length < 2 ||
        lines[0] != 'REBOUND_BOOK:1:70305' ||
        !RegExp(r'^SPEC:[1-9][0-9]*$').hasMatch(lines[1])) {
      throw const FormatException('Copy Character spells from /rb first.');
    }
    String decode(String value) {
      if (value.isEmpty ||
          value.length > 800 ||
          value.length.isOdd ||
          !RegExp(r'^[0-9a-fA-F]+$').hasMatch(value)) {
        throw const FormatException('Invalid spellbook text.');
      }
      final result = utf8.decode([
        for (var i = 0; i < value.length; i += 2)
          int.parse(value.substring(i, i + 2), radix: 16),
      ]);
      if (result.trim().isEmpty ||
          RegExp(r'[\x00-\x1f\x7f/\[\]|;]').hasMatch(result)) {
        throw const FormatException('Invalid spell name or source.');
      }
      return result;
    }

    final seen = <String>{};
    final spells = <CharacterSpell>[];
    for (final line in lines.skip(2)) {
      final parts = line.split(':');
      if (parts.length != 4 ||
          !['spell', 'pet'].contains(parts[0]) ||
          !RegExp(r'^[1-9][0-9]{0,8}$').hasMatch(parts[1]) ||
          !seen.add('${parts[0]}:${parts[1]}')) {
        throw const FormatException('Invalid or duplicate spellbook entry.');
      }
      spells.add(
        CharacterSpell(
          int.parse(parts[1]),
          decode(parts[2]),
          decode(parts[3]),
          parts[0] == 'pet',
        ),
      );
      if (spells.length > 1000) {
        throw const FormatException('Too many spellbook entries.');
      }
    }
    return CharacterSpellbook(int.parse(lines[1].substring(5)), spells);
  }

  bool matches(Profile profile) => legionSpecs[profile.spec]!['id'] == specId;

  bool contains(Profile profile, CharacterSpell spell) => spell.pet
      ? profile.macros.any((m) => m.macroName == 'RBPet${spell.id}')
      : profile.available.any((a) => a.id == spell.id);

  void add(Profile profile, CharacterSpell spell) {
    if (!matches(profile) || !spells.contains(spell)) {
      throw const FormatException(
        'Select the same spec as the exported character.',
      );
    }
    if (contains(profile, spell)) return;
    if (spell.pet) {
      // Do not run suggest here: adding a library entry must preserve all keys.
      if (profile.macros.length >= 32) {
        throw const FormatException('A profile supports up to 32 macros.');
      }
      final macro = CustomMacro(
        id: profile.nextMacroId,
        label: '${spell.name} (pet)',
        macroName: 'RBPet${spell.id}',
        body: '#showtooltip\n/cast ${spell.name}',
        priority: null,
      );
      profile.macros.add(macro);
      profile.recommendationOverrides[macro.id] = false;
    } else {
      if (profile.abilities.any((a) => a.id == spell.id)) {
        throw const FormatException(
          'This action is hidden by the selected talents.',
        );
      }
      profile.abilities.add(
        Ability(spell.id, spell.name, 'Character / ${spell.source}'),
      );
      profile.recommendationOverrides[spell.id] = false;
    }
  }
}
