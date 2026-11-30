"""Integrated bridge/native recovery tests using the Legion Lua 5.1 fixture."""
import pathlib
import runpy

ROOT = pathlib.Path(__file__).resolve().parent.parent
lua = runpy.run_path(str(ROOT / 'tools/test_learning_guide.py'))['lua']
lua.execute('''
-- Use actual bridge handlers with the native guide and action-slot mock.
buttons={}; UIParent={}; ChatFontNormal={}
local methods={}
function methods:SetText(text) self.text=text; if self.kind=='Button' then buttons[text]=self end; if rawget(self,'OnTextChanged') then self.OnTextChanged(self) end end
function methods:GetText() return self.text or '' end
function methods:SetScript(event,fn) self[event]=fn end
function methods:Disable() self.disabled=true end
function methods:Enable() self.disabled=false end
function methods:GetFrameLevel() return rawget(self,"level") or 1 end
function methods:SetFrameLevel(value) self.level=value end
function methods:CreateFontString() return CreateFrame('Font') end
function methods:SetChecked(value) self.checked=value end
function methods:GetChecked() return self.checked end
function methods:IsShown() return self.shown end
function methods:Show() self.shown=true end
function methods:Hide() self.shown=false end
setmetatable(methods,{__index=function() return function() end end})
function CreateFrame(kind,name)
 local o=setmetatable({kind=kind,shown=true},{__index=methods})
 if name then _G[name]=o end
 return o
end
function click(text) local b=buttons[text]; assert(b and not rawget(b,'disabled'),text); b.OnClick(b) end
function GetBuildInfo() return '7.3.5' end
testSpec=1; testSet=2
function GetSpecialization() return testSpec end
function GetSpecializationInfo(index) return 260+index end
function GetCurrentBindingSet() return testSet end
function SetBindingSpell(key,name) return SetBinding(key,'SPELL '..name) end
function importSpell(id)
 ReboundImportText:SetText('REBOUND:1:70305\\n'..id..'=E')
 click('1. Preview'); click('2. Apply changes')
end
function fresh()
 ReboundGuideState={}; ReboundImportBackups={}; ReboundBackup=nil; ReboundSettings={}
 slots={}; bindings={E='SPELL Known',F8='TOGGLEBAG1'}; testSpec=1; testSet=2; combat=false
 ElvUI[1].UpdateAll=function() end
 ElvUI[1].data:SetProfile('Original'); profiles.Rebound=nil
end
''')
lua.execute((ROOT / 'addon/ReboundBridge/ReboundBridge.lua').read_text(encoding='utf-8'))
lua.execute('''
fresh(); ReboundGuide:Setup()
local first=ReboundGuide:GetState().nativeBackup
importSpell(99)
assert(slots[55].id==99 and bindings.E=='MULTIACTIONBAR2BUTTON7')
click('Restore last import')
assert(slots[55].id==10 and bindings.E=='MULTIACTIONBAR2BUTTON7')
assert(ReboundGuide:GetState().native and ReboundGuide:GetState().nativeBackup)
click('Restore native layout')
assert(current=='Original' and bindings.E=='SPELL Known' and slots[55]==nil)
assert(bindings.F8=='TOGGLEBAG1')

-- Setup failures recover current profile and an existing Rebound configuration.
fresh(); profiles.Rebound={actionbar={hotkeytext=false,stanceBar={}},movers={sentinel='keep'},reboundUtilityConfigured=false}
for i=1,6 do profiles.Rebound.actionbar['bar'..i]={alpha=.4} end
local updates=0
ElvUI[1].UpdateAll=function() updates=updates+1; if updates==1 then error('injected update failure') end end
assert(not pcall(ReboundGuide.Setup,ReboundGuide))
assert(current=='Original' and bindings.E=='SPELL Known' and slots[55]==nil)
assert(profiles.Rebound.actionbar.hotkeytext==false and profiles.Rebound.actionbar.bar2.alpha==.4 and profiles.Rebound.actionbar.bar2.buttons==nil)
assert(profiles.Rebound.movers.sentinel=='keep' and not ReboundGuide:GetState().recovery)

-- A second failure during recovery must retain a retryable snapshot.
fresh(); ElvUI[1].UpdateAll=function() error('persistent update failure') end
assert(not pcall(ReboundGuide.Setup,ReboundGuide)); assert(ReboundGuide:GetState().recovery)
assert(not pcall(ReboundGuide.Setup,ReboundGuide))
ElvUI[1].UpdateAll=function() end
ReboundGuide:Restore()
assert(not ReboundGuide:GetState().recovery and current=='Original' and slots[55]==nil)

-- F8 and persistence failures belong to the same transaction.
fresh(); failKey='F8'
assert(not pcall(ReboundGuide.Setup,ReboundGuide))
assert(bindings.F8=='TOGGLEBAG1' and bindings.E=='SPELL Known' and slots[55]==nil and current=='Original')
local oldSave=SaveBindings; local saves=0
SaveBindings=function() saves=saves+1; return saves~=1 end
assert(not pcall(ReboundGuide.Setup,ReboundGuide))
assert(bindings.E=='SPELL Known' and current=='Original' and not ReboundGuide:GetState().recovery)
SaveBindings=oldSave

-- Profile selection may fail after AceDB has already switched the active profile.
fresh(); local oldSet=ElvUI[1].data.SetProfile; local switches=0
ElvUI[1].data.SetProfile=function(self,name)
 oldSet(self,name); switches=switches+1; if switches==1 then error('profile callback failed') end
end
assert(not pcall(ReboundGuide.Setup,ReboundGuide))
assert(current=='Original' and bindings.E=='SPELL Known' and not ReboundGuide:GetState().recovery)
ElvUI[1].data.SetProfile=oldSet

-- Integrated native failure after a direct import must undo the direct change too.
fresh(); ReboundGuide:Setup()
updates=0
ElvUI[1].UpdateAll=function() updates=updates+1; if updates==1 then error('import setup failed') end end
importSpell(99)
assert(slots[55].id==10 and bindings.E=='MULTIACTIONBAR2BUTTON7')
assert(ReboundGuide:GetState().native and not ReboundGuide:GetState().recovery)

-- Failed last-import restore keeps the snapshot for the actual menu retry.
ElvUI[1].UpdateAll=function() end; importSpell(99)
failKey='E'; click('Restore last import')
assert(next(ReboundImportBackups)~=nil)
local retained=ReboundImportBackups[next(ReboundImportBackups)]
ReboundImportText:SetText('REBOUND:1:70305\\n99=E'); click('1. Preview')
assert(ReboundImportBackups[next(ReboundImportBackups)]==retained)
click('Restore last import')
assert(slots[55].id==10 and bindings.E=='MULTIACTIONBAR2BUTTON7')
assert(next(ReboundImportBackups)==nil)

-- Spec A -> B -> A keeps original per-spec backups and ownership separate.
fresh(); ReboundGuide:Setup(); importSpell(99)
local aSlots=slots
testSpec=2; slots={}; bindings={E='SPELL Old'}
ReboundGuide:Setup(); importSpell(10)
local bSlots=slots
testSpec=1; slots=aSlots; bindings={E='MULTIACTIONBAR2BUTTON7'}
click('Restore last import'); assert(slots[55].id==10)
ReboundGuide:Restore(); assert(bindings.E=='SPELL Known' and slots[55]==nil)
testSpec=2; slots=bSlots; bindings={E='MULTIACTIONBAR2BUTTON7'}
click('Restore last import'); assert(slots[55].id==99)
ReboundGuide:Restore(); assert(bindings.E=='SPELL Old' and slots[55]==nil)

-- Account and character binding sets cannot consume each other's backups.
fresh(); importSpell(99)
testSet=1; bindings={E='SPELL Old'}; importSpell(10)
testSet=2; click('Restore last import'); assert(bindings.E=='SPELL Known')
testSet=1; click('Restore last import'); assert(bindings.E=='SPELL Old')

-- Native first-setup backups also survive changing binding sets on one spec.
fresh(); ReboundGuide:Setup(); local set2=ReboundGuide:GetState().nativeBackup
testSet=1; bindings={E='SPELL Old'}; ReboundGuide:Setup()
local set1=ReboundGuide:GetState().nativeBackup
assert(set1~=set2 and set1.set==1 and set2.set==2)
testSet=2; assert(ReboundGuide:GetState().nativeBackup==set2)
testSet=1; assert(ReboundGuide:GetState().nativeBackup==set1)

-- Simulate SavedVariables serialization: legacy aliases are distinct tables.
fresh(); importSpell(99)
local stored=ReboundImportBackups[next(ReboundImportBackups)]
ReboundBackup={keys={E='SPELL Known'},owner=stored.owner,spec=stored.spec,set=stored.set}
click('Restore last import'); assert(ReboundBackup==nil and next(ReboundImportBackups)==nil)
bindings.E='SPELL Old'; click('Restore last import'); assert(bindings.E=='SPELL Old')

-- Legacy native backup migrates to its own spec even if another spec is active.
fresh(); ReboundGuide:Setup()
local legacy=ReboundGuide:GetState()
ReboundGuideState=legacy; testSpec=2
assert(not ReboundGuide:IsActive())
testSpec=1; assert(ReboundGuide:IsActive() and ReboundGuide:GetState().nativeBackup)

-- Missing ElvUI must stop recovery before touching any action or binding.
importSpell(99); local savedEngine=ElvUI; ElvUI=nil
click('Restore last import'); assert(slots[55].id==99)
assert(next(ReboundImportBackups)~=nil)
ElvUI=savedEngine; click('Restore last import'); assert(slots[55].id==10)
''')
print('PASS: integrated import/native restore, profile rollback/retry, spec/set isolation and legacy migration')
