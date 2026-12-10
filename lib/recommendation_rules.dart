import 'legion_catalog.dart';

// Conservative Legion base-cast preference, never a key eligibility rule.
// Unknown actions prefer mobile keys but may use any freed key. Proc-only usage and moving channels (Penance,
// Fists of Fury, Demonwrath, Barrage, Blooddrinker, Wraith Walk) are not inferred
// from the word "Channeled". Temporary instant/free-cast procs do not move binds.
const stationaryCastSpells = <int>{
  29722, 348, 116858, 686, 30108, 198590, 234153, 196447, 152108,
  157695, 193396, 104316, 105174, 27243, 211714, // Warlock
  116, 133, 30451, 5143, 12051, 2120, 199786, 205021, 214634, 224968,
  190356, 198929, // Mage (Scorch can move; proc Pyroblast stays mobile)
  585, 2060, 2061, 596, 8092, 15407, 34914, 186263, 194509,
  152118, 205065, 205351, 207946, 214621, 228260, // Priest
  19750, 82326, 200652, 204150, // Paladin
  5185, 8936, 190984, 194153, 202347, 202767, // Druid
  8004, 77472, 1064, 188196, 188443, 51505, 117014, 197995,
  205495, 207778, 210714, // Shaman
  19434, 204147, // Hunter: Aimed Shot, Windburst
  116670, 124682, 115175, 205406, 198898, // Monk
  198013, 212084, // Demon Hunter
  5782, 710, 1098, 9484, 118, 339, // Stationary control
  6201, 688, 691, 697, 712, 755, 7328, 2006, 2008,
  32375, 33076, 64843, 32546, 73920, 116011, 112948, 20707,
  115176, 116694, 123986, 48438,
};

// PvE heuristics, not a rotation simulator. Lower values get easier keys first.
const combatPriority = <int, int>{
  // Warlock rotation and active rotational talents.
  29722: 10, 17962: 11, 116858: 12, 348: 13, 196447: 14, 17877: 15,
  152108: 16, 80240: 20, 5740: 21, 1454: 22,
  980: 10, 30108: 11, 172: 12, 198590: 13, 48181: 14, 63106: 15,
  205179: 16, 27243: 20,
  // Frost / Blood rotational abilities and active talents.
  49020: 10, 49143: 11, 49184: 12, 207230: 13, 194913: 14,
  196770: 15, 57330: 16, 152279: 40, 207256: 40, 51271: 40,
  49998: 10, 206930: 11, 195182: 12, 50842: 13, 43265: 14,
  206931: 15, 194844: 40, 221699: 17,
  // Reactive defensives / interrupts and combat cooldowns.
  47528: 25, 104773: 27, 108416: 28, 6789: 29,
  55233: 26, 48707: 27, 48792: 28, 194679: 29, 219809: 30,
  49028: 31, 206977: 32, 206940: 33, 49576: 34,
  111400: 35, 212552: 35, 48018: 36,
  196098: 40, 47568: 41, 207127: 41,
  30283: 43, 5484: 43, 207167: 43, 221562: 43, 108199: 44,
  61999: 45, 234153: 46,
};

const petNames = {
  'felhunter': 'Felhunter',
  'felguard': 'Felguard',
  'imp': 'Imp',
  'voidwalker': 'Voidwalker',
  'succubus': 'Succubus',
  'doomguard': 'Doomguard',
  'infernal': 'Infernal',
  'none': 'No pet',
};
const serviceSpells = {
  'imp': 111859,
  'voidwalker': 111895,
  'succubus': 111896,
  'felhunter': 111897,
  'felguard': 111898,
};

class Recommendation {
  const Recommendation(this.priority, this.reason);
  final int? priority;
  final String reason;
  bool get automatic => priority != null;
}

Recommendation recommendAbility(
  int id,
  String spec,
  Set<int> talents,
  String pet, {
  String servicePet = 'felhunter',
  String pveMode = 'raid',
}) {
  if (id == -5512) {
    return const Recommendation(
      28,
      'Emergency healing item: uses a Healthstone from your bags, not Create Healthstone.',
    );
  }
  if (id == 216698 || id == 190778 || id == 205223) {
    return Recommendation(
      id == 216698
          ? 19
          : id == 205223
          ? 30
          : 40,
      'Artifact combat ability; disable if your character has not unlocked it.',
    );
  }
  if (pveMode == 'dungeon' && [30283, 5782, 710, 45524].contains(id)) {
    return Recommendation(
      id == 30283 ? 30 : 34,
      'Dungeon / Mythic+ control: prioritized combat access. Use only when appropriate for the pull.',
    );
  }
  if (spec == 'Warlock · Destruction') {
    if (id == 196586) {
      return const Recommendation(
        17,
        'Artifact combat ability: reserve an easy Normal key. The macro works when this ability becomes available to your character.',
      );
    }
    if (id == 1454) {
      if (talents.contains(205148)) {
        return const Recommendation(
          null,
          'Reverse Entropy restores mana through Chaos Bolt / Rain of Fire; Life Tap is optional backup, not a core binding.',
        );
      }
      if (talents.contains(235157)) {
        return const Recommendation(
          18,
          'Empowered Life Tap: maintain the damage buff as well as mana; easy Normal access.',
        );
      }
      return const Recommendation(
        22,
        'Mana recovery: retain Normal access after primary damage spells.',
      );
    }
  }
  if (id == 20707 || id == 61999 || id == 20484) {
    return const Recommendation(
      29,
      'Combat resurrection: urgent in-combat access; shared role preference applies when enabled.',
    );
  }
  if (id == 108503) {
    return const Recommendation(
      null,
      'Optional preparation / recovery after combat resurrection; no automatic binding.',
    );
  }
  if (id == 755 || id == 119898) {
    if (talents.contains(108503)) {
      return const Recommendation(
        null,
        'Grimoire of Sacrifice selected: not recommended for a petless combat setup.',
      );
    }
    if (pet == 'none') {
      return const Recommendation(
        null,
        'No pet: pet-dependent spells are not recommended.',
      );
    }
    if (id == 755) {
      return const Recommendation(
        null,
        'Health Funnel: situational pet healing; include manually if needed.',
      );
    }
    return switch (pet) {
      'felguard' => const Recommendation(
        40,
        'Felguard: Felstorm area damage; not an interrupt.',
      ),
      'felhunter' => const Recommendation(
        25,
        'Felhunter: Spell Lock interrupt; quick access.',
      ),
      'doomguard' =>
        talents.contains(152107)
            ? const Recommendation(
                25,
                'Supremacy Doomguard: Shadow Lock interrupt; quick access.',
              )
            : const Recommendation(
                null,
                'Permanent Doomguard requires Supremacy.',
              ),
      'infernal' =>
        talents.contains(152107)
            ? const Recommendation(
                30,
                'Supremacy Infernal: Meteor Strike area stun, not an interrupt lockout.',
              )
            : const Recommendation(
                null,
                'Permanent Infernal requires Supremacy.',
              ),
      'imp' => const Recommendation(
        31,
        'Imp: Cauterize Master healing, not an interrupt.',
      ),
      'voidwalker' => const Recommendation(
        null,
        'Voidwalker: Suffering pet taunt; optional in group PvE.',
      ),
      'succubus' => Recommendation(
        pveMode == 'dungeon' ? 34 : null,
        'Succubus: Whiplash knockback; situational control, not an interrupt.',
      ),
      _ => const Recommendation(null, 'No supported active pet command.'),
    };
  }
  if (serviceSpells.containsValue(id)) {
    if (serviceSpells[servicePet] == id) {
      return const Recommendation(
        39,
        'Grimoire of Service combat cooldown for the independently selected Service pet.',
      );
    }
    return const Recommendation(
      null,
      'Service alternative for another pet; no automatic binding.',
    );
  }
  if ((id == 1122 || id == 18540) && talents.contains(152107)) {
    return const Recommendation(
      null,
      'Grimoire of Supremacy: permanent pet summon for preparation.',
    );
  }
  if (id == 1122 || id == 18540) {
    return const Recommendation(
      null,
      'Summon / situational cooldown: no automatic binding; include manually if needed.',
    );
  }
  if (id == 56222) {
    return spec.endsWith('Blood')
        ? const Recommendation(24, 'Tank taunt; quick access.')
        : const Recommendation(
            null,
            'Situational taunt for a DPS spec; can be included manually.',
          );
  }
  if (id == 49998 && spec.endsWith('Frost')) {
    return const Recommendation(
      30,
      'Situational healing for Frost; after core rotation spells.',
    );
  }
  if (id == 195292) {
    return const Recommendation(38, 'Ranged pull for Blood.');
  }
  if (id == 187837 && spec == 'Shaman · Enhancement') {
    return Recommendation(
      talents.contains(210727) ? 18 : null,
      'Lightning Bolt: core with Overcharge; otherwise optional ranged utility.',
    );
  }
  final expanded = legionActionRules[spec]?[id];
  if (expanded != null && expanded.containsKey('priority')) {
    final name = expanded['name'] as String? ?? '';
    if (spec.startsWith('Mage') &&
        (name.contains('Teleport:') || name.contains('Portal:'))) {
      return Recommendation(
        null,
        'Travel spell #$id: requires the learned destination and matching faction. Place on Bar 6 for click-only use; never assigned automatically.',
      );
    }
    if ([209997, 210000, 125050].contains(id)) {
      return const Recommendation(
        null,
        'Optional pet command: requires the learned ability and an eligible active pet. Available for click-only placement; no automatic key.',
      );
    }
    if ([5225, 210065].contains(id)) {
      return const Recommendation(
        null,
        'Optional tracking: verify learned ability and form requirements in game. Available for click-only placement; no automatic key.',
      );
    }

    if (expanded['role'] == 'Control') {
      return Recommendation(
        pveMode == 'dungeon' ? 34 : null,
        'Situational control: suggested in Dungeon / Mythic+, optional in raids.',
      );
    }
    return Recommendation(
      expanded['priority'] as int?,
      '${expanded['role']}: Legion source-reviewed binding heuristic; verify availability and form/pet requirements in your client.',
    );
  }
  final priority = combatPriority[id];
  if (priority != null) {
    return Recommendation(
      priority,
      priority <= 22
          ? 'Combat rotation / active talent: prioritize easy keys.'
          : priority < 39
          ? 'In-combat defensive, interrupt or control.'
          : 'Combat cooldown / situational utility.',
    );
  }
  return const Recommendation(
    null,
    'Preparation, rare use or custom spell; no automatic binding.',
  );
}
