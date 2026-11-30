"""Reviewed castable spell allowlists for Legion, not triggered-effect imports.

IDs are checked against downloaded spell pages by build_legion_data.py.
Groups express binding ergonomics, never DPS/healing simulation rankings.
"""

CLASSES = {
    'warrior': (1, 'Warrior'), 'paladin': (2, 'Paladin'),
    'hunter': (3, 'Hunter'), 'rogue': (4, 'Rogue'),
    'priest': (5, 'Priest'), 'death_knight': (6, 'Death Knight'),
    'shaman': (7, 'Shaman'), 'mage': (8, 'Mage'),
    'warlock': (9, 'Warlock'), 'monk': (10, 'Monk'),
    'druid': (11, 'Druid'), 'demon_hunter': (12, 'Demon Hunter'),
}
LEGACY = {250, 251, 265, 267}
# Mirrors the four original Dart catalogs; regression tests check exact agreement.
LEGACY_ACTIONS = {267: [29722, 348, 17962, 116858, 5740, 196586, 80240, 104773, 1454, 234153, 5782, 6201, 755, 126, 5697, 710, 119898, 698, 20707, 1098, 29893, 111771, 688, 697, 712, 691, 18540, 1122], 265: [216698, 980, 172, 30108, 198590, 27243, 104773, 1454, 234153, 5782, 6201, 755, 126, 5697, 710, 119898, 698, 20707, 1098, 29893, 111771, 688, 697, 712, 691, 18540, 1122], 251: [190778, 47568, 49020, 49143, 49184, 51271, 47528, 48707, 49576, 49998, 196770, 50977, 56222, 3714, 111673, 61999, 48792, 212552, 45524], 250: [205223, 206930, 195182, 49998, 50842, 43265, 47528, 55233, 48707, 49576, 221562, 49028, 195292, 108199, 50977, 56222, 3714, 111673, 61999, 48792, 212552, 45524]}

# The shared source bucket contains triggered effects and spec-only artifacts.
# Only these explicitly selected player actions are shared.
# Faction-specific and separately learned travel actions stay optional.
MAGE_TRAVEL = [3561, 3562, 3563, 3565, 3566, 3567, 10059, 11416, 11417, 11418, 11419, 11420, 32266, 32267, 32271, 32272, 33690, 33691, 49358, 49359, 49360, 49361, 53140, 53142, 88342, 88345, 120145, 120146, 132621, 132626, 176242, 176244, 176246, 176248, 224869, 224871]
# Additional destination variants absent from the class snapshot; reviewed spell pages.
MAGE_TRAVEL += [35715,35717,88344,88346,132620,132627]

COMMON = {
    'warrior': dict(interrupt=[6552], movement=[6544], optional=[57755,355]),
    'paladin': dict(defensive=[642,633], movement=[190784,1044], control=[853], optional=[7328,62124]),
    'hunter': dict(defensive=[186265,109304,5384], movement=[186257], control=[187650,187698], optional=[883,83242,83243,83244,83245,982,2641,136,6991,1515,1462,6197,1543,209997,210000,125050]),
    'rogue': dict(interrupt=[1766], defensive=[185311,1966,31224], movement=[2983], control=[1833,6770,2094], cooldown=[1856], optional=[1784,921,1804,1725,114018,57934]),
    'priest': dict(optional=[2006,2096,1706], control=[9484,605], defensive=[586], dispel=[528,32375]),
    'death_knight': dict(interrupt=[47528], defensive=[48707,48792], movement=[212552,49576], control=[45524], resurrection=[61999], optional=[50977,3714,111673,56222]),
    'shaman': dict(interrupt=[57994], defensive=[108271], movement=[2645], dispel=[370], control=[51514,2484], optional=[2008,6196,546,556,2825,32182]),
    'mage': dict(interrupt=[2139], defensive=[45438], movement=[1953], control=[122,118], dispel=[30449], optional=[190336,130,80353]),
    'warlock': dict(defensive=[104773], resurrection=[20707], control=[5782,710], optional=[6201,755,126,5697,119898,698,1098,29893,111771,688,697,712,691,18540,1122]),
    'monk': dict(movement=[109132,101643,119996], control=[115078], optional=[115178,126892,126895,115546,117952]),
    'druid': dict(movement=[1850], resurrection=[20484], control=[339], optional=[768,5487,783,5215,50769,193753,18960,6795,8936]),
    'demon_hunter': dict(interrupt=[183752], control=[217832], optional=[131347,188501]),
}

# Per-spec overrides: explicit source-reviewed actions, with preparation available
# but not consuming automatic combat bindings. Artifact actions remain available for reservation before learning.
SPECS = {
    71: dict(core=[12294,167105,163201,1464,1680,845], defensive=[118038,34428], movement=[100], control=[1715,5246], cooldown=[1719,227847], optional=[18499,97462], artifact=209577),
    72: dict(core=[23881,85288,184367,100130,5308,190411], defensive=[184364], movement=[100], control=[12323,5246], cooldown=[1719], optional=[18499,97462], artifact=205545),
    73: dict(core=[23922,6572,6343,20243,190456,2565], defensive=[12975,871,1160,23920], movement=[198304], taunt=[355], cooldown=[1719], artifact=203524),
    65: dict(core=[20473,82326,19750,85222,183998,35395,20271], defensive=[498,1022,6940], dispel=[4987], cooldown=[31821,31842], optional=[53563,26573,212056], artifact=200652),
    66: dict(core=[31935,53595,20271,53600,26573], defensive=[184092,31850,86659,1022,6940], interrupt=[96231], taunt=[62124], dispel=[213644], optional=[19750], artifact=209202),
    70: dict(core=[35395,184575,20271,85256,53385], defensive=[184662,1022], interrupt=[96231], dispel=[213644], cooldown=[31884], control=[183218], optional=[19750,203538,203539], artifact=205273),
    253: dict(core=[34026,193455,120679,2643], interrupt=[147362], movement=[781], control=[5116], cooldown=[19574,193530], optional=[34477], artifact=207068),
    254: dict(core=[19434,185901,185358,2643], interrupt=[147362], movement=[781], control=[5116,186387], cooldown=[193526], optional=[34477], artifact=204147),
    255: dict(core=[190928,202800,185855,186270,187708,191433], interrupt=[187707], movement=[190925], control=[195645], cooldown=[186289], optional=[193265], artifact=203415),
    259: dict(core=[1329,703,1943,32645,51723], defensive=[5277], control=[408], movement=[36554], cooldown=[79140], optional=[2823,3408,8679,185565], artifact=192759),
    260: dict(core=[193315,185763,2098,193316,199804,13877,8676], defensive=[199754], control=[1776], cooldown=[13750], optional=[199740,199736], artifact=202665),
    261: dict(core=[53,185438,196819,195452,197835,212283,185313], defensive=[5277], control=[408], movement=[36554], cooldown=[121471], optional=[114014], artifact=209782),
    256: dict(core=[47540,186263,17,194509,200829,585,589], defensive=[33206], dispel=[527], movement=[73325], control=[8122], cooldown=[47536,62618,34433], optional=[212036], artifact=207946),
    257: dict(core=[2050,34861,2060,2061,33076,596,139,14914,585], defensive=[47788,19236], dispel=[527], movement=[73325], control=[88625], cooldown=[64843], optional=[132157,212036], artifact=208065),
    258: dict(core=[8092,15407,34914,589,32379,228260], defensive=[47585,15286,17,186263], interrupt=[15487], control=[8122], dispel=[213634], cooldown=[34433], optional=[232698], artifact=205065),
    252: dict(core=[55090,85948,47541,77575,43265], defensive=[49998], cooldown=[63560,49206], optional=[46584,42650], artifact=220143),
    262: dict(core=[188196,51505,188389,8042,188443,61882,196840], defensive=[8004], dispel=[51886], control=[51490], cooldown=[198067], optional=[198103], artifact=205495),
    263: dict(core=[17364,60103,193786,193796,187874,196834,187837], defensive=[8004], dispel=[51886], movement=[58875], cooldown=[51533], artifact=204945),
    264: dict(core=[61295,77472,8004,1064,73920,5394], dispel=[77130], cooldown=[98008,108280,79206], optional=[188196,188389,51505,188443,198103,212048], artifact=207778),
    62: dict(core=[30451,5143,44425,1449], defensive=[235450,110959], control=[31589], movement=[195676], cooldown=[12042,12051,205025], artifact=224968),
    63: dict(core=[133,108853,11366,2948,2120], defensive=[235313], control=[31661], cooldown=[190319], optional=[66], artifact=194466),
    64: dict(core=[116,30455,44614,84714,190356], defensive=[11426,235219], control=[120], cooldown=[12472], optional=[31687,66], artifact=214634),
    266: dict(core=[686,105174,104316,193396,603,193440,1454], defensive=[234153], optional=[30146], artifact=211714),
    268: dict(core=[121253,205523,100780,115181,115308,119582], defensive=[115203,115176,115072,116694], interrupt=[116705], dispel=[218164], taunt=[115546], artifact=214326),
    269: dict(core=[100780,100784,107428,113656,101546], defensive=[122470,116694], interrupt=[116705], movement=[101545], dispel=[218164], control=[116095], cooldown=[137639,115080], artifact=205320),
    270: dict(core=[115151,124682,116670,191837,116694,100780,100784,107428], defensive=[116849], dispel=[115450], cooldown=[116680,115310], optional=[212051], artifact=205406),
    102: dict(core=[190984,194153,78674,8921,93402,191034], defensive=[22812], interrupt=[78675], dispel=[2782], cooldown=[194223], optional=[24858,29166], artifact=202767),
    103: dict(core=[5221,1822,1079,22568,213764,106832], defensive=[61336], interrupt=[106839], movement=[106898], control=[22570], dispel=[2782], cooldown=[5217,106951], optional=[8921], artifact=210722),
    104: dict(core=[33917,77758,8921,213771,6807,192081], defensive=[22842,61336,22812], interrupt=[106839], movement=[106898], control=[99], taunt=[6795], dispel=[2782], artifact=200851),
    105: dict(core=[774,8936,33763,18562,48438,145205,5185], defensive=[102342,22812], dispel=[88423], control=[102793], cooldown=[740,29166], optional=[8921,93402,190984,212040], artifact=208253),
    577: dict(core=[162243,162794,188499,198013], defensive=[198589,196718], movement=[195072,198793], control=[179057], cooldown=[191427], optional=[185123], artifact=201467),
    581: dict(core=[203782,228477,178740,204596,203720], defensive=[204021,218256], movement=[189110], control=[207684], interrupt=[202137], taunt=[185245], cooldown=[187827], optional=[204157], artifact=207407),
}

# Talent spells are explicitly categorized: source pages also label many passive
# auras as "Instant", so casting-time heuristics cannot classify them safely.
ACTIVE_TALENTS = {
    'core': [7384,772,207982,217020,198034,205228,213757,223306,114165,204019,
             217200,53209,194599,212431,214579,198670,200163,194277,162488,212436,194855,
             16511,245388,196937,200758,5171,214621,129250,152118,204065,204197,
             32546,204883,205351,205385,207317,207311,152280,130736,
             117014,210714,201898,197211,197214,188089,73685,197995,
             157980,114923,153626,44457,198929,153561,205021,157997,112948,199786,153595,
             205181,196277,157695,123986,115098,116847,152175,124081,196725,
             202347,202028,52610,80313,209795,247454],
    'defensive': [197690,202168,205191,210191,215661,204018,213652,204150,
                  200025,207319,215864,198838,196555,236189,227225,
                  122281,122783,122278,108238,155835],
    'movement': [195457,121536,214121,192063,192077,196884,212653,108839,
                 115008,116841,102280,102401,232893],
    'control': [46968,107570,20066,115750,109248,19386,19577,191241,200108,
                199743,204263,205369,108194,192058,51485,196932,113724,157981,
                116844,119381,198898,5211,102359,132469,211881,202138],
    'cooldown': [107574,152277,12292,46924,118000,228920,114158,214202,105809,
                 204035,152262,231895,210220,131894,120360,201430,206817,206505,
                 201078,194407,200806,137619,152150,185767,51690,123040,10060,
                 246287,64901,200183,200174,193223,194918,207349,210643,108281,
                 16166,192222,192249,114050,114051,207399,157153,114052,
                 55342,116011,205032,205180,115399,132578,115288,123904,152173,
                 198664,197908,205636,202425,102560,202359,202770,102543,
                 202060,102558,204066,102351,33891,197721,206491,247938,211053,212084],
    'optional': [156910,194386,199483,205022,115315,115313,202360,192106],
}

# IDs of actions replaced or disabled by a selected talent (including passives).
REPLACES = {
    152277:[227847], 236279:[20243], 202168:[34428],
    204019:[53595], 204018:[1022], 213652:[184092], 217020:[35395],
    198034:[184575], 231895:[31884], 200025:[53563],
    217200:[120679], 214579:[185358,2643], 194277:[187698], 212436:[187708],
    200758:[53], 5171:[193316], 199743:[199740],
    123040:[34433], 200174:[34433], 204197:[589], 205369:[8122],
    207311:[55090], 207349:[49206], 152280:[43265],
    192249:[198067], 212653:[1953], 205024:[31687],
    157695:[686], 115008:[109132], 152173:[137639],
    102560:[194223], 102543:[106951], 202028:[213764],
    155580:[8921], 200108:[195645],
    203555:[162243],
}

# Passive affinities grant off-role actions; these remain optional for that spec.
GRANTS = {
    197488:[24858,78674,194153,190984,93402],
    197632:[24858,78674,194153],
    202157:[5221,1822,1079,22568,213764],
    202155:[5221,1822,1079,22568],
    197490:[5221,1822,1079,22568,213764],
    197491:[33917,77758,192081,22842],
    217615:[33917,192081,22842],
    197492:[774,18562,5185],
    155580:[155625],
}

LEGACY_ARTIFACTS = {250:205223, 251:190778, 265:216698, 267:196586}
ROLE_NAMES = {'core':'Core', 'defensive':'Defensive', 'movement':'Movement',
              'interrupt':'Interrupt', 'control':'Control', 'cooldown':'Cooldown',
              'optional':'Optional', 'dispel':'Dispel', 'taunt':'Taunt',
              'resurrection':'Combat resurrection'}
