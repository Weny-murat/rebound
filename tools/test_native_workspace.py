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
-- Reproduce the legacy Hunter profile: slot 3 fires on an invisible main bar.
local legacy=reset()
local E=ElvUI[1]
local oldUpdate,oldProfile=E.UpdateAll,E.data.GetCurrentProfile
local updates=0
E.UpdateAll=function()updates=updates+1 end
local anchor='BOTTOM,ElvUIParent,BOTTOM,0,'
legacy.movers.ElvAB_1=anchor..28
legacy.movers.ElvAB_2=anchor..28
legacy.movers.ElvAB_3=anchor..66
legacy.actionbar.bar1.visibility='[vehicleui][possessbar][overridebar] show; hide'
bindings['3']='ACTIONBUTTON3';slots[3]={kind='spell',id=19574}
E.data.GetCurrentProfile=function()return 'Personal' end
g:RepairWorkspaceBar();assert(updates==0)
E.data.GetCurrentProfile=function()return 'Rebound' end
g:RepairWorkspaceBar();g:RepairWorkspaceBar()
assert(updates==1 and legacy.actionbar.bar1.visibility=='[petbattle] hide; show')
assert(legacy.movers.ElvAB_1==anchor..28 and legacy.movers.ElvAB_2==anchor..66 and legacy.movers.ElvAB_3==anchor..104)
assert(legacy.movers.ElvAB_4=='CUSTOM 4' and legacy.actionbar.bar1.paging.custom=='KEEP')
assert(g:ResolveWorkspaceBinding(bindings['3']).id==19574)
for i=1,4 do
 local row=legacy.actionbar['bar'..i]
 row.buttonsize=32;row.buttonspacing=3;row.buttonsPerRow=12
end
g:RepairWorkspaceBar();g:RepairWorkspaceBar()
assert(updates==2 and legacy.movers.ElvAB_1==anchor..92 and legacy.movers.ElvAB_2==anchor..60)
assert(legacy.movers.ElvAB_3==anchor..28 and legacy.actionbar.bar3.buttonsize==29)
assert(legacy.movers.ElvAB_4=='CUSTOM 4' and legacy.actionbar.bar4.buttonsize==32)
legacy.movers.ElvAB_4=anchor..124;legacy.actionbar.bar4.buttonsize=29;legacy.actionbar.bar4.buttonspacing=2
g:RepairWorkspaceBar();assert(legacy.movers.ElvAB_1==anchor..124 and legacy.movers.ElvAB_4==anchor..28)
legacy.movers.ElvAB_1=anchor..152;g:RepairWorkspaceBar();assert(legacy.movers.ElvAB_1==anchor..152)
-- Two occupied flyouts, two mount choices and a racial already on the main bar.
local utilityDB=reset()
profiles.Rebound=utilityDB
E.data:SetProfile('Rebound')
sid=253
local draft=ReboundPlanner:Draft()
local function mount(id,name)
 return {kind='macro',name='RBM_'..id,displayName=name,body='#showtooltip '..name..'\n/cast [nomounted,nocombat] '..name}
end
draft.utility={mount(32245,'Green Wind Rider'),mount(23242,'Swift Olive Raptor'),26297}
slots[13]={kind='flyout',id=9};slots[14]={kind='flyout',id=103}
slots[3]={kind='spell',id=26297};bindings['3']='ACTIONBUTTON3'
utilityDB.actionbar.bar6.buttons=2;utilityDB.actionbar.bar6.mouseover=true
local rider,raptor=draft.utility[1],draft.utility[2]
assert(not pcall(ui.PlaceUtility,ui,1,rider))
assert(not slots[15] and slots[13].id==9 and GetMacroIndexByName(rider.name)==0)
ui:PlaceUtility(4,rider)
assert(GetMacroInfo(slots[16].id)=='RBM_32245' and not slots[15] and not slots[17])
assert(draft.utility[2]==raptor and draft.utility[3]==26297)
ui:PlaceUtility(5,raptor)
ui:PlaceUtility(3,26297)
assert(slots[13].id==9 and slots[14].id==103 and slots[15].id==26297)
assert(GetMacroInfo(slots[17].id)=='RBM_23242')
assert(slots[3].id==26297 and bindings['3']=='ACTIONBUTTON3' and not slots[49])
assert(utilityDB.actionbar.bar6.buttons==12 and not utilityDB.actionbar.bar6.mouseover)
assert(not draft.utility[1] and draft.utility[4].name=='RBM_32245' and draft.utility[5].name=='RBM_23242')
bindings.E='ELVUIBAR6BUTTON6'
assert(not pcall(ui.PlaceUtility,ui,6,29722) and not slots[18] and not slots[19])
assert(not pcall(ui.PlaceUtility,ui,1,nil) and slots[13].id==9)
local update=E.UpdateAll
local call=0
E.UpdateAll=function()call=call+1;if call==1 then error('Simulated refresh failure')end end
assert(not pcall(ui.PlaceUtility,ui,7,rider,4))
assert(slots[16] and not slots[19] and draft.utility[4] and not draft.utility[7])
assert(bindings['3']=='ACTIONBUTTON3' and slots[3].id==26297 and not g:GetState().recovery)
E.UpdateAll=update
ui:PlaceUtility(7,rider,4)
assert(not slots[16] and GetMacroInfo(slots[19].id)==rider.name and not draft.utility[4])
ui:PlaceUtility(7,nil)
assert(not slots[19] and not draft.utility[7] and GetMacroIndexByName(rider.name)>0)
slots[17]={kind='spell',id=999}
assert(not pcall(ui.PlaceUtility,ui,5,nil) and slots[17].id==999)
assert(not pcall(ui.PlaceUtility,ui,8,raptor,5) and not slots[20])
combat=true;assert(not pcall(ui.PlaceUtility,ui,8,29722));combat=false
assert(not g.utilityEdit and not ui.busy)
sid=267
E.UpdateAll=oldUpdate;E.data.GetCurrentProfile=oldProfile
-- Reproduce slot 29 with a Legion override, wrong spell, empty button and a failed retry.
do
 local rows,place,override=g.WorkspaceRows,PlaceAction,FindSpellOverrideByID
 function g:WorkspaceRows()
  return {{kind='spell',id=29722,name='Incinerate',workspaceBar=5,workspaceButton=5,
    key='BAR:5:5',clickOnly=true,liveKeys={}}}
 end
 local mode
 function PlaceAction(slot)
  if slot==29 and cursor.kind=='spell' then
   if mode=='empty' then mode='again';return end
   if mode~='again' then cursor.id=999001 end
  elseif slot==29 and mode=='fail' then return end
  place(slot)
 end
 reset()
 FindSpellOverrideByID=function(id)return id==999001 and 29722 or id end
 ui:Apply(ui:Preview())
 assert(slots[29].id==999001 and g:WorkspaceActionKey(slots[29])=='spell:29722')
 FindSpellOverrideByID=override
 reset();mode='empty';ui:Apply(ui:Preview())
 assert(slots[29].id==29722 and not cursor)
 reset();mode='wrong';ui:Apply(ui:Preview())
 assert(slots[29].kind=='macro' and g:WorkspaceActionKey(g:ReadWorkspaceAction(29))=='spell:29722')
 reset();mode='fail';slots[69]={kind='equipmentset',id=3}
 local ok,why=pcall(ui.Apply,ui,ui:Preview())
 assert(not ok and tostring(why):find('Slot 29: expected spell 29722',1,true) and tostring(why):find('got spell 999001',1,true),why)
 assert(not slots[29] and slots[69].id==3 and not g:GetState().recovery and not cursor)
 g.WorkspaceRows=rows;PlaceAction=place
end
-- An unbound action without a reliable pickup API is occupied, not obsolete.
do
 reset()
 local protected={kind='equipmentset',id=27}
 slots[69]=protected
 local oldPickup,oldPlace=PickupAction,PlaceAction
 function PickupAction(slot) assert(slot~=69);return oldPickup(slot) end
 function PlaceAction(slot) assert(slot~=69);return oldPlace(slot) end
 local review=ui:Preview()
 slots[69]={kind='companion',id=27}
 assert(not pcall(ui.Apply,ui,review) and not slots[1])
 slots[69]=protected
 ui:Apply(review)
 assert(slots[69]==protected and #g:WorkspaceRows()==0)
 ui:Save()
 local changed={kind='spell',id=29722}
 slots[69]=changed
 local ok,why=pcall(ui.RestoreSaved,ui)
 assert(not ok and tostring(why):find('Protected action changed in slot 69',1,true))
 assert(slots[69]==changed and not g:GetState().recovery)
 slots[69]=protected
 ui:RestoreSaved()
 bindings.Q='MULTIACTIONBAR2BUTTON1'
 ui:Apply(ui:Preview(true))
 assert(slots[69]==protected and not bindings.Q)
 ui:RestoreSaved(true)
 assert(slots[69]==protected and bindings.Q=='MULTIACTIONBAR2BUTTON1')
 PickupAction,PlaceAction=oldPickup,oldPlace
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
-- Fresh mode clears only bar shortcuts and direct actions represented on bars.
reset()
slots[49]={kind='spell',id=29722}
bindings={W='MOVEFORWARD',A='STRAFELEFT',F8='TOGGLEBAG1',Q='MULTIACTIONBAR2BUTTON2',E='MULTIACTIONBAR2BUTTON1',
 ['SHIFT-E']='MULTIACTIONBAR2BUTTON1',BUTTON4='ELVUIBAR6BUTTON12',['1']='ACTIONBUTTON1',R='SPELL Incinerate',T='PETATTACK'}
bindings['SHIFT-1']='ACTIONBUTTON1'
bindings['2']='MULTIACTIONBAR2BUTTON3'
bindings['3']='STRAFERIGHT'
local initial=g:CaptureWorkspace()
ui:Save();bindings.Z='JUMP'
local prior=g:CaptureWorkspace()
local freshReview=ui:Preview(true)
assert(freshReview.resetCount==6 and freshReview.text:find('SHIFT%-E') and same(prior.keys,g:LiveBindingMap()))
bindings.H='JUMP';assert(not pcall(ui.Apply,ui,freshReview));bindings.H=nil
assert(not g.freshKeys and not g.requestedWorkspace)
ui:Apply(ui:Preview(true))
assert(slots[49].id==29722 and slots[50])
local expected={W='MOVEFORWARD',A='STRAFELEFT',F8='TOGGLEBAG1',Z='JUMP',T='PETATTACK',
 ['1']='ACTIONBUTTON1',['2']='MULTIACTIONBAR2BUTTON3',['3']='STRAFERIGHT',['0']='ACTIONBUTTON10',['-']='ACTIONBUTTON11',['=']='ACTIONBUTTON12'}
for i=4,9 do expected[tostring(i)]='ACTIONBUTTON'..i end
assert(same(g:LiveBindingMap(),expected) and not slots[51])
bindings['1']=nil
assert(ui:Preview(true).text:find('RESTORE 1 -> ACTIONBUTTON1',1,true))
ui:Apply(ui:Preview(true));assert(same(g:LiveBindingMap(),expected))
assert(ui:Preview(true).resetCount==0)
bindings.X='ACTIONBUTTON1'
ui:RestoreSaved(true);assert(same(prior.keys,g:LiveBindingMap()) and same(prior.slots,g:CaptureWorkspace().slots))
ui:RestoreSaved();assert(same(initial.keys,g:LiveBindingMap()))
local save=SaveBindings
local attempts=0
SaveBindings=function()attempts=attempts+1;return attempts>1 end
assert(not pcall(ui.Apply,ui,ui:Preview(true)))
assert(attempts==2 and same(initial.keys,g:LiveBindingMap()) and same(initial.slots,g:CaptureWorkspace().slots))
SaveBindings=save
-- Full relevant bars fail without moving a single existing action.
reset();for slot=25,72 do slots[slot]={kind='spell',id=900000+slot}end
assert(not pcall(ui.Preview,ui));assert(slots[49].id==900049)
-- Profile-update failure restores slots and existing keys.
reset();slots[49]={kind='spell',id=29722};bindings.E='MULTIACTIONBAR2BUTTON1'
slots[69]={kind='companion',id=42}
local rollback=g:CaptureWorkspace();local called=0
ElvUI[1].UpdateAll=function()called=called+1;if called==1 then error('profile failure')end end
assert(not pcall(ui.Apply,ui,ui:Preview()));assert(same(rollback.slots,g:CaptureWorkspace().slots));assert(bindings.E=='MULTIACTIONBAR2BUTTON1')
assert(not g:GetState().recovery and slots[69].kind=='companion')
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
 bindings.Q='ACTIONBUTTON1';ui:Apply(ui:Preview(true))
 assert(not bindings.Q and not bindings.E and same(placed.slots,g:CaptureWorkspace().slots))
 function GetTalentInfo()return nil,nil,nil,false end
end
assert(tiers==195);workspaceTalentCases=tiers
-- The compact grid must not silently spill onto the hidden third or utility bars.
do
 sid=267;reset()
 local profile,candidates,equipment=g.PveProfile,g.WorkspaceCandidates,g.WorkspaceEquipment
 local hud={reboundGridVersion=1,reboundHudBars={1,2},reboundSpareBar=3}
 function g:PveProfile()return hud end
 function g:WorkspaceEquipment()return {}end
 local count=24
 function g:WorkspaceCandidates()
  local rows={}
  for i=1,count do rows[i]={kind='spell',id=900000+i,name='Test '..i} end
  return rows
 end
 local rows=g:WorkspaceRows()
 assert(#rows==24 and rows[1].workspaceBar==1 and rows[24].workspaceBar==2 and rows[24].workspaceButton==12)
 count=25
 local ok,err=pcall(g.WorkspaceRows,g)
 assert(not ok and tostring(err):find('Spare bar',1,true))
 hud.reboundShowSpare=true
 assert(g:WorkspaceRows()[25].workspaceBar==3)
 hud.reboundHudBars={2,3};hud.reboundSpareBar=4;hud.reboundShowSpare=false
 count=24;rows=g:WorkspaceRows()
 assert(rows[1].workspaceBar==2 and rows[24].workspaceBar==3)
 g.PveProfile=profile;g.WorkspaceCandidates=candidates;g.WorkspaceEquipment=equipment
end
-- Native ElvUI binding delegation; registered slash handlers may live in __index.
sid=267;reset();local bound=false;ElvUI[1].GetModule=function()return {ActivateBindMode=function()bound=true end}end
ui:Bind();assert(bound)
local opened=false;SlashCmdList=setmetatable({},{__index={DETAILS=function(arg)assert(arg=='options');opened=true end}})
ui:OpenTool('/details');assert(opened);assert(not pcall(ui.OpenTool,ui,'/absent'))
""")
print('PASS: additive placement, exact key/profile/position preservation, reserved empty buttons, duplicate/personal macro retention, no-op repeat, stale previews, rollback, equipment slots and all 195 talent tiers / 36 specs (mock).')
