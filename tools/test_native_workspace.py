"""Bar-first placement, actual bindings and full unbound snapshot round trips (mock)."""
from pathlib import Path
import runpy
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/test_loadouts.py'))['lua']
for name in ['ActionSlots.lua','PlannerData.lua','Planner.lua','NativeWorkspace.lua']:
 lua.execute((ROOT/'addon/ReboundBridge'/name).read_text(encoding='utf-8'))
lua.execute(r"""
local g,ui=ReboundGuide,ReboundNativeWorkspace
local names,ids={},{}
for _,cat in pairs(ReboundPlannerData)do for id,a in pairs(cat.actions)do names[id]=a.name;ids[a.name]=id end end
function GetSpellInfo(v)local id=type(v)=='number' and v or ids[v];return names[id] or ('Spell '..tostring(v)),nil,'icon',nil,nil,nil,id end
local sid=267
function GetSpecializationInfo()return sid end
function GetTalentInfo()return nil,nil,nil,false end
function IsPassiveSpell()return false end
function GetNumBindings()local n=0;for _ in pairs(bindings)do n=n+1 end;return n end
function GetBinding(i)local keys={};for k in pairs(bindings)do keys[#keys+1]=k end;table.sort(keys);return bindings[keys[i]],'TEST',keys[i]end
ReboundSpellbook={Collect=function()return {{kind='spell',id=29722,name='Incinerate'},{kind='spell',id=17962,name='Conflagrate'},{kind='spell',id=6201,name='Create Healthstone'}}end}
local function reset()
 fresh();ReboundPlannerDB=nil;macros={};bindings={};slots={};ReboundSettings.nativeMouseover=false
 local db=ElvUI[1].data.profile;db.movers={sentinel='KEEP'}
 for bar=1,6 do db.actionbar['bar'..bar]={enabled=true,buttons=12,alpha=.73,paging={custom='KEEP'},visibility='custom visibility',buttonsize=37};db.movers['ElvAB_'..bar]='CUSTOM '..bar end
 return db
end
local function same(a,b)
 if type(a)~=type(b)then return false end
 if type(a)~='table'then return a==b end
 for k,v in pairs(a)do if not same(v,b[k])then return false end end
 for k in pairs(b)do if a[k]==nil then return false end end
 return true
end
reset()
slots[49]={kind='spell',id=29722};slots[50]={kind='spell',id=29722} -- preserve duplicate and position
macros[1]={name='Personal',body='/use 13\n/cast Incinerate'};slots[13]={kind='macro',id=1}
bindings={E='MULTIACTIONBAR2BUTTON1',Q='MULTIACTIONBAR2BUTTON3',W='MOVEFORWARD',F8='TOGGLEBAG1',['CTRL-SHIFT-6']='MULTIACTIONBAR2BUTTON2'}
local before=g:CaptureWorkspace();local review=ui:Preview()
ui:Apply(review)
assert(slots[49].id==29722 and slots[50].id==29722 and not slots[51])
assert(slots[13].id==1 and macros[1].body=='/use 13\n/cast Incinerate')
local after=g:CaptureWorkspace();assert(same(before.keys,after.keys) and same(before.profile,after.profile))
assert(GetMacroIndexByName('RB_Use13')>0 and GetMacroIndexByName('RB_Use14')>0)
assert(#g:WorkspaceRows()==0)
local _,count=GetNumMacros();ui:Apply(ui:Preview());local _,countAfter=GetNumMacros();assert(count==countAfter)
assert(same(after.slots,g:CaptureWorkspace().slots))
-- Manual edits between preview/apply are rejected, even on untouched slots/keys.
review=ui:Preview();slots[1]={kind='spell',id=99};assert(not pcall(ui.Apply,ui,review));slots[1]=nil
review=ui:Preview();bindings.Z='JUMP';assert(not pcall(ui.Apply,ui,review));bindings.Z=nil
-- Save / restore keeps unbound actions too.
ui:Save();local saved=g:CaptureWorkspace();slots[49]=nil;ui:RestoreSaved();assert(same(saved.slots,g:CaptureWorkspace().slots))
-- Full relevant bars fail without moving a single existing action.
reset();for slot=25,72 do slots[slot]={kind='spell',id=900000+slot}end
assert(not pcall(ui.Preview,ui));assert(slots[49].id==900049)
-- Profile-update failure restores slots and existing keys.
reset();slots[49]={kind='spell',id=29722};bindings.E='MULTIACTIONBAR2BUTTON1'
local rollback=g:CaptureWorkspace();local called=0
ElvUI[1].UpdateAll=function()called=called+1;if called==1 then error('profile failure')end end
assert(not pcall(ui.Apply,ui,ui:Preview()));assert(same(rollback.slots,g:CaptureWorkspace().slots));assert(bindings.E=='MULTIACTIONBAR2BUTTON1')
-- All specs: reserve all active-capable tiers; upgrade in place; repeat/talent swap is stable.
local tiers=0
ReboundSpellbook.Collect=function()return {}end
for spec in pairs(ReboundPlannerData)do
 sid=spec;reset()
 local groups=ReboundActionSlots:Groups(spec)
 local first=groups[1]
 if first then slots[49]={kind='spell',id=first.choices[1].id};bindings.E='MULTIACTIONBAR2BUTTON1' end
 ui:Apply(ui:Preview())
 if first then assert(slots[49].kind=='macro' and GetMacroInfo(slots[49].id)=='RB_T'..spec..'R'..first.row and bindings.E=='MULTIACTIONBAR2BUTTON1')end
 local placed=g:CaptureWorkspace()
 for _,group in ipairs(groups)do assert(GetMacroIndexByName('RB_T'..spec..'R'..group.row)>0);tiers=tiers+1 end
 assert(#g:WorkspaceRows()==0)
 function GetTalentInfo(row,col)return nil,nil,nil,col==2 end
 assert(#g:WorkspaceRows()==0);ui:Apply(ui:Preview());assert(same(placed.slots,g:CaptureWorkspace().slots))
 function GetTalentInfo()return nil,nil,nil,false end
end
assert(tiers==195);workspaceTalentCases=tiers
-- Native ElvUI binding delegation; registered slash handlers may live in __index.
sid=267;reset();local bound=false;ElvUI[1].GetModule=function()return {ActivateBindMode=function()bound=true end}end
ui:Bind();assert(bound)
local opened=false;SlashCmdList=setmetatable({},{__index={DETAILS=function(arg)assert(arg=='options');opened=true end}})
ui:OpenTool('/details');assert(opened);assert(not pcall(ui.OpenTool,ui,'/absent'))
""")
print('PASS: additive placement, exact key/profile/position preservation, reserved empty buttons, duplicate/personal macro retention, no-op repeat, stale previews, rollback, equipment slots and all 195 talent tiers / 36 specs (mock).')
