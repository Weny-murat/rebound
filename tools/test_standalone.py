"""No client or personal data. Exercise the shipped native providers with Lua 5.1."""
from pathlib import Path
import runpy
from xml.etree import ElementTree

root=Path(__file__).resolve().parents[1]
addon=root/'addon/ReboundBridge'
toc=(addon/'ReboundBridge.toc').read_text()
assert toc.index('NativeBars.lua') < toc.index('LearningGuide.lua')
bindings=ElementTree.parse(addon/'Bindings.xml').getroot()
for i in range(1,13):
    assert any(x.attrib['name']==f'CLICK ReboundUtilityButton{i}:LeftButton' for x in bindings)

lua=runpy.run_path(str(root/'tools/test_hud_editor.py'))['lua']
lua.execute("""
spec=267;combat=false;ReboundLayoutDB={};ReboundSettings={};ElvUI=nil
local m=getmetatable(UIParent).__index
function m:GetScale()return self.scale or 1 end
function m:GetEffectiveScale()return self:GetScale()*(self.parent and self.parent:GetEffectiveScale() or 1)end
function m:GetParent()return self.parent end
function m:SetParent(f)assert(not combat);self.parent=f end
function m:HookScript(name,fn)assert(not self[name]);self[name]=fn end
function m:GetPoint()return 'CENTER',UIParent,'CENTER',self.x or 0,self.y or 0 end
function m:GetNumPoints()return 1 end
for _,k in ipairs({'SetTexCoord','SetHighlightTexture','UnregisterEvent','SetTextColor','SetCooldown'})do
 m[k]=function()end
end
function ReboundUI:NewButton(p)return CreateFrame('Button',nil,p)end
local saved={}
ReboundGuide={GetState=function()return saved end}
function GetActionTexture(i)return i end
function GetActionCount()return 0 end
function GetActionCharges()end
function GetActionCooldown()return 0,0,1 end
function GetCurrentBindingSet()return 1 end
page=1
function GetActionBarPage()return page end
-- FrameXML uses the immediate parent's actionpage or falls back to main.
function ActionButton_CalculateAction(b)
 return b.index+12*((b:GetParent().actionpage or GetActionBarPage())-1)
end
function ActionButton_UpdateAction(b)
 assert(not combat);b.action=ActionButton_CalculateAction(b)
end
function hooksecurefunc(obj,method,fn)
 local previous=obj[method]
 obj[method]=function(self,...)previous(self,...);fn(self,...)end
end
function IsUsableAction()return true end
function IsAltKeyDown()return false end
function GetBindingKey()end
function ClearOverrideBindings()assert(not combat)end
function UnregisterStateDriver()assert(not combat)end
keys={Q="STRAFELEFT"}
function GetBindingAction(k)return keys[k] or '' end
function SetBinding(k,c)assert(not combat);keys[k]=c;return true end
function SaveBindings()return true end
function GetSpellInfo(id)return tostring(id),nil,id end
function UnitBuff(_,i) if i==1 then return 'A',nil,88,2,nil,10,107,'player',nil,nil,208052 end end
function UnitCastingInfo(u)if u=='player' then return 'Bolt',nil,nil,1,99000,101000,nil,2,false end end
function UnitChannelInfo()end
function m:GetObjectType()return self.kind end
function m:GetRegions()return self.art end
function m:EnableMouse(on)self.mouse=on end
function m:IsMouseEnabled()return self.mouse end
MICRO_BUTTONS={'CharacterMicroButton','MainMenuMicroButton'}
for _,name in ipairs({'MainMenuBar','MainMenuBarArtFrame','MainMenuBarBackpackButton',
    'CharacterBag0Slot','CharacterMicroButton','MainMenuMicroButton','ActionBarUpButton',
    'ActionBarDownButton','MainMenuExpBar','ReputationWatchBar','PlayerFrame','TargetFrame','FocusFrame'}) do
 local f=CreateFrame('Frame',name,UIParent);f:SetSize(36,36);f:SetPoint('CENTER',88,50)
end
MainMenuBar.mouse=true
TargetFrame.auraRows=2;FocusFrame.auraRows=0
CreateFrame('Frame','TargetFrameSpellBar',TargetFrame)
CreateFrame('Frame','FocusFrameSpellBar',FocusFrame)
CreateFrame('Button','TargetFrameToT',TargetFrame):EnableMouse(true)
MainMenuBarArtFrame.art=MainMenuBarArtFrame:CreateTexture()
MainMenuBarLeftEndCap=MainMenuBar:CreateTexture()
MainMenuBarLeftEndCap:SetAlpha(.65)
MainMenuExpBar:SetSize(1024,12);ReputationWatchBar:SetSize(1024,14)
for bar,n in ipairs({'ActionButton','MultiBarBottomRightButton','MultiBarBottomLeftButton','MultiBarLeftButton','MultiBarRightButton'})do
 local p=UIParent
 if bar>1 then
  p=CreateFrame('Frame',n..'Parent',UIParent)
  p.actionpage=({1,5,6,4,3})[bar]
 end
 for i=1,12 do
  local f=CreateFrame('Button',n..i,p)
  f.index=i;f.action=i;f:SetSize(36,36);f:SetPoint('CENTER',27,52)
 end
end
CreateFrame('Frame','PetActionBarFrame',UIParent):EnableMouse(true)
for _,name in ipairs({'ExtraActionBarFrame','ZoneAbilityFrame'})do
 local f=CreateFrame('Frame',name,UIParent)
 f:SetSize(52,52);f:SetPoint('CENTER',0,-200);f.secure=true
end
ZoneAbilityFrame:Hide()
SlidingActionBarTexture0=PetActionBarFrame:CreateTexture()
for i=1,10 do
 local b=CreateFrame('Button','PetActionButton'..i,PetActionBarFrame)
 b:SetSize(30,30);b:SetPoint('CENTER',i*34,70)
end
""")
for name in ('NativeBars','Trackers','Matte'):
    lua.execute((addon/f'{name}.lua').read_text(encoding='utf8'))
    if name=='Trackers':
        lua.execute('trackerEvents=watcher')
lua.execute("""
local B,H,T=ReboundBars,ReboundHUD,ReboundTrackers
assert(not ElvUI)
B:Set(true)
assert(ExtraActionBarFrame.x>=230 and ZoneAbilityFrame.x>=ExtraActionBarFrame.x+68)
assert(ExtraActionBarFrame.ignoreFramePositionManager and not ZoneAbilityFrame:IsShown())
combat=true
B.events:OnEvent('UPDATE_EXTRA_ACTIONBAR')
assert(B.pending)
combat=false
B.events:OnEvent('PLAYER_REGEN_ENABLED')
assert(not B.pending)
assert(MainMenuBarLeftEndCap.alpha==0 and MainMenuBarArtFrame.art.alpha==0)
assert(not MainMenuBar.mouse and MainMenuBarArtFrame:IsVisible())
assert(MainMenuExpBar.scale<.5 and MainMenuExpBar.y<ReputationWatchBar.y)
assert(MainMenuBarBackpackButton.x<0 and CharacterMicroButton.x<MainMenuBarBackpackButton.x)
assert(B.running and B:Slot(2,1)==49 and B:Slot(3,1)==61 and B:Slot(6,12)==24)
assert(B:Button(6,1).action==13 and B:Button(6,12).action==24)
assert(B:Button(2,1):GetParent():GetParent()==B.groups.mainBars)
for p=1,6 do
 page=p
 local visible={}
 for bar=1,6 do
  for i=1,12 do
   local b=B:Button(bar,i)
   if bar==1 then ActionButton_UpdateAction(b) end
   local actual=bar==6 and b.action or ActionButton_CalculateAction(b)
   assert(actual==B:Slot(bar,i) and b.action==actual)
   local hidden=bar>1 and b:GetParent().driver:find('[bar:'..p..']',1,true)
   if hidden then assert(actual==B:Slot(1,i))
   else assert(not visible[actual]);visible[actual]=true end
  end
 end
 if p==1 then for i=1,72 do assert(visible[i]) end end
end
page=1
for i=1,12 do ActionButton_UpdateAction(B:Button(1,i)) end
assert(SlidingActionBarTexture0.alpha==0 and not PetActionBarFrame.mouse)
for i=1,10 do
 local b=_G['PetActionButton'..i]
 assert(b:GetParent()==PetActionBarFrame and not B.byButton[b])
 assert(math.abs(b.x*b.scale-(1.5+B.groups.petBar.w/10*(i-1)))<.01)
end
assert(B:Button(1,1):GetParent()==UIParent)
B:Bind()
local pad=B.pads[B:Button(6,3)]
pad:OnEnter();B.panel:OnKeyDown('Q');assert(not B.binding.keys.Q)
B.panel:OnKeyDown('Q');assert(keys.Q=='STRAFELEFT')
B.panel:OnKeyDown('ESCAPE');assert(not B.binding and keys.Q=='STRAFELEFT')
B:Bind();pad:OnEnter();B.panel:OnKeyDown('R');B.save:OnClick()
assert(keys.R=='CLICK ReboundUtilityButton3:LeftButton' and B:Index(keys.R)==3)
B:Bind();pad:OnEnter();B.panel:OnKeyDown('G')
combat=true;B.events:OnEvent('PLAYER_REGEN_DISABLED');assert(not B.binding and not keys.G)
combat=false;B.events:OnEvent('PLAYER_REGEN_ENABLED')
local s=B:Capture();B:Set(false)
assert(ExtraActionBarFrame.x==0 and ExtraActionBarFrame.y==-200 and not ExtraActionBarFrame.ignoreFramePositionManager)
assert(ZoneAbilityFrame.x==0 and not ZoneAbilityFrame:IsShown())
assert(MainMenuBarLeftEndCap.alpha==.65 and MainMenuBarArtFrame.art.alpha==1 and MainMenuBar.mouse)
assert(MainMenuExpBar.scale==1 and MainMenuExpBar.x==88 and MainMenuBarBackpackButton.x==88)
assert(not B.running and B:Button(2,1):GetParent()==MultiBarBottomRightButtonParent and B:Button(2,1).x==27)
assert(PetActionButton10.x==340 and PetActionButton10.scale==1 and SlidingActionBarTexture0.alpha==1 and PetActionBarFrame.mouse)
B:Restore(s);assert(B.running)
-- Reproduce the 7.3.5 spellbar parent lookup and the BM layout from the client.
local oldClass,oldPower=UnitClass,UnitPowerType
function UnitClass()return "Hunter","HUNTER" end
function UnitPowerType()return 2 end
PowerBarColor[2]={r=1,g=.8,b=.2}
spec=253;UIParent:SetSize(1920,1080)
H:Event('PLAYER_SPECIALIZATION_CHANGED','player')
H:Open(true);H:Action('compact')
local d=H.draft
assert(d.petBar.enabled and H.items.petBar and d.petBar.w==280)
-- User moved Main above Extra. Keep all ten pet commands outside both.
local db=ReboundLayoutDB[253] or {}
ReboundLayoutDB[253]=db
db.mainBars={x=968/1920,y=270/1080};db.extraBars={x=967/1920,y=164/1080}
local pet=ReboundLayout:MapTool('petBar')
assert(pet.x-pet.w/2>7+192 and pet.x+pet.w/2<d.sideBar.x-d.sideBar.w/2)
db.mainBars=nil;db.extraBars=nil
local defs=ReboundAuraPackages[253]
local focus=defs.trackers[1]
assert(focus.powerType==2 and not H:InScene('wa:'..focus.uid))
local wa=CreateFrame('Frame',nil,UIParent)
local options=false
WeakAuras={GetRegion=function(id)if id==focus.id then return wa end end,
 GetData=function(id) if id==focus.id then return {uid=focus.uid,parent=defs.group.id,reboundAura={owner='Rebound'}} end end,
 IsOptionsOpen=function()return options end}
assert(not H.items.advice and H.items['wa:'..ReboundAuraTemplates:Build(ReboundAuraPackages[253]).c[1].uid])
assert(select(3,H:Collisions())==0 and d.buffs.x+d.buffs.w/2<=560)
local py,ty=d.playerCast.y,d.targetCast.y
d.playerCast.y,d.targetCast.y=-175,-167
assert(select(3,H:Collisions())==1 and select(2,H:Collisions()).targetCast=='targettarget')
d.playerCast.y,d.targetCast.y=py,ty
-- Existing custom positions must be left alone until Separate is requested.
local bx,by,ix,iy=d.buffs.x,d.buffs.y,d.internalCD.x,d.internalCD.y
d.buffs.x,d.buffs.y,d.internalCD.x,d.internalCD.y=752,443,822,328
local _,hits=H:Collisions()
assert(hits.buffs=='minimap' and hits.internalCD and hits.objectives=='internalCD')
d.buffs.locked=true;H:Action('separate')
assert(d.buffs.x==752 and d.buffs.y==443 and select(3,H:Collisions())==1)
d.buffs.locked=false;H:Action('separate')
assert(select(3,H:Collisions())==0)
d.buffs.x,d.buffs.y,d.internalCD.x,d.internalCD.y=bx,by,ix,iy
H:Commit()
assert(TargetFrameSpellBar:GetParent().auraRows>0 and FocusFrameSpellBar:GetParent().auraRows==0)
assert(TargetFrameToT:GetParent()==TargetFrame and not TargetFrameSpellBar:IsVisible())
-- Emulate the secure visibility driver for existing player and pet units.
H.frames.player.units[1]:Show();H.frames.pet.units[1]:Show();H:Apply()
assert(wa.alpha==0 and H.frames.resource.visible and not H.frames.player.units[1].power.visible)
assert(H.frames.player.units[1].health.h==38 and H.frames.pet.units[1].power.visible)
wa:SetAlpha(.75);assert(wa.alpha==0)
options=true;H:Apply();wa:SetAlpha(.75);assert(wa.alpha==0)
options=false;H:Apply();assert(wa.alpha==0)
H:Open(true);H.draft.resource.enabled=false;H:Commit()
assert(wa.alpha==0 and H.frames.player.units[1].power.visible)
H:Open(true);H.draft.player.power=0;H:Commit()
assert(wa.alpha==.75)
H:Open(true);H.draft.player.power=3;H:Commit()
assert(wa.alpha==0)
H:Open(true);H.draft.resource.enabled=true;H:Commit()
assert(wa.alpha==0 and not H.frames.player.units[1].power.visible)
WeakAuras=nil
H:Open(true)
H.draft.target.enabled=false;H.draft.focus.enabled=false
H:Commit()
assert(TargetFrame:IsVisible() and FocusFrame:IsVisible() and not TargetFrameToT.mouse)
assert(TargetFrameSpellBar.alpha==0 and FocusFrameSpellBar.alpha==0)
TargetFrameSpellBar:SetAlpha(1);TargetFrameSpellBar:OnShow();assert(TargetFrameSpellBar.alpha==0)
H:Open(true);H:Action('stock');H:Commit()
assert(TargetFrameSpellBar.alpha==1 and FocusFrameSpellBar.alpha==1 and TargetFrameToT.mouse)
for _,wh in ipairs({{1280,720},{1366,768},{1600,900}}) do
 UIParent:SetSize(wh[1],wh[2])
 H:Open(true);H:Action('compact')
 local _,hits=H:Collisions()
 assert(not hits.buffs and not hits.internalCD and not hits.timers and not hits.petBar)
 H:Action('separate');assert(select(3,H:Collisions())==0);H:Close()
end
UnitClass,UnitPowerType=oldClass,oldPower
spec=267;UIParent:SetSize(1366,768)
-- 0.65.0 saved a false by default, including compact users seeing both sets.
ReboundLayoutDB[267].hud={player={enabled=true,hideStock=false},target={enabled=true}}
H:Event('PLAYER_ENTERING_WORLD')
assert(not PlayerFrame:IsVisible() and not TargetFrame:IsVisible() and FocusFrame:IsVisible())
H:Open(true);H:Action('stock');H:Commit()
H:Event('PLAYER_ENTERING_WORLD')
assert(PlayerFrame:IsVisible() and TargetFrame:IsVisible())
H:Open(true);H:Action('stock');H:Commit()
assert(not PlayerFrame:IsVisible() and not TargetFrame:IsVisible())
H:Open(true);H:Action('compact')
assert(not H.draft.raidList.enabled and H.draft.buffs.enabled and H.draft.internalCD.enabled)
assert(H.draft.mainBars.enabled and not H.items.ElvUF_PlayerMover)
H:Action('separate')
assert(select(3,H:Collisions())==0)
H:SelectTool('raidList');assert(H.scene=='Raid');H:Action('toggle')
H:Commit()
assert(ReboundLayout:Enabled('raidList'))
T:Observe('SPELL_AURA_APPLIED','other',208052,98);assert(not T.expires[208052])
T:Observe('SPELL_AURA_APPLIED','player',208052,99)
T:Observe('SPELL_AURA_REFRESH','player',208052,100);assert(T.expires[208052]==129)
trackerEvents:OnUpdate(.1)
assert(T.roots.playerCast.rows[1].name.text=='Bolt')
assert(T.roots.buffs.rows[1].count.text==2 and T.roots.internalCD.rows[1].time.text=='29.0')
do
 local clock,cast,chan=GetTime,UnitCastingInfo,UnitChannelInfo
 local now=100
 function GetTime()return now end
 local row=T.roots.playerCast.rows[1]
 local mid=row.fill.w
 now=100.008;trackerEvents:OnUpdate(.008)
 assert(row.fill.w>mid)
 function UnitCastingInfo()end
 function UnitChannelInfo(u)if u=='player' then return 'Drain',nil,nil,2,99000,101000,nil,true,198590 end end
 trackerEvents:OnEvent('UNIT_SPELLCAST_CHANNEL_START','player')
 trackerEvents:OnUpdate(.008)
 assert(row.blocked and row.name.text=='Drain' and row.fill.w<mid)
 assert(#row.marks==5 and row.marks[5].visible)
 local last=row.fill.w
 now=100.016;trackerEvents:OnUpdate(.008);assert(row.fill.w<last)
 UnitChannelInfo=chan
 trackerEvents:OnEvent('UNIT_SPELLCAST_CHANNEL_STOP','player')
 trackerEvents:OnUpdate(.008);assert(not row.visible)
 GetTime,UnitCastingInfo=clock,cast
 local target=H.frames.target.units[1]
 target:Show()
 local previous=UnitDebuff
 function UnitDebuff(u,i)
  assert(u=='target')
  if i<10 then return 'Other',nil,i,1,nil,0,0,'party2' end
  if i==10 then return 'Own',nil,22,3,nil,12,107,'player' end
  if i==11 then return 'Pet',nil,23,2,nil,12,105,'pet' end
 end
 combat=true
 H:Event('UNIT_AURA','target')
 for _,obj in ipairs(objects) do if obj.OnUpdate and obj.OnEvent and obj~=trackerEvents then obj:OnUpdate(.1) end end
 local cells=target.debuffs
 assert(target.used==8 and cells[1].count.text==3 and cells[1].time.text==7)
 assert(cells[2].count.text==2 and cells[3].time.text=='')
 H:Event('PLAYER_TARGET_CHANGED')
 for _,cell in ipairs(cells) do assert(not cell.visible) end
 UnitDebuff=previous;combat=false
end
T:Configure('208052 0');T:Observe('SPELL_AURA_APPLIED','player',208052,120)
assert(not T.expires[208052])
local bars={}
function bars:RegisterBarStyle(k,data)self.k=k;self.style=data end
BigWigs={GetPlugin=function()return bars end}
assert(ReboundMatte:Register() and bars.k=='ReboundMatte' and bars.style.apiVersion==1)
local f,b={},{}
function f:GetStatusBarColor()return .9,.2,.1,1 end
function f:SetStatusBarColor(r)self.r=r end
function b:GetVertexColor()return 1,1,1,1 end
function b:SetVertexColor(r)self.r=r end
local bar={candyBarBar=f,candyBarBackground=b}
bars.style.ApplyStyle(bar);assert(f.r<.8 and b.r==.14)
bars.style.BarStopped(bar);assert(f.r==.9 and b.r==1)
-- Match the 1080p warlock screenshot, including hidden BigWigs anchors.
UIParent:SetSize(1920,1080);ReboundLayoutDB[267]={}
local function box(name,x,y,w,h)
 local r=CreateFrame('Frame',name,UIParent);r:SetSize(w,h)
 r:SetPoint('CENTER',UIParent,'CENTER',x,y);return r
end
local normal=box('BigWigsAnchor',0,-120,220,16)
local urgent=box('BigWigsEmphasizeAnchor',0,246,320,22)
normal:Hide();urgent:Hide()
local meter=box('DetailsBaseFrame1',664,-420,312,140)
bars.db={profile={growup=true}}
H:Event('PLAYER_ENTERING_WORLD')
assert(normal.y==-120)
H:Open(true);H:Action('compact')
local _,hits,num=H:Collisions()
assert(num==0,'Warlock overlaps '..num)
assert(H.handles.bwNormal.visible and H.handles.bwUrgent.visible and H.reserved.details1.visible)
assert(H.draft.sideBar.y-H.draft.sideBar.h/2>meter.y+meter.h/2+24)
assert(H.draft.playerCast.y==-118 and not hits.resource and normal.y==-120)
H:Commit()
assert(normal.y==76 and normal.x==-316 and not bars.db.profile.BigWigsAnchor_x)
assert(urgent.y==246 and meter.y==-420)
-- A manually positioned BigWigs stack stays fixed even with no running bars.
bars.db.profile.BigWigsAnchor_x=850
normal:SetPoint('CENTER',UIParent,'CENTER',0,-120);T:Refresh()
assert(normal.y==-120)
H:Open(true)
local _,blocked=H:Collisions()
assert(blocked.resource=='bwNormal' and blocked.playerCast=='bwNormal')
H:Action('separate');assert(select(3,H:Collisions())==0 and normal.y==-120)
H:Close()
bars.db.profile.BigWigsAnchor_x=nil;T:Refresh()
assert(normal.y==76)
-- Check menu filters, cached row relayout, mirrored origins, undo and per-spec save.
H:Open(true);H:SelectTool('mainBars')
assert(H.filter=='Bars' and #H.filtered==5)
H:SelectTool('buffs')
assert(H.mapPanel.corner.visible and H.draft.buffs.corner=='TOPLEFT')
H.mapPanel.corner:OnClick();assert(H.draft.buffs.corner=='TOPRIGHT')
H.mapPanel.flow:OnClick();assert(H.draft.buffs.flow=='Vertical')
H:Action('undo');assert(H.draft.buffs.flow=='Across')
H:SelectTool('internalCD');H:Action('corner');H:Action('corner')
H:Action('flow')
assert(H.draft.internalCD.w==396 and H.draft.internalCD.h==61 and H.draft.internalCD.corner=='BOTTOMRIGHT')
H:Action('separate');H:Commit()
assert(ReboundLayoutDB[267].buffs.corner=='TOPRIGHT' and ReboundLayoutDB[267].internalCD.flow=='Across')
assert(ReboundLayoutDB[253].buffs.corner==nil)
local list={}
for i=1,20 do list[i]={expires=101+i,icon=i,count=i} end
T.buffs=list;T.expires={[240447]=103,[207472]=106,[208052]=109}
trackerEvents:OnUpdate(.1)
local bf,ic=T.roots.buffs.rows,T.roots.internalCD.rows
assert(bf[2].x==-34 and bf[11].y==-32 and bf[20].x==-306)
assert(ic[2].x==-200 and ic[3].y==21 and ic[1].name.text=='240447')
H:Open(true);H:SelectTool('buffs');H:Action('corner');H:Action('flow')
H:SelectTool('internalCD');H:Action('flow');H:Commit()
trackerEvents:OnUpdate(.1)
assert(bf[2].x==0 and bf[2].y==32 and bf[3].x==-34 and ic[2].x==0 and ic[2].y==21)
H:Open(true);H:SelectTool('internalCD');H:Action('lock');H:Action('corner')
assert(H.draft.internalCD.corner=='BOTTOMRIGHT' and not H.mapPanel.flow.enabled)
H:Close()
assert(not ReboundLayoutDB[267].internalCD.locked)
ReboundPlanner={Draft=function()return {} end}
local m=getmetatable(UIParent).__index
function ReboundUI:MenuIcon()end
function ReboundUI:Close()end
function m:SetJustifyV()end
function m:SetScrollChild(child)self.child=child end
function m:GetStringHeight()return 14 end
function m:GetText()return self.text end
""")
lua.execute((addon/'NativeWorkspace.lua').read_text(encoding='utf8'))
lua.execute("""
function ReboundGuide:WorkspaceCoverage()return {text="check"} end
function ReboundGuide:SelectCompact(restore)ReboundBars:Set(not restore)end
local ui,H=ReboundNativeWorkspace,ReboundHUD
local methods=getmetatable(UIParent).__index
function methods:RegisterForClicks(event)self.clickEvent=event end
ui:Show()
local q=ReboundQuickMenu
assert(q.settings.mouse and q.settings.clickEvent=='LeftButtonUp')
assert(q.unlock.visible and q.bars.text=='Restore bars')
q.bars:OnClick();assert(q.bars.text=='Enable bars' and not ReboundBars.running)
q.bars:OnClick();assert(q.bars.text=='Restore bars' and ReboundBars.running)
q.tools:OnClick()
local menu={}
for _,v in ipairs(objects) do
 if v.parent==ui.frame and v.kind=='Button' and v.text then
  for name,b in pairs(menu) do
   assert(v.x+v.w<=b.x or b.x+b.w<=v.x or v.y-v.h>=b.y or b.y-b.h>=v.y,name..' overlaps '..v.text)
  end
  menu[v.text]=v
 end
end
assert(not menu['Spare bar'] and not menu['Learning mode'] and not menu['Class icons'])
assert(not menu['Unit frames'] and not menu['All movers'] and menu['Back'])
assert(not ui.cancelPreview.visible and not ui.undoReset.visible and not ui.restoreSaved.visible)
local scope=GetSpecialization()..':'..GetCurrentBindingSet()
ReboundPlannerDB={beforeFresh={[scope]={}},nativeSnapshots={[scope]={}}}
ui:Refresh();assert(ui.undoReset.visible and ui.restoreSaved.visible)
menu['Restore saved']:OnClick();assert(ui.cancelPreview.visible)
menu['Cancel preview']:OnClick();assert(not ui.cancelPreview.visible)
menu['Back']:OnClick();q.unlock:OnClick()
assert(H.mapping and H.locker.visible and not H.panel.visible)
local B=ReboundBars
local bar=H.handles.mainBars
bar:OnMouseDown('RightButton')
local p=H.inspector
assert(p.visible and p.key=='mainBars' and p.rows[2].value.text=='8' and p.twelve.visible)
p.twelve:OnClick();p.rows[1].plus:OnClick()
local d=H.draft.mainBars
assert(d.cols==4 and d.count==12 and d.size==105 and math.abs(d.w-142.8)<.001 and math.abs(d.h-107.1)<.001)
assert(not bar.cells[13].visible and bar.cells[12].visible)
p.rows[2].plus:OnClick();assert(d.cols==5);H.locker.undo:OnClick();assert(H.draft.mainBars.cols==4)
p.rows[3].minus:OnClick();assert(H.draft.mainBars.count==11)
p.rows[3].plus:OnClick()
bar:OnMouseDown('LeftButton');assert(not p.visible)
bar:OnDragStart();bar.x=200;bar.y=-300;bar:OnDragStop()
local x,y=H.draft.mainBars.x,H.draft.mainBars.y
H.locker.save:OnClick()
assert(not H.draft and not H.locker.visible)
assert(B:Button(2,1).alpha==0 and not B:Included(2,1) and B:Included(1,12))
B:Button(2,1):SetAlpha(1);assert(B:Button(2,1).alpha==0)
assert(not B.groups.mainBars.cells[12].visible and B.groups.mainBars.cells[11].visible)
assert(math.abs(B:Button(1,5).y*B:Button(1,5).scale+37.2)<.001)
H:Unlock('mainBars')
local m=H.draft.mainBars
assert(m.cols==4 and m.count==12 and math.abs(m.x-x)<.01 and math.abs(m.y-y)<.01)
p.more:OnClick();assert(m.count==24 and m.size==100)
H.locker.cancel:OnClick();assert(B:Button(2,1).alpha==0)
H:Unlock('mainBars');p.more:OnClick();H.locker.save:OnClick()
assert(B:Button(2,1).alpha==1 and B:Included(2,1))
-- Both BigWigs stacks are independent draft items with cancel and restore.
local anchor,urgent=BigWigsAnchor,BigWigsEmphasizeAnchor
local ax,ay,ux,uy=anchor.x,anchor.y,urgent.x,urgent.y
local function drag(k,x,y)
 local f=H.handles[k];f:OnDragStart();f.x=x;f.y=y;f:OnDragStop()
end
do
 local oldX,oldZone=ExtraActionBarFrame.x,ZoneAbilityFrame.x
 H:Unlock('questAction');drag('questAction',-272,96);H:Close()
 assert(ExtraActionBarFrame.x==oldX)
 H:Unlock('questAction');drag('questAction',-272,96)
 local expected=H.draft.questAction.x
 H:Commit()
 assert(math.abs(ExtraActionBarFrame.x-expected)<.01 and expected<0 and ZoneAbilityFrame.x==oldZone)
 H:Unlock('zoneAbility');drag('zoneAbility',300,160);H:Commit()
 assert(ZoneAbilityFrame.x~=oldZone and not ZoneAbilityFrame:IsShown())
end
H:Unlock();drag('bwNormal',-450,149);assert(anchor.x==ax and anchor.y==ay)
H:Close();assert(anchor.x==ax and not ReboundLayoutDB[267].bwNormal)
H:Unlock();drag('bwNormal',-450,149);H:Commit()
assert(anchor.x==-450 and anchor.y==99 and urgent.x==ux and urgent.y==uy)
H:Unlock();drag('bwUrgent',220,251);H:Commit()
assert(urgent.x==220 and urgent.y==316 and anchor.x==-450)
H:Unlock('bwNormal');p.more:OnClick();H:Commit()
assert(anchor.x==ax and anchor.y==ay and urgent.x==220)
H:Unlock('bwUrgent');p.more:OnClick();H:Commit()
assert(urgent.x==ux and urgent.y==uy)
-- Exercise live WA grow, using the same shape as the local Legion plugin.
local api=ReboundAuraTemplates
local pack=api:Build(ReboundAuraPackages[267])
local data,regions,icons={[pack.d.id]=pack.d},{},{}
local group=CreateFrame('Frame',nil,UIParent)
local original=function()end
group.growFunc=original;regions[pack.d.id]=group
function group:PositionChildren()end
for _,d in ipairs(pack.c) do
 d.parent=pack.d.id;data[d.id]=d;table.insert(pack.d.controlledChildren,d.id)
 local r=CreateFrame('Frame',nil,group)
 r.width,r.height=d.width,d.height
 function r:SetRegionWidth(w)self.width=w end
 function r:SetRegionHeight(h)self.height=h end
 icons[d.reboundAura.key]=d;regions[d.id]=r
end
local options=false
WeakAuras={GetRegion=function(id)return regions[id]end,GetData=function(id)return data[id]end,
 IsOptionsOpen=function()return options end}
local a,b=icons.doomguard,icons.infernal
do
 -- Pre-0.65.5 saves may contain scattered offsets or Lock all without
 -- explicit coordinates. No editor interaction should be required.
 local db=ReboundLayoutDB[267]
 local prev,aligned=db.watch,db.aligned
 db.watch={[a.uid]={x=-202,y=33},[b.uid]={locked=true}};db.aligned=nil
 H:Apply();api:SyncHud(nil)
 local pos={}
 local active={}
 for _,d in ipairs({a,b,icons.soul_shards,icons.demonfire_channel}) do
  active[#active+1]={data=d,region=regions[d.id]}
 end
 group.growFunc(pos,active)
 assert(pos[1][3] and pos[2][1]-pos[1][1]==34 and pos[2][2]==pos[1][2])
 assert(not pos[3][3] and not pos[4][3])
 assert(regions[a.id].width==30 and regions[b.id].height==30)
 assert(not db.aligned and db.watch[a.uid].x==-202 and db.watch[b.uid].locked)
 H:Unlock()
 for _,k in ipairs(H.filtered) do assert(not H:Replaced(k)) end
 H:Close()
 db.watch,db.aligned=prev,aligned
end
H:Unlock();H.locker.align:OnClick()
local ka,kb='wa:'..a.uid,'wa:'..b.uid
H.handles[ka]:OnMouseDown('RightButton');p.rows[1].plus:OnClick()
local side=H.draft[ka].w
assert(side==32 and H.draft[kb].w==side and H.draft[kb].x-H.draft[ka].x==36)
local rowY=H.draft[ka].y
for k,c in pairs(H.draft) do if H.items[k].rank then assert(c.inline and c.w==side and c.y==rowY) end end
H:Commit()
local pos={}
group.growFunc(pos,{{data=b,region=regions[b.id]},{data=a,region=regions[a.id]}})
assert(pos[1][1]-pos[2][1]==36 and pos[1][2]==pos[2][2])
assert(regions[a.id].width==side and regions[b.id].height==side)
-- Opening /wa, changing the selection and closing must keep a single row
-- and suppress fake power/channel states, even after a WA region rebuild.
do
 local warning=icons.pet_missing
 local part=CreateFrame('Frame',nil,regions[warning.id])
 part.text=part:CreateFontString();part.text:SetText('No pet')
 warning.subRegions={{type='subtext',text_text='No pet'}}
 regions[warning.id].subRegions={part}
 local function preview()
  api:SyncHud(nil)
  local pts,active={},{}
  for _,v in ipairs({a,b,icons.soul_shards,icons.demonfire_channel,warning}) do
   active[#active+1]={data=v,region=regions[v.id]}
  end
  group.growFunc(pts,active)
  assert(pts[1][2]==pts[2][2] and pts[2][2]==pts[5][2])
  assert(pts[2][1]-pts[1][1]==36 and not pts[3][3] and not pts[4][3])
  assert(not part.visible and regions[a.id].width==side and regions[b.id].height==side)
 end
 options=true;preview()
 group.growFunc=original;regions[a.id].width=a.width
 preview()
 options=false;preview()
 pack.d.xOffset=42;api:SyncHud(nil)
 assert(group.growFunc==original and regions[a.id].width==a.width and regions[b.id].height==b.height)
 assert(part.visible and warning.subRegions[1].text_text=='No pet')
end
WeakAuras=nil
spec=254;ReboundLayoutDB[254]=nil
ui:Show();q.compact:OnClick()
assert(H.mapping and H.draft.player.enabled and H.draft.buffs.enabled and not ReboundLayoutDB[254])
H:Close();assert(not ReboundLayoutDB[254])
-- Fresh Compact PvE layout at common resolutions, including both timer stacks.
for _,wh in ipairs({{1920,1080},{1366,768},{1280,720},{1600,900}}) do
 UIParent:SetSize(wh[1],wh[2])
 local total=0
 for id in pairs(ReboundAuraPackages) do
  spec=id;ReboundLayoutDB[id]={};H:Event('PLAYER_SPECIALIZATION_CHANGED','player')
  H:Unlock('compact')
  local y,w
  for _,k in ipairs(H.keys) do
   if H.items[k].rank then
    local c=H.draft[k]
    assert(c.inline and (not y or c.y==y and c.w==w),id)
    y,w=c.y,c.w
   end
  end
  assert(y and select(3,H:Collisions())==0,wh[1]..' spec '..id)
  H:Close();total=total+1
 end
 assert(total==36)
end
""")
print('PASS: native bars, staged bindings, combat, casts, buffs, ICD, raid opt-in, BigWigs style and restore (Lua mocks).')

for file in ('LayoutProfiles','Appearance','Preferences'):
    assert file+'.lua' in toc
    lua.execute((addon/(file+'.lua')).read_text(encoding='utf8'))
    if file=='Appearance':
        lua.execute('appearanceTicker=watcher')
lua.execute("""
local ui,H,P,L=ReboundNativeWorkspace,ReboundHUD,ReboundPreferences,ReboundProfiles
spec=267;UIParent:SetSize(1920,1080)
H:Event('PLAYER_ENTERING_WORLD')
local m=getmetatable(UIParent).__index
function m:GetFont()return 'Arial',self.size or 11,'' end
function m:IsMovable()return self.moves~=false end
function m:SetMovable(v)self.moves=v end
function m:IsMouseOver()return false end
function m:GetFontString()return self end
function m:SetTextColor()end
local oldHide=m.Hide
function m:Hide()
 local was=self.visible;oldHide(self)
 if was and self.OnHide then self:OnHide() end
end
local vars={ffxGlow='1',useUiScale='0',uiScale='.85'}
local writes=0
function GetCVar(k)return vars[k]end
function SetCVar(k,v)writes=writes+1;vars[k]=tostring(v)end
ChatFrame1=CreateFrame('Frame',nil,UIParent)
ChatTypeInfo={PARTY={id=1,colorNameByClass=false},INSTANCE_CHAT={id=2},GUILD={id=3},
 WHISPER_INFORM={id=4},CHANNEL2={id=5},LOOT={id=6},RAID_WARNING={id=7}}
function m:SetMaxLines(n)self.maxLines=n end
function m:SetFading()end
function m:SetHyperlinksEnabled()end
function m:ScrollToBottom()end
function m:GetNumMessages()return #(self.messages or {})end
function m:AddMessage(msg,r,g,b,id)
 self.messages=self.messages or {}
 table.insert(self.messages,{msg,r,g,b,id})
 if self.maxLines and #self.messages>self.maxLines then table.remove(self.messages,1) end
end
function m:GetMessageInfo(i)return unpack(self.messages[i]) end
function m:Clear()self.messages={} end
ChatFrame1:AddMessage("prior",1,1,1,1)
local prefix
function ChatFrame_OpenChat(s)prefix=s end
watcher:OnEvent('PLAYER_ENTERING_WORLD')
assert(writes==0 and not P.current.chat)
P:Open()
local panel=P.panel
for _,page in ipairs({'Chat','Skins','Combat','Profiles','Display'})do
 P:Open(page)
 for _,r in ipairs(panel.rows)do
  if r.value.visible then assert(-r.value.y+r.value.h<513)end
 end
end
panel.rows[1].left:OnClick();panel.rows[2].value:OnClick()
assert(writes==0)
panel.tabs[2]:OnClick();panel.rows[1].value:OnClick();panel.rows[8].right:OnClick()
assert(P.draft.channels=='WSPRIG')
panel.preview:OnClick()
assert(not panel.visible and P.prompt.visible and P.prompt.keep.mouse and P.prompt.cancel.mouse)
assert(P.prompt.keep.clickEvent=='LeftButtonUp' and P.prompt.cancel.clickEvent=='LeftButtonUp')
assert(P.deadline and UIParent.scale==.98 and vars.ffxGlow=='0' and ChatTypeInfo.PARTY.colorNameByClass)
for _,b in ipairs(objects)do if b.text=='P' and b.visible and b.w==27 then b:OnClick() end end
assert(prefix=='/p ')
do
 local tabs,streams={},{}
 for _,b in ipairs(objects)do
  if b.dot and b.mark then tabs[b.text]=b end
  if b.kind=='ScrollingMessageFrame' and b.parent==ChatFrame1 then streams[#streams+1]=b end
 end
 assert(#streams==5 and tabs.All.mark.visible)
 tabs.Group:OnClick()
 local function current()
  for _,v in ipairs(streams)do if v.visible then return v end end
 end
 assert(current():GetMessageInfo(1)=='prior')
 for i=2,7 do ChatFrame1:AddMessage('line'..i,1,1,1,i) end
 assert(current():GetNumMessages()==3 and current():GetMessageInfo(3)=='line7')
 assert(tabs.Guild.dot.visible)
 for key,id in pairs({Guild=3,Whisper=4,World=5,Loot=6})do
  tabs[key]:OnClick()
  assert(current():GetNumMessages()==1 and current():GetMessageInfo(1)=='line'..id and not tabs[key].dot.visible)
 end
 tabs.All:OnClick();assert(not current() and ChatFrame1:GetNumMessages()==7)
end
P.deadline=99;P:Countdown()
assert(not P.deadline and UIParent.scale==1 and vars.ffxGlow=='1' and not ChatTypeInfo.PARTY.colorNameByClass)
assert(not P.prompt.visible and panel.visible)
P:CompactPreview();ui:Show()
assert(not P.deadline and not panel.visible and not P.prompt.visible and ReboundQuickMenu.visible)
ReboundQuickMenu.settings:OnClick()
assert(panel.visible and not ReboundQuickMenu.visible)
assert(H:MatteClass('PRIEST'))
P.draft.matteFrames=false;P:Preview()
assert(not H:MatteClass('PRIEST'))
P.prompt.cancel:OnClick();assert(H:MatteClass('PRIEST'))
assert(not ReboundSettings.pendingGlow)
P:Open('Skins')
GameTooltip=CreateFrame('Frame',nil,UIParent)
local last=#objects
P.draft.tooltip=true;P:Preview()
local border=objects[last+1]
assert(border and border.parent==GameTooltip and border.visible)
P.prompt.cancel:OnClick();assert(not border.visible and not P.prompt.visible)
GameTooltip=nil
P:Open('Chat');P.draft.chat=true;P:Preview();P.prompt.keep:OnClick()
assert(not P.prompt.visible and not P.deadline)
assert(ReboundLayoutDB.appearance[267].chat and P.current.chat)
P:Open();P.glow='0';P:Preview()
combat=true;watcher:OnEvent('PLAYER_REGEN_DISABLED')
assert(not P.deadline and P.pending)
combat=false;watcher:OnEvent('PLAYER_REGEN_ENABLED');assert(vars.ffxGlow=='1' and P.current.chat)
local source=L:Export()
assert(not source:find('macro') and not source:find('binding'))
assert(not L:Preview("RB1/267;player,x=2,y=1,foo=1") and not H.draft)
assert(not L:Preview("RB1/267;player,x=2,y=1,w=0") and not H.draft)
assert(not L:Preview("RB1/267;player,x=2,y=1,portrait=print()") and not H.draft)
assert(L:Preview(source,'All'))
local width=H.draft.player.w
H.draft.player.w=246;H:Commit()
assert(L:Previous()==source and ReboundLayoutDB[267].hud.player.w==246)
assert(L:Preview(L:Previous(),'Frames') and H.draft.player.w==width)
H:Close()
local savedKey=keys.Q
H:Unlock('mainBars')
H.inspector.plus:OnClick();H.inspector.visibleBar:OnClick()
assert(H.draft.mainBars.spacing==4 and H.draft.mainBars.barHidden)
H:Commit()
assert(not ReboundBars:Included(1,1) and ActionButton1.alpha==0)
assert(L:Preview(source,'Bars'));H:Commit()
assert(ReboundBars:Included(1,1) and ActionButton1.alpha==1 and keys.Q==savedKey)
spec=253;H:Event('PLAYER_SPECIALIZATION_CHANGED','player')
watcher:OnEvent('PLAYER_SPECIALIZATION_CHANGED','player')
assert(not P.current.chat)
do
 local frames={}
 function m:SetBlendMode(mode)self.blend=mode end
 function m:SetDesaturated(v)self.desaturated=v end
 function m:SetTexture(t)self.texture=t end
 function m:GetFrameStrata()return self.strata or 'MEDIUM' end
 function m:SetFrameStrata(v)self.strata=v end
 function m:GetFrameLevel()return self.frameLevel or 7 end
 function m:SetFrameLevel(n)self.frameLevel=n end
 local sorted=0
 function SortBags()sorted=sorted+1 end
 function GetContainerItemInfo(bag,id)
  if bag==0 and id==1 then return 1,1,false,4,nil,nil,'item:100' end
  if bag==1 and id==2 then return 2,2,false,0,nil,nil,'item:200' end
 end
 function GetItemInfo(link)
  if link=='item:100' then return 'Ring',link,4,810,nil,'Armor','Other',1,'INVTYPE_FINGER',1,30 end
  return 'Stone',link,0,1,nil,'Trash','Other',20,'',1,25
 end
 function GetDetailedItemLevelInfo()return 860 end
 function GetItemQualityColor()return .7,.3,.9 end
 function GetMoney()return 123 end
 function GetCoinTextureString(n)return tostring(n)end
 function ReboundUI:Input()end
 function m:SetMaxLetters()end
 function m:SetFontObject()end
 function m:SetAutoFocus()end
 function m:ClearFocus()end
 ChatFrame1Tab=CreateFrame('Frame',nil,UIParent)
 ChatFrame1EditBox=CreateFrame('Frame',nil,UIParent);ChatFrame1EditBox:Hide()
 function ChatFrame1:AtBottom()return self.scrolled end
 function ChatFrame1:ScrollToBottom()self.scrolled=true end
 function m:GetID()return self.id end
 function m:GetName()return self.testName end
 function m:IsMouseEnabled()return self.mouse~=false end
 function m:EnableMouse(v)self.mouse=v end
 function m:GetChildren()return self.control end
 for i=1,5 do
  local name='ContainerFrame'..i
  local f=CreateFrame('Frame',name,UIParent)
  f.id=i-1;f.testName=name;frames[f.id]=f
  f.control=CreateFrame('Button',nil,f)
  f.art=CreateFrame('Texture',nil,f)
  for j=1,16 do
   local b=CreateFrame('Button',name..'Item'..j,f)
   b.id=17-j;b.testName=name..'Item'..j;b:SetSize(36,36);b:SetPoint('CENTER',17,24)
  end
  f:Hide()
 end
 function IsBagOpen(id)return frames[id]:IsShown()end
 function OpenBag(id)
  local f=frames[id]
  if not f:IsShown() then f:Show();if f.OnShow then f:OnShow() end end
 end
 function CloseBag(id)frames[id]:Hide()end
 function GetContainerNumSlots()return 16 end
 function GetContainerNumFreeSlots()return 4 end
 ChatFrame1:SetSize(410,175);ChatFrame1:SetPoint('CENTER',66,77)
 frames[0]:SetAlpha(.32)
 OpenBag(0);P:CompactPreview()
 assert(frames[0].alpha==1)
 local art,stack
 for _,o in ipairs(objects)do
  if o.parent==ReboundInventory and o.image then
   if o.image.texture==1 then art=o elseif o.image.texture==2 then stack=o end
  end
 end
 assert(art and art.image.visible and art.image.blend=='BLEND' and art.image.alpha==1 and not art.match.visible)
 assert(art.level.text=='860' and stack.count.text=='2')
 assert(art:GetFrameLevel()>ReboundInventory:GetFrameLevel() and art.label:GetFrameLevel()>art:GetFrameLevel())
 assert(not art.mouse and not art.cd.mouse and not art.label.mouse)
 assert(P.deadline and P.current.compactChat and ChatFrame1.x==26 and ChatFrame1.y==58)
 assert(IsBagOpen(4) and ReboundInventory:IsShown() and frames[4].alpha==1)
 assert(ReboundInventory:IsShown() and ReboundInventory.free.text=='20 / 80 free')
 assert(ReboundInventory:GetFrameStrata()=='FULLSCREEN' and not ReboundInventory.mouse)
 for _,control in ipairs({ReboundInventory.search,ReboundInventory.sort,ReboundInventory.filterButton,ContainerFrame1Item16,ContainerFrame5Item1})do
  assert(control:GetFrameStrata()=='FULLSCREEN' and control:GetFrameLevel()>ReboundInventory:GetFrameLevel())
 end
 assert(ReboundInventory.summary.text=='Junk  50' and ReboundInventory.gold.text=='123')
 ReboundInventory.search:SetText('860');ReboundInventory.search:OnTextChanged()
 P:Apply(P.current)
 assert(ReboundInventory.summary.text=='1 matches')
 assert(art.match.visible)
 ReboundInventory.filterButton:OnClick();P:Apply(P.current)
 assert(ReboundInventory.filter=='Gear' and ReboundInventory.summary.text=='1 matches')
 ReboundInventory.filterButton:OnClick();P:Apply(P.current)
 assert(ReboundInventory.filter=='Junk' and ReboundInventory.summary.text=='0 matches')
 assert(not art.match.visible and art.image.visible and art.image.alpha==1)
 ReboundInventory.filterButton:OnClick();assert(not ReboundInventory.filter)
 ReboundInventory.sort:OnClick();assert(sorted==0)
 for _,b in ipairs(objects)do if b.text=='Latest' and b.visible then b:OnClick() end end
 assert(ChatFrame1.scrolled)
 assert(ContainerFrame1Item16.parent==frames[0] and ContainerFrame1Item16.x~=17)
 assert(frames[0].art.alpha==0 and not frames[0].mouse)
 BankFrame=CreateFrame('Frame',nil,UIParent);P:Apply(P.current)
 assert(not ReboundInventory:IsShown() and frames[0].art.alpha==1 and frames[0].mouse)
 assert(frames[0].alpha==.32 and not art.visible)
 frames[0]:SetAlpha(1)
 assert(ContainerFrame1Item16:GetFrameStrata()=='MEDIUM' and ContainerFrame1Item16:GetFrameLevel()==7)
 BankFrame:Hide();P:Apply(P.current)
 CloseBag(0);P:Apply(P.current)
 assert(not IsBagOpen(4) and not ReboundInventory:IsShown())
 -- Opening with B, a bag button or ToggleAllBags takes one render tick,
 -- even at 240 FPS. No native artwork on the first paint.
 for _,id in ipairs({0,3,0}) do
  OpenBag(id)
  assert(frames[id].alpha==0)
  if id==3 then for j=0,4 do OpenBag(j) end end
  appearanceTicker:OnUpdate(.004)
  assert(ReboundInventory:IsShown())
  for j=0,4 do assert(frames[j].alpha==1 and frames[j].art.alpha==0) end
  CloseBag(id);appearanceTicker:OnUpdate(.004)
  assert(not ReboundInventory:IsShown() and not IsBagOpen(4))
 end
 BankFrame:Show();OpenBag(0);assert(frames[0].alpha==1);CloseBag(0);BankFrame:Hide()
 combat=true;OpenBag(0);assert(frames[0].alpha==1);CloseBag(0);combat=false
 OpenBag(0);assert(frames[0].alpha==0)
 P:Cancel()
 assert(frames[0].alpha==1 and frames[0].art.alpha==1)
 assert(ChatFrame1.x==66 and ChatFrame1.y==77 and ChatFrame1.w==410)
 assert(ContainerFrame1Item16.x==17 and ContainerFrame1Item16:GetScale()==1)
end
assert(L:Preview(source,'All'));H:Close()
for id in pairs(ReboundAuraPackages) do
 spec=id;H:Event('PLAYER_SPECIALIZATION_CHANGED','player')
 assert(L:Preview(L:Export(),'All'),id);H:Close()
end
spec=103;H:Event('PLAYER_SPECIALIZATION_CHANGED','player')
function GetNumShapeshiftForms()return 3 end
local holder=CreateFrame('Frame',nil,UIParent)
for i=1,3 do local f=CreateFrame('Button','StanceButton'..i,holder);f:SetSize(30,30) end
ReboundBars:Set(true);H:Unlock('stanceBar')
assert(H.inspector.visible and H.draft.stanceBar)
H.inspector.plus:OnClick();H:Commit()
assert(StanceButton1:GetParent()==holder and ReboundLayoutDB[spec].stanceBar.spacing==4)
H:Unlock('mainBars')
H.draft.mainBars.cols=1;H.draft.mainBars.size=150
H:FitExtra('mainBars',H.draft.mainBars)
assert(H.draft.mainBars.h<UIParent:GetHeight());H:Close()
combat=true;assert(not L:Preview(source,'All'));combat=false
""")
print("PASS: display timeout, combat recovery, chat channels, scoped preferences, safe layout transfer, bar visibility and undo (Lua mock).")

ROOT=root
lua=runpy.run_path(str(ROOT/'tools/test_native_workspace.py'))['lua']
lua.execute((ROOT/'addon/ReboundBridge/NativeBars.lua').read_text(encoding='utf8'))
lua.execute("""
local g,ui=ReboundGuide,ReboundNativeWorkspace
fresh();ElvUI=nil;ReboundPlannerDB=nil;ReboundLayoutDB={};ReboundGuideState={}
ReboundHUD={Spec=function()return 267 end}
-- The renderer is exercised separately in test_standalone.py.
function ReboundBars:Refresh()self.running=g:GetState().standalone end
slots={[3]={kind='spell',id=29722},[13]={kind='macro',id=1}}
macros={{name='Personal',body='/use 13'}}
bindings={Q='ACTIONBUTTON1',R='CLICK ReboundUtilityButton2:LeftButton',W='MOVEFORWARD'}
local before=g:CaptureWorkspace()
local review=ui:Preview()
ui:Apply(review)
assert(ReboundBars.running and slots[3].id==29722 and not slots[1] and not slots[14])
assert(slots[13].id==1 and macros[1].body=='/use 13' and bindings.W=='MOVEFORWARD')
assert(bindings.R=='CLICK ReboundUtilityButton2:LeftButton' and g:UtilityBound(2))
ui:Save();assert(#g:WorkspaceRows()==0)
g:RestoreSnapshot(before)
assert(not ReboundBars.running and slots[3].id==29722 and not slots[2])
ui:RestoreSaved(false)
assert(ReboundBars.running and not slots[1] and not slots[14])
""")
print('PASS: native preview, apply, utility reservations, save and restore with ElvUI absent (Lua mock).')
