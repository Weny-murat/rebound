"""Native ElvUI placement, rollback and restore tests under Lua 5.1."""
import pathlib, sys
ROOT=pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'build/test_deps'))
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
lua.execute('''
SlashCmdList={}
function CreateFrame() return {RegisterEvent=function() end,SetScript=function() end} end
bindings={E='SPELL Known',Q='SPELL Future',['SHIFT-E']='MACRO Burst',W='MOVEFORWARD',F8='TOGGLEBAG1'}
macros={[131]={name='Burst',body='/petattack\\n/use 13'}}
slots={[49]={kind='spell',id=99}}
function GetBindingAction(k) return bindings[k] or '' end
function GetBindingKey(c) for k,v in pairs(bindings) do if c==v then return k end end end
function SetBinding(k,c) if failKey==k then failKey=nil; return false end; bindings[k]=c; return true end
function SaveBindings() end
function RegisterStateDriver(frame,attribute,condition)
 assert(not InCombatLockdown()); frame.visibility=condition; frame.shown=condition~='hide'
end
function GetCurrentBindingSet() return 2 end
function GetSpecialization() return 1 end
function UnitName() return 'Tester' end
function GetRealmName() return 'Realm' end
function InCombatLockdown() return combat end
function GetSpellInfo(v)
  local names={[10]='Known',[20]='Future',[99]='Old'}
  for id,name in pairs(names) do if v==id or v==name then return name,nil,'icon',nil,nil,nil,id end end
end
function IsPlayerSpell(id) return id~=20 or futureLearned end
function GetItemInfo() end
function GetMacroInfo(id) local m=macros[id]; if m then return m.name,'icon',m.body end end
function GetMacroIndexByName(name) for id,m in pairs(macros) do if m.name==name then return id end end; return 0 end
function GetNumMacros() if full then return 120,18 end; local a,c=0,0; for id in pairs(macros) do if id>120 then c=c+1 else a=a+1 end end; return a,c end
function CreateMacro(name,icon,body,character)
 for id=character and 121 or 1,character and 138 or 120 do if not macros[id] then macros[id]={name=name,body=body}; return id end end
end
function EditMacro(id,name,icon,body) macros[id].icon=icon end
function ClearCursor() cursor=nil end
function GetCursorInfo() if cursor then return cursor.kind,cursor.id end end
function PickupSpell(id) if IsPlayerSpell(id) then cursor={kind='spell',id=id} end end
function PickupItem() end
function PickupMacro(id) assert(macros[id]); cursor={kind='macro',id=id} end
function PickupAction(slot) cursor=slots[slot]; slots[slot]=nil end
function PlaceAction(slot) slots[slot],cursor=cursor,slots[slot] end
function GetActionInfo(slot) local a=slots[slot]; if a then return a.kind,a.id end end
function print() end
local function copy(t) local o={}; for k,v in pairs(t) do o[k]=type(v)=='table' and copy(v) or v end; return o end
profiles={Original={unitframe={units={player={classbar={enable=true,detachFromFrame=true}}}},actionbar={stanceBar={}}}}; current='Original'
for i=1,6 do profiles.Original.actionbar['bar'..i]={alpha=.7}; _G['ElvUI_Bar'..i]={SetAlpha=function(self,v) self.alpha=v end} end
for _,name in ipairs({'player','target','focus','pet','targettarget','party','raid','raid40'}) do
  local unit=profiles.Original.unitframe.units[name] or {}
  profiles.Original.unitframe.units[name]=unit
  unit.width=270; unit.height=54; unit.name={}; unit.health={}; unit.power={enable=true}
  unit.castbar={}; unit.buffs={enable=true,priority='keep-filter'}; unit.debuffs={enable=true}; unit.aurabar={enable=true}; unit.healPrediction=true
  unit.visibility='original visibility'
end
profiles.Original.auras={buffs={},debuffs={}}
local data={profile=profiles.Original,profiles=profiles}
function data:GetCurrentProfile() return current end
function data:GetProfiles() local t={}; for k in pairs(profiles) do t[#t+1]=k end; return t end
function data:SetProfile(n) current=n; profiles[n]=profiles[n] or {}; self.profile=profiles[n] end
function data:CopyProfile(n) profiles[current]=copy(profiles[n]); self.profile=profiles[current] end
ElvUI={{initialized=true,data=data,UpdateAll=function() end}}
local region={SetAllPoints=function() end,SetColorTexture=function() end,SetPoint=function() end,SetText=function() end,SetTextColor=function() end,SetShown=function(self,v) self.shown=v end}
ElvUI_Bar2Button6={GetAction=function() return 'action',54 end,
CreateTexture=function(self) self.shade=setmetatable({},{__index=region}); return self.shade end,
CreateFontString=function(self) self.label=setmetatable({},{__index=region}); return self.label end}

''')
for file in ['CustomMacros.lua','LearningGuide.lua']:
 lua.execute((ROOT/'addon/ReboundBridge'/file).read_text(encoding='utf-8'))
lua.execute('''
local originalBody=macros[131].body
-- Capacity and combat failure must not mutate bindings or slots.
full=true; assert(not pcall(ReboundGuide.Setup,ReboundGuide)); full=false
assert(bindings.Q=='SPELL Future' and slots[49].id==99 and current=='Original')
combat=true; assert(not pcall(ReboundGuide.Setup,ReboundGuide)); combat=false
-- Failed binding must restore an overwritten slot and all keys.
failKey='E'; assert(not pcall(ReboundGuide.Setup,ReboundGuide))
assert(slots[49].id==99 and slots[50]==nil and bindings.Q=='SPELL Future')
-- Successful placement uses native slots and native commands.
ReboundGuide:Setup()
assert(current=='Rebound' and profiles.Original.actionbar.bar2.alpha==.7)
assert(profiles.Rebound.actionbar.font=='Expressway' and profiles.Rebound.actionbar.fontSize==14)
assert(profiles.Rebound.unitframe.fontSize==14 and profiles.Rebound.unitframe.fontOutline=='OUTLINE')
assert(profiles.Original.actionbar.fontSize==nil and profiles.Original.unitframe.fontSize==nil)
local pet=profiles.Rebound.actionbar.barPet
assert(pet.enabled and pet.buttons==10 and pet.buttonsPerRow==10 and pet.buttonsize==24)
assert(pet.widthMult==1 and pet.heightMult==1 and not pet.backdrop)
assert(profiles.Rebound.movers.PetAB=='BOTTOM,ElvUIParent,BOTTOM,0,230')
assert(pet.visibility=='[petbattle] hide;[pet,novehicleui,nooverridebar,nopossessbar] show;hide')
-- Include a conservative 6px frame padding: no overlap with five rows or WA.
assert(28+4*38+32+6<230 and 230+24+6<280)
assert((10*24+9*3+6)/2 < 250-140/2) -- pet unitframe stays clear horizontally.
assert(profiles.Original.actionbar.barPet==nil)
assert(profiles.Rebound.movers.ElvUF_PartyMover=='BOTTOMLEFT,ElvUIParent,BOTTOM,-392,380')
assert(profiles.Rebound.movers.ElvUF_Raid40Mover=='BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,132,380')
assert(profiles.Rebound.movers.ElvUF_PlayerMover=='BOTTOM,ElvUIParent,BOTTOM,-250,280')
assert(profiles.Rebound.movers.ElvUF_PlayerCastbarMover=='BOTTOMLEFT,ElvUF_Player,TOPLEFT,0,28')
assert(profiles.Rebound.unitframe.units.player.classbar.enable)
assert(profiles.Rebound.unitframe.units.player.width==180 and profiles.Rebound.unitframe.units.player.height==44)
assert(profiles.Rebound.unitframe.units.target.width==180)
assert(profiles.Rebound.unitframe.units.raid40.height==42 and profiles.Rebound.unitframe.units.raid40.growthDirection=='UP_RIGHT')
assert(profiles.Rebound.unitframe.units.party.visibility=='original visibility')
assert(profiles.Rebound.unitframe.units.party.healPrediction and profiles.Rebound.unitframe.units.party.buffs.enable)
assert(profiles.Original.unitframe.units.player.width==270)
assert(profiles.Rebound.general.talkingHeadFrameScale==0.6)
assert(profiles.Rebound.movers.TalkingHeadFrameMover=='TOP,ElvUIParent,TOP,0,-80')
assert(profiles.Rebound.auras.buffs.size==28 and profiles.Rebound.auras.buffs.durationFontSize==12)
assert(not profiles.Rebound.unitframe.units.player.aurabar.enable)
assert(not profiles.Rebound.unitframe.units.target.aurabar.enable)
assert(not profiles.Rebound.unitframe.units.player.buffs.enable)
assert(profiles.Rebound.unitframe.units.target.buffs.enable)
assert(profiles.Rebound.unitframe.units.target.buffs.attachTo=='DEBUFFS')
assert(profiles.Rebound.unitframe.units.target.buffs.yOffset==4)
assert(profiles.Rebound.unitframe.units.target.debuffs.yOffset==4)
assert(profiles.Rebound.movers.ElvUF_TargetCastbarMover=='TOPLEFT,ElvUF_Target,BOTTOMLEFT,0,-6')
assert(profiles.Rebound.unitframe.units.target.buffs.priority=='keep-filter')
assert(profiles.Original.unitframe.units.player.aurabar.enable)
assert(profiles.Rebound.unitframe.units.party.buffs.enable)
assert(profiles.Rebound.unitframe.units.player.name.position~=profiles.Rebound.unitframe.units.player.health.position)
assert(not profiles.Rebound.unitframe.units.player.classbar.detachFromFrame)
local oldSpecInfo=GetSpecializationInfo
GetSpecializationInfo=function() return 269 end
ReboundAuraPackages={[269]={group={uid='group'},trackers={{kind='resource',powerType=12,uid='chi'}}}}
local auras={group={},chi={reboundAura={owner='Rebound'}}}
WeakAuras={GetDataByUID=function(uid) return auras[uid] end}
ReboundGuide:RefreshResources(); assert(not profiles.Rebound.unitframe.units.player.classbar.enable)
local previousAuras=ReboundAuras
auras.chi.id='Chi'
ReboundAuras={DisplayStatus=function()return 'hidden' end}
ReboundGuide:RefreshResources(); assert(profiles.Rebound.unitframe.units.player.classbar.enable)
ReboundAuras.DisplayStatus=function()return 'visible' end
ReboundGuide:RefreshResources(); assert(not profiles.Rebound.unitframe.units.player.classbar.enable)
ReboundAuras=previousAuras
auras.chi=nil
combat=true; ReboundGuide:RefreshResources(); assert(not profiles.Rebound.unitframe.units.player.classbar.enable)
combat=false; ReboundGuide:RefreshResources(); assert(profiles.Rebound.unitframe.units.player.classbar.enable)
auras.chi={reboundAura={owner='Rebound'},load={use_never=true}}
ReboundGuide:RefreshResources(); assert(profiles.Rebound.unitframe.units.player.classbar.enable)
local oldAuraApi=ReboundAuras
WeakAuras={}; ReboundAuras={FindByUID=function(_,uid) return auras[uid] end}
auras.chi={reboundAura={owner='Rebound'}}
ReboundGuide:RefreshResources(); assert(not profiles.Rebound.unitframe.units.player.classbar.enable)
auras.chi=nil
ReboundGuide:RefreshResources(); assert(profiles.Rebound.unitframe.units.player.classbar.enable)
ReboundAuras=oldAuraApi
WeakAuras=nil; ReboundAuraPackages=nil; GetSpecializationInfo=oldSpecInfo

assert(slots[54].kind=='macro' and slots[55].id==10 and slots[67].id==131)
assert(macros[slots[54].id].body=='#showtooltip Future\\n/cast Future')
assert(macros[131].body==originalBody)
assert(bindings.Q=='MULTIACTIONBAR2BUTTON6' and bindings.E=='MULTIACTIONBAR2BUTTON7')
assert(bindings['SHIFT-E']=='MULTIACTIONBAR1BUTTON7' and bindings.W=='MOVEFORWARD')
assert(bindings.F8=='REBOUND_TOGGLE_GUIDE')
assert(not profiles.Rebound.actionbar.bar6.enabled and profiles.Rebound.actionbar.bar6.buttons==12)
assert(not profiles.Rebound.actionbar.bar5.enabled and profiles.Rebound.actionbar.stanceBar.enabled)
assert(not ReboundGuide:GetState().nativeBars[6])
assert(ReboundGuide:IsUnlearned(54) and not ReboundGuide:IsUnlearned(55) and not ReboundGuide:IsUnlearned(67))
assert(ElvUI_Bar2Button6.shade.shown and ElvUI_Bar2Button6.label.shown)
futureLearned=true; ReboundGuide:RefreshAvailability()
assert(not ReboundGuide:IsUnlearned(54) and not ElvUI_Bar2Button6.shade.shown and not ElvUI_Bar2Button6.label.shown)
futureLearned=false; ReboundGuide:RefreshAvailability(); assert(ElvUI_Bar2Button6.label.shown)
slots[13]={kind='spell',id=99}
profiles.Rebound.movers.ElvAB_6='user position'
assert(profiles.Rebound.actionbar.bar2.buttons==7 and not profiles.Rebound.actionbar.bar2.mouseover)
assert(not profiles.Rebound.actionbar.bar4.enabled and not profiles.Rebound.actionbar.bar1.enabled)
assert(profiles.Rebound.actionbar.bar2.buttonsize==32 and not profiles.Rebound.actionbar.bar2.showGrid)
ReboundGuide:Toggle(); assert(not ElvUI_Bar2.shown and ElvUI_Bar2.alpha==1)
combat=true; ReboundGuide:Toggle(); assert(not ElvUI_Bar2.shown); combat=false
ReboundGuide:Refresh(); assert(ElvUI_Bar2.shown)
-- Obsolete unbound slots are backed up; occupied destinations still stop safely.
slots[63]={kind='spell',id=99}
slots[69]={kind='equipmentset',id=27}
profiles.Rebound.movers.ElvUF_PartyMover='BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,285,310'
profiles.Rebound.movers.ElvUF_PlayerMover='BOTTOM,ElvUIParent,BOTTOM,-300,270'
profiles.Rebound.movers.ElvUF_TargetMover='BOTTOM,ElvUIParent,BOTTOM,300,270'
profiles.Rebound.reboundFrameStyle={player={resized=true,moved=true},target={moved=true}}
profiles.Rebound.unitframe.units.player.width=204
profiles.Rebound.unitframe.units.player.castbar.width=204
ReboundGuide:Setup(); assert(slots[63]==nil)
assert(slots[69].id==27 and not ReboundGuide:GetState().nativeBackup.slots[69])
assert(profiles.Rebound.movers.ElvUF_PlayerMover=='BOTTOM,ElvUIParent,BOTTOM,-300,270')
assert(profiles.Rebound.movers.ElvUF_TargetMover=='BOTTOM,ElvUIParent,BOTTOM,300,270')
assert(profiles.Rebound.unitframe.units.player.width==204 and profiles.Rebound.unitframe.units.player.castbar.width==204)
assert(profiles.Rebound.movers.ElvUF_PartyMover=='BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,285,310')
assert(ReboundGuide:GetState().nativeBackup.slots[63].id==99)
slots[63]={kind='spell',id=99}
bindings['SHIFT-3']='SPELL Known'
assert(not pcall(ReboundGuide.Setup,ReboundGuide)); assert(slots[63].id==99)
bindings['SHIFT-3']=nil
-- Adding/removing primary assignments cannot move existing keys or leave ghosts.
bindings['1']='SPELL Old'; ReboundGuide:Setup()
assert(slots[49].id==99 and slots[54].kind=='macro' and bindings.E=='MULTIACTIONBAR2BUTTON7')
bindings['1']=nil; ReboundGuide:Setup()
assert(slots[49]==nil and slots[54].kind=='macro')
-- Extra-key positions persist as other extras are added or removed.
bindings.Z='SPELL Old'; ReboundGuide:Setup(); local z=bindings.Z
bindings['ALT-Z']='SPELL Known'; ReboundGuide:Setup(); assert(bindings.Z==z)
bindings.Z=nil; ReboundGuide:Setup(); assert(slots[1]==nil and slots[2].id==10)
bindings.Z='SPELL Old'; ReboundGuide:Setup(); assert(bindings.Z==z and slots[1].id==99)
bindings.Z=nil; bindings['ALT-Z']=nil; ReboundGuide:Setup()
assert(slots[1]==nil and slots[2]==nil and slots[13].id==99)
-- Capacity failure leaves the current layout intact.
local overflow={}
for i=1,13 do overflow[i]={key='EXTRA'..i,kind='spell',id=10} end
assert(not pcall(ReboundGuide.Plan,ReboundGuide,overflow))
assert(bindings.E=='MULTIACTIONBAR2BUTTON7' and slots[55].id==10 and slots[13].id==99)
-- Repeat setup must retain the original snapshot and not create more macros.
local a,c=GetNumMacros(); ReboundGuide:Setup(); local a2,c2=GetNumMacros(); assert(a==a2 and c==c2)
assert(slots[13].id==99 and profiles.Rebound.movers.ElvAB_6=='user position')
ReboundGuide:Restore()
assert(current=='Original' and bindings.F8=='TOGGLEBAG1')
assert(slots[49].id==99 and slots[50]==nil and slots[61]==nil)
assert(bindings.Q=='SPELL Future' and bindings['SHIFT-E']=='MACRO Burst')
''')
print('PASS: native placement, macro fallback, capacity preflight, rollback, repeat setup, F8 and restore')

lua.execute(r"""
local oldInfo=GetSpellInfo
local names={[17]='Shield',[585]='Smite',[589]='Pain',[9484]='Shackle',[61999]='Raise Ally',[20707]='Soulstone',[47540]='Penance',[32375]='Mass Dispel',[29722]='Incinerate',[116858]='Chaos Bolt',[15407]='Mind Flay',[5740]='Rain of Fire'}
function GetSpellInfo(v)
  for id,name in pairs(names) do if v==id or v==name then return name,nil,'icon',nil,nil,nil,id end end
  return oldInfo(v)
end
function IsPlayerSpell() return true end
assert(ReboundGuide:SpellMacroBody(17)=='#showtooltip Shield\n/cast [@mouseover,help,nodead][help,nodead][@player] Shield')
assert(ReboundGuide:SpellMacroBody(589)=='#showtooltip Pain\n/cast [@mouseover,harm,nodead][harm,nodead] Pain')
assert(ReboundGuide:SpellMacroBody(61999)=='#showtooltip Raise Ally\n/cast [@mouseover,help,dead][help,dead] Raise Ally')
assert(ReboundGuide:SpellMacroBody(20707)=='#showtooltip Soulstone\n/cast [@mouseover,help][help][@player] Soulstone')
assert(ReboundGuide:SpellMacroBody(47540)=='#showtooltip Penance\n/cast [@mouseover,help,nodead][@mouseover,harm,nodead][help,nodead][harm,nodead][@player] Penance')
assert(ReboundGuide:SpellMacroBody(585)=='#showtooltip Smite\n/cast [@mouseover,harm,nodead][harm,nodead] Smite')
assert(ReboundGuide:SpellMacroBody(32375)=='#showtooltip Mass Dispel\n/cast Mass Dispel')
for _,id in ipairs({29722,116858,15407}) do
 assert(ReboundGuide:SpellMacroBody(id):find('[@mouseover,harm,nodead][harm,nodead]',1,true))
end
assert(ReboundGuide:SpellMacroBody(5740)=='#showtooltip Rain of Fire\n/cast Rain of Fire')
-- Legacy generated unlearned macro migrates; user macro body stays untouched.
local legacy=CreateMacro('RB_S9484','icon','#showtooltip Shackle\n/cast Shackle',false)
bindings={Q='SPELL Shield',E='SPELL Smite',R='SPELL Pain',S='SPELL Penance',F='MACRO Burst',['ALT-Q']='MACRO RB_S9484',['SHIFT-Q']='SPELL Raise Ally'}
local userBody=macros[131].body
ReboundGuide:Setup()
assert(slots[54].kind=='macro' and macros[slots[54].id].name=='RB_M17')
assert(slots[55].kind=='macro' and macros[slots[55].id].name=='RB_M585')
assert(macros[slots[56].id].name=='RB_M589')
assert(macros[slots[42].id].name=='RB_M9484')
assert(macros[legacy].body=='#showtooltip Shackle\n/cast Shackle')
assert(macros[131].body==userBody and slots[58].id==131)
local a,c=GetNumMacros(); ReboundGuide:Setup(); local a2,c2=GetNumMacros(); assert(a==a2 and c==c2)
""")
print('PASS: friendly, hostile, hybrid, resurrection targeting; direct/ground spells; legacy migration and custom macro preservation')

lua.execute(r"""
-- Spec changes replace WoW action slots while saved ownership can still refer to
-- the old spec. Converting the exact action already bound to Q is authorized.
slots[54]={kind='spell',id=585}
bindings.Q='MULTIACTIONBAR2BUTTON6'
ReboundGuide:GetState().managedSlots[54]={kind='macro',id=999,name='PreviousSpec',body='/cast Old'}
ReboundGuide:Setup()
assert(slots[54].kind=='macro' and macros[slots[54].id].name=='RB_M585')
-- A direct import may not replace an unrelated manually placed action.
slots[54]={kind='spell',id=99}
bindings.Q='SPELL Shield'
assert(not pcall(ReboundGuide.Setup,ReboundGuide))
assert(slots[54].kind=='spell' and slots[54].id==99)
""")
print('PASS: stale spec ownership permits bound-action conversion; unrelated manual actions remain protected')

lua.execute("""
local oldBindings,oldSlots,oldState=bindings,slots,ReboundGuideState
ReboundGuideState={}; slots={}
for _,value in ipairs({'Healthstone','5512','item:5512'}) do
 bindings={['SHIFT-S']='ITEM '..value}
 local rows=ReboundGuide:Collect()
 assert(#rows==1 and rows[1].id==5512 and rows[1].kind=='item')
 local plan=ReboundGuide:Plan(rows)
 assert(plan.rows[1].kind=='macro' and plan.rows[1].body=='#showtooltip item:5512\\n/use item:5512')
end
bindings,slots,ReboundGuideState=oldBindings,oldSlots,oldState
""")
print('PASS: uncached Healthstone name and numeric bindings resolve to an item-ID fallback macro')

lua.execute(r"""
local oldBindings,oldSlots,oldState=bindings,slots,ReboundGuideState
local oldPlace=PlaceAction
ReboundGuideState={}; bindings={S='SPELL Shield'}; slots={[60]={kind='summonmount',id=83}}
local display={999,83}
C_MountJournal={GetNumDisplayedMounts=function() return #display end,
 Pickup=function(index) cursor={kind='mount',id=index==0 and 268435455 or display[index]} end}
function PlaceAction(slot)
 if cursor and cursor.kind=='mount' then cursor.kind='summonmount' end
 oldPlace(slot)
end
local plan=ReboundGuide:Plan()
assert(plan.backup.slots[60].kind=='summonmount' and plan.backup.slots[60].id==83)
assert(slots[60].id==83 and not cursor)
ReboundGuide:Setup()
assert(slots[60].kind~='summonmount')
display={83,999} -- Journal order can change before restoring.
ReboundGuide:Restore()
assert(slots[60].kind=='summonmount' and slots[60].id==83)
ReboundGuideState={}; display={999}
local ok,err=pcall(ReboundGuide.Plan,ReboundGuide)
assert(not ok and tostring(err):find('Clear mount journal search/filters',1,true))
assert(slots[60].id==83 and bindings.S=='SPELL Shield' and not cursor)
PlaceAction=oldPlace; C_MountJournal=nil
bindings,slots,ReboundGuideState=oldBindings,oldSlots,oldState
""")
print('PASS: mount backup/restore survives journal reordering; filtered mounts fail before mutation')

lua.execute(r"""
local oldBindings,oldSlots,oldState=bindings,slots,ReboundGuideState
local oldPickup,oldInfo=PickupSpell,GetSpellInfo
function GetSpellInfo(id) if id==48018 then return 'Demonic Circle' end; return oldInfo(id) end
function PickupSpell(id) if id~=48018 then oldPickup(id) end end
ReboundGuideState={}; bindings={S='SPELL Shield'}; slots={[60]={kind='spell',id=48018}}
ReboundGuide:Setup()
ReboundGuide:Restore()
assert(slots[60].kind=='macro')
assert(macros[slots[60].id].body=='#showtooltip Demonic Circle\n/cast Demonic Circle')
assert(bindings.S=='SPELL Shield')
PickupSpell,GetSpellInfo=oldPickup,oldInfo
bindings,slots,ReboundGuideState=oldBindings,oldSlots,oldState
""")
print('PASS: old unlearned talent slot restores through a cast macro without changing the original backup')


lua.execute(r"""
local originalInfo,originalLearned=GetSpellInfo,IsPlayerSpell
local mendKnown=false
function GetSpecializationInfo() return activeHealSpec or 256 end
function GetSpellInfo(id)
 if id==186263 then return 'Shadow Mend',nil,'mend-icon' end
 if id==2061 then return 'Flash Heal',nil,'flash-icon' end
 return originalInfo(id)
end
function IsPlayerSpell(id)
 if id==186263 then return mendKnown end
 if id==2061 then return not mendKnown end
 return originalLearned(id)
end
function IsSpellKnown(id) return IsPlayerSpell(id) end
function EditMacro(id,name,icon,body)
 assert(not InCombatLockdown())
 if body then macros[id].body=body end
 if icon then macros[id].icon=icon end
end
combat=false;ReboundSettings={nativeMouseover=true}
local low=ReboundGuide:SpellMacroBody(186263)
assert(low=='#showtooltip Flash Heal\n/cast [@mouseover,help,nodead][help,nodead][@player] Flash Heal')
local index=CreateMacro('RB_M186263','icon',low,true)
local beforeBindings=bindings
mendKnown=true;combat=true
ReboundGuide:RefreshAdaptiveMacros();assert(macros[index].body==low)
combat=false;ReboundGuide:RefreshAdaptiveMacros()
assert(macros[index].body:find('Shadow Mend',1,true) and macros[index].icon=='mend-icon')
assert(bindings==beforeBindings and GetMacroIndexByName('RB_M186263')==index)
local high=macros[index].body
mendKnown=false;ReboundGuide:RefreshAdaptiveMacros();assert(macros[index].body==low)
activeHealSpec=257;macros[index].body=high;ReboundGuide:RefreshAdaptiveMacros();assert(macros[index].body==high)
activeHealSpec=256;macros[index].body=low..'\n/petattack';mendKnown=true
ReboundGuide:RefreshAdaptiveMacros();assert(macros[index].body==low..'\n/petattack')
macros[index].body=low;slots[54]={kind='macro',id=index}
mendKnown=false;assert(not ReboundGuide:IsUnlearned(54))
ReboundSettings.nativeMouseover=false
assert(ReboundGuide:SpellMacroBody(186263)=='#showtooltip Flash Heal\n/cast Flash Heal')
""")
print('PASS: Disc Flash Heal/Shadow Mend learned-state macro, mouseover/direct, icon, combat deferral, stable identity and edited/off-spec preservation (mock).')

if __name__ == '__main__':
    lua.execute('''
function GetSpellInfo(id)return 'Spell'..id end
function GetBindingKey(cmd)return ({['SPELL Spell1']='E',ACTIONBUTTON1='3',MULTIACTIONBAR2BUTTON1='SHIFT-F'})[cmd] end
function GetBindingAction(key)return ({E='SPELL Spell1',['3']='TOGGLEBAG1',['SHIFT-F']='MULTIACTIONBAR2BUTTON1'})[key] end
function GetActionInfo(slot)if slot==1 then return 'spell',2 end end
ElvUI_Bar2Button1={GetAction=function()return 'action',88 end}
function GetMacroInfo()return 'Talent' end
function GetMacroSpell()return 'Spell3',nil,3 end
local action=GetActionInfo
function GetActionInfo(slot)if slot==88 then return 'macro',7 end return action(slot) end
assert(ReboundGuide:AdviceKey(1)=='E')
assert(not ReboundGuide:AdviceKey(2))
assert(ReboundGuide:AdviceKey(3)=='S-F')
''')
