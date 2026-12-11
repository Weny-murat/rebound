"""Planner UI and reviewed export integration. Mock APIs; not live acceptance."""
import runpy
from pathlib import Path
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/test_loadouts.py'))['lua']
lua.execute('''
fresh(); ReboundPlannerDB=nil
plannerObjects={}
local originalCreateFrame=CreateFrame
function CreateFrame(kind,name,parent,...)
 local obj=originalCreateFrame(kind,name,parent,...)
 obj.plannerParent=parent
 plannerObjects[#plannerObjects+1]=obj
 return obj
end
local m=getmetatable(CreateFrame('Frame')).__index
function m:EnableKeyboard(value)self.keyboardEnabled=value end
function m:SetPropagateKeyboardInput(value)self.propagate=value end
function m:HookScript(event,callback)
 local previous=rawget(self,event)
 self[event]=function(...)if previous then previous(...)end;callback(...)end
end
function m:CreateTexture() return CreateFrame('Texture') end
function GetSpellTexture(id) return 'icon' end
function GetSpecializationInfo() return 267 end
function GetBindingKey(action) if action=='MOVEFORWARD' then return 'W' end end
function GetTalentInfo(row,col)
 local t=ReboundPlannerData and ReboundPlannerData[267].talents[row][col]
 return 10000+row*10+col,'Talent',nil,col==1,true,t and t.id or 0
end
function GetSpellInfo(id) return 'Spell '..id end
ReboundSpellbook={Collect=function()return {{id=29722,name='Incinerate',kind='spell'},{id=17962,name='Conflagrate',kind='spell'},{id=116858,name='Chaos Bolt',kind='spell'},{id=196447,name='Demonfire',kind='spell'},{id=777,name='Pet only',kind='pet'}}end}
''')
for name in ['PlannerData.lua','Planner.lua','PlannerUI.lua']:
 lua.execute((ROOT/'addon/ReboundBridge'/name).read_text(encoding='utf-8'))
lua.execute('''
local p=ReboundPlanner
local d=p:Draft()
assert(d.talents[1]==ReboundPlannerData[267].talents[1][1].id)
local a=p:Actions(d)
for _,v in ipairs(a)do assert(v.id~=777 and v.id~=196447)end
p:Assign(d,29722,'S');d.locks[29722]=true;d.excluded.E=true
p:Generate(d,a);assert(d.bindings[29722]=='S')
for _,k in pairs(d.bindings)do assert(k~='E' and not k:match('%-E$'))end
assert(not pcall(p.Assign,p,d,17962,'S'))
assert(not pcall(p.Clear,p,d,29722))
assert(not pcall(p.SetMovement,p,d,'STRAFELEFT','S'))
assert(not pcall(p.SetMovement,p,d,'BOGUS','Q'))
d.bindings[196447]='SHIFT-Q';d.locks[196447]=true
p:Generate(d,a);assert(d.bindings[196447]=='SHIFT-Q')
for id,k in pairs(d.bindings)do assert(id==196447 or k~='SHIFT-Q')end
local text=p:Export(d,a)
assert(not text:find('196447=',1,true))
local set=ReboundLoadouts:Decode(text)
assert(set.roleLayout and not set.fixedPositions and set.spec==267 and set.name=='My plan')
assert(set.payload:find('MOVE:MOVEBACKWARD=NONE',1,true))
assert(set.payload:find('29722=S',1,true))
-- Planned talent spell and parked slot return without wiping existing draft.
local talent=ReboundPlannerData[267].talents[7][2]
for _,t in ipairs(ReboundPlannerData[267].talents[7])do for _,id in ipairs(t.grants)do if id==196447 then talent=t end end end
d.talents[7]=talent.id;d.talentSpells[7]=talent.id;d.plannedTalents=true
local found=false;for _,v in ipairs(p:Actions(d))do if v.id==196447 then found=true end end
assert(found and p:Draft().bindings[29722]=='S')
p:Generate(d,p:Actions(d));assert(d.bindings[196447]=='SHIFT-Q')
-- Planner never mutates game during editing, generation, or opening review.
SetBinding=function()error('Unexpected game write')end
SetBindingSpell=SetBinding;SaveBindings=SetBinding;LearnTalent=SetBinding;CreateMacro=SetBinding
local opened
ReboundLoadouts.Open=function(_,payload)opened=payload end
SlashCmdList.REBOUNDBRIDGE('')
assert(ReboundCompactPlanner:IsShown() and not ReboundPlannerFrame:IsShown())
assert(ReboundPlannerDB.drafts[267].bindings[29722]=='S')
local compactS
for _,obj in ipairs(plannerObjects)do
 if rawget(obj,'plannerParent')==ReboundCompactPlanner and rawget(obj,'description') and obj.description:match('^S /') then compactS=obj end
end
assert(compactS and compactS:IsShown())
buttons['Shift'].OnClick();assert(ReboundCompactPlanner:IsShown() and compactS:IsShown())
buttons['Normal'].OnClick();assert(ReboundCompactPlanner:IsShown() and compactS:IsShown())
buttons['Edit keys'].OnClick()
assert(ReboundPlannerFrame:IsShown() and not ReboundBridgeFrame:IsShown())
buttons['Generate'].OnClick()
buttons['Preview'].OnClick()
assert(opened and opened:match('^REBOUND_SET:4:70305'))
assert(not ReboundPlannerFrame:IsShown())
p:ShowEditor();buttons['Movement'].OnClick();buttons['Cancel'].OnClick()
buttons['Talents'].OnClick();buttons['Keep planned talents'].OnClick()
assert(d.plannedTalents)
buttons['Reset draft'].OnClick();buttons['Reset'].OnClick()
assert(ReboundPlannerDB.lastReset.bindings[29722]=='S' and next(p:Draft().bindings)==nil)
assert(not pcall(p.Export,p,p:Draft(),p:Actions(p:Draft())))
-- Full keyboard has working manual keys outside the suggestion pool.
for _,key in ipairs({'F1','F12','6','0','Y','H','N','SPACE','HOME','BUTTON3','MOUSEWHEELUP'})do
 assert(ReboundImportAPI.IsValidKey(key));assert(buttons[key])
end
assert(not ReboundImportAPI.IsValidKey('F8'))
-- Exact user path: A -> Strafe Left replaces Turn Left, no manual key entry.
local draft=p:Draft();draft.movement.TURNLEFT='A';draft.movement.STRAFELEFT='Q'
local aKey=buttons.A
assert(aKey)
aKey.OnClick(aKey,'LeftButton');buttons['Strafe Left'].OnClick()
assert(draft.movement.STRAFELEFT=='A' and draft.movement.TURNLEFT==nil)
p:Generate(draft,p:Actions(draft));for _,k in pairs(draft.bindings)do assert(k~='A' and not k:match('%-A$'))end
buttons['Clear key'].OnClick();assert(draft.movement.STRAFELEFT==nil)
draft.bindings[29722]='A';draft.locks[29722]=true;draft.movement.STRAFELEFT='Q'
assert(not pcall(p.AssignMovement,p,draft,'STRAFELEFT','A'))
assert(draft.movement.STRAFELEFT=='Q' and draft.bindings[29722]=='A')
-- Clear removes a binding, not the user's recommendation preference.
draft.locks[29722]=nil;draft.included[29722]=true
aKey.OnClick(aKey,'LeftButton');buttons['Clear key'].OnClick()
assert(not draft.bindings[29722] and draft.included[29722]==true)
draft.included[17962]=false;draft.explicitExcluded={[17962]=true}
p:Generate(draft,p:Actions(draft))
assert(draft.bindings[29722] and not draft.bindings[17962])
p:PlaceUtility(draft,1,29722);assert(not draft.bindings[29722])
p:Generate(draft,p:Actions(draft));assert(not draft.bindings[29722])
draft.utility[1]=nil;p:Generate(draft,p:Actions(draft));assert(draft.bindings[29722])
-- Physical-key feedback is read-only, expires, and respects text-entry focus.
local heldShift=false
function IsShiftKeyDown()return heldShift end
function IsControlKeyDown()return false end
function IsAltKeyDown()return false end
function GetCurrentKeyBoardFocus()return nil end
local prior=draft.bindings[29722]
ReboundPlannerFrame.OnKeyDown(ReboundPlannerFrame,'A');assert(aKey.pressGlow:IsShown())
ReboundPlannerFrame.OnUpdate(ReboundPlannerFrame,.5);assert(not aKey.pressGlow:IsShown())
heldShift=true;ReboundPlannerFrame.OnKeyDown(ReboundPlannerFrame,'A')
assert(aKey.pressGlow:IsShown() and draft.bindings[29722]==prior)
ReboundPlannerFrame.OnUpdate(ReboundPlannerFrame,.5)
function GetCurrentKeyBoardFocus()return {}end
ReboundPlannerFrame.OnUpdate(ReboundPlannerFrame,.01)
assert(not ReboundPlannerFrame.keyboardEnabled and not aKey.keyboardEnabled)
-- The focused edit box owns editing. Its hook only flashes; capture cannot assign.
local input
for _,obj in ipairs(plannerObjects)do if obj.kind=='EditBox' and rawget(obj,'OnEditFocusGained') then input=obj;break end end
assert(input);input.OnEditFocusGained(input)
input.OnKeyDown(input,'A');assert(aKey.pressGlow:IsShown())
input:SetText('abc');input.OnKeyDown(input,'BACKSPACE');assert(input:GetText()=='abc')
p:SetBindMode(true,ReboundPlannerFrame)
ReboundPlannerFrame.OnKeyDown(ReboundPlannerFrame,'BACKSPACE');assert(ReboundPlannerFrame.propagate and draft.bindings[29722]==prior)
p:SetBindMode(false)
function GetCurrentKeyBoardFocus()return nil end
ReboundPlannerFrame.OnUpdate(ReboundPlannerFrame,.5);assert(ReboundPlannerFrame.keyboardEnabled)
function IsMouseButtonDown(button)return button=='Button4'end
ReboundPlannerFrame.OnUpdate(ReboundPlannerFrame,.01);assert(buttons.BUTTON4.pressGlow:IsShown())
ReboundPlannerFrame.OnMouseWheel(ReboundPlannerFrame,1);assert(buttons.MOUSEWHEELUP.pressGlow:IsShown())
IsMouseButtonDown=nil;heldShift=false
function GetSpecializationInfo()return 251 end
local frost=p:Draft();assert(frost.spec==251 and frost~=d)
assert(not pcall(p.Export,p,d,a))
''')
print('PASS: planner locks/exclusions, parked talents, spell filtering, export decode, UI flow/reset, spec isolation and no game writes (mock).')
