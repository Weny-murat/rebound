-- Presentation is separate from DBM callbacks and the dungeon advisor.
ReboundTimerTools={}
local T,B=ReboundTimerTools,ReboundBossMods
local played={}
function T:Cue(cue,key,now)
 if not ReboundLayout:Enabled(cue=='Soon' and 'timers' or 'advice') or B:Data().sound==false or not PlaySoundFile then return end
 for k,expires in pairs(played) do if expires<now then played[k]=nil end end
 if played[key] then return end
 played[key]=now+60
 if now<(self.nextSound or 0) then return end
 self.nextSound=now+(cue=='Soon' and .32 or 1.2)
 PlaySoundFile('Interface\\AddOns\\ReboundBridge\\Cue'..cue..'.ogg','SFX')
end
local function text(parent,x,y,w,h,font)
 local f=parent:CreateFontString(nil,'OVERLAY',font or 'GameFontHighlight')
 f:SetPoint('TOPLEFT',x,-y);f:SetSize(w,h);f:SetJustifyH('LEFT')
 return f
end
local function button(parent,label,x,y,w,fn)
 local b=ReboundUI:NewButton(parent)
 b:SetSize(w,30);b:SetPoint('TOPLEFT',x,-y);b:SetText(label);b:SetScript('OnClick',fn)
 return b
end
local function bar(parent,x,y)
 local b=CreateFrame('Frame',nil,parent)
 b:SetScale(1.1);b:SetSize(210,20);b:SetPoint('TOPLEFT',x,-y);b:EnableMouse(false)
 local bg=b:CreateTexture(nil,'BACKGROUND');bg:SetAllPoints();bg:SetColorTexture(.02,.035,.05,.78)
 b.fill=b:CreateTexture(nil,'ARTWORK');b.fill:SetPoint('LEFT',20,0);b.fill:SetHeight(18)
 b.icon=b:CreateTexture(nil,'ARTWORK');b.icon:SetPoint('LEFT',1,0);b.icon:SetSize(18,18)
 b.name=text(b,24,0,141,20,'GameFontHighlightSmall');b.name:SetWordWrap(false)
 b.clock=text(b,166,0,40,20);b.clock:SetJustifyH('RIGHT')
 return b
end
local function paint(b,t,now)
 local left=t.due-now
 if left<=2 and not t.warned then
  t.warned=true
  if left>.3 then T:Cue('Soon','bar/'..tostring(t.spell)..'/'..tostring(t.due),now) end
 end
 b.icon:SetTexture(t.icon or GetSpellTexture(t.spell))
 b.name:SetText((t.override and 'RB  ' or '')..t.label)
 b.clock:SetText(('%.1f'):format(left))
 b.fill:SetWidth(math.max(1,189*math.min(1,left/(t.override or t.duration))))
 if left<=3 then b.fill:SetColorTexture(.71,.21,.12,.9)
 else b.fill:SetColorTexture(.05,.39,.42,.88) end
 b:Show()
end
local hud=CreateFrame('Frame',nil,UIParent)
hud:SetSize(231,95);ReboundLayout:Attach(hud,'timers')
for _,event in ipairs({'UI_SCALE_CHANGED','DISPLAY_SIZE_CHANGED','PLAYER_ENTERING_WORLD',
 'PLAYER_REGEN_DISABLED','ENCOUNTER_START','PLAYER_SPECIALIZATION_CHANGED'}) do
 hud:RegisterEvent(event)
end
hud:SetScript('OnEvent',function(_,event,unit) ReboundLayout:Event(event,unit) end)
hud:SetClampedToScreen(true);hud:EnableMouse(false)
local bars={}
for i=1,4 do bars[i]=bar(hud,0,22*(i-1));bars[i]:Hide() end
local elapsed=0
local function earlier(a,b)
 if a.due==b.due then return tostring(a.id or a.spell)<tostring(b.id or b.spell) end
 return a.due<b.due
end
local queue={}
-- Only suppress the same spell around the same deadline. Never modify
-- BigWigs, its queues, or a deliberate override in the Rebound editor.
local function alreadyTimed(entry,now)
 local spell=tonumber(entry.spell)
 if not ReboundBars or entry.override or not spell then return false end
 for _,name in ipairs({'BigWigsAnchor','BigWigsEmphasizeAnchor'}) do
  local anchor=_G[name]
  if anchor and anchor.bars then
   for bar in pairs(anchor.bars) do
    if type(bar)=='table' and bar.Get and bar.IsVisible and bar.remaining and bar:IsVisible() and
      tonumber(bar:Get('bigwigs:option'))==spell
      and math.abs(entry.due-now-bar.remaining)<1.5 then return true end
   end
  end
 end
end
-- Use screen coordinates so changing target never hides a running timer.
local function anchorTimer(b,index,near,right,bottom,top)
 local id=right and (near and -index or index+10) or index
 local k=1.1*ReboundLayout:Size('timers')/100
 if b.anchorIndex==id and b.tx==right and b.ty==bottom and b.tt==top and b.tk==k then return end
 b.anchorIndex,b.tx,b.ty,b.tt,b.tk=id,right,bottom,top,k
 b:ClearAllPoints()
 if right then
  local x=math.min(UIParent:GetWidth()-210*k-6,right+56)
  local y=near and top+4+(index-1)*22*k or bottom-28-(index-1)*22*k
  y=math.max(near and 0 or 20*k,math.min(UIParent:GetHeight()-(near and 20*k or 0),y))
  b:SetPoint(near and 'BOTTOMLEFT' or 'TOPLEFT',UIParent,'BOTTOMLEFT',x/k,y/k)
 else b:SetPoint('TOPLEFT',hud,'TOPLEFT',0,-22*(index-1)) end
end
hud:SetScript('OnUpdate',function(_,dt)
 elapsed=elapsed+dt
 if elapsed<.05 then return end
 elapsed=0
 local now=GetTime()
 if T.demo and (now>=T.demoEnd or B.encounter or InCombatLockdown()) then
  T:EndTest()
 end
 if T.demo then
  local step=math.min(#T.examples,1+math.floor((now-T.demoStart)/4))
  ReboundGroupTools.Stops:Alert(T.examples[step],now)
 end
 if not T.demo and not B.encounter and not T.visible then return end
 local list,shown={},{}
 for _,t in pairs(T.demo or B.active) do
  if t.due>now and (T.demo or t.override or B:Data().mirror) and (T.demo or not alreadyTimed(t,now)) then list[#list+1]=t;shown[t.spell]=true end
 end
 if not T.demo and B.encounter then
  for spell,t in pairs(B.native) do
   if not shown[spell] and t.due>now and (t.estimate or not B.connected or not B.dbmSeen) and not alreadyTimed(t,now) then list[#list+1]=t end
  end
 end
 table.sort(list,earlier)
 local compact=ReboundGuide and ReboundGuide.PveProfile and ReboundGuide:PveProfile()
 if compact or ReboundBars then
  local unique,last={},{}
  for _,entry in ipairs(list) do
   local prev=last[entry.spell]
   if not prev or entry.due-prev.due>.5 then
    unique[#unique+1]=entry
    if entry.spell then last[entry.spell]=entry end
   end
  end
  list=unique
 end
 T.visible=#list>0
 -- Keep the four nearest deadlines. Close gaps without inserting a new bar
 -- above one the player is already reading.
 local selected,slots={},{}
 for i=1,math.min(4,#list) do selected[list[i]]=true end
 for _,entry in ipairs(queue) do
  if selected[entry] then slots[#slots+1]=entry;selected[entry]=nil end
 end
 for i=1,math.min(4,#list) do
  if selected[list[i]] then slots[#slots+1]=list[i] end
 end
 queue=slots
 local row,soon=0,0
 local right,bottom,top
 if compact and not ReboundLayout:Moved('timers') and not ReboundLayout.open then
  local left,y,x,t=ReboundLayout:TargetBounds()
  if x then T.lastTarget={x,y,t} end
  if T.lastTarget then right,bottom,top=unpack(T.lastTarget)
  elseif compact.reboundHudTop then
   local wide=compact.unitframe and compact.unitframe.units.target.width==208
   right=UIParent:GetWidth()/2+(wide and 358 or 320)
   bottom=wide and compact.reboundHudCenter and compact.reboundHudCenter-22 or compact.reboundHudTop-34
   top=bottom+(wide and 44 or 34)
  end
  if right and (bottom<130 or top>UIParent:GetHeight()-140 or right+56+231*ReboundLayout:Size('timers')/100>UIParent:GetWidth()) then
   right,bottom,top=nil,nil,nil
  end
 else T.lastTarget=nil end
 for i,b in ipairs(bars) do
  if slots[i] and ReboundLayout:Enabled('timers') then
   local near=right and slots[i].due-now<=10
   if near then soon=soon+1 else row=row+1 end
   anchorTimer(b,near and soon or row,near,right,bottom,top)
   paint(b,slots[i],now)
  else b:Hide() end
 end
end)
function T:EndTest()
 queue={}
 self.demo=nil
 if self.groupSize then
  self.groupSize=nil
  ReboundGroupTools:PreviewGroup(nil)
 end
 for _,b in ipairs(bars) do b:Hide() end
 self.visible=false
 if self.returnMenu and not B.encounter and not InCombatLockdown() then self:Show() end
end
function T:Test(direct,groupSize)
 ReboundLayout:Close()
 if self.demo then
  local stop=not groupSize or groupSize==self.groupSize
  if not stop then self.returnMenu=false end
  self:EndTest()
  if stop then return end
 end
 if B.encounter or InCombatLockdown() then print('Rebound: test alerts outside combat.');return end
 local now=GetTime()
 self.returnMenu=not direct
 if self.frame then self.frame:Hide() end
 if ReboundNativeWorkspaceFrame then ReboundNativeWorkspaceFrame:Hide() end
 self.demoStart=now;self.demoEnd=now+20;self.demo={}
 for i,id in ipairs({208689,218415,215128}) do
  local duration=i*4
  self.demo[i]={duration=duration,due=now+duration,label='Sample / '..(GetSpellInfo(id) or id),spell=id}
 end
 self.examples={}
 for i,action in ipairs({'INTERRUPT','STUN','MOVE','DEFENSIVE','CC'}) do
  self.examples[i]={sample=true,action=action,guid='demo'..i,start=now}
 end
 self.groupSize=groupSize
 if groupSize then ReboundGroupTools:PreviewGroup(groupSize) end
 ReboundGroupTools.Stops:Alert(self.examples[1],now)
end
local function records(self)
 if self.auto then return ReboundServer:Record() end
 local db=B:Data()
 return self.saved and db.saved or db.rows
end
local function selection(self)
 local rows=records(self)
 return rows[#rows-self.offset-self.index+1]
end
function T:Refresh()
 local db=B:Data()
 local rows=records(self)
 self.status:SetText((B.connected and 'Auto learning + DBM comparison' or 'Standalone / auto learning')..
  '    /    '..#rows..' records    /    Private, per character')
 self.logging:SetText(db.logging==false and 'Logging off' or 'Logging on')
 self.audio:SetText(db.sound==false and 'Sound off' or 'Sound on')
 self.mirror:SetText(db.mirror and 'All predictions' or 'Corrections only')
 self.view:SetText(self.auto and 'DBM logs' or self.saved and 'Auto logs' or 'Saved timers')
 self.heading:SetText(self.auto and 'Automatic observations   /   Creature or boss   /   Ability   /   Result' or 'Pull   /   Encounter   /   Mechanic   /   DBM > Observed   /   Difference  (negative = early)')
 for _,control in ipairs(self.manual) do
  if self.auto then control:Hide() else control:Show() end
 end
 for i,b in ipairs(self.rows) do
  local r=rows[#rows-self.offset-i+1]
  if r and self.auto then
   b:SetText((i==self.index and '|cff59e3dc' or '|ffdddddd')..date('%H:%M',r.when)..'   /   '..r.source..'   /   '..(GetSpellInfo(r.spell) or r.spell)..'   /   '..r.result..'|r')
   b:Show()
  elseif r then
   b:SetText(('%s#%d   %s   /   %s   /   %.1fs  >  %.1fs    %+.1fs%s'):format(
    i==self.index and '|cff59e3dc' or '|ffdddddd',r.pull,r.boss,r.label,r.expected,r.actual,r.delta,
    db.rules[r.key] and '   [RB]|r' or '|r'))
   b:Show()
  else b:Hide() end
 end
 local r=selection(self)
 self.empty:SetText(#rows==0 and (self.saved and 'No saved corrections.' or 'No matched timers yet. Enter a boss encounter with DBM enabled. Test bars never create logs.') or '')
 if self.auto then
  self.empty:SetText(#rows==0 and 'Waiting for dungeon or boss observations. No setup required.' or '')
  self.info:SetText(r and (date('%d %b %H:%M',r.when)..'   /   Spell '..r.spell..'   /   '..r.detail) or '')
  return
 elseif r then
  local n,sum=0,0
  for _,other in ipairs(db.rows) do
   if other.key==r.key then n=n+1;sum=sum+other.actual end
  end
  self.info:SetText(('%s   /   Difficulty %d   /   %s #%d   /   %s %s   /   %s\nDBM %.1fs    Observed %.1fs    Mean %.1fs (%d)    Saved RB %s%s'):format(
   date('%d %b %H:%M',r.when),r.difficulty,r.phase,r.index,r.kind,tostring(r.raw),r.event,
   r.expected,r.actual,n>0 and sum/n or r.actual,n,db.rules[r.key] and db.rules[r.key]..'s' or 'none',
   r.override and ('    RB error %+.1fs'):format(r.actual-r.override) or ''))
 else self.info:SetText('Select a sample to adjust its Rebound countdown. DBM stays unchanged.') end
 self.duration:SetText(self.value and ('%.1fs'):format(self.value) or '-')
end
function T:Select(index)
 self.index=index
 local r=selection(self)
 self.value=r and r.actual
 self:Refresh()
end
function T:Show()
 ReboundLayout:Close()
 if B.encounter or InCombatLockdown() then return end
 if self.demo then self.returnMenu=false;self:EndTest() end
 if not self.frame then
  local f=CreateFrame('Frame','ReboundTimerToolsFrame',UIParent)
  self.frame=f;f:SetSize(766,556);f:SetPoint('CENTER');f:SetFrameStrata('DIALOG')
  f:SetClampedToScreen(true);f:EnableMouse(true);ReboundUI:Panel(f)
  text(f,20,12,236,26,'GameFontHighlightLarge'):SetText('REBOUND  /  BOSS MODS')
  button(f,'Move / Size',260,8,144,function()
   if ReboundHUD and ReboundHUD.InitMap then f:Hide();ReboundHUD:Open(true)
   else ReboundLayout:Toggle() end
  end)
  self.audio=button(f,'',414,8,144,function()
   local db=B:Data();db.sound=db.sound==false;self:Refresh()
  end)
  self.status=text(f,20,40,724,22)
  local close=ReboundUI:NewButton(f);close:SetPoint('TOPRIGHT',-5,-5);ReboundUI:Close(close,f)
  button(f,'Test bars',20,72,136,function()self:Test()end)
  self.logging=button(f,'',166,72,136,function()
   local db=B:Data();db.logging=db.logging==false;self:Refresh()
  end)
  self.mirror=button(f,'',312,72,172,function()
   local db=B:Data();db.mirror=not db.mirror;self:Refresh()
  end)
  self.view=button(f,'',568,8,146,function()
   self.auto,self.saved=self.saved,not self.saved and not self.auto
   self.offset=0;self:Select(1)
  end)
  button(f,'DBM',494,72,118,function()if B.connected then f:Hide();ReboundNativeWorkspace:OpenTool('/dbm') end end)
  button(f,'Back',622,72,124,function()f:Hide();ReboundNativeWorkspace:Show()end)
  self.heading=text(f,20,112,724,24,'GameFontNormal')
  self.empty=text(f,20,152,724,52)
  self.rows={}
  for i=1,7 do
   self.rows[i]=button(f,'',20,140+(i-1)*33,726,function()self:Select(i)end)
  end
  self.info=text(f,20,374,726,46)
  button(f,'Newer',20,430,110,function()self.offset=math.max(0,self.offset-7);self:Select(1)end)
  button(f,'Older',138,430,110,function()if self.offset+7<#records(self) then self.offset=self.offset+7;self:Select(1) end end)
  local function adjust(delta)
   if self.value then self.value=math.max(1,math.min(900,self.value+delta));self:Refresh() end
  end
  self.duration=text(f,330,430,68,30);self.duration:SetJustifyH('CENTER')
  local function apply(value)
   B:SetRule(selection(self),value)
   if self.saved then self.offset=0;self:Select(1) else self:Refresh() end
  end
  self.manual={self.duration,
   button(f,'- 0.5',264,430,62,function()adjust(-.5)end),
   button(f,'+ 0.5',402,430,62,function()adjust(.5)end),
   button(f,'Save RB timer',476,430,138,function()apply(self.value)end),
   button(f,'Undo timer',622,430,124,function()apply(nil)end)}
  text(f,20,465,726,38,'GameFontDisableSmall'):SetText('Automatic timers work without DBM. ~ means a repeatable interval was observed on this realm.\n20-second group previews use sample data. Type /rb test to stop.')
  button(f,'Party  /  5',20,508,232,function()self:Test(false,5)end)
  button(f,'Raid  /  20',267,508,232,function()self:Test(false,20)end)
  button(f,'Raid  /  40',514,508,232,function()self:Test(false,40)end)
  f:RegisterEvent('PLAYER_REGEN_DISABLED');f:RegisterEvent('ENCOUNTER_START')
  f:SetScript('OnEvent',function()f:Hide()end)
 end
 self.auto=true;self.saved=false;self.offset=0;self:Select(1);self.frame:Show()
end
