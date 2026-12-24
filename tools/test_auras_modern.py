"""Schema86 Legion source-backed migration/import tests; no live data access."""
from pathlib import Path
import sys
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'build/test_deps'))
from lupa.lua51 import LuaRuntime
wa=Path(sys.argv[1])
lua=LuaRuntime()
lua.execute("""
max=math.max;min=math.min;floor=math.floor;tinsert=table.insert;tremove=table.remove
function CopyTable(t) if type(t)~='table' then return t end local r={} for k,v in pairs(t) do r[k]=CopyTable(v) end return r end
function GetSpellTexture(id) return id end
function strtrim(s) return s:match('^%s*(.-)%s*$') end
function GetAtlasInfo() return nil end
Private={};WeakAuras={L=setmetatable({},{__index=function(_,k)return k end})}
function WeakAuras.IsLibsOK() return true end
function WeakAuras.IsRetail() return false end
function WeakAuras.IsClassic() return false end
function WeakAuras.InternalVersion() return 86 end
function WeakAuras.GetData() return nil end
function WeakAuras.prettyPrint(...) error(table.concat({...},' ')) end
function Private.ParseTextStr(s,fn) if s then for symbol in s:gmatch('%%([%w.]+)') do fn(symbol) end end end
function Private.GetSubRegionProperties(data,properties) end
""")
lua.execute((wa/'Modernize.lua').read_text(encoding='utf-8-sig'),'WeakAuras',lua.globals().Private)
for name in ['AuraDefinitions.lua','AuraTemplates.lua']:
 lua.execute((ROOT/'addon/ReboundBridge'/name).read_text(encoding='utf-8'))
lua.execute("""
count=0
for _,defs in pairs(ReboundAuraPackages) do
 local payload=ReboundAuraTemplates:Build(defs)
 local all={payload.d};for _,child in ipairs(payload.c) do table.insert(all,child) end
 for _,data in ipairs(all) do
  local id,uid=data.id,data.uid
  local before=CopyTable(data)
  Private.Modernize(data)
  assert(data.internalVersion==86 and data.id==id and data.uid==uid)
  assert(data.load.use_class==before.load.use_class and data.load.class.single==defs.class)
  assert(data.load.spec.single==defs.specIndex)
  for _,field in ipairs({'talent','talent2','talent3'}) do
   assert(data.load['use_'..field]==before.load['use_'..field])
   if before.load[field] then
    assert(data.load[field].single==before.load[field].single)
    for key,value in pairs(before.load[field].multi or {}) do assert(data.load[field].multi[key]==value) end
   end
  end
  for i,entry in ipairs(data.triggers) do
   assert(entry.trigger.type~='status' and entry.trigger.type~='event')
   assert(entry.trigger.unit==before.triggers[i].trigger.unit)
   assert(entry.trigger.ownOnly==before.triggers[i].trigger.ownOnly)
  end
  count=count+1
 end
end
""")
print('PASS: real schema86 Modernize for',lua.globals().count,'group/tracker records (mock game globals)')

# Use the real new Import entry point and its real Modernize implementation.
source=(wa/'Transmission.lua').read_text(encoding='utf-8-sig')
start=source.index('function WeakAuras.Import(inData,')
end=source.index('\nlocal safeSenders',start)
lua.execute("""
WeakAurasSaved={displays={}}
function WeakAuras.GetData(id) return WeakAurasSaved.displays[id] end
function WeakAuras.IsLegion() return true end
function WeakAuras.IsLoginFinished() return true end
function WeakAuras.IsOptionsOpen() return optionsOpen end
function WeakAuras.OpenOptions() optionsOpen=not optionsFail end
function WeakAuras.PreAdd(data) Private.Modernize(data) end
function Private.GetDataByUID(uid)
 for _,d in pairs(WeakAurasSaved.displays) do if d.uid==uid then return d end end
end
function ImportNow(data,children,target)
 previews=(previews or 0)+1; captured={d=data,c=children,target=target}
end
function InCombatLockdown() return combat end
function GetBuildInfo() return '7.3.5','26972' end
function GetSpecialization() return 1 end
function GetSpecializationInfo() return activeSpec end
function UnitClass() return 'name',activeClass end
function GetAddOnMetadata() return '@project-version@' end
""")
lua.execute(source[start:end])
def sound_exists(path):
    parts=path.replace(chr(92),'/').split('/')
    return parts[:3]==['Interface','AddOns','ReboundBridge'] and len(parts)==4 and (ROOT/'addon'/'ReboundBridge'/parts[-1]).is_file()
lua.globals().soundExists=sound_exists
lua.execute((ROOT/'addon/ReboundBridge/Auras.lua').read_text(encoding='utf-8'))
lua.execute("""
local function fails(fn,match)
 local ok,err=pcall(fn);assert(not ok and tostring(err):find(match,1,true),tostring(err))
end
local personal={id='Personal',uid='Personal1',sentinel=true}
WeakAurasSaved.displays.Personal=personal
for _,defs in pairs(ReboundAuraPackages) do
 activeSpec=defs.specId;activeClass=defs.class
 assert(ReboundAuras:Review())
 local ok,message=ReboundAuras:OpenImport(activeSpec);assert(ok,message)
 assert(captured.d.internalVersion==86 and #captured.d.controlledChildren==#captured.c)
 assert(captured.d.reboundAura.compatibility==86)
 local cues={};local count=0
 for _,child in ipairs(captured.c) do
  for _,condition in ipairs(child.conditions or {}) do
   for _,change in ipairs(condition.changes) do
    assert(change.property~='sound')
    if change.property=='customcode' then
     local key=child.reboundAura.key
     assert(activeSpec==267 and not cues[key] and change.value.custom:find(key,1,true))
     cues[key]=true;count=count+1
    end
   end
  end
  assert(child.parent==captured.d.id and child.internalVersion==86)
  assert(child.load.use_class_and_spec and child.load.class_and_spec.single==activeSpec)
  if activeClass=='MONK' then
   assert(child.version==16)
   if child.regionType=='icon' then assert(child.cooldownTextDisabled and child.cooldownSwipe) end
   local texts={}
   for _,part in ipairs(child.subRegions) do
    if part.type=='subtext' and part.text_visible then
     assert(part.text_text~='%p' and part.text_text~='%n',child.id)
     texts[part.text_text]=true
    end
   end
   local key=child.reboundAura.key
   if key=='last_attack' then
    assert(not next(texts) and child.conditions[1].check.variable=='repeated')
    assert(assert(loadstring('return '..child.triggers[1].trigger.customVariables))().repeated.type=='bool')
   elseif key=='hit_combo' then assert(texts['%stacks/6'])
   elseif key=='sef_buff' then assert(texts['%{2.charges}/%{2.maxCharges}'])
   elseif key=='aura_116849' then assert(texts['%unitCount']) end
  end
  if activeSpec==267 then
   local def
   for _,item in ipairs(defs.trackers) do if item.uid==child.uid then def=item end end
   assert(def)
   local k=def.key
   if k=='immolate' or k=='life_tap_buff' or k=='eradication' or k=='sacrifice' then
    local changes=child.conditions[1].changes
    assert(changes[2].property=='color' and changes[2].value[2]<0.5)
    local hide=changes[3]
    assert(hide.property:match('text_visible$') and hide.value==false)
    local timer=child.subRegions[tonumber(hide.property:match('sub%.(%d+)'))]
    assert(timer.text_text=='%p' and timer.text_visible)
   elseif k=='pet_missing' or k=='demonfire' or k=='healthstone_missing' or k=='low_mana' then
    for _,sub in ipairs(child.subRegions) do assert(sub.type~='subtext' or not sub.text_visible,k) end
   end
   if def.talent or def.talents then
    assert(not child.load.use_talent and not child.load.talent)
    local ts=child.triggers
    local pet=def.key=='sacrifice' or def.key=='pet_missing'
    local gate=ts[pet and 2 or #ts].trigger
    assert(gate.type=='custom' and gate.custom_type=='status')
    local row=math.ceil((def.talent or def.talents[1])/3)
    for chosen=1,3 do
     local index=(row-1)*3+chosen
     local wanted=def.talent==index
     for _,n in ipairs(def.talents or {}) do if n==index then wanted=true end end
     local env={GetSpecialization=function()return 3 end,GetSpecializationInfo=function()return 267 end,
      GetActiveSpecGroup=function()return 2 end,UnitBuff=function()end,IsPlayerSpell=function()return false end,
      GetTalentInfo=function(r,c,g)
       assert(r==row and g==2)
       return nil,nil,nil,c==chosen,nil,index==18 and 108503 or index==def.talent and def.talentId or 999
      end}
     local run=setfenv(assert(loadstring('return '..gate.custom)),env)()
     assert(run()==wanted,def.key)
     if ts.disjunctive=='custom' then
      local flags={};for j=1,#ts do flags[j]=true end
      local check=assert(loadstring('return '..ts.customTriggerLogic))()
      assert(check(flags));flags[pet and 2 or #ts]=false;assert(not check(flags))
     end
    end
   end
  end
  for _,entry in ipairs(child.triggers) do
   if entry.trigger.type=='custom' and entry.trigger.custom_type=='stateupdate' then
    if child.reboundAura.key=='sacrifice' then
     assert(entry.trigger.events:find('UNIT_AURA:player',1,true))
     assert(assert(loadstring('return '..entry.trigger.customVariables))().buffed.type=='bool')
    else
     assert(entry.trigger.events:find('COMBAT_LOG_EVENT_UNFILTERED:SPELL_CAST_SUCCESS',1,true))
    end
   end
  end
 end
 if activeSpec==267 then
  assert(count==12 and cues.low_mana and cues.soul_shards and cues.havoc_active and cues.harvest_buff and cues.conflagration_proc)
 end
 -- Preview/cancel leaves saved data intact; simulated completion is detected.
 assert(WeakAurasSaved.displays.Personal==personal and not WeakAurasSaved.displays[defs.group.id])
 WeakAurasSaved.displays[captured.d.id]=captured.d
 for _,child in ipairs(captured.c) do WeakAurasSaved.displays[child.id]=child end
 assert(not ReboundAuras:Review())
end
assert(previews==36 and personal.sentinel)
do
 activeSpec=269;activeClass='MONK'
 local defs=ReboundAuraPackages[269]
 local displays=WeakAurasSaved.displays
 local group=displays[defs.group.id]
 local function old(d) d.version=9;d.reboundAura.version=9 end
 old(group)
 for _,id in ipairs(group.controlledChildren) do old(displays[id]) end
 local extra
 for _,def in ipairs(defs.trackers) do
  local cd=def.recharge
  if cd then
   extra={id=cd.id,uid=cd.uid,regionType='icon',internalVersion=86,parent=group.id,
    reboundAura={owner='Rebound',key=cd.key,compatibility=86}}
   old(extra);displays[cd.id]=extra;table.insert(group.controlledChildren,cd.id)
  end
 end
 assert(#group.controlledChildren==37)
 extra.reboundAura.owner='Personal'
 fails(function() ReboundAuras:Review() end,'extra links')
 extra.reboundAura.owner='Rebound'
 assert(select(2,ReboundAuras:Review()):find('Remove Obsolete Auras',1,true))
 assert(ReboundAuras:OpenImport(269) and captured.target==group and #captured.c==30)
 assert(displays[extra.id]==extra and group.version==9)
end
WeakAurasSaved.displays={Personal=personal};activeSpec=267;activeClass='WARLOCK'
local before=previews
local ok=ReboundAuras:OpenImport(269);assert(not ok and previews==before)
combat=true;fails(function() ReboundAuras:Review() end,'Leave combat');combat=false
optionsOpen=false;optionsFail=true
fails(function() ReboundAuras:OpenImport(267) end,'options could not load');optionsFail=false
local renamed={id='Renamed user aura',uid=ReboundAuraDefinitions.group.uid}
WeakAurasSaved.displays[renamed.id]=renamed
fails(function() ReboundAuras:Review() end,'conflict')
assert(WeakAurasSaved.displays[renamed.id]==renamed and personal.sentinel)
WeakAurasSaved.displays[renamed.id]=nil
local old=ReboundAuraTemplates:Build().d;WeakAurasSaved.displays[old.id]=old
fails(function() ReboundAuras:Review() end,'Older Rebound')
WeakAurasSaved.displays[old.id]=nil
assert(ReboundAuras:OpenImport(267))
local previous=captured
local function install(data)
 WeakAurasSaved.displays[data.id]=data
end
local function downgrade(data)
 data.version=20;data.reboundAura.version=20;install(data)
end
downgrade(previous.d)
for _,child in ipairs(previous.c) do downgrade(child) end
local ready,_,repair,group=ReboundAuras:Review()
assert(ready and not repair and group==previous.d)
table.insert(group.controlledChildren,personal.id)
fails(function() ReboundAuras:OpenImport(267) end,'extra links')
table.remove(group.controlledChildren)
previous.c[1].reboundAura.version=14
fails(function() ReboundAuras:Review() end,'Mixed Rebound')
previous.c[1].reboundAura.version=20
for attempt=1,2 do
 assert(ReboundAuras:OpenImport(267))
 local shard=captured.c[1]
 assert(shard.uid=='RB267Shard1' and shard.triggers[1].trigger.powertype==7)
 local ticks=0
 for _,region in ipairs(shard.subRegions) do
  if region.type=='subtext' then assert(region.text_text=='|');ticks=ticks+1 end
 end
 assert(ticks==4)
 assert(captured.target==group and captured.d.version==23 and #captured.c==30)
 assert(WeakAurasSaved.displays[group.id]==group and group.version==20 and personal.sentinel)
end
install(captured.d)
for _,child in ipairs(captured.c) do install(child) end
assert(not ReboundAuras:Review())

""")
print('PASS: real schema86 Import + Modernize for all36 packages; preview/cancel, stale spec, conflicts, personal-data preservation and old-package gate')

# Execute the installed dynamic group's actual custom-grow wrapper.
group=(wa/'RegionTypes/dynamicgroup.lua').read_text(encoding='utf-8-sig')
a=group.index('  CUSTOM = function(data)')
b=group.index('\n}\nWeakAuras.GrowFunctions',a)
wrapper=group[a:b].strip().removeprefix('CUSTOM = ')
lua.execute("""
L=WeakAuras.L
function WeakAuras.LoadFunction(code) return assert(loadstring(code))() end
function WeakAuras.split(text) local t={} for word in text:gmatch('%S+') do t[#t+1]=word end return t end
function Private.ActivateAuraEnvironment() end
function Private.GetErrorHandlerId() return function(err) error(err) end end
function XpCall(fn,handler,...) local ok,result=pcall(fn,...) if not ok then handler(result) end return ok,result end
function wipe(t) for k in pairs(t) do t[k]=nil end end
""")
lua.globals().ActualGrow=lua.execute('return '+wrapper)
lua.execute("""
for _,defs in pairs(ReboundAuraPackages) do
 local payload=ReboundAuraTemplates:Build(defs)
 Private.Modernize(payload.d)
 local grow=ActualGrow(payload.d)
 for mode=1,3 do
  local active={};for i,d in ipairs(payload.c) do
   Private.Modernize(d)
   if mode==1 or mode==2 and i%2==0 then active[#active+1]={data=d} end
  end
  local positions={};grow(positions,active);assert(#positions==#active)
  local rectangles={}
  for i,r in ipairs(active) do
   local x,y=positions[i][1],positions[i][2]
   local box={x-r.data.width/2,x+r.data.width/2,y,y+r.data.height}
   assert(y>=0 and box[4]+280<=736)
   for _,b in ipairs(rectangles) do
    assert(box[2]<=b[1] or box[1]>=b[2] or box[4]<=b[3] or box[3]>=b[4])
   end
   rectangles[#rectangles+1]=box
  end
 end
end
""")
print('PASS: real schema86 custom-grow wrapper, 36 full/sparse/empty layouts after migration')

# Exercise actual numeric-position remapping and control-point anchoring, not
# only the grow callback. Frame rendering remains mocked.
begin=group.index('  function region:DoPositionChildrenPerFrame(')
end=group.index('  function region:Resize()',begin)
lua.execute('function InstallPlacement(region,data) local animate=false\n'+group[begin:end]+'\nend')
lua.execute("""
Private.StartProfileSystem=function() end;Private.StopProfileSystem=function() end
Private.StartProfileAura=function() end;Private.StopProfileAura=function() end
Private.ApplyFrameLevel=function() end;Private.frame_strata_types={}
local payload=ReboundAuraTemplates:Build(ReboundAuraPackages[70])
Private.Modernize(payload.d)
local region={growFunc=ActualGrow(payload.d),Resize=function() end,GetFrameStrata=function() return 'MEDIUM' end}
InstallPlacement(region,payload.d)
local all={}
for _,d in ipairs(payload.c) do
 Private.Modernize(d)
 local r={data=d,dimensions=d,region={SetFrameStrata=function() end}}
 local cp={regionData=r,ClearAnchorPoint=function() end,SetParent=function() end,SetScale=function() end}
 function cp:SetAnchorPoint(point,parent,relative,x,y) assert(point=='BOTTOM' and relative=='BOTTOM');self.x=x;self.y=y end
 function cp:SetShown(value) self.shown=value end
 function cp:SetWidth(value) self.width=value end
 function cp:SetHeight(value) self.height=value end
 r.controlPoint=cp;all[#all+1]=r
end
local function check(active)
 region.sortedChildren=active;region:DoPositionChildren()
 for i,a in ipairs(active) do
  local a=a.controlPoint;assert(a.shown)
  for j=i+1,#active do
   local b=active[j].controlPoint
   assert(a.x+a.width/2<=b.x-b.width/2 or b.x+b.width/2<=a.x-a.width/2
     or a.y+a.height<=b.y or b.y+b.height<=a.y,'Retri control points overlap')
  end
 end
end
check({});check(all)
for i=1,#all do for j=i+1,#all do for k=j+1,#all do
 check({all[i],all[j],all[k]});check({all[i],all[k]});check({all[j]})
end end end
-- Stack/count and duration text must occupy distinct vertical bands, including
#TEXT_COMMENT#
for _,defs in pairs(ReboundAuraPackages) do
 for _,d in ipairs(ReboundAuraTemplates:Build(defs).c) do
  Private.Modernize(d)
  if d.regionType=='icon' then
   local boxes={}
   for _,sub in ipairs(d.subRegions) do
    if sub.type=='subtext' and sub.text_visible then
     local h=sub.text_fontSize*1.3
     local point=sub.anchor_point or 'CENTER'
     local bottom=point:find('TOP') and d.height-h or point:find('BOTTOM') and 0 or (d.height-h)/2
     for _,box in ipairs(boxes) do assert(bottom>=box[2] or bottom+h<=box[1],d.id..' text overlaps') end
     boxes[#boxes+1]={bottom,bottom+h}
    end
   end
  end
 end
end
""".replace('#TEXT_COMMENT#', '-- modern migration to anchor_point and conservative line-height allowance.'))
print('PASS: actual schema86 placement methods, all Retri three/two/one child transitions, all-spec stack/time text bands (mock frames).')

generic=(wa/'GenericTrigger.lua').read_text(encoding='utf-8-sig')
protos=(wa/'Prototypes.lua').read_text(encoding='utf-8-sig')
start=protos.index('init = function(trigger)',protos.index('name = L["Cooldown/Charges/Count"]'))
end=protos.index('GetNameAndIcon = GetNameAndIconForSpellName',start)
lua.execute(generic[generic.index('local function singleTest('):generic.index('function ConstructFunction(')]
    +'\nlocal proto={'+protos[start:end]+'}\n'+"""
local cd
for _,d in ipairs(captured.c) do
 if d.reboundAura.key=='demonfire' then cd=d.triggers[1].trigger;assert(d.load.use_combat) end
end
local test=ConstructTest(cd,{name='remaining',type='number'}, {})
local check=assert(loadstring('return function(state) '..proto.init(cd)..' return genericShowOn and '..test..' end'))()
local now,scheduled=100,nil
function GetTime() return now end
Private.ExecEnv={GetEffectiveSpellId=function(id)return id end,GetSpellInfo=function()return 'Demonfire' end,
 ScheduleScan=function(t,event)assert(event=='COOLDOWN_REMAINING_CHECK:196447');scheduled=t end}
function WeakAuras.GetSpellCharges()end
function WeakAuras.GetSpellCooldown()if now>=115 then return 0,0 end return 100,15 end
assert(not check({}) and scheduled==112)
now=111.99;assert(not check({}))
now=112;assert(check({}))
now=115;assert(check({}))
""")
a=generic.index('function Private.ScanEvents(event,')
b=generic.index('function WeakAuras.ScanEvents(event,',a)
lua.execute("""
loaded_events={COMBAT_LOG_EVENT_UNFILTERED={SPELL_CAST_SUCCESS={test=true}}}
function getGameEventFromComposedEvent(event) return event end
function Private.StartProfileSystem() end
function Private.StopProfileSystem() end
function UnitGUID() return 'player-guid' end
aura_env={};comboStates={}
combo=assert(loadstring('return '..ReboundAuraTemplates.comboTrigger))()
function Private.ScanEventsInternal(list,event,...) combo(comboStates,event,...) end
""")
lua.execute(generic[a:b])
lua.execute("""
Private.ScanEvents('COMBAT_LOG_EVENT_UNFILTERED',100,'SPELL_CAST_SUCCESS',false,'player-guid','player',0,0,'target','target',0,0,100780)
assert(comboStates[''].spellId==100780)
Private.ScanEvents('COMBAT_LOG_EVENT_UNFILTERED',101,'SPELL_CAST_SUCCESS',false,'player-guid','player',0,0,'target','target',0,0,100780)
assert(comboStates[''].repeated and comboStates[''].name:find('Repeated',1,true))
Private.ScanEvents('COMBAT_LOG_EVENT_UNFILTERED',102,'SPELL_DAMAGE',false,'player-guid','player',0,0,'target','target',0,0,100784)
assert(comboStates[''].spellId==100780)
Private.ScanEvents('COMBAT_LOG_EVENT_UNFILTERED',103,'SPELL_CAST_SUCCESS',false,'pet-guid','pet',0,0,'target','target',0,0,100784)
assert(comboStates[''].spellId==100780)
combo(comboStates,'PLAYER_DEAD');assert(not comboStates[''].show)
""")
print('PASS: real schema86 filtered CLEU forwarding; WW successful/repeated casts, ignored damage/pet and reset')
# Exercise the installed condition compiler with simulated combat and trigger states.
source=(wa/'Conditions.lua').read_text(encoding='utf-8-sig')
lua.execute("""
WeakAuras.newFeatureString=''
Private.ExecEnv={conditionHelpers={},customConditionsFunctions={},conditionTextFormatters={},CancelConditionCheck=function() end}
function Private.QuotedString(s) return string.format('%q',s) end
function Private.GetTriggerConditions() return {{show={type='bool'},power={type='number'},buffed={type='bool'}}} end
function Private.GetProperties() return {customcode={action='RunCode',type='customcode'}} end
function wipe(t) for k in pairs(t) do t[k]=nil end end
function GetTime() return 1 end
L=WeakAuras.L
""")
lua.execute(source[source.index('local function formatValueForAssignment'):source.index('function Private.ExecEnv.CancelConditionCheck')]
    +source[source.index('local function CreateTestForCondition'):source.index('function Private.GetSubRegionProperties')]
    +source[source.index('function Private.LoadConditionPropertyFunctions'):source.index('local globalConditions')]
    +source[source.index('local globalConditions'):source.index('local function CancelTimers')]
    +"""
function WeakAuras.LoadFunction(src) return assert(loadstring(src))() end
local active,regions,update={},{},{}
local now,timer,hits,guid=0,nil,{},'A'
function GetTime() return now end
C_Timer={After=function(delay,fn) assert(not timer); timer={now+delay,fn} end}
function UnitGUID() return guid end
function UnitCanAttack() return true end
local function no() return false end
IsResting=no;UnitAffectingCombat=no;UnitIsDeadOrGhost=no;IsMounted=no;UnitInVehicle=no
WeakAuras.IsOptionsOpen=no;WeakAuras.InLoadingScreen=no
function WeakAuras.IsAuraLoaded(id) return regions[id]~=nil end
function WeakAuras.GetActiveConditions(id) return active[id] end
function WeakAuras.GetRegion(id) return regions[id] end
function PlaySoundFile(path,channel)
 assert(soundExists(path) and channel=='Master',path)
 if #hits>0 then assert(now-hits[#hits].time>=1) end
 hits[#hits+1]={time=now,path=path}
end
local function advance(seconds)
 local stop=now+seconds
 while timer and timer[1]<=stop do
  local fn=timer[2]; now=timer[1]; timer=nil; fn()
 end
 now=stop
end
local count=0
for _,d in ipairs(captured.c) do
 local id=d.id
 for i,c in ipairs(d.conditions) do
  if c.changes[1].property=='customcode' then
   count=count+1
   local key=d.reboundAura.key
   active[id]={}
   Private.LoadConditionPropertyFunctions(d)
   local run=assert(loadstring(ConstructConditionFunction(d)))()
   local r={id=id,toShow=true,states={[-1]={show=true},[1]={},[2]={show=true}},
    RunCode=function(self,func) aura_env={id=self.id};func() end}
   regions[id]=r
   local prep=key=='sacrifice' or key=='pet_missing' or key=='healthstone_missing'
   local missing=key=='life_tap_buff' or key=='immolate' or key=='eradication'
   update[key]=function(enabled,on)
    r.states[-1].incombat=not prep and enabled
    r.states[-1].attackabletarget=prep and enabled
    r.states[1].show=on or missing or key=='soul_shards'
    r.states[1].buffed=not on
    r.states[1].power=on and 5 or 4.9
    run(r,false)
   end
   local step=update[key]
   local before=#hits
   step(false,true);advance(5);step(true,false);advance(5);assert(#hits==before)
   step(true,true);advance(4.5);assert(#hits==before+1,key)
   step(true,true);advance(17)
   local once=key=='demonfire' or key=='havoc_active' or key=='harvest_buff' or key=='conflagration_proc'
   if once then assert(#hits==before+1) elseif key~='healthstone_missing' then assert(#hits>before+1,key) end
   step(true,false);before=#hits;advance(25);assert(not timer and #hits==before)
  end
 end
end
assert(count==12)
local n=#hits
update.soul_shards(true,true);update.life_tap_buff(true,true);advance(1.5)
assert(#hits==n+2)
update.soul_shards(true,false);update.life_tap_buff(true,false);advance(1)
update.immolate(true,true);advance(1);guid='B';advance(1.5)
update.immolate(true,false);advance(3);assert(#hits==n+2 and not timer)
-- Simulate the stored active condition even when WA never calls RunCode.
advance(5)
local d=captured.c[1]
local r=regions[d.id]
local edges={}
function r:CreateTexture()
 local t={SetPoint=no,SetColorTexture=no,SetHeight=no,SetWidth=no,SetShown=function(self,v) self.shown=v end}
 table.insert(edges,t);return t
end
ReboundAuras:LegacyTick()
local before=#hits
active[d.id][1]=true;r.states[1].power=5
ReboundAuras:LegacyTick();advance(.3);ReboundAuras:LegacyTick();advance(1)
assert(#hits==before+1 and #edges==0)
active[d.id][1]=nil;r.states[1].power=4
ReboundAuras:LegacyTick();advance(6)
assert(#edges==0 and #hits==before+1 and not timer)
update.soul_shards(true,true);ReboundAuras:LegacyTick();advance(1.2)
ReboundAuras:LegacyTick();advance(3.5)
assert(#hits==before+2)
update.soul_shards(true,false);ReboundAuras:LegacyTick();advance(1)
-- Use the v19 conditions unchanged. The Bridge tick must anticipate them.
advance(6)
local raw=34
function UnitPower(_,id,fraction) assert(id==7 and fraction);return raw end
function UnitPowerMax() return 50 end
local function poll(dt) ReboundAuras:LegacyTick();advance(dt) end
local base=#hits
raw=35;poll(1);assert(#hits==base) -- outside combat
function UnitAffectingCombat() return true end
raw=34;poll(1);assert(#hits==base)
raw=35;poll(.3);assert(#hits==base+1 and hits[#hits].path:find('VoiceShard'))
raw=40;poll(6);assert(#hits==base+1)
raw=50;update.soul_shards(true,true);poll(.4);assert(#hits==base+2)
raw=10;update.soul_shards(true,false);poll(6);assert(not timer and #hits==base+2)
for _,key in ipairs({'immolate','life_tap_buff','eradication'}) do
 local id
 for _,child in ipairs(captured.c) do if child.reboundAura.key==key then id=child.id end end
 local s=regions[id].states[1]
 local start=#hits
 s.active=true;s.show=true;s.expirationTime=now+5.5
 poll(.5);assert(#hits==start)
 poll(.3);assert(#hits==start+1,key)
 s.expirationTime=now+18;poll(13);assert(#hits==start+1 and not timer)
 poll(.3);assert(#hits==start+2)
 advance(4.7);s.active=false;update[key](true,true);poll(1.2)
 assert(#hits==start+2,key..' repeated at expiry')
 s.expirationTime=now+20;s.active=true;update[key](true,false);poll(6)
 assert(not timer)
 s.show=false
end
-- Demonic Power: the early cue works without a target and is not repeated.
advance(6)
for _,child in ipairs(captured.c) do
 if child.reboundAura.key=='sacrifice' then
  local s=regions[child.id].states[1]
  local start=#hits
  UnitCanAttack=no
  s.active=true;s.show=true;s.expirationTime=now+121
  poll(1);assert(#hits==start)
  poll(.5);assert(#hits==start+1 and hits[#hits].path:find('VoiceSacrifice'))
  poll(20);poll(.5);assert(#hits==start+1 and not timer)
  s.expirationTime=now+3600;poll(1)
  s.expirationTime=now+119;poll(0);s.expirationTime=now+3600;advance(1)
  assert(#hits==start+1 and not timer)
 end
end
""")
print('PASS: schema86 compiler, 12 voice files, simulated timing, repeat, cancellation and target switch')
