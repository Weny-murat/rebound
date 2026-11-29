import 'package:material_ui/material_ui.dart';

import 'character_snapshot.dart';
import 'macro_editor.dart';
import 'model.dart';

class GameLibrary extends StatefulWidget {
  const GameLibrary({
    super.key,
    required this.scan,
    required this.profile,
    required this.onLoad,
    required this.onChanged,
  });
  final CharacterScan scan;
  final Profile profile;
  final Future<bool> Function(CharacterSnapshot) onLoad;
  final VoidCallback onChanged;
  @override
  State<GameLibrary> createState() => _GameLibraryState();
}

class _GameLibraryState extends State<GameLibrary> {
  int selected = 0;
  String? error;
  bool loading = false;
  Future<void> add([GameMacro? macro]) async {
    try {
      final existing = widget.profile.macros
          .where((m) => m.macroName == macro?.name)
          .firstOrNull;
      final result = await showDialog<CustomMacro>(
        context: context,
        builder: (_) => MacroDialog(
          profile: widget.profile,
          existing: macro == null
              ? null
              : CustomMacro(
                  id: existing?.id ?? widget.profile.nextMacroId,
                  label: existing?.label ?? macro.name,
                  macroName: macro.name,
                  body: macro.body,
                  priority: existing?.priority ?? 40,
                  replacesSpellId: existing?.replacesSpellId,
                ),
        ),
      );
      if (result != null) {
        widget.profile.upsertMacro(result);
        widget.onChanged();
        if (mounted) setState(() => error = null);
      }
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final character = widget.scan.characters[selected];
    final addedNames = widget.profile.macros.map((m) => m.macroName).toSet();
    final remaining = character.macros
        .where((macro) => !addedNames.contains(macro.name))
        .toList();
    return AlertDialog(
      title: const Text('Characters & macros from WoW'),
      content: SizedBox(
        width: 660,
        height: 520,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<int>(
              initialValue: selected,
              isExpanded: true,
              items: [
                for (var i = 0; i < widget.scan.characters.length; i++)
                  DropdownMenuItem(
                    value: i,
                    child: Text(
                      '${widget.scan.characters[i].name} — ${widget.scan.characters[i].realm}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: loading
                  ? null
                  : (value) => setState(() => selected = value!),
            ),
            const SizedBox(height: 12),
            Text(
              '${character.spec ?? 'Cached macros — build unavailable'} · ${remaining.length} macros available to add',
            ),
            Text(
              'File/snapshot time: ${character.capturedAt!.toLocal()}\n${character.spec == null ? 'Character folder found; spec/talents are not saved yet. Send to WoW, fully restart once, enable Rebound Bridge for this character, then /reload and read again.' : 'Use /reload in WoW, then Read characters to refresh.'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              'Equipped items: ${character.equipment.length} · Learned catalog spells: ${character.known.length}',
            ),
            FilledButton.icon(
              onPressed: loading || character.spec == null
                  ? null
                  : () async {
                      setState(() => loading = true);
                      try {
                        if (await widget.onLoad(character) && context.mounted) {
                          Navigator.pop(context);
                        }
                      } catch (e) {
                        if (mounted) setState(() => error = '$e');
                      } finally {
                        if (mounted) setState(() => loading = false);
                      }
                    },
              icon: const Icon(Icons.person_outline),
              label: const Text('Use character build'),
            ),
            const SizedBox(height: 12),
            const Text(
              'Choose a macro to add its exact name/text and set its key priority.',
            ),
            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.redAccent)),
            if (widget.scan.errors.isNotEmpty)
              Text(
                '${widget.scan.errors.length} unreadable snapshot file(s) were skipped.',
              ),
            Expanded(
              child: ListView(
                children: [
                  if (remaining.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        character.macros.isEmpty
                            ? 'No saved macros for this character. After creating macros in WoW, use /reload and read again.'
                            : 'No macros left to add. Manage added macros in the Macros tab.',
                      ),
                    ),
                  for (final macro in remaining)
                    ListTile(
                      title: Text(macro.name),
                      subtitle: Text(
                        macro.fromCache
                            ? '${macro.characterOnly ? 'Character' : 'General'} macro · saved cache'
                            : macro.characterOnly
                            ? 'Character macro · slot ${macro.slot}'
                            : 'General macro · slot ${macro.slot}',
                      ),
                      trailing: const Icon(Icons.add),
                      onTap: loading ? null : () => add(macro),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        FilledButton.icon(
          onPressed: loading ? null : () => add(),
          icon: const Icon(Icons.add),
          label: const Text('New macro'),
        ),
        TextButton(
          onPressed: loading ? null : () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
