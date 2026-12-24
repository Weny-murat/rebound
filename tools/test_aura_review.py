"""Empty-group review policy on both supported schemas; mocked APIs, no game access."""
from pathlib import Path
import sys
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'build/test_deps'))
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
lua.execute("""
function InCombatLockdown() return false end
function GetBuildInfo() return '7.3.5','26972' end
function GetSpecialization() return 3 end
function GetSpecializationInfo() return 267 end
function UnitClass() return 'Warlock','WARLOCK' end
function GetAddOnMetadata() return '2.16.3' end
function GetSpellTexture(id) return id end
function CreateFrame() return {RegisterEvent=function()end,SetScript=function(_,_,cb) combatStart=cb end} end
C_Timer={After=function(delay,fn) assert(delay==1.5);sample=fn end}
function time() return 123 end
schema=86;imports=0
WeakAurasSaved={displays={}}
WeakAuras={regionTypes={icon={},aurabar={},dynamicgroup={}},
 InternalVersion=function() return schema end,IsLegion=function() return true end,
 IsLoginFinished=function() return true end,PreAdd=function() end,
 OpenOptions=function() error('Review must not open options') end,
 IsOptionsOpen=function() return false end,LoadOptions=function() return true end,
 GetData=function(id) return WeakAurasSaved.displays[id] end,
 Import=function() imports=imports+1 end}
function WeakAuras.GetDataByUID(uid)
 for _,d in pairs(WeakAurasSaved.displays) do if d.uid==uid then return d end end
end
""")
for name in ['AuraDefinitions.lua','AuraTemplates.lua','Auras.lua']:
 lua.execute((ROOT/'addon/ReboundBridge'/name).read_text(encoding='utf-8'))
lua.execute("""
local group=ReboundAuraTemplates:Build().d
group.reboundAura.compatibility=86
group.personalSetting='preserve'
WeakAurasSaved.displays[group.id]=group
local ok,message,repair=ReboundAuras:Review()
assert(not ok and not repair and message:find('Automatic repair is unavailable'))
local opened=ReboundAuras:OpenImport(267)
assert(not opened and imports==0 and group.personalSetting=='preserve')
schema=26
ok,message,repair=ReboundAuras:Review()
assert(ok and repair==group and message:find('Complete WA import'))
assert(imports==0 and WeakAurasSaved.displays[group.id]==group)
local defs=ReboundAuraPackages[253]
local p=ReboundAuraTemplates:Build(defs)
WeakAurasSaved.displays[p.d.id]=p.d
local focus=p.c[1].id
local kill='Rebound / Hunter / Beast Mastery / Kill Command CD'
WeakAuras.loaded={[focus]=true,[kill]=true}
WeakAuras.IsTriggerActive=function(id)return id==focus end
local region={IsVisible=function()return true end,GetEffectiveAlpha=function()return 1 end}
WeakAuras.GetRegion=function()return region end
local report=ReboundAuras:RuntimeStatus(defs)
assert(report:find('Focus visible') and report:find('Kill Command CD inactive') and report:find('Dire Beast CD not loaded'))
function GetSpecializationInfo()return 253 end
combatStart();sample();assert(not ReboundPlannerDB)
function InCombatLockdown()return true end
combatStart();sample()
assert(ReboundPlannerDB.auraCombat[253].status==report and ReboundPlannerDB.auraCombat[253].version==16)
UIParent={GetEffectiveScale=function()return 1 end,GetWidth=function()return 1024 end,GetHeight=function()return 768 end}
region.GetEffectiveScale=UIParent.GetEffectiveScale
region.GetLeft=function()return 1025 end
region.GetRight=function()return 1100 end
region.GetTop=function()return 300 end
assert(ReboundAuras:RuntimeStatus(defs):find('Focus off screen'))
region.GetEffectiveAlpha=function()return 0 end
assert(ReboundAuras:RuntimeStatus(defs):find('Focus hidden'))
WeakAuras.IsPaused=function()return true end
assert(ReboundAuras:RuntimeStatus(defs):find('paused'))
schema=86
function InCombatLockdown() return false end
WeakAuras.IsPaused=function()return false end
local tested=0
for spec,pack in pairs(ReboundAuraPackages) do
  function GetSpecialization() return pack.specIndex end
  function GetSpecializationInfo() return spec end
  function UnitClass() return pack.class,pack.class end
  local saved={}
  WeakAurasSaved.displays=saved
  local payload=ReboundAuraTemplates:Build(pack)
  local group=payload.d
  local old=pack.class=='HUNTER' and 13 or 15
  local function install(child)
    child.internalVersion=86;child.version=old;child.reboundAura.version=old;child.reboundAura.compatibility=86
    saved[child.id]=child
    if child~=group then
      child.parent=group.id
      table.insert(group.controlledChildren,child.id)
    end
  end
  install(group)
  local extra
  for i,item in ipairs(pack.trackers) do
    install(payload.c[i])
    if item.pairedCast then
      local cd=item.recharge
      extra={uid=cd.uid,id=cd.id,regionType='icon',reboundAura={owner='Rebound',key=cd.key}}
      install(extra)
      tested=tested+1
    end
  end
  if extra then
    local allowed,_,_,target=ReboundAuras:Review()
    assert(allowed and target==group and saved[extra.id]==extra)
    extra.reboundAura.owner='Personal'
    assert(not pcall(ReboundAuras.Review,ReboundAuras))
    assert(saved[extra.id]==extra and imports==0)
  end
end
assert(tested==25)
""")
print('PASS: schema86 empty-group review blocks unsupported repair without mutation; schema26 repair remains available (mocks).')
