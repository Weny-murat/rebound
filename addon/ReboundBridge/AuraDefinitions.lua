-- Reviewed against the local Legion WeakAuras 2.16.3 port. No executable payloads.
ReboundAuraDefinitions = {
  templateVersion=21, specId=267, specIndex=3, class='WARLOCK',
  group={id='Rebound / Warlock / Destruction',uid='RB267Group1',key='warlock.destruction'},
  trackers={
    {id='Rebound / Destruction / Soul Shards',uid='RB267Shard1',key='soul_shards',kind='power',powerType=7},
    {id='Rebound / Destruction / Immolate',uid='RB267Immol1',key='immolate',kind='own_aura',castId=348,auraId=157736},
    {id='Rebound / Destruction / Conflagrate',uid='RB267Confl1',key='conflagrate',kind='charges',castId=17962},
  },
}

-- Talent indexes are Legion row/column positions, checked against talents.json.
local function add(key,label,kind,castId,auraId,x,y,options)
  local list=ReboundAuraDefinitions.trackers
  local def={id='Rebound / Destruction / '..label,uid=string.format('RB267X%05d',#list-2),
    key=key,label=label,kind=kind,castId=castId,auraId=auraId,x=x,y=y}
  for k,v in pairs(options or {}) do def[k]=v end
  list[#list+1]=def
end
add('life_tap_buff','Life Tap buff','buff',1454,235156,108,-42,{talent=6,talentId=235157,missing=true})
add('backdraft','Backdraft','buff',196406,117828,36,-42,{talent=1,talentId=196406,stacks=true})
add('eradication','Eradication','debuff',196412,196414,-108,-104,{talent=5,talentId=196412,missing=true})
add('havoc_active','Havoc active','multi_aura',80240,80240,-36,-104)
add('havoc_cd','Havoc CD','cooldown',80240,nil,36,-104,{cooldownOnly=true})
add('rift','Dimensional Rift','charges',196586,nil,108,-104,{combat=true})
add('demonfire','Demonfire CD','cooldown',196447,nil,144,-166,{talent=20,talentId=196447,combat=true,readyReminder=3})
add('demonfire_channel','Demonfire channel','channel',196447,nil,0,-216,{talent=20,talentId=196447})
add('cataclysm','Cataclysm','cooldown',152108,nil,-72,-166,{talent=10,talentId=152108,combat=true})
add('harvest_cd','Soul Harvest CD','cooldown',196098,nil,0,-166,{talent=12,talentId=196098,combat=true})
add('harvest_buff','Soul Harvest buff','buff',196098,196098,72,-166,{talent=12,talentId=196098})
add('shadowburn','Shadowburn','cooldown',17877,nil,-144,-166,{talent=3,talentId=17877,combat=true})
add('burning_rush','Burning Rush','buff',111400,111400,-180,-270,{talent=14,talentId=111400})
add('dark_pact','Dark Pact active','buff',108416,108416,-108,-270,{talent=15,talentId=108416})
add('resolve','Resolve active','buff',104773,104773,-36,-270)
add('sacrifice','Sacrifice buff','buff',108503,196099,-108,-334,{talent=18,talentId=108503,refreshSeconds=120})
add('pet_missing','Pet missing','pet_missing',688,nil,-108,-334,{talents={16,17},combat=false})
add('low_mana','Low mana','low_mana',1454,nil,36,-270,{combat=true})
add('healthstone_missing','Healthstone missing','item_missing',6201,nil,-36,-334,{combat=false,itemId=5512})
add('healthstone_cd','Healthstone CD','item_cd',6201,nil,108,-270,{combat=true,itemId=5512})
add('conflagration_proc','Conflagration proc','buff',196546,196546,-180,-104,{stacks=true})
add('soulstone_cd','Soulstone CD','cooldown',20707,nil,180,-270,{combat=true,cooldownOnly=true})
add('coil_cd','Mortal Coil CD','cooldown',6789,nil,-180,-396,{talent=8,talentId=6789,combat=true,cooldownOnly=true})
add('shadowfury_cd','Shadowfury CD','cooldown',30283,nil,-108,-396,{talent=9,talentId=30283,combat=true,cooldownOnly=true})
add('circle_cd','Circle teleport CD','cooldown',48020,nil,-36,-396,{talent=7,talentId=48018,combat=true,cooldownOnly=true})
add('resolve_cd','Resolve CD','cooldown',104773,nil,36,-396,{combat=true,cooldownOnly=true})
add('dark_pact_cd','Dark Pact CD','cooldown',108416,nil,108,-396,{talent=15,talentId=108416,combat=true,cooldownOnly=true})
-- Service alternatives share one display; never four simultaneous duplicate CD icons.
add('service_cd','Service CD','service_cd',111859,nil,0,-458,{talent=17,talentId=108501,combat=true,
  spellIds={111859,111895,111896,111897}})

add('command_demon','Command Demon','cooldown',119898,nil,180,-396,{combat=true,petRequired=true})
add('doomguard','Doomguard CD','cooldown',18540,nil,-72,-458,{talents={17,18},combat=true,cooldownOnly=true})
add('infernal','Infernal CD','cooldown',1122,nil,72,-458,{talents={17,18},combat=true,cooldownOnly=true})

-- Explicit registry: importing one spec never changes another spec's ownership.
ReboundAuraPackages = {[267]=ReboundAuraDefinitions}
local function package(spec,index,class,label)
  local d={templateVersion=13,specId=spec,specIndex=index,class=class,label=label,
    group={id='Rebound / '..label,uid='RB'..spec..'Group1',key=class..'.'..spec},trackers={}}
  ReboundAuraPackages[spec]=d
  return function(key,label,kind,castId,auraId,options)
    local n=#d.trackers
    local t={key=key,label=label,kind=kind,castId=castId,auraId=auraId,
      id=d.group.id..' / '..label,uid=string.format('RB%dX%05d',spec,n+1),
      x=(n%6-2.5)*76,y=-86-math.floor(n/6)*68}
    for k,v in pairs(options or {}) do t[k]=v end
    d.trackers[n+1]=t
  end
end
local ww=package(269,3,'MONK','Monk / Windwalker')
ReboundAuraPackages[269].templateVersion=14
ww('energy','Energy','resource',nil,nil,{powerType=3,x=0,y=24})
ww('chi','Chi','resource',nil,nil,{powerType=12,x=0,y=-12})
ww('last_attack','Last attack - avoid repeat','combo',100780,nil,{x=-38,y=-78})
ww('hit_combo','Hit Combo','buff',196740,196741,{talent=18,talentId=196740,stacks=true,x=38,y=-78})
ww('blackout_proc','Blackout Kick!','buff',100784,116768)
ww('transfer_power','Transfer the Power','buff',195321,195321,{stacks=true})
ww('fof_channel','Fists of Fury channel','channel',113656,nil,{x=0,y=-42})
ww('fof_cd','Fists of Fury CD','cooldown',113656)
ww('rsk_cd','Rising Sun Kick CD','cooldown',107428)
ww('sef_buff','Storm Earth Fire active','buff',137639,137639)
ww('sef_charges','Storm Earth Fire charges','charges',137639)
ww('serenity','Serenity active','buff',152173,152173,{talent=21,talentId=152173})
ww('serenity_cd','Serenity CD','cooldown',152173,nil,{talent=21,talentId=152173})
ww('windlord','Strike of the Windlord','cooldown',205320)
ww('tod','Touch of Death active','debuff',115080,115080)
ww('tod_cd','Touch of Death CD','cooldown',115080)
ww('karma','Touch of Karma active','buff',122470,125174)
ww('karma_cd','Touch of Karma CD','cooldown',122470,nil,{cooldownOnly=true})
ww("chi_burst","Chi Burst CD","cooldown",123986,nil,{talent=1,talentId=123986,cooldownOnly=true})
ww("chi_wave","Chi Wave CD","cooldown",115098,nil,{talent=3,talentId=115098,cooldownOnly=true})
ww("torpedo","Chi Torpedo CD","cooldown",115008,nil,{talent=4,talentId=115008,cooldownOnly=true})
ww("tiger_lust","Tiger's Lust CD","cooldown",116841,nil,{talent=5,talentId=116841,cooldownOnly=true})
ww("elixir","Energizing Elixir CD","cooldown",115288,nil,{talent=7,talentId=115288,cooldownOnly=true})
ww("ring","Ring of Peace CD","cooldown",116844,nil,{talent=10,talentId=116844,cooldownOnly=true})
ww("statue","Black Ox Statue CD","cooldown",115315,nil,{talent=11,talentId=115315,cooldownOnly=true})
ww("leg_sweep","Leg Sweep CD","cooldown",119381,nil,{talent=12,talentId=119381,cooldownOnly=true})
ww("healing_elixir","Healing Elixir CD","cooldown",122281,nil,{talent=13,talentId=122281,cooldownOnly=true})
ww("diffuse","Diffuse Magic CD","cooldown",122783,nil,{talent=14,talentId=122783,cooldownOnly=true})
ww("dampen","Dampen Harm CD","cooldown",122278,nil,{talent=15,talentId=122278,cooldownOnly=true})
ww("rjw","Rushing Jade Wind CD","cooldown",116847,nil,{talent=16,talentId=116847,cooldownOnly=true})
ww("xuen","Xuen CD","cooldown",123904,nil,{talent=17,talentId=123904,cooldownOnly=true})
ww("wdp","Whirling Dragon Punch CD","cooldown",152175,nil,{talent=20,talentId=152175,cooldownOnly=true})
ww("eye","Eye of the Tiger","buff",196607,196608,{talent=2,talentId=196607})
ww("power_strikes","Power Strikes","buff",121817,129914,{talent=9,talentId=121817})
ww("diffuse_active","Diffuse Magic active","buff",122783,122783,{talent=14,talentId=122783})
ww("dampen_active","Dampen Harm active","buff",122278,122278,{talent=15,talentId=122278})
ww("rjw_active","Rushing Jade Wind active","buff",116847,116847,{talent=16,talentId=116847})

local frost=package(251,2,'DEATHKNIGHT','Death Knight / Frost')
frost('runic_power','Runic Power','resource',nil,nil,{powerType=6,x=0,y=24})
for i=1,6 do frost('rune_'..i,'Rune '..i,'rune',nil,nil,{rune=i,x=(i-3.5)*42,y=-12}) end
frost('killing_machine','Killing Machine','buff',51124,51124)
frost('rime','Rime','buff',59052,59052)
frost('fever','Frost Fever','debuff',49184,55095,{missing=true,combat=true})
frost('pillar','Pillar active','buff',51271,51271)
frost('pillar_cd','Pillar CD','cooldown',51271)
frost('winter','Remorseless Winter active','buff',196770,196770)
frost('winter_cd','Remorseless Winter CD','cooldown',196770)
frost('razorice','Razorice','debuff',51714,51714,{stacks=true})
frost('unholy_strength','Unholy Strength','buff',53365,53365)
frost('dark_succor','Dark Succor','buff',178819,178819)
frost('frozen_soul','Frozen Soul','buff',204957,204957,{stacks=true})
frost('sindragosa','Sindragosa Fury','cooldown',190778)
frost('empower','Empower Rune Weapon','cooldown',47568)
frost('ams','Anti-Magic Shell active','buff',48707,48707)
frost('ams_cd','Anti-Magic Shell CD','cooldown',48707,nil,{cooldownOnly=true})
frost('ibf','Icebound Fortitude active','buff',48792,48792)
frost('ibf_cd','Icebound Fortitude CD','cooldown',48792,nil,{cooldownOnly=true})
frost('raise_ally','Raise Ally CD','cooldown',61999,nil,{cooldownOnly=true})
frost("horn_cd","Horn of Winter CD","cooldown",57330,nil,{talent=6,talentId=57330})
frost("glacial_cd","Glacial Advance CD","cooldown",194913,nil,{talent=8,talentId=194913})
frost("sleet_cd","Blinding Sleet CD","cooldown",207167,nil,{talent=11,talentId=207167})
frost("obliteration_cd","Obliteration CD","cooldown",207256,nil,{talent=19,talentId=207256})
frost("breath_cd","Breath of Sindragosa CD","cooldown",152279,nil,{talent=20,talentId=152279})
frost("hungering_cd","Hungering Rune Weapon CD","cooldown",207127,nil,{talent=21,talentId=207127})
frost("icy_talons","Icy Talons","buff",194878,194879,{talent=2,talentId=194878,stacks=true})
frost("permafrost","Permafrost","buff",207200,207203,{talent=14,talentId=207200})
frost("gathering","Gathering Storm","buff",194912,211805,{talent=18,talentId=194912,stacks=true})
frost("obliteration","Obliteration active","buff",207256,207256,{talent=19,talentId=207256})
frost("breath","Breath active","buff",152279,152279,{talent=20,talentId=152279})
frost("hungering","Hungering active","buff",207127,207127,{talent=21,talentId=207127})

ReboundAuraPackages[269].summary=[[WINDWALKER - MECHANIC TRACKERS

Energy/Chi, stacks and charges remain visible. Swipes show time. The last attack icon turns red on a repeat.

Last attack uses ONE custom Lua trigger, reading your successful combat-log casts. It excludes pets, ticks and failed attempts. This is an experimental repeat reminder, not a rotation recommendation. Hit Combo is read from the actual buff separately. Reload/spec/death clears the uncertain history.]]
ReboundAuraPackages[251].summary=[[FROST DK - MECHANIC TRACKERS

Six separate rune cooldowns, Runic Power, Killing Machine/Rime, your target's Frost Fever, Razorice stacks, Pillar and Winter activity/CD, talent-gated Breath/Obliteration/Hungering Rune Weapon, defenses and artifact cooldown.

Uses native mechanic triggers and presentation-only custom Lua for compact placement. Rune colors separate recharging from ready. Breath activity is distinct from its cooldown; Runic Power remains visible.]]

-- BEGIN GENERATED ALL-SPEC PACKAGES (tools/build_auras.py)
-- Facts from the checked-in Legion catalog/evidence; do not edit generated rows.
ReboundAuraPackages[71] = {templateVersion=13,specId=71,specIndex=1,label="Warrior / Arms",group={id="Rebound / Warrior / Arms",uid="RB071Group1",key="WARRIOR.71"},summary="WARRIOR / ARMS - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Execute health windows, Tactician reset notification and Colossus Smash multi-target coverage.\n\nGear/set interactions and live-client acceptance remain pending.",class="WARRIOR",
  trackers={
    {key="power_1",label="Rage",kind="resource",uid="P0710000001",castId=nil,powerType=1,x=0,y=38,id="Rebound / Warrior / Arms / Rage"},
    {key="aura_60503",label="Overpower!",kind="buff",uid="B0710060503",castId=60503,auraId=60503,stacks=false,evidenceLine=68,unit="player",talent=2,talentId=7384,id="Rebound / Warrior / Arms / Overpower! (buff)"},
    {key="aura_188923",label="Cleave",kind="buff",uid="B0710188923",castId=188923,auraId=188923,stacks=true,evidenceLine=72,unit="player",id="Rebound / Warrior / Arms / Cleave (buff)"},
    {key="aura_209706",label="Shattered Defenses",kind="buff",uid="B0710209706",castId=209706,auraId=209706,stacks=false,evidenceLine=78,unit="player",id="Rebound / Warrior / Arms / Shattered Defenses (buff)"},
    {key="aura_208086",label="Colossus Smash",kind="debuff",uid="D0710208086",castId=208086,auraId=208086,stacks=false,evidenceLine=95,unit="target",id="Rebound / Warrior / Arms / Colossus Smash (debuff)"},
    {key="aura_772",label="Rend",kind="debuff",uid="D0710000772",castId=772,auraId=772,stacks=false,evidenceLine=88,unit="target",talent=8,talentId=772,missing=true,combat=true,id="Rebound / Warrior / Arms / Rend (debuff)"},
    {key="aura_1719",label="Battle Cry",kind="buff",uid="B0710001719",castId=1719,auraId=1719,stacks=false,evidenceLine=65,unit="player",id="Rebound / Warrior / Arms / Battle Cry (buff)"},
    {key="aura_107574",label="Avatar",kind="buff",uid="B0710107574",castId=107574,auraId=107574,stacks=false,evidenceLine=70,unit="player",talent=9,talentId=107574,id="Rebound / Warrior / Arms / Avatar (buff)"},
    {key="aura_118038",label="Die by the Sword",kind="buff",uid="B0710118038",castId=118038,auraId=118038,stacks=false,evidenceLine=71,unit="player",id="Rebound / Warrior / Arms / Die by the Sword (buff)"},
    {key="aura_248622",label="In For The Kill",kind="buff",uid="B0710248622",castId=248622,auraId=248622,stacks=false,evidenceLine=80,unit="player",talent=17,talentId=248621,id="Rebound / Warrior / Arms / In For The Kill (buff)"},
    {key="aura_215537",label="Trauma",kind="debuff",uid="D0710215537",castId=215537,auraId=215537,stacks=false,evidenceLine=97,unit="target",talent=7,talentId=215538,id="Rebound / Warrior / Arms / Trauma (debuff)"},
    {key="aura_207982",label="Focused Rage",kind="buff",uid="B0710207982",castId=207982,auraId=207982,stacks=true,evidenceLine=75,unit="player",talent=18,talentId=207982,id="Rebound / Warrior / Arms / Focused Rage (buff)"},
    {key="cd_6552",label="Pummel CD",kind="cooldown",uid="C0710006552",castId=6552,cooldownOnly=true,combat=true,id="Rebound / Warrior / Arms / Pummel CD"},
    {key="cd_12294",label="Mortal Strike CD",kind="cooldown",uid="C0710012294",castId=12294,cooldownOnly=true,combat=true,id="Rebound / Warrior / Arms / Mortal Strike CD"},
    {key="cd_167105",label="Colossus Smash CD",kind="cooldown",uid="C0710167105",castId=167105,cooldownOnly=true,combat=true,id="Rebound / Warrior / Arms / Colossus Smash CD"},
    {key="cd_845",label="Cleave CD",kind="cooldown",uid="C0710000845",castId=845,cooldownOnly=true,combat=true,id="Rebound / Warrior / Arms / Cleave CD"},
    {key="cd_118038",label="Die by the Sword CD",kind="cooldown",uid="C0710118038",castId=118038,cooldownOnly=true,combat=true,id="Rebound / Warrior / Arms / Die by the Sword CD"},
    {key="cd_34428",label="Victory Rush CD",kind="cooldown",uid="C0710034428",castId=34428,cooldownOnly=true,combat=true,id="Rebound / Warrior / Arms / Victory Rush CD"},
    {key="cd_1719",label="Battle Cry CD",kind="cooldown",uid="C0710001719",castId=1719,cooldownOnly=true,combat=true,id="Rebound / Warrior / Arms / Battle Cry CD"},
    {key="cd_209577",label="Warbreaker CD",kind="cooldown",uid="C0710209577",castId=209577,cooldownOnly=true,combat=true,id="Rebound / Warrior / Arms / Warbreaker CD"},
    {key="cd_7384",label="Overpower CD",kind="cooldown",uid="C0710007384",castId=7384,cooldownOnly=true,combat=true,talent=2,talentId=7384,id="Rebound / Warrior / Arms / Overpower CD"},
    {key="cd_772",label="Rend CD",kind="cooldown",uid="C0710000772",castId=772,cooldownOnly=true,combat=true,talent=8,talentId=772,id="Rebound / Warrior / Arms / Rend CD"},
    {key="cd_107574",label="Avatar CD",kind="cooldown",uid="C0710107574",castId=107574,cooldownOnly=true,combat=true,talent=9,talentId=107574,id="Rebound / Warrior / Arms / Avatar CD"},
    {key="cd_197690",label="Defensive Stance CD",kind="cooldown",uid="C0710197690",castId=197690,cooldownOnly=true,combat=true,talent=12,talentId=197690,id="Rebound / Warrior / Arms / Defensive Stance CD"},
    {key="cd_207982",label="Focused Rage CD",kind="cooldown",uid="C0710207982",castId=207982,cooldownOnly=true,combat=true,talent=18,talentId=207982,id="Rebound / Warrior / Arms / Focused Rage CD"},
    {key="cd_152277",label="Ravager CD",kind="cooldown",uid="C0710152277",castId=152277,cooldownOnly=true,combat=true,talent=21,talentId=152277,id="Rebound / Warrior / Arms / Ravager CD"},
  }
}
ReboundAuraPackages[72] = {templateVersion=13,specId=72,specIndex=2,label="Warrior / Fury",group={id="Rebound / Warrior / Fury",uid="RB072Group1",key="WARRIOR.72"},summary="WARRIOR / FURY - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Execute/Juggernaut expiry urgency and Enrage/Rampage resource decision logic.\n\nGear/set interactions and live-client acceptance remain pending.",class="WARRIOR",
  trackers={
    {key="power_1",label="Rage",kind="resource",uid="P0720000001",castId=nil,powerType=1,x=0,y=38,id="Rebound / Warrior / Fury / Rage"},
    {key="aura_184362",label="Enrage",kind="buff",uid="B0720184362",castId=184362,auraId=184362,stacks=false,evidenceLine=180,unit="player",id="Rebound / Warrior / Fury / Enrage (buff)"},
    {key="aura_85739",label="Meat Cleaver",kind="buff",uid="B0720085739",castId=85739,auraId=85739,stacks=false,evidenceLine=176,unit="player",id="Rebound / Warrior / Fury / Meat Cleaver (buff)"},
    {key="aura_200875",label="Juggernaut",kind="buff",uid="B0720200875",castId=200875,auraId=200875,stacks=true,evidenceLine=182,unit="player",id="Rebound / Warrior / Fury / Juggernaut (buff)"},
    {key="aura_206316",label="Massacre",kind="buff",uid="B0720206316",castId=206316,auraId=206316,stacks=false,evidenceLine=191,unit="player",talent=13,talentId=206315,id="Rebound / Warrior / Fury / Massacre (buff)"},
    {key="aura_215572",label="Frothing Berserker",kind="buff",uid="B0720215572",castId=215572,auraId=215572,stacks=false,evidenceLine=195,unit="player",talent=14,talentId=215571,id="Rebound / Warrior / Fury / Frothing Berserker (buff)"},
    {key="aura_202539",label="Frenzy",kind="buff",uid="B0720202539",castId=202539,auraId=202539,stacks=true,evidenceLine=190,unit="player",talent=17,talentId=206313,id="Rebound / Warrior / Fury / Frenzy (buff)"},
    {key="aura_215570",label="Wrecking Ball",kind="buff",uid="B0720215570",castId=215570,auraId=215570,stacks=false,evidenceLine=193,unit="player",talent=7,talentId=215569,id="Rebound / Warrior / Fury / Wrecking Ball (buff)"},
    {key="aura_1719",label="Battle Cry",kind="buff",uid="B0720001719",castId=1719,auraId=1719,stacks=false,evidenceLine=172,unit="player",id="Rebound / Warrior / Fury / Battle Cry (buff)"},
    {key="aura_184364",label="Enraged Regeneration",kind="buff",uid="B0720184364",castId=184364,auraId=184364,stacks=false,evidenceLine=181,unit="player",id="Rebound / Warrior / Fury / Enraged Regeneration (buff)"},
    {key="aura_12292",label="Bloodbath",kind="buff",uid="B0720012292",castId=12292,auraId=12292,stacks=false,evidenceLine=173,unit="player",talent=16,talentId=12292,id="Rebound / Warrior / Fury / Bloodbath (buff)"},
    {key="aura_215557",label="War Machine",kind="buff",uid="B0720215557",castId=215557,auraId=215557,stacks=false,evidenceLine=194,unit="player",talent=1,talentId=215556,id="Rebound / Warrior / Fury / War Machine (buff)"},
    {key="aura_200986",label="Odyn's Champion",kind="buff",uid="B0720200986",castId=200986,auraId=200986,stacks=false,evidenceLine=187,unit="player",id="Rebound / Warrior / Fury / Odyn's Champion (buff)"},
    {key="cd_6552",label="Pummel CD",kind="cooldown",uid="C0720006552",castId=6552,cooldownOnly=true,combat=true,id="Rebound / Warrior / Fury / Pummel CD"},
    {key="cd_23881",label="Bloodthirst CD",kind="cooldown",uid="C0720023881",castId=23881,cooldownOnly=true,combat=true,id="Rebound / Warrior / Fury / Bloodthirst CD"},
    {key="cd_85288",label="Raging Blow CD",kind="cooldown",uid="C0720085288",castId=85288,cooldownOnly=true,combat=true,id="Rebound / Warrior / Fury / Raging Blow CD"},
    {key="cd_184364",label="Enraged Regeneration CD",kind="cooldown",uid="C0720184364",castId=184364,cooldownOnly=true,combat=true,id="Rebound / Warrior / Fury / Enraged Regeneration CD"},
    {key="cd_1719",label="Battle Cry CD",kind="cooldown",uid="C0720001719",castId=1719,cooldownOnly=true,combat=true,id="Rebound / Warrior / Fury / Battle Cry CD"},
    {key="cd_205545",label="Odyn's Fury CD",kind="cooldown",uid="C0720205545",castId=205545,cooldownOnly=true,combat=true,id="Rebound / Warrior / Fury / Odyn's Fury CD"},
    {key="cd_107574",label="Avatar CD",kind="cooldown",uid="C0720107574",castId=107574,cooldownOnly=true,combat=true,talent=9,talentId=107574,id="Rebound / Warrior / Fury / Avatar CD"},
    {key="cd_12292",label="Bloodbath CD",kind="cooldown",uid="C0720012292",castId=12292,cooldownOnly=true,combat=true,talent=16,talentId=12292,id="Rebound / Warrior / Fury / Bloodbath CD"},
    {key="cd_46924",label="Bladestorm CD",kind="cooldown",uid="C0720046924",castId=46924,cooldownOnly=true,combat=true,talent=19,talentId=46924,id="Rebound / Warrior / Fury / Bladestorm CD"},
    {key="cd_118000",label="Dragon Roar CD",kind="cooldown",uid="C0720118000",castId=118000,cooldownOnly=true,combat=true,talent=21,talentId=118000,id="Rebound / Warrior / Fury / Dragon Roar CD"},
  }
}
ReboundAuraPackages[73] = {templateVersion=13,specId=73,specIndex=3,label="Warrior / Protection",group={id="Rebound / Warrior / Protection",uid="RB073Group1",key="WARRIOR.73"},summary="WARRIOR / PROTECTION - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Exact Ignore Pain absorb amount and Vengeance cost pairing.\n\nGear/set interactions and live-client acceptance remain pending.",class="WARRIOR",
  trackers={
    {key="power_1",label="Rage",kind="resource",uid="P0730000001",castId=nil,powerType=1,x=0,y=38,id="Rebound / Warrior / Protection / Rage"},
    {key="aura_132404",label="Shield Block",kind="buff",uid="B0730132404",castId=132404,auraId=132404,stacks=false,evidenceLine=286,unit="player",id="Rebound / Warrior / Protection / Shield Block (buff)"},
    {key="aura_190456",label="Ignore Pain",kind="buff",uid="B0730190456",castId=190456,auraId=190456,stacks=false,evidenceLine=290,unit="player",id="Rebound / Warrior / Protection / Ignore Pain (buff)"},
    {key="aura_202573",label="Vengeance: Revenge",kind="buff",uid="B0730202573",castId=202573,auraId=202573,stacks=false,evidenceLine=293,unit="player",talent=16,talentId=202572,id="Rebound / Warrior / Protection / Vengeance: Revenge (buff)"},
    {key="aura_202574",label="Vengeance: Ignore Pain",kind="buff",uid="B0730202574",castId=202574,auraId=202574,stacks=false,evidenceLine=294,unit="player",talent=16,talentId=202572,id="Rebound / Warrior / Protection / Vengeance: Ignore Pain (buff)"},
    {key="aura_202602",label="Into the Fray",kind="buff",uid="B0730202602",castId=202602,auraId=202602,stacks=true,evidenceLine=295,unit="player",talent=17,talentId=202603,id="Rebound / Warrior / Protection / Into the Fray (buff)"},
    {key="aura_203581",label="Dragon Scales",kind="buff",uid="B0730203581",castId=203581,auraId=203581,stacks=false,evidenceLine=297,unit="player",id="Rebound / Warrior / Protection / Dragon Scales (buff)"},
    {key="aura_203524",label="Neltharion's Fury",kind="buff",uid="B0730203524",castId=203524,auraId=203524,stacks=false,evidenceLine=296,unit="player",id="Rebound / Warrior / Protection / Neltharion's Fury (buff)"},
    {key="aura_871",label="Shield Wall",kind="buff",uid="B0730000871",castId=871,auraId=871,stacks=false,evidenceLine=280,unit="player",id="Rebound / Warrior / Protection / Shield Wall (buff)"},
    {key="aura_12975",label="Last Stand",kind="buff",uid="B0730012975",castId=12975,auraId=12975,stacks=false,evidenceLine=281,unit="player",id="Rebound / Warrior / Protection / Last Stand (buff)"},
    {key="aura_23920",label="Spell Reflection",kind="buff",uid="B0730023920",castId=23920,auraId=23920,stacks=false,evidenceLine=283,unit="player",id="Rebound / Warrior / Protection / Spell Reflection (buff)"},
    {key="aura_202289",label="Renewed Fury",kind="buff",uid="B0730202289",castId=202289,auraId=202289,stacks=false,evidenceLine=292,unit="player",talent=7,talentId=202288,id="Rebound / Warrior / Protection / Renewed Fury (buff)"},
    {key="cd_6552",label="Pummel CD",kind="cooldown",uid="C0730006552",castId=6552,cooldownOnly=true,combat=true,id="Rebound / Warrior / Protection / Pummel CD"},
    {key="cd_355",label="Taunt CD",kind="cooldown",uid="C0730000355",castId=355,cooldownOnly=true,combat=true,id="Rebound / Warrior / Protection / Taunt CD"},
    {key="cd_23922",label="Shield Slam CD",kind="cooldown",uid="C0730023922",castId=23922,cooldownOnly=true,combat=true,id="Rebound / Warrior / Protection / Shield Slam CD"},
    {key="cd_6572",label="Revenge CD",kind="cooldown",uid="C0730006572",castId=6572,cooldownOnly=true,combat=true,id="Rebound / Warrior / Protection / Revenge CD"},
    {key="cd_6343",label="Thunder Clap CD",kind="cooldown",uid="C0730006343",castId=6343,cooldownOnly=true,combat=true,id="Rebound / Warrior / Protection / Thunder Clap CD"},
    {key="cd_2565",label="Shield Block CD",kind="cooldown",uid="C0730002565",castId=2565,cooldownOnly=true,combat=true,id="Rebound / Warrior / Protection / Shield Block CD"},
    {key="cd_12975",label="Last Stand CD",kind="cooldown",uid="C0730012975",castId=12975,cooldownOnly=true,combat=true,id="Rebound / Warrior / Protection / Last Stand CD"},
    {key="cd_871",label="Shield Wall CD",kind="cooldown",uid="C0730000871",castId=871,cooldownOnly=true,combat=true,id="Rebound / Warrior / Protection / Shield Wall CD"},
    {key="cd_1160",label="Demoralizing Shout CD",kind="cooldown",uid="C0730001160",castId=1160,cooldownOnly=true,combat=true,id="Rebound / Warrior / Protection / Demoralizing Shout CD"},
    {key="cd_23920",label="Spell Reflection CD",kind="cooldown",uid="C0730023920",castId=23920,cooldownOnly=true,combat=true,id="Rebound / Warrior / Protection / Spell Reflection CD"},
    {key="cd_1719",label="Battle Cry CD",kind="cooldown",uid="C0730001719",castId=1719,cooldownOnly=true,combat=true,id="Rebound / Warrior / Protection / Battle Cry CD"},
    {key="cd_203524",label="Neltharion's Fury CD",kind="cooldown",uid="C0730203524",castId=203524,cooldownOnly=true,combat=true,id="Rebound / Warrior / Protection / Neltharion's Fury CD"},
    {key="cd_202168",label="Impending Victory CD",kind="cooldown",uid="C0730202168",castId=202168,cooldownOnly=true,combat=true,talent=4,talentId=202168,id="Rebound / Warrior / Protection / Impending Victory CD"},
    {key="cd_107574",label="Avatar CD",kind="cooldown",uid="C0730107574",castId=107574,cooldownOnly=true,combat=true,talent=9,talentId=107574,id="Rebound / Warrior / Protection / Avatar CD"},
    {key="cd_228920",label="Ravager CD",kind="cooldown",uid="C0730228920",castId=228920,cooldownOnly=true,combat=true,talent=21,talentId=228920,id="Rebound / Warrior / Protection / Ravager CD"},
  }
}
ReboundAuraPackages[65] = {templateVersion=13,specId=65,specIndex=1,label="Paladin / Holy",group={id="Rebound / Paladin / Holy",uid="RB065Group1",key="PALADIN.65"},summary="PALADIN / HOLY - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Beacon assignment/absence validation, mastery distance and exact absorbs.\n\nGear/set interactions and live-client acceptance remain pending.",class="PALADIN",
  trackers={
    {key="power_0",label="Mana",kind="resource",uid="P0650000000",castId=nil,powerType=0,x=0,y=38,id="Rebound / Paladin / Holy / Mana"},
    {key="aura_54149",label="Infusion of Light",kind="buff",uid="B0650054149",castId=54149,auraId=54149,stacks=false,evidenceLine=397,unit="player",id="Rebound / Paladin / Holy / Infusion of Light (buff)"},
    {key="aura_216413",label="Divine Purpose",kind="buff",uid="B0650216413",castId=216413,auraId=216413,stacks=false,evidenceLine=410,unit="player",talent=13,talentId=197646,id="Rebound / Paladin / Holy / Divine Purpose (buff)"},
    {key="aura_31842",label="Avenging Wrath",kind="buff",uid="B0650031842",castId=31842,auraId=31842,stacks=false,evidenceLine=395,unit="player",id="Rebound / Paladin / Holy / Avenging Wrath (buff)"},
    {key="aura_105809",label="Holy Avenger",kind="buff",uid="B0650105809",castId=105809,auraId=105809,stacks=false,evidenceLine=398,unit="player",talent=14,talentId=105809,id="Rebound / Paladin / Holy / Holy Avenger (buff)"},
    {key="aura_214202",label="Rule of Law",kind="buff",uid="B0650214202",castId=214202,auraId=214202,stacks=false,evidenceLine=409,unit="player",talent=6,talentId=214202,id="Rebound / Paladin / Holy / Rule of Law (buff)"},
    {key="aura_53563",label="Beacon of Light",kind="group_aura",uid="G0650053563",castId=53563,auraId=53563,stacks=false,evidenceLine=396,unit="player",id="Rebound / Paladin / Holy / Beacon of Light (group_aura)"},
    {key="aura_156910",label="Beacon of Faith",kind="group_aura",uid="G0650156910",castId=156910,auraId=156910,stacks=false,evidenceLine=399,unit="target",talent=19,talentId=156910,id="Rebound / Paladin / Holy / Beacon of Faith (group_aura)"},
    {key="aura_200025",label="Beacon of Virtue",kind="group_aura",uid="G0650200025",castId=200025,auraId=200025,stacks=false,evidenceLine=402,unit="player",talent=21,talentId=200025,id="Rebound / Paladin / Holy / Beacon of Virtue (group_aura)"},
    {key="aura_223306",label="Bestow Faith",kind="group_aura",uid="G0650223306",castId=223306,auraId=223306,stacks=false,evidenceLine=412,unit="player",talent=1,talentId=223306,id="Rebound / Paladin / Holy / Bestow Faith (group_aura)"},
    {key="aura_200652",label="Tyr's Deliverance",kind="group_aura",uid="G0650200652",castId=200652,auraId=200652,stacks=false,evidenceLine=404,unit="player",id="Rebound / Paladin / Holy / Tyr's Deliverance (group_aura)"},
    {key="aura_498",label="Divine Protection",kind="buff",uid="B0650000498",castId=498,auraId=498,stacks=false,evidenceLine=389,unit="player",id="Rebound / Paladin / Holy / Divine Protection (buff)"},
    {key="aura_31821",label="Aura Mastery",kind="buff",uid="B0650031821",castId=31821,auraId=31821,stacks=false,evidenceLine=394,unit="player",id="Rebound / Paladin / Holy / Aura Mastery (buff)"},
    {key="cd_642",label="Divine Shield CD",kind="cooldown",uid="C0650000642",castId=642,cooldownOnly=true,combat=true,id="Rebound / Paladin / Holy / Divine Shield CD"},
    {key="cd_633",label="Lay on Hands CD",kind="cooldown",uid="C0650000633",castId=633,cooldownOnly=true,combat=true,id="Rebound / Paladin / Holy / Lay on Hands CD"},
    {key="cd_20473",label="Holy Shock CD",kind="cooldown",uid="C0650020473",castId=20473,cooldownOnly=true,combat=true,id="Rebound / Paladin / Holy / Holy Shock CD"},
    {key="cd_85222",label="Light of Dawn CD",kind="cooldown",uid="C0650085222",castId=85222,cooldownOnly=true,combat=true,id="Rebound / Paladin / Holy / Light of Dawn CD"},
    {key="cd_35395",label="Crusader Strike CD",kind="cooldown",uid="C0650035395",castId=35395,cooldownOnly=true,combat=true,id="Rebound / Paladin / Holy / Crusader Strike CD"},
    {key="cd_20271",label="Judgment CD",kind="cooldown",uid="C0650020271",castId=20271,cooldownOnly=true,combat=true,id="Rebound / Paladin / Holy / Judgment CD"},
    {key="cd_498",label="Divine Protection CD",kind="cooldown",uid="C0650000498",castId=498,cooldownOnly=true,combat=true,id="Rebound / Paladin / Holy / Divine Protection CD"},
    {key="cd_1022",label="Blessing of Protection CD",kind="cooldown",uid="C0650001022",castId=1022,cooldownOnly=true,combat=true,id="Rebound / Paladin / Holy / Blessing of Protection CD"},
    {key="cd_6940",label="Blessing of Sacrifice CD",kind="cooldown",uid="C0650006940",castId=6940,cooldownOnly=true,combat=true,id="Rebound / Paladin / Holy / Blessing of Sacrifice CD"},
    {key="cd_31821",label="Aura Mastery CD",kind="cooldown",uid="C0650031821",castId=31821,cooldownOnly=true,combat=true,id="Rebound / Paladin / Holy / Aura Mastery CD"},
    {key="cd_31842",label="Avenging Wrath CD",kind="cooldown",uid="C0650031842",castId=31842,cooldownOnly=true,combat=true,id="Rebound / Paladin / Holy / Avenging Wrath CD"},
    {key="cd_200652",label="Tyr's Deliverance CD",kind="cooldown",uid="C0650200652",castId=200652,cooldownOnly=true,combat=true,id="Rebound / Paladin / Holy / Tyr's Deliverance CD"},
    {key="cd_223306",label="Bestow Faith CD",kind="cooldown",uid="C0650223306",castId=223306,cooldownOnly=true,combat=true,talent=1,talentId=223306,id="Rebound / Paladin / Holy / Bestow Faith CD"},
    {key="cd_114158",label="Light's Hammer CD",kind="cooldown",uid="C0650114158",castId=114158,cooldownOnly=true,combat=true,talent=2,talentId=114158,id="Rebound / Paladin / Holy / Light's Hammer CD"},
    {key="cd_214202",label="Rule of Law CD",kind="cooldown",uid="C0650214202",castId=214202,cooldownOnly=true,combat=true,talent=6,talentId=214202,id="Rebound / Paladin / Holy / Rule of Law CD"},
    {key="cd_105809",label="Holy Avenger CD",kind="cooldown",uid="C0650105809",castId=105809,cooldownOnly=true,combat=true,talent=14,talentId=105809,id="Rebound / Paladin / Holy / Holy Avenger CD"},
    {key="cd_114165",label="Holy Prism CD",kind="cooldown",uid="C0650114165",castId=114165,cooldownOnly=true,combat=true,talent=15,talentId=114165,id="Rebound / Paladin / Holy / Holy Prism CD"},
    {key="cd_200025",label="Beacon of Virtue CD",kind="cooldown",uid="C0650200025",castId=200025,cooldownOnly=true,combat=true,talent=21,talentId=200025,id="Rebound / Paladin / Holy / Beacon of Virtue CD"},
  }
}
ReboundAuraPackages[66] = {templateVersion=13,specId=66,specIndex=2,label="Paladin / Protection",group={id="Rebound / Paladin / Protection",uid="RB066Group1",key="PALADIN.66"},summary="PALADIN / PROTECTION - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Shield of the Righteous coverage gaps and Consecration position; exact absorbs.\n\nGear/set interactions and live-client acceptance remain pending.",class="PALADIN",
  trackers={
    {key="power_0",label="Mana",kind="resource",uid="P0660000000",castId=nil,powerType=0,x=0,y=38,id="Rebound / Paladin / Protection / Mana"},
    {key="aura_132403",label="Shield of the Righteous",kind="buff",uid="B0660132403",castId=132403,auraId=132403,stacks=false,evidenceLine=514,unit="player",id="Rebound / Paladin / Protection / Shield of the Righteous (buff)"},
    {key="aura_188370",label="Consecration",kind="buff",uid="B0660188370",castId=188370,auraId=188370,stacks=false,evidenceLine=516,unit="player",id="Rebound / Paladin / Protection / Consecration (buff)"},
    {key="aura_152262",label="Seraphim",kind="buff",uid="B0660152262",castId=152262,auraId=152262,stacks=false,evidenceLine=515,unit="player",talent=20,talentId=152262,id="Rebound / Paladin / Protection / Seraphim (buff)"},
    {key="aura_31850",label="Ardent Defender",kind="buff",uid="B0660031850",castId=31850,auraId=31850,stacks=false,evidenceLine=511,unit="player",id="Rebound / Paladin / Protection / Ardent Defender (buff)"},
    {key="aura_86659",label="Guardian of Ancient Kings",kind="buff",uid="B0660086659",castId=86659,auraId=86659,stacks=false,evidenceLine=513,unit="player",id="Rebound / Paladin / Protection / Guardian of Ancient Kings (buff)"},
    {key="aura_31884",label="Avenging Wrath",kind="buff",uid="B0660031884",castId=31884,auraId=31884,stacks=false,evidenceLine=512,unit="player",id="Rebound / Paladin / Protection / Avenging Wrath (buff)"},
    {key="aura_209388",label="Bulwark of Order",kind="buff",uid="B0660209388",castId=209388,auraId=209388,stacks=false,evidenceLine=522,unit="player",id="Rebound / Paladin / Protection / Bulwark of Order (buff)"},
    {key="aura_209540",label="Light of the Titans",kind="buff",uid="B0660209540",castId=209540,auraId=209540,stacks=false,evidenceLine=523,unit="player",id="Rebound / Paladin / Protection / Light of the Titans (buff)"},
    {key="aura_204018",label="Blessing of Spellwarding",kind="group_aura",uid="G0660204018",castId=204018,auraId=204018,stacks=false,evidenceLine=519,unit="group",talent=10,talentId=204018,id="Rebound / Paladin / Protection / Blessing of Spellwarding (group_aura)"},
    {key="aura_204150",label="Aegis of Light",kind="buff",uid="B0660204150",castId=204150,auraId=204150,stacks=false,evidenceLine=520,unit="player",talent=16,talentId=204150,id="Rebound / Paladin / Protection / Aegis of Light (buff)"},
    {key="cd_642",label="Divine Shield CD",kind="cooldown",uid="C0660000642",castId=642,cooldownOnly=true,combat=true,id="Rebound / Paladin / Protection / Divine Shield CD"},
    {key="cd_633",label="Lay on Hands CD",kind="cooldown",uid="C0660000633",castId=633,cooldownOnly=true,combat=true,id="Rebound / Paladin / Protection / Lay on Hands CD"},
    {key="cd_62124",label="Hand of Reckoning CD",kind="cooldown",uid="C0660062124",castId=62124,cooldownOnly=true,combat=true,id="Rebound / Paladin / Protection / Hand of Reckoning CD"},
    {key="cd_31935",label="Avenger's Shield CD",kind="cooldown",uid="C0660031935",castId=31935,cooldownOnly=true,combat=true,id="Rebound / Paladin / Protection / Avenger's Shield CD"},
    {key="cd_53595",label="Hammer of the Righteous CD",kind="cooldown",uid="C0660053595",castId=53595,cooldownOnly=true,combat=true,id="Rebound / Paladin / Protection / Hammer of the Righteous CD"},
    {key="cd_20271",label="Judgment CD",kind="cooldown",uid="C0660020271",castId=20271,cooldownOnly=true,combat=true,id="Rebound / Paladin / Protection / Judgment CD"},
    {key="cd_53600",label="Shield of the Righteous CD",kind="cooldown",uid="C0660053600",castId=53600,cooldownOnly=true,combat=true,id="Rebound / Paladin / Protection / Shield of the Righteous CD"},
    {key="cd_26573",label="Consecration CD",kind="cooldown",uid="C0660026573",castId=26573,cooldownOnly=true,combat=true,id="Rebound / Paladin / Protection / Consecration CD"},
    {key="cd_184092",label="Light of the Protector CD",kind="cooldown",uid="C0660184092",castId=184092,cooldownOnly=true,combat=true,id="Rebound / Paladin / Protection / Light of the Protector CD"},
    {key="cd_31850",label="Ardent Defender CD",kind="cooldown",uid="C0660031850",castId=31850,cooldownOnly=true,combat=true,id="Rebound / Paladin / Protection / Ardent Defender CD"},
    {key="cd_86659",label="Guardian of Ancient Kings CD",kind="cooldown",uid="C0660086659",castId=86659,cooldownOnly=true,combat=true,id="Rebound / Paladin / Protection / Guardian of Ancient Kings CD"},
    {key="cd_6940",label="Blessing of Sacrifice CD",kind="cooldown",uid="C0660006940",castId=6940,cooldownOnly=true,combat=true,id="Rebound / Paladin / Protection / Blessing of Sacrifice CD"},
    {key="cd_96231",label="Rebuke CD",kind="cooldown",uid="C0660096231",castId=96231,cooldownOnly=true,combat=true,id="Rebound / Paladin / Protection / Rebuke CD"},
    {key="cd_209202",label="Eye of Tyr CD",kind="cooldown",uid="C0660209202",castId=209202,cooldownOnly=true,combat=true,id="Rebound / Paladin / Protection / Eye of Tyr CD"},
    {key="cd_204019",label="Blessed Hammer CD",kind="cooldown",uid="C0660204019",castId=204019,cooldownOnly=true,combat=true,talent=2,talentId=204019,id="Rebound / Paladin / Protection / Blessed Hammer CD"},
    {key="cd_204035",label="Bastion of Light CD",kind="cooldown",uid="C0660204035",castId=204035,cooldownOnly=true,combat=true,talent=5,talentId=204035,id="Rebound / Paladin / Protection / Bastion of Light CD"},
    {key="cd_204018",label="Blessing of Spellwarding CD",kind="cooldown",uid="C0660204018",castId=204018,cooldownOnly=true,combat=true,talent=10,talentId=204018,id="Rebound / Paladin / Protection / Blessing of Spellwarding CD"},
    {key="cd_213652",label="Hand of the Protector CD",kind="cooldown",uid="C0660213652",castId=213652,cooldownOnly=true,combat=true,talent=13,talentId=213652,id="Rebound / Paladin / Protection / Hand of the Protector CD"},
    {key="cd_204150",label="Aegis of Light CD",kind="cooldown",uid="C0660204150",castId=204150,cooldownOnly=true,combat=true,talent=16,talentId=204150,id="Rebound / Paladin / Protection / Aegis of Light CD"},
    {key="cd_152262",label="Seraphim CD",kind="cooldown",uid="C0660152262",castId=152262,cooldownOnly=true,combat=true,talent=20,talentId=152262,id="Rebound / Paladin / Protection / Seraphim CD"},
  }
}
ReboundAuraPackages[70] = {templateVersion=13,specId=70,specIndex=3,label="Paladin / Retribution",group={id="Rebound / Paladin / Retribution",uid="RB070Group1",key="PALADIN.70"},summary="PALADIN / RETRIBUTION - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Judgment target switching and Holy Power overflow advice.\n\nGear/set interactions and live-client acceptance remain pending.",class="PALADIN",
  trackers={
    {key="power_9",label="Holy Power",kind="resource",uid="P0700000009",castId=nil,powerType=9,x=0,y=38,id="Rebound / Paladin / Retribution / Holy Power"},
    {key="aura_223819",label="Divine Purpose",kind="buff",uid="B0700223819",castId=223819,auraId=223819,stacks=false,evidenceLine=631,unit="player",talent=19,talentId=223817,id="Rebound / Paladin / Retribution / Divine Purpose (buff)"},
    {key="aura_224668",label="Crusade",kind="buff",uid="B0700224668",castId=224668,auraId=224668,stacks=true,evidenceLine=632,unit="player",talent=20,talentId=231895,id="Rebound / Paladin / Retribution / Crusade (buff)"},
    {key="aura_209785",label="The Fires of Justice",kind="buff",uid="B0700209785",castId=209785,auraId=209785,stacks=false,evidenceLine=628,unit="player",talent=4,talentId=203316,id="Rebound / Paladin / Retribution / The Fires of Justice (buff)"},
    {key="aura_217020",label="Zeal",kind="buff",uid="B0700217020",castId=217020,auraId=217020,stacks=true,evidenceLine=629,unit="player",talent=5,talentId=217020,id="Rebound / Paladin / Retribution / Zeal (buff)"},
    {key="aura_197277",label="Judgment",kind="debuff",uid="D0700197277",castId=197277,auraId=197277,stacks=false,evidenceLine=646,unit="target",id="Rebound / Paladin / Retribution / Judgment (debuff)"},
    {key="aura_184662",label="Shield of Vengeance",kind="buff",uid="B0700184662",castId=184662,auraId=184662,stacks=false,evidenceLine=624,unit="player",id="Rebound / Paladin / Retribution / Shield of Vengeance (buff)"},
    {key="aura_31884",label="Avenging Wrath",kind="buff",uid="B0700031884",castId=31884,auraId=31884,stacks=false,evidenceLine=623,unit="player",id="Rebound / Paladin / Retribution / Avenging Wrath (buff)"},
    {key="aura_205191",label="Eye for an Eye",kind="buff",uid="B0700205191",castId=205191,auraId=205191,stacks=false,evidenceLine=627,unit="player",talent=14,talentId=205191,id="Rebound / Paladin / Retribution / Eye for an Eye (buff)"},
    {key="aura_213757",label="Execution Sentence",kind="debuff",uid="D0700213757",castId=213757,auraId=213757,stacks=false,evidenceLine=648,unit="target",talent=2,talentId=213757,id="Rebound / Paladin / Retribution / Execution Sentence (debuff)"},
    {key="aura_642",label="Divine Shield",kind="buff",uid="B0700000642",castId=642,auraId=642,stacks=false,evidenceLine=620,unit="player",id="Rebound / Paladin / Retribution / Divine Shield (buff)"},
    {key="cd_642",label="Divine Shield CD",kind="cooldown",uid="C0700000642",castId=642,cooldownOnly=true,combat=true,id="Rebound / Paladin / Retribution / Divine Shield CD"},
    {key="cd_633",label="Lay on Hands CD",kind="cooldown",uid="C0700000633",castId=633,cooldownOnly=true,combat=true,id="Rebound / Paladin / Retribution / Lay on Hands CD"},
    {key="cd_35395",label="Crusader Strike CD",kind="cooldown",uid="C0700035395",castId=35395,cooldownOnly=true,combat=true,id="Rebound / Paladin / Retribution / Crusader Strike CD"},
    {key="cd_184575",label="Blade of Justice CD",kind="cooldown",uid="C0700184575",castId=184575,cooldownOnly=true,combat=true,id="Rebound / Paladin / Retribution / Blade of Justice CD"},
    {key="cd_20271",label="Judgment CD",kind="cooldown",uid="C0700020271",castId=20271,cooldownOnly=true,combat=true,id="Rebound / Paladin / Retribution / Judgment CD"},
    {key="cd_184662",label="Shield of Vengeance CD",kind="cooldown",uid="C0700184662",castId=184662,cooldownOnly=true,combat=true,id="Rebound / Paladin / Retribution / Shield of Vengeance CD"},
    {key="cd_1022",label="Blessing of Protection CD",kind="cooldown",uid="C0700001022",castId=1022,cooldownOnly=true,combat=true,id="Rebound / Paladin / Retribution / Blessing of Protection CD"},
    {key="cd_96231",label="Rebuke CD",kind="cooldown",uid="C0700096231",castId=96231,cooldownOnly=true,combat=true,id="Rebound / Paladin / Retribution / Rebuke CD"},
    {key="cd_31884",label="Avenging Wrath CD",kind="cooldown",uid="C0700031884",castId=31884,cooldownOnly=true,combat=true,id="Rebound / Paladin / Retribution / Avenging Wrath CD"},
    {key="cd_205273",label="Wake of Ashes CD",kind="cooldown",uid="C0700205273",castId=205273,cooldownOnly=true,combat=true,id="Rebound / Paladin / Retribution / Wake of Ashes CD"},
    {key="cd_213757",label="Execution Sentence CD",kind="cooldown",uid="C0700213757",castId=213757,cooldownOnly=true,combat=true,talent=2,talentId=213757,id="Rebound / Paladin / Retribution / Execution Sentence CD"},
    {key="cd_205228",label="Consecration CD",kind="cooldown",uid="C0700205228",castId=205228,cooldownOnly=true,combat=true,talent=3,talentId=205228,id="Rebound / Paladin / Retribution / Consecration CD"},
    {key="cd_217020",label="Zeal CD",kind="cooldown",uid="C0700217020",castId=217020,cooldownOnly=true,combat=true,talent=5,talentId=217020,id="Rebound / Paladin / Retribution / Zeal CD"},
    {key="cd_198034",label="Divine Hammer CD",kind="cooldown",uid="C0700198034",castId=198034,cooldownOnly=true,combat=true,talent=12,talentId=198034,id="Rebound / Paladin / Retribution / Divine Hammer CD"},
    {key="cd_215661",label="Justicar's Vengeance CD",kind="cooldown",uid="C0700215661",castId=215661,cooldownOnly=true,combat=true,talent=13,talentId=215661,id="Rebound / Paladin / Retribution / Justicar's Vengeance CD"},
    {key="cd_205191",label="Eye for an Eye CD",kind="cooldown",uid="C0700205191",castId=205191,cooldownOnly=true,combat=true,talent=14,talentId=205191,id="Rebound / Paladin / Retribution / Eye for an Eye CD"},
    {key="cd_210191",label="Word of Glory CD",kind="cooldown",uid="C0700210191",castId=210191,cooldownOnly=true,combat=true,talent=15,talentId=210191,id="Rebound / Paladin / Retribution / Word of Glory CD"},
    {key="cd_231895",label="Crusade CD",kind="cooldown",uid="C0700231895",castId=231895,cooldownOnly=true,combat=true,talent=20,talentId=231895,id="Rebound / Paladin / Retribution / Crusade CD"},
    {key="cd_210220",label="Holy Wrath CD",kind="cooldown",uid="C0700210220",castId=210220,cooldownOnly=true,combat=true,talent=21,talentId=210220,id="Rebound / Paladin / Retribution / Holy Wrath CD"},
  }
}
ReboundAuraPackages[253] = {templateVersion=13,specId=253,specIndex=1,label="Hunter / Beast Mastery",group={id="Rebound / Hunter / Beast Mastery",uid="RB253Group1",key="HUNTER.253"},summary="HUNTER / BEAST MASTERY - COMBAT TRACKERS\n\nFocus, core attacks, cooldowns and active effects. Tracked combat icons stay visible when ready. Grey means cooling down with no charge available. Remaining charges and next recharge are shown separately. Dire Frenzy pet stacks are separate from spell charges.\n\nPending: Dire Beast guardian duration. Live confirmation of pet Frenzy stack timing.",class="HUNTER",
  trackers={
    {key="power_2",label="Focus",kind="resource",uid="P2530000002",castId=nil,powerType=2,x=0,y=38,id="Rebound / Hunter / Beast Mastery / Focus"},
    {key="aura_19574",label="Bestial Wrath",kind="buff",uid="B2530019574",castId=19574,auraId=19574,stacks=false,evidenceLine=734,unit="player",id="Rebound / Hunter / Beast Mastery / Bestial Wrath (buff)"},
    {key="aura_217200",label="Dire Frenzy",kind="buff",uid="B2530217200",castId=217200,auraId=217200,stacks=true,evidenceLine=nil,unit="pet",talent=5,talentId=217200,evidenceSource="SimC 735-02 build 25901, spell 217200 effect 2",maxStacks=3,id="Rebound / Hunter / Beast Mastery / Dire Frenzy (buff)"},
    {key="aura_118455",label="Beast Cleave",kind="buff",uid="B2530118455",castId=118455,auraId=118455,stacks=false,evidenceLine=738,unit="pet",id="Rebound / Hunter / Beast Mastery / Beast Cleave (buff)"},
    {key="aura_185791",label="Wild Call",kind="buff",uid="B2530185791",castId=185791,auraId=185791,stacks=false,evidenceLine=741,unit="player",id="Rebound / Hunter / Beast Mastery / Wild Call (buff)"},
    {key="aura_193530",label="Aspect of the Wild",kind="buff",uid="B2530193530",castId=193530,auraId=193530,stacks=false,evidenceLine=745,unit="player",id="Rebound / Hunter / Beast Mastery / Aspect of the Wild (buff)"},
    {key="aura_186265",label="Aspect of the Turtle",kind="buff",uid="B2530186265",castId=186265,auraId=186265,stacks=false,evidenceLine=743,unit="player",id="Rebound / Hunter / Beast Mastery / Aspect of the Turtle (buff)"},
    {key="aura_194386",label="Volley",kind="buff",uid="B2530194386",castId=194386,auraId=194386,stacks=false,evidenceLine=746,unit="player",talent=18,talentId=194386,id="Rebound / Hunter / Beast Mastery / Volley (buff)"},
    {key="aura_131894",label="A Murder of Crows",kind="debuff",uid="D2530131894",castId=131894,auraId=131894,stacks=false,evidenceLine=762,unit="target",talent=16,talentId=131894,id="Rebound / Hunter / Beast Mastery / A Murder of Crows (debuff)"},
    {key="cd_186265",label="Aspect of the Turtle CD",kind="cooldown",uid="C2530186265",castId=186265,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Beast Mastery / Aspect of the Turtle CD"},
    {key="cd_109304",label="Exhilaration CD",kind="cooldown",uid="C2530109304",castId=109304,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Beast Mastery / Exhilaration CD"},
    {key="cd_5384",label="Feign Death CD",kind="cooldown",uid="C2530005384",castId=5384,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Beast Mastery / Feign Death CD"},
    {key="cd_34026",label="Kill Command CD",kind="cooldown",uid="C2530034026",castId=34026,cooldownOnly=false,combat=true,combatAnchor=true,showCharges=false,id="Rebound / Hunter / Beast Mastery / Kill Command CD"},
    {key="cd_120679",label="Dire Beast CD",kind="cooldown",uid="C2530120679",castId=120679,cooldownOnly=false,combat=true,combatAnchor=true,showCharges=true,id="Rebound / Hunter / Beast Mastery / Dire Beast CD"},
    {key="cd_147362",label="Counter Shot CD",kind="cooldown",uid="C2530147362",castId=147362,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Beast Mastery / Counter Shot CD"},
    {key="cd_19574",label="Bestial Wrath CD",kind="cooldown",uid="C2530019574",castId=19574,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Beast Mastery / Bestial Wrath CD"},
    {key="cd_193530",label="Aspect of the Wild CD",kind="cooldown",uid="C2530193530",castId=193530,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Beast Mastery / Aspect of the Wild CD"},
    {key="cd_207068",label="Titan's Thunder CD",kind="cooldown",uid="C2530207068",castId=207068,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Beast Mastery / Titan's Thunder CD"},
    {key="cd_217200",label="Dire Frenzy CD",kind="cooldown",uid="C2530217200",castId=217200,cooldownOnly=false,combat=true,talent=5,talentId=217200,combatAnchor=true,showCharges=true,id="Rebound / Hunter / Beast Mastery / Dire Frenzy CD"},
    {key="cd_53209",label="Chimaera Shot CD",kind="cooldown",uid="C2530053209",castId=53209,cooldownOnly=false,combat=true,talent=6,talentId=53209,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Beast Mastery / Chimaera Shot CD"},
    {key="cd_131894",label="A Murder of Crows CD",kind="cooldown",uid="C2530131894",castId=131894,cooldownOnly=false,combat=true,talent=16,talentId=131894,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Beast Mastery / A Murder of Crows CD"},
    {key="cd_120360",label="Barrage CD",kind="cooldown",uid="C2530120360",castId=120360,cooldownOnly=false,combat=true,talent=17,talentId=120360,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Beast Mastery / Barrage CD"},
    {key="cd_201430",label="Stampede CD",kind="cooldown",uid="C2530201430",castId=201430,cooldownOnly=false,combat=true,talent=19,talentId=201430,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Beast Mastery / Stampede CD"},
  }
}
ReboundAuraPackages[254] = {templateVersion=13,specId=254,specIndex=2,label="Hunter / Marksmanship",group={id="Rebound / Hunter / Marksmanship",uid="RB254Group1",key="HUNTER.254"},summary="HUNTER / MARKSMANSHIP - COMBAT TRACKERS\n\nFocus, core attacks, cooldowns and active effects. Tracked combat icons stay visible when ready. Grey means cooling down with no charge available. Remaining charges and next recharge are shown separately.\n\nPending: Vulnerable remaining-cast budget and multi-target Marked Shot eligibility.",class="HUNTER",
  trackers={
    {key="power_2",label="Focus",kind="resource",uid="P2540000002",castId=nil,powerType=2,x=0,y=38,id="Rebound / Hunter / Marksmanship / Focus"},
    {key="aura_223138",label="Marking Targets",kind="buff",uid="B2540223138",castId=223138,auraId=223138,stacks=false,evidenceLine=864,unit="player",id="Rebound / Hunter / Marksmanship / Marking Targets (buff)"},
    {key="aura_187131",label="Vulnerable",kind="debuff",uid="D2540187131",castId=187131,auraId=187131,stacks=false,evidenceLine=881,unit="target",id="Rebound / Hunter / Marksmanship / Vulnerable (debuff)"},
    {key="aura_185365",label="Hunter's Mark",kind="debuff",uid="D2540185365",castId=185365,auraId=185365,stacks=false,evidenceLine=880,unit="target",id="Rebound / Hunter / Marksmanship / Hunter's Mark (debuff)"},
    {key="aura_194594",label="Lock and Load",kind="buff",uid="B2540194594",castId=194594,auraId=194594,stacks=true,evidenceLine=858,unit="player",talent=4,talentId=194595,id="Rebound / Hunter / Marksmanship / Lock and Load (buff)"},
    {key="aura_193534",label="Steady Focus",kind="buff",uid="B2540193534",castId=193534,auraId=193534,stacks=false,evidenceLine=856,unit="player",talent=2,talentId=193533,id="Rebound / Hunter / Marksmanship / Steady Focus (buff)"},
    {key="aura_199803",label="True Aim",kind="debuff",uid="D2540199803",castId=199803,auraId=199803,stacks=true,evidenceLine=883,unit="target",talent=6,talentId=199527,id="Rebound / Hunter / Marksmanship / True Aim (debuff)"},
    {key="aura_193526",label="Trueshot",kind="buff",uid="B2540193526",castId=193526,auraId=193526,stacks=false,evidenceLine=855,unit="player",id="Rebound / Hunter / Marksmanship / Trueshot (buff)"},
    {key="aura_204090",label="Bullseye",kind="buff",uid="B2540204090",castId=204090,auraId=204090,stacks=true,evidenceLine=862,unit="player",id="Rebound / Hunter / Marksmanship / Bullseye (buff)"},
    {key="aura_194599",label="Black Arrow",kind="debuff",uid="D2540194599",castId=194599,auraId=194599,stacks=false,evidenceLine=882,unit="target",talent=5,talentId=194599,id="Rebound / Hunter / Marksmanship / Black Arrow (debuff)"},
    {key="aura_186265",label="Aspect of the Turtle",kind="buff",uid="B2540186265",castId=186265,auraId=186265,stacks=false,evidenceLine=852,unit="player",id="Rebound / Hunter / Marksmanship / Aspect of the Turtle (buff)"},
    {key="aura_82921",label="Bombardment",kind="buff",uid="B2540082921",castId=82921,auraId=82921,stacks=true,evidenceLine=848,unit="player",id="Rebound / Hunter / Marksmanship / Bombardment (buff)"},
    {key="cd_186265",label="Aspect of the Turtle CD",kind="cooldown",uid="C2540186265",castId=186265,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Marksmanship / Aspect of the Turtle CD"},
    {key="cd_109304",label="Exhilaration CD",kind="cooldown",uid="C2540109304",castId=109304,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Marksmanship / Exhilaration CD"},
    {key="cd_5384",label="Feign Death CD",kind="cooldown",uid="C2540005384",castId=5384,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Marksmanship / Feign Death CD"},
    {key="cd_147362",label="Counter Shot CD",kind="cooldown",uid="C2540147362",castId=147362,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Marksmanship / Counter Shot CD"},
    {key="cd_193526",label="Trueshot CD",kind="cooldown",uid="C2540193526",castId=193526,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Marksmanship / Trueshot CD"},
    {key="cd_204147",label="Windburst CD",kind="cooldown",uid="C2540204147",castId=204147,cooldownOnly=false,combat=true,combatAnchor=true,showCharges=false,id="Rebound / Hunter / Marksmanship / Windburst CD"},
    {key="cd_194599",label="Black Arrow CD",kind="cooldown",uid="C2540194599",castId=194599,cooldownOnly=false,combat=true,talent=5,talentId=194599,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Marksmanship / Black Arrow CD"},
    {key="cd_212431",label="Explosive Shot CD",kind="cooldown",uid="C2540212431",castId=212431,cooldownOnly=false,combat=true,talent=10,talentId=212431,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Marksmanship / Explosive Shot CD"},
    {key="cd_206817",label="Sentinel CD",kind="cooldown",uid="C2540206817",castId=206817,cooldownOnly=false,combat=true,talent=11,talentId=206817,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Marksmanship / Sentinel CD"},
    {key="cd_131894",label="A Murder of Crows CD",kind="cooldown",uid="C2540131894",castId=131894,cooldownOnly=false,combat=true,talent=16,talentId=131894,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Marksmanship / A Murder of Crows CD"},
    {key="cd_120360",label="Barrage CD",kind="cooldown",uid="C2540120360",castId=120360,cooldownOnly=false,combat=true,talent=17,talentId=120360,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Marksmanship / Barrage CD"},
    {key="cd_214579",label="Sidewinders CD",kind="cooldown",uid="C2540214579",castId=214579,cooldownOnly=false,combat=true,talent=19,talentId=214579,combatAnchor=true,showCharges=true,id="Rebound / Hunter / Marksmanship / Sidewinders CD"},
    {key="cd_198670",label="Piercing Shot CD",kind="cooldown",uid="C2540198670",castId=198670,cooldownOnly=false,combat=true,talent=20,talentId=198670,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Marksmanship / Piercing Shot CD"},
  }
}
ReboundAuraPackages[255] = {templateVersion=13,specId=255,specIndex=3,label="Hunter / Survival",group={id="Rebound / Hunter / Survival",uid="RB255Group1",key="HUNTER.255"},summary="HUNTER / SURVIVAL - COMBAT TRACKERS\n\nFocus, core attacks, cooldowns and active effects. Tracked combat icons stay visible when ready. Grey means cooling down with no charge available. Remaining charges and next recharge are shown separately.\n\nPending: Mongoose charge/Fury decision window and pet-specific interactions.",class="HUNTER",
  trackers={
    {key="power_2",label="Focus",kind="resource",uid="P2550000002",castId=nil,powerType=2,x=0,y=38,id="Rebound / Hunter / Survival / Focus"},
    {key="aura_190931",label="Mongoose Fury",kind="buff",uid="B2550190931",castId=190931,auraId=190931,stacks=true,evidenceLine=974,unit="player",id="Rebound / Hunter / Survival / Mongoose Fury (buff)"},
    {key="aura_201081",label="Mok'Nathal Tactics",kind="buff",uid="B2550201081",castId=201081,auraId=201081,stacks=true,evidenceLine=979,unit="player",talent=3,talentId=201082,id="Rebound / Hunter / Survival / Mok'Nathal Tactics (buff)"},
    {key="aura_185855",label="Lacerate",kind="debuff",uid="D2550185855",castId=185855,auraId=185855,stacks=false,evidenceLine=993,unit="target",id="Rebound / Hunter / Survival / Lacerate (debuff)"},
    {key="aura_118253",label="Serpent Sting",kind="debuff",uid="D2550118253",castId=118253,auraId=118253,stacks=false,evidenceLine=990,unit="target",talent=18,talentId=87935,missing=true,combat=true,id="Rebound / Hunter / Survival / Serpent Sting (debuff)"},
    {key="aura_194279",label="Caltrops",kind="debuff",uid="D2550194279",castId=194279,auraId=194279,stacks=false,evidenceLine=998,unit="target",talent=10,talentId=194277,id="Rebound / Hunter / Survival / Caltrops (debuff)"},
    {key="aura_194858",label="Dragonsfire Grenade",kind="debuff",uid="D2550194858",castId=194858,auraId=194858,stacks=false,evidenceLine=999,unit="target",talent=17,talentId=194855,id="Rebound / Hunter / Survival / Dragonsfire Grenade (debuff)"},
    {key="aura_186289",label="Aspect of the Eagle",kind="buff",uid="B2550186289",castId=186289,auraId=186289,stacks=false,evidenceLine=973,unit="player",id="Rebound / Hunter / Survival / Aspect of the Eagle (buff)"},
    {key="aura_186265",label="Aspect of the Turtle",kind="buff",uid="B2550186265",castId=186265,auraId=186265,stacks=false,evidenceLine=972,unit="player",id="Rebound / Hunter / Survival / Aspect of the Turtle (buff)"},
    {key="aura_194407",label="Spitting Cobra",kind="buff",uid="B2550194407",castId=194407,auraId=194407,stacks=false,evidenceLine=976,unit="player",talent=19,talentId=194407,id="Rebound / Hunter / Survival / Spitting Cobra (buff)"},
    {key="cd_186265",label="Aspect of the Turtle CD",kind="cooldown",uid="C2550186265",castId=186265,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Survival / Aspect of the Turtle CD"},
    {key="cd_109304",label="Exhilaration CD",kind="cooldown",uid="C2550109304",castId=109304,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Survival / Exhilaration CD"},
    {key="cd_5384",label="Feign Death CD",kind="cooldown",uid="C2550005384",castId=5384,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Survival / Feign Death CD"},
    {key="cd_190928",label="Mongoose Bite CD",kind="cooldown",uid="C2550190928",castId=190928,cooldownOnly=false,combat=true,combatAnchor=true,showCharges=true,id="Rebound / Hunter / Survival / Mongoose Bite CD"},
    {key="cd_202800",label="Flanking Strike CD",kind="cooldown",uid="C2550202800",castId=202800,cooldownOnly=false,combat=true,combatAnchor=true,showCharges=false,id="Rebound / Hunter / Survival / Flanking Strike CD"},
    {key="cd_185855",label="Lacerate CD",kind="cooldown",uid="C2550185855",castId=185855,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Survival / Lacerate CD"},
    {key="cd_191433",label="Explosive Trap CD",kind="cooldown",uid="C2550191433",castId=191433,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Survival / Explosive Trap CD"},
    {key="cd_187707",label="Muzzle CD",kind="cooldown",uid="C2550187707",castId=187707,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Survival / Muzzle CD"},
    {key="cd_186289",label="Aspect of the Eagle CD",kind="cooldown",uid="C2550186289",castId=186289,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Survival / Aspect of the Eagle CD"},
    {key="cd_203415",label="Fury of the Eagle CD",kind="cooldown",uid="C2550203415",castId=203415,cooldownOnly=false,combat=true,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Survival / Fury of the Eagle CD"},
    {key="cd_200163",label="Throwing Axes CD",kind="cooldown",uid="C2550200163",castId=200163,cooldownOnly=false,combat=true,talent=2,talentId=200163,combatAnchor=true,showCharges=true,id="Rebound / Hunter / Survival / Throwing Axes CD"},
    {key="cd_206505",label="A Murder of Crows CD",kind="cooldown",uid="C2550206505",castId=206505,cooldownOnly=false,combat=true,talent=4,talentId=206505,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Survival / A Murder of Crows CD"},
    {key="cd_201078",label="Snake Hunter CD",kind="cooldown",uid="C2550201078",castId=201078,cooldownOnly=false,combat=true,talent=6,talentId=201078,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Survival / Snake Hunter CD"},
    {key="cd_194277",label="Caltrops CD",kind="cooldown",uid="C2550194277",castId=194277,cooldownOnly=false,combat=true,talent=10,talentId=194277,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Survival / Caltrops CD"},
    {key="cd_162488",label="Steel Trap CD",kind="cooldown",uid="C2550162488",castId=162488,cooldownOnly=false,combat=true,talent=12,talentId=162488,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Survival / Steel Trap CD"},
    {key="cd_212436",label="Butchery CD",kind="cooldown",uid="C2550212436",castId=212436,cooldownOnly=false,combat=true,talent=16,talentId=212436,combatAnchor=true,showCharges=true,id="Rebound / Hunter / Survival / Butchery CD"},
    {key="cd_194855",label="Dragonsfire Grenade CD",kind="cooldown",uid="C2550194855",castId=194855,cooldownOnly=false,combat=true,talent=17,talentId=194855,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Survival / Dragonsfire Grenade CD"},
    {key="cd_194407",label="Spitting Cobra CD",kind="cooldown",uid="C2550194407",castId=194407,cooldownOnly=false,combat=true,talent=19,talentId=194407,combatAnchor=false,showCharges=false,id="Rebound / Hunter / Survival / Spitting Cobra CD"},
  }
}
ReboundAuraPackages[259] = {templateVersion=13,specId=259,specIndex=1,label="Rogue / Assassination",group={id="Rebound / Rogue / Assassination",uid="RB259Group1",key="ROGUE.259"},summary="ROGUE / ASSASSINATION - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Bleed snapshot comparison, pandemic refresh decision and multi-target planning.\n\nGear/set interactions and live-client acceptance remain pending.",class="ROGUE",
  trackers={
    {key="power_3",label="Energy",kind="resource",uid="P2590000003",castId=nil,powerType=3,x=0,y=38,id="Rebound / Rogue / Assassination / Energy"},
    {key="power_4",label="Combo Points",kind="resource",uid="P2590000004",castId=nil,powerType=4,x=0,y=6,id="Rebound / Rogue / Assassination / Combo Points"},
    {key="aura_703",label="Garrote",kind="debuff",uid="D2590000703",castId=703,auraId=703,stacks=false,evidenceLine=1122,unit="target",missing=true,combat=true,id="Rebound / Rogue / Assassination / Garrote (debuff)"},
    {key="aura_1943",label="Rupture",kind="debuff",uid="D2590001943",castId=1943,auraId=1943,stacks=false,evidenceLine=1124,unit="target",missing=true,combat=true,id="Rebound / Rogue / Assassination / Rupture (debuff)"},
    {key="aura_32645",label="Envenom",kind="buff",uid="B2590032645",castId=32645,auraId=32645,stacks=false,evidenceLine=1100,unit="player",id="Rebound / Rogue / Assassination / Envenom (buff)"},
    {key="aura_79140",label="Vendetta",kind="debuff",uid="D2590079140",castId=79140,auraId=79140,stacks=false,evidenceLine=1132,unit="target",id="Rebound / Rogue / Assassination / Vendetta (debuff)"},
    {key="aura_192759",label="Kingsbane",kind="debuff",uid="D2590192759",castId=192759,auraId=192759,stacks=false,evidenceLine=1136,unit="target",id="Rebound / Rogue / Assassination / Kingsbane (debuff)"},
    {key="aura_192925",label="Blood of the Assassinated",kind="debuff",uid="D2590192925",castId=192925,auraId=192925,stacks=false,evidenceLine=1137,unit="target",id="Rebound / Rogue / Assassination / Blood of the Assassinated (debuff)"},
    {key="aura_193641",label="Elaborate Planning",kind="buff",uid="B2590193641",castId=193641,auraId=193641,stacks=false,evidenceLine=1113,unit="player",talent=2,talentId=193640,id="Rebound / Rogue / Assassination / Elaborate Planning (buff)"},
    {key="aura_193538",label="Alacrity",kind="buff",uid="B2590193538",castId=193538,auraId=193538,stacks=true,evidenceLine=1112,unit="player",talent=17,talentId=193539,id="Rebound / Rogue / Assassination / Alacrity (buff)"},
    {key="aura_245389",label="Toxic Blade",kind="debuff",uid="D2590245389",castId=245389,auraId=245389,stacks=false,evidenceLine=1138,unit="target",talent=16,talentId=245388,id="Rebound / Rogue / Assassination / Toxic Blade (debuff)"},
    {key="aura_2818",label="Deadly Poison",kind="debuff",uid="D2590002818",castId=2818,auraId=2818,stacks=false,evidenceLine=1126,unit="target",missing=true,combat=true,id="Rebound / Rogue / Assassination / Deadly Poison (debuff)"},
    {key="aura_31224",label="Cloak of Shadows",kind="buff",uid="B2590031224",castId=31224,auraId=31224,stacks=false,evidenceLine=1099,unit="player",id="Rebound / Rogue / Assassination / Cloak of Shadows (buff)"},
    {key="aura_5277",label="Evasion",kind="buff",uid="B2590005277",castId=5277,auraId=5277,stacks=false,evidenceLine=1096,unit="player",id="Rebound / Rogue / Assassination / Evasion (buff)"},
    {key="aura_16511",label="Hemorrhage",kind="debuff",uid="D2590016511",castId=16511,auraId=16511,stacks=false,evidenceLine=1130,unit="target",talent=3,talentId=16511,id="Rebound / Rogue / Assassination / Hemorrhage (debuff)"},
    {key="aura_154953",label="Internal Bleeding",kind="debuff",uid="D2590154953",castId=154953,auraId=154953,stacks=false,evidenceLine=1134,unit="target",talent=15,talentId=154904,id="Rebound / Rogue / Assassination / Internal Bleeding (debuff)"},
    {key="cd_1766",label="Kick CD",kind="cooldown",uid="C2590001766",castId=1766,cooldownOnly=true,combat=true,id="Rebound / Rogue / Assassination / Kick CD"},
    {key="cd_185311",label="Crimson Vial CD",kind="cooldown",uid="C2590185311",castId=185311,cooldownOnly=true,combat=true,id="Rebound / Rogue / Assassination / Crimson Vial CD"},
    {key="cd_1966",label="Feint CD",kind="cooldown",uid="C2590001966",castId=1966,cooldownOnly=true,combat=true,id="Rebound / Rogue / Assassination / Feint CD"},
    {key="cd_31224",label="Cloak of Shadows CD",kind="cooldown",uid="C2590031224",castId=31224,cooldownOnly=true,combat=true,id="Rebound / Rogue / Assassination / Cloak of Shadows CD"},
    {key="cd_1856",label="Vanish CD",kind="cooldown",uid="C2590001856",castId=1856,cooldownOnly=true,combat=true,id="Rebound / Rogue / Assassination / Vanish CD"},
    {key="cd_1329",label="Mutilate CD",kind="cooldown",uid="C2590001329",castId=1329,cooldownOnly=true,combat=true,id="Rebound / Rogue / Assassination / Mutilate CD"},
    {key="cd_703",label="Garrote CD",kind="cooldown",uid="C2590000703",castId=703,cooldownOnly=true,combat=true,id="Rebound / Rogue / Assassination / Garrote CD"},
    {key="cd_1943",label="Rupture CD",kind="cooldown",uid="C2590001943",castId=1943,cooldownOnly=true,combat=true,id="Rebound / Rogue / Assassination / Rupture CD"},
    {key="cd_32645",label="Envenom CD",kind="cooldown",uid="C2590032645",castId=32645,cooldownOnly=true,combat=true,id="Rebound / Rogue / Assassination / Envenom CD"},
    {key="cd_51723",label="Fan of Knives CD",kind="cooldown",uid="C2590051723",castId=51723,cooldownOnly=true,combat=true,id="Rebound / Rogue / Assassination / Fan of Knives CD"},
    {key="cd_5277",label="Evasion CD",kind="cooldown",uid="C2590005277",castId=5277,cooldownOnly=true,combat=true,id="Rebound / Rogue / Assassination / Evasion CD"},
    {key="cd_79140",label="Vendetta CD",kind="cooldown",uid="C2590079140",castId=79140,cooldownOnly=true,combat=true,id="Rebound / Rogue / Assassination / Vendetta CD"},
    {key="cd_192759",label="Kingsbane CD",kind="cooldown",uid="C2590192759",castId=192759,cooldownOnly=true,combat=true,id="Rebound / Rogue / Assassination / Kingsbane CD"},
    {key="cd_16511",label="Hemorrhage CD",kind="cooldown",uid="C2590016511",castId=16511,cooldownOnly=true,combat=true,talent=3,talentId=16511,id="Rebound / Rogue / Assassination / Hemorrhage CD"},
    {key="cd_245388",label="Toxic Blade CD",kind="cooldown",uid="C2590245388",castId=245388,cooldownOnly=true,combat=true,talent=16,talentId=245388,id="Rebound / Rogue / Assassination / Toxic Blade CD"},
    {key="cd_200806",label="Exsanguinate CD",kind="cooldown",uid="C2590200806",castId=200806,cooldownOnly=true,combat=true,talent=18,talentId=200806,id="Rebound / Rogue / Assassination / Exsanguinate CD"},
    {key="cd_137619",label="Marked for Death CD",kind="cooldown",uid="C2590137619",castId=137619,cooldownOnly=true,combat=true,talent=20,talentId=137619,id="Rebound / Rogue / Assassination / Marked for Death CD"},
    {key="cd_152150",label="Death from Above CD",kind="cooldown",uid="C2590152150",castId=152150,cooldownOnly=true,combat=true,talent=21,talentId=152150,id="Rebound / Rogue / Assassination / Death from Above CD"},
  }
}
ReboundAuraPackages[260] = {templateVersion=13,specId=260,specIndex=2,label="Rogue / Outlaw",group={id="Rebound / Rogue / Outlaw",uid="RB260Group1",key="ROGUE.260"},summary="ROGUE / OUTLAW - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Roll the Bones buffs are separate; combined reroll recommendation is not implemented.\n\nGear/set interactions and live-client acceptance remain pending.",class="ROGUE",
  trackers={
    {key="power_3",label="Energy",kind="resource",uid="P2600000003",castId=nil,powerType=3,x=0,y=38,id="Rebound / Rogue / Outlaw / Energy"},
    {key="power_4",label="Combo Points",kind="resource",uid="P2600000004",castId=nil,powerType=4,x=0,y=6,id="Rebound / Rogue / Outlaw / Combo Points"},
    {key="aura_193356",label="Broadsides",kind="buff",uid="B2600193356",castId=193356,auraId=193356,stacks=false,evidenceLine=1242,unit="player",id="Rebound / Rogue / Outlaw / Broadsides (buff)"},
    {key="aura_193357",label="Shark Infested Waters",kind="buff",uid="B2600193357",castId=193357,auraId=193357,stacks=false,evidenceLine=1243,unit="player",id="Rebound / Rogue / Outlaw / Shark Infested Waters (buff)"},
    {key="aura_193358",label="Grand Melee",kind="buff",uid="B2600193358",castId=193358,auraId=193358,stacks=false,evidenceLine=1244,unit="player",id="Rebound / Rogue / Outlaw / Grand Melee (buff)"},
    {key="aura_193359",label="True Bearing",kind="buff",uid="B2600193359",castId=193359,auraId=193359,stacks=false,evidenceLine=1245,unit="player",id="Rebound / Rogue / Outlaw / True Bearing (buff)"},
    {key="aura_199600",label="Buried Treasure",kind="buff",uid="B2600199600",castId=199600,auraId=199600,stacks=false,evidenceLine=1248,unit="player",id="Rebound / Rogue / Outlaw / Buried Treasure (buff)"},
    {key="aura_199603",label="Jolly Roger",kind="buff",uid="B2600199603",castId=199603,auraId=199603,stacks=false,evidenceLine=1249,unit="player",id="Rebound / Rogue / Outlaw / Jolly Roger (buff)"},
    {key="aura_195627",label="Opportunity",kind="buff",uid="B2600195627",castId=195627,auraId=195627,stacks=false,evidenceLine=1247,unit="player",id="Rebound / Rogue / Outlaw / Opportunity (buff)"},
    {key="aura_13877",label="Blade Flurry",kind="buff",uid="B2600013877",castId=13877,auraId=13877,stacks=false,evidenceLine=1235,unit="player",id="Rebound / Rogue / Outlaw / Blade Flurry (buff)"},
    {key="aura_13750",label="Adrenaline Rush",kind="buff",uid="B2600013750",castId=13750,auraId=13750,stacks=false,evidenceLine=1234,unit="player",id="Rebound / Rogue / Outlaw / Adrenaline Rush (buff)"},
    {key="aura_5171",label="Slice and Dice",kind="buff",uid="B2600005171",castId=5171,auraId=5171,stacks=false,evidenceLine=1232,unit="player",talent=19,talentId=5171,id="Rebound / Rogue / Outlaw / Slice and Dice (buff)"},
    {key="aura_193538",label="Alacrity",kind="buff",uid="B2600193538",castId=193538,auraId=193538,stacks=true,evidenceLine=1246,unit="player",talent=17,talentId=193539,id="Rebound / Rogue / Outlaw / Alacrity (buff)"},
    {key="aura_199754",label="Riposte",kind="buff",uid="B2600199754",castId=199754,auraId=199754,stacks=false,evidenceLine=1250,unit="player",id="Rebound / Rogue / Outlaw / Riposte (buff)"},
    {key="aura_196937",label="Ghostly Strike",kind="debuff",uid="D2600196937",castId=196937,auraId=196937,stacks=false,evidenceLine=1268,unit="target",talent=1,talentId=196937,id="Rebound / Rogue / Outlaw / Ghostly Strike (debuff)"},
    {key="cd_1766",label="Kick CD",kind="cooldown",uid="C2600001766",castId=1766,cooldownOnly=true,combat=true,id="Rebound / Rogue / Outlaw / Kick CD"},
    {key="cd_185311",label="Crimson Vial CD",kind="cooldown",uid="C2600185311",castId=185311,cooldownOnly=true,combat=true,id="Rebound / Rogue / Outlaw / Crimson Vial CD"},
    {key="cd_1966",label="Feint CD",kind="cooldown",uid="C2600001966",castId=1966,cooldownOnly=true,combat=true,id="Rebound / Rogue / Outlaw / Feint CD"},
    {key="cd_31224",label="Cloak of Shadows CD",kind="cooldown",uid="C2600031224",castId=31224,cooldownOnly=true,combat=true,id="Rebound / Rogue / Outlaw / Cloak of Shadows CD"},
    {key="cd_1856",label="Vanish CD",kind="cooldown",uid="C2600001856",castId=1856,cooldownOnly=true,combat=true,id="Rebound / Rogue / Outlaw / Vanish CD"},
    {key="cd_193315",label="Saber Slash CD",kind="cooldown",uid="C2600193315",castId=193315,cooldownOnly=true,combat=true,id="Rebound / Rogue / Outlaw / Saber Slash CD"},
    {key="cd_185763",label="Pistol Shot CD",kind="cooldown",uid="C2600185763",castId=185763,cooldownOnly=true,combat=true,id="Rebound / Rogue / Outlaw / Pistol Shot CD"},
    {key="cd_2098",label="Run Through CD",kind="cooldown",uid="C2600002098",castId=2098,cooldownOnly=true,combat=true,id="Rebound / Rogue / Outlaw / Run Through CD"},
    {key="cd_193316",label="Roll the Bones CD",kind="cooldown",uid="C2600193316",castId=193316,cooldownOnly=true,combat=true,id="Rebound / Rogue / Outlaw / Roll the Bones CD"},
    {key="cd_199804",label="Between the Eyes CD",kind="cooldown",uid="C2600199804",castId=199804,cooldownOnly=true,combat=true,id="Rebound / Rogue / Outlaw / Between the Eyes CD"},
    {key="cd_13877",label="Blade Flurry CD",kind="cooldown",uid="C2600013877",castId=13877,cooldownOnly=true,combat=true,id="Rebound / Rogue / Outlaw / Blade Flurry CD"},
    {key="cd_8676",label="Ambush CD",kind="cooldown",uid="C2600008676",castId=8676,cooldownOnly=true,combat=true,id="Rebound / Rogue / Outlaw / Ambush CD"},
    {key="cd_199754",label="Riposte CD",kind="cooldown",uid="C2600199754",castId=199754,cooldownOnly=true,combat=true,id="Rebound / Rogue / Outlaw / Riposte CD"},
    {key="cd_13750",label="Adrenaline Rush CD",kind="cooldown",uid="C2600013750",castId=13750,cooldownOnly=true,combat=true,id="Rebound / Rogue / Outlaw / Adrenaline Rush CD"},
    {key="cd_202665",label="Curse of the Dreadblades CD",kind="cooldown",uid="C2600202665",castId=202665,cooldownOnly=true,combat=true,id="Rebound / Rogue / Outlaw / Curse of the Dreadblades CD"},
    {key="cd_196937",label="Ghostly Strike CD",kind="cooldown",uid="C2600196937",castId=196937,cooldownOnly=true,combat=true,talent=1,talentId=196937,id="Rebound / Rogue / Outlaw / Ghostly Strike CD"},
    {key="cd_185767",label="Cannonball Barrage CD",kind="cooldown",uid="C2600185767",castId=185767,cooldownOnly=true,combat=true,talent=16,talentId=185767,id="Rebound / Rogue / Outlaw / Cannonball Barrage CD"},
    {key="cd_51690",label="Killing Spree CD",kind="cooldown",uid="C2600051690",castId=51690,cooldownOnly=true,combat=true,talent=18,talentId=51690,id="Rebound / Rogue / Outlaw / Killing Spree CD"},
    {key="cd_5171",label="Slice and Dice CD",kind="cooldown",uid="C2600005171",castId=5171,cooldownOnly=true,combat=true,talent=19,talentId=5171,id="Rebound / Rogue / Outlaw / Slice and Dice CD"},
    {key="cd_137619",label="Marked for Death CD",kind="cooldown",uid="C2600137619",castId=137619,cooldownOnly=true,combat=true,talent=20,talentId=137619,id="Rebound / Rogue / Outlaw / Marked for Death CD"},
    {key="cd_152150",label="Death from Above CD",kind="cooldown",uid="C2600152150",castId=152150,cooldownOnly=true,combat=true,talent=21,talentId=152150,id="Rebound / Rogue / Outlaw / Death from Above CD"},
  }
}
ReboundAuraPackages[261] = {templateVersion=13,specId=261,specIndex=3,label="Rogue / Subtlety",group={id="Rebound / Rogue / Subtlety",uid="RB261Group1",key="ROGUE.261"},summary="ROGUE / SUBTLETY - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Shadow Dance charge pooling and stealth replacement/rotation decisions.\n\nGear/set interactions and live-client acceptance remain pending.",class="ROGUE",
  trackers={
    {key="power_3",label="Energy",kind="resource",uid="P2610000003",castId=nil,powerType=3,x=0,y=38,id="Rebound / Rogue / Subtlety / Energy"},
    {key="power_4",label="Combo Points",kind="resource",uid="P2610000004",castId=nil,powerType=4,x=0,y=6,id="Rebound / Rogue / Subtlety / Combo Points"},
    {key="aura_185422",label="Shadow Dance",kind="buff",uid="B2610185422",castId=185422,auraId=185422,stacks=false,evidenceLine=1369,unit="player",id="Rebound / Rogue / Subtlety / Shadow Dance (buff)"},
    {key="aura_212283",label="Symbols of Death",kind="buff",uid="B2610212283",castId=212283,auraId=212283,stacks=false,evidenceLine=1372,unit="player",id="Rebound / Rogue / Subtlety / Symbols of Death (buff)"},
    {key="aura_121471",label="Shadow Blades",kind="buff",uid="B2610121471",castId=121471,auraId=121471,stacks=false,evidenceLine=1366,unit="player",id="Rebound / Rogue / Subtlety / Shadow Blades (buff)"},
    {key="aura_195452",label="Nightblade",kind="debuff",uid="D2610195452",castId=195452,auraId=195452,stacks=false,evidenceLine=1387,unit="target",id="Rebound / Rogue / Subtlety / Nightblade (debuff)"},
    {key="aura_193538",label="Alacrity",kind="buff",uid="B2610193538",castId=193538,auraId=193538,stacks=true,evidenceLine=1370,unit="player",talent=17,talentId=193539,id="Rebound / Rogue / Subtlety / Alacrity (buff)"},
    {key="aura_115192",label="Subterfuge",kind="buff",uid="B2610115192",castId=115192,auraId=115192,stacks=false,evidenceLine=1364,unit="player",talent=5,talentId=108208,id="Rebound / Rogue / Subtlety / Subterfuge (buff)"},
    {key="aura_31665",label="Master of Subtlety",kind="buff",uid="B2610031665",castId=31665,auraId=31665,stacks=false,evidenceLine=1359,unit="player",talent=1,talentId=31223,id="Rebound / Rogue / Subtlety / Master of Subtlety (buff)"},
    {key="aura_31224",label="Cloak of Shadows",kind="buff",uid="B2610031224",castId=31224,auraId=31224,stacks=false,evidenceLine=1358,unit="player",id="Rebound / Rogue / Subtlety / Cloak of Shadows (buff)"},
    {key="aura_5277",label="Evasion",kind="buff",uid="B2610005277",castId=5277,auraId=5277,stacks=false,evidenceLine=1356,unit="player",id="Rebound / Rogue / Subtlety / Evasion (buff)"},
    {key="cd_1766",label="Kick CD",kind="cooldown",uid="C2610001766",castId=1766,cooldownOnly=true,combat=true,id="Rebound / Rogue / Subtlety / Kick CD"},
    {key="cd_185311",label="Crimson Vial CD",kind="cooldown",uid="C2610185311",castId=185311,cooldownOnly=true,combat=true,id="Rebound / Rogue / Subtlety / Crimson Vial CD"},
    {key="cd_1966",label="Feint CD",kind="cooldown",uid="C2610001966",castId=1966,cooldownOnly=true,combat=true,id="Rebound / Rogue / Subtlety / Feint CD"},
    {key="cd_31224",label="Cloak of Shadows CD",kind="cooldown",uid="C2610031224",castId=31224,cooldownOnly=true,combat=true,id="Rebound / Rogue / Subtlety / Cloak of Shadows CD"},
    {key="cd_1856",label="Vanish CD",kind="cooldown",uid="C2610001856",castId=1856,cooldownOnly=true,combat=true,id="Rebound / Rogue / Subtlety / Vanish CD"},
    {key="cd_185438",label="Shadowstrike CD",kind="cooldown",uid="C2610185438",castId=185438,cooldownOnly=true,combat=true,id="Rebound / Rogue / Subtlety / Shadowstrike CD"},
    {key="cd_195452",label="Nightblade CD",kind="cooldown",uid="C2610195452",castId=195452,cooldownOnly=true,combat=true,id="Rebound / Rogue / Subtlety / Nightblade CD"},
    {key="cd_197835",label="Shuriken Storm CD",kind="cooldown",uid="C2610197835",castId=197835,cooldownOnly=true,combat=true,id="Rebound / Rogue / Subtlety / Shuriken Storm CD"},
    {key="cd_212283",label="Symbols of Death CD",kind="cooldown",uid="C2610212283",castId=212283,cooldownOnly=true,combat=true,id="Rebound / Rogue / Subtlety / Symbols of Death CD"},
    {key="cd_185313",label="Shadow Dance CD",kind="cooldown",uid="C2610185313",castId=185313,cooldownOnly=true,combat=true,id="Rebound / Rogue / Subtlety / Shadow Dance CD"},
    {key="cd_5277",label="Evasion CD",kind="cooldown",uid="C2610005277",castId=5277,cooldownOnly=true,combat=true,id="Rebound / Rogue / Subtlety / Evasion CD"},
    {key="cd_121471",label="Shadow Blades CD",kind="cooldown",uid="C2610121471",castId=121471,cooldownOnly=true,combat=true,id="Rebound / Rogue / Subtlety / Shadow Blades CD"},
    {key="cd_209782",label="Goremaw's Bite CD",kind="cooldown",uid="C2610209782",castId=209782,cooldownOnly=true,combat=true,id="Rebound / Rogue / Subtlety / Goremaw's Bite CD"},
    {key="cd_200758",label="Gloomblade CD",kind="cooldown",uid="C2610200758",castId=200758,cooldownOnly=true,combat=true,talent=3,talentId=200758,id="Rebound / Rogue / Subtlety / Gloomblade CD"},
    {key="cd_137619",label="Marked for Death CD",kind="cooldown",uid="C2610137619",castId=137619,cooldownOnly=true,combat=true,talent=20,talentId=137619,id="Rebound / Rogue / Subtlety / Marked for Death CD"},
    {key="cd_152150",label="Death from Above CD",kind="cooldown",uid="C2610152150",castId=152150,cooldownOnly=true,combat=true,talent=21,talentId=152150,id="Rebound / Rogue / Subtlety / Death from Above CD"},
  }
}
ReboundAuraPackages[256] = {templateVersion=13,specId=256,specIndex=1,label="Priest / Discipline",group={id="Rebound / Priest / Discipline",uid="RB256Group1",key="PRIEST.256"},summary="PRIEST / DISCIPLINE - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Atonement count/earliest expiry is not a per-player raid frame or healing prediction.\n\nGear/set interactions and live-client acceptance remain pending.",class="PRIEST",
  trackers={
    {key="power_0",label="Mana",kind="resource",uid="P2560000000",castId=nil,powerType=0,x=0,y=38,id="Rebound / Priest / Discipline / Mana"},
    {key="aura_194384",label="Atonement",kind="group_aura",uid="G2560194384",castId=194384,auraId=194384,stacks=false,evidenceLine=1490,unit="group",id="Rebound / Priest / Discipline / Atonement (group_aura)"},
    {key="aura_198069",label="Power of the Dark Side",kind="buff",uid="B2560198069",castId=198069,auraId=198069,stacks=false,evidenceLine=1493,unit="player",id="Rebound / Priest / Discipline / Power of the Dark Side (buff)"},
    {key="aura_47536",label="Rapture",kind="buff",uid="B2560047536",castId=47536,auraId=47536,stacks=false,evidenceLine=1482,unit="player",id="Rebound / Priest / Discipline / Rapture (buff)"},
    {key="aura_10060",label="Power Infusion",kind="buff",uid="B2560010060",castId=10060,auraId=10060,stacks=false,evidenceLine=1479,unit="player",talent=19,talentId=10060,id="Rebound / Priest / Discipline / Power Infusion (buff)"},
    {key="aura_123254",label="Twist of Fate",kind="buff",uid="B2560123254",castId=123254,auraId=123254,stacks=false,evidenceLine=1496,unit="player",talent=1,talentId=109142,id="Rebound / Priest / Discipline / Twist of Fate (buff)"},
    {key="aura_17",label="Power Word: Shield",kind="group_aura",uid="G2560000017",castId=17,auraId=17,stacks=false,evidenceLine=1476,unit="group",id="Rebound / Priest / Discipline / Power Word: Shield (group_aura)"},
    {key="aura_33206",label="Pain Suppression",kind="group_aura",uid="G2560033206",castId=33206,auraId=33206,stacks=false,evidenceLine=1480,unit="group",id="Rebound / Priest / Discipline / Pain Suppression (group_aura)"},
    {key="aura_204213",label="Purge the Wicked",kind="debuff",uid="D2560204213",castId=204213,auraId=204213,stacks=false,evidenceLine=1508,unit="target",talent=16,talentId=204197,missing=true,combat=true,id="Rebound / Priest / Discipline / Purge the Wicked (debuff)"},
    {key="aura_589",label="Shadow Word: Pain",kind="debuff",uid="D2560000589",castId=589,auraId=589,stacks=false,evidenceLine=1503,unit="target",missing=true,combat=true,id="Rebound / Priest / Discipline / Shadow Word: Pain (debuff)"},
    {key="aura_214621",label="Schism",kind="debuff",uid="D2560214621",castId=214621,auraId=214621,stacks=false,evidenceLine=1510,unit="target",talent=3,talentId=214621,id="Rebound / Priest / Discipline / Schism (debuff)"},
    {key="aura_152118",label="Clarity of Will",kind="group_aura",uid="G2560152118",castId=152118,auraId=152118,stacks=false,evidenceLine=1488,unit="target",talent=14,talentId=152118,id="Rebound / Priest / Discipline / Clarity of Will (group_aura)"},
    {key="cd_586",label="Fade CD",kind="cooldown",uid="C2560000586",castId=586,cooldownOnly=true,combat=true,id="Rebound / Priest / Discipline / Fade CD"},
    {key="cd_47540",label="Penance CD",kind="cooldown",uid="C2560047540",castId=47540,cooldownOnly=true,combat=true,id="Rebound / Priest / Discipline / Penance CD"},
    {key="cd_17",label="Power Word: Shield CD",kind="cooldown",uid="C2560000017",castId=17,cooldownOnly=true,combat=true,id="Rebound / Priest / Discipline / Power Word: Shield CD"},
    {key="cd_33206",label="Pain Suppression CD",kind="cooldown",uid="C2560033206",castId=33206,cooldownOnly=true,combat=true,id="Rebound / Priest / Discipline / Pain Suppression CD"},
    {key="cd_47536",label="Rapture CD",kind="cooldown",uid="C2560047536",castId=47536,cooldownOnly=true,combat=true,id="Rebound / Priest / Discipline / Rapture CD"},
    {key="cd_62618",label="Power Word: Barrier CD",kind="cooldown",uid="C2560062618",castId=62618,cooldownOnly=true,combat=true,id="Rebound / Priest / Discipline / Power Word: Barrier CD"},
    {key="cd_34433",label="Shadowfiend CD",kind="cooldown",uid="C2560034433",castId=34433,cooldownOnly=true,combat=true,id="Rebound / Priest / Discipline / Shadowfiend CD"},
    {key="cd_207946",label="Light's Wrath CD",kind="cooldown",uid="C2560207946",castId=207946,cooldownOnly=true,combat=true,id="Rebound / Priest / Discipline / Light's Wrath CD"},
    {key="cd_214621",label="Schism CD",kind="cooldown",uid="C2560214621",castId=214621,cooldownOnly=true,combat=true,talent=3,talentId=214621,id="Rebound / Priest / Discipline / Schism CD"},
    {key="cd_129250",label="Power Word: Solace CD",kind="cooldown",uid="C2560129250",castId=129250,cooldownOnly=true,combat=true,talent=10,talentId=129250,id="Rebound / Priest / Discipline / Power Word: Solace CD"},
    {key="cd_123040",label="Mindbender CD",kind="cooldown",uid="C2560123040",castId=123040,cooldownOnly=true,combat=true,talent=12,talentId=123040,id="Rebound / Priest / Discipline / Mindbender CD"},
    {key="cd_152118",label="Clarity of Will CD",kind="cooldown",uid="C2560152118",castId=152118,cooldownOnly=true,combat=true,talent=14,talentId=152118,id="Rebound / Priest / Discipline / Clarity of Will CD"},
    {key="cd_204065",label="Shadow Covenant CD",kind="cooldown",uid="C2560204065",castId=204065,cooldownOnly=true,combat=true,talent=15,talentId=204065,id="Rebound / Priest / Discipline / Shadow Covenant CD"},
    {key="cd_204197",label="Purge the Wicked CD",kind="cooldown",uid="C2560204197",castId=204197,cooldownOnly=true,combat=true,talent=16,talentId=204197,id="Rebound / Priest / Discipline / Purge the Wicked CD"},
    {key="cd_10060",label="Power Infusion CD",kind="cooldown",uid="C2560010060",castId=10060,cooldownOnly=true,combat=true,talent=19,talentId=10060,id="Rebound / Priest / Discipline / Power Infusion CD"},
    {key="cd_246287",label="Evangelism CD",kind="cooldown",uid="C2560246287",castId=246287,cooldownOnly=true,combat=true,talent=21,talentId=246287,id="Rebound / Priest / Discipline / Evangelism CD"},
  }
}
ReboundAuraPackages[257] = {templateVersion=13,specId=257,specIndex=2,label="Priest / Holy",group={id="Rebound / Priest / Holy",uid="RB257Group1",key="PRIEST.257"},summary="PRIEST / HOLY - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Holy Word cooldown reduction decisions and Prayer of Mending bounce history.\n\nGear/set interactions and live-client acceptance remain pending.",class="PRIEST",
  trackers={
    {key="power_0",label="Mana",kind="resource",uid="P2570000000",castId=nil,powerType=0,x=0,y=38,id="Rebound / Priest / Holy / Mana"},
    {key="aura_114255",label="Surge of Light",kind="buff",uid="B2570114255",castId=114255,auraId=114255,stacks=false,evidenceLine=1601,unit="player",talent=13,talentId=109186,id="Rebound / Priest / Holy / Surge of Light (buff)"},
    {key="aura_197030",label="Divinity",kind="buff",uid="B2570197030",castId=197030,auraId=197030,stacks=false,evidenceLine=1605,unit="player",talent=16,talentId=197031,id="Rebound / Priest / Holy / Divinity (buff)"},
    {key="aura_196490",label="Power of the Naaru",kind="buff",uid="B2570196490",castId=196490,auraId=196490,stacks=false,evidenceLine=1603,unit="player",id="Rebound / Priest / Holy / Power of the Naaru (buff)"},
    {key="aura_200183",label="Apotheosis",kind="buff",uid="B2570200183",castId=200183,auraId=200183,stacks=false,evidenceLine=1606,unit="player",talent=19,talentId=200183,id="Rebound / Priest / Holy / Apotheosis (buff)"},
    {key="aura_139",label="Renew",kind="group_aura",uid="G2570000139",castId=139,auraId=139,stacks=false,evidenceLine=1590,unit="group",id="Rebound / Priest / Holy / Renew (group_aura)"},
    {key="aura_41635",label="Prayer of Mending",kind="group_aura",uid="G2570041635",castId=41635,auraId=41635,stacks=false,evidenceLine=1593,unit="group",id="Rebound / Priest / Holy / Prayer of Mending (group_aura)"},
    {key="aura_47788",label="Guardian Spirit",kind="group_aura",uid="G2570047788",castId=47788,auraId=47788,stacks=false,evidenceLine=1595,unit="group",id="Rebound / Priest / Holy / Guardian Spirit (group_aura)"},
    {key="aura_208065",label="Light of T'uure",kind="group_aura",uid="G2570208065",castId=208065,auraId=208065,stacks=false,evidenceLine=1607,unit="player",id="Rebound / Priest / Holy / Light of T'uure (group_aura)"},
    {key="aura_196644",label="Blessing of T'uure",kind="buff",uid="B2570196644",castId=196644,auraId=196644,stacks=false,evidenceLine=1604,unit="player",id="Rebound / Priest / Holy / Blessing of T'uure (buff)"},
    {key="cd_586",label="Fade CD",kind="cooldown",uid="C2570000586",castId=586,cooldownOnly=true,combat=true,id="Rebound / Priest / Holy / Fade CD"},
    {key="cd_2050",label="Holy Word: Serenity CD",kind="cooldown",uid="C2570002050",castId=2050,cooldownOnly=true,combat=true,id="Rebound / Priest / Holy / Holy Word: Serenity CD"},
    {key="cd_34861",label="Holy Word: Sanctify CD",kind="cooldown",uid="C2570034861",castId=34861,cooldownOnly=true,combat=true,id="Rebound / Priest / Holy / Holy Word: Sanctify CD"},
    {key="cd_33076",label="Prayer of Mending CD",kind="cooldown",uid="C2570033076",castId=33076,cooldownOnly=true,combat=true,id="Rebound / Priest / Holy / Prayer of Mending CD"},
    {key="cd_14914",label="Holy Fire CD",kind="cooldown",uid="C2570014914",castId=14914,cooldownOnly=true,combat=true,id="Rebound / Priest / Holy / Holy Fire CD"},
    {key="cd_47788",label="Guardian Spirit CD",kind="cooldown",uid="C2570047788",castId=47788,cooldownOnly=true,combat=true,id="Rebound / Priest / Holy / Guardian Spirit CD"},
    {key="cd_19236",label="Desperate Prayer CD",kind="cooldown",uid="C2570019236",castId=19236,cooldownOnly=true,combat=true,id="Rebound / Priest / Holy / Desperate Prayer CD"},
    {key="cd_64843",label="Divine Hymn CD",kind="cooldown",uid="C2570064843",castId=64843,cooldownOnly=true,combat=true,id="Rebound / Priest / Holy / Divine Hymn CD"},
    {key="cd_208065",label="Light of T'uure CD",kind="cooldown",uid="C2570208065",castId=208065,cooldownOnly=true,combat=true,id="Rebound / Priest / Holy / Light of T'uure CD"},
    {key="cd_64901",label="Symbol of Hope CD",kind="cooldown",uid="C2570064901",castId=64901,cooldownOnly=true,combat=true,talent=12,talentId=64901,id="Rebound / Priest / Holy / Symbol of Hope CD"},
    {key="cd_32546",label="Binding Heal CD",kind="cooldown",uid="C2570032546",castId=32546,cooldownOnly=true,combat=true,talent=14,talentId=32546,id="Rebound / Priest / Holy / Binding Heal CD"},
    {key="cd_200183",label="Apotheosis CD",kind="cooldown",uid="C2570200183",castId=200183,cooldownOnly=true,combat=true,talent=19,talentId=200183,id="Rebound / Priest / Holy / Apotheosis CD"},
    {key="cd_204883",label="Circle of Healing CD",kind="cooldown",uid="C2570204883",castId=204883,cooldownOnly=true,combat=true,talent=21,talentId=204883,id="Rebound / Priest / Holy / Circle of Healing CD"},
  }
}
ReboundAuraPackages[258] = {templateVersion=13,specId=258,specIndex=3,label="Priest / Shadow",group={id="Rebound / Priest / Shadow",uid="RB258Group1",key="PRIEST.258"},summary="PRIEST / SHADOW - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Voidform stacks are actual; projected drain/time-to-exit and Surrender risk are not calculated.\n\nGear/set interactions and live-client acceptance remain pending.",class="PRIEST",
  trackers={
    {key="power_13",label="Insanity",kind="resource",uid="P2580000013",castId=nil,powerType=13,x=0,y=38,id="Rebound / Priest / Shadow / Insanity"},
    {key="aura_194249",label="Voidform",kind="buff",uid="B2580194249",castId=194249,auraId=194249,stacks=true,evidenceLine=1722,unit="player",id="Rebound / Priest / Shadow / Voidform (buff)"},
    {key="aura_197937",label="Lingering Insanity",kind="buff",uid="B2580197937",castId=197937,auraId=197937,stacks=true,evidenceLine=1723,unit="player",talent=10,talentId=199849,id="Rebound / Priest / Shadow / Lingering Insanity (buff)"},
    {key="aura_124430",label="Shadowy Insight",kind="buff",uid="B2580124430",castId=124430,auraId=124430,stacks=false,evidenceLine=1717,unit="player",talent=15,talentId=162452,id="Rebound / Priest / Shadow / Shadowy Insight (buff)"},
    {key="aura_589",label="Shadow Word: Pain",kind="debuff",uid="D2580000589",castId=589,auraId=589,stacks=false,evidenceLine=1733,unit="target",missing=true,combat=true,id="Rebound / Priest / Shadow / Shadow Word: Pain (debuff)"},
    {key="aura_34914",label="Vampiric Touch",kind="debuff",uid="D2580034914",castId=34914,auraId=34914,stacks=false,evidenceLine=1739,unit="target",missing=true,combat=true,id="Rebound / Priest / Shadow / Vampiric Touch (debuff)"},
    {key="aura_193223",label="Surrender to Madness",kind="buff",uid="B2580193223",castId=193223,auraId=193223,stacks=false,evidenceLine=1719,unit="player",talent=21,talentId=193223,id="Rebound / Priest / Shadow / Surrender to Madness (buff)"},
    {key="aura_10060",label="Power Infusion",kind="buff",uid="B2580010060",castId=10060,auraId=10060,stacks=false,evidenceLine=1710,unit="player",talent=16,talentId=10060,id="Rebound / Priest / Shadow / Power Infusion (buff)"},
    {key="aura_47585",label="Dispersion",kind="buff",uid="B2580047585",castId=47585,auraId=47585,stacks=false,evidenceLine=1713,unit="player",id="Rebound / Priest / Shadow / Dispersion (buff)"},
    {key="aura_15286",label="Vampiric Embrace",kind="buff",uid="B2580015286",castId=15286,auraId=15286,stacks=false,evidenceLine=1711,unit="player",id="Rebound / Priest / Shadow / Vampiric Embrace (buff)"},
    {key="aura_123254",label="Twist of Fate",kind="buff",uid="B2580123254",castId=123254,auraId=123254,stacks=false,evidenceLine=1716,unit="player",talent=1,talentId=109142,id="Rebound / Priest / Shadow / Twist of Fate (buff)"},
    {key="cd_586",label="Fade CD",kind="cooldown",uid="C2580000586",castId=586,cooldownOnly=true,combat=true,id="Rebound / Priest / Shadow / Fade CD"},
    {key="cd_8092",label="Mind Blast CD",kind="cooldown",uid="C2580008092",castId=8092,cooldownOnly=true,combat=true,id="Rebound / Priest / Shadow / Mind Blast CD"},
    {key="cd_32379",label="Shadow Word: Death CD",kind="cooldown",uid="C2580032379",castId=32379,cooldownOnly=true,combat=true,id="Rebound / Priest / Shadow / Shadow Word: Death CD"},
    {key="cd_47585",label="Dispersion CD",kind="cooldown",uid="C2580047585",castId=47585,cooldownOnly=true,combat=true,id="Rebound / Priest / Shadow / Dispersion CD"},
    {key="cd_15286",label="Vampiric Embrace CD",kind="cooldown",uid="C2580015286",castId=15286,cooldownOnly=true,combat=true,id="Rebound / Priest / Shadow / Vampiric Embrace CD"},
    {key="cd_17",label="Power Word: Shield CD",kind="cooldown",uid="C2580000017",castId=17,cooldownOnly=true,combat=true,id="Rebound / Priest / Shadow / Power Word: Shield CD"},
    {key="cd_15487",label="Silence CD",kind="cooldown",uid="C2580015487",castId=15487,cooldownOnly=true,combat=true,id="Rebound / Priest / Shadow / Silence CD"},
    {key="cd_34433",label="Shadowfiend CD",kind="cooldown",uid="C2580034433",castId=34433,cooldownOnly=true,combat=true,id="Rebound / Priest / Shadow / Shadowfiend CD"},
    {key="cd_205065",label="Void Torrent CD",kind="cooldown",uid="C2580205065",castId=205065,cooldownOnly=true,combat=true,id="Rebound / Priest / Shadow / Void Torrent CD"},
    {key="cd_205351",label="Shadow Word: Void CD",kind="cooldown",uid="C2580205351",castId=205351,cooldownOnly=true,combat=true,talent=3,talentId=205351,id="Rebound / Priest / Shadow / Shadow Word: Void CD"},
    {key="cd_10060",label="Power Infusion CD",kind="cooldown",uid="C2580010060",castId=10060,cooldownOnly=true,combat=true,talent=16,talentId=10060,id="Rebound / Priest / Shadow / Power Infusion CD"},
    {key="cd_200174",label="Mindbender CD",kind="cooldown",uid="C2580200174",castId=200174,cooldownOnly=true,combat=true,talent=18,talentId=200174,id="Rebound / Priest / Shadow / Mindbender CD"},
    {key="cd_205385",label="Shadow Crash CD",kind="cooldown",uid="C2580205385",castId=205385,cooldownOnly=true,combat=true,talent=20,talentId=205385,id="Rebound / Priest / Shadow / Shadow Crash CD"},
    {key="cd_193223",label="Surrender to Madness CD",kind="cooldown",uid="C2580193223",castId=193223,cooldownOnly=true,combat=true,talent=21,talentId=193223,id="Rebound / Priest / Shadow / Surrender to Madness CD"},
  }
}
ReboundAuraPackages[250] = {templateVersion=14,specId=250,specIndex=1,label="Death Knight / Blood",group={id="Rebound / Death Knight / Blood",uid="RB250Group1",key="DEATHKNIGHT.250"},summary="DEATH KNIGHT / BLOOD - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Recent damage window for Death Strike, exact Blood Shield absorb and Bone Shield urgency.\n\nGear/set interactions and live-client acceptance remain pending.\n\nPersonal maintenance buffs show remaining time or Missing between pulls without a target.",class="DEATHKNIGHT",
  trackers={
    {key="power_6",label="Runic Power",kind="resource",uid="P2500000006",castId=nil,powerType=6,x=0,y=38,id="Rebound / Death Knight / Blood / Runic Power"},
    {key="rune_1",label="Rune 1",kind="rune",uid="R2500000001",castId=nil,rune=1,x=-105.0,y=-4,id="Rebound / Death Knight / Blood / Rune 1"},
    {key="rune_2",label="Rune 2",kind="rune",uid="R2500000002",castId=nil,rune=2,x=-63.0,y=-4,id="Rebound / Death Knight / Blood / Rune 2"},
    {key="rune_3",label="Rune 3",kind="rune",uid="R2500000003",castId=nil,rune=3,x=-21.0,y=-4,id="Rebound / Death Knight / Blood / Rune 3"},
    {key="rune_4",label="Rune 4",kind="rune",uid="R2500000004",castId=nil,rune=4,x=21.0,y=-4,id="Rebound / Death Knight / Blood / Rune 4"},
    {key="rune_5",label="Rune 5",kind="rune",uid="R2500000005",castId=nil,rune=5,x=63.0,y=-4,id="Rebound / Death Knight / Blood / Rune 5"},
    {key="rune_6",label="Rune 6",kind="rune",uid="R2500000006",castId=nil,rune=6,x=105.0,y=-4,id="Rebound / Death Knight / Blood / Rune 6"},
    {key="aura_195181",label="Bone Shield",kind="buff",uid="B2500195181",castId=195181,auraId=195181,stacks=true,evidenceLine=3892,unit="player",missing=true,id="Rebound / Death Knight / Blood / Bone Shield (buff)"},
    {key="aura_81141",label="Crimson Scourge",kind="buff",uid="B2500081141",castId=81141,auraId=81141,stacks=false,evidenceLine=3886,unit="player",id="Rebound / Death Knight / Blood / Crimson Scourge (buff)"},
    {key="aura_77535",label="Blood Shield",kind="buff",uid="B2500077535",castId=77535,auraId=77535,stacks=false,evidenceLine=3885,unit="player",id="Rebound / Death Knight / Blood / Blood Shield (buff)"},
    {key="aura_55233",label="Vampiric Blood",kind="buff",uid="B2500055233",castId=55233,auraId=55233,stacks=false,evidenceLine=3884,unit="player",id="Rebound / Death Knight / Blood / Vampiric Blood (buff)"},
    {key="aura_81256",label="Dancing Rune Weapon",kind="buff",uid="B2500081256",castId=81256,auraId=81256,stacks=false,evidenceLine=3887,unit="player",id="Rebound / Death Knight / Blood / Dancing Rune Weapon (buff)"},
    {key="aura_194679",label="Rune Tap",kind="buff",uid="B2500194679",castId=194679,auraId=194679,stacks=false,evidenceLine=3890,unit="player",talent=17,talentId=194679,id="Rebound / Death Knight / Blood / Rune Tap (buff)"},
    {key="aura_194844",label="Bonestorm",kind="buff",uid="B2500194844",castId=194844,auraId=194844,stacks=false,evidenceLine=3891,unit="player",talent=19,talentId=194844,id="Rebound / Death Knight / Blood / Bonestorm (buff)"},
    {key="aura_219809",label="Tombstone",kind="buff",uid="B2500219809",castId=219809,auraId=219809,stacks=false,evidenceLine=3897,unit="player",talent=12,talentId=219809,id="Rebound / Death Knight / Blood / Tombstone (buff)"},
    {key="aura_55078",label="Blood Plague",kind="debuff",uid="D2500055078",castId=55078,auraId=55078,stacks=false,evidenceLine=3906,unit="target",missing=true,combat=true,id="Rebound / Death Knight / Blood / Blood Plague (debuff)"},
    {key="aura_48707",label="Anti-Magic Shell",kind="buff",uid="B2500048707",castId=48707,auraId=48707,stacks=false,evidenceLine=3881,unit="player",id="Rebound / Death Knight / Blood / Anti-Magic Shell (buff)"},
    {key="aura_48792",label="Icebound Fortitude",kind="buff",uid="B2500048792",castId=48792,auraId=48792,stacks=false,evidenceLine=3882,unit="player",id="Rebound / Death Knight / Blood / Icebound Fortitude (buff)"},
    {key="aura_219788",label="Ossuary",kind="buff",uid="B2500219788",castId=219788,auraId=219788,stacks=false,evidenceLine=3896,unit="player",talent=7,talentId=219786,id="Rebound / Death Knight / Blood / Ossuary (buff)"},
    {key="cd_205223",label="Consumption CD",kind="cooldown",uid="C2500205223",castId=205223,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Consumption CD"},
    {key="cd_206930",label="Heart Strike CD",kind="cooldown",uid="C2500206930",castId=206930,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Heart Strike CD"},
    {key="cd_195182",label="Marrowrend CD",kind="cooldown",uid="C2500195182",castId=195182,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Marrowrend CD"},
    {key="cd_50842",label="Blood Boil CD",kind="cooldown",uid="C2500050842",castId=50842,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Blood Boil CD"},
    {key="cd_43265",label="Death and Decay CD",kind="cooldown",uid="C2500043265",castId=43265,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Death and Decay CD"},
    {key="cd_47528",label="Mind Freeze CD",kind="cooldown",uid="C2500047528",castId=47528,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Mind Freeze CD"},
    {key="cd_55233",label="Vampiric Blood CD",kind="cooldown",uid="C2500055233",castId=55233,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Vampiric Blood CD"},
    {key="cd_48707",label="Anti-Magic Shell CD",kind="cooldown",uid="C2500048707",castId=48707,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Anti-Magic Shell CD"},
    {key="cd_49576",label="Death Grip CD",kind="cooldown",uid="C2500049576",castId=49576,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Death Grip CD"},
    {key="cd_221562",label="Asphyxiate CD",kind="cooldown",uid="C2500221562",castId=221562,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Asphyxiate CD"},
    {key="cd_49028",label="Dancing Rune Weapon CD",kind="cooldown",uid="C2500049028",castId=49028,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Dancing Rune Weapon CD"},
    {key="cd_195292",label="Death's Caress CD",kind="cooldown",uid="C2500195292",castId=195292,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Death's Caress CD"},
    {key="cd_108199",label="Gorefiend's Grasp CD",kind="cooldown",uid="C2500108199",castId=108199,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Gorefiend's Grasp CD"},
    {key="cd_56222",label="Dark Command CD",kind="cooldown",uid="C2500056222",castId=56222,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Dark Command CD"},
    {key="cd_3714",label="Path of Frost CD",kind="cooldown",uid="C2500003714",castId=3714,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Path of Frost CD"},
    {key="cd_111673",label="Control Undead CD",kind="cooldown",uid="C2500111673",castId=111673,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Control Undead CD"},
    {key="cd_61999",label="Raise Ally CD",kind="cooldown",uid="C2500061999",castId=61999,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Raise Ally CD"},
    {key="cd_48792",label="Icebound Fortitude CD",kind="cooldown",uid="C2500048792",castId=48792,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Icebound Fortitude CD"},
    {key="cd_212552",label="Wraith Walk CD",kind="cooldown",uid="C2500212552",castId=212552,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Blood / Wraith Walk CD"},
    {key="cd_206931",label="Blooddrinker CD",kind="cooldown",uid="C2500206931",castId=206931,cooldownOnly=true,combat=true,talent=3,talentId=206931,id="Rebound / Death Knight / Blood / Blooddrinker CD"},
    {key="cd_221699",label="Blood Tap CD",kind="cooldown",uid="C2500221699",castId=221699,cooldownOnly=true,combat=true,talent=8,talentId=221699,id="Rebound / Death Knight / Blood / Blood Tap CD"},
    {key="cd_206940",label="Mark of Blood CD",kind="cooldown",uid="C2500206940",castId=206940,cooldownOnly=true,combat=true,talent=10,talentId=206940,id="Rebound / Death Knight / Blood / Mark of Blood CD"},
    {key="cd_219809",label="Tombstone CD",kind="cooldown",uid="C2500219809",castId=219809,cooldownOnly=true,combat=true,talent=12,talentId=219809,id="Rebound / Death Knight / Blood / Tombstone CD"},
    {key="cd_194679",label="Rune Tap CD",kind="cooldown",uid="C2500194679",castId=194679,cooldownOnly=true,combat=true,talent=17,talentId=194679,id="Rebound / Death Knight / Blood / Rune Tap CD"},
    {key="cd_194844",label="Bonestorm CD",kind="cooldown",uid="C2500194844",castId=194844,cooldownOnly=true,combat=true,talent=19,talentId=194844,id="Rebound / Death Knight / Blood / Bonestorm CD"},
    {key="cd_206977",label="Blood Mirror CD",kind="cooldown",uid="C2500206977",castId=206977,cooldownOnly=true,combat=true,talent=20,talentId=206977,id="Rebound / Death Knight / Blood / Blood Mirror CD"},
  }
}
ReboundAuraPackages[252] = {templateVersion=13,specId=252,specIndex=3,label="Death Knight / Unholy",group={id="Rebound / Death Knight / Unholy",uid="RB252Group1",key="DEATHKNIGHT.252"},summary="DEATH KNIGHT / UNHOLY - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Multi-target wounds, Dark Transformation/guardian durations and Apocalypse wound decisions.\n\nGear/set interactions and live-client acceptance remain pending.",class="DEATHKNIGHT",
  trackers={
    {key="power_6",label="Runic Power",kind="resource",uid="P2520000006",castId=nil,powerType=6,x=0,y=38,id="Rebound / Death Knight / Unholy / Runic Power"},
    {key="rune_1",label="Rune 1",kind="rune",uid="R2520000001",castId=nil,rune=1,x=-105.0,y=-4,id="Rebound / Death Knight / Unholy / Rune 1"},
    {key="rune_2",label="Rune 2",kind="rune",uid="R2520000002",castId=nil,rune=2,x=-63.0,y=-4,id="Rebound / Death Knight / Unholy / Rune 2"},
    {key="rune_3",label="Rune 3",kind="rune",uid="R2520000003",castId=nil,rune=3,x=-21.0,y=-4,id="Rebound / Death Knight / Unholy / Rune 3"},
    {key="rune_4",label="Rune 4",kind="rune",uid="R2520000004",castId=nil,rune=4,x=21.0,y=-4,id="Rebound / Death Knight / Unholy / Rune 4"},
    {key="rune_5",label="Rune 5",kind="rune",uid="R2520000005",castId=nil,rune=5,x=63.0,y=-4,id="Rebound / Death Knight / Unholy / Rune 5"},
    {key="rune_6",label="Rune 6",kind="rune",uid="R2520000006",castId=nil,rune=6,x=105.0,y=-4,id="Rebound / Death Knight / Unholy / Rune 6"},
    {key="aura_194310",label="Festering Wound",kind="debuff",uid="D2520194310",castId=194310,auraId=194310,stacks=true,evidenceLine=4131,unit="target",id="Rebound / Death Knight / Unholy / Festering Wound (debuff)"},
    {key="aura_191587",label="Virulent Plague",kind="debuff",uid="D2520191587",castId=191587,auraId=191587,stacks=false,evidenceLine=4129,unit="target",missing=true,combat=true,id="Rebound / Death Knight / Unholy / Virulent Plague (debuff)"},
    {key="aura_81340",label="Sudden Doom",kind="buff",uid="B2520081340",castId=81340,auraId=81340,stacks=false,evidenceLine=4105,unit="player",id="Rebound / Death Knight / Unholy / Sudden Doom (buff)"},
    {key="aura_51460",label="Runic Corruption",kind="buff",uid="B2520051460",castId=51460,auraId=51460,stacks=false,evidenceLine=4103,unit="player",id="Rebound / Death Knight / Unholy / Runic Corruption (buff)"},
    {key="aura_216974",label="Necrosis",kind="buff",uid="B2520216974",castId=216974,auraId=216974,stacks=false,evidenceLine=4113,unit="player",talent=17,talentId=207346,id="Rebound / Death Knight / Unholy / Necrosis (buff)"},
    {key="aura_207290",label="Unholy Frenzy",kind="buff",uid="B2520207290",castId=207290,auraId=207290,stacks=false,evidenceLine=4109,unit="player",talent=7,talentId=207289,id="Rebound / Death Knight / Unholy / Unholy Frenzy (buff)"},
    {key="aura_215711",label="Soul Reaper",kind="buff",uid="B2520215711",castId=215711,auraId=215711,stacks=false,evidenceLine=4112,unit="player",talent=21,talentId=130736,id="Rebound / Death Knight / Unholy / Soul Reaper (buff)"},
    {key="aura_130736",label="Soul Reaper",kind="debuff",uid="D2520130736",castId=130736,auraId=130736,stacks=false,evidenceLine=4127,unit="target",talent=21,talentId=130736,id="Rebound / Death Knight / Unholy / Soul Reaper (debuff)"},
    {key="aura_191748",label="Scourge of Worlds",kind="debuff",uid="D2520191748",castId=191748,auraId=191748,stacks=false,evidenceLine=4130,unit="target",id="Rebound / Death Knight / Unholy / Scourge of Worlds (debuff)"},
    {key="aura_48707",label="Anti-Magic Shell",kind="buff",uid="B2520048707",castId=48707,auraId=48707,stacks=false,evidenceLine=4101,unit="player",id="Rebound / Death Knight / Unholy / Anti-Magic Shell (buff)"},
    {key="aura_48792",label="Icebound Fortitude",kind="buff",uid="B2520048792",castId=48792,auraId=48792,stacks=false,evidenceLine=4102,unit="player",id="Rebound / Death Knight / Unholy / Icebound Fortitude (buff)"},
    {key="aura_194918",label="Blighted Rune Weapon",kind="buff",uid="B2520194918",castId=194918,auraId=194918,stacks=false,evidenceLine=4108,unit="player",talent=6,talentId=194918,id="Rebound / Death Knight / Unholy / Blighted Rune Weapon (buff)"},
    {key="cd_47528",label="Mind Freeze CD",kind="cooldown",uid="C2520047528",castId=47528,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Unholy / Mind Freeze CD"},
    {key="cd_48707",label="Anti-Magic Shell CD",kind="cooldown",uid="C2520048707",castId=48707,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Unholy / Anti-Magic Shell CD"},
    {key="cd_48792",label="Icebound Fortitude CD",kind="cooldown",uid="C2520048792",castId=48792,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Unholy / Icebound Fortitude CD"},
    {key="cd_61999",label="Raise Ally CD",kind="cooldown",uid="C2520061999",castId=61999,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Unholy / Raise Ally CD"},
    {key="cd_55090",label="Scourge Strike CD",kind="cooldown",uid="C2520055090",castId=55090,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Unholy / Scourge Strike CD"},
    {key="cd_85948",label="Festering Strike CD",kind="cooldown",uid="C2520085948",castId=85948,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Unholy / Festering Strike CD"},
    {key="cd_77575",label="Outbreak CD",kind="cooldown",uid="C2520077575",castId=77575,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Unholy / Outbreak CD"},
    {key="cd_43265",label="Death and Decay CD",kind="cooldown",uid="C2520043265",castId=43265,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Unholy / Death and Decay CD"},
    {key="cd_63560",label="Dark Transformation CD",kind="cooldown",uid="C2520063560",castId=63560,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Unholy / Dark Transformation CD"},
    {key="cd_49206",label="Summon Gargoyle CD",kind="cooldown",uid="C2520049206",castId=49206,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Unholy / Summon Gargoyle CD"},
    {key="cd_220143",label="Apocalypse CD",kind="cooldown",uid="C2520220143",castId=220143,cooldownOnly=true,combat=true,id="Rebound / Death Knight / Unholy / Apocalypse CD"},
    {key="cd_207317",label="Epidemic CD",kind="cooldown",uid="C2520207317",castId=207317,cooldownOnly=true,combat=true,talent=4,talentId=207317,id="Rebound / Death Knight / Unholy / Epidemic CD"},
    {key="cd_194918",label="Blighted Rune Weapon CD",kind="cooldown",uid="C2520194918",castId=194918,cooldownOnly=true,combat=true,talent=6,talentId=194918,id="Rebound / Death Knight / Unholy / Blighted Rune Weapon CD"},
    {key="cd_207311",label="Clawing Shadows CD",kind="cooldown",uid="C2520207311",castId=207311,cooldownOnly=true,combat=true,talent=9,talentId=207311,id="Rebound / Death Knight / Unholy / Clawing Shadows CD"},
    {key="cd_207319",label="Corpse Shield CD",kind="cooldown",uid="C2520207319",castId=207319,cooldownOnly=true,combat=true,talent=14,talentId=207319,id="Rebound / Death Knight / Unholy / Corpse Shield CD"},
    {key="cd_207349",label="Dark Arbiter CD",kind="cooldown",uid="C2520207349",castId=207349,cooldownOnly=true,combat=true,talent=19,talentId=207349,id="Rebound / Death Knight / Unholy / Dark Arbiter CD"},
    {key="cd_152280",label="Defile CD",kind="cooldown",uid="C2520152280",castId=152280,cooldownOnly=true,combat=true,talent=20,talentId=152280,id="Rebound / Death Knight / Unholy / Defile CD"},
    {key="cd_130736",label="Soul Reaper CD",kind="cooldown",uid="C2520130736",castId=130736,cooldownOnly=true,combat=true,talent=21,talentId=130736,id="Rebound / Death Knight / Unholy / Soul Reaper CD"},
  }
}
ReboundAuraPackages[262] = {templateVersion=13,specId=262,specIndex=1,label="Shaman / Elemental",group={id="Rebound / Shaman / Elemental",uid="RB262Group1",key="SHAMAN.262"},summary="SHAMAN / ELEMENTAL - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Elemental/totem durations and Icefury spending/overload prediction.\n\nGear/set interactions and live-client acceptance remain pending.",class="SHAMAN",
  trackers={
    {key="power_11",label="Maelstrom",kind="resource",uid="P2620000011",castId=nil,powerType=11,x=0,y=38,id="Rebound / Shaman / Elemental / Maelstrom"},
    {key="aura_77762",label="Lava Surge",kind="buff",uid="B2620077762",castId=77762,auraId=77762,stacks=false,evidenceLine=1825,unit="player",id="Rebound / Shaman / Elemental / Lava Surge (buff)"},
    {key="aura_16246",label="Elemental Focus",kind="buff",uid="B2620016246",castId=16246,auraId=16246,stacks=true,evidenceLine=1824,unit="player",id="Rebound / Shaman / Elemental / Elemental Focus (buff)"},
    {key="aura_205495",label="Stormkeeper",kind="buff",uid="B2620205495",castId=205495,auraId=205495,stacks=true,evidenceLine=1836,unit="player",id="Rebound / Shaman / Elemental / Stormkeeper (buff)"},
    {key="aura_210714",label="Icefury",kind="buff",uid="B2620210714",castId=210714,auraId=210714,stacks=true,evidenceLine=1840,unit="player",talent=21,talentId=210714,id="Rebound / Shaman / Elemental / Icefury (buff)"},
    {key="aura_114050",label="Ascendance",kind="buff",uid="B2620114050",castId=114050,auraId=114050,stacks=false,evidenceLine=1828,unit="player",talent=19,talentId=114050,id="Rebound / Shaman / Elemental / Ascendance (buff)"},
    {key="aura_118522",label="Elemental Blast: Critical Strike",kind="buff",uid="B2620118522",castId=118522,auraId=118522,stacks=false,evidenceLine=1829,unit="player",talent=15,talentId=117014,id="Rebound / Shaman / Elemental / Elemental Blast: Critical Strike (buff)"},
    {key="aura_173183",label="Elemental Blast: Haste",kind="buff",uid="B2620173183",castId=173183,auraId=173183,stacks=false,evidenceLine=1831,unit="player",talent=15,talentId=117014,id="Rebound / Shaman / Elemental / Elemental Blast: Haste (buff)"},
    {key="aura_173184",label="Elemental Blast: Mastery",kind="buff",uid="B2620173184",castId=173184,auraId=173184,stacks=false,evidenceLine=1832,unit="player",talent=15,talentId=117014,id="Rebound / Shaman / Elemental / Elemental Blast: Mastery (buff)"},
    {key="aura_108271",label="Astral Shift",kind="buff",uid="B2620108271",castId=108271,auraId=108271,stacks=false,evidenceLine=1826,unit="player",id="Rebound / Shaman / Elemental / Astral Shift (buff)"},
    {key="aura_188389",label="Flame Shock",kind="debuff",uid="D2620188389",castId=188389,auraId=188389,stacks=false,evidenceLine=1857,unit="target",missing=true,combat=true,id="Rebound / Shaman / Elemental / Flame Shock (debuff)"},
    {key="aura_197209",label="Lightning Rod",kind="debuff",uid="D2620197209",castId=197209,auraId=197209,stacks=false,evidenceLine=1859,unit="multi",talent=20,talentId=210689,id="Rebound / Shaman / Elemental / Lightning Rod (debuff)"},
    {key="cd_57994",label="Wind Shear CD",kind="cooldown",uid="C2620057994",castId=57994,cooldownOnly=true,combat=true,id="Rebound / Shaman / Elemental / Wind Shear CD"},
    {key="cd_108271",label="Astral Shift CD",kind="cooldown",uid="C2620108271",castId=108271,cooldownOnly=true,combat=true,id="Rebound / Shaman / Elemental / Astral Shift CD"},
    {key="cd_51505",label="Lava Burst CD",kind="cooldown",uid="C2620051505",castId=51505,cooldownOnly=true,combat=true,id="Rebound / Shaman / Elemental / Lava Burst CD"},
    {key="cd_198067",label="Fire Elemental CD",kind="cooldown",uid="C2620198067",castId=198067,cooldownOnly=true,combat=true,id="Rebound / Shaman / Elemental / Fire Elemental CD"},
    {key="cd_205495",label="Stormkeeper CD",kind="cooldown",uid="C2620205495",castId=205495,cooldownOnly=true,combat=true,id="Rebound / Shaman / Elemental / Stormkeeper CD"},
    {key="cd_210643",label="Totem Mastery CD",kind="cooldown",uid="C2620210643",castId=210643,cooldownOnly=true,combat=true,talent=3,talentId=210643,id="Rebound / Shaman / Elemental / Totem Mastery CD"},
    {key="cd_108281",label="Ancestral Guidance CD",kind="cooldown",uid="C2620108281",castId=108281,cooldownOnly=true,combat=true,talent=5,talentId=108281,id="Rebound / Shaman / Elemental / Ancestral Guidance CD"},
    {key="cd_16166",label="Elemental Mastery CD",kind="cooldown",uid="C2620016166",castId=16166,cooldownOnly=true,combat=true,talent=12,talentId=16166,id="Rebound / Shaman / Elemental / Elemental Mastery CD"},
    {key="cd_117014",label="Elemental Blast CD",kind="cooldown",uid="C2620117014",castId=117014,cooldownOnly=true,combat=true,talent=15,talentId=117014,id="Rebound / Shaman / Elemental / Elemental Blast CD"},
    {key="cd_192222",label="Liquid Magma Totem CD",kind="cooldown",uid="C2620192222",castId=192222,cooldownOnly=true,combat=true,talent=16,talentId=192222,id="Rebound / Shaman / Elemental / Liquid Magma Totem CD"},
    {key="cd_192249",label="Storm Elemental CD",kind="cooldown",uid="C2620192249",castId=192249,cooldownOnly=true,combat=true,talent=17,talentId=192249,id="Rebound / Shaman / Elemental / Storm Elemental CD"},
    {key="cd_114050",label="Ascendance CD",kind="cooldown",uid="C2620114050",castId=114050,cooldownOnly=true,combat=true,talent=19,talentId=114050,id="Rebound / Shaman / Elemental / Ascendance CD"},
    {key="cd_210714",label="Icefury CD",kind="cooldown",uid="C2620210714",castId=210714,cooldownOnly=true,combat=true,talent=21,talentId=210714,id="Rebound / Shaman / Elemental / Icefury CD"},
  }
}
ReboundAuraPackages[263] = {templateVersion=14,specId=263,specIndex=2,label="Shaman / Enhancement",group={id="Rebound / Shaman / Enhancement",uid="RB263Group1",key="SHAMAN.263"},summary="SHAMAN / ENHANCEMENT - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Flametongue missing warning implemented; Frostbrand build-specific maintenance and proc consumption priority remain.\n\nGear/set interactions and live-client acceptance remain pending.\n\nPersonal maintenance buffs show remaining time or Missing between pulls without a target.",class="SHAMAN",
  trackers={
    {key="power_11",label="Maelstrom",kind="resource",uid="P2630000011",castId=nil,powerType=11,x=0,y=38,id="Rebound / Shaman / Enhancement / Maelstrom"},
    {key="aura_201846",label="Stormbringer",kind="buff",uid="B2630201846",castId=201846,auraId=201846,stacks=false,evidenceLine=1951,unit="player",id="Rebound / Shaman / Enhancement / Stormbringer (buff)"},
    {key="aura_215785",label="Hot Hand",kind="buff",uid="B2630215785",castId=215785,auraId=215785,stacks=false,evidenceLine=1955,unit="player",talent=2,talentId=201900,id="Rebound / Shaman / Enhancement / Hot Hand (buff)"},
    {key="aura_187878",label="Crash Lightning",kind="buff",uid="B2630187878",castId=187878,auraId=187878,stacks=false,evidenceLine=1940,unit="player",id="Rebound / Shaman / Enhancement / Crash Lightning (buff)"},
    {key="aura_194084",label="Flametongue",kind="buff",uid="B2630194084",castId=194084,auraId=194084,stacks=false,evidenceLine=1943,unit="player",missing=true,id="Rebound / Shaman / Enhancement / Flametongue (buff)"},
    {key="aura_196834",label="Frostbrand",kind="buff",uid="B2630196834",castId=196834,auraId=196834,stacks=false,evidenceLine=1945,unit="player",id="Rebound / Shaman / Enhancement / Frostbrand (buff)"},
    {key="aura_202004",label="Landslide",kind="buff",uid="B2630202004",castId=202004,auraId=202004,stacks=false,evidenceLine=1953,unit="player",talent=3,talentId=197992,id="Rebound / Shaman / Enhancement / Landslide (buff)"},
    {key="aura_204945",label="Doom Winds",kind="buff",uid="B2630204945",castId=204945,auraId=204945,stacks=false,evidenceLine=1954,unit="player",id="Rebound / Shaman / Enhancement / Doom Winds (buff)"},
    {key="aura_114051",label="Ascendance",kind="buff",uid="B2630114051",castId=114051,auraId=114051,stacks=false,evidenceLine=1939,unit="player",talent=19,talentId=114051,id="Rebound / Shaman / Enhancement / Ascendance (buff)"},
    {key="aura_197211",label="Fury of Air",kind="buff",uid="B2630197211",castId=197211,auraId=197211,stacks=false,evidenceLine=1946,unit="player",talent=17,talentId=197211,id="Rebound / Shaman / Enhancement / Fury of Air (buff)"},
    {key="aura_108271",label="Astral Shift",kind="buff",uid="B2630108271",castId=108271,auraId=108271,stacks=false,evidenceLine=1938,unit="player",id="Rebound / Shaman / Enhancement / Astral Shift (buff)"},
    {key="aura_188089",label="Earthen Spike",kind="debuff",uid="D2630188089",castId=188089,auraId=188089,stacks=false,evidenceLine=1968,unit="target",talent=21,talentId=188089,id="Rebound / Shaman / Enhancement / Earthen Spike (debuff)"},
    {key="cd_57994",label="Wind Shear CD",kind="cooldown",uid="C2630057994",castId=57994,cooldownOnly=true,combat=true,id="Rebound / Shaman / Enhancement / Wind Shear CD"},
    {key="cd_108271",label="Astral Shift CD",kind="cooldown",uid="C2630108271",castId=108271,cooldownOnly=true,combat=true,id="Rebound / Shaman / Enhancement / Astral Shift CD"},
    {key="cd_17364",label="Stormstrike CD",kind="cooldown",uid="C2630017364",castId=17364,cooldownOnly=true,combat=true,id="Rebound / Shaman / Enhancement / Stormstrike CD"},
    {key="cd_193786",label="Rockbiter CD",kind="cooldown",uid="C2630193786",castId=193786,cooldownOnly=true,combat=true,id="Rebound / Shaman / Enhancement / Rockbiter CD"},
    {key="cd_193796",label="Flametongue CD",kind="cooldown",uid="C2630193796",castId=193796,cooldownOnly=true,combat=true,id="Rebound / Shaman / Enhancement / Flametongue CD"},
    {key="cd_187874",label="Crash Lightning CD",kind="cooldown",uid="C2630187874",castId=187874,cooldownOnly=true,combat=true,id="Rebound / Shaman / Enhancement / Crash Lightning CD"},
    {key="cd_187837",label="Lightning Bolt CD",kind="cooldown",uid="C2630187837",castId=187837,cooldownOnly=true,combat=true,id="Rebound / Shaman / Enhancement / Lightning Bolt CD"},
    {key="cd_204945",label="Doom Winds CD",kind="cooldown",uid="C2630204945",castId=204945,cooldownOnly=true,combat=true,id="Rebound / Shaman / Enhancement / Doom Winds CD"},
    {key="cd_201898",label="Windsong CD",kind="cooldown",uid="C2630201898",castId=201898,cooldownOnly=true,combat=true,talent=1,talentId=201898,id="Rebound / Shaman / Enhancement / Windsong CD"},
    {key="cd_215864",label="Rainfall CD",kind="cooldown",uid="C2630215864",castId=215864,cooldownOnly=true,combat=true,talent=4,talentId=215864,id="Rebound / Shaman / Enhancement / Rainfall CD"},
    {key="cd_197211",label="Fury of Air CD",kind="cooldown",uid="C2630197211",castId=197211,cooldownOnly=true,combat=true,talent=17,talentId=197211,id="Rebound / Shaman / Enhancement / Fury of Air CD"},
    {key="cd_197214",label="Sundering CD",kind="cooldown",uid="C2630197214",castId=197214,cooldownOnly=true,combat=true,talent=18,talentId=197214,id="Rebound / Shaman / Enhancement / Sundering CD"},
    {key="cd_114051",label="Ascendance CD",kind="cooldown",uid="C2630114051",castId=114051,cooldownOnly=true,combat=true,talent=19,talentId=114051,id="Rebound / Shaman / Enhancement / Ascendance CD"},
    {key="cd_188089",label="Earthen Spike CD",kind="cooldown",uid="C2630188089",castId=188089,cooldownOnly=true,combat=true,talent=21,talentId=188089,id="Rebound / Shaman / Enhancement / Earthen Spike CD"},
  }
}
ReboundAuraPackages[264] = {templateVersion=13,specId=264,specIndex=3,label="Shaman / Restoration",group={id="Rebound / Shaman / Restoration",uid="RB264Group1",key="SHAMAN.264"},summary="SHAMAN / RESTORATION - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Totem duration/placement, Cloudburst stored healing and per-player HoT details.\n\nGear/set interactions and live-client acceptance remain pending.",class="SHAMAN",
  trackers={
    {key="power_0",label="Mana",kind="resource",uid="P2640000000",castId=nil,powerType=0,x=0,y=38,id="Rebound / Shaman / Restoration / Mana"},
    {key="aura_53390",label="Tidal Waves",kind="buff",uid="B2640053390",castId=53390,auraId=53390,stacks=true,evidenceLine=2053,unit="player",id="Rebound / Shaman / Restoration / Tidal Waves (buff)"},
    {key="aura_61295",label="Riptide",kind="group_aura",uid="G2640061295",castId=61295,auraId=61295,stacks=false,evidenceLine=2054,unit="player",id="Rebound / Shaman / Restoration / Riptide (group_aura)"},
    {key="aura_73685",label="Unleash Life",kind="buff",uid="B2640073685",castId=73685,auraId=73685,stacks=false,evidenceLine=2055,unit="player",talent=2,talentId=73685,id="Rebound / Shaman / Restoration / Unleash Life (buff)"},
    {key="aura_114052",label="Ascendance",kind="buff",uid="B2640114052",castId=114052,auraId=114052,stacks=false,evidenceLine=2062,unit="player",talent=19,talentId=114052,id="Rebound / Shaman / Restoration / Ascendance (buff)"},
    {key="aura_216251",label="Undulation",kind="buff",uid="B2640216251",castId=216251,auraId=216251,stacks=false,evidenceLine=2075,unit="player",talent=1,talentId=200071,id="Rebound / Shaman / Restoration / Undulation (buff)"},
    {key="aura_207400",label="Ancestral Vigor",kind="group_aura",uid="G2640207400",castId=207400,auraId=207400,stacks=false,evidenceLine=2067,unit="target",talent=15,talentId=207401,id="Rebound / Shaman / Restoration / Ancestral Vigor (group_aura)"},
    {key="aura_108271",label="Astral Shift",kind="buff",uid="B2640108271",castId=108271,auraId=108271,stacks=false,evidenceLine=2060,unit="player",id="Rebound / Shaman / Restoration / Astral Shift (buff)"},
    {key="aura_79206",label="Spiritwalker's Grace",kind="buff",uid="B2640079206",castId=79206,auraId=79206,stacks=false,evidenceLine=2058,unit="player",id="Rebound / Shaman / Restoration / Spiritwalker's Grace (buff)"},
    {key="cd_57994",label="Wind Shear CD",kind="cooldown",uid="C2640057994",castId=57994,cooldownOnly=true,combat=true,id="Rebound / Shaman / Restoration / Wind Shear CD"},
    {key="cd_108271",label="Astral Shift CD",kind="cooldown",uid="C2640108271",castId=108271,cooldownOnly=true,combat=true,id="Rebound / Shaman / Restoration / Astral Shift CD"},
    {key="cd_61295",label="Riptide CD",kind="cooldown",uid="C2640061295",castId=61295,cooldownOnly=true,combat=true,id="Rebound / Shaman / Restoration / Riptide CD"},
    {key="cd_73920",label="Healing Rain CD",kind="cooldown",uid="C2640073920",castId=73920,cooldownOnly=true,combat=true,id="Rebound / Shaman / Restoration / Healing Rain CD"},
    {key="cd_5394",label="Healing Stream Totem CD",kind="cooldown",uid="C2640005394",castId=5394,cooldownOnly=true,combat=true,id="Rebound / Shaman / Restoration / Healing Stream Totem CD"},
    {key="cd_98008",label="Spirit Link Totem CD",kind="cooldown",uid="C2640098008",castId=98008,cooldownOnly=true,combat=true,id="Rebound / Shaman / Restoration / Spirit Link Totem CD"},
    {key="cd_108280",label="Healing Tide Totem CD",kind="cooldown",uid="C2640108280",castId=108280,cooldownOnly=true,combat=true,id="Rebound / Shaman / Restoration / Healing Tide Totem CD"},
    {key="cd_79206",label="Spiritwalker's Grace CD",kind="cooldown",uid="C2640079206",castId=79206,cooldownOnly=true,combat=true,id="Rebound / Shaman / Restoration / Spiritwalker's Grace CD"},
    {key="cd_207778",label="Gift of the Queen CD",kind="cooldown",uid="C2640207778",castId=207778,cooldownOnly=true,combat=true,id="Rebound / Shaman / Restoration / Gift of the Queen CD"},
    {key="cd_73685",label="Unleash Life CD",kind="cooldown",uid="C2640073685",castId=73685,cooldownOnly=true,combat=true,talent=2,talentId=73685,id="Rebound / Shaman / Restoration / Unleash Life CD"},
    {key="cd_108281",label="Ancestral Guidance CD",kind="cooldown",uid="C2640108281",castId=108281,cooldownOnly=true,combat=true,talent=11,talentId=108281,id="Rebound / Shaman / Restoration / Ancestral Guidance CD"},
    {key="cd_207399",label="Ancestral Protection Totem CD",kind="cooldown",uid="C2640207399",castId=207399,cooldownOnly=true,combat=true,talent=13,talentId=207399,id="Rebound / Shaman / Restoration / Ancestral Protection Totem CD"},
    {key="cd_198838",label="Earthen Shield Totem CD",kind="cooldown",uid="C2640198838",castId=198838,cooldownOnly=true,combat=true,talent=14,talentId=198838,id="Rebound / Shaman / Restoration / Earthen Shield Totem CD"},
    {key="cd_157153",label="Cloudburst Totem CD",kind="cooldown",uid="C2640157153",castId=157153,cooldownOnly=true,combat=true,talent=17,talentId=157153,id="Rebound / Shaman / Restoration / Cloudburst Totem CD"},
    {key="cd_114052",label="Ascendance CD",kind="cooldown",uid="C2640114052",castId=114052,cooldownOnly=true,combat=true,talent=19,talentId=114052,id="Rebound / Shaman / Restoration / Ascendance CD"},
    {key="cd_197995",label="Wellspring CD",kind="cooldown",uid="C2640197995",castId=197995,cooldownOnly=true,combat=true,talent=20,talentId=197995,id="Rebound / Shaman / Restoration / Wellspring CD"},
  }
}
ReboundAuraPackages[62] = {templateVersion=13,specId=62,specIndex=1,label="Mage / Arcane",group={id="Rebound / Mage / Arcane",uid="RB062Group1",key="MAGE.62"},summary="MAGE / ARCANE - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Burn/conserve phases, mana projection and Arcane Missiles channel clipping.\n\nGear/set interactions and live-client acceptance remain pending.",class="MAGE",
  trackers={
    {key="power_0",label="Mana",kind="resource",uid="P0620000000",castId=nil,powerType=0,x=0,y=38,id="Rebound / Mage / Arcane / Mana"},
    {key="power_16",label="Arcane Charges",kind="resource",uid="P0620000016",castId=nil,powerType=16,x=0,y=6,id="Rebound / Mage / Arcane / Arcane Charges"},
    {key="aura_79683",label="Arcane Missiles!",kind="buff",uid="B0620079683",castId=79683,auraId=79683,stacks=true,evidenceLine=2171,unit="player",id="Rebound / Mage / Arcane / Arcane Missiles! (buff)"},
    {key="aura_12042",label="Arcane Power",kind="buff",uid="B0620012042",castId=12042,auraId=12042,stacks=false,evidenceLine=2168,unit="player",id="Rebound / Mage / Arcane / Arcane Power (buff)"},
    {key="aura_205025",label="Presence of Mind",kind="buff",uid="B0620205025",castId=205025,auraId=205025,stacks=true,evidenceLine=2174,unit="player",id="Rebound / Mage / Arcane / Presence of Mind (buff)"},
    {key="aura_116267",label="Incanter's Flow",kind="buff",uid="B0620116267",castId=116267,auraId=116267,stacks=true,evidenceLine=2173,unit="player",talent=9,talentId=1463,id="Rebound / Mage / Arcane / Incanter's Flow (buff)"},
    {key="aura_210126",label="Arcane Familiar",kind="buff",uid="B0620210126",castId=210126,auraId=210126,stacks=false,evidenceLine=2175,unit="player",talent=1,talentId=205022,id="Rebound / Mage / Arcane / Arcane Familiar (buff)"},
    {key="aura_235450",label="Prismatic Barrier",kind="buff",uid="B0620235450",castId=235450,auraId=235450,stacks=false,evidenceLine=2177,unit="player",id="Rebound / Mage / Arcane / Prismatic Barrier (buff)"},
    {key="aura_114923",label="Nether Tempest",kind="debuff",uid="D0620114923",castId=114923,auraId=114923,stacks=false,evidenceLine=2190,unit="target",talent=16,talentId=114923,id="Rebound / Mage / Arcane / Nether Tempest (debuff)"},
    {key="aura_210134",label="Erosion",kind="debuff",uid="D0620210134",castId=210134,auraId=210134,stacks=true,evidenceLine=2191,unit="target",talent=18,talentId=205039,id="Rebound / Mage / Arcane / Erosion (debuff)"},
    {key="cd_2139",label="Counterspell CD",kind="cooldown",uid="C0620002139",castId=2139,cooldownOnly=true,combat=true,id="Rebound / Mage / Arcane / Counterspell CD"},
    {key="cd_45438",label="Ice Block CD",kind="cooldown",uid="C0620045438",castId=45438,cooldownOnly=true,combat=true,id="Rebound / Mage / Arcane / Ice Block CD"},
    {key="cd_44425",label="Arcane Barrage CD",kind="cooldown",uid="C0620044425",castId=44425,cooldownOnly=true,combat=true,id="Rebound / Mage / Arcane / Arcane Barrage CD"},
    {key="cd_110959",label="Greater Invisibility CD",kind="cooldown",uid="C0620110959",castId=110959,cooldownOnly=true,combat=true,id="Rebound / Mage / Arcane / Greater Invisibility CD"},
    {key="cd_12042",label="Arcane Power CD",kind="cooldown",uid="C0620012042",castId=12042,cooldownOnly=true,combat=true,id="Rebound / Mage / Arcane / Arcane Power CD"},
    {key="cd_12051",label="Evocation CD",kind="cooldown",uid="C0620012051",castId=12051,cooldownOnly=true,combat=true,id="Rebound / Mage / Arcane / Evocation CD"},
    {key="cd_205025",label="Presence of Mind CD",kind="cooldown",uid="C0620205025",castId=205025,cooldownOnly=true,combat=true,id="Rebound / Mage / Arcane / Presence of Mind CD"},
    {key="cd_224968",label="Mark of Aluneth CD",kind="cooldown",uid="C0620224968",castId=224968,cooldownOnly=true,combat=true,id="Rebound / Mage / Arcane / Mark of Aluneth CD"},
    {key="cd_55342",label="Mirror Image CD",kind="cooldown",uid="C0620055342",castId=55342,cooldownOnly=true,combat=true,talent=7,talentId=55342,id="Rebound / Mage / Arcane / Mirror Image CD"},
    {key="cd_116011",label="Rune of Power CD",kind="cooldown",uid="C0620116011",castId=116011,cooldownOnly=true,combat=true,talent=8,talentId=116011,id="Rebound / Mage / Arcane / Rune of Power CD"},
    {key="cd_157980",label="Supernova CD",kind="cooldown",uid="C0620157980",castId=157980,cooldownOnly=true,combat=true,talent=10,talentId=157980,id="Rebound / Mage / Arcane / Supernova CD"},
    {key="cd_205032",label="Charged Up CD",kind="cooldown",uid="C0620205032",castId=205032,cooldownOnly=true,combat=true,talent=11,talentId=205032,id="Rebound / Mage / Arcane / Charged Up CD"},
    {key="cd_114923",label="Nether Tempest CD",kind="cooldown",uid="C0620114923",castId=114923,cooldownOnly=true,combat=true,talent=16,talentId=114923,id="Rebound / Mage / Arcane / Nether Tempest CD"},
    {key="cd_153626",label="Arcane Orb CD",kind="cooldown",uid="C0620153626",castId=153626,cooldownOnly=true,combat=true,talent=21,talentId=153626,id="Rebound / Mage / Arcane / Arcane Orb CD"},
  }
}
ReboundAuraPackages[63] = {templateVersion=13,specId=63,specIndex=2,label="Mage / Fire",group={id="Rebound / Mage / Fire",uid="RB063Group1",key="MAGE.63"},summary="MAGE / FIRE - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Ignite spread strength, travel-time Heating Up conversion and combustion sequencing.\n\nGear/set interactions and live-client acceptance remain pending.",class="MAGE",
  trackers={
    {key="power_0",label="Mana",kind="resource",uid="P0630000000",castId=nil,powerType=0,x=0,y=38,id="Rebound / Mage / Fire / Mana"},
    {key="aura_48107",label="Heating Up",kind="buff",uid="B0630048107",castId=48107,auraId=48107,stacks=false,evidenceLine=2269,unit="player",id="Rebound / Mage / Fire / Heating Up (buff)"},
    {key="aura_48108",label="Hot Streak!",kind="buff",uid="B0630048108",castId=48108,auraId=48108,stacks=false,evidenceLine=2270,unit="player",id="Rebound / Mage / Fire / Hot Streak! (buff)"},
    {key="aura_190319",label="Combustion",kind="buff",uid="B0630190319",castId=190319,auraId=190319,stacks=false,evidenceLine=2273,unit="player",id="Rebound / Mage / Fire / Combustion (buff)"},
    {key="aura_157644",label="Enhanced Pyrotechnics",kind="buff",uid="B0630157644",castId=157644,auraId=157644,stacks=false,evidenceLine=2272,unit="player",id="Rebound / Mage / Fire / Enhanced Pyrotechnics (buff)"},
    {key="aura_194329",label="Pyretic Incantation",kind="buff",uid="B0630194329",castId=194329,auraId=194329,stacks=true,evidenceLine=2275,unit="player",id="Rebound / Mage / Fire / Pyretic Incantation (buff)"},
    {key="aura_116267",label="Incanter's Flow",kind="buff",uid="B0630116267",castId=116267,auraId=116267,stacks=true,evidenceLine=2271,unit="player",talent=9,talentId=1463,id="Rebound / Mage / Fire / Incanter's Flow (buff)"},
    {key="aura_235313",label="Blazing Barrier",kind="buff",uid="B0630235313",castId=235313,auraId=235313,stacks=false,evidenceLine=2277,unit="player",id="Rebound / Mage / Fire / Blazing Barrier (buff)"},
    {key="aura_12654",label="Ignite",kind="debuff",uid="D0630012654",castId=12654,auraId=12654,stacks=false,evidenceLine=2288,unit="target",id="Rebound / Mage / Fire / Ignite (debuff)"},
    {key="aura_217694",label="Living Bomb",kind="debuff",uid="D0630217694",castId=217694,auraId=217694,stacks=false,evidenceLine=2297,unit="target",talent=16,talentId=44457,id="Rebound / Mage / Fire / Living Bomb (debuff)"},
    {key="cd_2139",label="Counterspell CD",kind="cooldown",uid="C0630002139",castId=2139,cooldownOnly=true,combat=true,id="Rebound / Mage / Fire / Counterspell CD"},
    {key="cd_45438",label="Ice Block CD",kind="cooldown",uid="C0630045438",castId=45438,cooldownOnly=true,combat=true,id="Rebound / Mage / Fire / Ice Block CD"},
    {key="cd_108853",label="Fire Blast CD",kind="cooldown",uid="C0630108853",castId=108853,cooldownOnly=true,combat=true,id="Rebound / Mage / Fire / Fire Blast CD"},
    {key="cd_235313",label="Blazing Barrier CD",kind="cooldown",uid="C0630235313",castId=235313,cooldownOnly=true,combat=true,id="Rebound / Mage / Fire / Blazing Barrier CD"},
    {key="cd_190319",label="Combustion CD",kind="cooldown",uid="C0630190319",castId=190319,cooldownOnly=true,combat=true,id="Rebound / Mage / Fire / Combustion CD"},
    {key="cd_194466",label="Phoenix's Flames CD",kind="cooldown",uid="C0630194466",castId=194466,cooldownOnly=true,combat=true,id="Rebound / Mage / Fire / Phoenix's Flames CD"},
    {key="cd_55342",label="Mirror Image CD",kind="cooldown",uid="C0630055342",castId=55342,cooldownOnly=true,combat=true,talent=7,talentId=55342,id="Rebound / Mage / Fire / Mirror Image CD"},
    {key="cd_116011",label="Rune of Power CD",kind="cooldown",uid="C0630116011",castId=116011,cooldownOnly=true,combat=true,talent=8,talentId=116011,id="Rebound / Mage / Fire / Rune of Power CD"},
    {key="cd_44457",label="Living Bomb CD",kind="cooldown",uid="C0630044457",castId=44457,cooldownOnly=true,combat=true,talent=16,talentId=44457,id="Rebound / Mage / Fire / Living Bomb CD"},
    {key="cd_198929",label="Cinderstorm CD",kind="cooldown",uid="C0630198929",castId=198929,cooldownOnly=true,combat=true,talent=20,talentId=198929,id="Rebound / Mage / Fire / Cinderstorm CD"},
    {key="cd_153561",label="Meteor CD",kind="cooldown",uid="C0630153561",castId=153561,cooldownOnly=true,combat=true,talent=21,talentId=153561,id="Rebound / Mage / Fire / Meteor CD"},
  }
}
ReboundAuraPackages[64] = {templateVersion=13,specId=64,specIndex=3,label="Mage / Frost",group={id="Rebound / Mage / Frost",uid="RB064Group1",key="MAGE.64"},summary="MAGE / FROST - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Winter Chill projectile sequencing and Glacial Spike travel-time/snapshot logic.\n\nGear/set interactions and live-client acceptance remain pending.",class="MAGE",
  trackers={
    {key="power_0",label="Mana",kind="resource",uid="P0640000000",castId=nil,powerType=0,x=0,y=38,id="Rebound / Mage / Frost / Mana"},
    {key="aura_44544",label="Fingers of Frost",kind="buff",uid="B0640044544",castId=44544,auraId=44544,stacks=true,evidenceLine=2371,unit="player",id="Rebound / Mage / Frost / Fingers of Frost (buff)"},
    {key="aura_190446",label="Brainfreeze",kind="buff",uid="B0640190446",castId=190446,auraId=190446,stacks=false,evidenceLine=2375,unit="player",id="Rebound / Mage / Frost / Brainfreeze (buff)"},
    {key="aura_205473",label="Icicles",kind="buff",uid="B0640205473",castId=205473,auraId=205473,stacks=true,evidenceLine=2379,unit="player",id="Rebound / Mage / Frost / Icicles (buff)"},
    {key="aura_12472",label="Icy Veins",kind="buff",uid="B0640012472",castId=12472,auraId=12472,stacks=false,evidenceLine=2370,unit="player",id="Rebound / Mage / Frost / Icy Veins (buff)"},
    {key="aura_195418",label="Chain Reaction",kind="buff",uid="B0640195418",castId=195418,auraId=195418,stacks=true,evidenceLine=2377,unit="player",id="Rebound / Mage / Frost / Chain Reaction (buff)"},
    {key="aura_205766",label="Bone Chilling",kind="buff",uid="B0640205766",castId=205766,auraId=205766,stacks=true,evidenceLine=2380,unit="player",talent=3,talentId=205027,id="Rebound / Mage / Frost / Bone Chilling (buff)"},
    {key="aura_116267",label="Incanter's Flow",kind="buff",uid="B0640116267",castId=116267,auraId=116267,stacks=true,evidenceLine=2374,unit="player",talent=9,talentId=1463,id="Rebound / Mage / Frost / Incanter's Flow (buff)"},
    {key="aura_208166",label="Ray of Frost",kind="buff",uid="B0640208166",castId=208166,auraId=208166,stacks=false,evidenceLine=2381,unit="player",talent=1,talentId=205021,id="Rebound / Mage / Frost / Ray of Frost (buff)"},
    {key="aura_112948",label="Frost Bomb",kind="debuff",uid="D0640112948",castId=112948,auraId=112948,stacks=false,evidenceLine=2395,unit="target",talent=16,talentId=112948,id="Rebound / Mage / Frost / Frost Bomb (debuff)"},
    {key="cd_45438",label="Ice Block CD",kind="cooldown",uid="C0640045438",castId=45438,cooldownOnly=true,combat=true,id="Rebound / Mage / Frost / Ice Block CD"},
    {key="cd_84714",label="Frozen Orb CD",kind="cooldown",uid="C0640084714",castId=84714,cooldownOnly=true,combat=true,id="Rebound / Mage / Frost / Frozen Orb CD"},
    {key="cd_190356",label="Blizzard CD",kind="cooldown",uid="C0640190356",castId=190356,cooldownOnly=true,combat=true,id="Rebound / Mage / Frost / Blizzard CD"},
    {key="cd_235219",label="Cold Snap CD",kind="cooldown",uid="C0640235219",castId=235219,cooldownOnly=true,combat=true,id="Rebound / Mage / Frost / Cold Snap CD"},
    {key="cd_12472",label="Icy Veins CD",kind="cooldown",uid="C0640012472",castId=12472,cooldownOnly=true,combat=true,id="Rebound / Mage / Frost / Icy Veins CD"},
    {key="cd_214634",label="Ebonbolt CD",kind="cooldown",uid="C0640214634",castId=214634,cooldownOnly=true,combat=true,id="Rebound / Mage / Frost / Ebonbolt CD"},
    {key="cd_205021",label="Ray of Frost CD",kind="cooldown",uid="C0640205021",castId=205021,cooldownOnly=true,combat=true,talent=1,talentId=205021,id="Rebound / Mage / Frost / Ray of Frost CD"},
    {key="cd_55342",label="Mirror Image CD",kind="cooldown",uid="C0640055342",castId=55342,cooldownOnly=true,combat=true,talent=7,talentId=55342,id="Rebound / Mage / Frost / Mirror Image CD"},
    {key="cd_116011",label="Rune of Power CD",kind="cooldown",uid="C0640116011",castId=116011,cooldownOnly=true,combat=true,talent=8,talentId=116011,id="Rebound / Mage / Frost / Rune of Power CD"},
    {key="cd_157997",label="Ice Nova CD",kind="cooldown",uid="C0640157997",castId=157997,cooldownOnly=true,combat=true,talent=10,talentId=157997,id="Rebound / Mage / Frost / Ice Nova CD"},
    {key="cd_112948",label="Frost Bomb CD",kind="cooldown",uid="C0640112948",castId=112948,cooldownOnly=true,combat=true,talent=16,talentId=112948,id="Rebound / Mage / Frost / Frost Bomb CD"},
    {key="cd_199786",label="Glacial Spike CD",kind="cooldown",uid="C0640199786",castId=199786,cooldownOnly=true,combat=true,talent=20,talentId=199786,id="Rebound / Mage / Frost / Glacial Spike CD"},
    {key="cd_153595",label="Comet Storm CD",kind="cooldown",uid="C0640153595",castId=153595,cooldownOnly=true,combat=true,talent=21,talentId=153595,id="Rebound / Mage / Frost / Comet Storm CD"},
  }
}
ReboundAuraPackages[265] = {templateVersion=14,specId=265,specIndex=1,label="Warlock / Affliction",group={id="Rebound / Warlock / Affliction",uid="RB265Group1",key="WARLOCK.265"},summary="WARLOCK / AFFLICTION - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: All concurrent Unstable Affliction variants, multi-target DoTs, pandemic refresh and soul spending.\n\nGear/set interactions and live-client acceptance remain pending.\n\nPersonal maintenance buffs show remaining time or Missing between pulls without a target.",class="WARLOCK",
  trackers={
    {key="power_7",label="Soul Shards",kind="resource",uid="P2650000007",castId=nil,powerType=7,x=0,y=38,id="Rebound / Warlock / Affliction / Soul Shards"},
    {key="power_0",label="Mana",kind="resource",uid="P2650000000",castId=nil,powerType=0,x=0,y=6,id="Rebound / Warlock / Affliction / Mana"},
    {key="aura_980",label="Agony",kind="debuff",uid="D2650000980",castId=980,auraId=980,stacks=false,evidenceLine=2504,unit="target",missing=true,combat=true,id="Rebound / Warlock / Affliction / Agony (debuff)"},
    {key="aura_146739",label="Corruption",kind="debuff",uid="D2650146739",castId=146739,auraId=146739,stacks=false,evidenceLine=2515,unit="target",missing=true,combat=true,id="Rebound / Warlock / Affliction / Corruption (debuff)"},
    {key="aura_30108",label="Unstable Affliction",kind="debuff",uid="D2650030108",castId=30108,auraId=30108,stacks=false,evidenceLine=2510,unit="target",id="Rebound / Warlock / Affliction / Unstable Affliction (debuff)"},
    {key="aura_63106",label="Siphon Life",kind="debuff",uid="D2650063106",castId=63106,auraId=63106,stacks=false,evidenceLine=2512,unit="target",talent=20,talentId=63106,id="Rebound / Warlock / Affliction / Siphon Life (debuff)"},
    {key="aura_48181",label="Haunt",kind="debuff",uid="D2650048181",castId=48181,auraId=48181,stacks=false,evidenceLine=2511,unit="target",talent=1,talentId=48181,id="Rebound / Warlock / Affliction / Haunt (debuff)"},
    {key="aura_216695",label="Tormented Souls",kind="buff",uid="B2650216695",castId=216695,auraId=216695,stacks=true,evidenceLine=2494,unit="player",id="Rebound / Warlock / Affliction / Tormented Souls (buff)"},
    {key="aura_216708",label="Deadwind Harvester",kind="buff",uid="B2650216708",castId=216708,auraId=216708,stacks=false,evidenceLine=2495,unit="player",id="Rebound / Warlock / Affliction / Deadwind Harvester (buff)"},
    {key="aura_199646",label="Wrath of Consumption",kind="buff",uid="B2650199646",castId=199646,auraId=199646,stacks=true,evidenceLine=2493,unit="player",id="Rebound / Warlock / Affliction / Wrath of Consumption (buff)"},
    {key="aura_235156",label="Empowered Life Tap",kind="buff",uid="B2650235156",castId=235156,auraId=235156,stacks=false,evidenceLine=2496,unit="player",talent=6,talentId=235157,missing=true,id="Rebound / Warlock / Affliction / Empowered Life Tap (buff)"},
    {key="aura_196099",label="Demonic Power",kind="buff",uid="B2650196099",castId=196099,auraId=196099,stacks=false,evidenceLine=2491,unit="player",talent=18,talentId=108503,id="Rebound / Warlock / Affliction / Demonic Power (buff)"},
    {key="aura_104773",label="Unending Resolve",kind="buff",uid="B2650104773",castId=104773,auraId=104773,stacks=false,evidenceLine=2485,unit="player",id="Rebound / Warlock / Affliction / Unending Resolve (buff)"},
    {key="aura_108416",label="Dark Pact",kind="buff",uid="B2650108416",castId=108416,auraId=108416,stacks=false,evidenceLine=2487,unit="player",talent=15,talentId=108416,id="Rebound / Warlock / Affliction / Dark Pact (buff)"},
    {key="aura_196098",label="Soul Harvest",kind="buff",uid="B2650196098",castId=196098,auraId=196098,stacks=false,evidenceLine=2490,unit="player",talent=12,talentId=196098,id="Rebound / Warlock / Affliction / Soul Harvest (buff)"},
    {key="cd_216698",label="Reap Souls CD",kind="cooldown",uid="C2650216698",castId=216698,cooldownOnly=true,combat=true,id="Rebound / Warlock / Affliction / Reap Souls CD"},
    {key="cd_104773",label="Unending Resolve CD",kind="cooldown",uid="C2650104773",castId=104773,cooldownOnly=true,combat=true,id="Rebound / Warlock / Affliction / Unending Resolve CD"},
    {key="cd_698",label="Ritual of Summoning CD",kind="cooldown",uid="C2650000698",castId=698,cooldownOnly=true,combat=true,id="Rebound / Warlock / Affliction / Ritual of Summoning CD"},
    {key="cd_20707",label="Soulstone CD",kind="cooldown",uid="C2650020707",castId=20707,cooldownOnly=true,combat=true,id="Rebound / Warlock / Affliction / Soulstone CD"},
    {key="cd_29893",label="Create Soulwell CD",kind="cooldown",uid="C2650029893",castId=29893,cooldownOnly=true,combat=true,id="Rebound / Warlock / Affliction / Create Soulwell CD"},
    {key="cd_111771",label="Demonic Gateway CD",kind="cooldown",uid="C2650111771",castId=111771,cooldownOnly=true,combat=true,id="Rebound / Warlock / Affliction / Demonic Gateway CD"},
    {key="cd_18540",label="Summon Doomguard CD",kind="cooldown",uid="C2650018540",castId=18540,cooldownOnly=true,combat=true,talent=16,talentId=152107,id="Rebound / Warlock / Affliction / Summon Doomguard CD"},
    {key="cd_1122",label="Summon Infernal CD",kind="cooldown",uid="C2650001122",castId=1122,cooldownOnly=true,combat=true,talent=16,talentId=152107,id="Rebound / Warlock / Affliction / Summon Infernal CD"},
    {key="cd_48181",label="Haunt CD",kind="cooldown",uid="C2650048181",castId=48181,cooldownOnly=true,combat=true,talent=1,talentId=48181,id="Rebound / Warlock / Affliction / Haunt CD"},
    {key="cd_48018",label="Demonic Circle CD",kind="cooldown",uid="C2650048018",castId=48018,cooldownOnly=true,combat=true,talent=7,talentId=48018,id="Rebound / Warlock / Affliction / Demonic Circle CD"},
    {key="cd_6789",label="Mortal Coil CD",kind="cooldown",uid="C2650006789",castId=6789,cooldownOnly=true,combat=true,talent=8,talentId=6789,id="Rebound / Warlock / Affliction / Mortal Coil CD"},
    {key="cd_5484",label="Howl of Terror CD",kind="cooldown",uid="C2650005484",castId=5484,cooldownOnly=true,combat=true,talent=9,talentId=5484,id="Rebound / Warlock / Affliction / Howl of Terror CD"},
    {key="cd_205179",label="Phantom Singularity CD",kind="cooldown",uid="C2650205179",castId=205179,cooldownOnly=true,combat=true,talent=10,talentId=205179,id="Rebound / Warlock / Affliction / Phantom Singularity CD"},
    {key="cd_196098",label="Soul Harvest CD",kind="cooldown",uid="C2650196098",castId=196098,cooldownOnly=true,combat=true,talent=12,talentId=196098,id="Rebound / Warlock / Affliction / Soul Harvest CD"},
    {key="cd_111400",label="Burning Rush CD",kind="cooldown",uid="C2650111400",castId=111400,cooldownOnly=true,combat=true,talent=14,talentId=111400,id="Rebound / Warlock / Affliction / Burning Rush CD"},
    {key="cd_108416",label="Dark Pact CD",kind="cooldown",uid="C2650108416",castId=108416,cooldownOnly=true,combat=true,talent=15,talentId=108416,id="Rebound / Warlock / Affliction / Dark Pact CD"},
    {key="cd_111859",label="Grimoire: Imp CD",kind="cooldown",uid="C2650111859",castId=111859,cooldownOnly=true,combat=true,talent=17,talentId=108501,id="Rebound / Warlock / Affliction / Grimoire: Imp CD"},
    {key="cd_111895",label="Grimoire: Voidwalker CD",kind="cooldown",uid="C2650111895",castId=111895,cooldownOnly=true,combat=true,talent=17,talentId=108501,id="Rebound / Warlock / Affliction / Grimoire: Voidwalker CD"},
    {key="cd_111896",label="Grimoire: Succubus CD",kind="cooldown",uid="C2650111896",castId=111896,cooldownOnly=true,combat=true,talent=17,talentId=108501,id="Rebound / Warlock / Affliction / Grimoire: Succubus CD"},
    {key="cd_111897",label="Grimoire: Felhunter CD",kind="cooldown",uid="C2650111897",castId=111897,cooldownOnly=true,combat=true,talent=17,talentId=108501,id="Rebound / Warlock / Affliction / Grimoire: Felhunter CD"},
    {key="cd_108503",label="Grimoire of Sacrifice CD",kind="cooldown",uid="C2650108503",castId=108503,cooldownOnly=true,combat=true,talent=18,talentId=108503,id="Rebound / Warlock / Affliction / Grimoire of Sacrifice CD"},
    {key="cd_63106",label="Siphon Life CD",kind="cooldown",uid="C2650063106",castId=63106,cooldownOnly=true,combat=true,talent=20,talentId=63106,id="Rebound / Warlock / Affliction / Siphon Life CD"},
  }
}
ReboundAuraPackages[266] = {templateVersion=13,specId=266,specIndex=2,label="Warlock / Demonology",group={id="Rebound / Warlock / Demonology",uid="RB266Group1",key="WARLOCK.266"},summary="WARLOCK / DEMONOLOGY - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Active demon census, Demonic Empowerment coverage and summon/guardian expiry.\n\nGear/set interactions and live-client acceptance remain pending.",class="WARLOCK",
  trackers={
    {key="power_7",label="Soul Shards",kind="resource",uid="P2660000007",castId=nil,powerType=7,x=0,y=38,id="Rebound / Warlock / Demonology / Soul Shards"},
    {key="power_0",label="Mana",kind="resource",uid="P2660000000",castId=nil,powerType=0,x=0,y=6,id="Rebound / Warlock / Demonology / Mana"},
    {key="aura_205146",label="Demonic Calling",kind="buff",uid="B2660205146",castId=205146,auraId=205146,stacks=false,evidenceLine=2607,unit="player",talent=3,talentId=205145,id="Rebound / Warlock / Demonology / Demonic Calling (buff)"},
    {key="aura_196606",label="Shadowy Inspiration",kind="buff",uid="B2660196606",castId=196606,auraId=196606,stacks=false,evidenceLine=2605,unit="player",talent=1,talentId=196269,id="Rebound / Warlock / Demonology / Shadowy Inspiration (buff)"},
    {key="aura_171982",label="Demonic Synergy",kind="buff",uid="B2660171982",castId=171982,auraId=171982,stacks=false,evidenceLine=2602,unit="player",talent=18,talentId=171975,id="Rebound / Warlock / Demonology / Demonic Synergy (buff)"},
    {key="aura_603",label="Doom",kind="debuff",uid="D2660000603",castId=603,auraId=603,stacks=false,evidenceLine=2615,unit="target",missing=true,combat=true,id="Rebound / Warlock / Demonology / Doom (debuff)"},
    {key="aura_205181",label="Shadowflame",kind="debuff",uid="D2660205181",castId=205181,auraId=205181,stacks=false,evidenceLine=2627,unit="target",talent=2,talentId=205181,id="Rebound / Warlock / Demonology / Shadowflame (debuff)"},
    {key="aura_104773",label="Unending Resolve",kind="buff",uid="B2660104773",castId=104773,auraId=104773,stacks=false,evidenceLine=2597,unit="player",id="Rebound / Warlock / Demonology / Unending Resolve (buff)"},
    {key="aura_108416",label="Dark Pact",kind="buff",uid="B2660108416",castId=108416,auraId=108416,stacks=false,evidenceLine=2599,unit="player",talent=15,talentId=108416,id="Rebound / Warlock / Demonology / Dark Pact (buff)"},
    {key="aura_196098",label="Soul Harvest",kind="buff",uid="B2660196098",castId=196098,auraId=196098,stacks=false,evidenceLine=2604,unit="player",talent=12,talentId=196098,id="Rebound / Warlock / Demonology / Soul Harvest (buff)"},
    {key="cd_104773",label="Unending Resolve CD",kind="cooldown",uid="C2660104773",castId=104773,cooldownOnly=true,combat=true,id="Rebound / Warlock / Demonology / Unending Resolve CD"},
    {key="cd_20707",label="Soulstone CD",kind="cooldown",uid="C2660020707",castId=20707,cooldownOnly=true,combat=true,id="Rebound / Warlock / Demonology / Soulstone CD"},
    {key="cd_104316",label="Call Dreadstalkers CD",kind="cooldown",uid="C2660104316",castId=104316,cooldownOnly=true,combat=true,id="Rebound / Warlock / Demonology / Call Dreadstalkers CD"},
    {key="cd_211714",label="Thal'kiel's Consumption CD",kind="cooldown",uid="C2660211714",castId=211714,cooldownOnly=true,combat=true,id="Rebound / Warlock / Demonology / Thal'kiel's Consumption CD"},
    {key="cd_205181",label="Shadowflame CD",kind="cooldown",uid="C2660205181",castId=205181,cooldownOnly=true,combat=true,talent=2,talentId=205181,id="Rebound / Warlock / Demonology / Shadowflame CD"},
    {key="cd_196277",label="Implosion CD",kind="cooldown",uid="C2660196277",castId=196277,cooldownOnly=true,combat=true,talent=6,talentId=196277,id="Rebound / Warlock / Demonology / Implosion CD"},
    {key="cd_48018",label="Demonic Circle CD",kind="cooldown",uid="C2660048018",castId=48018,cooldownOnly=true,combat=true,talent=7,talentId=48018,id="Rebound / Warlock / Demonology / Demonic Circle CD"},
    {key="cd_6789",label="Mortal Coil CD",kind="cooldown",uid="C2660006789",castId=6789,cooldownOnly=true,combat=true,talent=8,talentId=6789,id="Rebound / Warlock / Demonology / Mortal Coil CD"},
    {key="cd_30283",label="Shadowfury CD",kind="cooldown",uid="C2660030283",castId=30283,cooldownOnly=true,combat=true,talent=9,talentId=30283,id="Rebound / Warlock / Demonology / Shadowfury CD"},
    {key="cd_196098",label="Soul Harvest CD",kind="cooldown",uid="C2660196098",castId=196098,cooldownOnly=true,combat=true,talent=12,talentId=196098,id="Rebound / Warlock / Demonology / Soul Harvest CD"},
    {key="cd_111400",label="Burning Rush CD",kind="cooldown",uid="C2660111400",castId=111400,cooldownOnly=true,combat=true,talent=14,talentId=111400,id="Rebound / Warlock / Demonology / Burning Rush CD"},
    {key="cd_108416",label="Dark Pact CD",kind="cooldown",uid="C2660108416",castId=108416,cooldownOnly=true,combat=true,talent=15,talentId=108416,id="Rebound / Warlock / Demonology / Dark Pact CD"},
    {key="cd_111859",label="Grimoire: Imp CD",kind="cooldown",uid="C2660111859",castId=111859,cooldownOnly=true,combat=true,talent=17,talentId=108501,id="Rebound / Warlock / Demonology / Grimoire: Imp CD"},
    {key="cd_111895",label="Grimoire: Voidwalker CD",kind="cooldown",uid="C2660111895",castId=111895,cooldownOnly=true,combat=true,talent=17,talentId=108501,id="Rebound / Warlock / Demonology / Grimoire: Voidwalker CD"},
    {key="cd_111896",label="Grimoire: Succubus CD",kind="cooldown",uid="C2660111896",castId=111896,cooldownOnly=true,combat=true,talent=17,talentId=108501,id="Rebound / Warlock / Demonology / Grimoire: Succubus CD"},
    {key="cd_111897",label="Grimoire: Felhunter CD",kind="cooldown",uid="C2660111897",castId=111897,cooldownOnly=true,combat=true,talent=17,talentId=108501,id="Rebound / Warlock / Demonology / Grimoire: Felhunter CD"},
    {key="cd_111898",label="Grimoire: Felguard CD",kind="cooldown",uid="C2660111898",castId=111898,cooldownOnly=true,combat=true,talent=17,talentId=108501,id="Rebound / Warlock / Demonology / Grimoire: Felguard CD"},
    {key="cd_205180",label="Summon Darkglare CD",kind="cooldown",uid="C2660205180",castId=205180,cooldownOnly=true,combat=true,talent=19,talentId=205180,id="Rebound / Warlock / Demonology / Summon Darkglare CD"},
    {key="cd_157695",label="Demonbolt CD",kind="cooldown",uid="C2660157695",castId=157695,cooldownOnly=true,combat=true,talent=20,talentId=157695,id="Rebound / Warlock / Demonology / Demonbolt CD"},
  }
}
ReboundAuraPackages[268] = {templateVersion=14,specId=268,specIndex=1,label="Monk / Brewmaster",group={id="Rebound / Monk / Brewmaster",uid="RB268Group1",key="MONK.268"},summary="MONK / BREWMASTER - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Icon swipes without countdown text with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Purify efficiency/recent-damage prediction and Gift of the Ox orb counts.\n\nGear/set interactions and live-client acceptance remain pending.",class="MONK",
  trackers={
    {key="power_3",label="Energy",kind="resource",uid="P2680000003",castId=nil,powerType=3,x=0,y=38,id="Rebound / Monk / Brewmaster / Energy"},
    {key="power_99",label="Stagger / max health",kind="resource",uid="P2680000099",castId=nil,powerType=99,x=0,y=6,id="Rebound / Monk / Brewmaster / Stagger / max health"},
    {key="aura_215479",label="Ironskin Brew",kind="buff",uid="B2680215479",castId=215479,auraId=215479,stacks=false,evidenceLine=2831,unit="player",id="Rebound / Monk / Brewmaster / Ironskin Brew (buff)"},
    {key="aura_195630",label="Elusive Brawler",kind="buff",uid="B2680195630",castId=195630,auraId=195630,stacks=true,evidenceLine=2825,unit="player",id="Rebound / Monk / Brewmaster / Elusive Brawler (buff)"},
    {key="aura_228563",label="Blackout Combo",kind="buff",uid="B2680228563",castId=228563,auraId=228563,stacks=false,evidenceLine=2832,unit="player",talent=20,talentId=196736,id="Rebound / Monk / Brewmaster / Blackout Combo (buff)"},
    {key="aura_196739",label="Elusive Dance",kind="buff",uid="B2680196739",castId=196739,auraId=196739,stacks=false,evidenceLine=2827,unit="player",talent=19,talentId=196738,id="Rebound / Monk / Brewmaster / Elusive Dance (buff)"},
    {key="aura_120954",label="Fortifying Brew",kind="buff",uid="B2680120954",castId=120954,auraId=120954,stacks=false,evidenceLine=2823,unit="player",id="Rebound / Monk / Brewmaster / Fortifying Brew (buff)"},
    {key="aura_122278",label="Dampen Harm",kind="buff",uid="B2680122278",castId=122278,auraId=122278,stacks=false,evidenceLine=2824,unit="player",talent=15,talentId=122278,id="Rebound / Monk / Brewmaster / Dampen Harm (buff)"},
    {key="aura_123725",label="Breath of Fire",kind="debuff",uid="D2680123725",castId=123725,auraId=123725,stacks=false,evidenceLine=2845,unit="target",id="Rebound / Monk / Brewmaster / Breath of Fire (debuff)"},
    {key="aura_214373",label="Brew-Stache",kind="buff",uid="B2680214373",castId=214373,auraId=214373,stacks=false,evidenceLine=2830,unit="player",id="Rebound / Monk / Brewmaster / Brew-Stache (buff)"},
    {key="cd_115546",label="Provoke CD",kind="cooldown",uid="C2680115546",castId=115546,cooldownOnly=true,combat=true,id="Rebound / Monk / Brewmaster / Provoke CD"},
    {key="cd_121253",label="Keg Smash CD",kind="cooldown",uid="C2680121253",castId=121253,cooldownOnly=true,combat=true,id="Rebound / Monk / Brewmaster / Keg Smash CD"},
    {key="cd_205523",label="Blackout Strike CD",kind="cooldown",uid="C2680205523",castId=205523,cooldownOnly=true,combat=true,id="Rebound / Monk / Brewmaster / Blackout Strike CD"},
    {key="cd_115181",label="Breath of Fire CD",kind="cooldown",uid="C2680115181",castId=115181,cooldownOnly=true,combat=true,id="Rebound / Monk / Brewmaster / Breath of Fire CD"},
    {key="cd_115308",label="Ironskin Brew CD",kind="cooldown",uid="C2680115308",castId=115308,cooldownOnly=true,combat=true,id="Rebound / Monk / Brewmaster / Ironskin Brew CD"},
    {key="cd_119582",label="Purifying Brew CD",kind="cooldown",uid="C2680119582",castId=119582,cooldownOnly=true,combat=true,id="Rebound / Monk / Brewmaster / Purifying Brew CD"},
    {key="cd_115203",label="Fortifying Brew CD",kind="cooldown",uid="C2680115203",castId=115203,cooldownOnly=true,combat=true,id="Rebound / Monk / Brewmaster / Fortifying Brew CD"},
    {key="cd_115176",label="Zen Meditation CD",kind="cooldown",uid="C2680115176",castId=115176,cooldownOnly=true,combat=true,id="Rebound / Monk / Brewmaster / Zen Meditation CD"},
    {key="cd_116705",label="Spear Hand Strike CD",kind="cooldown",uid="C2680116705",castId=116705,cooldownOnly=true,combat=true,id="Rebound / Monk / Brewmaster / Spear Hand Strike CD"},
    {key="cd_214326",label="Exploding Keg CD",kind="cooldown",uid="C2680214326",castId=214326,cooldownOnly=true,combat=true,id="Rebound / Monk / Brewmaster / Exploding Keg CD"},
    {key="cd_123986",label="Chi Burst CD",kind="cooldown",uid="C2680123986",castId=123986,cooldownOnly=true,combat=true,talent=1,talentId=123986,id="Rebound / Monk / Brewmaster / Chi Burst CD"},
    {key="cd_115098",label="Chi Wave CD",kind="cooldown",uid="C2680115098",castId=115098,cooldownOnly=true,combat=true,talent=3,talentId=115098,id="Rebound / Monk / Brewmaster / Chi Wave CD"},
    {key="cd_115399",label="Black Ox Brew CD",kind="cooldown",uid="C2680115399",castId=115399,cooldownOnly=true,combat=true,talent=8,talentId=115399,id="Rebound / Monk / Brewmaster / Black Ox Brew CD"},
    {key="cd_122281",label="Healing Elixir CD",kind="cooldown",uid="C2680122281",castId=122281,cooldownOnly=true,combat=true,talent=13,talentId=122281,id="Rebound / Monk / Brewmaster / Healing Elixir CD"},
    {key="cd_122278",label="Dampen Harm CD",kind="cooldown",uid="C2680122278",castId=122278,cooldownOnly=true,combat=true,talent=15,talentId=122278,id="Rebound / Monk / Brewmaster / Dampen Harm CD"},
    {key="cd_116847",label="Rushing Jade Wind CD",kind="cooldown",uid="C2680116847",castId=116847,cooldownOnly=true,combat=true,talent=16,talentId=116847,id="Rebound / Monk / Brewmaster / Rushing Jade Wind CD"},
    {key="cd_132578",label="Invoke Niuzao, the Black Ox CD",kind="cooldown",uid="C2680132578",castId=132578,cooldownOnly=true,combat=true,talent=17,talentId=132578,id="Rebound / Monk / Brewmaster / Invoke Niuzao, the Black Ox CD"},
  }
}
ReboundAuraPackages[270] = {templateVersion=14,specId=270,specIndex=2,label="Monk / Mistweaver",group={id="Rebound / Monk / Mistweaver",uid="RB270Group1",key="MONK.270"},summary="MONK / MISTWEAVER - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Icon swipes without countdown text with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Sheilun cloud counts, channel interaction and per-player Essence Font details.\n\nGear/set interactions and live-client acceptance remain pending.",class="MONK",
  trackers={
    {key="power_0",label="Mana",kind="resource",uid="P2700000000",castId=nil,powerType=0,x=0,y=38,id="Rebound / Monk / Mistweaver / Mana"},
    {key="aura_116680",label="Thunder Focus Tea",kind="buff",uid="B2700116680",castId=116680,auraId=116680,stacks=false,evidenceLine=2944,unit="player",id="Rebound / Monk / Mistweaver / Thunder Focus Tea (buff)"},
    {key="aura_197206",label="Uplifting Trance",kind="buff",uid="B2700197206",castId=197206,auraId=197206,stacks=false,evidenceLine=2955,unit="player",id="Rebound / Monk / Mistweaver / Uplifting Trance (buff)"},
    {key="aura_202090",label="Teachings of the Monastery",kind="buff",uid="B2700202090",castId=202090,auraId=202090,stacks=true,evidenceLine=2963,unit="player",id="Rebound / Monk / Mistweaver / Teachings of the Monastery (buff)"},
    {key="aura_197916",label="Lifecycles (Vivify)",kind="buff",uid="B2700197916",castId=197916,auraId=197916,stacks=false,evidenceLine=2957,unit="player",talent=7,talentId=197915,id="Rebound / Monk / Mistweaver / Lifecycles (Vivify) (buff)"},
    {key="aura_197919",label="Lifecycles (Enveloping Mist)",kind="buff",uid="B2700197919",castId=197919,auraId=197919,stacks=false,evidenceLine=2958,unit="player",talent=7,talentId=197915,id="Rebound / Monk / Mistweaver / Lifecycles (Enveloping Mist) (buff)"},
    {key="aura_197908",label="Mana Tea",kind="buff",uid="B2700197908",castId=197908,auraId=197908,stacks=false,evidenceLine=2956,unit="player",talent=19,talentId=197908,id="Rebound / Monk / Mistweaver / Mana Tea (buff)"},
    {key="aura_119611",label="Renewing Mist",kind="group_aura",uid="G2700119611",castId=119611,auraId=119611,stacks=false,evidenceLine=2949,unit="player",id="Rebound / Monk / Mistweaver / Renewing Mist (group_aura)"},
    {key="aura_124682",label="Enveloping Mist",kind="group_aura",uid="G2700124682",castId=124682,auraId=124682,stacks=false,evidenceLine=2952,unit="player",id="Rebound / Monk / Mistweaver / Enveloping Mist (group_aura)"},
    {key="aura_191840",label="Essence Font",kind="group_aura",uid="G2700191840",castId=191840,auraId=191840,stacks=false,evidenceLine=2953,unit="player",id="Rebound / Monk / Mistweaver / Essence Font (group_aura)"},
    {key="aura_116849",label="Life Cocoon",kind="group_aura",uid="G2700116849",castId=116849,auraId=116849,stacks=false,evidenceLine=2947,unit="group",id="Rebound / Monk / Mistweaver / Life Cocoon (group_aura)"},
    {key="cd_115151",label="Renewing Mist CD",kind="cooldown",uid="C2700115151",castId=115151,cooldownOnly=true,combat=true,id="Rebound / Monk / Mistweaver / Renewing Mist CD"},
    {key="cd_191837",label="Essence Font CD",kind="cooldown",uid="C2700191837",castId=191837,cooldownOnly=true,combat=true,id="Rebound / Monk / Mistweaver / Essence Font CD"},
    {key="cd_100784",label="Blackout Kick CD",kind="cooldown",uid="C2700100784",castId=100784,cooldownOnly=true,combat=true,id="Rebound / Monk / Mistweaver / Blackout Kick CD"},
    {key="cd_107428",label="Rising Sun Kick CD",kind="cooldown",uid="C2700107428",castId=107428,cooldownOnly=true,combat=true,id="Rebound / Monk / Mistweaver / Rising Sun Kick CD"},
    {key="cd_116849",label="Life Cocoon CD",kind="cooldown",uid="C2700116849",castId=116849,cooldownOnly=true,combat=true,id="Rebound / Monk / Mistweaver / Life Cocoon CD"},
    {key="cd_116680",label="Thunder Focus Tea CD",kind="cooldown",uid="C2700116680",castId=116680,cooldownOnly=true,combat=true,id="Rebound / Monk / Mistweaver / Thunder Focus Tea CD"},
    {key="cd_115310",label="Revival CD",kind="cooldown",uid="C2700115310",castId=115310,cooldownOnly=true,combat=true,id="Rebound / Monk / Mistweaver / Revival CD"},
    {key="cd_205406",label="Sheilun's Gift CD",kind="cooldown",uid="C2700205406",castId=205406,cooldownOnly=true,combat=true,id="Rebound / Monk / Mistweaver / Sheilun's Gift CD"},
    {key="cd_123986",label="Chi Burst CD",kind="cooldown",uid="C2700123986",castId=123986,cooldownOnly=true,combat=true,talent=1,talentId=123986,id="Rebound / Monk / Mistweaver / Chi Burst CD"},
    {key="cd_124081",label="Zen Pulse CD",kind="cooldown",uid="C2700124081",castId=124081,cooldownOnly=true,combat=true,talent=2,talentId=124081,id="Rebound / Monk / Mistweaver / Zen Pulse CD"},
    {key="cd_115098",label="Chi Wave CD",kind="cooldown",uid="C2700115098",castId=115098,cooldownOnly=true,combat=true,talent=3,talentId=115098,id="Rebound / Monk / Mistweaver / Chi Wave CD"},
    {key="cd_122281",label="Healing Elixir CD",kind="cooldown",uid="C2700122281",castId=122281,cooldownOnly=true,combat=true,talent=13,talentId=122281,id="Rebound / Monk / Mistweaver / Healing Elixir CD"},
    {key="cd_122783",label="Diffuse Magic CD",kind="cooldown",uid="C2700122783",castId=122783,cooldownOnly=true,combat=true,talent=14,talentId=122783,id="Rebound / Monk / Mistweaver / Diffuse Magic CD"},
    {key="cd_122278",label="Dampen Harm CD",kind="cooldown",uid="C2700122278",castId=122278,cooldownOnly=true,combat=true,talent=15,talentId=122278,id="Rebound / Monk / Mistweaver / Dampen Harm CD"},
    {key="cd_196725",label="Refreshing Jade Wind CD",kind="cooldown",uid="C2700196725",castId=196725,cooldownOnly=true,combat=true,talent=16,talentId=196725,id="Rebound / Monk / Mistweaver / Refreshing Jade Wind CD"},
    {key="cd_198664",label="Invoke Chi-Ji, the Red Crane CD",kind="cooldown",uid="C2700198664",castId=198664,cooldownOnly=true,combat=true,talent=17,talentId=198664,id="Rebound / Monk / Mistweaver / Invoke Chi-Ji, the Red Crane CD"},
    {key="cd_197908",label="Mana Tea CD",kind="cooldown",uid="C2700197908",castId=197908,cooldownOnly=true,combat=true,talent=19,talentId=197908,id="Rebound / Monk / Mistweaver / Mana Tea CD"},
  }
}
ReboundAuraPackages[102] = {templateVersion=13,specId=102,specIndex=1,label="Druid / Balance",group={id="Rebound / Druid / Balance",uid="RB102Group1",key="DRUID.102"},summary="DRUID / BALANCE - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Empowerment spending, moon phase and multi-target DoT refresh advice.\n\nGear/set interactions and live-client acceptance remain pending.",class="DRUID",
  trackers={
    {key="power_8",label="Astral Power",kind="resource",uid="P1020000008",castId=nil,powerType=8,x=0,y=38,id="Rebound / Druid / Balance / Astral Power"},
    {key="aura_164545",label="Solar Empowerment",kind="buff",uid="B1020164545",castId=164545,auraId=164545,stacks=true,evidenceLine=3197,unit="player",id="Rebound / Druid / Balance / Solar Empowerment (buff)"},
    {key="aura_164547",label="Lunar Empowerment",kind="buff",uid="B1020164547",castId=164547,auraId=164547,stacks=true,evidenceLine=3198,unit="player",id="Rebound / Druid / Balance / Lunar Empowerment (buff)"},
    {key="aura_164812",label="Moonfire",kind="debuff",uid="D1020164812",castId=164812,auraId=164812,stacks=false,evidenceLine=3222,unit="target",missing=true,combat=true,id="Rebound / Druid / Balance / Moonfire (debuff)"},
    {key="aura_164815",label="Sunfire",kind="debuff",uid="D1020164815",castId=164815,auraId=164815,stacks=false,evidenceLine=3223,unit="target",missing=true,combat=true,id="Rebound / Druid / Balance / Sunfire (debuff)"},
    {key="aura_194223",label="Celestial Alignment",kind="buff",uid="B1020194223",castId=194223,auraId=194223,stacks=false,evidenceLine=3201,unit="player",id="Rebound / Druid / Balance / Celestial Alignment (buff)"},
    {key="aura_102560",label="Incarnation: Chosen of Elune",kind="buff",uid="B1020102560",castId=102560,auraId=102560,stacks=false,evidenceLine=3194,unit="player",talent=14,talentId=102560,id="Rebound / Druid / Balance / Incarnation: Chosen of Elune (buff)"},
    {key="aura_202425",label="Warrior of Elune",kind="buff",uid="B1020202425",castId=202425,auraId=202425,stacks=false,evidenceLine=3202,unit="player",talent=2,talentId=202425,id="Rebound / Druid / Balance / Warrior of Elune (buff)"},
    {key="aura_202347",label="Stellar Flare",kind="debuff",uid="D1020202347",castId=202347,auraId=202347,stacks=false,evidenceLine=3225,unit="target",talent=15,talentId=202347,id="Rebound / Druid / Balance / Stellar Flare (debuff)"},
    {key="aura_191034",label="Starfall",kind="buff",uid="B1020191034",castId=191034,auraId=191034,stacks=false,evidenceLine=3199,unit="player",id="Rebound / Druid / Balance / Starfall (buff)"},
    {key="aura_202737",label="Blessing of Elune",kind="buff",uid="B1020202737",castId=202737,auraId=202737,stacks=false,evidenceLine=3204,unit="player",talent=18,talentId=202360,id="Rebound / Druid / Balance / Blessing of Elune (buff)"},
    {key="aura_202739",label="Blessing of An'she",kind="buff",uid="B1020202739",castId=202739,auraId=202739,stacks=false,evidenceLine=3205,unit="player",talent=18,talentId=202360,id="Rebound / Druid / Balance / Blessing of An'she (buff)"},
    {key="cd_20484",label="Rebirth CD",kind="cooldown",uid="C1020020484",castId=20484,cooldownOnly=true,combat=true,id="Rebound / Druid / Balance / Rebirth CD"},
    {key="cd_22812",label="Barkskin CD",kind="cooldown",uid="C1020022812",castId=22812,cooldownOnly=true,combat=true,id="Rebound / Druid / Balance / Barkskin CD"},
    {key="cd_78675",label="Solar Beam CD",kind="cooldown",uid="C1020078675",castId=78675,cooldownOnly=true,combat=true,id="Rebound / Druid / Balance / Solar Beam CD"},
    {key="cd_194223",label="Celestial Alignment CD",kind="cooldown",uid="C1020194223",castId=194223,cooldownOnly=true,combat=true,id="Rebound / Druid / Balance / Celestial Alignment CD"},
    {key="cd_202767",label="New Moon CD",kind="cooldown",uid="C1020202767",castId=202767,cooldownOnly=true,combat=true,id="Rebound / Druid / Balance / New Moon CD"},
    {key="cd_205636",label="Force of Nature CD",kind="cooldown",uid="C1020205636",castId=205636,cooldownOnly=true,combat=true,talent=1,talentId=205636,id="Rebound / Druid / Balance / Force of Nature CD"},
    {key="cd_202425",label="Warrior of Elune CD",kind="cooldown",uid="C1020202425",castId=202425,cooldownOnly=true,combat=true,talent=2,talentId=202425,id="Rebound / Druid / Balance / Warrior of Elune CD"},
    {key="cd_108238",label="Renewal CD",kind="cooldown",uid="C1020108238",castId=108238,cooldownOnly=true,combat=true,talent=4,talentId=108238,id="Rebound / Druid / Balance / Renewal CD"},
    {key="cd_102560",label="Incarnation: Chosen of Elune CD",kind="cooldown",uid="C1020102560",castId=102560,cooldownOnly=true,combat=true,talent=14,talentId=102560,id="Rebound / Druid / Balance / Incarnation: Chosen of Elune CD"},
    {key="cd_202347",label="Stellar Flare CD",kind="cooldown",uid="C1020202347",castId=202347,cooldownOnly=true,combat=true,talent=15,talentId=202347,id="Rebound / Druid / Balance / Stellar Flare CD"},
    {key="cd_202359",label="Astral Communion CD",kind="cooldown",uid="C1020202359",castId=202359,cooldownOnly=true,combat=true,talent=17,talentId=202359,id="Rebound / Druid / Balance / Astral Communion CD"},
    {key="cd_202770",label="Fury of Elune CD",kind="cooldown",uid="C1020202770",castId=202770,cooldownOnly=true,combat=true,talent=19,talentId=202770,id="Rebound / Druid / Balance / Fury of Elune CD"},
  }
}
ReboundAuraPackages[103] = {templateVersion=13,specId=103,specIndex=2,label="Druid / Feral",group={id="Rebound / Druid / Feral",uid="RB103Group1",key="DRUID.103"},summary="DRUID / FERAL - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Bleed snapshot strength, pandemic refresh and Bloodtalons consumption planning.\n\nGear/set interactions and live-client acceptance remain pending.",class="DRUID",
  trackers={
    {key="power_3",label="Energy",kind="resource",uid="P1030000003",castId=nil,powerType=3,x=0,y=38,id="Rebound / Druid / Feral / Energy"},
    {key="power_4",label="Combo Points",kind="resource",uid="P1030000004",castId=nil,powerType=4,x=0,y=6,id="Rebound / Druid / Feral / Combo Points"},
    {key="aura_1079",label="Rip",kind="debuff",uid="D1030001079",castId=1079,auraId=1079,stacks=false,evidenceLine=3337,unit="target",missing=true,combat=true,id="Rebound / Druid / Feral / Rip (debuff)"},
    {key="aura_155722",label="Rake",kind="debuff",uid="D1030155722",castId=155722,auraId=155722,stacks=false,evidenceLine=3346,unit="target",missing=true,combat=true,id="Rebound / Druid / Feral / Rake (debuff)"},
    {key="aura_106830",label="Thrash",kind="debuff",uid="D1030106830",castId=106830,auraId=106830,stacks=false,evidenceLine=3344,unit="target",id="Rebound / Druid / Feral / Thrash (debuff)"},
    {key="aura_5217",label="Tiger's Fury",kind="buff",uid="B1030005217",castId=5217,auraId=5217,stacks=false,evidenceLine=3308,unit="player",id="Rebound / Druid / Feral / Tiger's Fury (buff)"},
    {key="aura_52610",label="Savage Roar",kind="buff",uid="B1030052610",castId=52610,auraId=52610,stacks=false,evidenceLine=3311,unit="player",talent=18,talentId=52610,id="Rebound / Druid / Feral / Savage Roar (buff)"},
    {key="aura_145152",label="Bloodtalons",kind="buff",uid="B1030145152",castId=145152,auraId=145152,stacks=true,evidenceLine=3320,unit="player",talent=20,talentId=155672,id="Rebound / Druid / Feral / Bloodtalons (buff)"},
    {key="aura_69369",label="Predatory Swiftness",kind="buff",uid="B1030069369",castId=69369,auraId=69369,stacks=false,evidenceLine=3313,unit="player",id="Rebound / Druid / Feral / Predatory Swiftness (buff)"},
    {key="aura_135700",label="Clearcasting",kind="buff",uid="B1030135700",castId=135700,auraId=135700,stacks=false,evidenceLine=3318,unit="player",id="Rebound / Druid / Feral / Clearcasting (buff)"},
    {key="aura_106951",label="Berserk",kind="buff",uid="B1030106951",castId=106951,auraId=106951,stacks=false,evidenceLine=3317,unit="player",id="Rebound / Druid / Feral / Berserk (buff)"},
    {key="aura_102543",label="Incarnation: King of the Jungle",kind="buff",uid="B1030102543",castId=102543,auraId=102543,stacks=false,evidenceLine=3314,unit="player",talent=14,talentId=102543,id="Rebound / Druid / Feral / Incarnation: King of the Jungle (buff)"},
    {key="aura_155625",label="Moonfire",kind="debuff",uid="D1030155625",castId=155625,auraId=155625,stacks=false,evidenceLine=3345,unit="target",talent=3,talentId=155580,missing=true,combat=true,id="Rebound / Druid / Feral / Moonfire (debuff)"},
    {key="aura_210723",label="Ashamane's Frenzy",kind="debuff",uid="D1030210723",castId=210723,auraId=210723,stacks=false,evidenceLine=3354,unit="target",id="Rebound / Druid / Feral / Ashamane's Frenzy (debuff)"},
    {key="cd_20484",label="Rebirth CD",kind="cooldown",uid="C1030020484",castId=20484,cooldownOnly=true,combat=true,id="Rebound / Druid / Feral / Rebirth CD"},
    {key="cd_61336",label="Survival Instincts CD",kind="cooldown",uid="C1030061336",castId=61336,cooldownOnly=true,combat=true,id="Rebound / Druid / Feral / Survival Instincts CD"},
    {key="cd_106839",label="Skull Bash CD",kind="cooldown",uid="C1030106839",castId=106839,cooldownOnly=true,combat=true,id="Rebound / Druid / Feral / Skull Bash CD"},
    {key="cd_5217",label="Tiger's Fury CD",kind="cooldown",uid="C1030005217",castId=5217,cooldownOnly=true,combat=true,id="Rebound / Druid / Feral / Tiger's Fury CD"},
    {key="cd_106951",label="Berserk CD",kind="cooldown",uid="C1030106951",castId=106951,cooldownOnly=true,combat=true,id="Rebound / Druid / Feral / Berserk CD"},
    {key="cd_210722",label="Ashamane's Frenzy CD",kind="cooldown",uid="C1030210722",castId=210722,cooldownOnly=true,combat=true,id="Rebound / Druid / Feral / Ashamane's Frenzy CD"},
    {key="cd_155625",label="Moonfire CD",kind="cooldown",uid="C1030155625",castId=155625,cooldownOnly=true,combat=true,talent=3,talentId=155580,id="Rebound / Druid / Feral / Moonfire CD"},
    {key="cd_108238",label="Renewal CD",kind="cooldown",uid="C1030108238",castId=108238,cooldownOnly=true,combat=true,talent=4,talentId=108238,id="Rebound / Druid / Feral / Renewal CD"},
    {key="cd_102543",label="Incarnation: King of the Jungle CD",kind="cooldown",uid="C1030102543",castId=102543,cooldownOnly=true,combat=true,talent=14,talentId=102543,id="Rebound / Druid / Feral / Incarnation: King of the Jungle CD"},
    {key="cd_202028",label="Brutal Slash CD",kind="cooldown",uid="C1030202028",castId=202028,cooldownOnly=true,combat=true,talent=17,talentId=202028,id="Rebound / Druid / Feral / Brutal Slash CD"},
    {key="cd_52610",label="Savage Roar CD",kind="cooldown",uid="C1030052610",castId=52610,cooldownOnly=true,combat=true,talent=18,talentId=52610,id="Rebound / Druid / Feral / Savage Roar CD"},
    {key="cd_202060",label="Elune's Guidance CD",kind="cooldown",uid="C1030202060",castId=202060,cooldownOnly=true,combat=true,talent=21,talentId=202060,id="Rebound / Druid / Feral / Elune's Guidance CD"},
  }
}
ReboundAuraPackages[104] = {templateVersion=13,specId=104,specIndex=3,label="Druid / Guardian",group={id="Rebound / Druid / Guardian",uid="RB104Group1",key="DRUID.104"},summary="DRUID / GUARDIAN - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Ironfur overlap timelines, exact absorbs and Frenzied Regeneration prediction.\n\nGear/set interactions and live-client acceptance remain pending.",class="DRUID",
  trackers={
    {key="power_1",label="Rage",kind="resource",uid="P1040000001",castId=nil,powerType=1,x=0,y=38,id="Rebound / Druid / Guardian / Rage"},
    {key="aura_192081",label="Ironfur",kind="buff",uid="B1040192081",castId=192081,auraId=192081,stacks=true,evidenceLine=3444,unit="player",id="Rebound / Druid / Guardian / Ironfur (buff)"},
    {key="aura_192090",label="Thrash",kind="debuff",uid="D1040192090",castId=192090,auraId=192090,stacks=true,evidenceLine=3471,unit="target",id="Rebound / Druid / Guardian / Thrash (debuff)"},
    {key="aura_201671",label="Gory Fur",kind="buff",uid="B1040201671",castId=201671,auraId=201671,stacks=false,evidenceLine=3447,unit="player",id="Rebound / Druid / Guardian / Gory Fur (buff)"},
    {key="aura_213680",label="Guardian of Elune",kind="buff",uid="B1040213680",castId=213680,auraId=213680,stacks=false,evidenceLine=3450,unit="player",talent=17,talentId=155578,id="Rebound / Druid / Guardian / Guardian of Elune (buff)"},
    {key="aura_203975",label="Earthwarden",kind="buff",uid="B1040203975",castId=203975,auraId=203975,stacks=true,evidenceLine=3448,unit="player",talent=16,talentId=203974,id="Rebound / Druid / Guardian / Earthwarden (buff)"},
    {key="aura_213708",label="Galactic Guardian",kind="buff",uid="B1040213708",castId=213708,auraId=213708,stacks=false,evidenceLine=3451,unit="player",talent=15,talentId=203964,id="Rebound / Druid / Guardian / Galactic Guardian (buff)"},
    {key="aura_200851",label="Rage of the Sleeper",kind="buff",uid="B1040200851",castId=200851,auraId=200851,stacks=false,evidenceLine=3446,unit="player",id="Rebound / Druid / Guardian / Rage of the Sleeper (buff)"},
    {key="aura_22842",label="Frenzied Regeneration",kind="buff",uid="B1040022842",castId=22842,auraId=22842,stacks=false,evidenceLine=3435,unit="player",id="Rebound / Druid / Guardian / Frenzied Regeneration (buff)"},
    {key="aura_61336",label="Survival Instincts",kind="buff",uid="B1040061336",castId=61336,auraId=61336,stacks=false,evidenceLine=3436,unit="player",id="Rebound / Druid / Guardian / Survival Instincts (buff)"},
    {key="aura_164812",label="Moonfire",kind="debuff",uid="D1040164812",castId=164812,auraId=164812,stacks=false,evidenceLine=3469,unit="target",missing=true,combat=true,id="Rebound / Druid / Guardian / Moonfire (debuff)"},
    {key="aura_93622",label="Mangle!",kind="buff",uid="B1040093622",castId=93622,auraId=93622,stacks=false,evidenceLine=3437,unit="player",id="Rebound / Druid / Guardian / Mangle! (buff)"},
    {key="aura_158792",label="Pulverize",kind="buff",uid="B1040158792",castId=158792,auraId=158792,stacks=false,evidenceLine=3441,unit="player",talent=21,talentId=80313,id="Rebound / Druid / Guardian / Pulverize (buff)"},
    {key="cd_20484",label="Rebirth CD",kind="cooldown",uid="C1040020484",castId=20484,cooldownOnly=true,combat=true,id="Rebound / Druid / Guardian / Rebirth CD"},
    {key="cd_6795",label="Growl CD",kind="cooldown",uid="C1040006795",castId=6795,cooldownOnly=true,combat=true,id="Rebound / Druid / Guardian / Growl CD"},
    {key="cd_33917",label="Mangle CD",kind="cooldown",uid="C1040033917",castId=33917,cooldownOnly=true,combat=true,id="Rebound / Druid / Guardian / Mangle CD"},
    {key="cd_77758",label="Thrash CD",kind="cooldown",uid="C1040077758",castId=77758,cooldownOnly=true,combat=true,id="Rebound / Druid / Guardian / Thrash CD"},
    {key="cd_6807",label="Maul CD",kind="cooldown",uid="C1040006807",castId=6807,cooldownOnly=true,combat=true,id="Rebound / Druid / Guardian / Maul CD"},
    {key="cd_61336",label="Survival Instincts CD",kind="cooldown",uid="C1040061336",castId=61336,cooldownOnly=true,combat=true,id="Rebound / Druid / Guardian / Survival Instincts CD"},
    {key="cd_22812",label="Barkskin CD",kind="cooldown",uid="C1040022812",castId=22812,cooldownOnly=true,combat=true,id="Rebound / Druid / Guardian / Barkskin CD"},
    {key="cd_106839",label="Skull Bash CD",kind="cooldown",uid="C1040106839",castId=106839,cooldownOnly=true,combat=true,id="Rebound / Druid / Guardian / Skull Bash CD"},
    {key="cd_200851",label="Rage of the Sleeper CD",kind="cooldown",uid="C1040200851",castId=200851,cooldownOnly=true,combat=true,id="Rebound / Druid / Guardian / Rage of the Sleeper CD"},
    {key="cd_155835",label="Bristling Fur CD",kind="cooldown",uid="C1040155835",castId=155835,cooldownOnly=true,combat=true,talent=2,talentId=155835,id="Rebound / Druid / Guardian / Bristling Fur CD"},
    {key="cd_102558",label="Incarnation: Guardian of Ursoc CD",kind="cooldown",uid="C1040102558",castId=102558,cooldownOnly=true,combat=true,talent=14,talentId=102558,id="Rebound / Druid / Guardian / Incarnation: Guardian of Ursoc CD"},
    {key="cd_204066",label="Lunar Beam CD",kind="cooldown",uid="C1040204066",castId=204066,cooldownOnly=true,combat=true,talent=20,talentId=204066,id="Rebound / Druid / Guardian / Lunar Beam CD"},
    {key="cd_80313",label="Pulverize CD",kind="cooldown",uid="C1040080313",castId=80313,cooldownOnly=true,combat=true,talent=21,talentId=80313,id="Rebound / Druid / Guardian / Pulverize CD"},
  }
}
ReboundAuraPackages[105] = {templateVersion=13,specId=105,specIndex=4,label="Druid / Restoration",group={id="Rebound / Druid / Restoration",uid="RB105Group1",key="DRUID.105"},summary="DRUID / RESTORATION - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Per-player HoT matrix, Flourish extension decisions and Efflorescence position.\n\nGear/set interactions and live-client acceptance remain pending.",class="DRUID",
  trackers={
    {key="power_0",label="Mana",kind="resource",uid="P1050000000",castId=nil,powerType=0,x=0,y=38,id="Rebound / Druid / Restoration / Mana"},
    {key="aura_774",label="Rejuvenation",kind="group_aura",uid="G1050000774",castId=774,auraId=774,stacks=false,evidenceLine=3552,unit="group",id="Rebound / Druid / Restoration / Rejuvenation (group_aura)"},
    {key="aura_33763",label="Lifebloom",kind="group_aura",uid="G1050033763",castId=33763,auraId=33763,stacks=false,evidenceLine=3560,unit="group",id="Rebound / Druid / Restoration / Lifebloom (group_aura)"},
    {key="aura_48438",label="Wild Growth",kind="group_aura",uid="G1050048438",castId=48438,auraId=48438,stacks=false,evidenceLine=3562,unit="player",id="Rebound / Druid / Restoration / Wild Growth (group_aura)"},
    {key="aura_8936",label="Regrowth",kind="group_aura",uid="G1050008936",castId=8936,auraId=8936,stacks=false,evidenceLine=3555,unit="player",id="Rebound / Druid / Restoration / Regrowth (group_aura)"},
    {key="aura_155777",label="Rejuvenation (Germination)",kind="group_aura",uid="G1050155777",castId=155777,auraId=155777,stacks=false,evidenceLine=3569,unit="group",talent=18,talentId=155675,id="Rebound / Druid / Restoration / Rejuvenation (Germination) (group_aura)"},
    {key="aura_200389",label="Cultivation",kind="group_aura",uid="G1050200389",castId=200389,auraId=200389,stacks=false,evidenceLine=3576,unit="group",talent=15,talentId=200390,id="Rebound / Druid / Restoration / Cultivation (group_aura)"},
    {key="aura_207386",label="Spring Blossoms",kind="group_aura",uid="G1050207386",castId=207386,auraId=207386,stacks=false,evidenceLine=3577,unit="group",talent=16,talentId=207385,id="Rebound / Druid / Restoration / Spring Blossoms (group_aura)"},
    {key="aura_16870",label="Clearcasting",kind="buff",uid="B1050016870",castId=16870,auraId=16870,stacks=false,evidenceLine=3556,unit="player",id="Rebound / Druid / Restoration / Clearcasting (buff)"},
    {key="aura_114108",label="Soul of the Forest",kind="buff",uid="B1050114108",castId=114108,auraId=114108,stacks=false,evidenceLine=3566,unit="player",talent=13,talentId=158478,id="Rebound / Druid / Restoration / Soul of the Forest (buff)"},
    {key="aura_207640",label="Abundance",kind="buff",uid="B1050207640",castId=207640,auraId=207640,stacks=true,evidenceLine=3578,unit="player",talent=3,talentId=207383,id="Rebound / Druid / Restoration / Abundance (buff)"},
    {key="aura_208253",label="Essence of G'Hanir",kind="group_aura",uid="G1050208253",castId=208253,auraId=208253,stacks=false,evidenceLine=3579,unit="group",id="Rebound / Druid / Restoration / Essence of G'Hanir (group_aura)"},
    {key="aura_102342",label="Ironbark",kind="group_aura",uid="G1050102342",castId=102342,auraId=102342,stacks=false,evidenceLine=3564,unit="group",id="Rebound / Druid / Restoration / Ironbark (group_aura)"},
    {key="aura_102351",label="Cenarion Ward",kind="group_aura",uid="G1050102351",castId=102351,auraId=102351,stacks=false,evidenceLine=3565,unit="group",talent=2,talentId=102351,id="Rebound / Druid / Restoration / Cenarion Ward (group_aura)"},
    {key="cd_20484",label="Rebirth CD",kind="cooldown",uid="C1050020484",castId=20484,cooldownOnly=true,combat=true,id="Rebound / Druid / Restoration / Rebirth CD"},
    {key="cd_18562",label="Swiftmend CD",kind="cooldown",uid="C1050018562",castId=18562,cooldownOnly=true,combat=true,id="Rebound / Druid / Restoration / Swiftmend CD"},
    {key="cd_48438",label="Wild Growth CD",kind="cooldown",uid="C1050048438",castId=48438,cooldownOnly=true,combat=true,id="Rebound / Druid / Restoration / Wild Growth CD"},
    {key="cd_102342",label="Ironbark CD",kind="cooldown",uid="C1050102342",castId=102342,cooldownOnly=true,combat=true,id="Rebound / Druid / Restoration / Ironbark CD"},
    {key="cd_22812",label="Barkskin CD",kind="cooldown",uid="C1050022812",castId=22812,cooldownOnly=true,combat=true,id="Rebound / Druid / Restoration / Barkskin CD"},
    {key="cd_740",label="Tranquility CD",kind="cooldown",uid="C1050000740",castId=740,cooldownOnly=true,combat=true,id="Rebound / Druid / Restoration / Tranquility CD"},
    {key="cd_29166",label="Innervate CD",kind="cooldown",uid="C1050029166",castId=29166,cooldownOnly=true,combat=true,id="Rebound / Druid / Restoration / Innervate CD"},
    {key="cd_208253",label="Essence of G'Hanir CD",kind="cooldown",uid="C1050208253",castId=208253,cooldownOnly=true,combat=true,id="Rebound / Druid / Restoration / Essence of G'Hanir CD"},
    {key="cd_102351",label="Cenarion Ward CD",kind="cooldown",uid="C1050102351",castId=102351,cooldownOnly=true,combat=true,talent=2,talentId=102351,id="Rebound / Druid / Restoration / Cenarion Ward CD"},
    {key="cd_108238",label="Renewal CD",kind="cooldown",uid="C1050108238",castId=108238,cooldownOnly=true,combat=true,talent=4,talentId=108238,id="Rebound / Druid / Restoration / Renewal CD"},
    {key="cd_33891",label="Incarnation: Tree of Life CD",kind="cooldown",uid="C1050033891",castId=33891,cooldownOnly=true,combat=true,talent=14,talentId=33891,id="Rebound / Druid / Restoration / Incarnation: Tree of Life CD"},
    {key="cd_197721",label="Flourish CD",kind="cooldown",uid="C1050197721",castId=197721,cooldownOnly=true,combat=true,talent=21,talentId=197721,id="Rebound / Druid / Restoration / Flourish CD"},
  }
}
ReboundAuraPackages[577] = {templateVersion=13,specId=577,specIndex=1,label="Demon Hunter / Havoc",group={id="Rebound / Demon Hunter / Havoc",uid="RB577Group1",key="DEMONHUNTER.577"},summary="DEMON HUNTER / HAVOC - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Demonic/Metamorphosis extension decisions and movement-dependent Momentum planning.\n\nGear/set interactions and live-client acceptance remain pending.",class="DEMONHUNTER",
  trackers={
    {key="power_17",label="Fury",kind="resource",uid="P5770000017",castId=nil,powerType=17,x=0,y=38,id="Rebound / Demon Hunter / Havoc / Fury"},
    {key="aura_162264",label="Metamorphosis",kind="buff",uid="B5770162264",castId=162264,auraId=162264,stacks=false,evidenceLine=3682,unit="player",id="Rebound / Demon Hunter / Havoc / Metamorphosis (buff)"},
    {key="aura_208628",label="Momentum",kind="buff",uid="B5770208628",castId=208628,auraId=208628,stacks=false,evidenceLine=3688,unit="player",talent=13,talentId=206476,id="Rebound / Demon Hunter / Havoc / Momentum (buff)"},
    {key="aura_206491",label="Nemesis",kind="debuff",uid="D5770206491",castId=206491,auraId=206491,stacks=false,evidenceLine=3704,unit="target",talent=15,talentId=206491,id="Rebound / Demon Hunter / Havoc / Nemesis (debuff)"},
    {key="aura_211048",label="Chaos Blades",kind="buff",uid="B5770211048",castId=211048,auraId=211048,stacks=false,evidenceLine=3691,unit="player",talent=19,talentId=247938,id="Rebound / Demon Hunter / Havoc / Chaos Blades (buff)"},
    {key="aura_212800",label="Blur",kind="buff",uid="B5770212800",castId=212800,auraId=212800,stacks=false,evidenceLine=3693,unit="player",id="Rebound / Demon Hunter / Havoc / Blur (buff)"},
    {key="aura_196555",label="Netherwalk",kind="buff",uid="B5770196555",castId=196555,auraId=196555,stacks=false,evidenceLine=3685,unit="player",talent=10,talentId=196555,id="Rebound / Demon Hunter / Havoc / Netherwalk (buff)"},
    {key="aura_207690",label="Bloodlet",kind="debuff",uid="D5770207690",castId=207690,auraId=207690,stacks=false,evidenceLine=3705,unit="target",talent=9,talentId=206473,id="Rebound / Demon Hunter / Havoc / Bloodlet (debuff)"},
    {key="aura_209426",label="Darkness",kind="buff",uid="B5770209426",castId=209426,auraId=209426,stacks=false,evidenceLine=3689,unit="player",id="Rebound / Demon Hunter / Havoc / Darkness (buff)"},
    {key="aura_208614",label="Nemesis",kind="buff",uid="B5770208614",castId=208614,auraId=208614,stacks=false,evidenceLine=3687,unit="player",talent=15,talentId=206491,id="Rebound / Demon Hunter / Havoc / Nemesis (buff)"},
    {key="cd_183752",label="Consume Magic CD",kind="cooldown",uid="C5770183752",castId=183752,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Havoc / Consume Magic CD"},
    {key="cd_188499",label="Blade Dance CD",kind="cooldown",uid="C5770188499",castId=188499,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Havoc / Blade Dance CD"},
    {key="cd_198013",label="Eye Beam CD",kind="cooldown",uid="C5770198013",castId=198013,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Havoc / Eye Beam CD"},
    {key="cd_198589",label="Blur CD",kind="cooldown",uid="C5770198589",castId=198589,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Havoc / Blur CD"},
    {key="cd_196718",label="Darkness CD",kind="cooldown",uid="C5770196718",castId=196718,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Havoc / Darkness CD"},
    {key="cd_191427",label="Metamorphosis CD",kind="cooldown",uid="C5770191427",castId=191427,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Havoc / Metamorphosis CD"},
    {key="cd_201467",label="Fury of the Illidari CD",kind="cooldown",uid="C5770201467",castId=201467,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Havoc / Fury of the Illidari CD"},
    {key="cd_196555",label="Netherwalk CD",kind="cooldown",uid="C5770196555",castId=196555,cooldownOnly=true,combat=true,talent=10,talentId=196555,id="Rebound / Demon Hunter / Havoc / Netherwalk CD"},
    {key="cd_206491",label="Nemesis CD",kind="cooldown",uid="C5770206491",castId=206491,cooldownOnly=true,combat=true,talent=15,talentId=206491,id="Rebound / Demon Hunter / Havoc / Nemesis CD"},
    {key="cd_247938",label="Chaos Blades CD",kind="cooldown",uid="C5770247938",castId=247938,cooldownOnly=true,combat=true,talent=19,talentId=247938,id="Rebound / Demon Hunter / Havoc / Chaos Blades CD"},
    {key="cd_211053",label="Fel Barrage CD",kind="cooldown",uid="C5770211053",castId=211053,cooldownOnly=true,combat=true,talent=20,talentId=211053,id="Rebound / Demon Hunter / Havoc / Fel Barrage CD"},
  }
}
ReboundAuraPackages[581] = {templateVersion=13,specId=581,specIndex=2,label="Demon Hunter / Vengeance",group={id="Rebound / Demon Hunter / Vengeance",uid="RB581Group1",key="DEMONHUNTER.581"},summary="DEMON HUNTER / VENGEANCE - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers with a read-only 45s total-cooldown gate. Friendly group auras show your affected-unit count and earliest expiry. Only cooldowns with base or recharge duration of at least 45 seconds appear while recharging; short rotation CDs stay on action bars.\n\nOpen mechanics: Fragment distance/consumption prediction, exact Soul Barrier absorb and sigil activation delay.\n\nGear/set interactions and live-client acceptance remain pending.",class="DEMONHUNTER",
  trackers={
    {key="power_18",label="Pain",kind="resource",uid="P5810000018",castId=nil,powerType=18,x=0,y=38,id="Rebound / Demon Hunter / Vengeance / Pain"},
    {key="aura_203981",label="Soul Fragments",kind="buff",uid="B5810203981",castId=203981,auraId=203981,stacks=true,evidenceLine=3780,unit="player",id="Rebound / Demon Hunter / Vengeance / Soul Fragments (buff)"},
    {key="aura_203819",label="Demon Spikes",kind="buff",uid="B5810203819",castId=203819,auraId=203819,stacks=false,evidenceLine=3779,unit="player",id="Rebound / Demon Hunter / Vengeance / Demon Spikes (buff)"},
    {key="aura_212988",label="Painbringer",kind="buff",uid="B5810212988",castId=212988,auraId=212988,stacks=false,evidenceLine=3783,unit="player",id="Rebound / Demon Hunter / Vengeance / Painbringer (buff)"},
    {key="aura_187827",label="Metamorphosis",kind="buff",uid="B5810187827",castId=187827,auraId=187827,stacks=false,evidenceLine=3777,unit="player",id="Rebound / Demon Hunter / Vengeance / Metamorphosis (buff)"},
    {key="aura_218256",label="Empower Wards",kind="buff",uid="B5810218256",castId=218256,auraId=218256,stacks=false,evidenceLine=3784,unit="player",id="Rebound / Demon Hunter / Vengeance / Empower Wards (buff)"},
    {key="aura_227225",label="Soul Barrier",kind="buff",uid="B5810227225",castId=227225,auraId=227225,stacks=false,evidenceLine=3785,unit="player",talent=21,talentId=227225,id="Rebound / Demon Hunter / Vengeance / Soul Barrier (buff)"},
    {key="aura_207744",label="Fiery Brand",kind="debuff",uid="D5810207744",castId=207744,auraId=207744,stacks=false,evidenceLine=3799,unit="target",id="Rebound / Demon Hunter / Vengeance / Fiery Brand (debuff)"},
    {key="aura_224509",label="Frailty",kind="debuff",uid="D5810224509",castId=224509,auraId=224509,stacks=false,evidenceLine=3805,unit="target",talent=18,talentId=247454,id="Rebound / Demon Hunter / Vengeance / Frailty (debuff)"},
    {key="aura_178740",label="Immolation Aura",kind="buff",uid="B5810178740",castId=178740,auraId=178740,stacks=false,evidenceLine=3776,unit="player",id="Rebound / Demon Hunter / Vengeance / Immolation Aura (buff)"},
    {key="aura_207709",label="Blade Turning",kind="buff",uid="B5810207709",castId=207709,auraId=207709,stacks=false,evidenceLine=3781,unit="player",talent=17,talentId=247254,id="Rebound / Demon Hunter / Vengeance / Blade Turning (buff)"},
    {key="cd_183752",label="Consume Magic CD",kind="cooldown",uid="C5810183752",castId=183752,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Vengeance / Consume Magic CD"},
    {key="cd_178740",label="Immolation Aura CD",kind="cooldown",uid="C5810178740",castId=178740,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Vengeance / Immolation Aura CD"},
    {key="cd_204596",label="Sigil of Flame CD",kind="cooldown",uid="C5810204596",castId=204596,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Vengeance / Sigil of Flame CD"},
    {key="cd_203720",label="Demon Spikes CD",kind="cooldown",uid="C5810203720",castId=203720,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Vengeance / Demon Spikes CD"},
    {key="cd_204021",label="Fiery Brand CD",kind="cooldown",uid="C5810204021",castId=204021,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Vengeance / Fiery Brand CD"},
    {key="cd_218256",label="Empower Wards CD",kind="cooldown",uid="C5810218256",castId=218256,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Vengeance / Empower Wards CD"},
    {key="cd_202137",label="Sigil of Silence CD",kind="cooldown",uid="C5810202137",castId=202137,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Vengeance / Sigil of Silence CD"},
    {key="cd_185245",label="Torment CD",kind="cooldown",uid="C5810185245",castId=185245,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Vengeance / Torment CD"},
    {key="cd_187827",label="Metamorphosis CD",kind="cooldown",uid="C5810187827",castId=187827,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Vengeance / Metamorphosis CD"},
    {key="cd_207407",label="Soul Carver CD",kind="cooldown",uid="C5810207407",castId=207407,cooldownOnly=true,combat=true,id="Rebound / Demon Hunter / Vengeance / Soul Carver CD"},
    {key="cd_209795",label="Fracture CD",kind="cooldown",uid="C5810209795",castId=209795,cooldownOnly=true,combat=true,talent=11,talentId=209795,id="Rebound / Demon Hunter / Vengeance / Fracture CD"},
    {key="cd_212084",label="Fel Devastation CD",kind="cooldown",uid="C5810212084",castId=212084,cooldownOnly=true,combat=true,talent=16,talentId=212084,id="Rebound / Demon Hunter / Vengeance / Fel Devastation CD"},
    {key="cd_247454",label="Spirit Bomb CD",kind="cooldown",uid="C5810247454",castId=247454,cooldownOnly=true,combat=true,talent=18,talentId=247454,id="Rebound / Demon Hunter / Vengeance / Spirit Bomb CD"},
    {key="cd_236189",label="Demonic Infusion CD",kind="cooldown",uid="C5810236189",castId=236189,cooldownOnly=true,combat=true,talent=20,talentId=236189,id="Rebound / Demon Hunter / Vengeance / Demonic Infusion CD"},
    {key="cd_227225",label="Soul Barrier CD",kind="cooldown",uid="C5810227225",castId=227225,cooldownOnly=true,combat=true,talent=21,talentId=227225,id="Rebound / Demon Hunter / Vengeance / Soul Barrier CD"},
  }
}
-- END GENERATED ALL-SPEC PACKAGES
