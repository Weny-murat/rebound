import 'package:flutter_test/flutter_test.dart';
import 'package:rebound/legion_catalog.dart';
import 'package:rebound/model.dart';

void main() {
  test('All Legion classes and specs have complete offline talent trees', () {
    expect(catalogs.length, 36);
    expect(legionSpecs.values.map((s) => s['classId']).toSet().length, 12);
    expect(legionSpecs.values.map((s) => s['id']).toSet().length, 36);
    expect(talentTrees.keys.toSet(), catalogs.keys.toSet());
    for (final entry in catalogs.entries) {
      expect(
        entry.value.map((a) => a.id).toSet().length,
        entry.value.length,
        reason: entry.key,
      );
      expect(entry.value.every((a) => a.name.isNotEmpty), isTrue);
      expect(
        entry.value.where((a) => a.id == artifactAbilities[entry.key]).length,
        1,
      );
      for (final row in talentTrees[entry.key]!) {
        expect(row.map((t) => t.id).toSet().length, 3);
      }
    }
  });

  test('Every spec works with three full talent builds in both PvE modes', () {
    for (final spec in catalogs.keys) {
      for (final mode in pveModes.keys) {
        for (var column = 0; column < 3; column++) {
          final p = Profile(spec)..setPveMode(mode);
          for (var row = 0; row < 7; row++) {
            p.selectTalent(row, p.talentRows[row][column].id);
          }
          expect(p.errors, isEmpty, reason: '$spec $mode column $column');
          final saved = Profile.fromJson(p.toJson());
          expect(saved.export(), p.export(), reason: spec);
          expect(p.bindings.keys.any(p.hiddenAbilities.contains), isFalse);
        }
      }
    }
  });

  test(
    'Passive talents do not become spell bindings; replacements are reversible',
    () {
      final mage = Profile('Mage · Frost')..suggest();
      mage.selectTalent(0, 205024); // Lonely Winter.
      expect(
        mage.available.any((a) => a.id == 31687 || a.id == 205024),
        isFalse,
      );
      mage.selectTalent(0, null);
      expect(mage.available.any((a) => a.id == 31687), isTrue);
      mage.selectTalent(1, 212653); // Shimmer.
      expect(mage.available.any((a) => a.id == 1953), isFalse);
      expect(mage.bindings[212653], isNotNull);
      mage.selectTalent(1, null);
      expect(mage.bindings.containsKey(212653), isFalse);
      expect(mage.bindings[1953], isNotNull);
      final unholy = Profile('Death Knight · Unholy')..suggest();
      unholy.selectTalent(2, 207311);
      expect(unholy.bindings.containsKey(55090), isFalse);
      expect(unholy.bindings[207311], isNotNull);
    final enhancement = Profile('Shaman · Enhancement')..suggest();
    enhancement.selectTalent(6, 246035); // Boulderfist modifies Rockbiter in 7.3.5.
    expect(enhancement.available.any((a) => a.id == 246035), isFalse);
    expect(enhancement.bindings[193786], isNotNull);
    expect(enhancement.bindings.containsKey(187837), isFalse);
    enhancement.selectTalent(4, 210727); // Overcharge makes Lightning Bolt core.
    expect(enhancement.bindings[187837], isNotNull);
    },
  );

  test('Demonology has Felguard and independent Service Felguard', () {
    final p = Profile('Warlock · Demonology')..suggest();
    expect(p.activePet, 'felguard');
    expect(p.recommendationReason(119898), contains('Felstorm'));
    p.selectTalent(5, 108501);
    expect(p.bindings[111898], isNotNull);
    p.setActivePet('imp');
    expect(p.servicePet, 'felguard');
    expect(p.bindings[111898], isNotNull);
    final other = Profile('Warlock · Destruction');
    expect(other.availablePets.containsKey('felguard'), isFalse);
    expect(() => other.setServicePet('felguard'), throwsArgumentError);
  });

  test(
    'Healers get core heals; interrupts get mouse access; Druid gets Rebirth',
    () {
      for (final spec in [
        'Priest · Holy',
        'Priest · Discipline',
        'Paladin · Holy',
        'Monk · Mistweaver',
        'Druid · Restoration',
        'Shaman · Restoration',
      ]) {
        final p = Profile(spec)..suggest();
        expect(
          p.active.where((a) => p.recommendation(a.id).priority! <= 22).length,
          greaterThanOrEqualTo(5),
        );
      }
      final mage = Profile('Mage · Fire')..sideButtons = true;
      mage.suggest();
      expect(mage.bindings[2139], 'BUTTON4');
      final druid = Profile('Druid · Restoration')..mouseoverCombatRez = true;
      druid.suggest();
      expect(druid.export(), contains('MACRO:20484='));
      expect(combatRezMacroText(20484), contains('Rebirth'));
      expect(Profile('Demon Hunter · Havoc').talentLevels, [
        99,
        100,
        102,
        104,
        106,
        108,
        110,
      ]);
    },
  );
}
