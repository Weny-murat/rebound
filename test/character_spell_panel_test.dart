import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rebound/character_spell_panel.dart';
import 'package:rebound/model.dart';

void main() {
  testWidgets(
    'review is read only; optional add preserves layout and blocks duplicates',
    (tester) async {
      final p = Profile('Warlock · Destruction')..suggest();
      final before = Map.of(p.bindings);
      var changes = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CharacterSpellPanel(
                profile: p,
                onChanged: () => changes++,
              ),
            ),
          ),
        ),
      );
      await tester.enterText(
        find.byType(TextField).first,
        'REBOUND_BOOK:1:70305\nSPEC:267\nspell:26297:${macroHex('Berserking')}:${macroHex('General')}',
      );
      await tester.tap(find.text('Review spellbook'));
      await tester.pumpAndSettle();
      expect(changes, 0);
      expect(find.text('Berserking'), findsOneWidget);
      await tester.ensureVisible(find.text('Add optional'));
      await tester.tap(find.text('Add optional'));
      await tester.pumpAndSettle();
      expect(changes, 1);
      expect(p.bindings, before);
      expect(find.text('In library'), findsOneWidget);
      expect(p.enabled.contains(26297), isFalse);
      await tester.enterText(
        find.byType(TextField).first,
        'REBOUND_BOOK:1:70305\nSPEC:267',
      );
      await tester.pumpAndSettle();
      expect(find.text('In library'), findsNothing);
      await tester.ensureVisible(find.text('Review spellbook'));
      await tester.tap(find.text('Review spellbook'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Not present in this export'), findsOneWidget);
      expect(changes, 1);
      await tester.ensureVisible(find.text('Remove'));
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(changes, 2);
      expect(p.bindings, before);
      expect(p.abilities.any((a) => a.id == 26297), isFalse);
      expect(tester.takeException(), isNull);
    },
  );
}
