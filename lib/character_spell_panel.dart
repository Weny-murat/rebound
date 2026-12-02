import 'package:material_ui/material_ui.dart';

import 'character_spells.dart';
import 'model.dart';

class CharacterSpellPanel extends StatefulWidget {
  const CharacterSpellPanel({
    super.key,
    required this.profile,
    required this.onChanged,
  });
  final Profile profile;
  final VoidCallback onChanged;
  @override
  State<CharacterSpellPanel> createState() => _CharacterSpellPanelState();
}

class _CharacterSpellPanelState extends State<CharacterSpellPanel> {
  final input = TextEditingController();
  CharacterSpellbook? book;
  String message = '', query = '';
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Text(
        'In WoW: /rb → Character spells → Ctrl+C. Paste below, then review. '
        'Racial, profession and current pet actions are optional; adding one preserves your layout. '
        'Pet casts need the matching pet and use your client language. Re-export after changing character, spec or pet.',
      ),
      const SizedBox(height: 12),
      TextField(
        controller: input,
        onChanged: (_) => setState(() {
          book = null;
          message = 'Review the edited export before adding actions.';
        }),
        maxLines: 5,
        decoration: const InputDecoration(
          labelText: 'Character spellbook export',
          border: OutlineInputBorder(),
        ),
      ),
      OutlinedButton(
        onPressed: () {
          setState(() {
            book = null;
            try {
              final parsed = CharacterSpellbook.parse(input.text);
              if (!parsed.matches(widget.profile)) {
                throw const FormatException(
                  'Select the exported character’s spec first.',
                );
              }
              book = parsed;
              message =
                  '${parsed.spells.length} active entries. Review replacements and utility actions before assigning keys.';
            } on FormatException catch (e) {
              message = e.message;
            }
          });
        },
        child: const Text('Review spellbook'),
      ),
      Text(message),
      if (CharacterSpellbook.importedActions(widget.profile).isNotEmpty) ...[
        const SizedBox(height: 12),
        const Text('Previously imported actions'),
        const Text(
          'Missing from an export can mean a different character, pet or talent. Nothing is removed automatically. Removing here affects this web profile; game changes require a new import.',
        ),
        for (final action in CharacterSpellbook.importedActions(widget.profile))
          ListTile(
            title: Text(action.name),
            subtitle: Text(
              book == null
                  ? 'Review a fresh export to check availability.'
                  : book!.hasImportedAction(widget.profile, action)
                  ? 'Present in this export'
                  : 'Not present in this export — check character, pet and talents',
            ),
            trailing: TextButton(
              onPressed: widget.profile.lockedBindings.contains(action.id)
                  ? null
                  : () {
                      try {
                        CharacterSpellbook.removeImported(
                          widget.profile,
                          action.id,
                        );
                        widget.onChanged();
                        setState(
                          () => message =
                              '${action.name} removed from this profile. Other bindings were preserved.',
                        );
                      } on FormatException catch (e) {
                        setState(() => message = e.message);
                      }
                    },
              child: Text(
                widget.profile.lockedBindings.contains(action.id)
                    ? 'Locked'
                    : 'Remove',
              ),
            ),
          ),
      ],
      if (book != null) ...[
        TextField(
          decoration: const InputDecoration(labelText: 'Search actions'),
          onChanged: (value) => setState(() => query = value.toLowerCase()),
        ),
        for (final spell in book!.spells.where(
          (s) => '${s.name} ${s.source} ${s.id}'.toLowerCase().contains(query),
        ))
          ListTile(
            title: Text(spell.name),
            subtitle: Text(
              '${spell.source} · ${spell.id}${spell.pet ? ' · Pet macro (key only)' : ''}',
            ),
            trailing: TextButton(
              onPressed: book!.contains(widget.profile, spell)
                  ? null
                  : () {
                      try {
                        book!.add(widget.profile, spell);
                        widget.onChanged();
                        setState(
                          () => message =
                              '${spell.name} added. Assign a key or choose Include in suggestions when needed.',
                        );
                      } on FormatException catch (e) {
                        setState(() => message = e.message);
                      }
                    },
              child: Text(
                book!.contains(widget.profile, spell)
                    ? 'In library'
                    : 'Add optional',
              ),
            ),
          ),
      ],
    ],
  );
}
