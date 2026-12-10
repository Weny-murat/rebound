import 'dart:convert';

import 'talent_data.dart';
import 'travel_menus.dart';
export 'travel_menus.dart';
import 'legion_catalog.dart';
import 'custom_macro.dart';
export 'custom_macro.dart';
import 'recommendation_rules.dart';
export 'recommendation_rules.dart' show petNames, serviceSpells;

class Talent {
  Talent(Map<String, dynamic> data)
    : id = data['id'] as int,
      name = data['name'] as String,
      description = data['description'] as String,
      grants = (data['grants'] as List)
          .map(
            (a) => Ability(
              a['id'] as int,
              a['name'] as String,
              a['role'] as String? ?? 'Talent',
            ),
          )
          .toList(),
      replaces = (data['replaces'] as List).cast<int>();
  final int id;
  final String name, description;
  final List<Ability> grants;
  final List<int> replaces;
}

final talentTrees =
    <String, dynamic>{
      ...jsonDecode(talentJson) as Map<String, dynamic>,
      for (final entry in legionSpecs.entries)
        if (entry.value['talents'] != null) entry.key: entry.value['talents'],
    }.map(
      (spec, rows) => MapEntry(
        spec,
        (rows as List)
            .map(
              (row) => (row as List)
                  .map((t) => Talent(t as Map<String, dynamic>))
                  .toList(),
            )
            .toList(),
      ),
    );

const movementLabels = {
  'MOVEFORWARD': 'Forward',
  'MOVEBACKWARD': 'Backward / backpedal',
  'TURNLEFT': 'Turn Left',
  'TURNRIGHT': 'Turn Right',
  'STRAFELEFT': 'Strafe Left',
  'STRAFERIGHT': 'Strafe Right',
};
const defaultMovement = {
  'MOVEFORWARD': 'W',
  'MOVEBACKWARD': 'S',
  'TURNLEFT': 'A',
  'TURNRIGHT': 'D',
  'STRAFELEFT': 'Q',
  'STRAFERIGHT': 'E',
};

class Ability {
  const Ability(this.id, this.name, this.role)
    : isItem = false,
      isMacro = false,
      macroIcon = null,
      flyout = null;
  const Ability.item(int itemId, this.name, this.role)
    : id = -itemId,
      isItem = true,
      isMacro = false,
      macroIcon = null,
      flyout = null;
  const Ability.macro(this.id, this.name, this.macroIcon)
    : role = 'Custom macro',
      isItem = false,
      isMacro = true,
      flyout = null;
  const Ability.flyout(this.id, this.name, this.flyout, this.macroIcon)
    : role = 'Travel menu',
      isItem = false,
      isMacro = false;
  final String? flyout;
  bool get isFlyout => flyout != null;
  final int id;
  final bool isItem;
  final bool isMacro;
  final int? macroIcon;
  int get gameId => isItem ? -id : id;
  int get iconId => macroIcon ?? (isItem && gameId == 5512 ? 6201 : gameId);
  final String name;
  final String role;
}

// Curated castable abilities: TauriShoot class/spec data. Triggered effects and
// passive ranks in the source are deliberately excluded.
const warlockCommon = [
  Ability.item(5512, 'Use Healthstone', 'Healing'),
  Ability(1454, 'Life Tap', 'Resource'),
  Ability(234153, 'Drain Life', 'Healing'),
  Ability(5782, 'Fear', 'Control'),
  Ability(6201, 'Create Healthstone', 'Utility'),
  Ability(755, 'Health Funnel', 'Pet'),
  Ability(126, 'Eye of Kilrogg', 'Utility'),
  Ability(5697, 'Unending Breath', 'Utility'),
  Ability(710, 'Banish', 'Control'),
  Ability(119898, 'Command Demon', 'Pet'),
  Ability(698, 'Ritual of Summoning', 'Utility'),
  Ability(20707, 'Soulstone', 'Utility'),
  Ability(1098, 'Enslave Demon', 'Control'),
  Ability(29893, 'Create Soulwell', 'Utility'),
  Ability(111771, 'Demonic Gateway', 'Movement'),
  Ability(688, 'Summon Imp', 'Pet'),
  Ability(697, 'Summon Voidwalker', 'Pet'),
  Ability(712, 'Summon Succubus', 'Pet'),
  Ability(691, 'Summon Felhunter', 'Pet'),
  Ability(18540, 'Summon Doomguard', 'Pet'),
  Ability(1122, 'Summon Infernal', 'Pet'),
];
const deathKnightCommon = [
  Ability.item(5512, 'Use Healthstone', 'Healing'),
  Ability(50977, 'Death Gate', 'Utility'),
  Ability(56222, 'Dark Command', 'Control'),
  Ability(3714, 'Path of Frost', 'Utility'),
  Ability(111673, 'Control Undead', 'Control'),
  Ability(61999, 'Raise Ally', 'Utility'),
  Ability(48792, 'Icebound Fortitude', 'Defensive'),
  Ability(212552, 'Wraith Walk', 'Movement'),
  Ability(45524, 'Chains of Ice', 'Control'),
];
final catalogs = <String, List<Ability>>{
  'Warlock · Destruction': [
    Ability(29722, 'Incinerate', 'Frequent use'),
    Ability(348, 'Immolate', 'Frequent use'),
    Ability(17962, 'Conflagrate', 'Frequent use'),
    Ability(116858, 'Chaos Bolt', 'Frequent use'),
    Ability(5740, 'Rain of Fire', 'Area effect'),
    Ability(196586, 'Dimensional Rift', 'Artifact'),
    Ability(80240, 'Havoc', 'Utility'),
    Ability(104773, 'Unending Resolve', 'Defensive'),
    ...warlockCommon,
  ],
  'Warlock · Affliction': [
    Ability(216698, 'Reap Souls', 'Artifact'),
    Ability(980, 'Agony', 'Frequent use'),
    Ability(172, 'Corruption', 'Frequent use'),
    Ability(30108, 'Unstable Affliction', 'Frequent use'),
    Ability(198590, 'Drain Soul', 'Frequent use'),
    Ability(27243, 'Seed of Corruption', 'Area effect'),
    Ability(104773, 'Unending Resolve', 'Defensive'),
    ...warlockCommon,
  ],
  'Death Knight · Frost': [
    Ability(190778, "Sindragosa's Fury", 'Artifact'),
    Ability(47568, 'Empower Rune Weapon', 'Utility'),
    Ability(49020, 'Obliterate', 'Frequent use'),
    Ability(49143, 'Frost Strike', 'Frequent use'),
    Ability(49184, 'Howling Blast', 'Frequent use'),
    Ability(51271, 'Pillar of Frost', 'Utility'),
    Ability(47528, 'Mind Freeze', 'Interrupt'),
    Ability(48707, 'Anti-Magic Shell', 'Defensive'),
    Ability(49576, 'Death Grip', 'Utility'),
    Ability(49998, 'Death Strike', 'Healing'),
    Ability(196770, 'Remorseless Winter', 'Area effect'),
    ...deathKnightCommon,
  ],
  'Death Knight · Blood': [
    Ability(205223, 'Consumption', 'Artifact'),
    Ability(206930, 'Heart Strike', 'Frequent use'),
    Ability(195182, 'Marrowrend', 'Frequent use'),
    Ability(49998, 'Death Strike', 'Frequent use'),
    Ability(50842, 'Blood Boil', 'Area effect'),
    Ability(43265, 'Death and Decay', 'Area effect'),
    Ability(47528, 'Mind Freeze', 'Interrupt'),
    Ability(55233, 'Vampiric Blood', 'Defensive'),
    Ability(48707, 'Anti-Magic Shell', 'Defensive'),
    Ability(49576, 'Death Grip', 'Utility'),
    Ability(221562, 'Asphyxiate', 'Control'),
    Ability(49028, 'Dancing Rune Weapon', 'Defensive'),
    Ability(195292, "Death's Caress", 'Utility'),
    Ability(108199, "Gorefiend's Grasp", 'Control'),
    ...deathKnightCommon,
  ],
  for (final entry in legionSpecs.entries)
    if (entry.value['abilities'] != null)
      entry.key: [
        for (final a in entry.value['abilities'] as List)
          Ability(a['id'] as int, a['name'] as String, a['role'] as String),
        if (entry.key.startsWith('Mage')) ...[
          const Ability.flyout(-900001, 'Teleport', 'TELEPORT', 3561),
          const Ability.flyout(-900002, 'Portal', 'PORTAL', 10059),
        ],
        const Ability.item(5512, 'Use Healthstone', 'Healing'),
      ],
};

const keyboardRows = [
  ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '*', '-'],
  ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P', 'Ğ', 'Ü'],
  ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', 'Ş', 'İ'],
  ['Z', 'X', 'C', 'V', 'B', 'N', 'M', 'Ö', 'Ç', '.'],
];
const keyboardLayouts = {'tr': 'Turkish Q', 'en': 'English Q'};
const pveModes = {'raid': 'Raid', 'dungeon': 'Dungeon / Mythic+'};
final artifactAbilities = {
  for (final entry in legionSpecs.entries)
    entry.key: entry.value['artifact'] as int,
};
const combatRezMacros = {
  20707: 'ReboundSoulstone',
  61999: 'ReboundRaiseAlly',
  20484: 'ReboundRebirth',
};
const combatRezNames = {
  20707: 'Soulstone',
  61999: 'Raise Ally',
  20484: 'Rebirth',
};
String combatRezMacroText(int id) =>
    '#showtooltip ${combatRezNames[id]}\n/cast [@mouseover,help,dead][help,dead] ${combatRezNames[id]}';
const englishKeyboardRows = [
  ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '-', '='],
  ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P', '[', ']'],
  ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', ';', "'"],
  ['Z', 'X', 'C', 'V', 'B', 'N', 'M', ',', '.', '/'],
];
const safeKeys = [
  'W',
  'A',
  'S',
  'D',
  'UP',
  'DOWN',
  'LEFT',
  'RIGHT',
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
  'Z',
  'X',
  'C',
  'V',
  'B',
];
const systemKeys = {
  'Q': 'Strafe Left',
  'E': 'Strafe Right',
  'R': 'Reply to whisper',
  'T': 'Attack',
  'F': 'Assist target',
  'G': 'Last enemy',
  'Z': 'Sheathe weapon',
  'X': 'Sit',
  'C': 'Character window',
  'V': 'Nameplates',
  'B': 'Bags',
};

class Profile {
  Profile(this.spec) : abilities = List.of(catalogs[spec]!), enabled = {} {
    if (spec == 'Warlock · Demonology') {
      activePet = 'felguard';
      servicePet = 'felguard';
    }
    enabled.addAll(
      available.where((a) => recommendation(a.id).automatic).map((a) => a.id),
    );
  }
  final String spec;
  final List<Ability> abilities;
  final Set<int> enabled;
  final List<CustomMacro> macros = [];
  CustomMacro? macroFor(int id) => macros.where((m) => m.id == id).firstOrNull;
  int get nextMacroId =>
      macros.fold(-999999, (value, m) => m.id < value ? m.id : value) - 1;
  bool _macroIncluded(CustomMacro m) =>
      recommendationOverrides[m.id] ?? m.priority != null;

  void upsertMacro(CustomMacro macro) {
    final previous = macroFor(macro.id);
    if (macros.any(
      (m) =>
          m.id != macro.id &&
          (m.macroName == macro.macroName ||
              (macro.replacesSpellId != null &&
                  m.replacesSpellId == macro.replacesSpellId)),
    )) {
      throw const FormatException(
        'Each macro name and replacement spell must be unique.',
      );
    }
    if (previous == null && macros.length >= 32) {
      throw const FormatException('A profile supports up to 32 custom macros.');
    }
    final inherited = bindings[macro.id] ?? bindings[macro.replacesSpellId];
    final inheritsLock =
        lockedBindings.contains(macro.id) ||
        lockedBindings.contains(macro.replacesSpellId);
    macros.removeWhere((m) => m.id == macro.id);
    macros.add(macro);
    if (_macroIncluded(macro) && inherited != null) {
      bindings[macro.id] = inherited;
      if (inheritsLock) {
        lockedBindings.remove(macro.replacesSpellId);
        lockedBindings.add(macro.id);
      }
    }
    suggest(preserveBindings: true);
  }

  void removeMacro(int id) {
    final macro = macroFor(id);
    if (macro == null) return;
    final wasLocked = lockedBindings.remove(id);
    final key = bindings.remove(id);
    macros.removeWhere((m) => m.id == id);
    enabled.remove(id);
    recommendationOverrides.remove(id);
    if (macro.replacesSpellId != null &&
        key != null &&
        !bindings.containsValue(key)) {
      bindings[macro.replacesSpellId!] = key;
      if (wasLocked) lockedBindings.add(macro.replacesSpellId!);
    }
    suggest(preserveBindings: true);
  }

  final Map<int, String> bindings = {};
  final Map<String, String> movement = Map.of(defaultMovement);
  final Map<int, int> selectedTalents = {};
  bool sideButtons = false;
  bool fixedBarPositions = true;
  bool sharedRoleKeys = true;
  Ability roleAbility(Ability a) {
    final replacement = macroFor(a.id)?.replacesSpellId;
    return [
          ...abilities,
          ...chosenTalents.expand((t) => t.grants),
        ].where((spell) => spell.id == replacement).firstOrNull ??
        a;
  }

  String? sharedRoleKey(Ability action) {
    final a = roleAbility(action);
    if (a.id == -5512) return 'SHIFT-E';
    if ([20707, 61999, 20484].contains(a.id)) return 'SHIFT-Q';
    if (a.role == 'Interrupt' ||
        a.id == 47528 ||
        (a.id == 119898 && ['felhunter', 'doomguard'].contains(activePet))) {
      return sideButtons ? 'BUTTON4' : 'SHIFT-R';
    }
    if (a.role == 'Defensive') return sideButtons ? 'BUTTON5' : 'SHIFT-F';
    if (a.role == 'Mobility' ||
        [111400, 212552, 48018].contains(a.id) ||
        [
          'Blink',
          'Shimmer',
          'Roll',
          'Chi Torpedo',
          'Sprint',
          'Dash',
          'Heroic Leap',
          'Divine Steed',
          'Fel Rush',
          'Disengage',
          'Spirit Walk',
        ].contains(a.name)) {
      return 'SHIFT-V';
    }
    return null;
  }

  String keyboardLayout = 'tr';
  String keyboardAppearance = 'classic';
  bool mouseoverCombatRez = false;
  List<List<String>> get displayedKeyboardRows =>
      keyboardLayout == 'en' ? englishKeyboardRows : keyboardRows;
  String activePet = 'felhunter';
  String servicePet = 'felhunter';
  String pveMode = 'raid';
  String setName = '';
  Map<String, String> get availablePets => {
    for (final entry in petNames.entries)
      if ((entry.key != 'felguard' || spec == 'Warlock · Demonology') &&
          (!['doomguard', 'infernal'].contains(entry.key) ||
              selectedTalents.containsValue(152107)))
        entry.key: entry.value,
  };
  Map<String, int> get availableServicePets => {
    for (final entry in serviceSpells.entries)
      if (entry.key != 'felguard' || spec == 'Warlock · Demonology')
        entry.key: entry.value,
  };
  List<int> get talentLevels =>
      (legionSpecs[spec]!['talentLevels'] as List).cast<int>();
  void setServicePet(String pet) {
    if (!availableServicePets.containsKey(pet)) {
      throw ArgumentError('Invalid Service pet.');
    }
    servicePet = pet;
    suggest(preserveBindings: true);
  }

  void setPveMode(String mode) {
    if (!pveModes.containsKey(mode)) throw ArgumentError('Invalid PvE mode.');
    pveMode = mode;
    suggest(preserveBindings: true);
  }

  final Map<int, bool> recommendationOverrides = {};
  bool recommendationMigrated = false;
  bool travelMenusMigrated = false;
  Recommendation recommendation(int id) {
    if (abilities.any((a) => a.id == id && a.role.startsWith('Character / '))) {
      return const Recommendation(
        null,
        'Character spellbook action: optional; check race, profession and current availability.',
      );
    }
    if (id == -900001 || id == -900002) {
      return const Recommendation(
        null,
        'Travel menu: place on Bar 6. Opens your learned destinations in the native WoW flyout; no individual destination keys.',
      );
    }
    final macro = macroFor(id);
    if (macro != null) {
      return Recommendation(
        macro.priority,
        'Macro: ${macro.macroName} · ${macro.priority == null ? 'manual inclusion' : 'priority ${macro.priority}'}',
      );
    }
    return recommendAbility(
      id,
      spec,
      selectedTalents.values.toSet(),
      activePet,
      servicePet: servicePet,
      pveMode: pveMode,
    );
  }

  String recommendationReason(int id) =>
      '${recommendationOverrides[id] == true
          ? 'Manually included · '
          : recommendationOverrides[id] == false
          ? 'Manually excluded · '
          : ''}${recommendation(id).reason}';
  void setSpellIncluded(int id, bool value) {
    if (value && (id == -900001 || id == -900002)) {
      throw StateError(
        'Place travel menus on Bar 6; they are native click-only flyouts.',
      );
    }
    if (!value && lockedBindings.contains(id)) {
      throw StateError('Unlock this binding first.');
    }
    if (value) utilitySlots.removeWhere((slot, spell) => spell == id);
    recommendationOverrides[id] = value;
    if (value) {
      enabled.add(id);
    } else {
      enabled.remove(id);
      bindings.remove(id);
    }
    if (macroFor(id) != null) suggest(preserveBindings: true);
  }

  void setActivePet(String pet) {
    if (!availablePets.containsKey(pet)) {
      throw ArgumentError('Invalid pet for current talents.');
    }
    activePet = pet;
    suggest(preserveBindings: true);
  }

  final Set<int> lockedBindings = {};
  final Map<int, int> utilitySlots = {}; // Bar 6: button (1–12) -> spell ID.
  bool isSpellKeyLocked(String key) =>
      lockedBindings.any((id) => bindings[id] == key);
  void toggleBindingLock(int id) {
    if (lockedBindings.remove(id)) return;
    if (bindings[id] != null && enabled.contains(id)) lockedBindings.add(id);
  }

  void placeUtility(int slot, int id) {
    if (slot < 1 ||
        slot > 12 ||
        !available.any((a) => a.id == id && !a.isMacro && !a.isItem)) {
      throw StateError('Choose an available spell for Bar 6.');
    }
    if (lockedBindings.contains(id)) {
      throw StateError(
        'Unlock this binding before moving it to a click-only bar.',
      );
    }
    utilitySlots.removeWhere((other, value) => value == id);
    utilitySlots[slot] = id;
    setSpellIncluded(id, false);
  }

  bool movementLocked = false;
  final Set<String> excludedKeys = {};
  bool isKeyExcluded(String binding) =>
      excludedKeys.contains(binding.split('-').last);
  void setExcludedKeys(Set<String> keys) {
    if (keys.any(
      (key) => !safeKeys.contains(key) && !['BUTTON4', 'BUTTON5'].contains(key),
    )) {
      throw ArgumentError('Invalid excluded key.');
    }
    if (movementLocked && movement.values.any(keys.contains)) {
      throw StateError('Unlock movement before excluding its keys.');
    }
    if (lockedBindings.any(
      (id) => keys.contains(bindings[id]?.split('-').last),
    )) {
      throw StateError('Unlock spell bindings before excluding their keys.');
    }
    excludedKeys
      ..clear()
      ..addAll(keys);
    movement.removeWhere((action, key) => isKeyExcluded(key));
    suggest();
  }

  void resetKeyLayout() {
    lockedBindings.clear();
    utilitySlots.clear();
    recommendationOverrides.clear();
    excludedKeys.clear();
    movementLocked = false;
    movement
      ..clear()
      ..addAll(defaultMovement);
    enabled
      ..clear()
      ..addAll(available.map((a) => a.id));
    suggest();
  }

  bool isMovementKeyLocked(String key) =>
      movementLocked && movement.containsValue(key);
  List<List<Talent>> get talentRows => talentTrees[spec]!;
  Iterable<Talent> get chosenTalents => talentRows
      .expand((r) => r)
      .where((t) => selectedTalents.containsValue(t.id));
  Set<int> get _hiddenSpells => {...chosenTalents.expand((t) => t.replaces)};
  Set<int> get hiddenAbilities => {
    ..._hiddenSpells,
    for (final macro in macros)
      if (_macroIncluded(macro) && macro.replacesSpellId != null)
        macro.replacesSpellId!,
  };
  List<Ability> get available {
    final granted = chosenTalents.expand((t) => t.grants).toList();
    final all = <int, Ability>{};
    for (final a in [...abilities, ...granted]) {
      if (!_hiddenSpells.contains(a.id)) all[a.id] = a;
    }
    final eligible = macros
        .where(
          (m) =>
              m.replacesSpellId == null || all.containsKey(m.replacesSpellId),
        )
        .toList();
    for (final m in eligible) {
      if (_macroIncluded(m) && m.replacesSpellId != null) {
        all.remove(m.replacesSpellId);
      }
      all[m.id] = Ability.macro(m.id, m.label, m.replacesSpellId);
    }
    return all.values.toList();
  }

  Iterable<Ability> get active =>
      available.where((a) => enabled.contains(a.id));

  void selectTalent(int row, int? id) {
    final before = available.map((a) => a.id).toSet();
    if (id == null) {
      selectedTalents.remove(row);
    } else {
      if (!talentRows[row].any((t) => t.id == id)) {
        throw ArgumentError('This talent does not belong to this row.');
      }
      selectedTalents[row] = id;
    }
    if (!availablePets.containsKey(activePet)) activePet = 'felhunter';
    final after = available.map((a) => a.id).toSet();
    for (final removed in before.difference(after)) {
      lockedBindings.remove(removed);
      utilitySlots.removeWhere((slot, spell) => spell == removed);
      enabled.remove(removed);
      bindings.remove(removed);
    }
    enabled.addAll(after.difference(before));
    suggest(preserveBindings: true);
  }

  void assignMovement(String action, String key) {
    if (isSpellKeyLocked(key)) {
      throw StateError('Unlock this spell binding first.');
    }
    if (isKeyExcluded(key)) throw StateError('This key is excluded.');
    if (movementLocked) {
      throw StateError('Movement is locked. Unlock it first.');
    }
    if (!movementLabels.containsKey(action) || !safeKeys.contains(key)) {
      throw ArgumentError('Invalid movement binding.');
    }
    movement.removeWhere((other, value) => value == key);
    bindings.removeWhere((id, value) => value == key);
    movement[action] = key;
  }

  void assignSpell(int id, String key) {
    if (id == -900001 || id == -900002) {
      throw StateError(
        'Place travel menus on Bar 6; they are native click-only flyouts.',
      );
    }
    if ((lockedBindings.contains(id) && bindings[id] != key) ||
        (isSpellKeyLocked(key) && bindings[id] != key)) {
      throw StateError('Unlock the affected spell binding first.');
    }
    if (isKeyExcluded(key)) throw StateError('This key is excluded.');
    if (isMovementKeyLocked(key)) {
      throw StateError('This movement key is locked. Unlock it first.');
    }
    movement.removeWhere((action, movementKey) => movementKey == key);
    setSpellIncluded(id, true);
    bindings[id] = key;
  }

  bool prefersStationaryKey(Ability ability) =>
      stationaryCastSpells.contains(roleAbility(ability).id);

  // Gaming hand position: middle finger holds W; ring handles A/Q and index
  // handles D/E/R/F. Apply the same model to the user's actual movement binds.
  static int? keyFinger(String key) => switch (key.split('-').last) {
    '1' || 'Q' || 'A' || 'Z' => 1,
    '2' || 'W' || 'S' || 'X' => 2,
    '3' ||
    '4' ||
    '5' ||
    'E' ||
    'R' ||
    'T' ||
    'D' ||
    'F' ||
    'G' ||
    'C' ||
    'V' => 3,
    'BUTTON4' || 'BUTTON5' => 4,
    _ => null,
  };

  bool conflictsWithForward(String key) {
    final forward = movement['MOVEFORWARD'];
    return forward != null &&
        keyFinger(forward) != null &&
        keyFinger(key) == keyFinger(forward);
  }

  bool suitableSuggestedKey(Ability ability, String key) =>
      !movement.containsValue(key.split('-').last) && !isKeyExcluded(key);

  int movementKeyCost(Ability ability, String key) {
    if (prefersStationaryKey(ability)) {
      // Use the resting/middle-finger area for casts; leave mobile keys free.
      if (key.split('-').last == 'S') return 0;
      return conflictsWithForward(key) ? 1 : 2;
    }
    // Finger conflicts change preference WITHIN a layer, never eligibility.
    // Keep nearby letters ahead of farther keys, even if they share a movement
    // finger. Freed movement keys have no spell-type eligibility restriction.
    final reach = {'S', 'A', 'D', 'W', 'E', 'Q', 'R', 'F'}
            .contains(key.split('-').last)
        ? 0
        : 20;
    return reach + (conflictsWithForward(key) ? 10 : 0) +
        ['STRAFELEFT', 'STRAFERIGHT', 'TURNLEFT', 'TURNRIGHT']
            .where(
              (action) =>
                  movement[action] != null &&
                  keyFinger(key) != null &&
                  keyFinger(movement[action]!) == keyFinger(key),
            )
            .length;
  }

  void suggest({bool preserveBindings = false}) {
    if (!preserveBindings) {
      bindings.removeWhere((id, key) => !lockedBindings.contains(id));
    }
    enabled
      ..clear()
      ..addAll(
        available
            .where(
              (a) =>
                  !utilitySlots.containsValue(a.id) &&
                  (lockedBindings.contains(a.id) ||
                      (recommendationOverrides[a.id] ??
                          recommendation(a.id).automatic)),
            )
            .map((a) => a.id),
      );
    // Automatic combat actions fill Normal, then Shift, Alt and Ctrl.
    // Within each modifier layer, match key reach to spell mobility.
    const easy = [
      'S',
      'A',
      'D',
      'W',
      'E',
      'Q',
      'R',
      'F',
      '1',
      '2',
      '3',
      '4',
      'T',
      'G',
      'Z',
      'X',
      'C',
      'V',
      '5',
    ];
    final base = easy
        .where((key) => !movement.containsValue(key) && !isKeyExcluded(key))
        .toList();
    // Shift has its own reach order: nearby letters before the number row.
    // Do not inherit Normal's number placement or truncate by available count.
    const shiftOrder = [
      'E',
      'Q',
      'R',
      'F',
      'S',
      'D',
      'A',
      'W',
      'C',
      'V',
      'X',
      'T',
      'G',
      'Z',
      '1',
      '2',
      '3',
      '4',
      '5',
    ];
    final shiftPool = shiftOrder
        .where(base.contains)
        .map((key) => 'SHIFT-$key')
        .toList();
    final candidates = [
      ...base,
      ...shiftPool,
      for (final modifier in ['ALT-', 'CTRL-'])
        ...base.map((key) => '$modifier$key'),
    ];
    final ordered = active.toList()
      ..sort((a, b) {
        final rank = (recommendation(a.id).priority ?? 90).compareTo(
          recommendation(b.id).priority ?? 90,
        );
        return rank != 0 ? rank : a.id.compareTo(b.id);
      });
    bindings.removeWhere((id, key) => !enabled.contains(id));
    // Reserve common roles before rotation fills the remaining keys.
    if (sharedRoleKeys) {
      for (final a in ordered) {
        if (bindings.containsKey(a.id)) continue;
        final key = sharedRoleKey(a);
        if (key != null &&
            !isKeyExcluded(key) &&
            suitableSuggestedKey(a, key) &&
            !movement.containsValue(key.split('-').last) &&
            !bindings.containsValue(key)) {
          bindings[a.id] = key;
        }
      }
    }
    for (final a in ordered) {
      if (bindings.containsKey(a.id)) continue;
      final role = roleAbility(a);
      final petInterrupt =
          role.id == 119898 && ['felhunter', 'doomguard'].contains(activePet);
      final interrupt =
          role.id == 47528 || petInterrupt || role.role == 'Interrupt';
      final mouse = interrupt
          ? 'BUTTON4'
          : role.role == 'Defensive'
          ? 'BUTTON5'
          : null;
      if (sideButtons &&
          mouse != null &&
          !isKeyExcluded(mouse) &&
          !bindings.containsValue(mouse)) {
        bindings[a.id] = mouse;
        continue;
      }
      // Inclusion controls whether to suggest an action; priority controls its
      // turn. Every included action uses the same ordered key pool.
      final compatible = candidates
          .where((key) => !bindings.containsValue(key))
          .where((key) => suitableSuggestedKey(a, key))
          .toList();
      int layer(String key) => key.startsWith('CTRL-')
          ? 3
          : key.startsWith('ALT-')
          ? 2
          : key.startsWith('SHIFT-')
          ? 1
          : 0;
      compatible.sort((aKey, bKey) {
        final byLayer = layer(aKey).compareTo(layer(bKey));
        if (byLayer != 0) return byLayer;
        final byMovement = movementKeyCost(
          a,
          aKey,
        ).compareTo(movementKeyCost(a, bKey));
        return byMovement != 0
            ? byMovement
            : candidates.indexOf(aKey).compareTo(candidates.indexOf(bKey));
      });
      final key = compatible.firstOrNull;
      if (key != null) bindings[a.id] = key;
    }
  }

  List<String> get errors {
    final nameInvalid =
        utf8.encode(setName.trim()).length > 80 ||
        RegExp(r'[\x00-\x1f\x7f]').hasMatch(setName);
    final result = <String>[];
    for (final entry in utilitySlots.entries) {
      if (entry.key < 1 ||
          entry.key > 12 ||
          !available.any(
            (a) => a.id == entry.value && !a.isItem && !a.isMacro,
          )) {
        result.add(
          'Bar 6 / ${entry.key}: this spell is unavailable in the selected build. Clear or replace it.',
        );
      }
    }
    final seen = <String, String>{};
    for (final entry in movement.entries) {
      if (isKeyExcluded(entry.value)) {
        result.add('${entry.value}: movement key is excluded.');
      }
      if (!movementLabels.containsKey(entry.key) ||
          !safeKeys.contains(entry.value)) {
        result.add('Invalid movement binding.');
      }
      if (seen.containsKey(entry.value)) {
        result.add('${entry.value}: movement bindings conflict.');
      }
      seen[entry.value] = movementLabels[entry.key] ?? entry.key;
    }
    for (final a in active) {
      final key = bindings[a.id];
      if (key == null) {
        result.add(
          '${a.name}: no key assigned.${recommendation(a.id).priority != null && recommendation(a.id).priority! <= 22 ? ' No easy key remains; enable a key or assign manually.' : ''}',
        );
        continue;
      }
      final base = key.split('-').last;
      if (isKeyExcluded(key)) result.add('$key: key is excluded.');
      final parts = key.split('-');
      final mods = parts.take(parts.length - 1).toList();
      final canonical =
          [
            'CTRL',
            'ALT',
            'SHIFT',
          ].where(mods.contains).map((m) => '$m-').join() +
          base;
      if (key != canonical) {
        result.add('$key: unsupported modifier combination.');
      }
      if (!safeKeys.contains(base) && !['BUTTON4', 'BUTTON5'].contains(base)) {
        result.add('$key: export mapping is not verified in this prototype.');
      }
      if (!sideButtons && base.startsWith('BUTTON')) {
        result.add('$key: select the two-side-button mouse option.');
      }
      if (seen.containsKey(key)) {
        result.add('$key: ${seen[key]} and ${a.name} conflict.');
      }
      seen[key] = a.name;
    }
    if (nameInvalid) {
      result.add(
        'Set name must fit 80 UTF-8 bytes and contain no control characters.',
      );
    }
    if (active.isEmpty && utilitySlots.isEmpty) {
      result.add('Select at least one spell.');
    }
    if (active.length + movement.length > 80) {
      result.add(
        'The addon accepts at most 80 spell, macro, item and movement assignments.',
      );
    }
    return result;
  }

  List<String> get warnings => active
      .where((a) => systemKeys.containsKey(bindings[a.id]))
      .map(
        (a) =>
            '${bindings[a.id]}: ${systemKeys[bindings[a.id]]} default action may be overwritten.',
      )
      .toList();

  String exportLoadout() => [
    'REBOUND_SET:4:70305',
    'LAYOUT:${fixedBarPositions ? 'FIXED' : 'COMPACT'}',
    'SPEC:${legionSpecs[spec]!['id']}',
    'NAME:${macroHex(setName.trim().isEmpty ? (pveMode == 'dungeon' ? 'M+' : 'Raid') : setName.trim())}',
    for (final row in (selectedTalents.keys.toList()..sort()))
      'TALENT:${row + 1}:${selectedTalents[row]}',
    for (final slot in (utilitySlots.keys.toList()..sort()))
      'SLOT:6:$slot:${utilitySlots[slot] == -900001
          ? 'FLYOUT:TELEPORT'
          : utilitySlots[slot] == -900002
          ? 'FLYOUT:PORTAL'
          : utilitySlots[slot]}',
    'BINDINGS',
    export(),
  ].join('\n');

  String export() {
    if (errors.isNotEmpty) {
      throw StateError('Resolve layout errors first.');
    }
    return [
      active.any((a) => a.isMacro)
          ? 'REBOUND:5:70305'
          : active.any((a) => a.isItem)
          ? 'REBOUND:4:70305'
          : mouseoverCombatRez
          ? 'REBOUND:3:70305'
          : 'REBOUND:2:70305',
      ...movementLabels.keys.map(
        (action) => 'MOVE:$action=${movement[action] ?? 'NONE'}',
      ),
      ...active.map(
        (a) => a.isMacro
            ? macroFor(a.id)!.export(bindings[a.id]!)
            : '${a.isItem
                  ? 'ITEM:'
                  : mouseoverCombatRez && combatRezMacros.containsKey(a.id)
                  ? 'MACRO:'
                  : ''}${a.gameId}=${bindings[a.id]}',
      ),
    ].join('\n');
  }

  String toJson() => jsonEncode({
    'spec': spec,
    'customMacros': macros.map((m) => m.toJson()).toList(),
    'recommendationVersion': 3,
    'activePet': activePet,
    'servicePet': servicePet,
    'pveMode': pveMode,
    'setName': setName,
    'recommendationOverrides': recommendationOverrides.map(
      (id, value) => MapEntry('$id', value),
    ),
    'sideButtons': sideButtons,
    'fixedBarPositions': fixedBarPositions,
    'sharedRoleKeys': sharedRoleKeys,
    'keyboardLayout': keyboardLayout,
    'keyboardAppearance': keyboardAppearance,
    'mouseoverCombatRez': mouseoverCombatRez,
    'movement': movement,
    'movementLocked': movementLocked,
    'lockedBindings': lockedBindings.toList(),
    'utilitySlots': utilitySlots.map((slot, id) => MapEntry('$slot', id)),
    'excludedKeys': excludedKeys.toList(),
    'talents': selectedTalents.map((row, id) => MapEntry('$row', id)),
    'abilities': abilities
        .map(
          (a) => {
            'id': a.id,
            'name': a.name,
            'role': a.role,
            'kind': a.isFlyout
                ? 'flyout'
                : a.isItem
                ? 'item'
                : 'spell',
          },
        )
        .toList(),
    'enabled': enabled.toList(),
    'bindings': bindings.map((k, v) => MapEntry('$k', v)),
  });
  static Profile fromJson(String source) {
    final data = jsonDecode(source) as Map<String, dynamic>;
    final p = Profile(data['spec'] as String);
    bool retired(int id) =>
        (p.spec.startsWith('Mage') && travelDestinations.containsKey(id)) ||
        (p.spec.startsWith('Druid') && [5225, 210065].contains(id));
    p.travelMenusMigrated = (data['abilities'] as List).any(
      (a) => retired(a['id'] as int),
    );
    p.setName = data['setName'] as String? ?? '';
    for (final raw in data['customMacros'] as List? ?? []) {
      final macro = CustomMacro.fromJson(raw as Map<String, dynamic>);
      if (p.macros.length >= 32 ||
          p.macros.any(
            (m) =>
                m.id == macro.id ||
                m.macroName == macro.macroName ||
                (macro.replacesSpellId != null &&
                    macro.replacesSpellId == m.replacesSpellId),
          )) {
        throw const FormatException('Duplicate or excessive custom macros.');
      }
      p.macros.add(macro);
    }
    p.sideButtons = data['sideButtons'] as bool;
    p.fixedBarPositions = data['fixedBarPositions'] as bool? ?? false;
    p.sharedRoleKeys = data['sharedRoleKeys'] as bool? ?? false;
    p.mouseoverCombatRez = data['mouseoverCombatRez'] as bool? ?? false;
    if (keyboardLayouts.containsKey(data['keyboardLayout'])) {
      p.keyboardLayout = data['keyboardLayout'] as String;
    }
    if (['classic', 'simple'].contains(data['keyboardAppearance'])) {
      p.keyboardAppearance = data['keyboardAppearance'] as String;
    }
    if (petNames.containsKey(data['activePet'])) {
      p.activePet = data['activePet'] as String;
    }
    if (serviceSpells.containsKey(data['servicePet'] ?? data['activePet'])) {
      p.servicePet = (data['servicePet'] ?? data['activePet']) as String;
    }
    if (pveModes.containsKey(data['pveMode'])) {
      p.pveMode = data['pveMode'] as String;
    }
    if (data['recommendationOverrides'] is Map) {
      (data['recommendationOverrides'] as Map).forEach((id, value) {
        if (!retired(int.parse(id as String))) {
          p.recommendationOverrides[int.parse(id)] = value as bool;
        }
      });
    }
    p.movementLocked = data['movementLocked'] as bool? ?? false;
    p.excludedKeys.addAll((data['excludedKeys'] as List? ?? []).cast<String>());
    p.abilities.clear();
    for (final a in data['abilities'] as List) {
      if (retired(a['id'] as int)) continue;
      // Preserve bindings from older profiles while refreshing built-in labels.
      final current = catalogs[p.spec]!
          .where((spell) => spell.id == a['id'])
          .firstOrNull;
      if (current == null && ((a['id'] as int) <= 0 || a['kind'] == 'item')) {
        throw const FormatException('Unknown item action or invalid spell ID.');
      }
      p.abilities.add(
        current ??
            Ability(
              a['id'] as int,
              a['name'] as String,
              a['role'] is String &&
                      (a['role'] as String).startsWith('Character / ')
                  ? a['role'] as String
                  : 'Talent / custom',
            ),
      );
    }
    p.enabled
      ..clear()
      ..addAll(
        (data['enabled'] as List).cast<int>().where((id) => !retired(id)),
      );
    var catalogExpanded = (data['abilities'] as List).any(
      (a) => retired(a['id'] as int),
    );
    for (final ability in catalogs[p.spec]!) {
      if (!p.abilities.any((a) => a.id == ability.id)) {
        p.abilities.add(ability);
        p.enabled.add(ability.id);
        catalogExpanded = true;
      }
    }
    (data['bindings'] as Map).forEach((k, v) {
      if (!retired(int.parse(k as String))) {
        p.bindings[int.parse(k)] = v as String;
      }
    });
    if (data['movement'] is Map) {
      p.movement
        ..clear()
        ..addAll((data['movement'] as Map).cast<String, String>());
    }
    if (data['talents'] is Map) {
      (data['talents'] as Map).forEach((row, id) {
        final index = int.parse(row as String);
        if (index >= 0 &&
            index < p.talentRows.length &&
            p.talentRows[index].any((t) => t.id == id)) {
          p.selectedTalents[index] = id as int;
        }
      });
    }
    p.lockedBindings.addAll(
      (data['lockedBindings'] as List? ?? []).cast<int>().where(
        (id) =>
            p.bindings.containsKey(id) &&
            p.enabled.contains(id) &&
            p.available.any((a) => a.id == id),
      ),
    );
    if (data['utilitySlots'] is Map) {
      (data['utilitySlots'] as Map).forEach((slot, id) {
        var action = id as int;
        if (retired(action)) {
          final menu = travelDestinations[action];
          if (!p.spec.startsWith('Mage') || menu == null) return;
          action = menu == 'PORTAL' ? -900002 : -900001;
          if (p.utilitySlots.containsValue(action)) return;
        }
        p.placeUtility(int.parse(slot as String), action);
      });
    }
    if (!p.availablePets.containsKey(p.activePet)) p.activePet = 'felhunter';
    if (!p.availableServicePets.containsKey(p.servicePet)) {
      p.servicePet = 'felhunter';
    }
    if (data['recommendationVersion'] != 3) {
      p.suggest();
      p.recommendationMigrated = true;
    } else if (catalogExpanded || data['artifactAbilityEnabled'] == false) {
      p.suggest(preserveBindings: true);
    }
    return p;
  }
}
