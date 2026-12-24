"""Legion event and ElvUI frame fixtures. No client input or SavedVariables access."""
from pathlib import Path
import sys
ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT/'build/test_deps'))
from lupa.lua51 import LuaRuntime

L=LuaRuntime()
L.execute("""
local function nop()end
local handlers={}
mockFrames=handlers
local function box()
 local f={visible=true,alpha=1,RegisterEvent=nop,UnregisterEvent=nop,SetFrameStrata=nop,
  EnableMouse=nop,SetVertexColor=nop,SetColorTexture=nop,SetTexCoord=nop,
  SetMovable=nop,RegisterForDrag=nop,StartMoving=nop,StopMovingOrSizing=nop,SetBackdropBorderColor=nop,EnableMouseWheel=nop,
  ClearAllPoints=nop,SetSize=nop,SetTextColor=nop,SetDesaturated=nop,SetHeight=nop,SetWidth=nop,SetWordWrap=nop,SetFontObject=nop,
  SetClampedToScreen=nop,SetJustifyH=nop,SetJustifyV=nop,SetBackdrop=nop}
 function f:SetScript(k,func)self[k]=func end
 function f:SetScale(n) self.scale=n end
 function f:SetSize(w,h) self.width=w;self.height=h end
 function f:SetAllPoints(target)self.anchor=target end
 function f:GetFont()return 'Expressway',self.fontSize or 14,'OUTLINE' end
 function f:SetFont(_,size)self.fontSize=size end
 function f:CreateTexture()return box()end
 function f:CreateFontString()return box()end
 function f:SetPoint(p,o,pt,x,y)self.point=p;self.relative=pt;self.x=x;self.y=y end
 function f:Hide()self.hides=(self.hides or 0)+1;self.visible=false end
 function f:Show()self.visible=true end
 function f:IsVisible()return self.visible end
 f.IsShown=f.IsVisible
 function f:GetEffectiveScale()return 1 end
 function f:GetAlpha()return self.alpha end
 function f:SetAlpha(a)self.alphaWrites=(self.alphaWrites or 0)+1;self.alpha=a end
 function f:SetText(v)self.value=v end
 function f:SetTexture(v)self.spell=v end
 return f
end
function CreateFrame()
 local f=box();handlers[#handlers+1]=f;return f
end
function fire(event,...)handlers[1]:OnEvent(event,...)end
function tick()handlers[1]:OnUpdate(.3)end
function find(id)
 for _,f in ipairs(handlers) do if f.visible and f.icon and f.icon.visible and f.icon.spell==id then return f end end
end
UIParent=box()
function UIParent:GetWidth()return 1280 end
function UIParent:GetHeight()return 720 end
local function unit(token,y)
 local f=box();f.unit=token;f.y=y
 function f:GetLeft()return 248 end
 function f:GetRight()return 418 end
 function f:GetTop()return self.y+23 end
 function f:GetCenter()return 101,self.y end
 f.Health=box();f.Health.bg=box();f.Health.bar=box();f.Power=box()
 f.Name=box();f.Health.value=box()
 f.Portrait2D=box();f.Portrait=f.Portrait2D
 function f.Health:GetStatusBarColor()if token=='player' then return 1,1,.8 end return .65,.05,.08 end
 function f.Power:GetStatusBarColor()return .1,.2,1 end
 function f.Health:GetStatusBarTexture()return self.bar end
 return f
end
a=unit('player',400);b=unit('party1',450);c=unit('party2',500)
ElvUF_Player=unit('player',280);ElvUF_Target=unit('target',280)
ElvUF_Pet=unit('pet',242);ElvUF_Pet.Power.value=box()
ElvUF_Party=box();local header=box();ElvUF_Party.groups={header}
function header:GetChildren()return a,b,c end
ReboundUI={NewButton=function()return box()end,Panel=nop,Close=nop}
spec=253;role='DAMAGER';count=3;kind='party';raid=false;now=100;profileName='Rebound'
function UnitGUID(unit)return ({player='ME',party1='B',party2='C',partypet2='PET',raid1='ME',raid2='B',raid3='C'})[unit]end
function UnitName(unit)return UnitGUID(unit)end
function UnitLevel(unit)return npcLevel or 110 end
function UnitIsUnit(u,v)return UnitGUID(u)==UnitGUID(v)end
CLASS_ICON_TCOORDS={HUNTER={0,.25,0,.25},SHAMAN={.25,.5,0,.25}}
function UnitIsPlayer(u)return u=='player' or (u=='target' and playerTarget)end
function UnitClass(unit)return '',unit=='target' and 'SHAMAN' or ({ME='HUNTER',B='SHAMAN',C='WARLOCK'})[UnitGUID(unit)] end
function UnitGroupRolesAssigned(unit)return 'DAMAGER'end
function GetSpecialization()return 1 end
function GetSpecializationInfo()return spec,nil,nil,nil,role end
function GetInspectSpecialization(unit)return UnitGUID(unit)=='B' and 264 or 267 end
function GetInstanceInfo()return 'Test dungeon',kind,8,nil,nil,nil,nil,100 end
function GetNumGroupMembers()return count end
function IsInRaid()return raid end
function UnitIsConnected()return true end
function UnitIsDeadOrGhost()return false end
function time()return now end
function GetTime()return now end
function GetSpellTexture(id)return id end
function GetSpellInfo(id)return 'spell'..id end
function GetSpellCharges(id)if id==20484 and not unknown then return 1,3,90,120 end end
function UnitDebuff(unit,i)if i==1 and not unknown then return 'Sated',nil,nil,nil,nil,nil,200,nil,nil,nil,57724 end end
function IsPlayerSpell(id)return id==147362 or id==186265 end
function IsSpellKnown()return false end
function GetSpellCooldown(id)return 99,localCD or 1.5 end
function InCombatLockdown()return combat end
units={}
for _,k in ipairs({'party','raid','raid40'})do
 units[k]={rangeCheck=k~='party',threatStyle='NONE',height=42,name={},health={},buffIndicator={},debuffs={priority='custom'},rdebuffs={},colorOverride='USE_DEFAULT'}
end
units.raid40.width=82;units.raid40.groupsPerRowCol=1;units.raid40.growthDirection='UP_RIGHT'
units.raid40.verticalSpacing=4;units.raid40.horizontalSpacing=4;units.raid40.groupSpacing=4
db={unitframe={units=units},movers={ElvUF_PartyMover='BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,16,380'}}
db.movers.ElvUF_RaidMover='custom'
db.movers.ElvUF_Raid40Mover='BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,16,380'
function original()
 return {width=180,height=44,castbar={width=180},name={text_format='[namecolor][name:short]'},
  portrait={enable=false,width=45,overlay=false,style='3D'},classbar={enable=false,height=10,spacing=5},
  health={text_format='[health:percent]'},power={height=7}}
end
units.player=original();units.target=original()
units.pet={height=26,width=140}
units.focus={width=165,name={text_format='Personal'},colorOverride='FORCE_OFF'}
updates=0
ElvUI={{initialized=true,data={profile=db,GetCurrentProfile=function()return profileName end},
 UpdateAll=function()assert(not combat);updates=updates+1 end}}
""")
toc=(ROOT/'addon/ReboundBridge/ReboundBridge.toc').read_text(encoding='utf-8').splitlines()
assert 'Layout.lua' not in toc
assert toc.index('GroupTools.lua') < toc.index('DungeonStops.lua') < toc.index('TimerTools.lua')
L.execute((ROOT/'addon/ReboundBridge/GroupTools.lua').read_text(encoding='utf-8'))
assert L.eval('type(ReboundLayout.Toggle)')=='function'
L.execute("""
local g=ReboundGroupTools
fire('PLAYER_ENTERING_WORLD');tick()
assert(g.mode=='Dungeon' and updates==1)
for _,name in ipairs({'party','raid','raid40'})do
 local v=units[name];assert(v.colorOverride=='FORCE_ON' and not v.rangeCheck and v.threatStyle=='HEALTHBORDER' and not v.healPrediction)
end
assert(units.player.width==170 and units.target.castbar.width==170 and units.target.height==34)
assert(units.player.portrait.enable and units.player.orientation=='LEFT' and units.player.portrait.style=='2D')
assert(units.target.orientation=='RIGHT' and units.target.portrait.width==32 and units.target.power.height==6)
assert(ElvUF_Player.reboundClassIcon.visible and not ElvUF_Target.reboundClassIcon.visible)
assert(ElvUF_Player.reboundClassIcon.anchor.anchor==ElvUF_Player.Portrait2D)
assert(ElvUF_Player.Health.reboundTint.alpha>ElvUF_Target.Health.reboundTint.alpha)
assert(ElvUF_Player.Power.reboundTint.alpha==.18 and not a.Health.reboundTint)
assert(ElvUF_Player.Name.fontSize==12 and ElvUF_Target.Name.fontSize==12)
assert(ElvUF_Player.Health.value.fontSize==11 and ElvUF_Target.Health.value.fontSize==11)
assert(units.party.health.text_format=='[health:current] - [health:percent-nostatus]')
assert(units.raid.health.text_format=='[health:deficit]' and units.raid40.health.text_format=='[health:deficit]')
assert(ElvUF_Pet.Name.fontSize==10 and ElvUF_Pet.Health.value.fontSize==10 and ElvUF_Pet.Power.value.fontSize==10)
playerTarget=true;fire('PLAYER_TARGET_CHANGED');assert(ElvUF_Target.reboundClassIcon.visible and not ElvUF_Target.reboundLevel.visible)
playerTarget=false;fire('PLAYER_TARGET_CHANGED');assert(not ElvUF_Target.reboundClassIcon.visible and ElvUF_Target.reboundLevel.value=='110')
npcLevel=-1;fire('PLAYER_TARGET_CHANGED');assert(ElvUF_Target.reboundLevel.value=='??')
assert(units.player.classbar.height==6 and not units.player.classbar.enable)
assert(units.player.name.text_format=='' and units.player.health.position=='RIGHT')
assert(units.raid40.groupsPerRowCol==2 and units.raid40.height==26 and units.raid40.verticalSpacing==2)
assert(db.movers.ElvUF_PartyMover=='BOTTOMLEFT,ElvUIParent,BOTTOM,-392,380')
assert(db.movers.ElvUF_RaidMover=='BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,132,380' and db.movers.ElvUF_Raid40Mover=='BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,132,380')
assert(not g:Style(db,role,true))
local old={unitframe={units={player=original()}}}
local p=old.unitframe.units.player
p.width=204;p.height=40;p.power.height=5;p.name.text_format='[name:medium]';p.health.text_format='[health:current-percent]'
old.reboundGroupDefaults={['unitframe.units.player.height']={original=44,applied=40}}
p.portrait.enable=true;old.reboundGroupDefaults['unitframe.units.player.portrait.enable']={original=false,applied=true}
assert(g:Style(old,role,true) and p.height==34 and p.portrait.enable and p.portrait.style=='2D' and p.power.height==6)
p.portrait.width=60;g:Style(old,role,true);assert(p.portrait.width==60)
g:Style(old,role,false);assert(p.height==44 and not p.portrait.enable and p.portrait.width==60)
assert(units.focus.name.text_format=='Personal' and units.focus.colorOverride=='FORCE_OFF')
assert(units.party.debuffs.enable and units.raid40.rdebuffs.enable and units.raid.rdebuffs.enable)
assert(a.Health.bar.alpha==1 and a.Health.bg.alpha==1)
assert(units.party.threatStyle=='HEALTHBORDER' and not a.Health.bar.alphaWrites and not a.Health.bg.alphaWrites)
local kick=find(57994)
local hides=kick.icon.hides
local before=updates
a.Health.bar.alpha=.65;a.Health.bg.alpha=.9
for i=1,8 do
 fire('GROUP_ROSTER_UPDATE');tick()
 assert(find(57994)==kick and kick.icon.hides==hides)
 assert(not units.party.rangeCheck and units.party.threatStyle=='HEALTHBORDER')
 assert(a.Health.bar.alpha==.65 and a.Health.bg.alpha==.9 and updates==before)
end
a.Health.bar.alpha=1;a.Health.bg.alpha=1
assert(find(147362).text.value=='OK' and find(57994).text.value=='?')
-- PvE uses the same class inset and party cooldowns, without touching unmarked profiles.
profileName='Rebound Compact';db.reboundCompact=1;db.reboundPve=true
units.player.portrait.width=38
tick()
assert(ElvUF_Player.reboundClassIcon.visible and find(57994))
assert(ElvUF_Target.reboundClassIcon.visible and ElvUF_Target.reboundClassIcon.spell:find('Skull'))
playerTarget=true;fire('PLAYER_TARGET_CHANGED')
assert(ElvUF_Target.reboundClassIcon.spell:find('CharacterCreate'))
playerTarget=false;db.reboundPve=nil;tick()
assert(not ElvUF_Player.reboundClassIcon.visible and not find(57994))
-- Standalone Rebound buttons expose a token, without ElvUI's Health child.
do
 local party={visible=true,IsVisible=b.IsVisible}
 local button={token='party1',IsVisible=b.IsVisible,visible=true,GetEffectiveScale=b.GetEffectiveScale,
  GetCenter=b.GetCenter,GetTop=b.GetTop,GetLeft=b.GetLeft,GetRight=b.GetRight,y=390}
 party.units={button}
 ReboundHUD={frames={party=party}}
 tick();assert(find(57994).y==390)
 button.y=365;tick();assert(find(57994).y==365)
 ReboundHUD=nil;tick();assert(not find(57994))
end
db.reboundCompact=nil;units.player.portrait.width=32;profileName='Rebound';tick()
assert(find(57994).y==450 and find(57994).x==b:GetLeft()-26)
b.y=510;tick();assert(find(57994).y==510)
assert(g:Shared(now):find('1/3 1:50') and g:Shared(now):find('1:40'))
unknown=true;assert(not g:Shared(now):find('1/3'))
combat=true;role='HEALER';fire('PLAYER_SPECIALIZATION_CHANGED');tick()
assert(updates==1 and not pcall(g.Toggle,g))
combat=false;fire('PLAYER_REGEN_ENABLED');tick()
assert(units.party.debuffs.priority:find('Blacklist,Dispellable') and units.raid.buffIndicator.enable)
assert(units.party.healPrediction and updates==2)
local function log(event,source,id)
 fire('COMBAT_LOG_EVENT_UNFILTERED',now,event,false,source,nil,0,0,'target',nil,0,0,id)
end
do
 local icon=find(57994)
 local hide,clear,texture=icon.icon.Hide,icon.ClearAllPoints,icon.icon.SetTexture
 local function fail()error('unchanged badge was rebuilt')end
 icon.icon.Hide=fail;icon.ClearAllPoints=fail;icon.icon.SetTexture=fail
 a.Health.bar.alpha=.63
 for i=1,8 do fire('GROUP_ROSTER_UPDATE');tick() end
 assert(updates==2 and a.Health.bar.alpha==.63)
 a.Health.bar.alpha=1
 icon.icon.Hide=hide;icon.ClearAllPoints=clear;icon.icon.SetTexture=texture
 local oldClass,oldInspect,oldKnown,oldCD=UnitClass,GetInspectSpecialization,IsPlayerSpell,GetSpellCooldown
 function UnitClass(u)
  if u=='party1' then return '','DEATHKNIGHT',6 end
  if u=='party2' or u=='player' then return '','WARLOCK',9 end
  return oldClass(u)
 end
 function GetInspectSpecialization(u)if u=='party1' then return 251 end return 267 end
 function GetNumSpecializationsForClassID()return 3 end
 function GetSpecializationInfoForClassID(_,i)return 264+i end
 local pact=true
 function GetTalentInfo(r,c,index,inspect,u)
  if inspect then assert(u=='party2' and index==3) end
  return 1,nil,nil,r==5 and c==3 and pact,nil,108416
 end
 function IsPlayerSpell(id)return id==104773 end
 function GetSpellCooldown(id)if id==108416 then return 90,55 end return 0,0 end
 spec=267;fire('PLAYER_SPECIALIZATION_CHANGED','player');tick()
 assert(find(108416).text.value=='45' and find(104773) and find(48707).text.value=='?')
 pact=false;fire('PLAYER_TALENT_UPDATE');tick();assert(not find(108416))
 pact=true;fire('INSPECT_READY','C');tick();assert(find(108416).text.value=='?')
 log('SPELL_CAST_SUCCESS','C',108416)
 log('SPELL_CAST_SUCCESS','B',48707)
 log('SPELL_CAST_SUCCESS','B',48792)
 log('SPELL_CAST_SUCCESS','B',47528)
 now=108;log('SPELL_INTERRUPT','B',47528);tick()
 assert(find(48707).text.value=='~52' and find(47528).text.value=='~7')
 assert(find(48792) and find(108416).text.value=='~52')
 pact=false;fire('INSPECT_READY','C');tick();assert(not find(108416))
 UnitClass,GetInspectSpecialization,IsPlayerSpell,GetSpellCooldown=oldClass,oldInspect,oldKnown,oldCD
 GetTalentInfo=nil;spec=253;now=100;fire('PLAYER_SPECIALIZATION_CHANGED','player');tick()
 assert(not find(48707))
end
fire('CHALLENGE_MODE_START')
log('SPELL_CAST_SUCCESS','B',57994)
assert(ReboundGroupRun.players.B.kicks==0)
log('SPELL_INTERRUPT','B',57994);log('SPELL_INTERRUPT','PET',19647)
log('SPELL_INTERRUPT','enemy',6552)
log('SPELL_DISPEL','B',77130);log('SPELL_CAST_SUCCESS','ME',186265)
log('SPELL_CAST_SUCCESS','B',98008)
localCD=24;tick()
assert(find(57994).text.value=='~12' and find(147362).text.value=='23')
assert(find(19647).y==500 and find(77130).text.value=='~8')
now=113;fire('GROUP_ROSTER_UPDATE');tick()
assert(find(57994).text.value=='~OK' and find(19647).text.value=='~11')
log('SPELL_CAST_SUCCESS','B',108280)
tick();assert(find(108280) and find(98008))
log('SPELL_CAST_SUCCESS','B',20549);log('SPELL_CAST_SUCCESS','B',192058)
tick();assert(not find(192058) and not find(20549))
now=160;tick();assert(not find(192058) and not find(20549))
fire('CHALLENGE_MODE_COMPLETED')
assert(not ReboundGroupRun and ReboundLastGroupRun.players.B.kicks==1 and ReboundLastGroupRun.players.C.kicks==1)
assert(ReboundLastGroupRun.players.B.dispels==1 and ReboundLastGroupRun.players.ME.defensive==1)
assert(ReboundLastGroupRun.players.B.raid==2 and ReboundLastGroupRun.players.B.cc==2 and not ReboundLastGroupRun.players.enemy)
fire('GROUP_ROSTER_UPDATE');assert(not ReboundGroupRun)
role='TANK';raid=true;kind='raid';count=6;a.unit='raid1';b.unit='raid2';c.unit='raid3'
ElvUF_Raid=ElvUF_Party;ElvUF_Party=nil
fire('PLAYER_ENTERING_WORLD');tick()
assert(g.mode=='Raid' and not find(98008) and not find(57994) and units.raid.healPrediction)
ReboundLayoutDB={[spec]={raidList={hidden=false}}}
tick();assert(find(98008) and find(98008).x==16)
ReboundLayoutDB[spec].raidList=nil;tick();assert(not find(98008))
assert(not units.raid.buffIndicator.enable)
units.party.debuffs.priority='manual change'
g:Show();assert(g.previous.value:find('Kicks 1'))
g:Toggle();assert(units.party.colorOverride=='USE_DEFAULT' and units.party.debuffs.priority=='manual change')
assert(units.player.width==180 and units.target.castbar.width==180 and ElvUF_Player.Health.bar.alpha==1)
assert(units.raid40.groupsPerRowCol==1 and db.movers.ElvUF_PartyMover=='BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,16,380')
assert(not ElvUF_Player.reboundClassIcon.visible)
assert(not ElvUF_Player.reboundInset.visible and not ElvUF_Target.reboundLevel.visible)
assert(not ElvUF_Player.Health.reboundTint.visible and not ElvUF_Target.Power.reboundTint.visible)
assert(ElvUF_Player.Name.fontSize==14 and not units.player.portrait.enable)
assert(ElvUF_Pet.Name.fontSize==14 and ElvUF_Pet.Power.value.fontSize==14)
assert(a.Health.bar.alpha==1 and not find(98008))
profileName='Personal';g:Toggle();tick()
assert(units.party.colorOverride=='USE_DEFAULT' and not find(98008))
kind='none';count=0;raid=false;fire('PLAYER_ENTERING_WORLD');tick()
assert(g.mode=='Solo' and not ReboundGroupRun)
profileName='Rebound';tick();g:Show()
assert(g.sample:IsVisible() and g.now.value=='' and not find(57994))
assert(units.player.colorOverride=='FORCE_ON' and units.target.health.text_format=='[health:current] - [health:percent-nostatus]')
assert(ElvUF_Player.Health.bar.alpha==.87 and ElvUF_Target.Health.bg.alpha==.72)
profileName='Personal';tick();assert(not ElvUF_Player.reboundClassIcon.visible)
profileName='Rebound';tick();assert(ElvUF_Player.reboundClassIcon.visible)
assert(not ReboundGroupRun and ReboundLastGroupRun.players.B.kicks==1)
g:Toggle();g:UpdatePanel()
assert(not g.sample:IsVisible() and ElvUF_Player.Health.bar.alpha==1)
""")
print('PASS: group frames, profile isolation, combat deferral, party alignment, raid, pet attribution, timers, challenge report and restore (Lua 5.1 mocks).')
L.execute((ROOT/'addon/ReboundBridge/ServerData.lua').read_text(encoding='utf-8'))
stops=(ROOT/'addon/ReboundBridge/DungeonStops.lua').read_text(encoding='utf-8')
assert all(api not in stops for api in ('SendChatMessage','SendAddonMessage','CastSpell','TargetUnit'))
L.execute(stops)
L.execute((ROOT/'addon/ReboundBridge/PlannerData.lua').read_text(encoding='utf-8'))
L.execute("""
local g=ReboundGroupTools
local s=g.Stops
function GetRealmName()return 'Test' end
function UnitAffectingCombat()return true end
local old=UnitGUID
local mob='Creature-0-1-2-3-97087-123'
local mob2='Creature-0-1-2-3-97088-124'
local enemy=mob
function UnitGUID(u)
 if u=='target' then return enemy end
 if u=='nameplate1' and multi then return mob2 end
 if u=='nameplate2' then return enemy end
 if u=='targettarget' and incoming then return 'ME' end
 return old(u)
end
function UnitClass(u)return '',u=='party1' and 'MONK' or 'HUNTER' end
function GetInspectSpecialization()return 269 end
function UnitCanAttack()return true end
function GetRaidTargetIndex()return 8 end
function UnitClassification()return 'elite' end
function IsUsableSpell()return true end
function IsSpellInRange()return range end
function IsPlayerSpell(id)return id==147362 or id==stun end
function GetSpellCooldown(id)if id==147362 and cd then return now,15,1 end return 0,0,1 end
local locked=false
local spell=192563
function UnitCastingInfo(u)
 if u=='target' and spell then return GetSpellInfo(spell),nil,nil,spell,0,(now+2)*1000,nil,1,locked,spell end
end
function UnitChannelInfo(u)
 if u=='nameplate1' then return 'spell199726',nil,nil,199726,0,(now+1)*1000,nil,true end
end
kind='party';count=3;raid=false;combat=false;now=500;spec=253
ReboundSettings.groupTools=true
fire('CHALLENGE_MODE_START');tick()
local seen,alert=nil,s.Alert
function s:Alert(c,at) seen=c;return alert(self,c,at) end
local plates={nameplate1={},nameplate2={}}
C_NamePlate={GetNamePlateForUnit=function(unit)return plates[unit] end}
local function expect(action)
 seen=nil;tick()
 assert(not s.frame and (seen and seen.action)==action,tostring(seen and seen.action)..' expected '..tostring(action))
end
expect('INTERRUPT')
local badge=s.plates[plates.nameplate2]
assert(badge.visible and seen.ability==147362 and badge.icon.spell==147362 and seen.id==192563)
locked=true;expect(nil)
stun=119381;expect(nil)
range=0;expect(nil);range=1
locked=false;cd=true;expect(nil)
multi=true;expect(nil);assert(s.plates[plates.nameplate1].visible and not s.second)
enemy=nil;tick();assert(not badge.visible)
enemy=mob;tick()
local lines={}
local originalPrint=print
print=function(line)table.insert(lines,line)end
local function log(event,src,dest,id,extra)
 fire('COMBAT_LOG_EVENT_UNFILTERED',now,event,false,src,'caster',0,0,dest,'mob',0,0,id,'skill',1,extra)
end
log('SPELL_CAST_SUCCESS','B',mob,119381)
assert(#lines==0)
log('SPELL_AURA_APPLIED','B',mob,119381)
log('SPELL_AURA_APPLIED','B',mob2,119381)
assert(#lines==1 and lines[1]:find('B stunned'))
expect('STUN')
assert(seen.id==199726 and seen.ability==119381 and s.plates[plates.nameplate1].width==26)
multi=false;log('SPELL_MISSED','ME',mob,119381,'IMMUNE')
locked=true;expect(nil)
locked=false;cd=false;expect('INTERRUPT')
log('SPELL_INTERRUPT','PET',mob,19647,192563)
expect(nil);assert(not badge.visible)
assert(#lines==2 and lines[2]:find('C interrupted'))
print=originalPrint
now=now+1
enemy='Creature-0-1-2-3-94960-1';expect(nil)
enemy=mob;spell=1;expect(nil);assert(badge.visible)
locked=true;expect(nil);assert(not badge.visible)
spell=192563
local another='Creature-0-1-2-3-97087-555'
log('SPELL_MISSED','ME',another,119381,'IMMUNE')
enemy='Creature-0-1-2-3-97087-666';stun=119381;expect(nil)
log('SPELL_AURA_APPLIED','ME',enemy,119381);expect('STUN')
range=0;expect(nil);range=1
stun=115078;expect(nil)
log('SPELL_AURA_APPLIED','ME',enemy,115078);expect('CC')
spell=214003;stun=186265;expect(nil)
incoming=true;expect('DEFENSIVE');assert(seen.ability==186265)
incoming=false;spell=183088;expect('MOVE')
fire('CHALLENGE_MODE_COMPLETED');expect(nil);assert(not s.run and not s.frame and not badge.visible)
function GetInstanceInfo()return 'Normal',kind,1,nil,nil,nil,nil,99 end
count=0;fire('PLAYER_ENTERING_WORLD');expect('MOVE');assert(s.run)
enemy=nil;multi=true;expect(nil);assert(s.plates[plates.nameplate1].visible)
multi=false;function GetSpellInfo(id)return 'spell'..id,nil,id,3000 end
log('SPELL_CAST_START',mob,nil,999);expect(nil)
log('SPELL_CAST_SUCCESS',mob,nil,999);expect(nil)
enemy=mob;spell=nil
for i=1,4 do
 now=now+10;s:Track(mob,97087,999,now*1000,'spell999',999,now)
end
assert(s.history[mob][999].due==now+10)
now=now+8;expect(nil)
spell=183088
fire('CHALLENGE_MODE_START');expect('MOVE')
local n=0
local kicks={[6552]=true,[96231]=true,[147362]=true,[187707]=true,[1766]=true,[15487]=true,
 [47528]=true,[57994]=true,[2139]=true,[116705]=true,[106839]=true,[78675]=true,[183752]=true,[19647]=true}
function GetSpellInfo(id)return 'spell'..id,nil,id,0 end
for sid,data in pairs(ReboundPlannerData) do
 spec=sid;n=n+1
 function IsPlayerSpell(id)return kicks[id] and data.actions[id]~=nil end
 fire('PLAYER_SPECIALIZATION_CHANGED')
 spell=183088;expect('MOVE')
 locked=false;spell=192563
 local has=false
 for id in pairs(kicks) do if IsPlayerSpell(id) then has=true end end
 expect(has and 'INTERRUPT' or nil)
 if has then assert(IsPlayerSpell(seen.ability)) end
end
assert(n==36)
g:Toggle();expect(nil);assert(not s.run and not s.frame)
""")
print('PASS: private M+ cast advice, cooldowns, channel priority, immunity, confirmed effects, exclusions and shutdown (Lua 5.1 mocks).')

# Exercise the actual slash command branches, timed preview, and cooldown renderer.
L.execute("""
ReboundBossMods={}
function ReboundBossMods:Data()return {sound=false} end
SlashCmdList={}
hudIndex=#mockFrames+1
""")
L.execute((ROOT/'addon/ReboundBridge/TimerTools.lua').read_text(encoding='utf-8'))
bridge=(ROOT/'addon/ReboundBridge/ReboundBridge.lua').read_text(encoding='utf-8')
L.execute(bridge[bridge.index('SlashCmdList.REBOUNDBRIDGE=function(message)'):bridge.index("  if command=='test artifact'")]+'end')
L.execute("""
local cmd=SlashCmdList.REBOUNDBRIDGE
local g,t=ReboundGroupTools,ReboundTimerTools
local hud=mockFrames[hudIndex]
local report=ReboundLastGroupRun
local function shown()
 local n=0
 for _,b in ipairs(g.previewFrames) do if b.visible then n=n+1 end end
 return n
end
kind='none';count=0;combat=false;ReboundSettings.groupTools=true
fire('PLAYER_ENTERING_WORLD');tick()
cmd(' TEST PT ')
assert(shown()==5 and not t.sample and g.preview.frames[2].debuff.visible)
assert(find(6552).x==g.preview.frames[1].x-26 and find(871).x==find(6552).x-24)
assert(g.preview.frames[2].debuff.relative=='RIGHT')
assert(find(97462).x==16 and find(102342).x==16 and not find(46968))
assert(find(6552) and find(2139).text.value=='~7')
now=now+2;tick();assert(find(2139).text.value=='~5')
cmd('test raid')
assert(shown()==20 and not find(97462) and not find(6552))
assert(g.preview.frames[6].x>g.preview.frames[1].x)
cmd('test raid40')
local frames=g.preview.frames
assert(shown()==40 and frames[40].x>frames[20].x)
assert(frames[1].x==frames[6].x and frames[11].x>frames[6].x)
assert(not find(97462) and frames[40].x+82<1280/2-132 and frames[40].y+13+24<720)
cmd('test raid40');assert(shown()==0 and not t.demo)
cmd('test party');assert(shown()==5)
cmd('test');assert(shown()==0 and not t.demo)
cmd('test raid');now=now+21;hud:OnUpdate(.1)
assert(shown()==0 and not g.preview and not find(97462))
cmd('test pt');combat=true;hud:OnUpdate(.1)
assert(shown()==0 and not t.demo and not t.sample)
assert(not ReboundGroupRun and ReboundLastGroupRun==report)
""")
print('PASS: party and raid slash previews, switches, sample CDs, timeout, combat and report isolation (Lua 5.1 mocks).')
L.execute("""
local cmd=SlashCmdList.REBOUNDBRIDGE
local g,l=ReboundGroupTools,ReboundLayout
local hud=mockFrames[hudIndex]
ReboundUI={NewButton=CreateFrame,Panel=function()end}
cmd('move');assert(not l.open)
combat=false;spec=253;role='DAMAGER';profileName='Rebound'
cmd('move');assert(l.open and l.panel.visible)
local h=l.handles.timers
function h:GetCenter()return 800,400 end
function h:GetTop()return 450 end
h:OnDragStart();h:OnDragStop()
assert(hud.x==800 and hud.y==450 and ReboundLayoutDB[253].timers.x==800/1280)
h:OnMouseWheel(1);assert(hud.scale==1.05 and l.rows.timers.value.value=='105%')
for i=1,20 do l.rows.timers.more:OnClick() end
assert(hud.scale==1.5 and hud.x*hud.scale==800)
for i=1,25 do l.rows.timers.less:OnClick() end
assert(hud.scale==.65 and l.rows.timers.value.value=='65%')
g:PreviewGroup(5)
l.rows.partyDebuff.toggle:OnClick();tick()
assert(not units.party.debuffs.enable and not g.preview.frames[2].debuff.visible)
l.rows.partyCD.more:OnClick();assert(find(6552).x==g.preview.frames[1].x-27)
l.rows.partyCD.toggle:OnClick();assert(not find(6552) and find(97462))
l.rows.groupCD.toggle:OnClick();assert(not find(97462))
l.rows.groupCD.toggle:OnClick();assert(find(97462))
l.rows.groupCD.more:OnClick();assert(l.rows.groupCD.value.value=='105%')
l.rows.groupCD.reset:OnClick()
g:PreviewGroup(40);l:Refresh()
assert(l.rows.raidDebuff.value.value=='16 px')
l.rows.raidDebuff.more:OnClick();tick()
assert(units.raid40.rdebuffs.size==17 and units.raid.rdebuffs.size==17)
l.rows.raidDebuff.toggle:OnClick();tick()
assert(not units.raid40.rdebuffs.enable and not g.preview.frames[2].debuff.visible)
assert(not find(97462))
l.rows.raidList.toggle:OnClick();assert(find(97462).x==16)
l.rows.raidList.toggle:OnClick();assert(not find(97462))
assert(not l.rows.advice and not l.handles.advice);l.rows.timers.toggle:OnClick()
cmd('test');hud:OnUpdate(.1)
assert(not l.open and not ReboundTimerTools.sample and not h.visible)
cmd('move');l.rows.timers.toggle:OnClick();h=l.handles.timers;h:OnDragStart()
combat=true;hud:OnEvent('PLAYER_REGEN_DISABLED')
assert(not l.open and not l.drag and not g.preview)
combat=false;spec=257;role='HEALER'
fire('PLAYER_SPECIALIZATION_CHANGED','player');hud:OnEvent('PLAYER_SPECIALIZATION_CHANGED','player');tick()
assert(units.party.debuffs.enable and units.raid40.rdebuffs.enable and hud.scale==1)
assert(l:Enabled('timers') and l:Enabled('advice'))
spec=253;role='DAMAGER';fire('PLAYER_SPECIALIZATION_CHANGED','player');tick()
assert(not units.party.debuffs.enable)
cmd('move');l.rows.timers.reset:OnClick()
assert(hud.scale==1 and hud.x==764.5 and l:Enabled('timers') and not l.rows.advice)
cmd('move');assert(not l.open)
""")
print('PASS: layout dragging, sizes, reset, module visibility, combat and specialization changes (Lua mocks).')
L.execute("""
local cmd=SlashCmdList.REBOUNDBRIDGE
local g,l,E=ReboundGroupTools,ReboundLayout,ElvUI[1]
local saved={}
E.db=db
function E:SaveMoverPosition(key)assert(not combat);saved[#saved+1]=key end
function UIParent:GetName()return 'ElvUIParent' end
spec=257;role='HEALER';cmd('move')
for _,case in ipairs({{5,'Party'},{20,'Raid'},{40,'Raid40'}}) do
 local key='ElvUF_'..case[2]..'Mover'
 local m=CreateFrame()
 _G[key]=m
 function m:GetEffectiveScale()return .8 end
 function m:GetLeft()return self.x end
 function m:GetBottom()return self.y end
 function m:GetPoint()return self.point,UIParent,self.relative,self.x,self.y end
 m:SetPoint('BOTTOMLEFT',UIParent,'BOTTOMLEFT',300,350)
 g:PreviewGroup(case[1])
 local f=l.group
 assert(f.visible and f.x==240 and f.y==280)
 function f:GetLeft()return self.x end
 function f:GetBottom()return self.y end
 f:OnDragStart();f.x=320;f.y=240;f:OnUpdate(.04)
 assert(g.preview.frames[1].x==320 and m.x==300)
 if case[1]==5 then assert(find(6552).x==294) else assert(not find(97462)) end
 f:OnDragStop()
 assert(saved[#saved]==key and m.x==400 and m.y==300)
 m.x=375;tick();assert(f.x==300 and g.preview.frames[1].x==300)
end
l.group:OnDragStart();combat=true;mockFrames[hudIndex]:OnEvent('PLAYER_REGEN_DISABLED')
assert(not l.open and not l.group.visible and #saved==3)
combat=false;profileName='Original';cmd('move');g:PreviewGroup(5)
assert(not l.group.visible and #saved==3)
cmd('move');cmd('test pt');assert(not l.group.visible);cmd('test')
do
 local m=ElvUF_PartyMover
 function m:GetWidth()return 200 end
 function m:GetHeight()return 300 end
 function m:GetCenter()return self.x+100,self.y+150 end
 local oldX,oldY=m.x,m.y
 local key,meta,c
 local function read(k,d,v)if k=='ElvUF_PartyMover' then key,meta,c=k,d,v end end
 g:MapFrames(read);assert(not key)
 profileName='Rebound'
 g:MapFrames(read);assert(key and c.locked and c.w==160)
 c.x=c.x+8
 local revert=g:MoveMapped(key,meta,c,true)
 assert(m.x==oldX and g:MoveMapped(key,meta,c,false))
 assert(m.x==oldX+10 and m.y==oldY)
 revert();assert(m.x==oldX and m.y==oldY)
 profileName='Original';assert(not g:MoveMapped(key,meta,c,true))
end
""")
print('PASS: ElvUI mover drag, follow, scaling, combat cancellation and profile isolation (Lua mocks).')
L.execute("""
local g,l=ReboundGroupTools,ReboundLayout
local cmd=SlashCmdList.REBOUNDBRIDGE
profileName='Rebound';combat=false;tick()
ElvUF_Party=CreateFrame();ElvUF_Raid40=CreateFrame()
units.party.width=170;units.party.height=46;units.raid.width=82
local controls=l.controls
cmd('move')
for _,t in ipairs({{5,'party',ElvUF_Party},{20,'raid',ElvUF_Raid},{40,'raid40',ElvUF_Raid40}}) do
 local cfg=units[t[2]]
 local w,h=cfg.width,cfg.height
 g:PreviewGroup(t[1])
 assert(controls.box.visible and controls.width.value.value==w..' px')
 local updatesBefore=updates
 controls.width.more:OnClick();controls.height.more:OnClick();controls.opacity.less:OnClick()
 local first=g.preview.frames[1]
 assert(first.width==w+2 and first.height==h+2 and first.alpha==.85)
 tick()
 assert(updates==updatesBefore+1 and cfg.width==w+2 and cfg.height==h+2)
 assert(t[3].alpha==.85 and controls.opacity.value.value=='85%')
end
assert(units.raid40.groupsPerRowCol==2 and units.raid40.rdebuffs.xOffset>0)
for i=1,7 do controls.height.more:OnClick() end
tick();assert(units.raid40.height==42)
for i=1,20 do controls.opacity.less:OnClick() end
tick();assert(ElvUF_Raid40.alpha==.2 and ElvUF_Raid.alpha==.85)
controls.reset:OnClick();tick()
assert(units.raid40.width==82 and units.raid40.height==26 and ElvUF_Raid40.alpha==.9)
assert(units.party.width==172 and units.raid.height==34 and ElvUF_Party.alpha==.85)
g:PreviewGroup(5);combat=true;controls.width.more:OnClick();assert(units.party.width==172)
combat=false;cmd('move');profileName='Original';tick();assert(ElvUF_Party.alpha==1)
cmd('move');g:PreviewGroup(5);assert(not controls.box.visible)
controls.width.more:OnClick();assert(units.party.width==172)
cmd('move');profileName='Rebound';tick();assert(ElvUF_Party.alpha==.85)
""")
print('PASS: group dimensions, opacity, per-group reset and isolation (Lua mocks).')
L.execute("""
local g,l,E=ReboundGroupTools,ReboundLayout,ElvUI[1]
local c=l.controls
ElvUF_Target:Hide()
SlashCmdList.REBOUNDBRIDGE('move')
for _,name in ipairs({'Player','Target'}) do
 local key='ElvUF_'..name..'Mover'
 local frame=_G['ElvUF_'..name]
 local m=CreateFrame()
 _G[key]=m
 function m:GetPoint()return self.point,UIParent,self.relative,self.x,self.y end
 function m:GetLeft()return self.x end
 function m:GetBottom()return self.y end
 m:SetPoint('BOTTOMLEFT',UIParent,'BOTTOMLEFT',300,280)
 g:PreviewGroup(name:lower())
 local demo=g.preview
 assert(demo.single and c.box.visible and l.group.key==key)
 if name=='Target' then assert(demo.frames[1].visible and demo.frames[1].width==170) end
 l.group:OnDragStart();l.group.x=320;l.group.y=255;l.group:OnUpdate(.04)
 assert(demo.frames[1].visible and demo.frames[1].x==320)
 l.group:OnDragStop();assert(m.x==320 and m.y==255)
 assert(db.reboundFrameStyle[name:lower()].moved)
 local cfg=units[name:lower()]
 for i=1,5 do c.width.more:OnClick();c.height.more:OnClick() end
 c.opacity.less:OnClick();tick()
 assert(cfg.width==180 and cfg.height==44 and cfg.castbar.width==180)
 assert(cfg.portrait.width==42 and frame.alpha==.95 and frame.Name.fontSize==15)
 assert(frame.Health.value.fontSize==14)
 assert(ElvUF_Pet.Name.fontSize==10)
 if name=='Target' then
  assert(demo.frames[1].width==180 and demo.frames[1].alpha==.95)
  frame:Show();tick();assert(not demo.frames[1].visible)
 end
end
c.reset:OnClick();tick()
assert(units.target.width==170 and units.target.height==34 and units.target.portrait.width==32)
assert(ElvUF_Target.alpha==1 and ElvUF_Player.alpha==.95 and units.player.width==180)
g:PreviewGroup(5);assert(not g.preview.single and g.preview.frames[5].visible)
SlashCmdList.REBOUNDBRIDGE('move')
""")
print('PASS: player, hidden target, drag, resize, opacity, pet typography and reset (Lua mocks).')
L.execute("""
local g,E=ReboundGroupTools,ElvUI[1]
local height=1080
E.UIParent={GetWidth=function()return height*16/9 end,GetHeight=function()return height end}
local function inherited(n)
 local units={player=original(),target=original()}
 for _,name in ipairs({'party','raid','raid40'}) do
  units[name]={width=n,height=65,rangeCheck=true,infoPanel={enable=true},portrait={enable=true},
   visibility='hide',health={},name={},power={enable=true},showPlayer=false}
 end
 return {unitframe={units=units,colors={transparentHealth=n==200},fontSize=n,smartRaidFilter=true},
  movers={ElvUF_PartyMover='old'..n},reboundGroupDefaults={
   ['movers.ElvUF_PartyMover']={original='previous',applied='different'}}}
end
local a,b=inherited(200),inherited(300)
for _,p in ipairs({a,b}) do
 assert(g:Style(p,'HEALER',true) and not g:Style(p,'HEALER',true))
 assert(not p.unitframe.colors.transparentHealth and not p.unitframe.smartRaidFilter)
 for _,name in ipairs({'party','raid','raid40'}) do
  local u=p.unitframe.units[name]
  assert(not u.rangeCheck and not u.infoPanel.enable and not u.portrait.enable)
  assert(u.enable and u.showPlayer and not u.power.enable and u.visibility~='hide')
 end
 assert(p.unitframe.units.party.width==170 and p.unitframe.units.raid40.height==26)
 assert(p.movers.ElvUF_PartyMover=='BOTTOMLEFT,ElvUIParent,BOTTOM,-392,380')
end
for k,v in pairs(a.movers) do assert(b.movers[k]==v) end
for _,h in ipairs({900,1080,1200,1440}) do
 height=h
 g:Style(a,'DAMAGER',true)
 assert(math.abs(a.unitframe.units.party.width/h-170/1080)<.001)
 assert(not g:Style(a,'DAMAGER',true))
end
b.reboundFrameStyle={party={moved=true,resized=true,opacity=75}}
b.movers.ElvUF_PartyMover='custom';b.unitframe.units.party.width=177
g:Style(b,'TANK',true)
assert(b.movers.ElvUF_PartyMover=='custom' and b.unitframe.units.party.width==177)
g:Style(a,'DAMAGER',false)
assert(a.movers.ElvUF_PartyMover=='old200' and a.unitframe.units.party.width==200)
assert(a.unitframe.colors.transparentHealth and a.unitframe.units.party.rangeCheck)
E.UIParent=nil
""")
print('PASS: two inherited profiles, viewport scaling, fixed group alpha, manual overrides and rollback (Lua mocks).')
