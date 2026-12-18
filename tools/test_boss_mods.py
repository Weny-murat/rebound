"""Legion DBM callback fixtures, no running game required."""
from pathlib import Path
import sys
root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root/'build/test_deps'))
from lupa.lua51 import LuaRuntime

lua = LuaRuntime()
lua.execute("""
now=100
function GetTime() return now end
function time() return now end
date=os.date
function InCombatLockdown()return false end
function IsInInstance()return true end
function GetRealmName()return 'Test' end
function UnitGUID(u)if u=='boss1' then return 'Creature-1' end end
function GetSpellInfo(id)return 'Spell'..id,nil,nil,0 end
function GetSpellTexture(id)return id end
local function nop() end
frames={}
function CreateFrame(_,_,parent)
 local f={shown=true,Hide=function(s)s.shown=false end,Show=function(s)s.shown=true end,
  SetPoint=function(s,p,ref,anchor,x,y)s.point=p;s.x=x;s.y=y end,
  SetSize=function(s,w,h)s.width=w;s.height=h end,
  SetScale=function(s,v)s.scale=v end,
  SetColorTexture=function(s,r,g,b)s.rgb={r,g,b} end,
  SetText=function(s,v)s.value=v end,SetScript=function(s,k,v)s[k]=v end,
  CreateTexture=CreateFrame,CreateFontString=CreateFrame}
 setmetatable(f,{__index=function()return nop end})
 frames[#frames+1]=f
 return f
end
screenHeight=1080
UIParent={GetHeight=function()return screenHeight end,GetWidth=function()return 1920 end}
ReboundUI={NewButton=CreateFrame,Panel=nop,Close=nop}
DBM={RegisterCallback=function(s,k,fn)assert(not s[k]);s[k]=fn end,
 EJ_GetSectionInfo=function()return 'Horror' end}
function start(id,spell,seconds,kind)
 DBM.DBM_TimerStart('DBM_TimerStart',id,'text',seconds,1,kind or 'next',spell,3,'1738')
end
function log(kind,id,src)
 frames[1]:OnEvent('COMBAT_LOG_EVENT_UNFILTERED',now,kind,false,src or 'Creature-1',nil,0,0,nil,nil,0,0,id)
end
""")
lua.execute((root/'addon/ReboundBridge/GroupTools.lua').read_text(encoding='utf-8'))
lua.execute('frames={}')  # Index only timer frames below.
for file in ('ServerData','BossMods','TimerTools'):
    lua.execute((root/'addon/ReboundBridge'/f'{file}.lua').read_text(encoding='utf-8'))
lua.execute("""
local b,t=ReboundBossMods,ReboundTimerTools
local e,h=frames[1],frames[2]
local db=b:Data()
e:OnEvent('PLAYER_LOGIN');e:OnEvent('ADDON_LOADED')
start('slam',208689,30)
e:OnEvent('ENCOUNTER_START',1873,'Eye',16)
start('cast',218415,15,'cast')
e:OnUpdate(.1);assert(not b.active.cast)
now=125
DBM.DBM_TimerStop('DBM_TimerStop','slam')
start('slam',208689,20.5)
log('SPELL_CAST_START',208689)
e:OnUpdate(.1)
local r=db.rows[1]
assert(r.expected==30 and r.actual==25 and r.delta==-5 and b.active.slam.index==2)
b:SetRule(r,25);assert(not db.rules[r.key])
e:OnEvent('ENCOUNTER_END')
b:SetRule(r,25);assert(db.rules[r.key]==25 and #db.saved==1)
local function pull(diff)
 b:Begin(1873,'Eye',diff);start('slam',208689,30);e:OnUpdate(.1)
end
pull(15);assert(not b.active.slam.override);b:Finish()
pull(16);assert(b.active.slam.due==150)
h:OnUpdate(.1);assert(t.visible)
DBM.DBM_TimerUpdate('DBM_TimerUpdate','slam',4,32)
e:OnUpdate(.1);assert(b.active.slam.due==153 and not b.active.slam.override)
DBM.DBM_TimerStop('DBM_TimerStop','slam');e:OnUpdate(.1)
now=140;log('SPELL_CAST_START',208689);assert(#db.rows==1)
start('tentacle','ej13190',21.5,'cd');e:OnUpdate(.1)
now=161;log('SPELL_CAST_START',208697)
assert(db.rows[2].actual==21 and db.rows[2].raw=='ej13190')
start('tentacle','ej13190',30,'cd');e:OnUpdate(.1)
now=175;log('SPELL_CAST_START',208697);assert(#db.rows==2)
log('SPELL_CAST_START',208697,'Creature-2');assert(#db.rows==3)
start('horror','ej13188',60,'cd');e:OnUpdate(.1)
now=235;e:OnEvent('CHAT_MSG_RAID_BOSS_EMOTE','msg',nil,nil,nil,'Horror')
assert(db.rows[4].event=='EMOTE')
log('SPELL_AURA_REMOVED',209915);start('blood',215128,15);e:OnUpdate(.1)
now=250;log('SPELL_AURA_APPLIED',215128)
assert(db.rows[5].phase=='Heart1')
db.logging=false;start('slam',208689,30);e:OnUpdate(.1)
now=270;log('SPELL_CAST_START',208689);assert(#db.rows==5 and not b.active.slam)
b:Finish();b:SetRule(r,nil);assert(not db.rules[r.key] and #db.saved==0)
db.logging=true
for i=1,255 do
 b:Begin(123,'Other',1);start('a',1,25);e:OnUpdate(.1)
 now=now+25;log('SPELL_CAST_SUCCESS',1);b:Finish()
end
assert(#db.rows==250)
ReboundGroupTools={}
""")
lua.execute((root/'addon/ReboundBridge/DungeonStops.lua').read_text(encoding='utf-8'))
lua.execute("""
local t,b=ReboundTimerTools,ReboundBossMods
local cues={}
function PlaySoundFile(path,channel)
 assert(channel=='SFX')
 table.insert(cues,path:match('Cue(%a+)%.ogg'))
end
t:Test(true);assert(t.demo and not t.frame and cues[1]=='Interrupt')
t:Test(true);assert(not t.demo and not t.frame and not t.sample.shown)
now=now+3;cues={}
t:Show();assert(t.auto and #ReboundServer:Record()>0)
t.view:OnClick();assert(t.value==25)
local last=b:Data().rows[250]
t:Test();frames[2]:OnUpdate(.1);assert(t.visible and t.sample.shown)
ReboundGuide={PveProfile=function()return {reboundHudTop=275} end}
local targetVisible=true
ElvUF_Target={GetEffectiveScale=function()return 1 end,IsVisible=function()return targetVisible end,
 GetLeft=function()return 1110 end,GetRight=function()return 1280 end,
 GetBottom=function()return 241 end,GetTop=function()return 275 end}
function UIParent:GetEffectiveScale()return 1 end
t.demo[5]={spell=t.demo[1].spell,due=t.demo[1].due+.1,duration=4,label='duplicate'}
frames[2]:OnUpdate(.1)
assert(frames[3].point=='BOTTOMLEFT' and frames[15].point=='TOPLEFT' and not frames[21].shown)
assert(t.sample.mode=='target' and not t.sample.title.shown)
targetVisible=false;frames[2]:OnUpdate(.1)
assert(t.sample.mode=='pack' and t.sample.title.shown and frames[3].point=='BOTTOMLEFT')
ElvUF_Target=nil
t.demo[5]=nil;ReboundGuide=nil;frames[2]:OnUpdate(.1)
assert(frames[3].point=='TOPLEFT')
local hud=frames[2]
assert(hud.width==231 and hud.height==95)
assert(frames[3].scale==1.1 and math.abs(frames[3].width*frames[3].scale-hud.width)<.01)
assert((3*22+frames[3].height)*frames[3].scale<=hud.height)
assert(hud.point=='TOP' and hud.x==960+284 and hud.y==screenHeight/2+164)
for _,height in ipairs({720,768,900,1080}) do
 screenHeight=height;hud:OnEvent('DISPLAY_SIZE_CHANGED')
 assert(hud.x-hud.width/2>476 and hud.y==height/2+164 and hud.y<=height)
end
assert(t.sample.point=='TOP' and t.sample.x==960-86 and t.sample.y==screenHeight/2+178 and t.sample.clock.value=='4.0')
local function style(action,count,dominant)
 local card=t.sample
 assert(card.title.value==action)
 for i=1,5 do assert(card.symbol[i].shown==(i<=count)) end
 for i=1,3 do
  assert(card.band.rgb[i]==card.edge.rgb[i] and card.band.rgb[i]==card.progress.rgb[i])
  assert(card.band.rgb[dominant]>=card.band.rgb[i] and card.band.rgb[i]<=.78)
 end
end
style('INTERRUPT',1,2)
assert(frames[3].name.value==t.demo[1].label)
now=now+2;frames[2]:OnUpdate(.1)
now=now+2;frames[2]:OnUpdate(.1);assert(frames[3].name.value==t.demo[2].label)
style('STUN',2,1)
t.demo[4]={duration=1,due=now+1,label='New',spell=123,warned=true}
frames[2]:OnUpdate(.1);assert(frames[3].name.value==t.demo[2].label and frames[15].name.value=='New')
for i=1,80 do
 now=now+.1;frames[2]:OnUpdate(.1)
 if i==50 then style('MOVE',5,1) end
end
now=now+.2;frames[2]:OnUpdate(.2)
style('DEFENSIVE',3,3)
assert(t.sample.title.value=='DEFENSIVE' and t.sample.key.value=='Q')
now=now+4;frames[2]:OnUpdate(.1)
style('CC',2,1)
assert(t.sample.title.value=='CC' and t.sample.key.value=='M4')
now=now+4;frames[2]:OnUpdate(.1)
assert(table.concat(cues,',')=='Interrupt,Soon,Stun,Soon,Watch,Soon,Watch,Control',table.concat(cues,','))
assert(not t.visible and not t.sample.shown and t.frame.shown and last==b:Data().rows[250])
t.audio:OnClick();t:Test();assert(#cues==8)
function InCombatLockdown()return true end
frames[2]:OnUpdate(.1);assert(not t.demo and not t.frame.shown)
function InCombatLockdown()return false end
t.audio:OnClick()
DBM=nil;b.connected=false
b:Begin(1873,'Eye',15);assert(b.native[208689].duration==12)
frames[2]:OnUpdate(.1);assert(t.visible)
now=now+12;log('SPELL_CAST_START',208689);assert(b.native[208689].duration==20.5)
log('SPELL_AURA_REMOVED',209915);assert(not b.native[208689] and b.native[215128])
b:Finish()
for i=1,3 do
 b:Begin(777,'Standalone',8);now=now+25;log('SPELL_CAST_START',222)
 now=now+11;log('SPELL_CAST_START',222);b:Finish()
end
b:Begin(777,'Standalone',8);assert(b.native[222].duration==25)
now=now+30;log('SPELL_CAST_START',222);assert(b.native[222].duration==11)
b:Finish();b:Begin(777,'Standalone',8);assert(not b.native[222])
b:Finish();b:Begin(777,'Standalone',1);assert(not b.native[222])
""")
print('PASS: DBM timing, Ilgynoth, corrections, event ordering, history and demo (Lua 5.1 mocks)')
