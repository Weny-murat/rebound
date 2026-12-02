import 'package:material_ui/material_ui.dart';

import 'model.dart';
import 'keyboard_board.dart';

/// Mirrors Bridge's fixed ElvUI rows. Bar 6 is independent of key bindings.
class ElvuiBarEditor extends StatelessWidget {
  const ElvuiBarEditor({
    super.key,
    required this.profile,
    required this.onChanged,
    required this.onAssign,
    required this.onPick,
  });
  final Profile profile;
  final VoidCallback onChanged;
  final void Function(int, String) onAssign;
  final void Function(String) onPick;
  static const keys = [
    '1',
    '2',
    '3',
    '4',
    '5',
    'Q',
    'E',
    'R',
    'T',
    'F',
    'G',
    'S',
  ];

  void place(BuildContext context, int slot, int id) {
    try {
      profile.placeUtility(slot, id);
      onChanged();
    } on StateError catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> pick(BuildContext context, int slot) async {
    var query = '';
    final id = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: Text('Bar 6 · button $slot · click only'),
          content: SizedBox(
            width: 420,
            height: 360,
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: 'Search spells'),
                  onChanged: (v) => refresh(() => query = v.toLowerCase()),
                ),
                Expanded(
                  child: ListView(
                    children: [
                      for (final a in profile.available.where(
                        (a) =>
                            !a.isMacro &&
                            !a.isItem &&
                            '${a.name} ${a.id}'.toLowerCase().contains(query),
                      ))
                        ListTile(
                          leading: SpellIcon(ability: a, size: 28),
                          title: Text(a.name),
                          onTap: () => Navigator.pop(context, a.id),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, 0),
              child: const Text('Clear slot'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
    if (id == null || !context.mounted) return;
    if (id == 0) {
      profile.utilitySlots.remove(slot);
      onChanged();
    } else {
      place(context, slot, id);
    }
  }

  Widget cell(
    BuildContext context,
    String label,
    Ability? ability,
    VoidCallback tap,
    void Function(int) drop,
    String key,
  ) => DragTarget<int>(
    onAcceptWithDetails: (d) => drop(d.data),
    builder: (context, candidates, rejected) {
      final tile = Tooltip(
        message: '${ability?.name ?? 'Empty'} · $label',
        child: InkWell(
          onTap: tap,
          child: Container(
            key: ValueKey(key),
            width: 46,
            height: 54,
            decoration: BoxDecoration(
              color: candidates.isEmpty
                  ? const Color(0xff10141d)
                  : const Color(0xff30534d),
              border: Border.all(color: const Color(0xff465565)),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Stack(
              children: [
                if (ability != null)
                  Center(child: SpellIcon(ability: ability, size: 36)),
                Positioned(
                  top: 0,
                  left: 2,
                  child: Container(
                    color: const Color(0xe610141d),
                    child: Text(label, style: const TextStyle(fontSize: 9)),
                  ),
                ),
                if (ability != null &&
                    profile.lockedBindings.contains(ability.id))
                  const Positioned(
                    bottom: 1,
                    right: 1,
                    child: Icon(Icons.lock, size: 12),
                  ),
              ],
            ),
          ),
        ),
      );
      if (ability == null) return tile;
      return Draggable<int>(
        data: ability.id,
        feedback: Material(child: SpellIcon(ability: ability, size: 40)),
        child: tile,
      );
    },
  );
  @override
  Widget build(BuildContext context) {
    Ability? spell(int? id) =>
        profile.available.where((a) => a.id == id).firstOrNull;
    final extras = profile.active.where((a) {
      final key = profile.bindings[a.id];
      return key != null &&
          ![
            for (final p in ['', 'SHIFT-', 'ALT-', 'CTRL-'])
              ...keys.map((k) => '$p$k'),
          ].contains(key);
    }).toList();
    return Card(
      color: const Color(0xff18202b),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ElvUI action bars',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Text(
              'Bridge layout preview, not your live ElvUI profile. Drop spells on a key slot or use Bar 6 for click-only actions.',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
            for (final row in const {
              'Normal · Bar 2': '',
              'Shift · Bar 3': 'SHIFT-',
              'Alt · Bar 4': 'ALT-',
              'Ctrl · Bar 5': 'CTRL-',
            }.entries)
              if (profile.fixedBarPositions ||
                  profile.active.any(
                    (a) => keys.any(
                      (k) => profile.bindings[a.id] == '${row.value}$k',
                    ),
                  ))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(row.key),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final k in keys)
                              cell(
                                context,
                                '${row.value}$k',
                                profile.active
                                    .where(
                                      (a) =>
                                          profile.bindings[a.id] ==
                                          '${row.value}$k',
                                    )
                                    .firstOrNull,
                                () => onPick('${row.value}$k'),
                                (id) => onAssign(id, '${row.value}$k'),
                                'elvui-${row.value}$k',
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            if (extras.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Extra keys · Bar 1 (game keeps available positions)',
                    ),
                    Wrap(
                      children: [
                        for (final a in extras)
                          cell(
                            context,
                            profile.bindings[a.id]!,
                            a,
                            () => onPick(profile.bindings[a.id]!),
                            (id) => onAssign(id, profile.bindings[a.id]!),
                            'extra-${a.id}',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            const Text('Bar 6 · click only · no key binding'),
            const Text(
              'Drop Gateway, Ritual or another spell here to remove its key and keep it out of Generate. These 12 buttons appear in two columns on the right in game.',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (var slot = 1; slot <= 12; slot++)
                  cell(
                    context,
                    '$slot',
                    spell(profile.utilitySlots[slot]),
                    () => pick(context, slot),
                    (id) => place(context, slot, id),
                    'utility-$slot',
                  ),
              ],
            ),
            const Text(
              'Requires the updated Bridge addon and Native bars when saving the set. Existing manual actions are protected.',
              style: TextStyle(fontSize: 12, color: Colors.amber),
            ),
          ],
        ),
      ),
    );
  }
}
