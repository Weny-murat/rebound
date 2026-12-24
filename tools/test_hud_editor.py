"""Legion 7.3.5 HUD tests. Lua 5.1 mock only, no live addon or personal data."""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "build/test_deps"))
from lupa.lua51 import LuaRuntime

lua = LuaRuntime()
addon = ROOT / "addon/ReboundBridge"
toc = (addon / "ReboundBridge.toc").read_text(encoding="utf8")
assert toc.index("HudFrames.lua") < toc.index("HudEditor.lua")
lua.execute("""
local m={}
for _,method in ipairs({'SetFrameStrata','SetFrameLevel','SetClampedToScreen','SetMovable',
 'SetWordWrap','SetShadowColor','SetShadowOffset','SetJustifyH','SetBackdropBorderColor',
 'SetBackdropColor','SetBackdrop','RegisterForDrag','SetTexture','RegisterForClicks',
 'EnableMouse','EnableMouseWheel','EnableKeyboard','SetAllPoints','Raise','RegisterEvent',
 'SetColorTexture','StartMoving','StopMovingOrSizing','SetPropagateKeyboardInput'}) do
 m[method]=function()end
end
local function check(f)assert(not(f.secure and combat), 'protected operation in combat')end
function m:GetFrameLevel()return 1 end
function m:SetScale(n)self.scale=n end
function m:SetSize(w,h)check(self);assert(w>0 and h>0);self.w=w;self.h=h end
function m:SetHeight(v) assert(v>0);self.h=v end
function m:SetWidth(v) assert(v>0);self.w=v end
function m:SetEnabled(v)self.enabled=v end
function m:SetText(v)self.text=v end
function m:SetVertexColor(r,g,b)assert(r and g and b);self.red=r end
function m:GetWidth()return self.w end
function m:GetHeight()return self.h end
function m:SetScript(k,f)self[k]=f;if k=='OnEvent' then watcher=self end end
function m:Show()check(self);self.visible=true end
function m:Hide()check(self);self.visible=false end
function m:IsShown()return self.visible end
function m:IsVisible()return self.visible and (not self.parent or self.parent:IsVisible()) end
function m:SetShown(v)check(self);self.visible=v end
function m:GetAlpha()return self.alpha end
function m:SetAlpha(a)self.alpha=a end
function m:ClearAllPoints()check(self)end
function m:SetPoint(p,a,b,x,y)
 check(self)
 if type(a)=='number' then x,y=a,b end
 self.x,self.y=x or 0,y or 0
end
function m:GetCenter() return UIParent.w/2+self.x,UIParent.h/2+self.y end
function m:GetStringWidth() return #self.text*6 end
function m:SetFont(_,size)assert(size>0);self.size=size end
function m:SetAttribute(k,v) check(self);self[k]=v end
function m:CreateFontString()return CreateFrame('Font',nil,self)end
function m:CreateTexture()return CreateFrame('Texture',nil,self)end
objects={}
function CreateFrame(kind,name,parent,template)
 local f=setmetatable({kind=kind,parent=parent,visible=true,alpha=1,
  secure=template=='SecureUnitButtonTemplate'},{__index=m})
 if name then assert(not _G[name],name);_G[name]=f end
 objects[#objects+1]=f
 return f
end
function RegisterStateDriver(f,k,v)check(f);assert(k=='visibility');f.driver=v end
UIParent=CreateFrame('Frame');UIParent:SetSize(1280,720)
ReboundUI={Button=function()end,Panel=function()end}
combat=false;spec=267;raw=35
function GetSpecialization()return 3 end
function GetSpellTexture(id)return tostring(id)end
function GetSpecializationInfo()return spec,'Sample' end
function InCombatLockdown()return combat end
function GetCurrentKeyBoardFocus()return typing end
function IsShiftKeyDown()return shift end
function IsControlKeyDown()return ctrl end
function IsInRaid()return false end
function UnitHealthMax()return 2400000 end
function UnitHealth()return 1410000 end
function UnitName()return "Name" end
function UnitClass()return "Warlock","WARLOCK" end
function UnitCanAttack()return false end
function UnitIsPlayer()return true end
function UnitPowerType()return 0 end
function UnitPower(_,k,unscaled)
 if k==7 then return unscaled and raw or math.floor(raw/10) end
 if k==12 then return 2 end
 return 45000
end
function UnitPowerMax(_,k,unscaled)
 if k==7 then return unscaled and 50 or 5 end
 if k==12 then return 6 end
 return 100000
end
function UnitGUID(u)return u end
function UnitIsConnected()return true end
function UnitIsDeadOrGhost()return false end
function SetPortraitTexture(r,u)r.token=u end
function GetRuneCooldown(i)return 90,20,i<3 end
function GetTime()return 100 end
RAID_CLASS_COLORS={WARLOCK={r=.8,g=.4,b=.8}}
PowerBarColor={[0]={r=0,g=0,b=1}}
ReboundLayoutDB={[267]={timers={x=.4}}}
function assertPanel()
 local boxes={}
 for _,b in ipairs(objects) do
  if b.parent==ReboundEditMode and b.kind=='Button' and b.visible then
   local x,y=b.x,-b.y
   assert(x>=0 and y>=0 and x+b.w<=380 and y+b.h<=634,b.text)
   for _,a in ipairs(boxes) do
    assert(a.x+a.w<=x or x+b.w<=a.x or -a.y+a.h<=y or y+b.h<=-a.y,a.text..' / '..b.text)
   end
   boxes[#boxes+1]=b
  end
 end
end
""")
for file in ["AuraDefinitions", "AuraTemplates", "HudFrames", "HudMovers", "HudEditor"]:
    lua.execute((addon / f"{file}.lua").read_text(encoding="utf8"))

lua.execute("""
local h=ReboundHUD
h:Event("PLAYER_ENTERING_WORLD")
assert(not next(h.frames) and not ReboundLayoutDB[267].hud)
h:Open()
assertPanel()
assert(h.selected=='resource' and h.handles.resource.bar.value.text=='3.5 / 5')
for _,key in ipairs(h.order)do
 h.tabs[key]:OnClick()
 assert(h.selected==key)
 assertPanel()
 for i=1,16 do h:Change(i,1);h:Change(i,-1)end
end
h:Action('compact')
h:Close()
assert(not h.draft and not ReboundLayoutDB[267].hud)
h:Open()
local f=h.handles.resource
h:Action('toggle')
h:Action('snap')
f:OnDragStart(); f.x=15;f.y=23;f:OnDragStop()
assert(h.draft.resource.x==16 and h.draft.resource.y==24)
h:Action('center')
h.panel:OnKeyDown('RIGHT')
assert(h.draft.resource.x==1)
typing=true;h.panel:OnKeyDown('RIGHT');typing=nil
assert(h.draft.resource.x==1)
h:Action('undo')
assert(h.draft.resource.x==0)
f:OnMouseWheel(1);ctrl=true;f:OnMouseWheel(1);ctrl=false
assert(h.draft.resource.w==244 and h.draft.resource.h==18)
h:Action('lock')
h:Change(1,1);h:Action('reset');h:Action('compact')
assert(h.draft.resource.w==244 and h.draft.resource.locked)
h:Action('all')
assert(h.draft.target.locked and h.draft.resource.locked)
h:Action('all')
h.tabs.player:OnClick()
h:Change(1,1);h:Action('match')
assert(h.draft.target.w==204 and h.draft.player.w==204 and h.draft.target.x==238)
for _,key in ipairs({'boss','party','raid'}) do h.tabs[key]:OnClick();h:Action('toggle') end
local orig=CreateFrame('Frame')
orig:SetAlpha(.7)
local data=ReboundAuraPackages[267]
local def=data.trackers[1]
local owned=true
WeakAuras={GetRegion=function()return orig end,GetData=function(id)
 return {uid=def.uid,parent=data.group.id,reboundAura={owner=owned and 'Rebound' or 'Personal'}} end}
h:Commit()
assert(ReboundLayoutDB[267].timers.x==.4 and ReboundLayoutDB[267].hud.resource.x==0)
assert(h.frames.player.units[1].type1=='target' and h.frames.target.units[1].type2=='focus')
assert(h.frames.raid.units[40].driver:find('@raid40,exists'))
assert(h.frames.party.units[1].driver:find('nogroup:raid'))
assert(h.frames.party.units[1].token=='player' and h.frames.party.units[5].token=='party4')
assert(h.frames.boss.units[3].token=='boss3')
local r=h.frames.resource
assert(orig.alpha==0 and r.w==244 and r.value.text=='3.5 / 5')
assert(math.abs(r.parts[4].w/r.parts[1].w-.5)<.00001 and not r.parts[5].visible)
owned=false;raw=50;watcher:OnUpdate(.6)
assert(orig.alpha==.7 and r.parts[5].visible and r.parts[1].red==h.colors.Gold[1])
local warlock=h:MatteClass('WARLOCK')
local dh,pala=h:MatteClass('DEMONHUNTER'),h:MatteClass('PALADIN')
assert(dh[3]-dh[1]>.15 and dh[1]-dh[2]>.15 and pala[1]>pala[3])
assert(warlock[2]-dh[2]>.14 and warlock[1]<dh[1])
local playerFill=h.frames.player.units[1].health
-- Mock RegisterStateDriver records the condition but does not show the unit.
h.frames.player.units[1]:Show();watcher:OnUpdate(.1)
assert(playerFill.red==warlock[1])
h:SetMatteFrames(false);watcher:OnUpdate(.1)
assert(playerFill.red==.12+.8*.51 and not h:MatteClass('WARLOCK'))
h:SetMatteFrames(true);watcher:OnUpdate(.1)
assert(playerFill.red==warlock[1] and RAID_CLASS_COLORS.WARLOCK.r==.8)
h.frames.player.units[1]:Hide()
owned=true;raw=0;watcher:OnUpdate(.6)
assert(orig.alpha==0 and not r.parts[1].visible)
assert(r.slots[5].visible and not r.slots[6].visible)
h:Open();h:Action('toggle')
local normal=h.Apply
h.Apply=function(self,candidate)
 normal(self,candidate)
 if candidate then error('simulated apply failure') end
end
h:Commit()
assert(h.draft and h.active.resource.enabled and ReboundLayoutDB[267].hud.resource.enabled)
assert(r.alpha==0 and h.canvas.visible)
h.Apply=normal;h:Close()
assert(r.alpha==1 and not h.canvas.visible and r.visible)
h:Open();h:Action('reset');h.handles.resource:OnDragStart()
combat=true;h:Event('PLAYER_REGEN_DISABLED')
assert(not h.draft and not h.drag and ReboundLayoutDB[267].hud.resource.enabled)
h:Open();assert(not h.draft)
spec=269;h:Event('PLAYER_SPECIALIZATION_CHANGED','player')
assert(h.pending and h.id==267)
combat=false;h:Event('PLAYER_REGEN_ENABLED')
assert(h.id==269 and not r.visible and orig.alpha==.7)
h:Open();h:Action('toggle');h:Commit()
assert(r.kind==12 and r.parts[2].visible and not r.parts[3].visible)
spec=251;h:Event('PLAYER_SPECIALIZATION_CHANGED','player')
h:Open();h:Action('toggle');h:Commit()
assert(r.kind==5 and r.value.text=='2 / 6' and r.parts[3].w==r.parts[1].w/2)
spec=267;h:Event('PLAYER_SPECIALIZATION_CHANGED','player')
assert(r.visible and r.w==244 and r.x==0)
h:Open();h.tabs.party:OnClick()
assert(h.panel.x==-12 and h.handles.party.visible and not h.handles.raid.visible)
h.tabs.raid:OnClick()
assert(h.handles.raid.visible and not h.handles.party.visible)
h:Close()
h:Open();h:Action('toggle');h:Commit()
assert(not r.visible and orig.alpha==.7)
h:Open();h:Action('toggle');h.panel:OnKeyDown('ESCAPE')
assert(not r.visible and not h.draft)
-- A new display can be narrower than the saved raid grid. Never rewrite on load.
local raid=ReboundLayoutDB[267].hud.raid
raid.w,raid.h,raid.x=240,95,-100
UIParent:SetSize(900,600)
h:Event('DISPLAY_SIZE_CHANGED')
assert(h.frames.raid.w<=896 and h.frames.raid.h<=596 and raid.w==240 and raid.h==95)
-- The independent class bar may mask recognized art, never permanent settings.
local n=CreateFrame('Frame');n:SetAlpha(.77)
NDui={};oUF_Player={ClassPower={n}}
h:Open();h:Action('toggle');h:Commit()
assert(n.alpha==0)
h:Open();h:Change(11,1);h:Commit()
assert(n.alpha==.77 and r.kind==0 and not r.slots[1].visible)
""")
print("PASS: Edit Mode, 9 previews, control bounds, locks, drag, snap, undo, secure unit mapping, combat, specs, shards, Chi, runes and WA restore (Lua mocks).")

lua.execute((addon / "GroupTools.lua").read_text(encoding="utf8").split("-- Legion 7.3.5.")[0])
lua.execute("""
local h=ReboundHUD
local api=ReboundAuraTemplates
UIParent:SetSize(1366,768)
h.snap=false
ReboundLayoutDB={}
local pack=api:Build(ReboundAuraPackages[267])
local source={[pack.d.id]=pack.d}
local region=CreateFrame('Frame')
region.growFunc=function()end
local original=region.growFunc
function region:PositionChildren()self.redrawn=true end
for _,d in ipairs(pack.c) do
 source[d.id]=d;d.parent=pack.d.id
 table.insert(pack.d.controlledChildren,d.id)
end
WeakAuras={GetRegion=function(id)if id==pack.d.id then return region end end,
 GetData=function(id)return source[id]end}
local key='wa:'..pack.c[2].uid
local other='wa:'..pack.c[3].uid
h:Open(true)
assert(h.mapping and region.alpha==0 and h.items[key].live and h.items[key].label=='Immolate')
assert(#h.keys==12+#pack.c and h.items.timers and not h.items.advice and h.items.groupCD)
h.mapPanel.tabs.Auras:OnClick()
assert(#h.filtered==#pack.c)
h.mapPanel.rows[2]:OnClick();assert(h.selected==key)
local f=h.handles[key]
f:OnDragStart();f.x=112;f.y=88;f:OnDragStop()
h:Action('lock')
local g=h.handles[other]
g:OnDragStart();g.x=112;g.y=88;g:OnDragStop()
assert(h.hits[key] and h.hits[other])
h:Action('lock');h:Action('separate')
assert(h.hits[key] and h.draft[key].x==112)
h:Action('lock');h:Action('separate')
assert(not h.hits[key] and h.draft[key].x==112 and h.draft[key].y==88)
h:Action('undo');assert(h.hits[key])
h:Action('separate')
local timer=h.handles.timers
timer:OnMouseWheel(1);timer:OnDragStart();timer.x=300;timer.y=112;timer:OnDragStop()
h:MapMode(false);assert(region.alpha==1 and not timer.visible)
h:MapMode(true)
h:Commit()
local db=ReboundLayoutDB[267]
assert(region.alpha==1 and region.growFunc~=original and db.watch[pack.c[2].uid].locked)
assert(not db.hud[key] and db.timers.size==105)
local t=ReboundLayout:MapTool('timers')
assert(math.abs(t.x-300)<.01 and math.abs(t.y-112)<.01)
local pos={}
region.growFunc(pos,{{data=pack.c[2]}})
assert(pos[1][1]==112 and pos[1][2]==88+384-280-pack.c[2].height/2)
assert(pack.c[2].xOffset==0 and pack.c[2].yOffset==0)
h:Open(true)
assert(h.draft[key].locked and h.draft[key].x==112)
local a,b
for _,k in ipairs(h.keys)do
 if h.items[k].kind=='Player buff' then if not a then a=k else b=k end end
end
local ox,oy=h.draft[b].x,h.draft[b].y
local buff=h.handles[a]
shift=true;buff:OnDragStart();buff.x=buff.x+8;buff:OnDragStop();shift=false
assert(h.draft[b].x==ox+8 and h.draft[b].y==oy)
h:Action('undo')
assert(h.draft[b].x==ox and h.draft[a].x==buff.x)
h:Close()
pack.d.xOffset=42;api:SyncHud(nil);assert(region.growFunc==original)
WeakAuras=nil
local total=0
for id,defs in pairs(ReboundAuraPackages) do
 spec=id;h:Open(true)
 assert(#h.keys==12+#api:Build(defs).c)
 h:Action('compact');h:Action('separate')
 local list,_,n=h:Collisions()
 assert(n==0,defs.group.id..' overlaps '..n)
 for _,r in ipairs(list)do
  assert(math.abs(r.x)+r.w/2<=683 and math.abs(r.y)+r.h/2<=384)
 end
 h:Close();total=total+1
end
assert(total==36)
""")
print("PASS: unified mover, WA grow and restore, timer coordinates, locks, undo and compact separation for all 36 specs (Lua mocks).")
