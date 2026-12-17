"""Pack all 36 aura manifests; run the installed WA grow adapter when provided."""
from pathlib import Path
import sys
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'build/test_deps'))
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
lua.execute("function GetSpellTexture(id) return tostring(id) end")
for name in ['AuraDefinitions.lua','AuraTemplates.lua']:
    lua.execute((ROOT/'addon/ReboundBridge'/name).read_text(encoding='utf-8'))
if len(sys.argv)>1:
    lua.execute("""
    WeakAuras={IsCorrectVersion=function() return true end,RegisterRegionType=function() end,
      ActivateAuraEnvironment=function() end,LoadFunction=function(code) return assert(loadstring(code))() end}
    function LibStub() return {} end
    function geterrorhandler() return function(err) error(err) end end
    function wipe(t) for k in pairs(t) do t[k]=nil end end
    local original=xpcall
    function xpcall(fn,handler,...) local args={...}; return original(function() return fn(unpack(args)) end,handler) end
    """)
    source=(Path(sys.argv[1])/'RegionTypes/dynamicgroup.lua').read_text(encoding='utf-8-sig')
    if 'WeakAuras.IsLibsOK()' in source:
        # Schema 86 uses a private namespace. Load just the custom grow wrapper.
        a=source.index('  CUSTOM = function(data)')
        b=source.index('\n}\nWeakAuras.GrowFunctions',a)
        lua.execute("""
        Private={ActivateAuraEnvironment=function()end,GetErrorHandlerId=geterrorhandler}
        L={}; XpCall=xpcall
        function WeakAuras.split(text) local t={} for w in text:gmatch('%S+') do t[#t+1]=w end return t end
        """)
        lua.execute('WeakAuras.GrowFunctions={'+source[a:b]+'}')
    else:
        lua.execute(source)
lua.execute("""
local count=0
for _,defs in pairs(ReboundAuraPackages) do
  local p=ReboundAuraTemplates:Build(defs)
  assert(p.d.regionType=='dynamicgroup' and p.d.scale==1 and p.d.yOffset==280)
  assert(p.d.anchorPoint=='BOTTOM' and p.d.selfPoint=='BOTTOM')
  local grow=WeakAuras and WeakAuras.GrowFunctions.CUSTOM(p.d) or assert(loadstring('return '..p.d.customGrow))()
  local baseline={}
  for mode=1,5 do
    local active={}
    for i,d in ipairs(p.c) do
      if mode==5 then table.insert(active,1,{data=d})
      elseif mode==1 or mode==2 and i%2==0 or mode==3 and (i==1 or i==#p.c) then
        active[#active+1]={data=d}
      end
    end
    local pos={}; grow(pos,active)
    assert(#pos==#active)
    local rectangles={}
    for i,r in ipairs(active) do
      local x,y=pos[i][1],pos[i][2]
      if mode==1 then baseline[r.data.id]={x,y} end
      local expected=baseline[r.data.id]
      assert(expected[1]==x and expected[2]==y,r.data.id..' moved')
      assert(y>=0 and y+r.data.height+280<=736,defs.group.id..' exceeds 768px baseline')
      local box={x-r.data.width/2,x+r.data.width/2,y,y+r.data.height}
      for _,b in ipairs(rectangles) do
        assert(box[2]<=b[1] or box[1]>=b[2] or box[4]<=b[3] or box[3]>=b[4],defs.group.id..' overlaps')
      end
      rectangles[#rectangles+1]=box
    end
  end
  -- Changing target, procs or a channel may leave just one child visible.
  for _,d in ipairs(p.c) do
    local pos={};grow(pos,{{data=d}})
    assert(pos[1][1]==baseline[d.id][1] and pos[1][2]==baseline[d.id][2],d.id)
  end
  -- Core mechanics must be closer to resources than any secondary cooldown.
  local active={}; for _,d in ipairs(p.c) do active[#active+1]={data=d} end
  local pos={}; grow(pos,active)
  local coreTop,cdBottom=0,10000
  for i,r in ipairs(active) do
    if r.data.reboundAura.lane=='cooldown' then cdBottom=math.min(cdBottom,pos[i][2])
    elseif defs.class~='HUNTER' or r.data.reboundAura.lane=='core' then coreTop=math.max(coreTop,pos[i][2]+r.data.height) end
  end
  assert(cdBottom>=coreTop,defs.group.id..' cooldown displaced a mechanic')
  if defs.class=='HUNTER' then
    local subset,expected={},{}
    for i,r in ipairs(active) do
      if r.data.reboundAura.lane~='mechanic' or r.data.regionType=='aurabar' then
        subset[#subset+1]=r; expected[#expected+1]=pos[i]
      end
    end
    local simple={};grow(simple,subset)
    for i,pair in ipairs(expected) do assert(simple[i][1]==pair[1] and simple[i][2]==pair[2]) end
  end
  count=count+1
end
assert(count==36)
""")
print('PASS: all 36 layouts, stable full/sparse/empty/reversed/single slots, no overlaps, common anchor and 768px bounds (mock geometry).')

