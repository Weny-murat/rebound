import 'package:flutter_test/flutter_test.dart';
import 'package:rebound/model.dart';
import 'package:rebound/character_spells.dart';

String entry(String kind, int id, String name, String source) =>
    '$kind:$id:${macroHex(name)}:${macroHex(source)}';
String payload(List<String> rows) =>
    ['REBOUND_BOOK:1:70305', 'SPEC:267', ...rows].join('\n');

void main() {
  test('optional racial/profession entries preserve keys, locks and JSON; reset stays optional', () {
    final p = Profile('Warlock · Destruction')..suggest();
    p.toggleBindingLock(29722);
    final before = Map.of(p.bindings), locks = Set.of(p.lockedBindings);
    final book = CharacterSpellbook.parse(
      payload([
        entry('spell', 26297, 'Berserking', 'General'),
        entry('spell', 2259, 'Alchemy', 'Alchemy'),
      ]),
    );
    for (final spell in book.spells) {
      book.add(p, spell);
      book.add(p, spell);
    }
    expect(p.bindings, before);
    expect(p.lockedBindings, locks);
    expect(p.enabled.contains(26297), isFalse);
    p.suggest();
    expect(p.bindings.containsKey(26297), isFalse);
    p.placeUtility(1, 26297);
    final restored = Profile.fromJson(p.toJson());
    expect(restored.utilitySlots[1], 26297);
    expect(restored.recommendation(26297).automatic, isFalse);
    restored.resetKeyLayout();
    expect(restored.bindings.containsKey(26297), isFalse);
    restored.assignSpell(26297, 'SHIFT-T');
    expect(restored.bindings[26297], 'SHIFT-T');
  });
  test(
    'pet actions are optional exact macros and existing macros are preserved',
    () {
      final p = Profile('Warlock · Destruction')..suggest();
      final before = Map.of(p.bindings);
      final book = CharacterSpellbook.parse(
        payload([entry('pet', 19647, 'Spell Lock', 'Felhunter')]),
      );
      book.add(p, book.spells.single);
      book.add(p, book.spells.single);
      expect(p.bindings, before);
      expect(p.macros, hasLength(1));
      expect(p.macros.single.body, '#showtooltip\n/cast Spell Lock');
      expect(p.macros.single.priority, isNull);
      final restored = Profile.fromJson(p.toJson());
      expect(restored.macros.single.body, p.macros.single.body);
      expect(restored.bindings.containsKey(restored.macros.single.id), isFalse);
    },
  );
  test('reject wrong spec, malformed/duplicate entries and macro command injection', () {
    final line = entry('spell', 26297, 'Berserking', 'General');
    final book = CharacterSpellbook.parse(payload([line]));
    expect(
      () => book.add(Profile('Death Knight · Frost'), book.spells.single),
      throwsFormatException,
    );
    for (final source in [
      payload([line, line]),
      payload(['spell:1:GG:41']),
      payload([entry('pet', 1, 'Spell\n/run evil()', 'Pet')]),
      payload([entry('pet', 1, '[harm] Spell', 'Pet')]),
      'REBOUND:1:70305',
    ]) {
      expect(() => CharacterSpellbook.parse(source), throwsFormatException);
    }
  });
}
