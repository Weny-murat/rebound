"""Exercise Actions -> Generate for every talent choice/spec/mode and old flags."""
from pathlib import Path
import runpy
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/test_action_slots.py'))['lua']
lua.execute(r"""
local p=ReboundPlanner;local cases,grants=0,0
function GetSpellInfo(id)return 'Spell '..id end
function IsPassiveSpell()return false end
for sid,catalog in pairs(ReboundPlannerData)do
 local talentIds={}
 for _,choices in ipairs(catalog.talents)do for _,c in ipairs(choices)do for _,id in ipairs(c.grants)do talentIds[id]=true end end end
 ReboundSpellbook.Collect=function()
  local book={};for id,a in pairs(catalog.actions)do if id>0 and not talentIds[id]then book[#book+1]={id=id,name=a.name,kind='spell'}end end;return book
 end
 for _,mode in ipairs({'raid','dungeon'})do for row,choices in ipairs(catalog.talents)do for _,choice in ipairs(choices)do
  local d={spec=sid,mode=mode,bindings={},locks={},included={},excluded={},movement={MOVEFORWARD='W',STRAFELEFT='A',STRAFERIGHT='D'},utility={},imported={},macroActions={},talents={},talentSpells={},shared=false,pet='none'}
  for r,cs in ipairs(catalog.talents)do d.talents[r]=cs[1].id end;d.talents[row]=choice.id
  for id in pairs(catalog.actions)do d.included[id]=false end
  local actions=p:Actions(d);local visible={};for _,a in ipairs(actions)do visible[a.id]=a end
  local replaced={};for r,cs in ipairs(catalog.talents)do for _,c in ipairs(cs)do if d.talents[r]==c.id then for _,id in ipairs(c.replaces)do replaced[id]=true end end end end
  p:Generate(d,actions)
  for _,a in ipairs(actions)do
   if p:Priority(d,a)~=nil then assert(d.bindings[a.id],sid..' legacy flag suppressed recommended action '..a.id)end
  end
  for _,id in ipairs(choice.grants)do if not replaced[id] then
   assert(visible[id],sid..' missing selected action '..id)
   assert(d.bindings[id],sid..' unassigned selected action '..id..' '..mode)
   grants=grants+1
  end end
  for id in pairs(replaced)do assert(not visible[id],sid..' replaced action leaked '..id)end
  cases=cases+1
 end end end
end
-- Missing catalog definition and temporarily uncached spell name cannot silently drop a selected action.
local sid=267;local c=ReboundPlannerData[sid].talents[7][2];local id=c.grants[1];assert(id)
local original=ReboundPlannerData[sid].actions[id];ReboundPlannerData[sid].actions[id]=nil
ReboundSpellbook.Collect=function()return {}end
function GetSpellInfo()return nil end
local d={spec=sid,mode='raid',bindings={},locks={},included={[id]=false},excluded={},movement={},utility={},imported={},macroActions={},talents={[7]=c.id},shared=false}
local actions=p:Actions(d);p:Generate(d,actions);assert(d.bindings[id])
ReboundPlannerData[sid].actions[id]=original
function IsPassiveSpell(value)return value==id end
for _,a in ipairs(p:Actions(d))do assert(a.id~=id)end
auditCases=cases;auditGrants=grants
""")
print('PASS: legacy false flags, selected grants, replacement filtering, missing definition/name fallback and passive filtering (mock, not live acceptance).')

print(f'Audit: {lua.globals().auditCases} cases, {lua.globals().auditGrants} selected grants.')
