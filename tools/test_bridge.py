"""Run with python tools/test_bridge.py after installing lupa into build/test_deps."""
import pathlib
import sys
import json
ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'build/test_deps'))
from lupa.lua51 import LuaRuntime

lua = LuaRuntime()
lua.execute('''
buttons = {}; objects = {}; bindings = {W='MOVEFORWARD',UP='MOVEFORWARD',S='MOVEBACKWARD',DOWN='MOVEBACKWARD',A='TURNLEFT',D='TURNRIGHT',Q='STRAFELEFT',E='STRAFERIGHT',R='REPLY'}
local methods = {}
function methods:SetText(text) self.text=text; if self.kind=='Button' then buttons[text]=self end; if rawget(self,'OnTextChanged') then self.OnTextChanged(self) end end
function methods:GetText() return self.text or '' end
function methods:SetScript(event,fn) self[event]=fn end
function methods:Disable() self.disabled=true end
function methods:Enable() self.disabled=false end
function methods:GetFrameLevel() return rawget(self,"level") or 1 end
function methods:SetFrameLevel(value) self.level=value end
function methods:CreateFontString() return CreateFrame('Font') end
function methods:IsShown() return self.shown end
function methods:Show() self.shown=true end
function methods:Hide() self.shown=false; if rawget(self,'OnHide') then self.OnHide(self) end end
function methods:SetFocus() self.focused=true end
function methods:ClearFocus() self.focused=false end
setmetatable(methods,{__index=function() return function() end end})
function CreateFrame(kind,name)
  local obj=setmetatable({kind=kind,shown=true},{__index=methods})
  objects[#objects+1]=obj
  if name then _G[name]=obj end
  if name=='ReboundImportText' then input=obj end
  if name=='ReboundOutputText' then output=obj end
  return obj
end
UIParent={}; ChatFontNormal={}; SlashCmdList={}
function GetBuildInfo() return '7.3.5' end
function InCombatLockdown() return combat or false end
function UnitName() return 'Tester' end
function GetRealmName() return 'TestRealm' end
function GetCurrentBindingSet() return 2 end
function GetBindingAction(key) return bindings[key] or '' end
function GetBindingKey(action)
  local result={}; for key,command in pairs(bindings) do if command==action then result[#result+1]=key end end
  return unpack(result)
end
function GetSpellInfo(id) if id==29722 then return 'Incinerate' end end
function IsPlayerSpell(id) return id==29722 end
function SetBinding(key,command) bindings[key]=command; return true end
function SetBindingSpell(key,name) if failSpell then return false end; bindings[key]='SPELL '..name; return true end
function SaveBindings() saves=(saves or 0)+1 end
function print() end
function click(label) local b=buttons[label]; assert(not rawget(b,'disabled'),'Button is disabled: '..label); b.OnClick() end
''')
lua.execute((ROOT/'addon/ReboundBridge/SpecCatalog.lua').read_text(encoding='utf-8'))
lua.execute((ROOT/'addon/ReboundBridge/CustomMacros.lua').read_text(encoding='utf-8'))
lua.execute((ROOT/'addon/ReboundBridge/ReboundBridge.lua').read_text(encoding='utf-8'))
profile = '\n'.join(['REBOUND:2:70305','MOVE:MOVEFORWARD=UP','MOVE:MOVEBACKWARD=NONE','MOVE:TURNLEFT=A','MOVE:TURNRIGHT=D','MOVE:STRAFELEFT=Q','MOVE:STRAFERIGHT=E','29722=S'])
lua.globals().payload = profile
lua.execute('''
input:SetText(payload); click('1. Preview'); click('2. Apply changes')
assert(buttons['1. Preview']:GetFrameLevel()>input:GetFrameLevel())
assert(buttons['2. Apply changes']:GetFrameLevel()>output:GetFrameLevel())
assert(buttons['Learning UI']:GetFrameLevel()>output:GetFrameLevel())
assert(buttons['Import text']:GetFrameLevel()>output:GetFrameLevel())
assert(bindings.S=='SPELL Incinerate'); assert(bindings.UP=='MOVEFORWARD'); assert(bindings.W==nil); assert(bindings.DOWN==nil)
assert(bindings.R=='REPLY')
click('Restore last import')
assert(bindings.S=='MOVEBACKWARD'); assert(bindings.W=='MOVEFORWARD'); assert(bindings.DOWN=='MOVEBACKWARD'); assert(bindings.UP=='MOVEFORWARD')
-- Failed spell application rolls movement and spell keys back together.
input:SetText(payload); click('1. Preview'); failSpell=true; click('2. Apply changes'); failSpell=false
assert(bindings.S=='MOVEBACKWARD'); assert(bindings.W=='MOVEFORWARD'); assert(bindings.DOWN=='MOVEBACKWARD')
-- A new secondary movement key added after preview invalidates the plan.
input:SetText(payload); click('1. Preview'); bindings.T='MOVEFORWARD'; click('2. Apply changes')
assert(bindings.S=='MOVEBACKWARD'); bindings.T=nil
-- In-combat preview is rejected.
combat=true; click('1. Preview'); assert(buttons['2. Apply changes'].disabled); combat=false
-- Duplicate movement/spell key is rejected.
input:SetText(payload:gsub('29722=S','29722=UP')); click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
-- Incomplete v2 movement profile is rejected.
input:SetText('REBOUND:2:70305\\n29722=S'); click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
-- Legacy spell-only import remains supported.
input:SetText('REBOUND:1:70305\\n29722=S'); click('1. Preview'); click('2. Apply changes')
assert(bindings.S=='SPELL Incinerate'); assert(bindings.DOWN=='MOVEBACKWARD')
input:SetText('REBOUND:1:70305\\n29722=CTRL-SHIFT-R'); click('1. Preview'); click('2. Apply changes')
assert(bindings['CTRL-SHIFT-R']=='SPELL Incinerate')
input:SetText('REBOUND:1:70305\\n29722=CTRL-CTRL-R'); click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
''')
print('Lua 5.1 bridge checks passed: remap, clear secondary keys, restore, rollback, stale preview, combat, duplicate/incomplete payload, v1 compatibility.')
lua.execute('''
function GetSpellInfo(id) if id==20707 then return 'Soulstone' end; if id==29722 then return 'Incinerate' end end
function IsPlayerSpell(id) return id==20707 or id==29722 end
function GetMacroIndexByName(name) return macroExists and name=='ReboundSoulstone' and 1 or 0 end
function GetMacroInfo(index) return 'ReboundSoulstone',nil,macroBody end
function SetBindingMacro(key,name) if failMacro then return false end; bindings[key]='MACRO '..name; return true end
macroBody='#showtooltip Soulstone\\n/cast [@mouseover,help,dead][help,dead] Soulstone'
rezPayload=payload:gsub('REBOUND:2','REBOUND:3'):gsub('29722=S','MACRO:20707=SHIFT-E')
-- Missing macro must never silently import a normal spell.
input:SetText(rezPayload); click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
macroExists=true
input:SetText(rezPayload); click('1. Preview'); click('2. Apply changes')
assert(bindings['SHIFT-E']=='MACRO ReboundSoulstone')
click('Restore last import'); assert(bindings['SHIFT-E']==nil)
-- Editing macro between preview and apply invalidates it before any mutation.
input:SetText(rezPayload); click('1. Preview'); local correct=macroBody; macroBody='/cast Incinerate'
click('2. Apply changes'); assert(bindings['SHIFT-E']==nil); macroBody=correct
input:SetText(rezPayload); click('1. Preview'); failMacro=true; click('2. Apply changes'); failMacro=false
assert(bindings['SHIFT-E']==nil)
-- Arbitrary macro spell IDs are rejected.
input:SetText(rezPayload:gsub('MACRO:20707','MACRO:29722')); click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
''')
print('Combat rez macro checks passed: missing macro, apply, restore, stale macro, rollback, whitelist.')
lua.execute('''
function GetItemInfo(id) if not missingItem and id==5512 then return 'Healthstone' end end
function GetItemCount() return stones or 0 end
function SetBindingItem(key,name) if failItem then return false end; bindings[key]='ITEM '..name; return true end
itemPayload=payload:gsub('REBOUND:2','REBOUND:4')..'\\nITEM:5512=SHIFT-F'
input:SetText(itemPayload); click('1. Preview'); click('2. Apply changes')
assert(bindings['SHIFT-F']=='ITEM item:5512'); assert(bindings.S=='SPELL Incinerate')
click('Restore last import'); assert(bindings['SHIFT-F']==nil)
-- Uncached item data still permits reservation and restore; no item is required.
missingItem=true; input:SetText(itemPayload); click('1. Preview'); assert(not buttons['2. Apply changes'].disabled)
assert(output:GetText():find('none in bags',1,true)); click('2. Apply changes')
assert(bindings['SHIFT-F']=='ITEM item:5512'); click('Restore last import'); assert(bindings['SHIFT-F']==nil); missingItem=false
input:SetText(itemPayload:gsub('ITEM:5512','ITEM:123')); click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
input:SetText(itemPayload..'\\nITEM:5512=SHIFT-R'); click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
input:SetText(itemPayload:gsub('ITEM:5512=SHIFT%-F','ITEM:5512=S')); click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
input:SetText(itemPayload:gsub('REBOUND:4','REBOUND:2')); click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
-- Item failure rolls back spells and movement too.
local previousS=bindings.S; local previousW=bindings.W
input:SetText(itemPayload); click('1. Preview'); failItem=true; click('2. Apply changes'); failItem=false
assert(bindings['SHIFT-F']==nil); assert(bindings.S==previousS); assert(bindings.W==previousW)
-- Cache availability changes do not invalidate stable item-ID bindings.
input:SetText(itemPayload); click('1. Preview'); missingItem=true; click('2. Apply changes'); missingItem=false
assert(bindings['SHIFT-F']=='ITEM item:5512'); click('Restore last import')
-- Macro and item rows coexist in V4.
input:SetText(rezPayload:gsub('REBOUND:3','REBOUND:4')..'\\nITEM:5512=SHIFT-F')
click('1. Preview'); click('2. Apply changes'); assert(bindings['SHIFT-E']=='MACRO ReboundSoulstone'); assert(bindings['SHIFT-F']=='ITEM item:5512')
click('Restore last import')
local savedCount=saves; local oldS=bindings.S
function UnitExists(unit) return unit=='pet' and false end
function IsSpellKnown(id) return id==20707 end
function IsUsableSpell(id) return id==20707,false end
function GetInventoryItemLink() return 'Test artifact' end
local draft=input:GetText()
click('Client report')
assert(output:GetText():find('REBOUND CLIENT CHECK',1,true)); assert(bindings.S==oldS); assert(saves==savedCount)
assert(input:GetText()==draft)
assert(output:GetText():find('Override API available: false',1,true))
assert(output:GetText():find('Pet exists: false',1,true))
assert(output:GetText():find('Main hand: Test artifact',1,true))
assert(output:GetText():find('known=true usable=true resourceBlocked=false',1,true))
assert(buttons['2. Apply changes'].disabled)
''')
print('Item and diagnostic checks passed: V4, cache checks, duplicates, mixed macro/item, rollback, read-only report.')
lua.execute('''
assert(SLASH_REBOUNDBRIDGE1=='/rb'); assert(SLASH_REBOUNDBRIDGE2=='/rebound'); assert(SLASH_REBOUNDCHECK1==nil)
local draft=input:GetText(); local saved=saves
click('Help'); assert(output:GetText():find('WEB IMPORT',1,true)); assert(output:GetText():find('/rb',1,true)); assert(input:GetText()==draft)
click('Import text'); assert(input:GetText()==draft); assert(input.focused); assert(buttons['2. Apply changes'].disabled)
input:SetText(payload); click('1. Preview'); assert(output:GetText():find('Incinerate',1,true)); assert(not buttons['2. Apply changes'].disabled)
click('Client report'); assert(buttons['2. Apply changes'].disabled); assert(input:GetText()==payload); assert(saves==saved)
click('Import text'); click('1. Preview'); click('2. Apply changes'); assert(bindings.S=='SPELL Incinerate')
click('Restore last import')
input:SetText(payload); click('1. Preview'); input:SetText(payload..'\\n'); assert(buttons['2. Apply changes'].disabled)
click('1. Preview'); ReboundBridgeFrame:Hide(); assert(buttons['2. Apply changes'].disabled)
SlashCmdList.REBOUNDBRIDGE(); assert(ReboundBridgeFrame:IsShown()); assert(input:GetText()==payload..'\\n')
input.OnEscapePressed(input); assert(not ReboundBridgeFrame:IsShown()); assert(not input.focused)
''')
print('Single-command menu checks passed: report/help navigation, preserved draft, scrollable preview, stale apply prevention, close/reopen.')

# Generated diagnostics must cover every spec, not just the original four probes.
catalog = json.loads((ROOT/'assets/data/legion_catalog.json').read_text(encoding='utf-8'))
lua.execute('''
function GetSpecialization() return 1 end
function GetSpecializationInfo() return currentSpec,'Test spec' end
function UnitClass() return 'Druid','DRUID' end
function GetTalentInfo(row,column,group) return 123,'Selected test talent',nil,column==2 end
function GetNumSpellTabs() return 1 end
function GetSpellTabInfo() return 'General',nil,0,2 end
function GetSpellBookItemInfo(slot,book) if slot==1 then return 'SPELL',999999 else return 'FLYOUT',888888 end end
''')
for label, spec in catalog.items():
    lua.globals().currentSpec = spec['id']
    lua.globals().artifactId = spec['artifact']
    lua.execute('''
local draft=input:GetText(); local saved=saves; local previous={}
for key,value in pairs(bindings) do previous[key]=value end
click('Client report')
local text=output:GetText()
assert(text:find('Spec: '..currentSpec,1,true))
assert(text:find(tostring(artifactId)..' ',1,true))
assert(text:find('Talent row 7: 123 Selected test talent',1,true))
assert(text:find('999999 ',1,true)); assert(not text:find('888888 ',1,true))
assert(not text:find('Tester',1,true)); assert(not text:find('TestRealm',1,true))
assert(input:GetText()==draft); assert(saves==saved)
for key,value in pairs(previous) do assert(bindings[key]==value) end
for key,value in pairs(bindings) do assert(previous[key]==value) end
''')

lua.execute('''
function GetSpellInfo(id) if id==20484 then return 'Rebirth' end end
function IsPlayerSpell(id) return id==20484 end
function GetMacroIndexByName(name) return name=='ReboundRebirth' and 1 or 0 end
function GetMacroInfo() return 'ReboundRebirth',nil,macroBody end
macroBody='#showtooltip Rebirth\\n/cast [@mouseover,help,dead][help,dead] Rebirth'
input:SetText('REBOUND:3:70305\\nMOVE:MOVEFORWARD=W\\nMOVE:MOVEBACKWARD=S\\nMOVE:TURNLEFT=A\\nMOVE:TURNRIGHT=D\\nMOVE:STRAFELEFT=Q\\nMOVE:STRAFERIGHT=E\\nMACRO:20484=SHIFT-E')
local old=bindings['SHIFT-E']
click('1. Preview'); click('2. Apply changes')
assert(bindings['SHIFT-E']=='MACRO ReboundRebirth')
click('Restore last import'); assert(bindings['SHIFT-E']==old)
''')
print('All 36 spec reports passed: artifacts, talents, spellbook, read-only state; Druid Rebirth apply/restore passed.')

# V5: bind an existing macro only after exact text/name validation. Never execute
# or rewrite its commands, and reject ambiguity across character/account scopes.
name = 'Burst'
body = '#showtooltip\n/use [combat] 13\n/use 14'
lua.globals().customRow = f'CUSTOM:{name.encode().hex()}:{body.encode().hex()}=S'
lua.globals().customBody = body
lua.execute('''
macroSlots={[1]={'Burst',customBody}}
function GetMacroInfo(index)
  local m=macroSlots[index]; if m then return m[1],nil,m[2] end
end
function CreateMacro() error('Importer created a macro') end
function EditMacro() error('Importer edited a macro') end
function RunMacroText() error('Importer executed macro text') end
function GetSpellInfo(id) if id==29722 then return 'Incinerate' elseif id==20707 then return 'Soulstone' end end
function IsPlayerSpell(id) return id==29722 or id==20707 end
customPayload=payload:gsub('REBOUND:2','REBOUND:5'):gsub('29722=S',customRow)..'\\nITEM:5512=SHIFT-F'
local oldS,oldStone=bindings.S,bindings['SHIFT-F']
input:SetText(customPayload); click('1. Preview')
assert(output:GetText():find('S -> MACRO Burst',1,true))
assert(output:GetText():find(customBody,1,true))
click('2. Apply changes'); assert(bindings.S=='MACRO Burst'); assert(bindings['SHIFT-F']=='ITEM item:5512')
assert(macroSlots[1][2]==customBody)
click('Restore last import'); assert(bindings.S==oldS and bindings['SHIFT-F']==oldStone)
-- Preview rejects an absent, different, duplicate or malformed macro.
macroSlots[1]=nil; input:SetText(customPayload); click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
macroSlots[1]={'Burst','/use 14'}; click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
macroSlots[1]={'Burst',customBody}; macroSlots[121]={'Burst',customBody}
click('1. Preview'); assert(buttons['2. Apply changes'].disabled); macroSlots[121]=nil
input:SetText(customPayload..'\\n'..customRow:gsub('=S$','=SHIFT-R'))
click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
input:SetText(customPayload:gsub('CUSTOM:','CUSTOM:F',1)); click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
input:SetText(customPayload:gsub('REBOUND:5','REBOUND:4')); click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
-- Recheck body, slot and uniqueness immediately before Apply.
input:SetText(customPayload); click('1. Preview'); macroSlots[1][2]='/use 14'
click('2. Apply changes'); assert(bindings.S==oldS); macroSlots[1][2]=customBody
click('1. Preview'); macroSlots[121]=macroSlots[1]; macroSlots[1]=nil
click('2. Apply changes'); assert(bindings.S==oldS)
click('1. Preview'); failMacro=true; click('2. Apply changes'); failMacro=false
assert(bindings.S==oldS and bindings['SHIFT-F']==oldStone)
-- Character macros are supported when the name is unique; CRLF is normalized.
macroSlots[121][2]=customBody:gsub('\\n','\\r\\n')
click('1. Preview'); click('2. Apply changes'); assert(bindings.S=='MACRO Burst')
click('Restore last import'); assert(bindings.S==oldS)
''')
print('Custom macro V5 checks passed: exact text, duplicates, missing/edited macros, scope, stale preview, apply and rollback; no macro writes/execution.')

# Pasted imports remain reviewed and stale spec changes block application.
lua.execute("""
local activeSpec=267
function GetSpecialization() return 1 end
function GetSpecializationInfo() return activeSpec, 'Test spec' end
local before=bindings.S
input:SetText(customPayload)
assert(buttons['2. Apply changes'].disabled)
click('1. Preview'); assert(not buttons['2. Apply changes'].disabled)
activeSpec=266
click('2. Apply changes'); assert(bindings.S==before)
activeSpec=267
click('1. Preview'); click('2. Apply changes'); assert(bindings.S=='MACRO Burst')
click('Restore last import'); assert(bindings.S==before)
""")
print('Pasted import passed: explicit review, spec changes, apply/restore.')

# Creation is a separate reviewed action; no existing macro edits or execution.
lua.execute("""
macroSlots={}; createdCalls=0
function GetNumMacros() local n=0; for _ in pairs(macroSlots) do n=n+1 end; return 0,n end
function CreateMacro(name,icon,body,character)
 assert(character==true); createdCalls=createdCalls+1
 if failCreate then error('full') end
 local i=121; while macroSlots[i] do i=i+1 end
 macroSlots[i]={name,body}; return i
end
input:SetText(customPayload)
click('Create macros'); assert(createdCalls==0 and output:GetText():find('Burst',1,true))
click('Create macros'); assert(createdCalls==1 and macroSlots[121][1]=='Burst')
click('Create macros'); assert(createdCalls==1)
macroSlots[121][2]='different'; click('Create macros'); assert(createdCalls==1)
macroSlots={}; combat=true; click('Create macros'); assert(createdCalls==1); combat=false
function GetNumMacros() return 0,18 end
click('Create macros'); assert(createdCalls==1)
function GetNumMacros() return 0,0 end
failCreate=true; local count,err=ReboundCustomMacros:CreateMissing(customPayload)
assert(not count and err:find('Creation stopped',1,true)); failCreate=false
""")
print('New macro creation passed: explicit review, character scope, idempotence, body conflict, combat, full slots and API failure.')

lua.execute("""
function UnitClass() return 'Warlock','WARLOCK' end
function GetInventoryItemLink(unit,slot) if slot==16 then return '[Scepter]' end end
function GetTalentInfo(row,col) if row==1 and col==1 then return 999,'Backdraft',nil,true,true,196406 end end
function GetSpecializationInfo() return 267,'Destruction' end
function time() return 1700000000 end
function GetBuildInfo() return '7.3.5' end
macroSlots={[131]={'RBImm','#showtooltip\\n/petattack [harm]\\n/cast Immolate'}}
""")
lua.execute((ROOT/'addon/ReboundBridge/CharacterSync.lua').read_text(encoding='utf-8'))
lua.execute('ReboundCaptureCharacter()')
snapshot=bytes.fromhex(lua.globals().ReboundCharacterSnapshot).decode('utf-8')
assert 'SPEC:267' in snapshot and 'TALENT:1:196406' in snapshot
assert 'TALENT:1:999' not in snapshot and 'MACRO:131:' in snapshot
assert 'EQUIP:16:' in snapshot
print('Character snapshot passed: spec, talent spell ID (not talent ID), equipment and character macro export.')

# Verified on the real 7.3.5 client: MD Banish cache body 79 bytes, API body 80.
lua.execute("""
macroSlots={[122]={'MD Banish','#showtooltip Banish\\n/cast [@mouseover,harm,nodead][@focus,harm,nodead][] Banish\\n'}}
local body='#showtooltip Banish\\n/cast [@mouseover,harm,nodead][@focus,harm,nodead][] Banish'
assert(#body==79 and #macroSlots[122][2]==80)
assert(ReboundCustomMacros:Check('MD Banish',body)==122)
assert(ReboundCustomMacros:Check('MD Banish',body..'\\r\\n')==122)
assert(ReboundCustomMacros:Check('MD Banish',body:gsub('nodead','dead'))==nil)
assert(ReboundCustomMacros:Check('MD Banish',body..'\\n/petattack')==nil)
assert(ReboundCustomMacros:Normalize('/run print(1)\\n/run print(2)\\n')=='/run print(1)\\n/run print(2)')
""")
print('Live-client regression passed: terminal LF/CRLF ignored, changed conditions and extra commands rejected.')

lua.execute("""
local toggle=ReboundReserveSpellsToggle
assert(ReboundSettings.reserveUnlearned==true)
function toggle:GetChecked() return self.checked end
function GetSpecialization() return 1 end
function GetSpecializationInfo() return 267 end
function GetSpellInfo(id) if id==29722 then return 'Incinerate' elseif id==999999 then return 'Foreign' end end
function IsPlayerSpell() return false end
input:SetText('REBOUND:1:70305\\n29722=R')
toggle.checked=false; click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
toggle.checked=true; click('1. Preview'); assert(not buttons['2. Apply changes'].disabled)
assert(output:GetText():find('RESERVED',1,true))
local previous=GetBindingAction('R')
click('2. Apply changes'); assert(bindings.R=='SPELL Incinerate')
-- Learning does not require a new import: the saved spell command stays the same.
function IsPlayerSpell(id) return id==29722 end
assert(bindings.R=='SPELL Incinerate')
click('Restore last import'); assert(GetBindingAction('R')==previous)
function IsPlayerSpell() return false end
input:SetText('REBOUND:1:70305\\n999999=R'); click('1. Preview')
assert(buttons['2. Apply changes'].disabled)
input:SetText('REBOUND:1:70305\\n29722=R'); click('1. Preview')
toggle.checked=false; toggle.OnClick(toggle); assert(buttons['2. Apply changes'].disabled)
assert(ReboundSettings.reserveUnlearned==false)
toggle.checked=true
function GetSpecialization() return nil end
click('1. Preview'); assert(buttons['2. Apply changes'].disabled)
function GetSpecialization() return 1 end
click('1. Preview'); assert(not buttons['2. Apply changes'].disabled)
""")
print('Reserved spell checks passed: opt-in, active-spec catalog, saved command, restore and toggle invalidation.')

# Diagnostic-only proc IDs must never authorize an unlearned binding.
lua.execute('''
local oldInfo=GetSpellInfo
function GetSpellInfo(id) if id==42223 then return 'Rain of Fire effect' end; return oldInfo(id) end
function IsPlayerSpell() return false end
function GetSpecialization() return 1 end
function GetSpecializationInfo() return 267 end
local found=false; for _,id in ipairs(ReboundSpecSpells[267]) do if id==42223 then found=true end end
assert(found)
ReboundReserveSpellsToggle.checked=true
input:SetText('REBOUND:1:70305\\n42223=R'); click('1. Preview')
assert(buttons['2. Apply changes'].disabled)
''')
print('Diagnostic/action separation passed: a proc probe cannot authorize a reserved key.')

# Book evidence must not turn other-spec, passive, future or flyout entries into
# missing active actions. Pet evidence is separate from player spell knowledge.
lua.execute('''
function GetNumSpellTabs() return 3 end
function GetSpellTabInfo(tab)
 if tab==1 then return 'General',nil,0,4,nil,0,false end
 if tab==2 then return 'Other spec',nil,4,1,nil,265,false end
 return 'Hidden',nil,5,1,nil,0,true
end
function GetSpellBookItemInfo(slot,book)
 if book=='pet' then return 'PETACTION',700001 end
 if slot==3 then return 'FUTURESPELL',900003 end
 if slot==4 then return 'FLYOUT',10 end
 return 'SPELL',900000+slot
end
function IsPassiveSpell(slot,book) return book=='spell' and slot==2 end
function HasPetSpells() return 1 end
function GetSpellBookItemName() return 'Pet ability' end
function GetSpellInfo(id) return 'Test '..id end
function GetItemCount() return 2 end
click('Client report')
local result=output:GetText()
assert(result:find('BOOK 900001',1,true))
assert(not result:find('BOOK 900002',1,true))
assert(not result:find('900003',1,true))
assert(not result:find('900005',1,true))
assert(not result:find('900006',1,true))
assert(result:find('PET 700001 Pet ability passive=false',1,true))
assert(result:find('book=General passive=true',1,true))
assert(result:find('Healthstones in bags: 2',1,true))
''')
print('Client report evidence passed: active/passive, off-spec, hidden, future, flyout and pet separation.')

lua.execute('''
local draft=input:GetText(); local saved=saves
ReboundSpellbook={Export=function() return 'REBOUND_BOOK:1:70305\\nSPEC:267' end,
 HasPlayerAction=function(self,id) return id==900001 end}
click('Character spells')
assert(output:GetText():find('REBOUND_BOOK:1:70305',1,true))
assert(input:GetText()==draft and saves==saved)
assert(buttons['2. Apply changes'].disabled)
-- Profession/general actions can exist in the active book while IsPlayerSpell is false.
input:SetText('REBOUND:1:70305\\n900001=R'); click('1. Preview')
assert(not buttons['2. Apply changes'].disabled)
local previous=GetBindingAction('R')
ReboundSpellbook.HasPlayerAction=function() return false end
click('2. Apply changes'); assert(GetBindingAction('R')==previous)
''')
print('Character spellbook UI and direct binding passed: read-only export, preserved draft, stale learned-action rejection.')

lua.execute('''
local draft=input:GetText(); local saved=saves
click('Auras') -- Missing file after /reload must give a restart message, not mutate bindings.
assert(buttons['2. Apply changes'].disabled and input:GetText()==draft)
ReboundAuras={ShowUI=function() auraOpened=true end}
click('Auras')
assert(auraOpened and saves==saved and input:GetText()==draft)
assert(buttons.Auras:GetFrameLevel()>input:GetFrameLevel())
assert(not ReboundBridgeFrame:IsShown())
''')
print('Aura entry passed: missing module, dedicated review, preserved import draft, no binding save, stale Apply disabled.')

# Learning layout review must expose the pending Apply step and clear it on exit.
lua.execute("""
local learning=buttons['Learning UI']
local applied=0
ReboundGuide={Preview=function() return {text='layout preview'} end,
  Setup=function() applied=applied+1 end}
learning.OnClick(); assert(learning:GetText()=='Apply' and applied==0)
learning.OnClick(); assert(learning:GetText()=='Learning UI' and applied==1)
learning.OnClick(); click('Import text'); assert(learning:GetText()=='Learning UI')
learning.OnClick(); ReboundBridgeFrame:Hide(); assert(learning:GetText()=='Learning UI')
ReboundGuide.Preview=function() error('preview failed') end
learning.OnClick(); assert(learning:GetText()=='Learning UI' and applied==1)
""")
print('Learning UI label lifecycle passed: preview, apply, navigation, close and error (mock).')
