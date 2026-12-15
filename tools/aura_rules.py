"""Legion mechanic selections, not retail rotation advice.

Aura IDs must exist in the checked-in evidence snapshot. Talent gates resolve
against the current catalog, never the obsolete WA template row numbers.
"""

MECHANICS = {
    71: [60503,188923,209706,208086,772,1719,107574,118038,248622,215537],
    72: [184362,85739,200875,206316,215572,202539,215570,1719,184364,12292],
    73: [132404,190456,202573,202574,202602,203581,203524,871,12975,23920],
    65: [54149,216413,31842,105809,214202,53563,156910,200025,223306,200652,498],
    66: [132403,188370,152262,31850,86659,31884,209388,209540,204018],
    70: [223819,224668,209785,217020,197277,184662,31884,205191,213757],
    253: [19574,217200,118455,185791,193530,186265,194386,131894],
    254: [223138,187131,185365,194594,193534,199803,193526,204090,194599,186265],
    255: [190931,201081,185855,118253,194279,194858,186289,186265],
    259: [703,1943,32645,79140,192759,192925,193641,193538,245389,2818,31224,5277],
    260: [193356,193357,193358,193359,199600,199603,195627,13877,13750,5171,193538,199754],
    261: [185422,212283,121471,195452,193538,115192,31665,31224,5277],
    256: [194384,198069,47536,10060,123254,17,33206,204213,589,214621],
    257: [114255,197030,196490,200183,139,41635,47788,208065,196644],
    258: [194249,197937,124430,589,34914,193223,10060,47585,15286],
    250: [195181,81141,77535,55233,81256,194679,194844,219809,55078,48707,48792],
    252: [194310,191587,81340,51460,216974,207290,215711,130736,191748,48707,48792],
    262: [77762,16246,205495,210714,114050,118522,173183,173184,108271],
    263: [201846,215785,187878,194084,196834,202004,204945,114051,197211,108271],
    264: [53390,61295,73685,114052,216251,207400,108271],
    62: [79683,12042,205025,116267,210126,235450],
    63: [48107,48108,190319,157644,194329,116267,235313],
    64: [44544,190446,205473,12472,195418,205766,116267,208166],
    265: [980,146739,30108,63106,48181,216695,216708,199646,235156,196099,104773,108416],
    266: [205146,196606,171982,603,205181,104773,108416,196098],
    268: [215479,195630,228563,196739,120954,122278,123725],
    270: [116680,197206,202090,197916,197919,197908,119611,124682,191840,116849],
    102: [164545,164547,164812,164815,194223,102560,202425,202347,191034],
    103: [1079,155722,106830,5217,52610,145152,69369,135700,106951,102543,155625],
    104: [192081,192090,201671,213680,203975,213708,200851,22842,61336,164812],
    105: [774,33763,48438,8936,155777,200389,207386,16870,114108,207640,208253,102342],
    577: [162264,208628,206491,211048,212800,196555,207690,209426],
    581: [203981,203819,212988,187827,218256,227225,207744,224509,178740],
}

# An aura with a different name/ID still needs its actual talent's load gate.
TALENT_ALIASES = {
    60503:'Overpower', 248622:'In For The Kill', 215537:'Trauma',
    202539:'Frenzy', 206316:'Massacre', 215572:'Frothing Berserker',
    202573:'Vengeance', 202574:'Vengeance',
    216413:'Divine Purpose', 224668:'Crusade', 209785:'The Fires of Justice',
    194594:'Lock and Load', 201081:"Way of the Mok'Nathal", 118253:'Serpent Sting',
    193641:'Elaborate Planning', 193538:'Alacrity', 115192:'Subterfuge',
    31665:'Master of Subtlety', 123254:'Twist of Fate', 204213:'Purge the Wicked',
    197937:'Lingering Insanity', 124430:'Shadowy Insight', 207290:'Unholy Frenzy',
    215711:'Soul Reaper', 130736:'Soul Reaper', 216974:'Necrosis',
    210714:'Icefury', 118522:'Elemental Blast',173183:'Elemental Blast',173184:'Elemental Blast',
    215785:'Hot Hand', 202004:'Landslide', 197211:'Fury of Air',
    216251:'Undulation', 210126:'Arcane Familiar', 205766:'Bone Chilling',208166:'Ray of Frost',
    235156:'Empowered Life Tap', 196099:'Grimoire of Sacrifice',
    205146:'Demonic Calling',196606:'Shadowy Inspiration',171982:'Grimoire of Synergy',
    228563:'Blackout Combo',196739:'Elusive Dance',197916:'Lifecycles',197919:'Lifecycles',
    145152:'Bloodtalons',155625:'Lunar Inspiration',201671:None,213680:'Guardian of Elune',
    203975:'Earthwarden',213708:'Galactic Guardian',155777:'Germination',
    200389:'Cultivation',207386:'Spring Blossoms',114108:'Soul of the Forest',207640:'Abundance',
    208628:'Momentum',211048:'Chaos Blades',207690:'Bloodlet',227225:'Soul Barrier',
    224509:'Spirit Bomb',
}

STACKS = {217200,194594,188923,200875,202539,202602,224668,217020,204090,199803,190931,201081,
          193538,194249,197937,195181,194310,216695,199646,53390,16246,205495,210714,
          79683,205025,116267,194329,44544,205473,195418,205766,195630,202090,
          164545,164547,145152,192081,192090,203975,207640,203981}

# Friendly raid/party auras: show affected player count and earliest expiry,
# not just the player's own buff or an arbitrary hostile target.
GROUP_AURAS = {53563,156910,200025,223306,200652,194384,17,33206,139,41635,47788,
               208065,61295,119611,124682,191840,116849,774,33763,48438,8936,
               155777,200389,207386,102342}
SELF_DEBUFFS = set()

RESOURCES = {
    71:[1],72:[1],73:[1],65:[0],66:[0],70:[9],253:[2],254:[2],255:[2],
    259:[3,4],260:[3,4],261:[3,4],256:[0],257:[0],258:[13],
    250:[6],252:[6],262:[11],263:[11],264:[0],62:[0,16],63:[0],64:[0],
    265:[7,0],266:[7,0],268:[3,99],270:[0],102:[8],103:[3,4],104:[1],105:[0],577:[17],581:[18],
}
POWER_NAMES={0:'Mana',1:'Rage',2:'Focus',3:'Energy',4:'Combo Points',6:'Runic Power',
             7:'Soul Shards',8:'Astral Power',9:'Holy Power',11:'Maelstrom',
             13:'Insanity',16:'Arcane Charges',17:'Fury',18:'Pain',99:'Stagger / max health'}

# Explicit unresolved mechanic inventory. Native buff/CD presence is not a
# claim that a spec's decision logic, snapshots or item interactions are done.
GAPS = {
    71:'Execute health windows, Tactician reset notification and Colossus Smash multi-target coverage.',
    72:'Execute/Juggernaut expiry urgency and Enrage/Rampage resource decision logic.',
    73:'Exact Ignore Pain absorb amount and Vengeance cost pairing.',
    65:'Beacon assignment/absence validation, mastery distance and exact absorbs.',
    66:'Shield of the Righteous coverage gaps and Consecration position; exact absorbs.',
    70:'Judgment target switching and Holy Power overflow advice.',
    253:'Dire Beast guardian duration. Live confirmation of pet Frenzy stack timing.',
    254:'Vulnerable remaining-cast budget and multi-target Marked Shot eligibility.',
    255:'Mongoose charge/Fury decision window and pet-specific interactions.',
    259:'Bleed snapshot comparison, pandemic refresh decision and multi-target planning.',
    260:'Roll the Bones buffs are separate; combined reroll recommendation is not implemented.',
    261:'Shadow Dance charge pooling and stealth replacement/rotation decisions.',
    256:'Atonement count/earliest expiry is not a per-player raid frame or healing prediction.',
    257:'Holy Word cooldown reduction decisions and Prayer of Mending bounce history.',
    258:'Voidform stacks are actual; projected drain/time-to-exit and Surrender risk are not calculated.',
    250:'Recent damage window for Death Strike, exact Blood Shield absorb and Bone Shield urgency.',
    252:'Multi-target wounds, Dark Transformation/guardian durations and Apocalypse wound decisions.',
    262:'Elemental/totem durations and Icefury spending/overload prediction.',
    263:'Weapon imbue missing warnings and proc consumption priority.',
    264:'Totem duration/placement, Cloudburst stored healing and per-player HoT details.',
    62:'Burn/conserve phases, mana projection and Arcane Missiles channel clipping.',
    63:'Ignite spread strength, travel-time Heating Up conversion and combustion sequencing.',
    64:'Winter Chill projectile sequencing and Glacial Spike travel-time/snapshot logic.',
    265:'All concurrent Unstable Affliction variants, multi-target DoTs, pandemic refresh and soul spending.',
    266:'Active demon census, Demonic Empowerment coverage and summon/guardian expiry.',
    268:'Purify efficiency/recent-damage prediction and Gift of the Ox orb counts.',
    270:'Sheilun cloud counts, channel interaction and per-player Essence Font details.',
    102:'Empowerment spending, moon phase and multi-target DoT refresh advice.',
    103:'Bleed snapshot strength, pandemic refresh and Bloodtalons consumption planning.',
    104:'Ironfur overlap timelines, exact absorbs and Frenzied Regeneration prediction.',
    105:'Per-player HoT matrix, Flourish extension decisions and Efflorescence position.',
    577:'Demonic/Metamorphosis extension decisions and movement-dependent Momentum planning.',
    581:'Fragment distance/consumption prediction, exact Soul Barrier absorb and sigil activation delay.',
}

# Only reviewed maintenance effects. Missing means absent, never "refresh now".
# Hostile effects retain own-caster, attackable/alive-target and talent gates.
MAINTENANCE_AURAS = {
    772, 118253, 703, 1943, 2818, 589, 34914, 204213, 55078, 191587,
    194084, 980, 146739, 603, 164812, 164815, 1079, 155722, 155625,
    195181, 235156,
}

GAPS.update({
    267:'Roaring Blaze effect representation, exact absorbs, Havoc observation limits and server replacement behavior.',
    251:'Inexorable Assault, Winter is Coming stack/stun distinction, Frozen Pulse state and exact absorbs.',
    269:'Mark of the Crane multi-target count, Eye of the Tiger target DoT, Chi Orbit and guardian/channel acceptance.',
})

# Native effects reviewed against source units and current Legion talent names.
ADDITIONAL_MECHANICS = {
    71:[207982], 72:[215557,200986], 73:[202289], 65:[31821], 66:[204150],
    70:[642], 254:[82921], 255:[194407], 259:[16511,154953], 260:[196937],
    256:[152118], 258:[123254], 250:[219788], 252:[194918],
    262:[188389,197209], 263:[188089], 264:[79206], 62:[114923,210134],
    63:[12654,217694], 64:[112948], 265:[196098], 268:[214373],
    102:[202737,202739], 103:[210723], 104:[93622,158792],105:[102351],
    577:[208614],581:[207709],
}
for spec,spells in ADDITIONAL_MECHANICS.items():
    MECHANICS[spec].extend(spells)
TALENT_ALIASES.update({207982:'Focused Rage',215557:'War Machine',202289:'Renewed Fury',
    204150:'Aegis of Light',194407:'Spitting Cobra',16511:'Hemorrhage',154953:'Internal Bleeding',
    196937:'Ghostly Strike',152118:'Clarity of Will',219788:'Ossuary',194918:'Blighted Rune Weapon',
    197209:'Lightning Rod',188089:'Earthen Spike',114923:'Nether Tempest',210134:'Erosion',
    217694:'Living Bomb',112948:'Frost Bomb',196098:'Soul Harvest',
    202737:'Blessing of the Ancients',202739:'Blessing of the Ancients',158792:'Pulverize',
    102351:'Cenarion Ward',208614:'Nemesis',207709:'Blade Turning'})
GROUP_AURAS.update({204018,207400,208253,152118,102351})
STACKS.update({207982,82921,210134})
MAINTENANCE_AURAS.add(188389)
GAPS[263]='Flametongue missing warning implemented; Frostbrand build-specific maintenance and proc consumption priority remain.'
