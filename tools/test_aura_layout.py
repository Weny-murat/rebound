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


lua.execute((ROOT/'addon/ReboundBridge/PlannerData.lua').read_text(encoding='utf-8'))
lua.execute("""
local T=ReboundAuraTemplates
ReboundGroupTools={IsPersonalDefensive=function(_,id)return id==108416 end}
for sid,defs in pairs(ReboundAuraPackages) do
 local p=T:Build(defs)
 local all={[p.d.id]=p.d}
 for _,c in ipairs(p.c) do
  c.parent=p.d.id;all[c.id]=c;table.insert(p.d.controlledChildren,c.id)
 end
 local old=function()end
 local r={growFunc=old,PositionChildren=function()end}
 WeakAuras={GetData=function(id)return all[id]end,GetRegion=function()return r end}
 function GetSpecialization()return 1 end
 function GetSpecializationInfo()return sid end
 for _,top in ipairs({246,252,275}) do
  T:SyncHud({reboundHudTop=top})
  assert(r.growFunc~=old,defs.group.id)
  local slots,shared=T:HudSlots(defs,p.c,top)
  local active,full={},{}
  for i,c in ipairs(p.c) do active[i]={data=c} end
  r.growFunc(full,active)
  for i,c in ipairs(p.c) do
   local v=slots[c.uid]
   if sid==267 and (c.reboundAura.key=='dark_pact' or c.reboundAura.key=='healthstone_cd') then assert(v[1]<-140) end
   local pos={};r.growFunc(pos,{{data=c}})
   local expected=slots[shared[c.uid] or c.uid]
   assert(pos[1][1]==expected[1] and pos[1][2]==expected[2])
   assert(full[i][1]==v[1] and full[i][2]==v[2])
   assert(v[2]+280>136 and v[2]+280+c.height<460,defs.group.id..' '..c.id..' at '..(v[2]+280))
   for j=1,i-1 do
    local d=p.c[j];local w=slots[d.uid]
    assert(math.abs(v[1]-w[1])>=(d.width+c.width)/2 or v[2]>=w[2]+d.height or w[2]>=v[2]+c.height, c.id..' overlaps '..d.id)
   end
  end
 end
 if sid==267 then
  local icons={}
  for _,d in ipairs(p.c) do icons[d.reboundAura.key]={data=d} end
  for _,height in ipairs({768,900,960,1080,1440}) do
   UIParent={GetHeight=function()return height end}
   local top=math.floor(math.min(275,math.max(246,height*.28)))
   T:SyncHud({reboundHudTop=top})
   local a,b={},{}
   r.growFunc(a,{icons.life_tap_buff,icons.immolate,icons.soul_shards,icons.backdraft,icons.havoc_active})
   r.growFunc(b,{icons.eradication,icons.immolate,icons.soul_shards,icons.shadowburn})
   for i=1,4 do assert(a[i][1]==b[i][1] and a[i][2]==b[i][2]) end
   assert(a[1][1]==-18 and a[2][1]==18 and a[1][2]==a[2][2])
   assert(a[3][1]==0 and a[3][2]+26==a[1][2])
   assert(a[1][2]+280+16==math.max(top+12,height/2-136)+24)
   local active,positions={},{}
   for i,d in ipairs(p.c) do active[i]={data=d} end
   r.growFunc(positions,active)
   for i,d in ipairs(p.c) do
    local x,y=positions[i][1],positions[i][2]+280
    assert(y>136 and y+d.height<=height/2-60)
    assert(math.abs(x)-d.width/2>110 or y>=top-80)
    assert(math.abs(x)+d.width/2<150 or y+d.height<=math.max(top+36,height/2-112)-38)
    for j=1,i-1 do
     local other=p.c[j];local w=positions[j]
     assert(math.abs(x-w[1])>=(d.width+other.width)/2 or y>=w[2]+280+other.height or w[2]+280>=y+d.height)
    end
   end
  end
  UIParent=nil
  T:SyncHud(nil)
  local shard=icons.soul_shards.data
  local bar={width=240,height=22,subRegions={},SetRegionHeight=function(self,h)self.height=h end}
  for i=1,#shard.subRegions do
    bar.subRegions[i]={SetTextHeight=function(self,h)self.h=h end}
  end
  WeakAuras.GetRegion=function(id) if id==shard.id then return bar else return r end end
  T:SyncHud({reboundHudTop=268})
  assert(bar.height==10 and shard.height==22 and bar.subRegions[2].h==14)
  local pos={};r.growFunc(pos,{icons.soul_shards,icons.immolate})
  assert(pos[2][2]-pos[1][2]==20)
  WeakAuras.IsOptionsOpen=function()return true end
  T:SyncHud({reboundHudTop=268})
  assert(bar.height==22 and bar.subRegions[2].h==30)
  WeakAuras.IsOptionsOpen=nil
 end
 T:SyncHud(nil);assert(r.growFunc==old)
 p.d.yOffset=333;T:SyncHud({reboundHudTop=246});assert(r.growFunc==old)
end
""")
print('PASS: 36 PvE layouts, stock group guard, stable single icons, full rectangles and undo.')
