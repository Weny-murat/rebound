import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rebound/model.dart';
import 'package:rebound/macro_editor.dart';

CustomMacro burst(int id, {int priority = 40, String name = 'Burst'}) =>
    CustomMacro(
      id: id,
      label: 'Burst / Trinkets',
      macroName: name,
      body: '#showtooltip\n/use 13\n/use 14',
      priority: priority,
    );

void main() {
  test('Standalone macros get priority keys, persist, export exact text, and remove cleanly', () {
    final p = Profile('Warlock · Destruction')..suggest();
    final id = p.nextMacroId;
    p.upsertMacro(burst(id));
    expect(p.bindings[id]!.contains('-'), isFalse);
    final firstKey = p.bindings[id];
    expect(p.export(), startsWith('REBOUND:5:70305'));
    expect(p.export(), contains(burst(id).export(firstKey!)));
    final loaded = Profile.fromJson(p.toJson());
    expect(loaded.export(), p.export());
    expect(loaded.macros.single.body, burst(id).body);
    p.upsertMacro(burst(id, priority: 1));
    expect(
      p.bindings[id],
      firstKey,
    ); // Editing cannot silently move an existing key.
    p.suggest();
    expect(p.bindings[id]!.contains('-'), isFalse);
    p.removeMacro(id);
    expect(p.export(), startsWith('REBOUND:4:70305'));
    expect(p.bindings.containsKey(id), isFalse);
    expect(p.errors, isEmpty);
  });

  test('A spell macro takes over its key without bypassing talent and artifact availability', () {
    final p = Profile('Warlock · Destruction')..suggest();
    final original = p.bindings[348];
    final id = p.nextMacroId;
    p.upsertMacro(
      CustomMacro(
        id: id,
        label: 'Immolate + pet',
        macroName: 'ImmPet',
        body: '#showtooltip Immolate\n/petattack [@target,harm,nodead]\n/cast Immolate',
        priority: 13,
        replacesSpellId: 348,
      ),
    );
    expect(p.bindings[id], original);
    expect(p.bindings.containsKey(348), isFalse);
    expect(p.active.any((a) => a.id == 348), isFalse);
    final loaded = Profile.fromJson(p.toJson());
    expect(loaded.bindings[id], original);
    expect(loaded.active.any((a) => a.id == 348), isFalse);
    loaded.setSpellIncluded(id, false);
    expect(loaded.active.any((a) => a.id == 348), isTrue);
    loaded.setSpellIncluded(id, true);
    expect(loaded.active.any((a) => a.id == 348), isFalse);
    p.removeMacro(id);
    expect(p.bindings[348], original);
    p.selectTalent(6, 196447);
    p.upsertMacro(
      CustomMacro(
        id: id,
        label: 'CDF',
        macroName: 'CDF',
        body: '/cast Channel Demonfire',
        replacesSpellId: 196447,
      ),
    );
    expect(p.bindings[id], isNotNull);
    p.selectTalent(6, 215941);
    expect(p.available.any((a) => a.id == id), isFalse);
    expect(p.bindings.containsKey(id), isFalse);
    p.selectTalent(6, 196447);
    expect(p.bindings[id], isNotNull);
    expect(p.errors, isEmpty);
  });

  test('Custom text preserves UTF-8, conditions and newline framing; bad records fail closed', () {
    final m = CustomMacro(
      id: -1000000,
      label: 'Özel',
      macroName: 'Özel:burst',
      body: '#showtooltip\r\n/use [combat] 13\r\n/use 14',
    );
    final row = m.export('CTRL-SHIFT-R');
    expect(row.split('\n').length, 1);
    final encoded = row.split(':')[2].split('=')[0];
    final decoded = utf8.decode([
      for (var i = 0; i < encoded.length; i += 2)
        int.parse(encoded.substring(i, i + 2), radix: 16),
    ]);
    expect(decoded, '#showtooltip\n/use [combat] 13\n/use 14');
    final p = Profile('Warlock · Destruction')..suggest();
    p.upsertMacro(m);
    expect(
      () => p.upsertMacro(
        CustomMacro(
          id: -1000001,
          label: 'Other',
          macroName: m.macroName,
          body: '/use 14',
        ),
      ),
      throwsFormatException,
    );
    final data = jsonDecode(p.toJson()) as Map<String, dynamic>;
    (data['customMacros'] as List).add(m.toJson());
    expect(() => Profile.fromJson(jsonEncode(data)), throwsFormatException);
    expect(
      () => CustomMacro(
        id: -5512,
        label: 'Bad',
        macroName: 'Bad',
        body: '/use 13',
      ),
      throwsFormatException,
    );
    expect(
      () => CustomMacro(
        id: -1000000,
        label: 'Bad',
        macroName: 'Bad\nname',
        body: '/use 13',
      ),
      throwsFormatException,
    );
    expect(() => burst(-1000000, priority: 0), throwsFormatException);
  });

  testWidgets(
    'Add macro button supports paste, validation, editing and removal without chat',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final p = Profile('Warlock · Destruction')..suggest();
      var requestedWoWLibrary = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, refresh) => MacroPanel(
                profile: p,
                onChanged: () => refresh(() {}),
                onReadWoW: () => requestedWoWLibrary = true,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Choose from WoW'));
      await tester.pumpAndSettle();
      expect(requestedWoWLibrary, isTrue);
      expect(find.byKey(const ValueKey('macro-name')), findsNothing);
      await tester.tap(find.text('Add macro'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save macro'));
      await tester.pumpAndSettle();
      expect(p.macros, isEmpty);
      await tester.enterText(
        find.byKey(const ValueKey('macro-label')),
        'My burst',
      );
      await tester.enterText(find.byKey(const ValueKey('macro-name')), 'Burst');
      await tester.enterText(
        find.byKey(const ValueKey('macro-body')),
        '#showtooltip\n/use 13\n/use 14',
      );
      await tester.tap(find.text('Save macro'));
      await tester.pumpAndSettle();
      expect(p.macros.single.label, 'My burst');
      expect(p.bindings[p.macros.single.id], isNotNull);
      await tester.tap(find.byTooltip('Edit macro'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('macro-priority')),
        '10',
      );
      await tester.tap(find.text('Save macro'));
      await tester.pumpAndSettle();
      expect(p.macros.single.priority, 10);
      await tester.tap(find.byTooltip('Remove macro'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(p.macros, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}
