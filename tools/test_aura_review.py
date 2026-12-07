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
""")
print('PASS: schema86 empty-group review blocks unsupported repair without mutation; schema26 repair remains available (mocks).')
