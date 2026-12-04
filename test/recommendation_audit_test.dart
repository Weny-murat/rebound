import 'package:flutter_test/flutter_test.dart';
import 'package:rebound/model.dart';

void main() {
  test(
    'All spec talent choices generate deterministic conflict-free bindings',
    () {
      for (final spec in catalogs.keys) {
        final p = Profile(spec);
        for (var row = 0; row < p.talentRows.length; row++) {
          for (final talent in p.talentRows[row]) {
            for (final mouse in [false, true]) {
              p.sideButtons = mouse;
              p.selectTalent(row, talent.id);
              p.suggest();
              expect(
                p.errors,
                isEmpty,
                reason: '$spec talent=${talent.id} mouse=$mouse',
              );
              final before = Map<int, String>.of(p.bindings);
              p.suggest();
              expect(
                p.bindings,
                before,
                reason: 'Generate must be deterministic',
              );
              final loaded = Profile.fromJson(p.toJson());
              expect(
                loaded.bindings,
                before,
                reason: 'Load must not rearrange',
              );
            }
          }
        }
      }
    },
  );

  test('Shared role reservations respect physical movement keys', () {
    final p = Profile('Death Knight · Frost');
    p.assignMovement('MOVEFORWARD', 'R');
    p.suggest();
    expect(p.bindings.values.any((k) => k.split('-').last == 'R'), isFalse);
    p.assignMovement('MOVEBACKWARD', 'F');
    p.suggest();
    expect(p.bindings.values.any((k) => k.split('-').last == 'F'), isFalse);
  });

  test(
    'Replacement macros inherit interrupt mouse role and lock round trip',
    () {
      final p = Profile('Death Knight · Frost')..sharedRoleKeys = false;
      p.sideButtons = true;
      p.suggest();
      expect(p.bindings[47528], 'BUTTON4');
      p.toggleBindingLock(47528);
      final id = p.nextMacroId;
      p.upsertMacro(
        CustomMacro(
          id: id,
          label: 'Interrupt',
          macroName: 'Interrupt',
          body: '/cast Mind Freeze',
          priority: 25,
          replacesSpellId: 47528,
        ),
      );
      expect(p.lockedBindings, contains(id));
      expect(p.lockedBindings, isNot(contains(47528)));
      p.suggest();
      expect(p.bindings[id], 'BUTTON4');
      p.toggleBindingLock(id);
      p.suggest();
      expect(p.bindings[id], 'BUTTON4');
      p.toggleBindingLock(id);
      p.removeMacro(id);
      p.suggest();
      expect(p.lockedBindings, contains(47528));
      expect(p.bindings[47528], 'BUTTON4');
      expect(p.errors, isEmpty);
    },
  );
}
