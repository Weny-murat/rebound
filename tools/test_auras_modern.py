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
function ImportNow(data,children)
 previews=(previews or 0)+1; captured={d=data,c=children}
end
function InCombatLockdown() return combat end
function GetBuildInfo() return '7.3.5','26972' end
function GetSpecialization() return 1 end
function GetSpecializationInfo() return activeSpec end
function UnitClass() return 'name',activeClass end
function GetAddOnMetadata() return '@project-version@' end
""")
lua.execute(source[start:end])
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
 for _,child in ipairs(captured.c) do
  assert(child.parent==captured.d.id and child.internalVersion==86)
  for _,entry in ipairs(child.triggers) do
   if entry.trigger.type=='custom' and entry.trigger.custom_type=='stateupdate' then
    assert(entry.trigger.events:find('COMBAT_LOG_EVENT_UNFILTERED:SPELL_CAST_SUCCESS',1,true))
   end
  end
 end
 -- Preview/cancel leaves saved data intact; simulated completion is detected.
 assert(WeakAurasSaved.displays.Personal==personal and not WeakAurasSaved.displays[defs.group.id])
 WeakAurasSaved.displays[captured.d.id]=captured.d
 for _,child in ipairs(captured.c) do WeakAurasSaved.displays[child.id]=child end
 assert(not ReboundAuras:Review())
end
assert(previews==36 and personal.sentinel)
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
assert(comboStates[''].name:find('Repeated',1,true))
Private.ScanEvents('COMBAT_LOG_EVENT_UNFILTERED',102,'SPELL_DAMAGE',false,'player-guid','player',0,0,'target','target',0,0,100784)
assert(comboStates[''].spellId==100780)
Private.ScanEvents('COMBAT_LOG_EVENT_UNFILTERED',103,'SPELL_CAST_SUCCESS',false,'pet-guid','pet',0,0,'target','target',0,0,100784)
assert(comboStates[''].spellId==100780)
combo(comboStates,'PLAYER_DEAD');assert(not comboStates[''].show)
""")
print('PASS: real schema86 filtered CLEU forwarding; WW successful/repeated casts, ignored damage/pet and reset')
