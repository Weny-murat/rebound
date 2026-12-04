import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rebound/model.dart';

void main() {
  test(
    'common roles use same keys across specs and blocked keys fall back',
    () {
      for (final spec in catalogs.keys) {
        final p = Profile(spec);
        p.assignMovement('STRAFELEFT', 'A');
        p.assignMovement('STRAFERIGHT', 'D');
        p.suggest();
        expect(p.bindings[-5512], 'SHIFT-E', reason: spec);
        final interrupts = p.active
            .where((a) => p.sharedRoleKey(a) == 'SHIFT-R')
            .toList();
        if (interrupts.isNotEmpty) {
          expect(p.bindings[interrupts.first.id], 'SHIFT-R', reason: spec);
        }
        p.setExcludedKeys({'R'});
        expect(p.bindings.values.any((k) => k.split('-').last == 'R'), isFalse);
      }
    },
  );
  test(
    'shared roles preserve locks and manual bindings and mouse preference',
    () {
      final p = Profile('Death Knight · Frost')..suggest();
      p.assignSpell(47528, 'T');
      p.toggleBindingLock(47528);
      p.suggest();
      expect(p.bindings[47528], 'T');
      p.toggleBindingLock(47528);
      p.sideButtons = true;
      p.suggest();
      expect(p.bindings[47528], 'BUTTON4');
      p.assignSpell(47528, 'T');
      p.suggest(preserveBindings: true);
      expect(p.bindings[47528], 'T');
    },
  );
  test(
    'layout preferences round trip and legacy profiles retain compact behavior',
    () {
      final p = Profile('Warlock · Destruction')..suggest();
      expect(p.exportLoadout(), contains('REBOUND_SET:4:70305\nLAYOUT:FIXED'));
      expect(Profile.fromJson(p.toJson()).sharedRoleKeys, isTrue);
      p.fixedBarPositions = false;
      expect(Profile.fromJson(p.toJson()).fixedBarPositions, isFalse);
      expect(p.exportLoadout(), contains('LAYOUT:COMPACT'));
      final old = jsonDecode(p.toJson()) as Map<String, dynamic>;
      old.remove('fixedBarPositions');
      old.remove('sharedRoleKeys');
      final restored = Profile.fromJson(jsonEncode(old));
      expect(restored.fixedBarPositions, isFalse);
      expect(restored.sharedRoleKeys, isFalse);
      expect(restored.bindings, p.bindings);
    },
  );
}
