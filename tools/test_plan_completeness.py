"""Missing-action warnings, live capture and empty-key safety (Lua mocks)."""
from pathlib import Path
import runpy
ROOT=Path(__file__).resolve().parent.parent
r=runpy.run_path(str(ROOT/'tools/test_action_slots.py'))
lua=r['lua']
lua.execute(r"""
local p=ReboundPlanner
function GetSpecializationInfo()return 267 end
ReboundPlannerDB=nil
local d=p:Draft();d.bindings={};d.utility={};d.included={};d.talents={};d.talentSpells={};d.plannedTalents=true
local choice
for _,c in ipairs(ReboundPlannerData[267].talents[7])do for _,id in ipairs(c.grants)do if id==196447 then choice=c end end end
assert(choice);d.talents[7]=choice.id;d.included[196447]=false
local function has(id)for _,a in ipairs(p:Unassigned(d))do if a.id==id then return a end end end
assert(has(196447).talent and has(196447).excluded)
d.utility[1]=196447;assert(not has(196447))
d.utility={};d.bindings[196447]='S';assert(not has(196447))
-- Capture reads actual actions, never the draft. No binding/cast APIs needed.
local saved
ReboundGuide.Collect=function()return {{kind='spell',id=29722,key='F'},{kind='macro',name='LiveMacro',body='/use 13',key='Q'}}end
function GetBindingAction(key)return key=='F' and 'MULTIACTIONBAR2BUTTON10' or key=='Q' and 'MULTIACTIONBAR2BUTTON6' or '' end
function GetBindingKey()return nil end
function GetActionInfo(slot)if slot==13 then return 'macro',77 end end
function GetMacroInfo()return 'LiveMount','icon','/cast Horse' end
ReboundLoadouts.Review=function(_,set)assert(set.payload:find('29722=F',1,true) and set.utility[1].name=='LiveMount');return 'review' end
ReboundLoadouts.Save=function(_,name,set)saved=set end
local originalDraft=p:Draft()
p:CaptureCurrentSet('Live');assert(saved and p:Draft()==originalDraft and d.bindings[196447]=='S')
saved=nil
function GetActionInfo(slot)if slot==49 then return 'spell',29722 end end
assert(not pcall(p.CaptureCurrentSet,p,'Bad') and saved==nil)
""")
r['native'].execute(r"""
for bar=1,6 do for i=1,12 do local b=_G['ElvUI_Bar'..bar..'Button'..i];if b then b.CreateFontString=function()return {SetPoint=function()end,SetText=function()end,Show=function()end,Hide=function()end}end end end end
fresh();bindings={S='SPELL Incinerate',E='OPENALLBAGS',W='MOVEFORWARD'}
ReboundGuide.requestedPlanner={excluded={F=true},movement={STRAFELEFT='A'}}
local plan=ReboundGuide:Plan()
assert(plan.emptyKeys.Q and not plan.emptyKeys.E and not plan.emptyKeys.F and not plan.emptyKeys.W)
ReboundGuide:Setup();assert(GetBindingAction('Q')=='MULTIACTIONBAR2BUTTON6')
assert(GetBindingAction('E')=='OPENALLBAGS' and GetBindingAction('W')=='MOVEFORWARD')
ReboundGuide:Restore();assert(GetBindingAction('Q')=='' and GetBindingAction('E')=='OPENALLBAGS')
ReboundGuide.requestedPlanner=nil
""")
print('PASS: talent/missing/placed warnings, live capture without draft mutation, unsupported-slot refusal, safe empty-key reserve and restore (mock).')
