import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rebound/model.dart';

void main() {
  test('All specs: included optional actions cannot skip an available lower layer', () {
    const keys = [
      'S',
      'A',
      'D',
      'W',
      'E',
      'Q',
      'R',
      'F',
      '1',
      '2',
      '3',
      '4',
      'T',
      'G',
      'Z',
      'X',
      'C',
      'V',
      '5',
    ];
    const layers = ['', 'SHIFT-', 'ALT-', 'CTRL-'];
    for (final spec in catalogs.keys) {
      for (final excluded in <Set<String>>[
        {},
        {'E', 'Q', 'R', 'F', 'T', 'G', 'Z', 'X', 'C', 'V'},
      ]) {
        for (final preserve in [false, true]) {
          final p = Profile(spec)..sharedRoleKeys = false;
          p.setExcludedKeys(excluded);
          p.suggest();
          final before = Map<int, String>.of(p.bindings);
          for (final a in p.available.toList()) {
            if (a.id != -900001 && a.id != -900002) {
              p.setSpellIncluded(a.id, true);
            }
          }
          p.suggest(preserveBindings: preserve);
          if (preserve) {
            for (final entry in before.entries) {
              expect(p.bindings[entry.key], entry.value);
            }
          }
          for (final key in p.bindings.values) {
            final layer = key.startsWith('CTRL-')
                ? 3
                : key.startsWith('ALT-')
                ? 2
                : key.startsWith('SHIFT-')
                ? 1
                : 0;
            for (var lower = 0; lower < layer; lower++) {
              for (final base in keys.where(
                (k) =>
                    !p.movement.containsValue(k) &&
                    !excluded.contains(k) &&
                    p.suitableSuggestedKey(
                      p.active.firstWhere((a) => p.bindings[a.id] == key),
                      '${layers[lower]}$k',
                    ),
              )) {
                expect(
                  p.bindings.containsValue('${layers[lower]}$base'),
                  isTrue,
                  reason:
                      '$spec preserve=$preserve assigns $key before ${layers[lower]}$base',
                );
              }
            }
          }
          expect(p.bindings.values.any(p.isKeyExcluded), isFalse);
          expect(p.bindings.values.toSet().length, p.bindings.length);
        }
      }
    }
  });

  test(
    'All specs fill normal keys before unreserved automatic modifier keys',
    () {
      const normal = [
        'S',
        'A',
        'D',
        'W',
        'E',
        'Q',
        'R',
        'F',
        '1',
        '2',
        '3',
        '4',
        'T',
        'G',
        'Z',
        'X',
        'C',
        'V',
        '5',
      ];
      for (final spec in catalogs.keys) {
        for (final roles in [false, true]) {
          final p = Profile(spec)..sharedRoleKeys = roles;
          p.assignMovement('STRAFELEFT', 'A');
          p.assignMovement('STRAFERIGHT', 'D');
          p.movement.remove('MOVEBACKWARD');
          p.suggest();
          if (p.active.any((a) {
            final key = p.bindings[a.id];
            return key != null &&
                key.contains('-') &&
                p.recommendation(a.id).automatic &&
                !(roles && p.sharedRoleKey(a) == key);
          })) {
            for (final key in normal.where(
              (k) => k != 'S' && !p.movement.containsValue(k),
            )) {
              expect(
                p.bindings.containsValue(key),
                isTrue,
                reason: '$spec roles=$roles left $key empty',
              );
            }
          }
          expect(p.bindings.values.toSet().length, p.bindings.length);
        }
      }
    },
  );

  test('WW fills mobile 3/4 and respects locked modified keys and excluded numbers', () {
    final spec = catalogs.keys.singleWhere((s) => s.contains('Windwalker'));
    final p = Profile(spec)..suggest();
    for (final key in ['3', '4']) {
      expect(
        p.bindings.containsValue(key),
        isTrue,
        reason: 'WW left $key empty',
      );
    }
    final id = p.bindings.keys.first;
    p.assignSpell(id, 'SHIFT-4');
    p.lockedBindings.add(id);
    p.setExcludedKeys({'2'});
    p.suggest();
    expect(p.bindings[id], 'SHIFT-4');
    expect(p.bindings.values.any(p.isKeyExcluded), isFalse);
    expect(p.bindings.containsValue('3'), isTrue);
    expect(p.bindings.containsValue('4'), isTrue);
  });

  test('Artifact is available and legacy disabled profiles preserve other bindings', () {
    final p = Profile('Warlock · Destruction')..suggest();
    expect(p.bindings[196586], isNotNull);
    expect(p.bindings[196586], isNot(contains('-')));
    final before = Map<int, String>.of(p.bindings)..remove(196586);
    final disabled = jsonDecode(p.toJson()) as Map<String, dynamic>;
    disabled['artifactAbilityEnabled'] = false;
    (disabled['bindings'] as Map).remove('196586');
    final migrated = Profile.fromJson(jsonEncode(disabled));
    expect(migrated.bindings[196586], isNotNull);
    expect(
      jsonDecode(migrated.toJson()).containsKey('artifactAbilityEnabled'),
      isFalse,
    );
    for (final entry in before.entries) {
      expect(migrated.bindings[entry.key], entry.value);
    }
    final legacy = jsonDecode(p.toJson()) as Map<String, dynamic>;
    (legacy['abilities'] as List).removeWhere((a) => a['id'] == 196586);
    (legacy['bindings'] as Map).remove('196586');
    (legacy['enabled'] as List).remove(196586);
    final loaded = Profile.fromJson(jsonEncode(legacy));
    expect(loaded.bindings[196586], isNotNull);
    for (final entry in before.entries) {
      expect(loaded.bindings[entry.key], entry.value);
    }
    expect(loaded.errors, isEmpty);
  });

  test(
    'Life Tap follows Destruction talents and respects manual inclusion',
    () {
      final p = Profile('Warlock · Destruction')..suggest();
      expect(p.bindings[1454], isNotNull);
      final before = Map<int, String>.of(p.bindings)..remove(1454);
      p.selectTalent(1, 205148);
      expect(p.bindings.containsKey(1454), isFalse);
      expect(p.available.any((a) => a.id == 1454), isTrue);
      expect(p.bindings, before);
      p.selectTalent(1, 235157);
      expect(p.bindings[1454], isNotNull);
      expect(p.recommendationReason(1454), contains('Empowered Life Tap'));
      p.assignSpell(1454, 'ALT-B');
      p.selectTalent(1, 205148);
      expect(p.bindings[1454], 'ALT-B');
      final affliction = Profile('Warlock · Affliction')..suggest();
      expect(affliction.recommendation(1454).priority, 22);
    },
  );
  test('Legacy localized roles refresh without changing saved bindings', () {
    final p = Profile('Warlock · Destruction')..sideButtons = true;
    p.suggest();
    final data = jsonDecode(p.toJson()) as Map<String, dynamic>;
    for (final ability in data['abilities'] as List) {
      if (ability['id'] == 104773) ability['role'] = 'Savunma';
    }
    final loaded = Profile.fromJson(jsonEncode(data));
    expect(loaded.bindings, p.bindings);
    expect(
      loaded.abilities.firstWhere((a) => a.id == 104773).role,
      'Defensive',
    );
    loaded.suggest();
    expect(loaded.bindings[104773], 'BUTTON5');
  });
  test('Stationary casts use forward-finger keys; shared mobile roles stay accessible', () {
    final p = Profile('Warlock · Destruction');
    p.assignMovement('STRAFELEFT', 'A');
    p.assignMovement('STRAFERIGHT', 'D');
    p.selectTalent(5, 108503);
    p.suggest();
    expect(p.bindings[29722], '2');
    expect(p.bindings[17962], 'E');
    expect(p.bindings[-5512], 'SHIFT-E');
    expect(p.bindings[20707], 'SHIFT-Q');
    expect(p.bindings.containsValue('SHIFT-1'), isFalse);
    expect(p.errors, isEmpty);
  });

  test('Forward-compatible Shift letters precede Shift numbers across specs', () {
    const letters = [
      'E',
      'Q',
      'R',
      'F',
      'S',
      'D',
      'A',
      'W',
      'C',
      'V',
      'X',
      'T',
      'G',
      'Z',
    ];
    for (final spec in catalogs.keys) {
      for (final excluded in <Set<String>>[
        {},
        {'E'},
        {'E', 'R', 'F', 'C'},
      ]) {
        final p = Profile(spec);
        p.assignMovement('STRAFELEFT', 'A');
        p.assignMovement('STRAFERIGHT', 'D');
        p.setExcludedKeys(excluded);
        if (p.bindings.values.any(
          (key) => RegExp(r'^SHIFT-[1-5]$').hasMatch(key),
        )) {
          for (final key in letters.where(
            (key) =>
                !p.movement.containsValue(key) &&
                !excluded.contains(key) &&
                !p.conflictsWithForward(key) &&
                key != 'S',
          )) {
            expect(
              p.bindings.containsValue('SHIFT-$key'),
              isTrue,
              reason: '$spec left Shift-$key unused before a number',
            );
          }
        }
        expect(p.bindings.values.any(p.isKeyExcluded), isFalse);
        expect(p.errors, isEmpty);
      }
    }
  });

  test('Freed S gets frequent rotation, summons stay optional and combat utility uses free Normal keys', () {
    final p = Profile('Warlock · Destruction');
    p.movement.remove('MOVEBACKWARD');
    p.selectTalent(5, 108503);
    p.selectTalent(6, 196447);
    p.suggest();
    expect(p.bindings.containsKey(18540), isFalse);
    expect(p.bindings.containsKey(1122), isFalse);
    expect(p.bindings[29722], 'S');
    expect(
      p.bindings.values.any(
        (key) => ['W', 'A', 'D'].contains(key.split('-').last),
      ),
      isFalse,
    );
    expect(p.bindings[104773], 'SHIFT-F');
    expect(p.bindings[234153]!.contains('-'), isFalse);
    expect(p.bindings[196447]!.contains('-'), isFalse);
    p.setSpellIncluded(18540, true);
    p.suggest();
    expect(p.bindings[18540], isNotNull);
    expect(p.bindings[18540], isNot(startsWith('ALT-')));
    expect(p.bindings[104773], 'SHIFT-F');
  });

  test('Every spec spreads standard keyboard recommendations across Normal and Shift', () {
    for (final spec in catalogs.keys) {
      final p = Profile(spec)..suggest();
      expect(
        p.bindings.values.any((key) => !key.contains('-')),
        isTrue,
        reason: spec,
      );
      expect(
        p.bindings.values.any((key) => key.startsWith('SHIFT-')),
        isTrue,
        reason: spec,
      );
      expect(p.errors, isEmpty);
    }
  });

  test(
    'Version 2 automatic Doomguard on S is removed while movement is preserved',
    () {
      final p = Profile('Warlock · Destruction');
      p.movement.remove('MOVEBACKWARD');
      final data = jsonDecode(p.toJson()) as Map<String, dynamic>;
      data['recommendationVersion'] = 2;
      data['bindings']['18540'] = 'S';
      final restored = Profile.fromJson(jsonEncode(data));
      expect(restored.recommendationMigrated, isTrue);
      expect(restored.bindings.containsKey(18540), isFalse);
      expect(restored.bindings[29722], 'S');
      expect(restored.bindings[104773], startsWith('SHIFT-'));
    },
  );
  test('Freed movement keys remain eligible while forward-finger casts take precedence', () {
    for (final action in [
      'MOVEFORWARD',
      'MOVEBACKWARD',
      'TURNLEFT',
      'TURNRIGHT',
    ]) {
      final p = Profile('Warlock · Destruction');
      final key = p.movement.remove(action)!;
      p.suggest();
      expect(
        p.bindings[29722],
        action == 'TURNLEFT' || action == 'TURNRIGHT' ? '2' : key,
      );
      p.setExcludedKeys({key});
      expect(
        p.bindings.values.any((binding) => binding.split('-').last == key),
        isFalse,
      );
      expect(p.errors, isEmpty);
    }
  });

  test(
    'Talent edits preserve custom bindings, removals and unrelated spells',
    () {
      final p = Profile('Warlock · Destruction')..suggest();
      p.assignSpell(29722, 'S');
      p.assignSpell(104773, 'SHIFT-B');
      p.setSpellIncluded(5782, false);
      final before = Map<int, String>.of(p.bindings);
      p.selectTalent(6, 196447);
      for (final entry in before.entries) {
        expect(p.bindings[entry.key], entry.value);
      }
      expect(p.bindings[196447], isNotNull);
      expect(p.bindings.containsKey(5782), isFalse);
      p.selectTalent(6, null);
      expect(p.bindings, before);
      final restored = Profile.fromJson(p.toJson());
      restored.selectTalent(6, 196447);
      for (final entry in before.entries) {
        expect(restored.bindings[entry.key], entry.value);
      }
      expect(restored.errors, isEmpty);
    },
  );

  test('Every talent change keeps bindings of still recommended spells', () {
    for (final spec in catalogs.keys) {
      final p = Profile(spec)..suggest();
      for (var row = 0; row < p.talentRows.length; row++) {
        for (final talent in p.talentRows[row]) {
          final before = Map<int, String>.of(p.bindings);
          p.selectTalent(row, talent.id);
          for (final ability in p.active) {
            if (before.containsKey(ability.id)) {
              expect(
                p.bindings[ability.id],
                before[ability.id],
                reason: '$spec ${talent.name} ${ability.name}',
              );
            }
          }
          expect(
            p.bindings.keys.every((id) => p.active.any((a) => a.id == id)),
            isTrue,
          );
          expect(p.errors, isEmpty, reason: '$spec ${talent.name}');
        }
      }
    }
  });
  test('Sacrifice and petless builds do not waste bindings on preparation or funnel', () {
    final p = Profile('Warlock · Destruction');
    p.selectTalent(5, 108503);
    for (final id in [
      108503,
      755,
      119898,
      6201,
      29893,
      698,
      126,
      5697,
      688,
      697,
      691,
      712,
    ]) {
      expect(p.available.any((a) => a.id == id), isTrue);
      expect(
        p.bindings.containsKey(id),
        isFalse,
        reason: 'Unexpected auto binding for $id',
      );
      expect(p.active.any((a) => a.id == id), isFalse);
    }
    expect(p.errors, isEmpty);
    expect(p.export(), isNot(contains('755=')));
    expect(p.recommendationReason(755), contains('Sacrifice'));
    p.setSpellIncluded(108503, true);
    p.suggest();
    expect(p.bindings[108503], isNotNull);
    expect(p.recommendationReason(108503), contains('Manually included'));
    final restored = Profile.fromJson(p.toJson());
    restored.suggest();
    expect(restored.bindings[108503], isNotNull);
  });

  test(
    'Channel Demonfire gets a reachable key before utilities under exclusions',
    () {
      final p = Profile('Warlock · Destruction');
      p.assignMovement('STRAFELEFT', 'A'); // Frees Q while D stays movement.
      p.selectTalent(5, 108503);
      p.selectTalent(6, 196447);
      p.setExcludedKeys({'1', '2', '3', '4', '5'});
      final key = p.bindings[196447];
      expect(key, isNotNull);
      expect(key, isNot(startsWith('CTRL-')));
      expect(key, isNot(startsWith('ALT-')));
      expect(p.movement.containsValue(key!.split('-').last), isFalse);
      expect(p.bindings.containsKey(755), isFalse);
      expect(p.bindings.values.any(p.isKeyExcluded), isFalse);
      expect(p.errors, isEmpty);
      p.setExcludedKeys(safeKeys.toSet());
      expect(p.bindings[196447], isNull);
      expect(
        p.errors.any(
          (e) => e.contains('Channel Demonfire') && e.contains('easy key'),
        ),
        isTrue,
      );
    },
  );

  test('Pet choice and Supremacy select appropriate combat actions', () {
    final p = Profile('Warlock · Affliction');
    p.selectTalent(5, 108501);
    expect(p.bindings[111897], isNotNull);
    for (final id in [111859, 111895, 111896]) {
      expect(p.bindings.containsKey(id), isFalse);
    }
    p.setActivePet('imp');
    expect(p.bindings[111897], isNotNull);
    p.setServicePet('imp');
    expect(p.bindings[111859], isNotNull);
    expect(p.bindings.containsKey(111897), isFalse);
    p.selectTalent(5, 152107);
    expect(p.bindings.containsKey(1122), isFalse);
    expect(p.bindings.containsKey(18540), isFalse);
    p.setActivePet('none');
    expect(p.bindings.containsKey(119898), isFalse);
  });

  test('Legacy profiles migrate automatic spam without losing ergonomics or talents', () {
    final p = Profile('Warlock · Destruction');
    p.selectTalent(5, 108503);
    p.setExcludedKeys({'G'});
    p.movementLocked = true;
    final data = jsonDecode(p.toJson()) as Map<String, dynamic>;
    data.remove('recommendationVersion');
    data['bindings']['755'] = 'Q';
    data['enabled'].add(755);
    final restored = Profile.fromJson(jsonEncode(data));
    expect(restored.recommendationMigrated, isTrue);
    expect(restored.bindings.containsKey(755), isFalse);
    expect(restored.selectedTalents[5], 108503);
    expect(restored.excludedKeys, {'G'});
    expect(restored.movementLocked, isTrue);
  });
}
