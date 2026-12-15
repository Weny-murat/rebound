-- Legion 7.3.5. Local HUD and local chat frame only. No addon dependencies.
local G=ReboundGroupTools
local R=ReboundServer
local S={elapsed=0}
G.Stops=S

-- Interrupt warnings from Legion DBM-Party-Legion and LittleWigs trash modules.
-- These are candidates. The current cast decides whether a kick is possible.
local watch,names,boss={},{},{}
local function dungeon(bosses,casts,warningOnly)
 for _,id in ipairs(bosses) do boss[id]=true end
 for _,id in ipairs(casts) do watch[id]=warningOnly and 'avoid' or 'stop' end
end
-- Boss exclusions from Method Dungeon Tools, Legion snapshot b49fde222f.
dungeon({94960,95833,99868,95675,95676},{192563,199726}) -- Halls
dungeon({98542,98696,98949,98965},{225573,227913}) -- Black Rook
dungeon({117193,117194,118804,116944},{237391,238543,242724}) -- Cathedral
dungeon({104215,104217,104218},{209485,209410,209413,211470,225100,211299}) -- Court
dungeon({91784,91789,91797,91808,96028},{196870,195046,195284}) -- Eye
dungeon({96756,96754,96759},{198405}) -- Maw
dungeon({122313,122316,122056,124729},{245585,245727,248133,248184}) -- Seat
dungeon({114284,113971,114312,114264,114247,114350,114252,114790},
 {228255,228239,227917,228625,228606,229714}) -- Karazhan
dungeon({95885,96015,95887,95886,95888},{193069,196799}) -- Vault
dungeon({98203,98205,98207,98206},{211757,226206,211115,211632}) -- Arcway
dungeon({96512,103344,99200,99192},{200658,201399}) -- Darkheart
dungeon({91003,91004,91007},{183088,226296,202181,193585},true) -- Neltharion
local stuns={119381,853,5211,46968,179057,19577,20549,30283,192058}
local effect={[132168]=46968,[24394]=19577,[118905]=192058}
for _,id in ipairs(stuns) do effect[id]=id end
-- Breakable controls are suggested only after a confirmed application to
-- this NPC type. Never suggest a fear that might pull another pack.
local controls={115078,217832,1776,2094,31661,20066,118,51514}
local breakable={}
for _,id in ipairs(controls) do effect[id]=id;breakable[id]=true end
local function trash(guid)
 local npc=guid and guid:match('^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-')
 return npc and not boss[tonumber(npc)] and tonumber(npc)
end
function S:Sync(run,members,owners,instance,difficulty)
 if self.run~=run then
  self.recent,self.immune,self.sent={},{},{}
  self.casts,self.history,self.firstKey,self.secondKey={},{},nil,nil
  if self.frame then self.frame:Hide() end
  if self.second then self.second:Hide() end
  if run then
   self.db=R:Scope(instance,difficulty)
   for id in pairs(watch) do
    local name=GetSpellInfo(id)
    if name then names[name]=id end
   end
  end
 end
 self.run,self.members,self.owners=run,members,owners
end

function S:Control(guid,id,now)
 local npc=trash(guid)
 if not npc or (self.immune[guid..'/'..id] or 0)>now then return -1 end
 return R:Confidence(self.db,npc,id)
end

local function usable(id,unit,left,now,stun)
 if UnitIsDeadOrGhost('player') or (id==19577 and (not UnitGUID('pet') or UnitIsDeadOrGhost('pet'))) then return end
 if not id or not (IsPlayerSpell(id) or IsSpellKnown(id) or IsSpellKnown(id,true)) then return end
 local name,_,_,cast=GetSpellInfo(id)
 if not name or not IsUsableSpell(id) then return end
 local range=IsSpellInRange(name,unit)
 if range==0 then return end
 local start,duration,on=GetSpellCooldown(id)
 if not start or not duration or on==0 then return end
 local delay=math.max(0,start+duration-now)
 if not stun and duration<=1.6 then delay=0 end
 if delay>.1 or delay+(cast or 0)/1000+(id==192058 and 2 or 0)+.15>=left then return end
 return name..(range==nil and ' (check range)' or '')
end
local function available(m)
 return UnitIsConnected(m.unit) and not UnitIsDeadOrGhost(m.unit)
end
function S:Advice(unit,guid,locked,left,now)
 local player=UnitGUID('player')
 local remote,monk
 if not locked then
  local kick=G:Status(player,'kick',now)
  local name=usable(kick,unit,left,now)
  if name then return 'Interrupt  /  '..name,'Interrupt' end
  for _,m in pairs(self.members) do
   if not m.me and available(m) then
    local id,_,cd=G:Status(m.guid,'kick',now)
    if id and cd==0 and GetSpellInfo(id) then return '~ '..m.name..'  /  '..GetSpellInfo(id) end
   end
  end
 end
 local fallback
 do
  for _,id in ipairs(stuns) do
   local name=usable(id,unit,left,now,true)
   if name then
    local score=self:Control(guid,id,now)
    if score>0 then return 'Stun seen here  /  '..name,'Stun' end
    if score==0 then fallback=fallback or 'If stunnable  /  '..name end
   end
  end
  for _,id in ipairs(controls) do
   if self:Control(guid,id,now)>0 then
    local name=usable(id,unit,left,now,true)
    if name then return 'CC seen here / '..name..' (breakable)','Control' end
   end
  end
  if fallback then return fallback end
  for _,m in pairs(self.members) do
   if not m.me and available(m) then
    for _,id in ipairs(stuns) do
     local name,_,_,cast=GetSpellInfo(id)
     if name and m.ends[id] and m.ends[id]<=now and self:Control(guid,id,now)>=0 and left>(cast or 0)/1000+(id==192058 and 2 or 0)+.2 then
      remote='~ '..m.name..' / '..name..' if stunnable'
     end
    end
    if m.class=='MONK' and not m.ends[119381] and left>.2 and self:Control(guid,119381,now)>=0 then
     monk=m.name..' / '..(GetSpellInfo(119381) or 'Leg Sweep')..' if talented & ready'
    end
   end
  end
 end
 return remote or monk or (locked and 'No kick / no confirmed stun' or 'Interrupt needed / none ready')
end

-- The cast can disappear just before its interrupt or stun event arrives.
function S:Log(_,event,_,src,source,_,_,dest,target,_,_,id,name,_,extra)
 if event=='UNIT_DIED' and dest then self.casts[dest]=nil;self.history[dest]=nil;return end
 if event=='SPELL_CAST_SUCCESS' or event=='SPELL_CAST_FAILED' then
  if self.casts[src] and self.casts[src].id==id then self.casts[src]=nil end
  return
 end
 if event=='SPELL_CAST_START' then
  local npc=trash(src)
  if not npc or not id or not (R.trash[npc] or watch[id]) then return end
  local now=GetTime()
  local _,_,icon,ms=GetSpellInfo(id)
  if ms and ms>0 then
   self.casts[src]={guid=src,id=id,duration=ms/1000,finish=now+ms/1000,name=name or tostring(id),source=source,icon=icon}
  end
  return
 end
 if event~='SPELL_INTERRUPT' and event~='SPELL_MISSED' and event~='SPELL_AURA_APPLIED' and event~='SPELL_AURA_REFRESH' then return end
 local m=self.owners[src]
 if not m or not trash(dest) then return end
 local now=GetTime()
 local stop=effect[id]
 local action
 if event=='SPELL_INTERRUPT' and extra then
  self.history[dest]=nil
  self.casts[dest]=nil
  if not watch[extra] and (self.recent[dest] or 0)<now then return end
  action=' interrupted '..(GetSpellInfo(extra) or extra)
 elseif stop and event=='SPELL_MISSED' and extra=='IMMUNE' then
  self.immune[dest..'/'..stop]=now+18
  R:Result(self.db,trash(dest),stop,false,dest)
  R:Record(target or '?',stop,'Immune','NPC '..trash(dest)..' / SPELL_MISSED')
  return
 elseif stop and (event=='SPELL_AURA_APPLIED' or event=='SPELL_AURA_REFRESH') then
  self.immune[dest..'/'..stop]=nil
  R:Result(self.db,trash(dest),stop,true,dest)
  R:Record(target or '?',stop,breakable[stop] and 'CC applied' or 'Stun applied','NPC '..trash(dest)..' / '..event)
  self.history[dest]=nil
  self.casts[dest]=nil
  if not self.recent[dest] or self.recent[dest]<now then return end
  action=breakable[stop] and ' applied CC' or ' stunned'
 else return end
 local key=m.guid..':'..(stop or id)
 if now<(self.sent[key] or 0) then return end
 self.sent[key]=now+.8
 self.recent[dest]=nil
 print('|cff65e6caRebound|r  '..m.name..action..'  /  '..(target or '?')..'  /  '..(GetSpellInfo(stop or id) or name or id))
end

local function display(parent)
 local f=CreateFrame('Frame',nil,UIParent)
 if parent then f:SetPoint('TOP',parent,'BOTTOM',0,-4)
 else ReboundLayout:Attach(f,'advice') end
 f:SetSize(264,36);f:EnableMouse(false)
 local bg=f:CreateTexture(nil,'BACKGROUND')
 bg:SetAllPoints();bg:SetColorTexture(.018,.025,.038,.76)
 f.icon=f:CreateTexture(nil,'ARTWORK')
 f.icon:SetSize(30,30);f.icon:SetPoint('LEFT',3,0);f.icon:SetTexCoord(.07,.93,.07,.93)
 f.title=f:CreateFontString(nil,'OVERLAY','GameFontNormalSmall')
 f.title:SetPoint('TOPLEFT',38,-1);f.title:SetSize(184,15)
 f.clock=f:CreateFontString(nil,'OVERLAY','GameFontHighlight')
 f.clock:SetPoint('TOPRIGHT',-4,-1);f.clock:SetSize(40,15);f.clock:SetJustifyH('RIGHT')
 f.hint=f:CreateFontString(nil,'OVERLAY','GameFontHighlight')
 f.hint:SetPoint('BOTTOMLEFT',38,3);f.hint:SetSize(222,16)
 for _,line in ipairs({f.title,f.hint}) do line:SetJustifyH('LEFT');line:SetWordWrap(false) end
 f.progress=f:CreateTexture(nil,'ARTWORK');f.progress:SetPoint('BOTTOMLEFT',38,0);f.progress:SetHeight(2)
 return f
end
local units={'target','focus','mouseover','party1target','party2target','party3target','party4target'}
function S:Preview()
 return display()
end
for i=1,40 do units[#units+1]='nameplate'..i end
local function higher(a,b)
 if a.priority~=b.priority then return a.priority>b.priority end
 return a.finish<b.finish
end
function S:Track(guid,npc,id,start,name,icon,now)
 if not id or not start then return end
 local spells=self.history[guid] or {}
 self.history[guid]=spells
 local prev=spells[id]
 if prev and math.abs(prev.start-start)<500 then return end
 local interval=prev and (start-prev.start)/1000
 local delay=R:Interval(self.db,npc..'/'..id,interval and interval<90 and interval)
 if interval and interval>=2 and interval<90 then
  R:Record('NPC '..npc,id,('Repeat %.1fs'):format(interval),delay and ('Estimate '..delay..'s') or 'Collecting intervals')
 end
 spells[id]={start=start,due=delay and start/1000+delay,name=name,icon=icon,seen=now}
end
function S:Render(f,c,now)
 if not ReboundLayout:Enabled('advice') then f:Hide();return end
 local left=c.finish-now
 local tag,advice,cue='',nil,nil
 f.clock:SetText(('%s%.1f'):format((c.unit or c.sample) and '' or '~',left))
 f.progress:SetWidth(math.max(1,222*math.min(1,left/math.max(.1,c.duration or 3))))
 if left<=1 then f.progress:SetColorTexture(1,.37,.22,.95)
 else f.progress:SetColorTexture(.25,.83,.78,.85) end
 if c.prediction then
  f.icon:SetTexture(c.icon)
  f.title:SetText(c.name..' / '..(c.source or '?'))
  f.hint:SetText('Estimated repeat')
  f:Show()
  return
 elseif c.sample then
  advice,cue=c.sample,c.cue
 elseif c.unit then
  local marker=GetRaidTargetIndex(c.unit)
  if marker then tag='|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_'..marker..':15|t ' end
  if c.unit=='target' or c.unit=='focus' or c.unit=='mouseover' then tag=tag..c.unit end
  if watch[c.id]=='avoid' then advice,cue='Danger  /  check positioning','Watch'
  else advice,cue=self:Advice(c.unit,c.guid,c.locked,left,now) end
  if not cue and watch[c.id] then cue='Watch' end
 else
  advice='Interrupt status unknown'
 end
 f.icon:SetTexture(c.icon or (c.id and GetSpellTexture(c.id)))
 f.title:SetText((c.sample and 'TEST ' or '')..(c.channel and 'Channel / ' or '')..(c.name or '?')..
  (c.sample and '' or ' / '..(tag~='' and tag or c.source or '?')))
 f.hint:SetFontObject(#advice>30 and 'GameFontHighlightSmall' or 'GameFontHighlight')
 f.hint:SetText(advice)
 f:Show()
 if cue and ReboundTimerTools and (c.sample or (c.primary and not ReboundTimerTools.demo)) then
  ReboundTimerTools:Cue(cue,c.guid..'/'..tostring(c.start),now)
 end
end
function S:Tick(dt)
 self.elapsed=self.elapsed+dt
 if self.elapsed<.1 then return end
 self.elapsed=0
 local now=GetTime()
 local list,seen={},{}
 for guid,spells in pairs(self.history) do
  for id,p in pairs(spells) do if now-p.seen>90 then spells[id]=nil end end
  if not next(spells) then self.history[guid]=nil end
 end
 for guid,expires in pairs(self.recent) do if expires<now then self.recent[guid]=nil end end
 for key,expires in pairs(self.immune) do if expires<now then self.immune[key]=nil end end
 for _,unit in ipairs(units) do
  local guid=UnitGUID(unit)
  local npc=guid and not seen[guid] and trash(guid)
  if npc and UnitCanAttack('player',unit) and UnitClassification(unit)~='worldboss' then
   seen[guid]=true
   local name,_,_,icon,start,ms,_,_,block,id=UnitCastingInfo(unit)
   local channel=not name
   if channel then name,_,_,icon,start,ms,_,block,id=UnitChannelInfo(unit) end
   if name and ms and ms>now*1000 then
    id=id or names[name] or (self.casts[guid] and self.casts[guid].id)
    self:Track(guid,npc,id,start,name,icon,now)
    self.casts[guid]=nil
    self.recent[guid]=now+.35
    list[#list+1]={guid=guid,unit=unit,start=start or ms,duration=start and (ms-start)/1000,finish=ms/1000,id=id,channel=channel,source=UnitName(unit),
     name=name,icon=icon,locked=block~=false,priority=watch[id] and 4 or block==false and 3 or 2}
   elseif self.history[guid] then
    if not UnitAffectingCombat(unit) then self.history[guid]=nil
    else
     for _,p in pairs(self.history[guid]) do
      if p.due and p.due>now and p.due-now<3 then
       list[#list+1]={prediction=true,guid=guid,name=p.name,source=UnitName(unit),icon=p.icon,finish=p.due,priority=0}
      end
     end
    end
   end
  end
 end
 for guid,c in pairs(self.casts) do
  if c.finish<=now then self.casts[guid]=nil
  elseif not seen[guid] then
   c.priority=watch[c.id] and 2 or 1
   self.recent[guid]=now+.35
   list[#list+1]=c
  end
 end
 table.sort(list,higher)
 -- Keep the surviving card first; audio still follows actual urgency.
 local slots=list
 for i=1,math.min(2,#list) do
  local c=list[i]
  c.primary=i==1
  c.key=c.guid..'/'..c.name
 end
 if slots[2] and (slots[2].key==self.firstKey or (slots[1].key~=self.firstKey and slots[2].key==self.secondKey)) then
  slots[1],slots[2]=slots[2],slots[1]
 end
 self.firstKey=slots[1] and slots[1].key
 self.secondKey=slots[2] and slots[2].key
 if slots[1] then
  self.frame=self.frame or display()
  self:Render(self.frame,slots[1],now)
 elseif self.frame then self.frame:Hide() end
 if slots[2] then
  if not self.second then
   self.second=display(self.frame)
  end
  local scale=ReboundLayout:Size('advice')/100
  if self.second.rbScale~=scale then self.second:SetScale(scale);self.second.rbScale=scale end
  self:Render(self.second,slots[2],now)
 elseif self.second then self.second:Hide() end
end
