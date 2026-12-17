"""Local 0.25 draft compatibility; mock game APIs, no SavedVariables access."""
from pathlib import Path
import runpy
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/test_planner_sets.py'))['lua']
lua.execute("""
local p=ReboundPlanner
local raid=p:Draft('raid')
raid.bindings={[-1000000]='S'};raid.locks={};raid.included={};raid.movement={};raid.excluded={}
raid.name='Old Raid';raid.macroActions={};raid.macros={[-1000000]={name='Old Burst',body='/use 13',priority=12,replaces=29722}}
raid.local025MacrosMigrated=nil
local dungeon={spec=267,mode='dungeon',name='Old M+',bindings={},locks={},included={},excluded={},movement={},talents={},talentSpells={},plannedTalents=true}
ReboundPlannerDB={drafts={[267]=raid},modes={[267]={raid=raid,dungeon=dungeon}}}
local migrated=p:Draft('raid');assert(migrated~=raid)
local visible=false;for _,a in ipairs(p:Actions(migrated))do if a.id==-1000000 then visible=true end end
assert(visible and migrated.locks[-1000000] and migrated.explicitExcluded[29722])
p:Generate(migrated,p:Actions(migrated));assert(migrated.bindings[-1000000]=='S' and not migrated.bindings[29722])
local export=p:Export(migrated,p:Actions(migrated));assert(export:find('CUSTOM:4F6C64204275727374:2F757365203133=S',1,true))
assert(p:Draft('dungeon').name=='Old M+')
p:Reset(p:Draft('dungeon'));assert(p:Draft('dungeon').name~='Old M+')
assert(ReboundPlannerDB.modes[267].dungeon.name=='Old M+')
assert(raid.macros[-1000000].priority==12 and not raid.macroActions[-1000000])
assert(p:Draft('raid').bindings[-1000000]=='S')
""")
print('PASS: local 0.25 both modes, custom macro text/key, replacement exclusion, reset idempotency and intact old records (mock).')
