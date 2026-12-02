import 'package:flutter_test/flutter_test.dart';
import 'package:rebound/model.dart';
import 'package:rebound/elvui_bar_editor.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Generate preserves locks, blocks collisions, and resets only on explicit reset', () {
    final p = Profile('Warlock · Destruction')..suggest();
    p.assignSpell(29722, 'SHIFT-E');
    p.toggleBindingLock(29722);
    p.suggest();
    p.suggest();
    expect(p.bindings[29722], 'SHIFT-E');
    expect(p.bindings.values.where((v) => v == 'SHIFT-E').length, 1);
    expect(() => p.assignSpell(29722, 'R'), throwsStateError);
    expect(() => p.assignSpell(17962, 'SHIFT-E'), throwsStateError);
    expect(() => p.assignMovement('MOVEFORWARD', 'SHIFT-E'), throwsStateError);
    expect(() => p.setExcludedKeys({'E'}), throwsStateError);
    expect(() => p.setSpellIncluded(29722, false), throwsStateError);
    final loaded = Profile.fromJson(p.toJson())..suggest();
    expect(loaded.lockedBindings, contains(29722));
    expect(loaded.bindings[29722], 'SHIFT-E');
    loaded.resetKeyLayout();
    expect(loaded.lockedBindings, isEmpty);
  });
  test('Click-only Gateway and Ritual survive Generate, JSON and export without keys', () {
    final p = Profile('Warlock · Destruction')..suggest();
    p.placeUtility(1, 111771);
    p.placeUtility(2, 698);
    p.suggest();
    expect(p.bindings.containsKey(111771), isFalse);
    expect(p.bindings.containsKey(698), isFalse);
    final loaded = Profile.fromJson(p.toJson())..suggest();
    expect(loaded.utilitySlots, {1: 111771, 2: 698});
    expect(loaded.exportLoadout(), contains('REBOUND_SET:4:70305'));
    expect(loaded.exportLoadout(), contains('SLOT:6:1:111771'));
    expect(loaded.export(), isNot(contains('111771=')));
    loaded.placeUtility(3, 111771);
    expect(loaded.utilitySlots.containsKey(1), isFalse);
    loaded.assignSpell(111771, 'ALT-G');
    expect(loaded.utilitySlots.containsValue(111771), isFalse);
    loaded.toggleBindingLock(111771);
    expect(() => loaded.placeUtility(4, 111771), throwsStateError);
    expect(loaded.utilitySlots.containsKey(4), isFalse);
  });
  testWidgets('Bar slot picker places and clears a click-only spell', (
    tester,
  ) async {
    final p = Profile('Warlock · Destruction')..suggest();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, refresh) => ElvuiBarEditor(
                profile: p,
                onChanged: () => refresh(() {}),
                onAssign: (id, key) {
                  p.assignSpell(id, key);
                  refresh(() {});
                },
                onPick: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.ensureVisible(find.byKey(const ValueKey('utility-1')));
    await tester.tap(find.byKey(const ValueKey('utility-1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Demonic Gateway');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Demonic Gateway'));
    await tester.pumpAndSettle();
    expect(p.utilitySlots[1], 111771);
    expect(p.bindings.containsKey(111771), isFalse);
    await tester.tap(find.byKey(const ValueKey('utility-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear slot'));
    await tester.pumpAndSettle();
    expect(p.utilitySlots, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
