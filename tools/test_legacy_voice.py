"""Exercise the legacy WA v14 runtime without reading any personal profiles."""
from pathlib import Path
import sys
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'build/test_deps'))
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
for name in ('AuraDefinitions','AuraTemplates','Auras'):
    lua.execute((root/'addon/ReboundBridge'/(name+'.lua')).read_text(encoding='utf8'))
lua.execute("""
local defs=ReboundAuraPackages[267]
local db,regions,byKey={},{},{}
local function register(d)
 db[d.id]={id=d.id,uid=d.uid,parent=defs.group.id,reboundAura={owner='Rebound',key=d.key,version=14}}
 byKey[d.key]=d.id
end
register(defs.group)
for _,d in ipairs(defs.trackers) do register(d) end
local now,combat,sac,callback,played=100,true,false,nil,{}
function GetTime()return now end
function GetSpecialization()return 3 end
function GetSpecializationInfo()return 267 end
function UnitAffectingCombat()return combat end
function UnitGUID()return 'enemy' end
function UnitCanAttack()return true end
function IsPlayerSpell()return sac end
function UnitBuff()end
local function no()return false end
UnitIsDeadOrGhost=no;IsMounted=no;UnitInVehicle=no;IsResting=no
WeakAuras={loaded={},GetRegion=function(id)return regions[id]end,GetData=function(id)return db[id]end,
 InternalVersion=function()return 26 end,IsOptionsOpen=no,InLoadingScreen=no}
C_Timer={After=function(_,fn)callback=fn end}
function PlaySoundFile(path,channel)assert(channel=='Master');played[#played+1]=path:match('Voice(%a+)%.mp3') end
local function tick()
 ReboundAuras:LegacyTick();now=now+.25
 if callback then local fn=callback;callback=nil;fn() end
end
local function piece(value)
 return {type='subtext',text={GetText=function()return value end},Hide=function(s)s.hidden=true end}
end
local label,divider=piece('Soul Shards: 4 / 5'),piece('|')
for _,pair in ipairs({{'soul_shards','Shard'},{'life_tap_buff','Tap'},{'low_mana','Mana'},
 {'immolate','Immolate'},{'eradication','Bolt'},{'havoc_active','Havoc'},{'harvest_buff','Harvest'},
 {'conflagration_proc','Proc'},{'sacrifice','Sacrifice'},{'pet_missing','Pet'},{'healthstone_missing','Stone'}}) do
 local k=pair[1];local id=byKey[k];sac=k=='sacrifice'
 combat=not (sac or k=='pet_missing' or k=='healthstone_missing')
 local state={show=true,power=3.4,active=false}
 local r={toShow=true,states={state},subRegions={label,divider}}
 WeakAuras.loaded[id]=true;regions[id]=r
 if k=='soul_shards' then
  tick();assert(label.hidden and not divider.hidden and #played==0);state.power=3.5
 end
 if k=='life_tap_buff' then state.active=true;tick();assert(#played==0);state.active=false end
 for i=1,18 do tick() end
 assert(#played==1 and played[1]==pair[2],k)
 if k=='conflagration_proc' then assert(ReboundAuras.lastCue:find('Conflag - Conflagration of Chaos',1,true)) end
 played={};state.show=false
 for i=1,25 do tick() end
 assert(#played==0)
end
WeakAuras.InternalVersion=function()return 86 end
label.hidden=false;ReboundAuras:LegacyTick();assert(not label.hidden)
""")
print('PASS: schema26 v14 shard label, dividers, 11 voice cues, cancellation and schema86 isolation.')
