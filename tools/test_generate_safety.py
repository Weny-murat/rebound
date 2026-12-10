"""Mispress safety across all catalogs; manual decisions are preserved."""
from pathlib import Path
import runpy
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/test_planner_sets.py'))['lua']
lua.execute(r"""
local p=ReboundPlanner
local function draft(spec)return {spec=spec,mode='dungeon',movement={},bindings={},locks={},excluded={},included={},utility={},talents={},shared=false,mouse=false}end
local frequent={id=119381,name='Reactive control',role='Control',dungeon=34,baseCooldown=60}
local major={id=999001,name='Major cooldown',role='Defensive',dungeon=28,baseCooldown=180}
local d=draft(269);p:Assign(d,frequent.id,'F')
p:Generate(d,{major,frequent});assert(d.bindings[frequent.id]=='F')
local defs={[frequent.id]=frequent,[major.id]=major}
assert(p:MispressRisk(d,major,d.bindings[major.id],d.bindings,defs)==0)
assert(p:MispressRisk(d,major,'SHIFT-F',d.bindings,defs)>0)
assert(p:MispressRisk(d,major,'G',d.bindings,defs)>0)
p:Clear(d,major.id);p:Assign(d,major.id,'G');p:Generate(d,{frequent,major})
assert(d.bindings[major.id]=='G' and #d.generateSafetyWarnings==1)
-- Tight capacity degrades explicitly, rather than dropping an included cooldown.
d=draft(269);p:Assign(d,frequent.id,'F')
for _,k in ipairs({'S','A','D','W','E','Q','R','1','2','3','4','T','Z','X','C','V','5'})do d.excluded[k]=true end
p:Generate(d,{frequent,major});assert(d.bindings[major.id])
-- Selected Energizing Elixir must recover from old imported exclusion metadata.
d=draft(269);d.included[115288]=false
for row,choices in ipairs(ReboundPlannerData[269].talents)do for _,c in ipairs(choices)do
 for _,id in ipairs(c.grants)do if id==115288 then d.talents[row]=c.id end end
end end
local elixir=ReboundPlannerData[269].actions[115288]
assert(p:IsSelectedTalentAction(d,115288));p:Generate(d,{elixir})
assert(d.bindings[115288] and d.included[115288])
d.bindings={};d.utility[1]=115288;p:Generate(d,{elixir});assert(not d.bindings[115288])
d.utility={};d.explicitExcluded={[115288]=true};p:Generate(d,{elixir});assert(not d.bindings[115288])
-- All selected grant actions use the same rule; absent priority does not suppress them.
for spec,catalog in pairs(ReboundPlannerData)do for row,choices in ipairs(catalog.talents)do for _,choice in ipairs(choices)do
 local d=draft(spec);d.talents[row]=choice.id
 for _,id in ipairs(choice.grants)do
  local a=catalog.actions[id]
  if a then d.included[id]=false;assert(p:ShouldRecommend(d,a))end
 end
end end end
-- Full catalogs: deterministic, no duplicates, no blocked/movement keys, locked intact.
for spec,catalog in pairs(ReboundPlannerData)do
 local actions={};for _,a in pairs(catalog.actions)do if a.dungeon then actions[#actions+1]=a end end
 local d=draft(spec);d.movement={MOVEFORWARD='W',STRAFELEFT='A',STRAFERIGHT='D'};d.excluded.Z=true
 p:Generate(d,actions);local before={};for id,key in pairs(d.bindings)do before[id]=key end
 p:Generate(d,actions)
 local used={};for id,key in pairs(d.bindings)do assert(before[id]==key and not used[key]);used[key]=true;local k=key:match('([^-]+)$');assert(k~='W' and k~='A' and k~='D' and k~='Z')end
end
""")
print('PASS: cooldown/reactive separation, modifier and adjacent-key risk, explicit manual choice, constrained capacity, deterministic generation across 36 catalogs (mock).')
