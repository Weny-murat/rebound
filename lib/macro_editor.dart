import 'package:material_ui/material_ui.dart';

import 'model.dart';
import 'utility_macro.dart';

class MacroPanel extends StatelessWidget {
  const MacroPanel({
    super.key,
    required this.profile,
    required this.onChanged,
    this.onReadWoW,
  });
  final Profile profile;
  final VoidCallback onChanged;
  final VoidCallback? onReadWoW;
  Future<void> edit(BuildContext context, [CustomMacro? existing]) async {
    final result = await showDialog<CustomMacro>(
      context: context,
      builder: (_) => MacroDialog(profile: profile, existing: existing),
    );
    if (result != null) {
      profile.upsertMacro(result);
      onChanged();
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Custom macros',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              FilledButton.icon(
                onPressed: () => edit(context),
                icon: const Icon(Icons.add),
                label: const Text('Add macro'),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final preset = await showDialog<CustomMacro>(
                    context: context,
                    builder: (_) => UtilityMacroDialog(id: profile.nextMacroId),
                  );
                  if (preset != null && context.mounted) {
                    await edit(context, preset);
                  }
                },
                icon: const Icon(Icons.inventory_2_outlined),
                label: const Text('Items & utility'),
              ),
              if (onReadWoW != null)
                OutlinedButton.icon(
                  onPressed: onReadWoW,
                  icon: const Icon(Icons.folder_open),
                  label: const Text('Choose from WoW'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            onReadWoW == null
                ? 'Add a named macro or paste its exact in-game text. The addon verifies or creates it when applying your saved set.'
                : 'Add macro opens a blank editor. Choose from WoW lists saved game macros with their exact names and text. Macros already in this profile are hidden from that list.',
          ),
          for (final macro in profile.macros)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(macro.label),
              subtitle: Text(
                '${macro.macroName} · ${macro.priority == null ? 'Manual' : 'Priority ${macro.priority}'} · ${profile.bindings[macro.id] ?? 'Not bound'}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Edit macro',
                    onPressed: () => edit(context, macro),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'Remove macro',
                    onPressed: () async {
                      final remove = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text('Remove ${macro.label}?'),
                          content: const Text(
                            'Remove it from this profile. The in-game macro is kept. A replaced spell becomes available again.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Remove'),
                            ),
                          ],
                        ),
                      );
                      if (remove == true) {
                        profile.removeMacro(macro.id);
                        onChanged();
                      }
                    },
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

class MacroDialog extends StatefulWidget {
  const MacroDialog({super.key, required this.profile, this.existing});
  final Profile profile;
  final CustomMacro? existing;
  @override
  State<MacroDialog> createState() => _MacroDialogState();
}

class _MacroDialogState extends State<MacroDialog> {
  late final label = TextEditingController(text: widget.existing?.label ?? '');
  late final macroName = TextEditingController(
    text: widget.existing?.macroName ?? '',
  );
  late final body = TextEditingController(text: widget.existing?.body ?? '');
  late final priority = TextEditingController(
    text: '${widget.existing?.priority ?? 40}',
  );
  late bool automatic =
      widget.existing == null || widget.existing!.priority != null;
  late int? replacement = widget.existing?.replacesSpellId;
  String? error;
  @override
  void dispose() {
    label.dispose();
    macroName.dispose();
    body.dispose();
    priority.dispose();
    super.dispose();
  }

  void save() {
    try {
      final rank = automatic ? int.tryParse(priority.text) : null;
      if (automatic && rank == null) {
        throw const FormatException('Priority must be a number from 1 to 99.');
      }
      final macro = CustomMacro(
        id: widget.existing?.id ?? widget.profile.nextMacroId,
        label: label.text.trim().isEmpty
            ? macroName.text.trim()
            : label.text.trim(),
        macroName: macroName.text.trim(),
        body: body.text,
        priority: rank,
        replacesSpellId: replacement,
      );
      if (widget.profile.macros.any(
        (m) =>
            m.id != macro.id &&
            (m.macroName == macro.macroName ||
                (replacement != null && m.replacesSpellId == replacement)),
      )) {
        throw const FormatException(
          'That macro name or replacement spell is already in this profile.',
        );
      }
      if (widget.profile.macroFor(macro.id) == null &&
          widget.profile.macros.length >= 32) {
        throw const FormatException(
          'A profile supports up to 32 custom macros.',
        );
      }
      Navigator.pop(context, macro);
    } on FormatException catch (e) {
      setState(() => error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final spells = <int, String>{
      for (final a in widget.profile.abilities)
        if (!a.isItem) a.id: a.name,
      for (final row in widget.profile.talentRows)
        for (final t in row)
          for (final a in t.grants) a.id: a.name,
    };
    if (replacement != null) {
      spells.putIfAbsent(replacement!, () => 'Spell $replacement');
    }
    final sorted = spells.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return AlertDialog(
      title: Text(
        widget.existing == null ? 'Add custom macro' : 'Edit custom macro',
      ),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const ValueKey('macro-label'),
                controller: label,
                decoration: const InputDecoration(
                  labelText: 'Display name (optional)',
                  hintText: 'Burst / Trinkets',
                ),
              ),
              TextField(
                key: const ValueKey('macro-name'),
                controller: macroName,
                decoration: const InputDecoration(
                  labelText: 'Exact in-game macro name',
                  helperText: 'Unique name. New macros: up to 16 UTF-8 bytes.',
                ),
              ),
              TextField(
                key: const ValueKey('macro-body'),
                controller: body,
                minLines: 5,
                maxLines: 10,
                decoration: const InputDecoration(
                  labelText: 'Macro text',
                  helperText: 'New macros: up to 255 UTF-8 bytes. Existing macros are never overwritten.',
                  helperMaxLines: 2,
                  hintText: 'Write or paste the complete macro here.',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                key: const ValueKey('macro-replacement'),
                initialValue: replacement ?? 0,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Use instead of spell (optional)',
                ),
                items: [
                  const DropdownMenuItem(
                    value: 0,
                    child: Text('Standalone action — e.g. Burst'),
                  ),
                  for (final spell in sorted)
                    DropdownMenuItem(
                      value: spell.key,
                      child: Text(spell.value),
                    ),
                ],
                onChanged: (id) =>
                    setState(() => replacement = id == 0 ? null : id),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Include in automatic recommendations'),
                value: automatic,
                onChanged: (value) => setState(() => automatic = value),
              ),
              TextField(
                key: const ValueKey('macro-priority'),
                controller: priority,
                enabled: automatic,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Priority (1–99)',
                  helperText: 'Lower comes first. 1–22: Normal keys first. 23–99: Shift first.',
                  helperMaxLines: 2,
                ),
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final preset in {
                    10: 'Frequent · 10',
                    28: 'Emergency · 28',
                    40: 'Burst · 40',
                    60: 'Utility · 60',
                  }.entries)
                    ActionChip(
                      label: Text(preset.value),
                      onPressed: () => setState(() {
                        automatic = true;
                        priority.text = '${preset.key}';
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Save assigns a vacant key or inherits the replaced spell’s key. Existing macro keys are preserved. Generate recommended layout reapplies priorities; you can also drag the macro to a key.',
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: save, child: const Text('Save macro')),
      ],
    );
  }
}
