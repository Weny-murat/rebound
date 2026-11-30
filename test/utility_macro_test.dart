import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rebound/macro_editor.dart';
import 'package:rebound/model.dart';
import 'package:rebound/utility_macro.dart';

void main() {
  testWidgets('Utility preset opens review and saves as a manual macro', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final p = Profile('Warlock · Destruction');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MacroPanel(profile: p, onChanged: () {}),
        ),
      ),
    );
    await tester.tap(find.text('Items & utility'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Test Horse');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review macro'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('/cast [nomounted,nocombat] Test Horse'),
      findsWidgets,
    );
    await tester.tap(find.text('Save macro'));
    await tester.pumpAndSettle();
    expect(p.macros.single.priority, isNull);
    expect(p.bindings[p.macros.single.id], isNull);
  });
  test('Items use item IDs rather than inventory slot numbers', () {
    expect(
      utilityMacroBody('potion', target: '5512'),
      '#showtooltip item:5512\n/use item:5512',
    );
    expect(
      utilityMacroBody('flask', target: 'Test Flask'),
      '#showtooltip Test Flask\n/use Test Flask',
    );
    expect(utilityMacroBody('belt'), '#showtooltip 6\n/use 6');
    expect(utilityMacroBody('cloak'), '#showtooltip 15\n/use 15');
    expect(utilityMacroBody('trinket1'), contains('/use 13'));
    expect(utilityMacroBody('trinket2'), contains('/use 14'));
  });
  test('Mount templates prioritize water and never dismount', () {
    final text = utilityMacroBody(
      'smart',
      target: 'Horse',
      flying: 'Drake',
      water: 'Turtle',
    );
    expect(
      text,
      contains(
        '[nomounted,nocombat,swimming] Turtle; [nomounted,nocombat,flyable] Drake; [nomounted,nocombat] Horse',
      ),
    );
    expect(text, isNot(contains('/dismount')));
    expect(
      () => utilityMacroBody('smart', target: 'Horse'),
      throwsFormatException,
    );
    expect(
      () => utilityMacroBody('item', target: 'Stone\n/run x()'),
      throwsFormatException,
    );
    expect(
      () => utilityMacroBody('ground', target: 'Horse; other'),
      throwsFormatException,
    );
    expect(() => utilityMacroBody('item', target: '0'), throwsFormatException);
    expect(
      () => utilityMacroBody('ground', target: List.filled(260, 'a').join()),
      throwsFormatException,
    );
  });
  test(
    'Utility macro stays manual, persists and uses existing exact-body export',
    () {
      final p = Profile('Warlock · Destruction')..suggest();
      final id = p.nextMacroId;
      final body = utilityMacroBody('belt');
      p.upsertMacro(
        CustomMacro(
          id: id,
          label: 'Nitro Boosts',
          macroName: 'RBNitro',
          body: body,
          priority: null,
        ),
      );
      expect(p.bindings[id], isNull);
      p.assignSpell(id, 'CTRL-X');
      final restored = Profile.fromJson(p.toJson());
      expect(restored.errors, isEmpty);
      expect(restored.macros.single.body, body);
      expect(
        restored.export(),
        contains(restored.macros.single.export('CTRL-X')),
      );
      expect(
        restored.available.where((a) => a.id == -5512).single.name,
        'Use Healthstone',
      );
    },
  );
}
