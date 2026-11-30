import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'custom_macro.dart';

const utilityKinds = {
  'ground': 'Ground mount',
  'flying': 'Flying mount',
  'water': 'Aquatic mount',
  'smart': 'Mount by environment',
  'flask': 'Flask',
  'potion': 'Combat potion',
  'invisibility': 'Invisibility potion',
  'item': 'Other usable item',
  'belt': 'Nitro Boosts / belt',
  'cloak': 'Engineering cloak',
  'trinket1': 'Upper trinket',
  'trinket2': 'Lower trinket',
};

String utilityMacroBody(
  String kind, {
  String target = '',
  String flying = '',
  String water = '',
}) {
  String value(String input) {
    final result = input.trim();
    if (result.isEmpty || RegExp(r'[\x00-\x1f\x7f;\[\]/]').hasMatch(result)) {
      throw const FormatException(
        'Enter an exact in-game name or positive item ID, without macro commands.',
      );
    }
    return result;
  }

  final slot = {'belt': 6, 'cloak': 15, 'trinket1': 13, 'trinket2': 14}[kind];
  String body;
  if (slot != null) {
    body = '#showtooltip $slot\n/use $slot';
  } else if (kind == 'smart') {
    body =
        '#showtooltip\n/cast [nomounted,nocombat,swimming] ${value(water)}; [nomounted,nocombat,flyable] ${value(flying)}; [nomounted,nocombat] ${value(target)}';
  } else if (['ground', 'flying', 'water'].contains(kind)) {
    body = '#showtooltip\n/cast [nomounted,nocombat] ${value(target)}';
  } else if (['flask', 'potion', 'invisibility', 'item'].contains(kind)) {
    var item = value(target);
    if (RegExp(r'^\d+$').hasMatch(item)) {
      if (int.tryParse(item) == null || int.parse(item) <= 0) {
        throw const FormatException('Item ID must be positive.');
      }
      item = 'item:$item';
    }
    body = '#showtooltip $item\n/use $item';
  } else {
    throw const FormatException('Choose a utility type.');
  }
  if (utf8.encode(body).length > 255) {
    throw const FormatException(
      'This macro exceeds 255 bytes. Use separate mount buttons or shorter names.',
    );
  }
  return body;
}

class UtilityMacroDialog extends StatefulWidget {
  const UtilityMacroDialog({super.key, required this.id});
  final int id;
  @override
  State<UtilityMacroDialog> createState() => _UtilityMacroDialogState();
}

class _UtilityMacroDialogState extends State<UtilityMacroDialog> {
  String kind = 'ground';
  final target = TextEditingController();
  final flying = TextEditingController();
  final water = TextEditingController();
  @override
  void dispose() {
    target.dispose();
    flying.dispose();
    water.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String? error;
    String? body;
    try {
      body = utilityMacroBody(
        kind,
        target: target.text,
        flying: flying.text,
        water: water.text,
      );
    } on FormatException catch (e) {
      error = e.message;
    }
    final equipment = ['belt', 'cloak', 'trinket1', 'trinket2'].contains(kind);
    final mount = ['ground', 'flying', 'water', 'smart'].contains(kind);
    Widget field(TextEditingController controller, String label) => TextField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      onChanged: (_) => setState(() {}),
    );
    return AlertDialog(
      title: const Text('Items & utility'),
      content: SizedBox(
        width: 540,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                initialValue: kind,
                isExpanded: true,
                items: [
                  for (final entry in utilityKinds.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                ],
                onChanged: (v) => setState(() {
                  kind = v!;
                  target.clear();
                }),
              ),
              if (!equipment)
                field(
                  target,
                  mount
                      ? (kind == 'smart'
                            ? 'Ground mount — exact spellbook name'
                            : 'Mount — exact spellbook name')
                      : 'Item — exact name or numeric item ID',
                ),
              if (kind == 'smart') ...[
                field(flying, 'Flying mount — exact spellbook name'),
                field(water, 'Aquatic mount — exact spellbook name'),
              ],
              const SizedBox(height: 12),
              Text(
                mount
                    ? 'Use mounts you own, with names in your game language. Swimming takes precedence over flying. Flyable areas may still require flying unlocks. This template never dismounts you.'
                    : equipment
                    ? 'Uses the currently equipped slot. The item must have the intended usable effect; Nitro requires a tinkered belt.'
                    : 'Use the consumable item ID, not its crafting spell or recipe ID. Requires the item in your bags; normal cooldowns apply.',
              ),
              const SizedBox(height: 12),
              const Text(
                'Manual placement: save, then assign a keyboard key. Bar 6 does not yet accept item/custom-macro actions. These templates do not take keys during Generate.',
              ),
              const SizedBox(height: 12),
              if (body != null) SelectableText(body) else Text(error!),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: body == null
              ? null
              : () => Navigator.pop(
                  context,
                  CustomMacro(
                    id: widget.id,
                    label: utilityKinds[kind]!,
                    macroName: 'RB${-widget.id}',
                    body: body!,
                    priority: null,
                  ),
                ),
          child: const Text('Review macro'),
        ),
      ],
    );
  }
}
