"""Replay/boundary tests; synthetic API events, NOT private-server acceptance."""
from pathlib import Path
import sys,json,runpy
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'build/test_deps'))
from lupa.lua51 import LuaRuntime
lua=LuaRuntime(unpack_returned_tuples=True)
lua.execute('''
clock=100;selected=true;spec=267;stacks=0;haste=10;combat=false
function CreateFrame() local f={};function f:RegisterEvent()end;function f:UnregisterEvent()end;function f:SetScript(k,v)self[k]=v end;testFrame=f;return f end
function GetTime()return clock end
function time()return 10000 end
function GetBuildInfo()return '7.3.5','26972'end
function GetSpecialization()return 1 end
function GetSpecializationInfo()return spec end
function GetTalentInfo(row,col)return 1,'Talent',nil,selected and row==1 and col==1,nil,196406 end
function UnitGUID(unit)return unit=='player' and 'Player-private-1' or unit=='target' and 'Creature-private-2' or nil end
function UnitCanAttack()return true end
function UnitIsDead()return false end
function InCombatLockdown()return combat end
function UnitSpellHaste()return haste end
function UnitBuff(_,i)if i==1 and stacks>0 then return 'Backdraft',nil,nil,stacks,nil,15,clock+15,'player',nil,nil,117828 end end
function GetSpellInfo(id)return 'Spell '..id end
function SetBinding()error('Must not write bindings')end
function CastSpellByID()error('Must not cast')end
function LearnTalent()error('Must not change talents')end
function CreateMacro()error('Must not create macros')end
''')
lua.execute((ROOT/'addon/ReboundBridge/MechanicTests.lua').read_text(encoding='utf-8'))
lua.execute('''
local p=ReboundMechanicTests
spec=251;assert(not pcall(p.Start,p));spec=267
selected=false;p:Start();p:Stop();selected=true
combat=true;assert(not pcall(p.Start,p));combat=false
stacks=2;assert(not pcall(p.Start,p));stacks=0
local actor={serial=UnitGUID('player'),total=100,spells={_ActorTable={[29722]={total=100,counter=1}}}}
local segment={[1]={_ActorTable={actor}},GetCombatId=function()return 5 end}
Details={version='v7.3.5.5572',GetCurrentCombat=function()return segment end,ResetSegmentData=function()error('Must not reset Details')end}
function UnitRace()return 'Blood Elf','BloodElf' end
function GetInventoryItemLink(_,slot)if slot==13 then return 'item:137419:full-bonus-link' end end
function GetDetailedItemLevelInfo(link)assert(link=='item:137419:full-bonus-link');return 855 end
p:Start();assert(p.active.detailsStart.total==100)
assert(p.active.metadata.race=='BloodElf' and p.active.metadata.itemStats[13].effectiveLevel==855)
GetDetailedItemLevelInfo=nil
assert(p:Analyze(p.active).status=='Recording / collecting evidence')
p.active.issues.targetChanged=true
assert(p:Analyze(p.active).status=='Incomplete / conditions changed')
p.active.issues.targetChanged=nil
function cleu(token,id,src,dst)
 p:OnEvent('COMBAT_LOG_EVENT_UNFILTERED',clock,token,false,src or UnitGUID('player'),'Player',0,0,dst or UnitGUID('player'),'Target',0,0,id,'Spell',4,'BUFF',1)
end
function cast(buff,success)
 stacks=buff and 2 or 0
 p:OnEvent('UNIT_SPELLCAST_START','player','Incinerate','',123,29722)
 clock=clock+(buff and 1.5 or 2)
 p:OnEvent(success and 'UNIT_SPELLCAST_SUCCEEDED' or 'UNIT_SPELLCAST_INTERRUPTED','player','Incinerate','',123,29722)
end
for i=1,3 do
 cast(false,true)
 cleu('SPELL_CAST_SUCCESS',17962);clock=clock+.1;cleu('SPELL_AURA_APPLIED',117828)
 cast(true,true);cleu('SPELL_CAST_SUCCESS',29722);clock=clock+.1;cleu('SPELL_AURA_REMOVED_DOSE',117828)
end
cast(true,false)
local s=p:Stop();local r=p:Analyze(s)
assert(r.status=='Trigger and consumption observed' and r.triggers==3 and r.consumptions==3 and r.baseline==3 and r.buffed==3 and r.cancelled==1)
assert(actor.total==100 and s.detailsEnd.segment==5)
assert(p:Report(s):find('NOT certified',1,true))
exported=p:Export(s)
-- Aura from another player and unpaired expiry must not count as this player's effect.
stacks=0;p:Start();cleu('SPELL_CAST_SUCCESS',17962);cleu('SPELL_AURA_APPLIED',117828,'Player-other');cleu('SPELL_AURA_REMOVED',117828)
local no=p:Analyze(p:Stop());assert(no.triggers==0 and no.consumptions==0 and no.status=='Insufficient data')
-- Changing haste invalidates a timing sample.
p:Start();p:OnEvent('UNIT_SPELLCAST_START','player','',nil,123,29722);haste=20;clock=clock+1;p:OnEvent('UNIT_SPELLCAST_SUCCEEDED','player','',nil,123,29722)
assert(p:Analyze(p:Stop()).baseline==0)
-- Stat proc evidence is bounded, deduplicated and attached to casts/damage.
CR_HASTE_SPELL=20
function GetCombatRating()return 1000 end
function GetCombatRatingBonus()return 3 end
function UnitStat()return 100,120,20,0 end
function UnitDebuff()return nil end
function UnitCastingInfo()return 'Incinerate','','Incinerate',123,clock*1000,(clock+2)*1000,false,42,false,29722 end
p:Start();local first=p.stateIndex;p:Observe('same');assert(p.stateIndex==first)
assert(p.active.states[first].stats.intellect.effective==120)
assert(p.active.states[first].stats.ratings.CR_HASTE_SPELL.raw==1000)
haste=30;p:OnEvent('UNIT_SPELL_HASTE','player');assert(p.stateIndex==first+1)
p:OnEvent('UNIT_SPELLCAST_START','player','',nil,123,29722)
assert(p.cast.planned.available and p.cast.planned.seconds==2 and p.cast.stateBefore==p.stateIndex)
p:OnEvent('UNIT_SPELLCAST_DELAYED','player','',nil,123,29722);assert(p.cast.delayed)
clock=clock+2;p:OnEvent('UNIT_SPELLCAST_SUCCEEDED','player','',nil,123,29722)
p:OnEvent('COMBAT_LOG_EVENT_UNFILTERED',clock,'SPELL_DAMAGE',false,UnitGUID('player'),'p',0,0,UnitGUID('target'),'t',0,0,29722,'s',4,100,0,4,3,2,1,true)
local damage=p.active.events[#p.active.events]
assert(damage.amount==100 and damage.absorbed==1 and damage.critical and damage.state==p.stateIndex)
p:OnEvent('COMBAT_LOG_EVENT_UNFILTERED',clock,'SPELL_ENERGIZE',false,UnitGUID('player'),'p',0,0,UnitGUID('player'),'p',0,0,215942,'s',4,1,0,7)
local gain=p.active.events[#p.active.events];assert(gain.powerType==7 and gain.overEnergize==0 and gain.energySuffix[3]==7)
assert(p.active.casts[1].stateAfter==p.stateIndex)
p:Stop()
-- Newer cast return shape and state overflow fail safely.
stacks=0;p:Start()
local savedGuid=UnitGUID
p:OnEvent('UNIT_PET','player');assert(p.active)
function UnitGUID(unit)if unit=='pet' then return 'Pet-changed' end;return savedGuid(unit) end
p:OnEvent('UNIT_PET','player');assert(not p.active and ReboundTestDB.history[1].issues.contextChanged)
UnitGUID=savedGuid;p:Start('pet')
function UnitGUID(unit)if unit=='pet' then return 'Pet-test-owned' end;return savedGuid(unit) end
p:OnEvent('UNIT_PET','player');assert(p.active and p.active.issues.petTransition and p.active.summons['Pet-test-owned'])
assert(p:Analyze(p.active).status=='Recording / planned pet transitions')
p:Stop();UnitGUID=savedGuid;p:Start()
cleu('SPELL_SUMMON',196586,UnitGUID('player'),'Guardian-test')
assert(p.active.summons['Guardian-test'])
cleu('SPELL_CAST_SUCCESS',999,'Guardian-test',UnitGUID('target'))
assert(p.active.events[#p.active.events].source=='Guardian-test')
local summonCount=#p.active.events
cleu('SPELL_CAST_SUCCESS',999,'Guardian-unrelated',UnitGUID('target'))
assert(#p.active.events==summonCount)
p:OnEvent('COMBAT_LOG_EVENT_UNFILTERED',clock,'SWING_DAMAGE',false,'Guardian-test',nil,0,0,UnitGUID('target'),nil,0,0,120,-1,1,0,0,0,true)
local melee=p.active.events[#p.active.events];assert(melee.amount==120 and melee.critical and melee.spell==0)
local meleeCount=#p.active.events
p.active.summons['Creature-private-guardian']=true
assert(not p:Export(p.active):find('Creature%-private%-guardian'))
p:OnEvent('COMBAT_LOG_EVENT_UNFILTERED',clock,'SWING_DAMAGE',false,'Guardian-unrelated',nil,0,0,UnitGUID('target'),nil,0,0,999,-1,1,0,0,0,true)
assert(#p.active.events==meleeCount);p:Stop()
stacks=0;p:Start()
function UnitChannelInfo()return 'Channel Demonfire','','Channel Demonfire',123,clock*1000,(clock+3)*1000,false end
p:OnEvent('UNIT_SPELLCAST_CHANNEL_START','player','Channel Demonfire','',123,196447)
assert(p.cast.channel and p.cast.planned.seconds==3)
p:OnEvent('UNIT_SPELLCAST_SUCCEEDED','player','Channel Demonfire','',123,196447)
assert(p.cast and #p.active.casts==0)
clock=clock+3;p:OnEvent('UNIT_SPELLCAST_CHANNEL_STOP','player','Channel Demonfire','',123,196447)
assert(p.active.casts[1].outcome=='channel ended (completion unverified)')
assert(p:Analyze(p.active).channels==1 and p:Analyze(p.active).cancelled==0);p:Stop()
stacks=0;p:Start()
local shardRaw=10
function GetSpellCooldown(id)return 100,id==80240 and 25 or 0,1 end
function GetSpellCharges(id)if id==196586 then return 2,3,100,45 end end
p:OnEvent('SPELL_UPDATE_COOLDOWN');local coolCount=#p.active.events
assert(p.active.events[coolCount].spells[80240].duration==25)
assert(p.active.events[coolCount].spells[196586].maxCharges==3)
p:OnEvent('SPELL_UPDATE_COOLDOWN');assert(#p.active.events==coolCount)
local hp=1000
function UnitHealth()return hp end
function UnitHealthMax()return 1000 end
function UnitGetTotalAbsorbs()return 200 end
p:OnEvent('UNIT_HEALTH','player');local hpCount=#p.active.events
p:OnEvent('UNIT_ABSORB_AMOUNT_CHANGED','player');assert(#p.active.events==hpCount)
hp=800;p:OnEvent('UNIT_HEALTH','player');assert(p.active.events[#p.active.events].value==800)
function UnitPower(_,_,raw)return raw and shardRaw or 1 end
function UnitPowerMax()return 50 end
p:OnEvent('UNIT_POWER_FREQUENT','player');local eventCount=#p.active.events
p:OnEvent('UNIT_POWER_FREQUENT','player');assert(#p.active.events==eventCount)
shardRaw=11;p:OnEvent('UNIT_POWER_FREQUENT','player');assert(#p.active.events==eventCount+1)
p:OnEvent('UNIT_SPELLCAST_START','player','Immolate','',29722,348)
assert(p.cast.spell==348) -- line ID must not be mistaken for Incinerate
clock=clock+2;p:OnEvent('UNIT_SPELLCAST_SUCCEEDED','player','Immolate','',29722,348)
assert(p.active.casts[1].spell==348 and p.active.casts[1].outcome=='success')
p:OnEvent('UNIT_SPELLCAST_START','player','Cast-guid',348)
assert(p.cast.spell==348);p:Stop()
function UnitCastingInfo()return 'Incinerate','Incinerate',123,clock*1000,(clock+2)*1000,false,42,false,29722 end
p:Start();p:OnEvent('UNIT_SPELLCAST_START','player','',nil,123,29722)
assert(p.cast.planned.seconds==2)
for i=1,512 do p.active.states[i]={} end
haste=31;p:Observe('overflow')
assert(not p.active and ReboundTestDB.history[1].issues.stateLimit)
UnitCastingInfo=nil;UnitDebuff=nil;UnitStat=nil
local oldGuid=UnitGUID;local oldAttack=UnitCanAttack
function UnitGUID(unit)if unit=='target' or unit=='nameplate1' then return 'Creature-reset' end;return oldGuid(unit) end
function UnitCanAttack(_,unit)return unit=='target' or unit=='nameplate1' end
p:Start();p:ObserveTargets();local sampled=#p.active.events
p:ObserveTargets();assert(#p.active.events==sampled) -- duplicate target/nameplate and unchanged state
hp=1000;p:ObserveTargets();assert(#p.active.events==sampled+1)
assert(p.active.events[#p.active.events].kind=='targetSnapshot')
assert(not p:Export(p.active):find('Creature%-reset'))
p:Stop();UnitGUID=oldGuid;UnitCanAttack=oldAttack
-- Context changes, event shape errors, time/size limits, and reload are never success.
p:Start('multi');p:OnEvent('PLAYER_TARGET_CHANGED')
assert(p.active.issues.targetTransition and p:Analyze(p.active).status=='Recording / planned target transitions');p:Stop()
p:Start();p:OnEvent('PLAYER_TARGET_CHANGED');assert(p:Analyze(p:Stop()).status=='Incomplete / conditions changed')
p:Start();p:OnEvent('PLAYER_EQUIPMENT_CHANGED');assert(not p.active)
p:Start();p:OnEvent('COMBAT_LOG_EVENT_UNFILTERED','invalid');assert(p:Analyze(p:Stop()).status=='Incomplete / conditions changed')
p:Start();p.limit=2;p:Record('one');p:Record('two');assert(not p.active and ReboundTestDB.history[1].overflow);p.limit=4000
p:Start();clock=clock+301;testFrame.OnUpdate();assert(not p.active and ReboundTestDB.history[1].status=='time limit')
ReboundTestDB.active={events={},casts={},player=UnitGUID('player'),issues={},status='recording'}
testFrame.OnEvent(testFrame,'PLAYER_LOGIN');assert(ReboundTestDB.active==nil and ReboundTestDB.history[1].status=='interrupted reload' and #ReboundTestDB.history==5)
Details.GetCurrentCombat=function()error('unsupported')end
assert(p:DetailsSnapshot().status=='unsupported Details API')
Details=nil;assert(p:DetailsSnapshot().status=='not installed / not loaded')
-- Diagnostic talent changes preserve original selections and verify restoration.
local savedTalent=GetTalentInfo;local savedLearn=LearnTalent
local choices={1,1,1,1,1,1,1}
function GetTalentInfo(r,c)return r*10+c,'Talent',nil,choices[r]==c,nil,r*100+c end
function LearnTalent(id)local r=math.floor(id/10);choices[r]=id%10 end
p:SelectTestTalent(2,2);assert(choices[2]==2 and ReboundTestDB.talentBackup.ids[2]==21)
p:SelectTestTalent(7,3);assert(choices[7]==3 and ReboundTestDB.talentBackup.ids[2]==21)
combat=true;assert(not pcall(p.RestoreTestTalents,p));combat=false
p:RestoreTestTalents();assert(not ReboundTestDB.talentBackup and choices[2]==1 and choices[7]==1)
function LearnTalent()end -- silent server refusal must retain backup
p:SelectTestTalent(2,2);choices[2]=2;p:RestoreTestTalents();assert(ReboundTestDB.talentBackup)
ReboundTestDB.talentBackup=nil;GetTalentInfo=savedTalent;LearnTalent=savedLearn
''')
payload=lua.globals().exported
report=json.loads(payload)
assert report['format']=='REBOUND_TEST'
assert 'Player-private' not in payload and 'Creature-private' not in payload
assert report['session']['player']=='player'
print('PASS: Backdraft replay, casts/cancellation/haste, ownership, limits, reload recovery, Details read-only adapter and anonymized JSON (mock).')

ui=runpy.run_path(str(ROOT/'tools/test_planner_ui.py'))['lua']
for name in ['MechanicTests.lua','MechanicTestUI.lua']:
 ui.execute((ROOT/'addon/ReboundBridge'/name).read_text(encoding='utf-8'))
ui.execute('''
ReboundPlanner:Show();buttons.Practice.OnClick()
assert(ReboundMechanicTestPanel:IsShown() and not ReboundCompactPlanner:IsShown())
assert(buttons['Start test'] and buttons['Copy report'])
buttons.Back.OnClick();assert(not ReboundMechanicTestPanel:IsShown() and ReboundCompactPlanner:IsShown())
''')
print('PASS: one Practice entry opens shared-theme test UI and returns to planner (mock).')
lua.execute('''
local p=ReboundMechanicTests
local viewed=128941
C_ArtifactUI={
 GetEquippedArtifactInfo=function()return 128941,nil,nil,nil,100,35,nil,nil,nil,nil,nil,nil,1 end,
 GetArtifactInfo=function()return viewed end,
 GetPowers=function()return {804,806} end,
 GetPowerInfo=function(id)return {spellID=id==804 and 196211 or 196222,currentRank=id==804 and 5 or 4,maxRank=5,bonusRanks=id==804 and 2 or 1} end,
 GetRelicInfo=function(i)return 'Relic',nil,nil,'item:'..i end,
 GetRelicSlotType=function()return 'Fel' end,
 PurchaseRank=function()error('Must not buy traits')end}
local a=p:ReadArtifactSnapshot()
assert(a.available and a.pointsSpent==35 and a.powers[1].rank==5 and a.powers[1].bonusRanks==2)
assert(a.relics[3].link=='item:3')
viewed=999;assert(not p:ReadArtifactSnapshot().available)
C_ArtifactUI=nil;assert(not p:ReadArtifactSnapshot().available)
''')
print('PASS: read-only artifact ranks/relics, wrong-view rejection and missing API (synthetic).')
