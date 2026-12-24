do
-- Standalone, per-character/spec layout. Only the editor accepts mouse input.
ReboundLayout={targets={},handles={},rows={}}
local L=ReboundLayout
local order={'timers','partyCD','raidList','partyDebuff','raidDebuff','groupCD'}
local modules={
 mainBars={label='Main',cols=8,capacity=24,w=272,h=102,x=0,bottom=28,bar=true},
 extraBars={label='Extra',cols=12,capacity=24,w=384,h=64,x=0,bottom=136,bar=true},
 sideBar={label='Side',cols=3,capacity=12,w=96,h=128,x=0,bottom=68,right=164,bar=true},
 utilityBar={label='Utility',cols=4,capacity=12,w=128,h=96,x=0,bottom=68,right=24,bar=true},
 petBar={label='Pet actions',cols=10,capacity=10,w=280,h=28,bottom=72,bar=true},
 stanceBar={label='Stances',cols=10,capacity=10,w=280,h=28,bottom=212,bar=true},
 questAction={label='Quest',w=68,h=68,x=242,bottom=108,quest=true},
 zoneAbility={label='Zone',w=68,h=68,x=324,bottom=108,quest=true},
 playerCast={label='Player cast',w=238,h=20,x=0,y=-108,optional=true},
 targetCast={label='Target cast',w=200,h=18,x=238,y=-188,optional=true},
 focusCast={label='Focus cast',w=160,h=18,x=218,y=-68,optional=true},
 petCast={label='Pet cast',w=140,h=16,x=-194,y=-187,optional=true},
 buffs={label='Timed buffs',w=336,h=66,top=54,optional=true},
 internalCD={label='Internal CDs',w=196,h=124,top=54,optional=true},
 groupCD={label='Group cooldowns',base=100,min=75,max=135,step=5,w=240,h=190,x=0,y=0},
 timers={label='Boss timers',base=100,min=65,max=150,step=5,w=231,h=95,x=284,y=164},
 partyCD={label='Party cooldowns',base=22,min=16,max=32},
 raidList={label='Raid cooldowns',base=100,min=75,max=135,step=5,w=228,h=218,x=0,y=0},
 partyDebuff={label='Party debuffs',base=18,min=12,max=32},
 raidDebuff={label='Raid debuffs',base=18,min=12,max=22},
}
for _,m in pairs(modules) do
 if m.optional or m.bar or m.quest then m.base,m.min,m.max,m.step=100,70,150,5 end
end
local function clamp(n,lo,hi) return math.max(lo,math.min(hi,n)) end
local function spec()
 local i=GetSpecialization and GetSpecialization()
 return i and GetSpecializationInfo(i) or 0
end
local empty={}
local function settings(key)
 local db=ReboundLayoutDB and ReboundLayoutDB[spec()]
 return db and db[key] or empty
end
function L:Moved(key) return settings(key).x~=nil end
function L:Enabled(key)
 if key=='advice' then return not settings(key).hidden end -- legacy mute for sounds and nameplates
 if modules[key].quest then return not settings(key).hidden end
 if modules[key].bar then return ReboundGuide:GetState().standalone==true end
 if key=='raidList' or modules[key].optional then return settings(key).hidden==false end
 return not settings(key).hidden
end
function L:Size(key,default)
 local m=modules[key]
 if key=='petBar' and not default then
  -- Keep the command row in the gap after the main paging arrows at 720p.
  default=math.min(100,math.floor((UIParent:GetWidth()/2-436)*100/m.w))
 end
 return clamp(tonumber(settings(key).size) or default or m.base,m.min,m.max)
end
-- Leave room for the default minimap and the objective tracker below it.
function L:RightInset()
 return math.min(384,UIParent:GetWidth()*.30)
end
-- Convert third-party geometry to UIParent units. Hidden BigWigs anchors
-- still define the origin of the visible bars.
function L:FrameBounds(f)
 if not f or not f.GetCenter or not f.GetEffectiveScale or not UIParent.GetEffectiveScale then return end
 local x,y=f:GetCenter()
 local w,h=f:GetWidth(),f:GetHeight()
 if not x or not y or not w or not h or w<=0 or h<=0 then return end
 local s=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
 return (x-w/2)*s,(y-h/2)*s,(x+w/2)*s,(y+h/2)*s
end
function L:MeterBoxes(visit)
 local function meter(f,key,label)
  if not f or not f.IsVisible or not f:IsVisible() then return end
  local l,b,r,t=L:FrameBounds(f)
  if l then visit(key,label,l-4,b-5,r+4,t+24) end
 end
 for i=1,10 do meter(_G['DetailsBaseFrame'..i],'details'..i,'Details '..i) end
 if Skada and type(Skada.GetWindows)=='function' then
  local ok,windows=pcall(Skada.GetWindows,Skada)
  if ok and type(windows)=='table' then
   for i,window in pairs(windows) do
    if type(window)=='table' then meter(window.bargroup,'skada'..i,'Skada') end
   end
  end
 end
end
-- The preview and the actual tracker share the same grid and footprint.
function L:TrackerGrid(key,flow)
 if key=='buffs' then return 10,2,336,66 end
 if key=='internalCD' then
  if flow=='Across' then return 2,3,396,61 end
  return 1,6,196,124
 end
end
function L:TrackerFlow(key)
 local s=settings(key)
 local corner=s.corner
 if corner~='TOPRIGHT' and corner~='BOTTOMRIGHT' and corner~='BOTTOMLEFT' then corner='TOPLEFT' end
 local flow=s.flow
 if flow~='Across' and flow~='Vertical' then flow=key=='buffs' and 'Across' or 'Vertical' end
 return corner,flow
end
function L:BarGrid(key,config)
 local m=modules[key]
 local s=config or settings(key)
 local count=clamp(math.floor(tonumber(s.count) or m.capacity),1,m.capacity)
 local step=m.w/m.cols
 local pixel=step*(tonumber(s.size) or 100)/100
 local rows=math.max(1,math.floor((UIParent:GetHeight()-4)/pixel))
 local maxCols=math.max(1,math.min(count,math.floor((UIParent:GetWidth()-4)/pixel)))
 local cols=clamp(math.floor(tonumber(s.cols) or m.cols),math.min(maxCols,math.ceil(count/rows)),maxCols)
 return cols,count,cols*step,math.ceil(count/cols)*step
end
-- Positions are the top centre of the entire stack, in UIParent coordinates.
local function geometry(key)
 local m,s=modules[key],settings(key)
 local w,h=UIParent:GetWidth(),UIParent:GetHeight()
 local scale=L:Size(key)/100
 local _,flow=L:TrackerFlow(key)
 local _,_,gw,gh=L:TrackerGrid(key,flow)
 if m.bar then local cols,n;cols,n,gw,gh=L:BarGrid(key) end
 local width,height=(gw or m.w)*scale,(gh or m.h)*scale
 local x,y=w/2+(m.x or 0),h/2+(m.y or 0)
 if m.top then y=h-m.top end
 if m.bottom then y=m.bottom+height end
 if m.left then x=m.left+width/2 elseif m.right then x=w-m.right-width/2 end
 local edge=w-L:RightInset()-16
 if key=='groupCD' or key=='raidList' then x,y=width/2+16,h-42
 elseif (key=='sideBar' or key=='utilityBar') and not s.x and not s.locked then
  L:MeterBoxes(function(_,label,l,b,r,t)
   if x+width/2>l and x-width/2<r and y>b and y-height<t and t+height+8<=h then
    y=t+height+8
   end
  end)
 elseif m.quest and not s.x then
  -- Keep both temporary actions clear of the centre stack and right utility.
  local mx,my,mw=geometry('mainBars')
  local ex,ey,ew=geometry('extraBars')
  local sx,_,sw=geometry('sideBar')
  local left=math.max(mx+mw/2+30,ex+ew/2+16)
  if left+150>sx-sw/2 then
   left=math.max(w/2+16,sx-sw/2-162)
   y=math.max(my,ey)+12+height
  end
  x=left+width/2+(key=='zoneAbility' and 82 or 0)
 elseif key=='petBar' then
  -- Outside the middle stack on wide layouts, above it on narrow screens.
  local mx,my,mw=geometry('mainBars')
  local ex,ey,ew,eh=geometry('extraBars')
  local sx,_,sw=geometry('sideBar')
  local left=mx+mw/2+28
  if y>ey-eh-4 and y-height<ey+4 then left=math.max(left,ex+ew/2+12) end
  if left+width+12<=sx-sw/2 then x=left+width/2
  else y=math.max(my,ey)+8+height end
 elseif key=='timers' then x=math.min(x,edge-width/2)
 elseif key=='buffs' then x=edge-width/2
 elseif key=='internalCD' then
  local gap=modules.buffs.w*L:Size('buffs')/100+16
  x=edge-gap-width/2
  if x-width/2<272 then
   x,y=edge-width/2,y-modules.buffs.h*L:Size('buffs')/100-12
  end
 end
 if s.x and s.y then x,y=s.x*w,s.y*h end
 return clamp(x,width/2,w-width/2),clamp(y,height,h),width,height,scale
end
local function position(f,key,handle)
 local x,y,w,h,scale=geometry(key)
 if handle then f:SetSize(w,h);scale=1 else f:SetScale(scale) end
 f:ClearAllPoints()
 f:SetPoint('TOP',UIParent,'BOTTOMLEFT',x/scale,y/scale)
end
local function shownSize(key)
 if key=='raidDebuff' then
  local preview=ReboundGroupTools.preview
  local i=GetSpecialization and GetSpecialization()
  local healer=i and select(5,GetSpecializationInfo(i))=='HEALER'
  return L:Size(key,preview and preview.count==40 and 16 or healer and 20 or 18)
 end
 return L:Size(key)
end
function L:GroupPosition(key)
 local x,y,w,h,scale=geometry(key or 'groupCD')
 return x-w/2,y,w,scale
end
-- Edit Mode uses screen-centred rectangles. The original tools store the
-- normalized top centre, so both editors share a single set of coordinates.
function L:MapTool(key)
 local x,y,w,h=geometry(key)
 local m=modules[key]
 local safeGap=tonumber(settings(key).spacing)
 local corner,flow,cols,count
 if m.bar then cols,count=self:BarGrid(key) end
 if key=='buffs' or key=='internalCD' then corner,flow=self:TrackerFlow(key) end
 return {spacing=m.bar and clamp(safeGap or 3,0,10),barHidden=m.bar and settings(key).barHidden==true,cols=cols,count=count,corner=corner,flow=flow,x=x-UIParent:GetWidth()/2,y=y-(UIParent:GetHeight()+h)/2,
  w=w,h=h,size=self:Size(key),enabled=self:Enabled(key),locked=settings(key).locked or false},
  {label=m.label,w=m.w,h=m.h,min=m.min,max=m.max,step=m.step,barGroup=m.bar,capacity=m.capacity,defaultCols=m.cols,optional=m.optional or m.quest}
end
function L:SaveTool(key,c,base)
 local db=ReboundLayoutDB[spec()]
 local s={}
 for k,v in pairs(db[key] or {}) do s[k]=v end
 if c.x~=base.x or c.y~=base.y or c.size~=base.size or c.cols~=base.cols or c.count~=base.count or (c.locked and not base.locked) then
  s.x=.5+c.x/UIParent:GetWidth()
  s.y=.5+(c.y+c.h/2)/UIParent:GetHeight()
  s.size=c.size
  s.pinned=true
 end
 if c.enabled~=base.enabled then s.hidden=not c.enabled end
 if c.corner~=base.corner then s.corner=c.corner end
 if c.flow~=base.flow then s.flow=c.flow end
 if c.cols and (c.cols~=base.cols or c.count~=base.count) then s.cols,s.count=c.cols,c.count end
 if c.cols and (c.spacing~=base.spacing or c.barHidden~=base.barHidden) then s.spacing,s.barHidden=c.spacing,c.barHidden end
 if c.locked~=base.locked then s.locked=c.locked end
 if next(s) then db[key]=s end
end
function L:TargetBounds()
 local native=ReboundHUD and ReboundHUD.frames.target
 local f=native and native:IsVisible() and native.units[1] or (not ReboundBars and ElvUF_Target)
 if not f or not f.IsVisible or not f:IsVisible() or not f.GetBottom or not f:GetBottom() then return end
 if not f:GetLeft() or not f:GetRight() or not f:GetTop() then return end
 local k=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
 return f:GetLeft()*k,f:GetBottom()*k,f:GetRight()*k,f:GetTop()*k
end
function L:Attach(f,key)
 self.targets[f]=key
 position(f,key)
end
function L:Refresh()
 for f,key in pairs(self.targets) do position(f,key) end
 if not self.open then return end
 for key,row in pairs(self.rows) do
  local m=modules[key]
  local on=self:Enabled(key)
  row.toggle:SetText(on and '|cff73dfbdOn|r' or '|cff999999Off|r')
  row.value:SetText(shownSize(key)..(m.w and '%' or ' px'))
  if m.w then
   local f=self.handles[key]
   position(f,key,true)
   local x,y,w,h=geometry(key)
   f.title:SetText(('%s\n%d x %d   /   X %d  Y %d'):format(m.label,w,h,x,y))
   if on then f:Show() else f:Hide() end
  end
 end
end
local function save(key,field,a,b)
 if InCombatLockdown() then return end
 local id=spec()
 ReboundLayoutDB=ReboundLayoutDB or {}
 local db=ReboundLayoutDB[id] or {}
 ReboundLayoutDB[id]=db
 local s=db[key] or {}
 if field=='reset' then db[key]=nil
 else
  db[key]=s
  if field=='position' then s.x,s.y=a,b else s[field]=a end
 end
 L:Refresh()
 if key=='groupCD' or key=='raidList' or not modules[key].w then ReboundGroupTools:LayoutChanged() end
end
local function movable(f,key)
 f:SetMovable(true);f:EnableMouse(true);f:SetClampedToScreen(true)
 f:RegisterForDrag('LeftButton')
 f:SetScript('OnDragStart',function()
  if L.open and not InCombatLockdown() then f:StartMoving();L.drag=f end
 end)
 f:SetScript('OnDragStop',function()
  if L.drag~=f then return end
  f:StopMovingOrSizing();L.drag=nil
  if key then
   local x=f:GetCenter()
   save(key,'position',x/UIParent:GetWidth(),f:GetTop()/UIParent:GetHeight())
  end
 end)
end
local function label(f,x,y,w,str)
 local t=f:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
 t:SetPoint('TOPLEFT',x,-y);t:SetSize(w,24);t:SetText(str)
 return t
end
local function button(f,x,y,w,str,fn)
 local b=ReboundUI:NewButton(f)
 b:SetSize(w,24);b:SetPoint('TOPLEFT',x,-y);b:SetText(str);b:SetScript('OnClick',fn)
 return b
end
local function addRow(panel,key,y)
 local m=modules[key]
 if m.w then
  local h=CreateFrame('Frame',nil,UIParent)
  h:SetFrameStrata('DIALOG');ReboundUI:Panel(h);movable(h,key)
  h:SetBackdropBorderColor(.19,.78,.78,1)
  h.title=h:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
  h.title:SetAllPoints();L.handles[key]=h
 end
 local row={}
 L.rows[key]=row
 label(panel,12,y,118,m.label):SetJustifyH('LEFT')
 row.toggle=button(panel,134,y,44,'',function()save(key,'hidden',L:Enabled(key))end)
 local function adjust(n)
  save(key,'size',clamp(shownSize(key)+n*(m.step or 1),m.min,m.max))
 end
 if m.w then
  local handle=L.handles[key]
  handle:EnableMouseWheel(true)
  handle:SetScript('OnMouseWheel',function(_,delta)
   if not L.drag then adjust(delta>0 and 1 or -1) end
  end)
 end
 row.less=button(panel,186,y,26,'-',function()adjust(-1)end)
 row.value=label(panel,212,y,54,'')
 row.more=button(panel,266,y,26,'+',function()adjust(1)end)
 row.reset=button(panel,300,y,58,'Reset',function()save(key,'reset')end)
end
local function frameControls(p)
 local box=CreateFrame('Frame',nil,p)
 box:SetSize(346,90);box:SetPoint('TOPLEFT',12,-256)
 L.controls={box=box,title=label(box,0,0,264,'')}
 L.controls.title:SetJustifyH('LEFT')
 L.controls.reset=button(box,270,0,76,'Reset',function()ReboundGroupTools:AdjustFrame('reset')end)
 local function control(key,name,x)
  local row={}
  L.controls[key]=row
  label(box,x,26,110,name)
  row.less=button(box,x,52,26,'-',function()ReboundGroupTools:AdjustFrame(key,-1)end)
  row.value=label(box,x+26,52,58,'')
  row.more=button(box,x+84,52,26,'+',function()ReboundGroupTools:AdjustFrame(key,1)end)
 end
 control('width','Width',0)
 control('height','Height',118)
 control('opacity','Opacity',236)
 box:Hide()
end
local function build()
 local p=CreateFrame('Frame','ReboundLayoutEditor',UIParent)
 L.panel=p;p:SetSize(370,294);p:SetPoint('BOTTOM',UIParent,'BOTTOM',0,24)
 p:SetFrameStrata('FULLSCREEN_DIALOG');ReboundUI:Panel(p);movable(p)
 label(p,12,6,346,'REBOUND  /  Drag to move  /  Scroll to resize  /  Auto-save')
 for i,key in ipairs(order) do addRow(p,key,34+(i-1)*28) end
 L.note=label(p,12,228,346,'')
 frameControls(p)
 local function preview(n)
  ReboundGroupTools:PreviewGroup(n)
  L:Refresh()
 end
 local foot=CreateFrame('Frame',nil,p)
 foot:SetSize(370,36);foot:SetPoint('BOTTOM',p,'BOTTOM',0,0)
 button(foot,10,0,55,'Player',function()preview('player')end)
 button(foot,69,0,55,'Target',function()preview('target')end)
 button(foot,128,0,55,'Party',function()preview(5)end)
 button(foot,187,0,55,'Raid',function()preview(20)end)
 button(foot,246,0,55,'Raid 40',function()preview(40)end)
 button(foot,305,0,55,'Done',function()L:Close()end)
 if ReboundHUD then
  button(p,280,228,78,'Edit Mode',function()ReboundHUD:Open()end)
  L.note:SetWidth(260)
 end
end
function L:Close()
 if not self.open then return end
 self.open=false
 if self.drag then self.drag:StopMovingOrSizing();self.drag=nil end
 self.panel:Hide()
 self.controls.box:Hide();self.panel:SetHeight(294)
 for _,f in pairs(self.handles) do f:Hide() end
 ReboundGroupTools:PreviewGroup(nil)
end
function L:Toggle()
 if self.open then self:Close();return end
 if InCombatLockdown() or ReboundBossMods.encounter then print('Rebound: edit layout outside combat.');return end
 local t=ReboundTimerTools
 if t.demo then t.returnMenu=false;t:EndTest() end
 if t.frame then t.frame:Hide() end
 if ReboundNativeWorkspaceFrame then ReboundNativeWorkspaceFrame:Hide() end
 if not self.panel then build() end
 self.open=true;self.panel:Show();self:Refresh()
 self.note:SetText('Select a frame to move, resize or change opacity.')
end
function L:Event(event,unit)
 if event=='PLAYER_SPECIALIZATION_CHANGED' and unit and unit~='player' then return end
 if event=='PLAYER_REGEN_DISABLED' or event=='ENCOUNTER_START' or event=='PLAYER_SPECIALIZATION_CHANGED' then self:Close() end
 self:Refresh()
end
end

-- Legion 7.3.5. Never communicate with other players or inspect them actively.
ReboundGroupTools={}
local G=ReboundGroupTools
local layout=ReboundLayout
local members,owners={},{}
local function enabled() return not ReboundSettings or ReboundSettings.groupTools~=false end
local function profile()
 if ReboundBars then return end
 local E=ElvUI and ElvUI[1]
 if not (E and E.initialized and E.data) then return end
 local name,db=E.data:GetCurrentProfile(),E.data.profile
 if name=='Rebound' or (name=='Rebound Compact' and db and db.reboundCompact==1 and db.reboundPve) then
  return db,E
 end
end
local frameTypes={
 player={key='player',name='Player',width=170,height=34,minW=140,maxW=320,minH=30,maxH=72},
 target={key='target',name='Target',width=170,height=34,minW=140,maxW=320,minH=30,maxH=72},
 [5]={key='party',name='Party',width=170,height=46,minW=110,maxW=300,minH=34,maxH=84},
 [20]={key='raid',name='Raid',width=82,height=32,minW=70,maxW=170,minH=26,maxH=64},
 [40]={key='raid40',name='Raid 40',width=82,height=26,minW=70,maxW=150,minH=26,maxH=54},
}
local function frameStyle(db,key)
 return db and db.reboundFrameStyle and db.reboundFrameStyle[key]
end
local function opacity(db,key)
 local style=frameStyle(db,key)
 return style and style.opacity or ((key=='party' or key=='raid' or key=='raid40') and 90 or 100)
end
local function insetWidth(height)
 return math.min(48,math.max(24,(height or 34)-2))
end
local function playerSpec()
 local index=GetSpecialization()
 if index then return GetSpecializationInfo(index) end
end
local function role()
 if G.preview and G.preview.role then return G.preview.role end
 local _,_,_,_,r=playerSpec()
 return r or 'DAMAGER'
end
local function field(db,path)
 local t,key=db
 for part in path:gmatch('[^.]+') do
  if key then t=t[key];if type(t)~='table' then return end end
  key=part
 end
 return t,key
end
-- Rebound owns these fields only. ElvUI's source profile, other profiles,
-- global UI scale, bindings and spec-specific aura filters stay untouched.
local revision=1
local function canvas()
 local root=ElvUI and ElvUI[1] and ElvUI[1].UIParent
 local height=root and root:GetHeight() or 1080
 local width=root and root:GetWidth() or 1920
 if height<=0 or width<=0 then return 1 end
 return math.max(.75,math.min(1.6,height/1080,width/1920))
end
local function px(n,scale) return math.floor(n*scale+.5) end
local function dimensions(def)
 local k=canvas()
 return math.max(def.minW,px(def.width,k)),math.max(def.minH,px(def.height,k))
end
local groupVisibility={
 party='[@raid6,exists][nogroup] hide;show',
 raid='[@raid6,noexists][@raid26,exists] hide;show',
 raid40='[@raid26,noexists] hide;show'
}
function G:Style(db,r,on)
 local backup=db.reboundGroupDefaults or {}
 local dirty=false
 if not on then
  for path,entry in pairs(backup) do
   local t,key=field(db,path)
   if t and t[key]==entry.applied then t[key]=entry.original;dirty=true end
  end
  db.reboundGroupDefaults=nil
  return dirty
 end
 if not db.unitframe or not db.unitframe.units then return false end
 db.reboundGroupDefaults=backup
 local migrate=db.reboundLayoutRevision~=revision
 local function set(path,value)
  local t,k=field(db,path)
  if not t then return end
  -- Local PvE owns its solo geometry. Keep the new group layout and controls.
  if db.reboundPve then
   local unit=path:match('^unitframe%.units%.([a-z]+)%.')
   if unit=='player' or unit=='target' or unit=='pet' or unit=='targettarget' or unit=='focus' then
    if path:match('%.portrait%.width$') and (unit=='player' or unit=='target') then
     value=insetWidth(db.unitframe.units[unit].height)
    else return end
   end
   local mover=path:match('^movers%.ElvUF_(%a+)Mover$')
   if mover and mover~='Party' and mover~='Raid' then return end
  end
  local old=backup[path]
  if old and old.applied~=t[k] then
   if not migrate then return end
   old=nil;backup[path]=nil
  end
  if t[k]==value then return end
  if not old then old={original=t[k]};backup[path]=old end
  old.applied=value;t[k]=value;dirty=true
 end
 local scale=canvas()
 local function scaled(n) return px(n,scale) end
 local baseY=math.max(280,scaled(280))
 local function anchor(name,value)
  name=name:gsub(' ','')
  local style=frameStyle(db,name:lower())
  if not (style and style.moved) then set('movers.ElvUF_'..name..'Mover',value) end
 end
 set('unitframe.font','Expressway');set('unitframe.fontSize',db.reboundHudRevision==2 and 12 or 14);set('unitframe.fontOutline','OUTLINE')
 set('unitframe.statusbar','ElvUI Norm');set('unitframe.smoothbars',false)
 set('unitframe.smartRaidFilter',false)
 for _,k in ipairs({'transparentHealth','transparentPower','transparentCastbar','classbackdrop','colorhealthbyvalue','customhealthbackdrop'}) do
  set('unitframe.colors.'..k,false)
 end
 for key,def in pairs(frameTypes) do
  local name=def.key
  local unit=db.unitframe.units[name]
  if unit then
   local path='unitframe.units.'..name..'.'
   local function put(k,v) set(path..k,v) end
   local style=frameStyle(db,name)
   local w,h=dimensions(def)
   if db.reboundHudRevision==2 and name=='party' then h=math.max(34,scaled(38)) end
   if style and style.resized then w,h=unit.width,unit.height end
   put('width',w);put('height',h);put('infoPanel.enable',false)
   put('colorOverride','FORCE_ON');put('name.attachTextTo','Health')
   put('health.attachTextTo','Health');put('power.detachFromFrame',false)
   put('power.text_format','')
   if type(key)=='string' then
    local left=name=='player'
    local x=(left and -1 or 1)*scaled(250)
    anchor(def.name,'BOTTOM,ElvUIParent,BOTTOM,'..x..','..baseY)
    put('orientation',left and 'LEFT' or 'RIGHT')
    put('portrait.style','2D');put('portrait.overlay',false)
    put('portrait.width',insetWidth(h));put('portrait.enable',true)
    put('power.enable',true);put('power.width','fill');put('power.offset',0);put('power.height',6)
    put('castbar.width',w);put('castbar.height',18)
    put('name.text_format',left and '' or '[name:short]');put('name.position','TOPLEFT')
    put('name.xOffset',4);put('name.yOffset',0)
    put('health.text_format','[health:current] - [health:percent-nostatus]');put('health.position',left and 'RIGHT' or 'BOTTOMRIGHT')
    put('health.xOffset',-4);put('health.yOffset',0)
    if left and unit.classbar and not unit.classbar.detachFromFrame then
     put('classbar.height',6);put('classbar.spacing',2)
    end
   else
    local large=name=='raid40'
    local party=name=='party'
    local gap=(large or party and db.reboundHudRevision==2) and 2 or 4
    local rows=large and 10 or 5
    local root=ElvUI and ElvUI[1] and ElvUI[1].UIParent
    local y=math.min(scaled(380),(root and root:GetHeight() or 1080)-rows*(h+gap)-28)
    local offset=party and 'BOTTOM,'..scaled(-392) or 'BOTTOMLEFT,'..math.max(132,scaled(132))
    if party and db.reboundHudRevision==2 then
     local width=root and root:GetWidth() or 1920
     offset='BOTTOMLEFT,'..math.max(176,math.floor(width/2)-w-345)
     y=math.max((db.reboundHudCenter or 0)+32,(db.reboundHudTop or 246)+46,math.floor((root and root:GetHeight() or 900)*.39))
    end
    anchor(def.name,'BOTTOMLEFT,ElvUIParent,'..offset..','..math.max(0,math.floor(y)))
    put('enable',true);put('showPlayer',true);put('visibility',groupVisibility[name])
    put('growthDirection','UP_RIGHT');put('startFromCenter',false)
    put('numGroups',party and 1 or large and 8 or 5)
    put('groupsPerRowCol',large and 2 or 1);put('groupSpacing',4)
    put('horizontalSpacing',gap);put('verticalSpacing',gap)
    put('groupBy','GROUP');put('sortDir','ASC');put('raidWideSorting',false)
    put('orientation',party and 'LEFT' or 'MIDDLE')
    put('portrait.enable',false);put('power.enable',false);put('targetGlow',false)
   end
  end
 end
 for name,cast in pairs({Player='BOTTOMLEFT,ElvUF_Player,TOPLEFT,0,28',
  Target='TOPLEFT,ElvUF_Target,BOTTOMLEFT,0,-6',Focus='TOPLEFT,ElvUF_Focus,BOTTOMLEFT,0,-6',
  Pet='TOPLEFT,ElvUF_Pet,BOTTOMLEFT,0,-8'}) do
  set('movers.ElvUF_'..name..'CastbarMover',cast)
 end
 local companions={focus={'Focus',180,36,250,130},pet={'Pet',140,26,-250,-38},
  targettarget={'TargetTarget',140,26,250,-62}}
 for name,def in pairs(companions) do
  local unit=db.unitframe.units[name]
  if unit then
   local path='unitframe.units.'..name..'.'
   local x=math.max(230,scaled(250))*(def[4]<0 and -1 or 1)
   anchor(def[1],'BOTTOM,ElvUIParent,BOTTOM,'..x..','..(baseY+scaled(def[5])))
   set(path..'width',scaled(def[2]));set(path..'height',scaled(def[3]))
   set(path..'castbar.width',scaled(def[2]))
   if unit.colorOverride~='FORCE_OFF' then set(path..'colorOverride','FORCE_ON') end
   if unit.name and unit.name.text_format=='[namecolor][name:short]' then set(path..'name.text_format','[name:short]') end
  end
 end
 db.reboundLayoutRevision=revision
 for _,name in ipairs({'party','raid','raid40'}) do
  local party=name=='party'
  local healer=r=='HEALER'
  local cfg=db.unitframe.units[name]
  local compact=name=='raid40'
  local side=not party and cfg and cfg.width
  local key=party and 'partyDebuff' or 'raidDebuff'
  local visible=layout:Enabled(key)
  local size=layout:Size(key,compact and 16 or not party and healer and 20 or 18)
  local function option(key,value) set('unitframe.units.'..name..'.'..key,value) end
  -- ElvUI Range repeatedly writes per-member alpha, unlike our preview.
  option('rangeCheck',false)
  option('threatStyle','HEALTHBORDER')
  option('healPrediction',r~='DAMAGER')
  option('name.text_format','[name:short]')
  option('name.position','TOPLEFT');option('name.yOffset',compact and -1 or -3)
  option('health.position','BOTTOMRIGHT');option('health.yOffset',compact and 1 or 3)
  option('name.xOffset',compact and 3 or healer and 11 or 4)
  option('health.xOffset',side and visible and (-size-(compact and 5 or 6)) or healer and -11 or -4)
  option('health.text_format',party and '[health:current] - [health:percent-nostatus]' or '[health:deficit]')
  option('buffIndicator.enable',healer)
  option('buffIndicator.size',8)
  option('debuffs.enable',party and visible)
  option('rdebuffs.enable',not party and visible)
  option('rdebuffs.showDispellableDebuff',true)
  if party then
   option('debuffs.priority',healer and 'Blacklist,Dispellable,Boss,RaidDebuffs,CCDebuffs,Whitelist'
    or 'Blacklist,Boss,RaidDebuffs,CCDebuffs,Dispellable,Whitelist')
   option('debuffs.anchorPoint','RIGHT');option('debuffs.attachTo','FRAME')
   option('debuffs.xOffset',2);option('debuffs.yOffset',0)
   option('debuffs.perrow',3);option('debuffs.numrows',1)
   option('debuffs.sizeOverride',size);option('debuffs.clickThrough',true)
  else
   option('rdebuffs.size',size)
   option('rdebuffs.xOffset',side and math.floor((cfg.width-size)/2)-2 or 0)
   option('rdebuffs.yOffset',side and math.max(0,math.floor((cfg.height-size)/2)-1) or 0)
  end
 end
 return dirty
end

-- Nominal seconds from the Legion spell data and local ExRT ExCD2 tables.
-- A remote cast proves usage only. It cannot prove readiness or talent resets.
local durations={
 kick={[6552]=15,[96231]=15,[147362]=24,[187707]=15,[1766]=15,[15487]=45,
  [47528]=15,[57994]=12,[2139]=24,[116705]=15,[106839]=15,[78675]=60,
  [183752]=15,[19647]=24,[119910]=24,[115781]=24,[171140]=24},
 defensive={[871]=240,[118038]=180,[184364]=120,[642]=300,[498]=60,[31850]=120,
  [186265]=180,[31224]=90,[5277]=120,[47585]=120,[19236]=90,[48792]=180,
  [55233]=90,[108271]=90,[45438]=240,[104773]=180,[122278]=120,[115203]=420,
  [122470]=90,[22812]=60,[196555]=120,[198589]=60,[187827]=180,
  [48707]=60,[108416]=60,[115176]=300,[122783]=90,[12975]=180,
  [86659]=300,[108238]=90,[109304]=120,[184662]=120},
 external={[102342]=90,[47788]=240,[33206]=240,[6940]=150,[633]=600,
  [116849]=180,[1022]=300,[204018]=180},
 raid={[31821]=180,[204150]=180,[62618]=180,[98008]=180,[97462]=180,
  [31842]=120,[64843]=180,[108280]=180,[740]=180,[115310]=180,[196718]=180,[207399]=300},
 dispel={[4987]=8,[32375]=15,[527]=8,[51886]=8,[115450]=8,[2782]=8,
  [89808]=10,[88423]=8,[77130]=8,[218164]=8,[213634]=8,[213644]=8},
 cc={[119381]=45,[30283]=30,[192058]=45,[108199]=120,[46968]=40,
  [179057]=60,[20549]=90,[132469]=30,[853]=60,[5211]=50,[19577]=60,
  [108194]=45,[221562]=45}
}
function G:IsPersonalDefensive(id) return durations.defensive[id]~=nil end
local categories={}
local ordered={}
for category,list in pairs(durations) do
 local ids={}
 for spell in pairs(list) do categories[spell]=category;ids[#ids+1]=spell end
 table.sort(ids);ordered[category]=ids
end
-- Consume available inspect data without starting or clearing someone else's inspection.
local function talents(m)
 if not GetTalentInfo then return end
 local group,inspect,unit=1,not m.me
 if m.me then group=GetActiveSpecGroup and GetActiveSpecGroup() or 1
 else
  unit=m.unit
  local _,_,classID=UnitClass(unit)
  if not classID or not m.spec or not GetNumSpecializationsForClassID then return end
  group=nil
  for i=1,GetNumSpecializationsForClassID(classID) do
   if GetSpecializationInfoForClassID(classID,i)==m.spec then group=i;break end
  end
  if not group then return end
 end
 local selected,valid={},false
 for row=1,7 do
  for col=1,3 do
   local talent,_,_,active,_,spell=GetTalentInfo(row,col,group,inspect,unit)
   if talent then valid=true end
   if active and categories[spell] then selected[spell]=true end
  end
 end
 if not valid then return end
 for id in pairs(m.talents or {}) do
  if not selected[id] then
   m.ends[id]=nil
   if m.last[categories[id]]==id then m.last[categories[id]]=nil end
  end
 end
 m.talents=selected
end
local kicks={WARRIOR=6552,ROGUE=1766,DEATHKNIGHT=47528,SHAMAN=57994,MAGE=2139,
 DEMONHUNTER=183752,[66]=96231,[70]=96231,[253]=147362,[254]=147362,[255]=187707,
 [258]=15487,[268]=116705,[269]=116705,[102]=78675,[103]=106839,[104]=106839}
local defensives={PALADIN=642,HUNTER=186265,ROGUE=31224,PRIEST=19236,DEATHKNIGHT=48792,
 SHAMAN=108271,MAGE=45438,WARLOCK=104773,DRUID=22812,[71]=118038,[72]=184364,[73]=871,
 [66]=31850,[250]=55233,[268]=115203,[269]=122470,[577]=198589,[581]=187827}
local raidSpells={[65]=31821,[256]=62618,[257]=64843,[264]=98008,[105]=740,[270]=115310,
 [577]=196718,[71]=97462,[72]=97462}
local externals={[105]=102342,[257]=47788,[256]=33206,[65]=6940,[66]=6940,[270]=116849}
local dispels={[65]=4987,[66]=213644,[70]=213644,[256]=527,[257]=527,[258]=213634,
 [262]=51886,[263]=51886,[264]=77130,[105]=88423,[102]=2782,[103]=2782,[104]=2782,
 [268]=218164,[269]=218164,[270]=115450}
local function record(m)
 local run=ReboundGroupRun
 if not run or run.finished then return end
 local row=run.players[m.guid]
 if not row then
  row={name=m.name,kicks=0,dispels=0,defensive=0,external=0,raid=0,cc=0}
  run.players[m.guid]=row
 end
 return row
end
function G:Finish(reason)
 local run=ReboundGroupRun
 if not run or run.finished then return end
 run.finished=time();run.reason=reason
 ReboundLastGroupRun=run
 ReboundGroupRun=nil
 if reason=='Completed' then print('Rebound: dungeon report available in /rb > Group tools.') end
end
function G:Start(key,name,challenge)
 ReboundGroupRun={key=key,name=name,started=time(),challenge=challenge,players={}}
 for _,m in pairs(members) do record(m) end
end
local function member(unit,pet,old)
 local guid=UnitGUID(unit)
 if not guid then return end
 local m=old[guid] or {guid=guid,ends={},last={}}
 m.unit=unit;m.name=UnitName(unit) or '?'
 m.me=UnitIsUnit(unit,'player')
 local _,class=UnitClass(unit);m.class=class
 local spec
 if m.me then spec=playerSpec()
 elseif GetInspectSpecialization and UnitIsConnected(unit) then spec=GetInspectSpecialization(unit) end
 if spec and spec>0 then
  if m.spec and m.spec~=spec then m.last={};m.ends={};m.talents=nil end
  m.spec=spec
 end
 if m.me and not m.talents then talents(m) end
 members[guid]=m;owners[guid]=m
 local petID=UnitGUID(pet)
 if m.petID~=petID and m.class=='WARLOCK' then
  m.last.kick=nil
  for id in pairs(durations.kick) do m.ends[id]=nil end
 end
 m.petID=petID
 if petID then owners[petID]=m end
end
function G:Roster(event)
 local old=members;members={};owners={}
 local name,kind,difficulty,_,_,_,_,instance=GetInstanceInfo()
 local key=tostring(instance)..':'..tostring(difficulty)
 local dungeon=kind=='party'
 local raid=IsInRaid()
 local count=GetNumGroupMembers()
 self.mode=(kind=='arena' or kind=='pvp' or count<2) and 'Solo' or
  (raid and (kind=='raid' or count>5)) and 'Raid' or dungeon and 'Dungeon' or 'Party'
 if raid then
  for i=1,count do member('raid'..i,'raidpet'..i,old) end
 else
  member('player','pet',old)
  for i=1,count-1 do member('party'..i,'partypet'..i,old) end
 end
 if event=='CHALLENGE_MODE_COMPLETED' or event=='CHALLENGE_MODE_RESET' then
  self:Finish(event=='CHALLENGE_MODE_COMPLETED' and 'Completed' or 'Reset')
  self.closed=key
 elseif event=='CHALLENGE_MODE_START' then
  self.closed=nil;self:Start(key,name,true)
 elseif event=='PLAYER_ENTERING_WORLD' or event=='ZONE_CHANGED_NEW_AREA' then
  if ReboundGroupRun and (not dungeon or ReboundGroupRun.key~=key) then self:Finish('Left instance') end
  if not dungeon then self.closed=nil end
 end
 if dungeon then
  if not ReboundGroupRun and self.closed~=key and self.mode=='Dungeon' then self:Start(key,name,difficulty==8) end
  for _,m in pairs(members) do record(m) end
 end
 if self.Stops then
  self.Stops:Sync(dungeon and self.closed~=key and (ReboundGroupRun or key),members,owners,instance,difficulty)
 end
end
function G:Observe(event,source,spell,now)
 local m=owners[source]
 if not m then return end
 local row=record(m)
 if event=='SPELL_INTERRUPT' and row then row.kicks=row.kicks+1 end
 if event=='SPELL_DISPEL' and row then row.dispels=row.dispels+1 end
 local category=categories[spell]
 if not category or (event~='SPELL_CAST_SUCCESS' and event~='SPELL_INTERRUPT' and event~='SPELL_DISPEL') then return end
 local seconds=durations[category][spell]
 if spell==104773 and m.spec==267 then seconds=90 end
 -- Interrupt/dispel results can arrive later or once per affected target.
 if event~='SPELL_CAST_SUCCESS' and (m.ends[spell] or 0)>now then return end
 m.ends[spell]=now+seconds;m.last[category]=spell
 if event=='SPELL_CAST_SUCCESS' and row and row[category] then row[category]=row[category]+1 end
end
function G:Report(run)
 if not run then return 'No dungeon recorded yet.' end
 local lines={run.name..'  /  '..(run.reason or 'In progress')..'  /  '..math.floor(((run.finished or time())-run.started)/60)..' min'}
 local rows={}
 for _,p in pairs(run.players) do
  rows[#rows+1]=('%s   •   Kicks %d   Dispels %d   Def %d   External %d   Group %d   CC %d'):format(
   p.name,p.kicks,p.dispels,p.defensive,p.external,p.raid,p.cc)
 end
 table.sort(rows)
 for _,line in ipairs(rows) do lines[#lines+1]=line end
 return table.concat(lines,'\n')
end

local function clock(seconds)
 seconds=math.ceil(seconds)
 if seconds>=60 then return ('%d:%02d'):format(math.floor(seconds/60),seconds%60) end
 return tostring(seconds)
end
local function learned(id)
 local me=members[UnitGUID('player')]
 return (me and me.talents and me.talents[id]) or IsPlayerSpell(id) or IsSpellKnown(id) or IsSpellKnown(id,true)
end
local function guess(m,category)
 if category=='kick' then
  if m.class=='WARLOCK' then
   if m.me then
    for _,id in ipairs({19647,115781,171140,119910}) do if learned(id) then return id end end
   end
   return
  end
  local id=kicks[m.spec] or kicks[m.class]
  if not id and not m.spec then
   local r=UnitGroupRolesAssigned(m.unit)
   if r=='TANK' or r=='DAMAGER' then
    if m.class=='PALADIN' then return 96231 end
    if m.class=='MONK' then return 116705 end
    if m.class=='PRIEST' then return 15487 end
   end
  end
  return id
 end
 if category=='dispel' then return dispels[m.spec] end
 if category=='defensive' then return defensives[m.spec] or defensives[m.class] end
 if category=='external' then return externals[m.spec] end
 if category=='raid' then return raidSpells[m.spec] end
end
local function remaining(m,id,now)
 if m.me and learned(id) then
  local charges,cap,start,duration=GetSpellCharges(id)
  if charges and cap and cap>0 then
   if charges>0 then return 0,false end
   if start and duration then return math.max(0,start+duration-now),false end
  end
  local start,duration,enabled=GetSpellCooldown(id)
  if start and duration and enabled~=0 then
   if duration>1.6 then return math.max(0,start+duration-now),false end
   return 0,false
  end
 end
 if m.ends[id] then return math.max(0,m.ends[id]-now),true end
end
local function timer(m,id,now)
 local left,estimate=remaining(m,id,now)
 if not left then return '?',nil end
 return (estimate and '~' or '')..(left>0 and clock(left) or 'OK'),left
end
function G:Status(guid,category,now)
 local m=members[guid]
 if not m then return end
 local id=m.last[category] or guess(m,category)
 if m.me and (not id or not learned(id)) then
  local preferred=guess(m,category)
  if preferred and learned(preferred) then id=preferred
  else
   id=nil
   for candidate in pairs(durations[category]) do
    if learned(candidate) and (not id or candidate<id) then id=candidate end
   end
  end
 end
 if not id then return end
 return id,timer(m,id,now)
end
local lockouts={[57723]=true,[57724]=true,[80354]=true,[95809]=true,[160455]=true,[264689]=true}
function G:Shared(now)
 local charges,cap,start,duration=GetSpellCharges(20484)
 local res='--'
 if charges and cap and cap>0 then
  res=charges..'/'..cap
  if charges<cap and start and duration and start+duration>now then res=res..' '..clock(start+duration-now) end
 end
 local lust='--'
 for i=1,40 do
  local name,_,_,_,_,_,expires,_,_,_,id=UnitDebuff('player',i)
  if not name then break end
  if lockouts[id] and expires and expires>now then lust=clock(expires-now);break end
 end
 return 'Battle rez  '..res..'     Lust lock  '..lust
end

-- Non-interactive, independent of protected ElvUI frames. Sample actual unit
-- positions so role sorting, movable headers and roster changes stay aligned.
local pool,alpha={},{}
local used=0
local function label(x,y,width,height,texture)
 used=used+1
 local f=pool[used]
 if not f then
  f=CreateFrame('Frame',nil,UIParent)
  f:SetFrameStrata('MEDIUM');f:EnableMouse(false)
  f.bg=f:CreateTexture(nil,'BACKGROUND');f.bg:SetAllPoints();f.bg:SetColorTexture(.025,.04,.055,.76)
  f.icon=f:CreateTexture(nil,'ARTWORK');f.icon:SetAllPoints();f.icon:SetTexCoord(.08,.92,.08,.92)
  f.text=f:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');f.text:SetAllPoints()
  pool[used]=f
 end
 if f.lastX~=x or f.lastY~=y then
  f:ClearAllPoints();f:SetPoint('LEFT',UIParent,'BOTTOMLEFT',x,y)
  f.lastX=x;f.lastY=y
 end
 if f.lastW~=width or f.lastH~=height then
  f:SetSize(width,height);f.lastW=width;f.lastH=height
 end
 local font=width==height and math.max(8,math.floor(height/2)) or width>=150 and math.max(10,math.min(14,math.floor(height*.55))) or 11
 if f.fontSize~=font then f.text:SetFont(STANDARD_TEXT_FONT,font,'OUTLINE');f.fontSize=font end
 if texture~=f.lastTexture or not f.initialized then
  if texture then f.icon:SetTexture(texture);f.icon:Show() else f.icon:Hide() end
  f.lastTexture=texture;f.initialized=true
 end
 f.text:SetTextColor(.85,.9,.95)
 if not f:IsShown() then f:Show() end
 return f
end
local function badge(x,y,id,text,left,size)
 local f=label(x,y,size,size,id and GetSpellTexture(id))
 if id then
  f.icon:SetDesaturated(left==nil or left>0)
  f.icon:SetAlpha(left==0 and .85 or .46)
 end
 if left==0 then
  f.text:SetTextColor(.45,1,.65)
 elseif left and left>=100 then
  text=(text:sub(1,1)=='~' and '~' or '')..math.floor(left/60+.5)..'m'
 elseif left and left>=60 then
  text=(text:sub(1,1)=='~' and '~' or '')..math.ceil(left)
 end
 f.text:SetText(text or '?')
end
local function fade(texture,value)
 if not texture then return end
 if not alpha[texture] then alpha[texture]=texture:GetAlpha() end
 local wanted=alpha[texture]*value
 if math.abs(texture:GetAlpha()-wanted)>.001 then texture:SetAlpha(wanted) end
end
local function soften(f)
 if f and f.Health and f:IsVisible() then
  fade(f.Health:GetStatusBarTexture(),.87);fade(f.Health.bg,.72)
 end
end
local raidFonts={}
local function raidText(label)
 if not label then return end
 local face,size,flags=label:GetFont()
 if face and size and math.abs(size-14)<.1 then
  raidFonts[label]=size
  label:SetFont(face,10,flags)
 end
end
local function resetAlpha()
 for texture,value in pairs(alpha) do texture:SetAlpha(value);alpha[texture]=nil end
 for label,original in pairs(raidFonts) do
  local face,size,flags=label:GetFont()
  if face and size==10 then label:SetFont(face,original,flags) end
  raidFonts[label]=nil
 end
end
local columns={'kick','defensive','external','dispel','cc','raid'}
local function nativeGroup()
 local hud=ReboundHUD and ReboundHUD.frames
 if not hud or ReboundHUD.draft or not enabled() then return end
 local holder=hud[IsInRaid() and 'raid' or 'party']
 if holder and holder:IsVisible() then return holder end
end
local function collect(holder,rows,native)
 if not holder or not holder:IsVisible() then return end
 for _,header in ipairs(holder.groups or {holder}) do
  if header:IsVisible() then
   for _,f in ipairs(native and holder.units or {header:GetChildren()}) do
    local token=native and f.token or (f.Health and f.unit)
    if token and f:IsVisible() and f:GetRight() then
     local m=members[UnitGUID(token)]
     if m then
      local scale=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
      local _,y=f:GetCenter()
      local right=f:GetRight()*scale
      rows[#rows+1]={m=m,x=right,y=y*scale,top=f:GetTop()*scale,left=f:GetLeft()*scale}
      local style=native and ReboundPreferences and ReboundPreferences.current
      if style and style.groupEffects and UnitDebuff then
       local best,stacks
       for i=1,40 do
        local name,_,icon,count,kind,_,_,_,_,_,_,_,boss=UnitDebuff(token,i)
        if not name then break end
        if boss or (not best and kind and kind~="") then best,stacks=icon,count end
        if boss then break end
       end
       if best then
        local size=math.min(style.effectSize,f:GetHeight()*scale-2)
        local x=IsInRaid() and right-size-1 or right+3
        local effect=label(x,y*scale,size,size,best)
        effect.icon:SetDesaturated(false);effect.icon:SetAlpha(1)
        effect.text:SetText(stacks and stacks>1 and stacks or "")
       end
      end
      if holder==ElvUF_Raid40 and f:GetTop()-y<=13.5 then
       raidText(f.Name);raidText(f.Health.value)
      end
      -- ElvUI owns per-unit health, range and threat transitions.
     end
    end
   end
  end
 end
end
 local examples={
  {'WARRIOR','Warrior',92,'OK','~48',nil,nil,'~14','~95'},
  {'DRUID','Druid',71,nil,'~23','~36','OK',nil,'~80'},
  {'HUNTER','Hunter',100,'~12','OK',nil,nil,nil,nil},
  {'MAGE','Mage',84,'~7','~95',nil,nil,nil,nil},
  {'ROGUE','Rogue',96,'~OK','~60',nil,nil,nil,nil},
 }
 local spells={
  {6552,871,nil,nil,46968,97462},
  {nil,22812,102342,88423,nil,740},
  {147362,186265},
  {2139,45438},
  {1766,31224},
 }
local function statusForRow(m,category,now)
 if not m.sample then return G:Status(m.guid,category,now) end
 for index,key in ipairs(columns) do
  if category==key then
   local spell=spells[m.sample][index]
   if not spell then return end
   local seconds=tonumber(examples[m.sample][index+3]:match('%d+')) or 0
   local left=math.max(0,seconds-math.floor(now-m.started))
   return spell,left==0 and 'OK' or '~'..left,left
  end
 end
end
local function shownInHud(id)
 if not WeakAuras or not WeakAuras.GetRegion or not ReboundAuraPackages then return false end
 local defs=ReboundAuraPackages[playerSpec()]
 for _,d in ipairs(defs and defs.trackers or {}) do
  if d.castId==id then
   local r=WeakAuras.GetRegion(d.id)
   if r and r.toShow and r:IsVisible() and r:GetEffectiveAlpha()>.05 then return true end
  end
 end
 return false
end
local function drawParty(rows,now)
 local visibleCategories=role()=='HEALER' and {'kick','defensive','dispel'} or {'kick','defensive'}
 local style=ReboundPreferences and ReboundPreferences.current
 if style and style.party then
  visibleCategories={}
  for category in style.order:gmatch('%a+') do
   if style[category] then visibleCategories[#visibleCategories+1]=category end
  end
 end
 local size=style and style.party and style.iconSize or layout:Size('partyCD')
 local stride=size+2
 for _,row in ipairs(rows) do
  local m=row.m
  if m.sample or (UnitIsConnected(m.unit) and not UnitIsDeadOrGhost(m.unit)) then
   local icons={}
   for _,category in ipairs(visibleCategories) do
    if m.sample or category=='kick' then
     local id,text,left=statusForRow(m,category,now)
     if id then icons[#icons+1]={id,text,left} end
    else
     local baseline=guess(m,category)
     for _,id in ipairs(ordered[category]) do
      local show
      if m.me then show=learned(id)
      else
       show=id==baseline or (m.class=='DEATHKNIGHT' and id==48707)
        or (m.talents and m.talents[id]) or (m.ends[id] or 0)>now
        or (category=='defensive' and m.ends[id])
        or (m.last[category]==id and not baseline and category~='cc')
      end
      if show and not (m.me and category=='defensive' and shownInHud(id)) then icons[#icons+1]={id,timer(m,id,now)} end
     end
    end
   end
   -- Grow away from the mouseover target. The kick stays next to health.
   local perRow=math.max(1,math.floor((row.left-2)/stride))
   local wrap=#icons>perRow and row.top-row.y>=size
   for i,icon in ipairs(icons) do
    local line=math.floor((i-1)/perRow)
    local x=row.left-size-4-((i-1)%perRow)*stride
    if x>=0 and (line==0 or (line==1 and wrap)) then
     badge(x,row.y+(wrap and (size/2-size*line) or 0),icon[1],icon[2],icon[3],size)
    end
   end
  end
 end
end
local function drawRaid(rows,now,party)
 local x,top,w,k=layout:GroupPosition(party and 'groupCD' or 'raidList')
 local size=math.floor(21*k)
 local width=w-size-2
  local caption=G.preview and 'TEST   Battle rez 1/3    Lust lock 1:40' or G:Shared(now)
  label(x,top-size/2,w,size).text:SetText(caption)
  top=top-size-3
 local list={}
 local rank={raid=1,external=2}
 for _,row in ipairs(rows) do
  local m=row.m
  if m.sample or (UnitIsConnected(m.unit) and not UnitIsDeadOrGhost(m.unit)) then
   for _,category in ipairs({'raid','external'}) do
    local id,text,left=statusForRow(m,category,now)
    if id then list[#list+1]={m=m,id=id,text=text,left=left,rank=rank[category]} end
    for other,expires in pairs(m.ends) do
     if other~=id and categories[other]==category and expires>now and (not m.me or learned(other)) then
      local value,rem=timer(m,other,now)
      list[#list+1]={m=m,id=other,text=value,left=rem,rank=rank[category]}
     end
    end
   end
  end
 end
 table.sort(list,function(a,b)
  if a.rank~=b.rank then return a.rank<b.rank end
  if not party and (a.left or -1)~=(b.left or -1) then return (a.left or -1)>(b.left or -1) end
  if a.m.guid~=b.m.guid then return a.m.guid<b.m.guid end
  return a.id<b.id
 end)
 for i=1,math.min(7,#list) do
  local entry=list[i];local y=top-size/2-(i-1)*(size+2)
  badge(x,y,entry.id,entry.text,entry.left,size)
  local f=label(x+size+2,y,width,size)
  local spell=GetSpellInfo(entry.id) or ''
  f.text:SetWordWrap(false)
  f.text:SetText(entry.m.name..'  /  '..spell)
 end
 if #list>7 then label(x,top-7*(size+2)-8,size+84,16).text:SetText('+'..(#list-7)..' more') end
end
-- Keep the inset opaque. The underlying portrait is never used as artwork.
local function iconProfile()
 local db=profile()
 if db and (enabled() or db.reboundPve) then return db end
end
local atlas='Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes'
local function classIcon(f,unit,db)
 if not f then return end
 local config=db and db.unitframe and db.unitframe.units and db.unitframe.units[unit]
 local slot=config and config.portrait
 local icon=f.reboundClassIcon
 if not (slot and slot.enable and slot.style=='2D' and not slot.overlay and (db.reboundPve or slot.width==32 or slot.width==insetWidth(config.height))
  and f.Portrait2D and f.Portrait==f.Portrait2D and not f.USE_PORTRAIT_OVERLAY) then
  if icon then icon:Hide();f.reboundInset:Hide();f.reboundLevel:Hide() end
  return
 end
 if not icon then
  local inset=f:CreateTexture(nil,'OVERLAY',nil,4)
  inset:SetAllPoints(f.Portrait2D)
  inset:SetColorTexture(.047,.056,.072,1)
  f.reboundInset=inset
  icon=f:CreateTexture(nil,'OVERLAY',nil,5)
  icon:SetTexture(atlas)
  icon:SetAllPoints(inset)
  icon:SetVertexColor(.82,.82,.82)
  f.reboundClassIcon=icon
  f.reboundLevel=(f.RaisedElementParent or f):CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
  f.reboundLevel:SetPoint('CENTER',inset,'CENTER',0,0)
 end
 f.reboundInset:Show()
 local _,class=UnitClass(unit)
 local coords=UnitIsPlayer(unit) and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]
 if coords then
  icon:SetTexture(atlas)
  f.reboundLevel:Hide()
  icon:SetTexCoord(coords[1]+.015,coords[2]-.015,coords[3]+.015,coords[4]-.015)
  icon:Show()
 elseif db.reboundPve and unit=='target' then
  f.reboundLevel:Hide()
  icon:SetTexture('Interface\\TargetingFrame\\UI-TargetingFrame-Skull')
  icon:SetTexCoord(0,1,0,1)
  icon:Show()
 else
  icon:Hide()
  local level=UnitLevel(unit)
  f.reboundLevel:SetText(level and level>0 and tostring(level) or '??')
  f.reboundLevel:Show()
 end
end

-- A separate layer leaves ElvUI's live class, reaction and threat colors intact.
-- Text sits on RaisedElementParent above the tint, not under it.
local function shade(bar,on,power)
 if not bar then return end
 local tint=bar.reboundTint
 if not on then
  if tint then tint:Hide() end
  return
 end
 if not tint then
  tint=bar:CreateTexture(nil,'OVERLAY',nil,-7)
  tint:SetAllPoints(bar)
  tint:SetColorTexture(.012,.018,.028,1)
  bar.reboundTint=tint
 end
 local r,g,b=bar:GetStatusBarColor()
 local light=.213*r+.715*g+.072*b
 tint:SetAlpha(power and .18 or .12+.29*light)
 tint:Show()
end
local function textSize(height)
 return math.max(11,math.min(15,math.floor((height or 34)*.35+.5)))
end
local function compactText(label,on,wanted)
 if not label then return end
 local face,size,flags=label:GetFont()
 if not face or not size then return end
 local managed=label.reboundAppliedSize and math.abs(size-label.reboundAppliedSize)<.1
 if on and (managed or math.abs(size-14)<.1 or (type(on)=="table" and on.reboundPve and math.abs(size-12)<.1)) then
  if not managed then label.reboundOriginalSize=size end
  if size~=wanted then label:SetFont(face,wanted,flags) end
  label.reboundAppliedSize=wanted
 elseif label.reboundOriginalSize then
  if managed then label:SetFont(face,label.reboundOriginalSize,flags) end
  label.reboundOriginalSize=nil;label.reboundAppliedSize=nil
 end
end
local function mainFrame(f,unit,db)
 if not f then return end
 classIcon(f,unit,iconProfile())
 shade(f.Health,db)
 shade(f.Power,db,true)
 local cfg=db and db.unitframe and db.unitframe.units[unit]
 local font=textSize(cfg and cfg.height)
 compactText(f.Name,db,font)
 compactText(f.Health and f.Health.value,db,font-1)
 compactText(f.Power and f.Power.value,db,font)
 if db then soften(f) end
end
local function petText(f,db)
 if not f then return end
 local units=db and db.unitframe and db.unitframe.units or {}
 local main=textSize(units.player and units.player.height)
 local height=units.pet and units.pet.height or 26
 local font=math.max(9,math.min(main-1,12,math.floor(height*.38+.5)))
 compactText(f.Name,db,font)
 compactText(f.Health and f.Health.value,db,font)
 compactText(f.Power and f.Power.value,db,font)
end
-- Move an unprotected preview only. Commit once on release to the very
-- same mover ElvUI edits, preserving its anchor, orientation and UI scale.
local function groupMover(name)
 local db,E=profile()
 local f=_G[name]
 if enabled() and db and E.db==db and E.SaveMoverPosition and f and
    f:GetLeft() and f:GetBottom() and not (E.DisabledMovers and E.DisabledMovers[name]) then
  return f,E
 end
end
-- Only expose active movers from a Rebound-owned ElvUI profile.
function G:MapFrames(add)
 local function include(name,label,style)
  local f,E=groupMover(name)
  if f and f.GetWidth and (f:GetWidth() or 0)>1 and (f:GetHeight() or 0)>1 then
   local scale=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
   local x,y=f:GetCenter()
   if x and y then
    add(name,{label='ElvUI '..label,elv=f,style=style,profile=E.db},
     {x=x*scale-UIParent:GetWidth()/2,y=y*scale-UIParent:GetHeight()/2,
      w=f:GetWidth()*scale,h=f:GetHeight()*scale,enabled=true,locked=true})
   end
  end
 end
 local db=profile()
 if not db then return end
 local units=db.unitframe and db.unitframe.units or {}
 for _,key in ipairs({'player','target',5,20,40}) do
  local def=frameTypes[key]
  if units[def.key] and units[def.key].enable~=false then
   include('ElvUF_'..def.name..'Mover',def.name,def.key)
  end
 end
 for _,name in ipairs({'Pet','Focus','TargetTarget'}) do
  local cfg=units[name:lower()]
  if cfg and cfg.enable~=false then include('ElvUF_'..name..'Mover',name) end
 end
 for i=1,6 do
  local config=db.actionbar and db.actionbar['bar'..i]
  if config and config.enabled then include('ElvAB_'..i,'Bar '..i) end
 end
 if db.auras and db.auras.enable then
  include('BuffsMover','Buffs')
  include('DebuffsMover','Debuffs')
 end
end
function G:MoveMapped(name,meta,c,check)
 local f,E=groupMover(name)
 if f~=meta.elv or not E or E.db~=meta.profile or InCombatLockdown() then return false end
 local point,anchor,relative,x,y=f:GetPoint()
 if not point or not anchor or not anchor:GetName() then return false end
 if check then
  local saved=E.db.movers and E.db.movers[name]
  local styles=E.db.reboundFrameStyle
  local style=styles and styles[meta.style]
  local moved=style and style.moved
  return function()
   f:ClearAllPoints()
   f:SetPoint(point,anchor,relative,x,y)
   if E.db.movers then E.db.movers[name]=saved end
   if style then style.moved=moved
   elseif meta.style and E.db.reboundFrameStyle then E.db.reboundFrameStyle[meta.style]=nil end
  end
 end
 local ratio=UIParent:GetEffectiveScale()/f:GetEffectiveScale()
 local cx,cy=f:GetCenter()
 f:ClearAllPoints()
 f:SetPoint(point,anchor,relative,x+(c.x+UIParent:GetWidth()/2)*ratio-cx,y+(c.y+UIParent:GetHeight()/2)*ratio-cy)
 E:SaveMoverPosition(name)
 if not meta.style then return true end
 E.db.reboundFrameStyle=E.db.reboundFrameStyle or {}
 local styles=E.db.reboundFrameStyle
 styles[meta.style]=styles[meta.style] or {}
 styles[meta.style].moved=true
 return true
end
local pendingResize
function G:AdjustFrame(field,delta)
 if not layout.open or not self.preview or InCombatLockdown() or layout.drag then return end
 local def=frameTypes[self.preview.count]
 local db=enabled() and profile()
 local cfg=db and db.unitframe and db.unitframe.units[def.key]
 if not cfg or cfg.enable==false then return end
 db.reboundFrameStyle=db.reboundFrameStyle or {}
 local style=frameStyle(db,def.key) or {}
 db.reboundFrameStyle[def.key]=style
 if field=='opacity' then
  style.opacity=math.max(20,math.min(100,opacity(db,def.key)+delta*5))
 else
  local w,h=cfg.width or def.width,cfg.height or def.height
  if field=='reset' then
   w,h=dimensions(def);style.opacity=nil
  elseif field=='width' then
   w=math.max(def.minW,math.min(def.maxW,w+delta*2))
  elseif field=='height' then
   h=math.max(def.minH,math.min(def.maxH,h+delta*2))
  else return end
  -- Explicit edits supersede the legacy automatic height migration.
  style.resized=field~='reset'
  local backup=db.reboundGroupDefaults
  local path='unitframe.units.'..def.key..'.'
  if backup then backup[path..'height']=nil;backup[path..'width']=nil end
  if self.preview.single and cfg.castbar and cfg.castbar.width==cfg.width then
   cfg.castbar.width=w
   if backup then backup[path..'castbar.width']=nil end
  end
  cfg.width=w;cfg.height=h
  pendingResize=db
 end
 self:LayoutChanged()
end
local function frameValues(demo,db,cfg,w,h,percent)
 local controls=layout.controls
 if not db or not db.unitframe.units[frameTypes[demo.count].key] or cfg.enable==false then
  controls.box:Hide();layout.panel:SetHeight(294)
  return
 end
 controls.title:SetText(frameTypes[demo.count].name..'  /  ElvUI profile')
 controls.width.value:SetText(w..' px')
 controls.height.value:SetText(h..' px')
 controls.opacity.value:SetText(percent..'%')
 layout.panel:SetHeight(378);controls.box:Show()
end
local function groupHandle()
 local f=CreateFrame('Frame',nil,UIParent)
 f:SetFrameStrata('DIALOG');f:EnableMouse(true);f:SetMovable(true)
 f:SetClampedToScreen(true);f:RegisterForDrag('LeftButton')
 f:SetBackdrop({edgeFile='Interface/Buttons/WHITE8X8',edgeSize=1})
 f:SetBackdropBorderColor(.19,.78,.78,1)
 f:SetScript('OnDragStart',function()
  if not layout.open or InCombatLockdown() or layout.drag or not groupMover(f.key) then return end
  layout.drag=f;f:StartMoving()
 end)
 f:SetScript('OnUpdate',function(_,dt)
  if layout.drag~=f then return end
  f.elapsed=(f.elapsed or 0)+dt
  if f.elapsed>=.033 then f.elapsed=0;G:Draw() end
 end)
 f:SetScript('OnDragStop',function()
  if layout.drag~=f then return end
  f:StopMovingOrSizing();layout.drag=nil
  local mover,E=groupMover(f.key)
  if layout.open and not InCombatLockdown() and mover and mover==f.source then
   local point,anchor,relative,x,y=mover:GetPoint()
   if point and anchor and anchor:GetName() then
    local ratio=UIParent:GetEffectiveScale()/mover:GetEffectiveScale()
    local dx=f:GetLeft()*ratio-mover:GetLeft()
    local dy=f:GetBottom()*ratio-mover:GetBottom()
    mover:ClearAllPoints()
    mover:SetPoint(point,anchor,relative,x+dx,y+dy)
    E:SaveMoverPosition(f.key)
    local demo=G.preview
    if demo and frameTypes[demo.count] then
     local styles=E.db.reboundFrameStyle or {}
     E.db.reboundFrameStyle=styles
     local key=frameTypes[demo.count].key
     styles[key]=styles[key] or {}
     styles[key].moved=true
    end
   end
  end
  G:Draw()
 end)
 return f
end
local function editPosition(kind,x,y,width,height)
 local key='ElvUF_'..kind..'Mover'
 local mover=groupMover(key)
 local f=layout.group
 if not mover then
  if f then f:Hide() end
  layout.note:SetText(layout.controls.box:IsShown() and 'Frame settings available. ElvUI mover is inactive.'
   or 'Preview only. Enable Group tools and the Rebound profile.')
  return x,y
 end
 if not f then f=groupHandle();layout.group=f end
 if layout.drag==f then return f:GetLeft(),f:GetBottom() end
 f.key=key;f.source=mover
 f:ClearAllPoints();f:SetSize(width,height)
 f:SetPoint('BOTTOMLEFT',UIParent,'BOTTOMLEFT',x,y);f:Show()
 layout.note:SetText('Drag the outlined frame. Saved to the ElvUI profile.')
 return x,y
end
-- A movable stand-in keeps the target editable even without a selected unit.
local function previewUnit(demo,db)
 local key=demo.count
 local def=frameTypes[key]
 local cfg=db and db.unitframe and db.unitframe.units[key] or {}
 local w,h=cfg.width or def.width,cfg.height or def.height
 local percent=opacity(db,key)
 local x,y=UIParent:GetWidth()/2+(key=='player' and -250 or 250)-w/2,280
 local mover=db and _G['ElvUF_'..def.name..'Mover']
 if mover and mover:GetLeft() and mover:GetBottom() then
  local scale=mover:GetEffectiveScale()/UIParent:GetEffectiveScale()
  x,y=mover:GetLeft()*scale,mover:GetBottom()*scale
  w,h=w*scale,h*scale
 end
 frameValues(demo,db,cfg,cfg.width or def.width,cfg.height or def.height,percent)
 x,y=editPosition(def.name,x,y,w,h)
 local f=demo.frames[1]
 local live=_G['ElvUF_'..def.name]
 if mover and live and live:IsVisible() and not layout.drag then
  if f then f:Hide() end
  return
 end
 if not f then
  f=CreateFrame('Frame',nil,UIParent);f:SetFrameStrata('HIGH');f:EnableMouse(false)
  local bg=f:CreateTexture(nil,'BACKGROUND');bg:SetAllPoints();bg:SetColorTexture(.025,.035,.05,.98)
  f.fill=f:CreateTexture(nil,'ARTWORK');f.fill:SetPoint('TOPLEFT',1,-1)
  f.power=f:CreateTexture(nil,'ARTWORK');f.power:SetPoint('BOTTOMLEFT',1,1)
  f.power:SetColorTexture(.13,.34,.58,.96)
  f.text=f:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');f.text:SetAllPoints()
  demo.frames[1]=f
 end
 local player=key=='player'
 f:ClearAllPoints();f:SetPoint('BOTTOMLEFT',UIParent,'BOTTOMLEFT',x,y)
 f:SetSize(w,h);f:SetAlpha(percent/100)
 f.fill:SetSize((w-2)*.85,h-8)
 f.fill:SetColorTexture(player and .12 or .55,player and .41 or .18,player and .45 or .19,.9)
 f.power:SetSize((w-2)*.62,5)
 f.text:SetFont(STANDARD_TEXT_FONT,textSize(h),'OUTLINE')
 f.text:SetText(def.name..'   2.3M - 85%')
 f:Show()
end
-- Unprotected sample rows use the same cooldown rendering as real members.
-- Do not enter ElvUI HeaderConfig or inject fake units into the live roster.
local function previewRows(demo,db)
 local raid=demo.count>5
 local kind=not raid and 'Party' or demo.count==40 and 'Raid40' or 'Raid'
 local cfg=db and db.unitframe and db.unitframe.units[kind:lower()] or {}
 local large=demo.count==40
 local key=raid and 'raidDebuff' or 'partyDebuff'
 local visible=layout:Enabled(key)
 local style=ReboundPreferences and ReboundPreferences.current
 if style and ReboundBars then visible=style.groupEffects end
 local size=layout:Size(key,large and 16 or raid and role()=='HEALER' and 20 or 18)
 local def=frameTypes[demo.count]
 if style and style.groupEffects then size=style.effectSize end
 local w,h=cfg.width or def.width,cfg.height or def.height
 local percent=opacity(db,def.key)
 local gap=(large or not raid and db and db.reboundHudRevision==2) and 2 or 4
 local dx,dy=w+(cfg.horizontalSpacing or gap),h+(cfg.verticalSpacing or gap)
 local groups=large and (cfg.groupsPerRowCol or 2) or 1
 local gutter=cfg.groupSpacing or 4
 local x,y=raid and 132 or UIParent:GetWidth()/2-392,380
 local mover=db and _G['ElvUF_'..kind..'Mover']
 if mover and mover:GetLeft() and mover:GetBottom() then
  local scale=mover:GetEffectiveScale()/UIParent:GetEffectiveScale()
  x=mover:GetLeft()*scale;y=mover:GetBottom()*scale
 end
 local width=(math.ceil(demo.count/(5*groups))-1)*dx+w
 local height=(5*groups-1)*dy+h+gutter*(groups-1)
 x=math.max(0,math.min(x,UIParent:GetWidth()-width))
 y=math.max(0,math.min(y,UIParent:GetHeight()-height))
 if layout.open then
  frameValues(demo,db,cfg,w,h,percent)
  x,y=editPosition(kind,x,y,width,height)
 end
 local rows={}
 for i=1,demo.count do
  local group=math.floor((i-1)/5)
  local col=math.floor(group/groups)
  local index=(i-1+group)%5+1
  local d=examples[index]
  local color=RAID_CLASS_COLORS and RAID_CLASS_COLORS[d[1]] or {r=.42,g=.65,b=.77}
  local left,cy=x+col*dx,y+((i-1)%5)*dy+h/2+(group%groups)*(5*dy+gutter)
  local hp=d[3]-group*3
  local name=d[2]..(raid and ' '..(group+1) or '')
  local bar=demo.frames[i]
  if not bar then
   bar=CreateFrame('Frame',nil,UIParent)
   bar:SetFrameStrata('MEDIUM');bar:EnableMouse(false)
   local bg=bar:CreateTexture(nil,'BACKGROUND');bg:SetAllPoints();bg:SetColorTexture(.025,.035,.05,.96)
   bar.fill=bar:CreateTexture(nil,'ARTWORK');bar.fill:SetPoint('LEFT',1,0)
   bar.name=bar:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
   bar.value=bar:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
   bar.debuff=bar:CreateTexture(nil,'OVERLAY')
   demo.frames[i]=bar
  end
  bar:ClearAllPoints();bar:SetPoint('LEFT',UIParent,'BOTTOMLEFT',left,cy);bar:SetSize(w,h)
  bar.name:ClearAllPoints();bar.name:SetPoint('TOPLEFT',large and 3 or 4,large and -1 or -3)
  bar.value:ClearAllPoints();bar.value:SetPoint('BOTTOMRIGHT',raid and visible and (-size-(large and 5 or 6)) or -4,large and 1 or 3)
  if bar.large~=large then
   bar.large=large
   bar.name:SetFont(STANDARD_TEXT_FONT,large and 10 or 11,'OUTLINE')
   bar.value:SetFont(STANDARD_TEXT_FONT,large and 10 or 11,'OUTLINE')
  end
  local tint=ReboundHUD and ReboundHUD.MatteClass and ReboundHUD:MatteClass(d[1])
  bar.fill:SetSize((w-2)*hp/100,h-2)
  if tint then bar.fill:SetColorTexture(tint[1],tint[2],tint[3],1)
  else bar.fill:SetColorTexture(color.r,color.g,color.b,.78) end
  bar.name:SetText(name)
  bar.value:SetText(raid and (hp==100 and '' or '-'..(100-hp)..'k') or string.format('%.1fM - %d%%',3*hp/100,hp))
  bar.debuff:Hide()
  if visible and (index==2 or index==4) then
   bar.debuff:ClearAllPoints()
   bar.debuff:SetSize(size,size)
   if raid then bar.debuff:SetPoint('RIGHT',-2,0)
   else bar.debuff:SetPoint('LEFT',bar,'RIGHT',2,0) end
   bar.debuff:SetTexture(GetSpellTexture(index==2 and 589 or 980))
   bar.debuff:Show()
  end
  bar:SetAlpha(percent/100);bar:Show()
  rows[i]={left=left,x=left+w,top=cy+h/2,y=cy,
   m={name=name,sample=index,guid='example'..i,started=demo.started,ends={}}}
 end
 return rows
end
function G:PreviewGroup(count,previewRole)
 if layout.group then
  if layout.drag==layout.group then layout.group:StopMovingOrSizing();layout.drag=nil end
  layout.group:Hide()
 end
 if self.preview then
  for _,bar in ipairs(self.preview.frames) do bar:Hide() end
  self.preview=nil
 end
 if count and frameTypes[count] then
  local single=type(count)=='string'
  if single and not layout.open then return end
  self.previewFrames=self.previewFrames or {}
  self.unitPreviewFrames=self.unitPreviewFrames or {}
  self.preview={count=count,role=previewRole,started=GetTime(),single=single,frames=single and self.unitPreviewFrames or self.previewFrames}
 end
 self:Draw()
end
function G:Draw()
 used=0
 local applied=enabled() and profile()
 if not ReboundBars then
 mainFrame(ElvUF_Player,'player',applied)
 mainFrame(ElvUF_Target,'target',applied)
 petText(ElvUF_Pet,applied)
 if applied then
  soften(ElvUF_Focus)
  soften(ElvUF_Pet);soften(ElvUF_TargetTarget)
 elseif next(alpha) then resetAlpha() end
 end
 local native=nativeGroup()
 local raidLive=enabled() and self.mode~='Solo' and IsInRaid() and layout:Enabled('raidList')
 if self.preview or ((applied or native or raidLive) and self.mode and self.mode~='Solo') then
  local rows={}
  if self.preview and self.preview.single then previewUnit(self.preview,applied)
  elseif self.preview then rows=previewRows(self.preview,applied)
  elseif raidLive and not native then
   for _,m in pairs(members) do rows[#rows+1]={m=m} end
  elseif native then collect(native,rows,true)
  else collect(ElvUF_Party,rows);collect(ElvUF_Raid,rows);collect(ElvUF_Raid40,rows) end
  if #rows>0 then
   local now=GetTime()
   local raid=(not self.preview and (self.mode=='Raid' or IsInRaid())) or #rows>5
   if raid then
    if layout:Enabled('raidList') then drawRaid(rows,now,false) end
   else
    if layout:Enabled('partyCD') then drawParty(rows,now) end
    if layout:Enabled('groupCD') then drawRaid(rows,now,true) end
   end
  end
 end
 for i=used+1,#pool do if pool[i]:IsShown() then pool[i]:Hide() end end
end

local events=CreateFrame('Frame')
local dirty=true
function G:LayoutChanged()
 dirty=true
 self:Draw()
end
local function syncOpacity(db)
 -- One opacity writer on the header. Never touch individual group members.
 if db and enabled() then
  local function apply(holder,key)
   local percent=opacity(db,key)
   if holder and (percent~=100 or alpha[holder]) then fade(holder,percent/100) end
  end
  apply(ElvUF_Party,'party');apply(ElvUF_Raid,'raid');apply(ElvUF_Raid40,'raid40')
  apply(ElvUF_Player,'player');apply(ElvUF_Target,'target')
 end
end
local function syncStyle()
 if InCombatLockdown() then return end
 local db,E=profile()
 if db and (G:Style(db,role(),enabled()) or pendingResize==db) then E:UpdateAll(true) end
 pendingResize=nil
 syncOpacity(db)
 dirty=false
end
function G:Toggle()
 if InCombatLockdown() then error('Leave combat before changing group frames.') end
 ReboundSettings=ReboundSettings or {}
 ReboundSettings.groupTools=not enabled()
 if not enabled() then
  self:Finish('Tracking stopped');members={};owners={};resetAlpha()
  if self.Stops then self.Stops:Sync(nil) end
 else self:Roster('PLAYER_ENTERING_WORLD') end
 syncStyle();self:Draw()
end
-- This preview belongs to the dialog only. It never registers units, writes
-- observations to the report or interacts with protected ElvUI headers.
local function partyExample(parent)
 local f=CreateFrame('Frame',nil,parent)
 f:SetPoint('TOPLEFT',24,-184);f:SetSize(652,176)
 local function caption(x,y,w,text)
  local t=f:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
  t:SetPoint('TOPLEFT',x,-y);t:SetSize(w,18);t:SetFont(STANDARD_TEXT_FONT,11,'OUTLINE');t:SetText(text)
 end
 local function rect(x,y,w,h,r,g,b,opacity)
  local t=f:CreateTexture(nil,'BACKGROUND')
  t:SetPoint('TOPLEFT',x,-y);t:SetSize(w,h);t:SetColorTexture(r,g,b,opacity)
 end
 caption(120,0,98,'Cooldowns')
 caption(220,0,204,'PARTY PREVIEW  /  SAMPLE DATA')
 caption(426,0,64,'Debuffs')
 for i,d in ipairs(examples) do
  local y=22+(i-1)*30
  local color=RAID_CLASS_COLORS and RAID_CLASS_COLORS[d[1]] or {r=.42,g=.65,b=.77}
  rect(220,y,204,26,.055,.075,.1,.72)
  local tint=ReboundHUD and ReboundHUD.MatteClass and ReboundHUD:MatteClass(d[1])
  if tint then rect(220,y,204*d[3]/100,26,tint[1],tint[2],tint[3],1)
  else rect(220,y,204*d[3]/100,26,color.r,color.g,color.b,.87) end
  caption(224,y+4,92,d[2]);caption(360,y+4,60,d[3]..'%')
  if i==2 or i==4 then
   local icon=f:CreateTexture(nil,'ARTWORK')
   icon:SetPoint('TOPLEFT',426,-y-4);icon:SetSize(18,18)
   icon:SetTexture(i==2 and 'Interface/Icons/Spell_Shadow_ShadowWordPain' or 'Interface/Icons/Spell_Nature_CorrosiveBreath')
  end
  local x=218
  for col=1,#columns do
   local text=d[3+col]
   if text then
    x=x-24
    local ready=text:find('OK',1,true)
    local icon=f:CreateTexture(nil,'ARTWORK')
    icon:SetPoint('TOPLEFT',x,-y-2);icon:SetSize(22,22);icon:SetTexCoord(.08,.92,.08,.92)
    local texture=GetSpellTexture(spells[i][col])
    icon:SetTexture(texture);icon:SetDesaturated(not ready);icon:SetAlpha(ready and .85 or .46)
    caption(x,y+4,22,ready and '|cff73ffa6'..text..'|r' or text)
   end
  end
 end
 return f
end
function G:UpdatePanel()
 local hint='Use Edit Mode for unit frames. Raid cooldowns are a separate optional panel.'
 self.status:SetText((enabled() and 'ON' or 'OFF')..'    /    '..(self.mode or 'Solo')..'    /    '..role()..'    /    '..hint)
 if enabled() and self.mode=='Solo' and not ReboundGroupRun then
  self.now:SetText('');self.sample:Show()
 else
  self.sample:Hide();self.now:SetText('CURRENT DUNGEON\n'..self:Report(ReboundGroupRun))
 end
 self.previous:SetText('LAST DUNGEON\n'..self:Report(ReboundLastGroupRun))
end
function G:Show()
 if not self.frame then
  local f=CreateFrame('Frame','ReboundGroupPanel',UIParent)
  self.frame=f;f:SetSize(700,582);f:SetPoint('CENTER');f:SetFrameStrata('DIALOG')
  f:EnableMouse(true);f:SetClampedToScreen(true);ReboundUI:Panel(f)
  local function line(style,y,h)
   local t=f:CreateFontString(nil,'OVERLAY',style)
   t:SetPoint('TOPLEFT',24,-y);t:SetSize(652,h);t:SetJustifyH('LEFT');t:SetJustifyV('TOP')
   return t
  end
  line('GameFontHighlightLarge',22,26):SetText('REBOUND / UNIT FRAMES & GROUP TOOLS')
  self.status=line('GameFontNormal',60,44)
  line('GameFontHighlight',106,90):SetText('Raid list is off by default. Use /rb raidcd to enable and position it. Party: interrupts, defenses and healer dispels. Group cooldowns: raid saves, externals, battle rez and personal lust lock.\nOK = off cooldown. ~ = estimated from a group cast. ? = unconfirmed. Lust lock is your exhaustion timer. Battle rez uses shared client charges when available.')
  self.now=line('GameFontHighlightSmall',202,118)
  self.sample=partyExample(f)
  self.previous=line('GameFontHighlightSmall',368,118)
  line('GameFontDisableSmall',490,34):SetText('Dungeon casts and channels are automatic. ~ = estimate. Seen = previous stun success here. No messages are sent.')
  local function button(x,text,fn)
   local b=ReboundUI:NewButton(f);b:SetSize(210,32);b:SetPoint('BOTTOMLEFT',x,18)
   b:SetText(text);b:SetScript('OnClick',fn);return b
  end
  self.toggle=button(24,'Group frames',function()
   local ok,err=pcall(G.Toggle,G)
   if ok then G:Show() else G.status:SetText(tostring(err)) end
  end)
  button(245,'Raid tools / ExRT',function()
   local ok,err=pcall(ReboundNativeWorkspace.OpenTool,ReboundNativeWorkspace,'/exrt')
   if ok then f:Hide() else G.status:SetText(tostring(err)) end
  end)
  button(466,'Back',function()f:Hide();if not InCombatLockdown() then ReboundNativeWorkspace:Show() end end)
  local close=ReboundUI:NewButton(f);close:SetPoint('TOPRIGHT',-5,-5);ReboundUI:Close(close,f)
 end
 self.toggle:SetText(enabled() and 'Disable group tools' or 'Enable group tools')
 self:UpdatePanel()
 self.frame:Show()
end
for _,name in ipairs({'PLAYER_ENTERING_WORLD','GROUP_ROSTER_UPDATE','PLAYER_SPECIALIZATION_CHANGED',
 'ZONE_CHANGED_NEW_AREA','CHALLENGE_MODE_START','CHALLENGE_MODE_RESET','CHALLENGE_MODE_COMPLETED',
 'UI_SCALE_CHANGED','DISPLAY_SIZE_CHANGED','PLAYER_REGEN_ENABLED','UNIT_PET','INSPECT_READY','PLAYER_TARGET_CHANGED','PLAYER_TALENT_UPDATE'}) do events:RegisterEvent(name) end
events:SetScript('OnEvent',function(_,event,...)
 if event=='PLAYER_TARGET_CHANGED' then
  if not ReboundBars then classIcon(ElvUF_Target,'target',iconProfile()) end
  return
 end
 if event=='COMBAT_LOG_EVENT_UNFILTERED' then
  if G.Stops and G.Stops.run then G.Stops:Log(...) end
  local _,kind,_,source,_,_,_,_,_,_,_,spell=...
  if kind=='SPELL_CAST_SUCCESS' or kind=='SPELL_INTERRUPT' or kind=='SPELL_DISPEL' then
   G:Observe(kind,source,spell,GetTime())
  end
  return
 end
 if event=='PLAYER_REGEN_ENABLED' then return end
 if event=='UI_SCALE_CHANGED' or event=='DISPLAY_SIZE_CHANGED' then dirty=true;return end
 if not enabled() then return end
 if event=='PLAYER_TALENT_UPDATE' then
  local me=members[UnitGUID('player')]
  if me then talents(me) end
  return
 end
 G:Roster(event)
 if event=='INSPECT_READY' then
  local guid=...
  local m=members[guid]
  if m and not m.me and UnitGUID(m.unit)==guid then talents(m) end
 elseif event=='PLAYER_ENTERING_WORLD' or event=='PLAYER_SPECIALIZATION_CHANGED' then
  dirty=true
 end
end)
local elapsed,check,active,previous=0,0,false,nil
events:SetScript('OnUpdate',function(_,dt)
 if G.Stops and G.Stops.run then G.Stops:Tick(dt) end
 elapsed=elapsed+dt;check=check+dt
 if elapsed<.25 then return end
 elapsed=0
 local db=profile()
 local changed=db~=previous
 if changed then resetAlpha();previous=db;dirty=true end
 if dirty then syncStyle()
 elseif db and enabled() and not InCombatLockdown() and
  ((ElvUF_Party and not alpha[ElvUF_Party] and opacity(db,'party')~=100) or
   (ElvUF_Raid and not alpha[ElvUF_Raid] and opacity(db,'raid')~=100) or
   (ElvUF_Raid40 and not alpha[ElvUF_Raid40] and opacity(db,'raid40')~=100)) then
  -- ElvUI may construct a header after initial profile activation.
  syncOpacity(db)
 end
 local inDungeon=G.Stops and G.Stops.run
 local listen=enabled() and G.mode~=nil and (G.mode~='Solo' or not not inDungeon)
 if listen~=active then
  if listen then events:RegisterEvent('COMBAT_LOG_EVENT_UNFILTERED')
  else events:UnregisterEvent('COMBAT_LOG_EVENT_UNFILTERED') end
  active=listen
 end
 if changed or (db and (enabled() or db.reboundPve)) or used>0 or next(alpha) or
  (G.mode and G.mode~='Solo' and (nativeGroup() or (IsInRaid() and layout:Enabled('raidList')))) then G:Draw() end
 if check>=2 then
  check=0
  if G.frame and G.frame:IsShown() then
   G:UpdatePanel()
  end
 end
end)
