import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rebound/model.dart';
import 'package:rebound/legion_catalog.dart';

void main() {
  test(
    'Mage has exactly two travel menus and no individual destination spells',
    () {
      for (final spec in catalogs.keys.where((s) => s.startsWith('Mage'))) {
        final p = Profile(spec)..suggest();
        expect(p.available.where((a) => a.isFlyout).map((a) => a.name), [
          'Teleport',
          'Portal',
        ]);
        expect(
          p.available.any((a) => travelDestinations.containsKey(a.id)),
          isFalse,
        );
        expect(p.recommendation(-900001).automatic, isFalse);
        p.placeUtility(1, -900001);
        p.placeUtility(2, -900002);
        p.suggest();
        expect(p.exportLoadout(), contains('REBOUND_SET:4:70305'));
        expect(p.exportLoadout(), contains('SLOT:6:1:FLYOUT:TELEPORT'));
        expect(p.exportLoadout(), contains('SLOT:6:2:FLYOUT:PORTAL'));
        expect(Profile.fromJson(p.toJson()).utilitySlots, p.utilitySlots);
        expect(() => p.assignSpell(-900001, 'ALT-T'), throwsStateError);
      }
    },
  );
  test('Old destination slots merge and old keys/tracking retire without disturbing other locks', () {
    final p = Profile('Mage · Fire')..suggest();
    final id = p.active.first.id;
    p.toggleBindingLock(id);
    final before = Map<int, String>.of(p.bindings);
    final data = jsonDecode(p.toJson()) as Map<String, dynamic>;
    (data['abilities'] as List).removeWhere((a) => a['kind'] == 'flyout');
    for (final spell in [3561, 3567, 10059]) {
      (data['abilities'] as List).add({
        'id': spell,
        'name': 'Old destination',
        'role': 'Optional',
        'kind': 'spell',
      });
      (data['enabled'] as List).add(spell);
      (data['bindings'] as Map)['$spell'] = 'CTRL-9';
    }
    data['utilitySlots'] = {'1': 3561, '2': 3567, '3': 10059};
    final loaded = Profile.fromJson(jsonEncode(data));
    expect(loaded.utilitySlots, {1: -900001, 3: -900002});
    expect(loaded.bindings, before);
    expect(loaded.lockedBindings, contains(id));
    expect(loaded.travelMenusMigrated, isTrue);
    final druid = Profile('Druid · Balance')..suggest();
    final old = jsonDecode(druid.toJson()) as Map<String, dynamic>;
    (old['abilities'] as List).add({
      'id': 5225,
      'name': 'Track Humanoids',
      'role': 'Optional',
      'kind': 'spell',
    });
    old['utilitySlots'] = {'1': 5225};
    final clean = Profile.fromJson(jsonEncode(old));
    expect(clean.utilitySlots, isEmpty);
    expect(clean.available.any((a) => [5225, 210065].contains(a.id)), isFalse);
  });
  test('Hunter utility remains optional and has offline icons', () {
    for (final spec in catalogs.keys.where((s) => s.startsWith('Hunter'))) {
      final p = Profile(spec)..suggest();
      for (final id in [209997, 210000, 125050]) {
        expect(p.available.any((a) => a.id == id), isTrue);
        expect(p.bindings.containsKey(id), isFalse);
        expect(File('assets/spells/$id.png').readAsBytesSync().take(8), [
          137,
          80,
          78,
          71,
          13,
          10,
          26,
          10,
        ]);
      }
    }
  });
  test('Addon action allowlists match player spells, excluding menu IDs and passive diagnostics', () {
    final lua = File('addon/ReboundBridge/SpecCatalog.lua')
        .readAsStringSync()
        .split('ReboundSpecActions = {')
        .last;
    final matches = RegExp(r'\[(\d+)\] = \{([\d,]*)\}').allMatches(lua);
    final actions = {
      for (final m in matches)
        int.parse(m[1]!): m[2]!
            .split(',')
            .where((s) => s.isNotEmpty)
            .map(int.parse)
            .toSet(),
    };
    expect(actions.length, 36);
    for (final spec in catalogs.keys) {
      final p = Profile(spec);
      final expected = {
        for (final a in p.abilities)
          if (!a.isItem && !a.isFlyout) a.id,
        for (final row in p.talentRows)
          for (final t in row)
            for (final a in t.grants) a.id,
      };
      expect(actions[legionSpecs[spec]!['id']], expected, reason: spec);
    }
    expect(actions[267], isNot(contains(42223)));
    expect(actions[267], isNot(contains(108366)));
  });
}
