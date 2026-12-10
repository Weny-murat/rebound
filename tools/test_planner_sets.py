"""Editable sets, per-mode migration and click-only planner integration (mock client)."""
from pathlib import Path
import runpy
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/test_planner_ui.py'))['lua']
lua.execute('''
function GetSpecializationInfo()return 267 end
ReboundPlannerDB=nil;ReboundLoadoutDB={sets={}}
function ReboundSpellbook:HasPlayerAction(id)for _,a in ipairs(self:Collect())do if a.kind=='spell' and a.id==id then return true end end;return false end
local p=ReboundPlanner
local raid=p:Draft();raid.native=false;raid.mouseover=false
p:Assign(raid,29722,'S');raid.locks[29722]=true;raid.excluded.E=true
-- Migrate an existing 0.24 draft without copying/losing it.
ReboundPlannerDB={drafts={[267]=raid}}
assert(p:Draft()==raid)
local dungeon=p:Draft('dungeon');assert(dungeon~=raid and not dungeon.bindings[29722])
p:Assign(dungeon,17962,'R')
assert(p:Draft('raid')==raid and raid.bindings[29722]=='S')
assert(p:Draft('dungeon').bindings[17962]=='R')
p:Reset(dungeon);assert(p:Draft('raid')==raid and raid.bindings[29722]=='S')
-- Utility is explicit, never silently overwrites, and respects locks.
assert(not pcall(p.PlaceUtility,p,raid,1,29722))
raid.locks[29722]=nil;p:PlaceUtility(raid,1,29722)
assert(raid.utility[1]==29722 and not raid.bindings[29722])
assert(not pcall(p.PlaceUtility,p,raid,1,17962))
assert(not pcall(p.PlaceUtility,p,raid,13,17962))
assert(not pcall(p.PlaceUtility,p,raid,2,-5512))
assert(not pcall(p.PlaceUtility,p,raid,2,'PORTAL'))
p:Generate(raid,p:Actions(raid));assert(not raid.bindings[29722])
p:Assign(raid,29722,'F12');assert(not raid.utility[1])
p:PlaceUtility(raid,12,29722)
raid.included[17962]=false;raid.bindings[17962]=nil
local saved=p:SaveDraft(raid,'Raid utility',true)
assert(saved.native and saved.mouseover==false and saved.utility[12]==29722)
assert(ReboundLoadoutDB.sets[267]['Raid utility'] and raid.sourceName=='Raid utility')
assert(not pcall(p.SaveDraft,p,raid,'Raid utility',true))
p:SaveDraft(raid,'Raid utility',false)
p:SaveDraft(raid,'Raid copy',true)
assert(ReboundLoadoutDB.sets[267]['Raid utility'].name=='Raid utility')
local loaded=p:LoadSet(saved)
assert(loaded~=raid and loaded.utility[12]==29722 and loaded.excluded.E)
assert(loaded.mouseover==false and loaded.mode=='raid' and loaded.included[17962]==false)
loaded.utility[12]=nil;assert(saved.utility[12]==29722)
-- A click-only set needs no spell key. Macro-free sets round trip with their layout.
loaded.bindings={};loaded.utility={[3]=29722};loaded.fixedPositions=false
local only=p:BuildSet(loaded)
assert(only.utility[3]==29722 and only.fixedPositions==false)
local decoded=ReboundLoadouts:Decode(p:Export(loaded,p:Actions(loaded)))
assert(decoded.utility[3]==29722 and decoded.fixedPositions==false)
local function hex(s)return(s:gsub('.',function(c)return string.format('%02X',string.byte(c))end))end
local body='#showtooltip\\n/use 13'
local macroLine='CUSTOM:'..hex('My Trinket')..':'..hex(body)..'=SHIFT-R'
local macroSet={name='Mixed',spec=267,native=false,mouseover=false,fixedPositions=false,talents={},utility={},payload='REBOUND:5:70305\\n29722=S\\n'..macroLine..'\\nMACRO:20707=SHIFT-F'}
local mixed=p:LoadSet(macroSet,'dungeon')
assert(mixed.mode=='dungeon' and mixed.fixedPositions==false)
local export=p:Export(mixed,p:Actions(mixed))
assert(export:find(macroLine,1,true) and export:find('MACRO:20707=SHIFT-F',1,true))
p:Generate(mixed,p:Actions(mixed))
local export2=p:Export(mixed,p:Actions(mixed))
assert(export2:find(macroLine,1,true) and export2:find('MACRO:20707=SHIFT-F',1,true))
local before=p:Draft()
local malformed={name='Bad',spec=267,native=false,talents={},payload='REBOUND:5:70305\\nITEM:123=Q',utility={}}
assert(not pcall(p.LoadSet,p,malformed));assert(p:Draft()==before)
ReboundLoadoutDB.active={['267:'..GetCurrentBindingSet()]=macroSet}
assert(p:LoadActive().name=='Mixed')
-- Editor controls and exact utility UI path. Existing game-write trap is still installed.
p:LoadSet(saved);p:ShowEditor()
buttons['Utility bar'].OnClick()
assert(buttons['Done']:IsShown())
-- Select Conflagrate, put it in slot 1, then clear with right click.
local spell,slot
for _,o in ipairs(plannerObjects)do
 if rawget(o,'text')=='Conflagrate' and rawget(o,'OnClick') then spell=o end
 if rawget(o,'text')=='1\\nEmpty' and rawget(o,'OnClick') then slot=o end
end
assert(spell and slot)
spell.OnClick(spell,'LeftButton');slot.OnClick(slot,'LeftButton')
assert(p:Draft().utility[1]==17962 and not p:Draft().bindings[17962])
slot.OnClick(slot,'RightButton');assert(not p:Draft().utility[1])
buttons['Done'].OnClick()
buttons['Save'].OnClick();buttons['Save as'].OnClick();assert(buttons['Save new set']:IsShown())
''')
print('PASS: mode migration/isolation, Save/Save as, set round trips, opaque macros, atomic rejection, active set and Utility UI (no game writes).')

# Restore the real set-review UI (the base UI test replaces Open with a spy).
lua.execute((ROOT/'addon/ReboundBridge/Loadouts.lua').read_text(encoding='utf-8'))
lua.execute("""
local p=ReboundPlanner
local d=p:Draft();d.utility={};d.native=false;d.mouseover=false
p:Assign(d,29722,'F12')
local set=p:BuildSet(d)
local applied
ReboundLoadouts.Apply=function(_,value)applied=value end
ReboundLoadouts:Open(p:Export(d,p:Actions(d)),set)
assert(not buttons['Apply'].disabled)
buttons['Apply'].OnClick()
assert(applied and applied.mouseover==false and applied.native==false and applied.planner)
local previous=p:Draft();previous.name='Before load'
p:LoadSet(applied,previous.mode)
assert(p:RestoreDraftBeforeLoad().name=='Before load')
-- Malformed action data does not discard the previous draft.
local active=p:Draft()
local bad={spec=267,name='Bad',native=true,payload='REBOUND:4:70305\\n29722=E',talents={},utility={[13]=29722}}
assert(not pcall(p.LoadSet,p,bad));assert(p:Draft()==active)
-- A saved generated binding must not become manual merely by loading it.
active.bindings={[17962]='E'};active.movement={};active.excluded={};active.utility={};active.macroActions={};active.manual=active.manual or {};active.manual[17962]=nil
active.explicitExcluded={[29722]=true}
local roundtrip=p:BuildSet(active)
local loaded=p:LoadSet(roundtrip)
assert(not (loaded.manual or {})[17962] and loaded.explicitExcluded[29722])
""")
print('PASS: reviewed Apply retains planner metadata/native/mouseover preferences; previous draft restores; malformed Utility rejected atomically.')
