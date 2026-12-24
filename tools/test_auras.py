"""Rebound WA preview contract; Lua 5.1 mocks, not live-client acceptance."""
from pathlib import Path
import re
import json
import sys

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'build/test_deps'))
from lupa.lua51 import LuaRuntime

lua = LuaRuntime()
lua.execute('''
combat=false; spec=267; version='2.16.3'; schema=26; login=true
displays={}; imports=0; class='WARLOCK'; build='26972'
function InCombatLockdown() return combat end
function GetBuildInfo() return '7.3.5',build end
function GetSpecialization() return 3 end
function GetSpecializationInfo() return spec end
function UnitClass() return 'Warlock',class end
function GetAddOnMetadata() return version end
function GetSpellTexture(id) return 'icon'..id end
function SetBinding() error('Auras must never write bindings') end
function LearnTalent() error('Auras must never change talents') end
WeakAuras={regionTypes={icon={},aurabar={},group={},dynamicgroup={}}}
function WeakAuras.InternalVersion() return schema end
function WeakAuras.IsLoginFinished() return login end
function WeakAuras.GetData(id) return displays[id] end
function WeakAuras.GetDataByUID(uid)
  for _,data in pairs(displays) do if data.uid==uid then return data end end
end
function WeakAuras.LoadOptions() return not optionsFail end
function WeakAuras.PreAdd() end
function WeakAuras.Add(data) displays[data.id]=data end
function WeakAuras.SetImporting(value) importing=value end
function WeakAuras.Import(data,target)
  imports=imports+1; lastPayload=data; lastTarget=target
  if importThrow then error('test failure') end
  if importNil then return nil,'bad data' end
  if importFalse then return false,'unexpected failure' end
  -- Inspected Legion port opens a fresh preview but returns this warning.
  return false,'Invalid update target. Importing as an unknown payload.'
end
function fails(fn,expected)
  local ok,err=pcall(fn)
  assert(not ok and tostring(err):find(expected,1,true),tostring(err))
end
''')
for name in ['AuraDefinitions.lua', 'AuraTemplates.lua', 'Auras.lua']:
    lua.execute((ROOT / 'addon/ReboundBridge' / name).read_text(encoding='utf-8'))

lua.execute('''
assert(ReboundAuras:Review())
assert(imports==0 and next(displays)==nil) -- Review is read-only.
local p=ReboundAuraTemplates:Build()
assert(#p.c==#ReboundAuraDefinitions.trackers and #p.d.controlledChildren==0 and p.d.regionType=='dynamicgroup')
local uids={}
for _,data in ipairs({p.d,p.c[1],p.c[2],p.c[3]}) do
  assert(#data.uid==11 and not uids[data.uid]); uids[data.uid]=true
  assert(data.load.class.single=='WARLOCK' and data.load.spec.single==3)
  assert(data.internalVersion==26 and data.reboundAura.version==23)
  assert(not data.load.use_combat)
end
for i,data in ipairs(p.c) do
  assert(data.parent==nil) -- WA builds the installed graph after creating the children.
end
local power=p.c[1].triggers[1].trigger
assert(power.event=='Power' and power.powertype==7 and power.unit=='player')
assert(p.c[1].subRegions[1].type=='aurabar_bar')
assert(#p.c[1].subRegions==5)
for i=1,4 do
  local divider=p.c[1].subRegions[i+1]
  assert(divider.text_text=='|')
  assert(math.abs(divider.text_anchorXOffset-p.c[1].width*(i/5-0.5))<0.001)
end
local dot=p.c[2].triggers[1].trigger
assert(dot.ownOnly and dot.unit=='target' and dot.auraspellids[1]=='157736')
assert(dot.useExactSpellId and not dot.useName and dot.matchesShowOn=='showAlways')
assert(p.c[2].triggers.disjunctive=='all')
assert(p.c[2].triggers[2].trigger.use_attackable)
assert(p.c[2].triggers[3].trigger.health_operator=='>' and p.c[2].triggers[3].trigger.health=='0')
local cd=p.c[3].triggers[1].trigger
assert(cd.spellName==17962 and cd.track=='charges' and not cd.use_showgcd)
assert(not cd.use_ignoreSpellKnown and cd.genericShowOn=='showOnCooldown')
-- Native timers plus read-only long-CD gate are tested separately.
local byKey={}; local ids={}; local allUIDs={}
for i,def in ipairs(ReboundAuraDefinitions.trackers) do
  local data=p.c[i]; byKey[def.key]=data
  assert(not ids[data.id] and not allUIDs[data.uid] and #data.uid==11)
  ids[data.id]=true; allUIDs[data.uid]=true
  assert(data.load.class.single=='WARLOCK' and data.load.spec.single==3)
  if def.talent then assert(data.load.use_talent and data.load.talent.single==def.talent) end
end
local tap=byKey.life_tap_buff
assert(tap.load.talent.single==6 and tap.load.use_combat==nil and #tap.triggers==2)
assert(tap.subRegions[1].text_text=='%p' and byKey.low_mana.load.use_combat==true)
assert(tap.triggers[1].trigger.auraspellids[1]=='235156')
assert(tap.triggers[1].trigger.unit=='player' and tap.triggers[1].trigger.matchesShowOn=='showAlways')
assert(tap.conditions[1].check.variable=='buffed' and tap.conditions[1].check.value==0)
assert(tap.triggers[2].trigger.use_alive==true)
assert(byKey.eradication.load.talent.single==5) -- not the bad index 10 in old WA templates
assert(byKey.backdraft.load.talent.single==1 and byKey.backdraft.subRegions[1].text_text=='%s')
assert(byKey.havoc_active.triggers[1].trigger.unit=='multi')
assert(byKey.havoc_active.triggers[1].trigger.ownOnly and not byKey.havoc_cd)
local ts=byKey.havoc_active.triggers
assert(ts.activeTriggerMode==-10 and ts.disjunctive=='custom' and #ts==3)
assert(ts[1].trigger.useMatch_count and ts[1].trigger.match_countOperator=='>' and ts[1].trigger.match_count=='0')
local show=assert(loadstring('return '..ts.customTriggerLogic))()
assert(show({true,true,true}) and show({true,false,true}))
assert(show({false,true,true}) and not show({false,false,true}))
assert(not show({false,true,false}))
assert(#byKey.havoc_active.subRegions==1 and byKey.havoc_active.subRegions[1].text_text=='%p')
assert(byKey.havoc_active.load.use_combat==nil and byKey.havoc_active.triggers[2].trigger.genericShowOn=='showOnCooldown')
assert(byKey.havoc_active.triggers[2].trigger.spellName==80240 and not byKey.havoc_active.load.use_target)
assert(byKey.demonfire_channel.triggers[1].trigger.event=='Cast')
assert(byKey.demonfire_channel.triggers[1].trigger.spellId=='196447')
assert(byKey.low_mana.triggers[1].trigger.percentpower=='20')
assert(byKey.low_mana.load.use_talent==nil) -- low mana is not the talent buff reminder
assert(byKey.sacrifice.load.use_combat==nil and byKey.sacrifice.load.talent.single==18)
assert(byKey.pet_missing.load.talent.multi[16] and byKey.pet_missing.load.talent.multi[17])
assert(not byKey.pet_missing.load.talent.multi[18]) -- no pet alarm with Sacrifice selected
do
 local pet,missing=byKey.pet_missing.triggers,byKey.sacrifice.triggers
 assert(pet.disjunctive=='all' and missing.disjunctive=='all' and pet[1].trigger.use_HasPet==false)
 local spell,buff,known,expires=108503,nil,true,nil
 local env={GetSpecialization=function()return 3 end,GetSpecializationInfo=function()return 267 end,
  GetActiveSpecGroup=function()return 1 end,IsPlayerSpell=function()return known end,
  GetTalentInfo=function(row,col)return nil,nil,nil,col==2,nil,spell end,
  UnitBuff=function(u,i)if buff and i==1 then return 'test',nil,nil,nil,nil,3600,expires,nil,nil,nil,buff end end}
 local function gate(ts)return setfenv(assert(loadstring('return '..ts[2].trigger.custom)),env)() end
 local p,s=gate(pet),gate(missing)
 assert(not p() and s())
 buff=196099;assert(not p() and s())
 spell=111859;known=false;assert(not p() and not s())
 buff=nil;assert(p() and not s())
 spell=nil;known=true;assert(not p() and s())
 local now,states,timer=100,{},nil
 env.aura_env={};env.GetTime=function()return now end
 env.GetSpellInfo=function()return 'Demonic Power' end
 env.GetSpellTexture=function()return 'icon' end
 env.C_Timer={NewTimer=function(delay,fn)
  timer={at=now+delay,run=fn,Cancel=function(self)self.cancelled=true end}
  return timer
 end}
 local scan=setfenv(assert(loadstring('return '..missing[1].trigger.custom)),env)()
 env.WeakAuras={ScanEvents=function(event)scan(states,event)end}
 for _,id in ipairs({108503,196099}) do
  buff=nil;scan(states,'UNIT_AURA')
  assert(states[''].show and not states[''].buffed)
  buff=id;expires=now+3600;assert(not p() and s())
  scan(states,'UNIT_AURA');assert(not states[''].show and timer.at>now+3480)
  local first=timer
  now=now+10;expires=now+3600;scan(states,'UNIT_AURA')
  assert(first.cancelled and not states[''].show)
  now=timer.at;timer.run()
  assert(states[''].show and states[''].buffed and states[''].expirationTime==expires)
  expires=now+3600;scan(states,'UNIT_AURA');assert(not states[''].show)
  expires=0;scan(states,'UNIT_AURA');assert(not states[''].show)
 end
end
assert(byKey.command_demon.triggers[2].trigger.use_HasPet==true)
assert(#byKey.service_cd.triggers==5 and byKey.service_cd.triggers.disjunctive=='custom')
assert(byKey.healthstone_missing.triggers[1].trigger.itemName==5512)
assert(byKey.healthstone_missing.triggers[1].trigger.use_includeCharges==false)
p.c[1].load.spec.single=1
assert(ReboundAuraTemplates:Build().c[1].load.spec.single==3) -- no shared mutable templates

assert(ReboundAuras:OpenImport()); assert(imports==1 and next(displays)==nil)
assert(ReboundAuras:Review()) -- cancellation / preview does not mark installed
assert(ReboundAuras:OpenImport()); assert(imports==2)

combat=true; fails(function() ReboundAuras:OpenImport() end,'Leave combat'); combat=false
spec=999; fails(function() ReboundAuras:OpenImport() end,'No matching'); spec=267
class='MAGE'; fails(function() ReboundAuras:Review() end,'No matching'); class='WARLOCK'
build='123'; fails(function() ReboundAuras:Review() end,'26972'); build='26972'
version='5.0'; fails(function() ReboundAuras:Review() end,'Unsupported'); version='2.16.3'
schema=27; fails(function() ReboundAuras:Review() end,'Unsupported'); schema=26
login=false; fails(function() ReboundAuras:Review() end,'login'); login=true
local wa=WeakAuras; WeakAuras=nil; fails(function() ReboundAuras:Review() end,'Enable WeakAuras'); WeakAuras=wa
optionsFail=true; fails(function() ReboundAuras:OpenImport() end,'options'); optionsFail=false
assert(imports==2)
importThrow=true; fails(function() ReboundAuras:OpenImport() end,'preview failed'); importThrow=false
importNil=true; fails(function() ReboundAuras:OpenImport() end,'did not confirm'); importNil=false
importFalse=true; fails(function() ReboundAuras:OpenImport() end,'unexpected failure'); importFalse=false

local group=lastPayload.d
displays[group.id]={id=group.id,uid='personal'}
fails(function() ReboundAuras:OpenImport() end,'conflict')
assert(displays[group.id].uid=='personal')
displays={other={id='other',uid=group.uid}} -- UID conflict even under a different name
fails(function() ReboundAuras:Review() end,'conflict')
displays={[group.id]=group}
group.xOffset=321
group.controlledChildren={lastPayload.c[1].id,lastPayload.c[2].id,lastPayload.c[3].id}
local allowed,_,repair=ReboundAuras:Review()
assert(allowed and repair==group and #group.controlledChildren==3)
assert(ReboundSettings==nil) -- review alone never repairs
local originalChildren=group.controlledChildren
assert(ReboundAuras:OpenImport())
assert(lastTarget and lastTarget.xOffset==321 and #lastTarget.controlledChildren==0)
assert(#ReboundSettings.auraRepairBackups[group.uid].controlledChildren==3)
assert(#originalChildren==3 and importing==false)
assert(lastPayload.d.xOffset==321 and #lastPayload.d.controlledChildren==0)
assert(ReboundAuras:OpenImport()) -- cancellation may retry without replacing the original backup
assert(#ReboundSettings.auraRepairBackups[group.uid].controlledChildren==3)
group=displays[group.id]
group.controlledChildren={'Personal aura'}
fails(function() ReboundAuras:OpenImport() end,'unrelated')
assert(group.controlledChildren[1]=='Personal aura')
group.controlledChildren={}
displays[lastPayload.c[1].id]=lastPayload.c[1]
fails(function() ReboundAuras:OpenImport() end,'Partial') -- not an empty-parent failure
for _,data in ipairs(lastPayload.c) do displays[data.id]=data end
fails(function() ReboundAuras:Review() end,'parent links')
for _,data in ipairs(lastPayload.c) do data.parent=group.id; table.insert(group.controlledChildren,data.id) end
group.xOffset=999; lastPayload.c[1].triggers[1].trigger.powertype=0 -- user edits preserved
local before=imports
assert(not ReboundAuras:Review()); assert(not ReboundAuras:OpenImport())
assert(imports==before and group.xOffset==999 and lastPayload.c[1].triggers[1].trigger.powertype==0)
assert(ReboundAuras.UpdateShardView==nil)
group.reboundAura.version=1
fails(function() ReboundAuras:Review() end,'Older Rebound package')
group.reboundAura.version=99
fails(function() ReboundAuras:Review() end,'conflict')
''')

toc = (ROOT / 'addon/ReboundBridge/ReboundBridge.toc').read_text(encoding='utf-8')
assert toc.index('AuraDefinitions.lua') < toc.index('AuraTemplates.lua') < toc.index('Auras.lua') < toc.index('ReboundBridge.lua')
print('PASS: WA built-in payloads, exact aura/caster, target gates, charges, spec/version/combat, preview/cancel, duplicate/conflict/partial install and user-edit preservation (mocks).')

talents = json.loads((ROOT / 'assets/data/talents.json').read_text(encoding='utf-8'))
rows = next(v for k, v in talents.items() if 'Destruction' in k)
ordered = [talent['id'] for row in rows for talent in row]
for _, definition in lua.globals().ReboundAuraDefinitions.trackers.items():
    if definition.talent is not None:
        assert ordered[definition.talent - 1] == definition.talentId, definition.key
print('PASS: Destruction talent indexes match the Legion catalog, Life Tap/low-mana separation, pet/Sacrifice gates, channel and multi-target Havoc definitions.')

# Multi-spec contract and actual emitted WW code, executed with mock client events.
monk_source = json.loads((ROOT / 'assets/data/monk_source.json').read_text(encoding='utf-8'))
monk_talents = []
for row in monk_source['talents']:
    for cell in row:
        talent = cell[0] if isinstance(cell, list) else cell.get('269', cell.get('0'))
        monk_talents.append(int(talent['id']))
frost_talents = [t['id'] for row in next(v for k,v in talents.items() if 'Frost' in k) for t in row]
for spec_id, ordered_talents in [(269, monk_talents), (251, frost_talents)]:
    definitions = lua.globals().ReboundAuraPackages[spec_id]
    for _, definition in definitions.trackers.items():
        if definition.talent is not None:
            assert ordered_talents[definition.talent - 1] == definition.talentId, definition.key
lua.execute('''
local uids={}
for _,defs in pairs(ReboundAuraPackages) do
  local payload=ReboundAuraTemplates:Build(defs)
  assert(#payload.c==#defs.trackers and #payload.d.controlledChildren==0)
  for _,data in ipairs(payload.c) do
    assert(data.parent==nil and not uids[data.uid] and #data.uid==11); uids[data.uid]=true
    assert(data.load.class.single==defs.class and data.load.spec.single==defs.specIndex)
    for _,entry in ipairs(data.triggers) do
      assert(entry.trigger.type~='custom' or (defs.specId==267 and (data.reboundAura.key=='pet_missing' or data.reboundAura.key=='sacrifice')) or (defs.specId==269 and data.reboundAura.key=='last_attack') or entry.trigger.custom:sub(1,#ReboundAuraTemplates.longCooldownGate)==ReboundAuraTemplates.longCooldownGate)
    end
  end
end
spec=269; class='MONK'; displays={}; assert(ReboundAuras:OpenImport())
assert(lastPayload.d.id=='Rebound / Monk / Windwalker')
spec=251; class='DEATHKNIGHT'; assert(ReboundAuras:OpenImport())
assert(lastPayload.d.id=='Rebound / Death Knight / Frost')
local runeCount=0
for _,data in ipairs(lastPayload.c) do
  local t=data.triggers[1].trigger
  if t.event=='Death Knight Rune' then
    runeCount=runeCount+1; assert(t.rune==runeCount and t.use_rune and t.genericShowOn=='showAlways')
    assert(data.conditions[1].check.variable=='onCooldown')
  end
end
assert(runeCount==6)
spec=267; class='WARLOCK'
function UnitGUID() return 'player-guid' end
aura_env={}; comboStates={}
combo=assert(loadstring('return '..ReboundAuraTemplates.comboTrigger))()
local function cast(time,event,id,source)
  return combo(comboStates,'COMBAT_LOG_EVENT_UNFILTERED',time,event,false,source or 'player-guid','player',0,0,'target','target',0,0,id)
end
assert(not cast(1,'SPELL_CAST_FAILED',100780))
assert(not cast(1,'SPELL_CAST_SUCCESS',100780,'pet-guid'))
assert(cast(1,'SPELL_CAST_SUCCESS',100780)); assert(comboStates[''].spellId==100780)
assert(not cast(1,'SPELL_CAST_SUCCESS',100780)) -- duplicate
assert(not cast(2,'SPELL_PERIODIC_DAMAGE',113656))
assert(not cast(2,'SPELL_CAST_SUCCESS',109132)) -- Roll does not erase history
assert(cast(3,'SPELL_CAST_SUCCESS',100780)); assert(comboStates[''].name:find('Repeated'))
assert(cast(4,'SPELL_CAST_SUCCESS',100784)); assert(not comboStates[''].name:find('Repeated'))
assert(cast(5,'SPELL_CAST_SUCCESS',113656)) -- channel starts once; damage ticks ignored
assert(not cast(6,'SPELL_DAMAGE',117418)); assert(comboStates[''].spellId==113656)
assert(not combo(comboStates,'PLAYER_SPECIALIZATION_CHANGED','party1'))
assert(combo(comboStates,'PLAYER_SPECIALIZATION_CHANGED','player')); assert(not comboStates[''].show)
assert(cast(7,'SPELL_CAST_SUCCESS',100780)); assert(not comboStates[''].name:find('Repeated'))
assert(combo(comboStates,'PLAYER_DEAD')); assert(not comboStates[''].show)
assert(cast(8,'SPELL_CAST_SUCCESS',115098)); assert(combo(comboStates,'PLAYER_ENTERING_WORLD'))
assert(aura_env.lastAttack==nil and aura_env.lastStamp==nil)
-- Historical Legion eligibility matrix: never infer this from planner roles.
-- FSK is Movement in the planner but a combo filler in the tested Legion matrix.
local accepted={100780,100784,107428,113656,101546,117952,123986,115098,116847,152175,205320,115080,101545}
for i,id in ipairs(accepted) do
  combo(comboStates,'PLAYER_ENTERING_WORLD')
  assert(cast(100+i,'SPELL_CAST_SUCCESS',id))
  assert(comboStates[''].spellId==id)
end
-- Roll, Lust, Detox, Disable, heal, paralysis, taunt, interrupt, clones,
-- Karma, Transcendence, Elixir, Ring, Sweep, defenses, Xuen and Serenity.
local utility={109132,116841,218164,116095,116694,115078,115546,116705,
  137639,122470,101643,119996,115288,116844,119381,122281,122783,122278,123904,152173}
for i,id in ipairs(utility) do
  assert(not cast(200+i,'SPELL_CAST_SUCCESS',id))
  assert(comboStates[''].spellId==101545)
end
-- Utility between two Tiger Palms must not hide a repeat; FSK must separate it.
combo(comboStates,'PLAYER_ENTERING_WORLD')
assert(cast(300,'SPELL_CAST_SUCCESS',100780))
assert(not cast(301,'SPELL_CAST_SUCCESS',109132))
assert(cast(302,'SPELL_CAST_SUCCESS',100780)); assert(comboStates[''].name:find('Repeated'))
assert(cast(303,'SPELL_CAST_SUCCESS',101545))
assert(cast(304,'SPELL_CAST_SUCCESS',100780)); assert(not comboStates[''].name:find('Repeated'))

''')
print('PASS: all spec payloads, distinct ownership, all emitted talent gates, six runes and actual WW successful-cast/repeat/reset code (mock events).')

# Optional source-backed checks against the installed port, without running WoW
# or reading its SavedVariables. No third-party implementation is bundled here.
if len(sys.argv) > 1:
    wa = Path(sys.argv[1])
    source = (wa / 'Prototypes.lua').read_text(encoding='utf-8-sig')
    def prototype(name):
        start = source.index('  ["' + name + '"] = {')
        rest = source[start:]
        match = re.search(r'\n  \["[^"\n]+"\] = \{', rest[1:])
        assert match, name
        block = rest[:match.start() + 1]
        return block[block.index('{'):].rstrip().removesuffix(',')

    lua.execute('''
    L=setmetatable({},{__index=function(_,k) return k end})
    function UnitPower() return rawPower end
    function UnitPowerMax() return 50 end
    function UnitPowerType() return 7 end
    rawPower=17
    ''')
    known_start=source.index('function WeakAuras.IsSpellKnown(spell, pet)')
    known_end=source.index('function WeakAuras.IsSpellKnownIncludingPet',known_start)
    lua.execute(source[known_start:known_end])
    lua.execute('''
    function IsPlayerSpell(id) return id==17877 end
    function IsSpellKnown() return false end
    assert(WeakAuras.IsSpellKnown(17877)) -- user's learned=true / known=false report
    assert(not WeakAuras.IsSpellKnown(999999))
    ''')
    start = source.index('function WeakAuras.UnitPowerDisplayMod')
    end = source.index('function WeakAuras.GetNumSetItemsEquipped', start)
    lua.execute(source[start:end])
    lua.globals().powerPrototype = lua.execute('return ' + prototype('Power'))
    lua.execute('''
    local trigger=ReboundAuraTemplates:Build().c[1].triggers[1].trigger
    local value,total=powerPrototype.durationFunc(trigger)
    assert(value==1.7 and total==5)
    rawPower=50; value,total=powerPrototype.durationFunc(trigger); assert(value==5 and total==5)
    rawPower=0; value,total=powerPrototype.durationFunc(trigger); assert(value==0 and total==5)
    ''')
    lua.execute('''
    function UnitStagger() return 25000 end
    function UnitHealthMax() return 100000 end
    local value,total=powerPrototype.durationFunc({use_powertype=true,powertype=99,unit='player'})
    assert(value==25000 and total==100000) -- native Stagger, not energy or guessed tick damage
    ''')
    lua.globals().runePrototype = lua.execute('return ' + prototype('Death Knight Rune'))
    lua.execute('''
    function GetTime() return 25 end
    function GetRuneCooldown(i) return i<=3 and 0 or 20,10 end
    WeakAuras.GetRuneCooldown=GetRuneCooldown
    local value,total,isStatic=runePrototype.durationFunc({use_rune=false})
    assert(value==3 and total==6 and isStatic)
    local duration,expiration=runePrototype.durationFunc({use_rune=true,rune=4})
    assert(duration==10 and expiration==30)
    assert(runePrototype.args[5].conditionTest({show=true,expirationTime=30},1))
    assert(not runePrototype.args[5].conditionTest({show=true,expirationTime=0},1))
    ''')
    # Run custom CLEU through the actual port's forwarding path. This port routes
    # unfiltered custom events separately from its native filtered CLEU path.
    generic=(wa / 'GenericTrigger.lua').read_text(encoding='utf-8-sig')
    start=generic.index('function WeakAuras.ScanEvents(event,')
    end=generic.index('function WeakAuras.ScanUnitEvents',start)
    lua.execute('''
    event_list={}; event_prototypes={}; genericTriggerRegisteredEvents={}
    loaded_events={COMBAT_LOG_EVENT_UNFILTERED_CUSTOM={test=true}}
    function WeakAuras.StartProfileSystem() end
    function WeakAuras.StopProfileSystem() end
    function WeakAuras.ScanEventsInternal(list,event,...) combo(comboStates,event,...) end
    ''')
    lua.execute(generic[start:end])
    lua.execute('''
    aura_env={}; comboStates={}
    WeakAuras.ScanEvents('COMBAT_LOG_EVENT_UNFILTERED_CUSTOM',100,'SPELL_CAST_SUCCESS',false,'player-guid','player',0,0,'target','target',0,0,100780)
    assert(comboStates[''] and comboStates[''].spellId==100780)
    ''')
    lua.globals().chargePrototype = lua.execute('return ' + prototype('Cooldown Progress (Spell)'))
    # Execute the actual WA cache selector and generated DK show condition.
    start=generic.index('  function WeakAuras.GetSpellCooldown(id,')
    end=generic.index('  function WeakAuras.GetSpellCharges',start)
    lua.execute('''
    spellKnown={[49020]=true}
    spellCds={FetchSpellCooldown=function() return 20,10 end}
    spellCdsRune={FetchSpellCooldown=function() return 0,0 end}
    function WeakAuras.GetSpellCharges() return nil,nil,nil end
    ''')
    lua.execute(generic[start:end])
    havoc = lua.eval("function() for _,d in ipairs(ReboundAuraTemplates:Build().c) do if d.reboundAura.key=='havoc_active' then return d.triggers[2].trigger end end end")()
    havoc_code = lua.globals().chargePrototype.init(havoc)
    for in_combat, duration in [(True,45),(False,45),(False,0)]:
        lua.execute('combat=...; spellKnown[80240]=true; local duration=select(2,...); spellCds.FetchSpellCooldown=function() return duration>0 and 20 or 0,duration end',in_combat,duration)
        assert lua.execute('state={}\n'+havoc_code+'\nreturn not not genericShowOn') == (duration>0)
    lua.execute('spellCds.FetchSpellCooldown=function() return 20,10 end')
    for ignore_rune, expected in [(False, True), (True, False)]:
        trigger=lua.table_from(dict(spellName=49020,use_exact_spellName=True,
            genericShowOn='showOnCooldown',use_matchedRune=ignore_rune))
        generated_dk=lua.globals().chargePrototype.init(trigger)
        assert lua.execute('state={}\n'+generated_dk+'\nreturn not not genericShowOn') == expected
    # Restore the charge fixture below; no game globals are modified.
    generated = lua.eval('chargePrototype.init(ReboundAuraTemplates:Build().c[3].triggers[1].trigger)')
    lua.execute('''
    function WeakAuras.GetSpellCooldown(spell,runes,gcd,ignoreKnown,track)
      assert(spell==17962 and gcd==false and ignoreKnown==false and track=='charges')
      return 20,12,false
    end
    function WeakAuras.GetSpellCharges(spell,ignoreKnown) return 1,2,0 end
    ''')
    lua.execute('state={}\n' + generated + '\nassert(charges==1 and maxCharges==2 and state.duration==12 and state.expirationTime==32)')
    # Execute the installed schema26 symbol expansion with independent pet and cast states.
    wa_core=(wa/'WeakAuras.lua').read_text(encoding='utf-8-sig')
    # Use this client's actual first-active selector. Only the event states
    # are synthetic. The same display must switch sources without a new icon.
    first=wa_core.index('local newActiveTrigger = triggerState[id].activeTriggerMode')
    last=wa_core.index('local oldShow = triggerState[id].show',first)
    select_source=lua.execute("""
    return function(t,spec,key)
      local ts
      for _,d in ipairs(ReboundAuraTemplates:Build(ReboundAuraPackages[spec or 267]).c) do
        if d.reboundAura.key==(key or 'havoc_active') then ts=d.triggers end
      end
      local show=assert(loadstring('return '..ts.customTriggerLogic))()
      if not show(t) then return 0 end
      local WeakAuras={trigger_modes={first_active=-10}}
      local id=1
      local triggerState={{activeTriggerMode=ts.activeTriggerMode,numTriggers=#ts,triggers=t}}
    """+wa_core[first:last]+"""
      return newActiveTrigger
    end""")
    for flags,expected_source in [([True,True,True,True],1),([False,True,True,True],2),
                         ([False,False,True,True],0),([True,False,True,False],1)]:
        assert select_source(lua.table_from(flags))==expected_source
    for flags,expected in [([True,True,True],1),([False,True,True],2),([False,False,True],0)]:
        assert select_source(lua.table_from(flags),581,'aura_178740')==expected
    lua.execute(wa_core[wa_core.index('local function ReplaceValuePlaceHolders'):wa_core.index('function WeakAuras.IsTriggerActive')])
    lua.execute('WeakAuras.dynamic_texts={p='+prototype('p')+'}')
    lua.execute('''
    local byKey={}
    for _,d in ipairs(ReboundAuraTemplates:Build(ReboundAuraPackages[253]).c) do byKey[d.reboundAura.key]=d end
    local buff=byKey.aura_217200
    assert(not byKey.cd_217200 and buff.reboundAura.lane=='core')
    local init=chargePrototype.init(buff.triggers[2].trigger)
    local run=assert(loadstring(init..' return genericShowOn,charges,maxCharges'))
    function GetTime() return 25 end
    for available=0,2 do
      function WeakAuras.GetSpellCooldown(id,_,gcd,ignore,track)
        assert(id==217200 and not gcd and track=='charges')
        if available==2 then return 0,0,false end
        return 20,12,false
      end
      function WeakAuras.GetSpellCharges()return available,2,0 end
      state={}
      state.show,state.charges,state.maxCharges=run()
      assert(state.show)
      local region={state=state,states={[2]=state},progressPrecision=0}
      assert(WeakAuras.ReplacePlaceHolders(buff.subRegions[3].text_text,region)==available..'/2')
      local remaining=WeakAuras.ReplacePlaceHolders(buff.subRegions[2].text_text,region)
      assert(remaining==(available==2 and ' ' or '7'))
      region.state={show=true,stacks=3}
      assert(WeakAuras.ReplacePlaceHolders(buff.subRegions[3].text_text,region)==available..'/2')
    end
    for stacks=1,3 do
      local region={state={show=true,stacks=stacks}}
      assert(WeakAuras.ReplacePlaceHolders(buff.subRegions[1].text_text,region)==stacks..'/3')
    end
    for _,child in ipairs(ReboundAuraTemplates:Build(ReboundAuraPackages[581]).c) do
      if child.reboundAura.key=='aura_203819' then
        local cd=child.triggers[2].trigger
        assert(cd.spellName==203720 and cd.track=='charges')
        local code=assert(loadstring(chargePrototype.init(cd)..' return genericShowOn,charges,maxCharges'))
        for available=0,2 do
          function WeakAuras.GetSpellCooldown(id,_,gcd,ignore,track)
            assert(id==203720 and not gcd and track=='charges')
            if available==2 then return 0,0,false end
            return 20,15,false
          end
          function WeakAuras.GetSpellCharges()return available,2,0 end
          state={}
          state.show,state.charges,state.maxCharges=code()
          assert(state.show==(available<2))
          if state.show then
            local region={state=state,states={[2]=state},progressPrecision=0}
            assert(WeakAuras.ReplacePlaceHolders(child.subRegions[2].text_text,region)==available..'/2')
          end
        end
      end
    end
    for _,child in ipairs(ReboundAuraTemplates:Build(ReboundAuraPackages[265]).c) do
      if child.reboundAura.key=='aura_30108' then
        local region={state={show=true,matchCount=4}}
        assert(WeakAuras.ReplacePlaceHolders(child.subRegions[1].text_text,region)=='4')
      end
    end
    ''')
    print('PASS: installed WA cooldown and text code renders 0/2, 1/2, 2/2, recharge time, and independent 1/3 to 3/3 pet stacks (mock state).')
    buff = (wa / 'BuffTrigger2.lua').read_text(encoding='utf-8-sig')
    # Reproduce the installed port's multi/showOne decision including its
    # no-match fallback, rather than feeding an assumed false into trigger 1.
    def section(start,end):
        i=buff.index(start)
        return buff[i:buff.index(end,i)]
    count=source.split('  count = [[',1)[1].split(']]',1)[0]
    multi_visible=lua.execute(
        section('local function IsGroupTrigger(', 'local function ReferenceMatchData(')
        +section('local function SatisfiesGroupMatchCount(', 'local function TriggerInfoApplies(')
        +"""
        return function(n,legacy)
          local trigger
          for _,d in ipairs(ReboundAuraTemplates:Build().c) do
            if d.reboundAura.key=='havoc_active' then trigger=d.triggers[1].trigger end
          end
          if legacy then trigger.useMatch_count=nil end
          local WeakAuras={function_strings={count=[["""+count+"""]]},
            LoadFunction=function(s)return assert(loadstring(s))()end}
          local function GreaterEqualOne(n)return n>=1 end
        """+section('local matchCountFunc\n      if HasMatchCount','local effectiveIgnoreSelf')+"""
          local triggerInfo={combineMode='showOne',matchCountFunc=matchCountFunc}
          local function FindBestMatchData()return n>0 and {} or nil,n,n end
          local function UpdateStateWithMatch()return true end
          local function UpdateStateWithNoMatch()return true end
          local function RemoveState()return false end
          local updated
        """+section('if triggerInfo.combineMode == "showOne" then','elseif triggerInfo.combineMode == "showClones" then')+"""
          end
          return updated
        end""")
    assert multi_visible(0,True)  # v12 kept the empty fallback visible
    for matches,cooling,expected in [(1,True,1),(0,True,2),(0,False,0)]:
        assert select_source(lua.table_from([multi_visible(matches,False),cooling,True]))==expected
    print('PASS: installed WA multi-match filter and first-active selector, Havoc effect -> cooldown -> hidden (mock events).')
    start=buff.index('local function GetAllUnits(unit)')
    end=buff.index('local function UpdateGroupCountFor',start)
    lua.execute(buff[start:end]+'\nActualGroupUnits=GetAllUnits')
    lua.execute('''
    WeakAuras.partyUnits={'party1','party2'}; WeakAuras.raidUnits={'raid1','raid2','raid3'}
    function IsInRaid() return inRaid end
    function GetNumGroupMembers() return 3 end
    function GetNumSubgroupMembers() return partySize end
    inRaid=false;partySize=0
    local units=ActualGroupUnits('group'); assert(units()=='player' and units()==nil)
    partySize=2;units=ActualGroupUnits('group')
    assert(units()=='player' and units()=='party1' and units()=='party2' and units()==nil)
    inRaid=true;units=ActualGroupUnits('group')
    assert(units()=='raid1' and units()=='raid2' and units()=='raid3' and units()==nil)
    ''')
    assert 'trigger.useExactSpellId and trigger.auraspellids' in buff
    assert 'trigger.ownOnly' in buff and 'trigger.matchesShowOn == "showAlways"' in buff
    # Exercise this port's actual Aura(s) Found condition used by the Life Tap warning.
    condition_start = buff.index('result["buffed"] = {')
    condition_end = buff.index('\n    }', condition_start)
    block = buff[condition_start:condition_end]
    fn = block[block.index('function(state, needle)'):].rstrip()
    lua.globals().buffFound = lua.execute('return ' + fn)
    lua.execute('''
    assert(buffFound({show=true,active=false},0)) -- Missing condition is true only without the buff
    assert(not buffFound({show=true,active=true},0))
    assert(not buffFound({show=false,active=false},0))
    ''')
    start = source.index('function WeakAuras.CheckTalentByIndex(')
    end = source.index('\nend', start) + len('\nend')
    lua.execute('''
    ceil=math.ceil
    function GetTalentInfo(row,column)
      return nil,nil,nil,selectedRow==row and selectedColumn==column
    end
    ''')
    lua.execute(source[start:end])
    lua.execute('''
    selectedRow=2; selectedColumn=3; assert(WeakAuras.CheckTalentByIndex(6))
    selectedColumn=1; assert(not WeakAuras.CheckTalentByIndex(6))
    selectedColumn=2; assert(WeakAuras.CheckTalentByIndex(5))
    ''')
    print('PASS: installed WA Power/Stagger, solo/party/raid iteration, Rune, CLEU forwarding, charge and aura field support; source-backed mocks, not live acceptance.')

    # Execute the installed port's real import coroutine with mocked UI/storage.
    # This reproduces the reported nil child at parent-button creation, a phase
    # not exercised by a mock of WeakAuras.Import alone.
    transmission = (wa / 'Transmission.lua').read_text(encoding='utf-8-sig')
    start = transmission.index('local function install(')
    end = transmission.index('ItemRefTooltip:HookScript', start)
    import_source = transmission[start:end]
    trial = LuaRuntime()
    trial.execute('''
    tinsert=table.insert; displays={}; importing=false
    function CopyTable(v)
      if type(v)~='table' then return v end
      local out={}; for k,x in pairs(v) do out[k]=CopyTable(x) end; return out
    end
    function GetSpellTexture(id) return id end
    buttonAnchor={Hide=function() end}; thumbnailAnchor={}
    ItemRefTooltip={Hide=function() pendingData={} end}
    WeakAuras={}
    function WeakAuras.LoadOptions() return true end
    function WeakAuras.ShowOptions() end
    function WeakAuras.CloseImportExport() end
    function WeakAuras.SetImporting(v) importing=v end
    function WeakAuras.FindUnusedId(id) assert(not displays[id]); return id end
    function WeakAuras.Add(data) displays[data.id]=data end
    function WeakAuras.Update(data,patch)
      assert(patch==nil) -- Empty-parent completion preserves its settings.
      displays[data.id]=data
    end
    function WeakAuras.SetHistory() end
    function WeakAuras.GetData(id) return displays[id] end
    function WeakAuras.GetDataByUID(uid)
      for _,data in pairs(displays) do if data.uid==uid then return data end end
    end
    function WeakAuras.NewDisplayButton(data)
      -- ReloadTriggerOptions line 3018 in the installed Options addon.
      for _,id in pairs(data.controlledChildren or {}) do
        local childData=WeakAuras.GetData(id)
        local count=#childData.triggers
      end
    end
    function WeakAuras.GetDisplayButton()
      return {SetGroup=function() end,SetGroupOrder=function() end,
        callbacks={UpdateExpandButton=function() end}}
    end
    function WeakAuras.UpdateGroupOrders() end
    function WeakAuras.UpdateDisplayButton() end
    function WeakAuras.ReloadGroupRegionOptions() end
    function WeakAuras.SortDisplayButtons() end
    function WeakAuras.PickDisplay(id) return id end
    checkButtons={newchildren={GetChecked=function() return true end},
      oldchildren={GetChecked=function() return true end},
      arrangement={GetChecked=function() return true end}}
    ''')
    for name in ['AuraDefinitions.lua', 'AuraTemplates.lua']:
        trial.execute((ROOT / 'addon/ReboundBridge' / name).read_text(encoding='utf-8'))
    trial.execute(import_source + '\nRunActualImport=importPendingData')
    trial.execute('''
    local function run(payload,old)
      pendingData={newData={[0]=payload.d},mode=old and 2 or 1,oldData=old and {[0]=old} or nil,added=#payload.c}
      for i,child in ipairs(payload.c) do pendingData.newData[i]=child end
      local co=coroutine.create(RunActualImport)
      while coroutine.status(co)~='dead' do
        local ok,err=coroutine.resume(co)
        if not ok then return false,err end
      end
      return true
    end
    local old=ReboundAuraTemplates:Build()
    for _,child in ipairs(old.c) do
      table.insert(old.d.controlledChildren,child.id); child.parent=old.d.id
    end
    local ok,err=run(old)
    assert(not ok and tostring(err):find('childData',1,true),tostring(err))
    assert(displays[old.d.id] and not displays[old.c[1].id])
    displays={}; importing=false
    local fixed=ReboundAuraTemplates:Build()
    ok,err=run(fixed); assert(ok,tostring(err))
    assert(not importing and #displays[fixed.d.id].controlledChildren==#fixed.c)
    for i,child in ipairs(fixed.c) do
      assert(displays[child.id].parent==fixed.d.id)
      assert(displays[fixed.d.id].controlledChildren[i]==child.id)
    end
    displays={}
    for specId,definitions in pairs(ReboundAuraPackages) do
      local candidate=ReboundAuraTemplates:Build(definitions)
      ok,err=run(candidate); assert(ok,tostring(err))
      assert(#displays[candidate.d.id].controlledChildren==#candidate.c)
      for _,child in ipairs(candidate.c) do assert(displays[child.id].parent==candidate.d.id) end
    end
    displays={}
    local recovery=ReboundAuraTemplates:Build()
    local oldGroup=CopyTable(recovery.d); oldGroup.xOffset=321
    displays[oldGroup.id]=oldGroup
    recovery.d=CopyTable(oldGroup)
    ok,err=run(recovery,oldGroup); assert(ok,tostring(err))
    assert(displays[oldGroup.id].xOffset==321 and #displays[oldGroup.id].controlledChildren==#recovery.c)
    assert(not importing)
    ''')
    print('PASS: actual local WA import coroutine reproduces 0.18.0 nil child; all 36 fresh groups coexist; fixed fresh import and empty-parent update install all defined children, preserving position (mock UI/storage).')
