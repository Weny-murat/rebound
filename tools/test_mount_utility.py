"""Mount picker -> V5 Utility macro, with real addon code and mocked Legion APIs."""
from pathlib import Path
import runpy
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/test_planner_sets.py'))['lua']
lua.execute('''
function GetSpecializationInfo()return 267 end
C_MountJournal={GetMountIDs=function()return {42,43,44,45}end,GetMountInfoByID=function(id)
 return 'Mount '..id,id*100,'icon',false,id~=44,nil,nil,nil,nil,false,id~=45
end}
local p=ReboundPlanner;local d=p:Draft();d.utility={};d.bindings={}
assert(#p:CollectedMounts()==3)
local flying=p:MountMacro(d,42,'flying');assert(flying.kind=='macro' and d.mountChoices.flying.id==42)
assert(not pcall(p.MountMacro,p,d,45,'ground'))
local ground=p:MountMacro(d,43,'ground');local water=p:MountMacro(d,44,'water')
local smart=p:SmartMountMacro(d)
assert(smart.body:find('[nomounted,nocombat,swimming]',1,true))
assert(smart.body:find('[nomounted,nocombat,flyable]',1,true))
assert(smart.name==p:SmartMountMacro(d).name)
p:PlaceUtility(d,1,flying);p:PlaceUtility(d,1,p:MountMacro(d,42,'flying'))
assert(not pcall(p.PlaceUtility,p,d,1,ground))
p:PlaceUtility(d,2,ground);p:PlaceUtility(d,3,water);p:PlaceUtility(d,4,smart)
local payload=p:Export(d,p:Actions(d));assert(payload:match('^REBOUND_SET:5:70305'))
local set=ReboundLoadouts:Decode(payload)
assert(set.utility[1].body==flying.body and set.utility[4].body==smart.body)
assert(not pcall(ReboundLoadouts.Decode,ReboundLoadouts,payload:gsub('REBOUND_SET:5','REBOUND_SET:4')))
set.native=true;local review=ReboundLoadouts:Review(set);assert(review:find(flying.body,1,true))
local built=p:BuildSet(d);local loaded=p:LoadSet(built)
assert(loaded.mountChoices.flying.id==42 and loaded.utility[1].displayName=='Mount 42')
assert(not pcall(p.CustomUtilityMacro,p,'TooLongMacroNameHere','/use 13'))
assert(not pcall(p.CustomUtilityMacro,p,'Test',string.rep('x',256)))
-- Right-click selection callback prepares a draft and does not CreateMacro/cast.
p:ShowEditor();buttons['Utility bar'].OnClick();buttons['Mounts'].OnClick()
buttons['Mount 42'].OnClick(buttons['Mount 42'],'RightButton')
assert(buttons['Use as flying mount']:IsShown())
buttons['Use as flying mount'].OnClick()
assert(p:Draft().utility[1].name==flying.name) -- existing mount stays in its slot
-- Choose an empty slot through the actual Utility editor.
local slot
for _,o in ipairs(plannerObjects)do if rawget(o,'text')=='5\\nEmpty' then slot=o end end
assert(slot);slot.OnClick(slot,'LeftButton')
assert(p:Draft().utility[5].name==flying.name and not p:Draft().utility[1])
buttons['Macro draft'].OnClick();buttons['Trinket 1'].OnClick();buttons['Use draft'].OnClick()
assert(p:Draft().utility[1].body=='#showtooltip 13\\n/use 13') -- added immediately, no second click
local slot6;for _,o in ipairs(plannerObjects)do if rawget(o,'text')=='6\\nEmpty' then slot6=o end end
slot6.OnClick(slot6,'LeftButton');assert(p:Draft().utility[6].body=='#showtooltip 13\\n/use 13')
buttons['Done'].OnClick();assert(ReboundCompactPlanner:IsShown())
local seen=false
for _,o in ipairs(plannerObjects)do
 if rawget(o,'plannerParent')==ReboundCompactPlanner and rawget(o,'description')=='Utility 6 / RB_Use13' then assert(o:IsShown());seen=true end
end
assert(seen)
-- The main preview contains both keys and Utility; no second Utility apply.
local originalOpen=ReboundLoadouts.Open
local combined
ReboundLoadouts.Open=function(_,payload)combined=ReboundLoadouts:Decode(payload)end
buttons['Preview'].OnClick()
assert(combined.utility[5].name==flying.name and combined.utility[6].body=='#showtooltip 13\\n/use 13')
ReboundLoadouts.Open=originalOpen
local full={utility={},bindings={},macroActions={}}
for i=1,12 do full.utility[i]={kind='macro',name='Full'..i,body='/use 13'}end
assert(not pcall(p.AddUtility,p,full,{kind='macro',name='Extra',body='/use 14'}))
for i=1,12 do assert(full.utility[i].name=='Full'..i)end
''')
print('PASS: collected/filtered mounts, role choices, stable macros, V5 round-trip, bounds and right-click UI (no game writes).')

# A clean runtime exercises actual Loadouts Apply + native placement + restore.
live=runpy.run_path(str(ROOT/'tools/test_loadouts.py'))['lua']
live.execute('''
fresh();ReboundLoadoutDB=nil
function GetSpecializationInfo()return 261 end
local payload='REBOUND:4:70305\\nMOVE:MOVEFORWARD=NONE\\nMOVE:MOVEBACKWARD=NONE\\nMOVE:TURNLEFT=NONE\\nMOVE:TURNRIGHT=NONE\\nMOVE:STRAFELEFT=NONE\\nMOVE:STRAFERIGHT=NONE'
local row={kind='macro',name='RBM_4200',body='#showtooltip\\n/cast [nomounted,nocombat] Horse'}
local set={name='Mounts',spec=261,talents={},native=true,mouseover=false,fixedPositions=true,payload=payload,utility={[1]=row}}
local api=ReboundLoadouts
local text=api:Review(set);assert(text:find(row.body,1,true))
api:Open(payload,set);assert(not buttons['Apply'].disabled);buttons['Apply'].OnClick();api:Tick(.4)
local macro=GetMacroIndexByName(row.name);assert(macro and macro>0)
local kind,id=GetActionInfo(13);assert(kind=='macro' and id==macro)
assert(GetBindingAction('F1')=='')
local _,count=GetNumMacros()
api:Apply(set);api:Tick(.4);local _,again=GetNumMacros();assert(count==again)
local before=GetBindingAction('E')
local changed={name='Changed',spec=261,talents={},native=true,payload=payload,utility={[1]={kind='macro',name=row.name,body='/use 13'}}}
assert(not pcall(api.Apply,api,changed));assert(GetBindingAction('E')==before)
combat=true;assert(not pcall(api.Apply,api,set));combat=false
ReboundGuide:Restore();assert(GetActionInfo(13)==nil)
assert(GetMacroIndexByName(row.name)==macro) -- retained by the established recovery policy
''')
print('PASS: actual addon Apply creates one macro, places Bar 6 without a key, reuses it, rejects personal edits/combat and restores slots (mock client).')
