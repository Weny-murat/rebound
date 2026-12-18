-- Legion 7.3.5. Local HUD and local chat frame only. No addon dependencies.
local G=ReboundGroupTools
local R=ReboundServer
local S={elapsed=0,plates={}}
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
-- Only a verified damage cast aimed at the player can trigger mitigation.
watch[214003]='damage' -- Black Rook Hold, Coup de Grace
local targeted={[214003]=true,[248133]=true,[248184]=true}
local critical={[199726]=true,[225573]=true,[198405]=true,[242724]=true,[214003]=true}
local stuns={108194,221562,408,119381,853,5211,46968,179057,19577,20549,30283,192058}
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
  self.casts,self.history,self.stopped={},{},{}
  if self.frame then self.frame:Hide() end
  self:ClearPlates()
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

local nearby={[119381]=true,[46968]=true,[20549]=true,[31661]=true}
local function usable(id,unit,left,now,respectGCD)
 if UnitIsDeadOrGhost('player') or (id==19577 and (not UnitGUID('pet') or UnitIsDeadOrGhost('pet'))) then return end
 if not id or not (IsPlayerSpell(id) or IsSpellKnown(id) or IsSpellKnown(id,true)) then return end
 local name,_,_,cast=GetSpellInfo(id)
 if not name or not IsUsableSpell(id) then return end
 local range=IsSpellInRange(name,unit)
 if range==0 then return end
 if range==nil and nearby[id] and CheckInteractDistance and not CheckInteractDistance(unit,3) then return end
 local start,duration,on=GetSpellCooldown(id)
 if not start or not duration or on==0 then return end
 local delay=math.max(0,start+duration-now)
 if not respectGCD and duration<=1.6 then delay=0 end
 if delay>.1 or delay+(cast or 0)/1000+(id==192058 and 2 or 0)+.15>=left then return end
 return true
end

-- Prefer a local stop over mitigation. Never infer another player's intent.
local mitigation={22812,108271,104773,108416,122278,115203,122470,115176,
 48792,55233,19236,47585,31850,498,184662,871,118038,184364,12975,198589,
 196555,187827,186265,45438,642}
function S:Advice(c,now)
 local kind=watch[c.id]
 if not kind then return end
 if UnitIsDeadOrGhost('player') then return end
 if kind=='avoid' then return 'MOVE' end
 local left=c.finish-now
 if kind=='stop' then
  if not c.locked then
   local kick=G:Status(UnitGUID('player'),'kick',now)
   if usable(kick,c.unit,left,now) then return 'INTERRUPT',kick end
  end
  for _,id in ipairs(stuns) do
   if self:Control(c.guid,id,now)>0 and usable(id,c.unit,left,now,true) then return 'STUN',id end
  end
  for _,id in ipairs(controls) do
   if self:Control(c.guid,id,now)>0 and usable(id,c.unit,left,now,true) then return 'CC',id end
  end
 end
 if targeted[c.id] and UnitIsUnit(c.unit..'target','player') then
  if c.id~=214003 then
   for _,id in ipairs({48707,31224,122783}) do
    if usable(id,'player',left,now,true) then return 'DEFENSIVE',id end
   end
  end
  for _,id in ipairs(mitigation) do
   if usable(id,'player',left,now,true) then return 'DEFENSIVE',id end
  end
 end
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
 if event=='SPELL_INTERRUPT' and dest and extra then
  self.casts[dest]=nil
  self.stopped[dest]={id=extra,at=GetTime()}
 end
 local m=self.owners[src]
 if not m or not trash(dest) then return end
 local now=GetTime()
 local stop=effect[id]
 local action
 if event=='SPELL_INTERRUPT' and extra then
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

-- A second cue for players who cannot distinguish the hues at a glance.
-- Rectangles in a 14 x 12 box: stop, pause, shield and chevron.
local pause={{1,0,4,12},{9,0,4,12}}
local symbols={
 INTERRUPT={{1,0,12,12}},STUN=pause,CC=pause,
 DEFENSIVE={{0,0,14,7},{2,7,10,3},{5,10,4,2}},
 MOVE={{0,0,6,2},{3,2,6,2},{6,4,7,4},{3,8,6,2},{0,10,6,2}}
}
local function display()
 local f=CreateFrame('Frame',nil,UIParent)
 f:SetSize(220,42);f:EnableMouse(false)
 ReboundLayout:Attach(f,'advice')
 f.edge=f:CreateTexture(nil,'BACKGROUND');f.edge:SetAllPoints()
 local bg=f:CreateTexture(nil,'BORDER')
 bg:SetPoint('TOPLEFT',2,-2);bg:SetPoint('BOTTOMRIGHT',-2,2)
 bg:SetColorTexture(.018,.025,.038,1)
 f.band=f:CreateTexture(nil,'ARTWORK')
 f.band:SetPoint('TOPLEFT',41,-2);f.band:SetSize(129,18)
 f.symbol={}
 for i=1,5 do
  local part=f:CreateTexture(nil,'OVERLAY')
  part:SetColorTexture(.025,.035,.055,1)
  f.symbol[i]=part
 end
 f.icon=f:CreateTexture(nil,'ARTWORK')
 f.icon:SetSize(36,36);f.icon:SetPoint('LEFT',3,0);f.icon:SetTexCoord(.07,.93,.07,.93)
 f.key=f:CreateFontString(nil,'OVERLAY','NumberFontNormalSmall')
 f.key:SetPoint('BOTTOMRIGHT',f.icon,'BOTTOMRIGHT',0,1)
 f.key:SetSize(37,15);f.key:SetJustifyH('RIGHT');f.key:SetWordWrap(false)
 f.title=f:CreateFontString(nil,'OVERLAY','GameFontHighlight')
 f.title:SetPoint('TOPLEFT',65,-3);f.title:SetSize(103,16)
 f.title:SetTextColor(.025,.035,.055)
 if f.title.SetShadowOffset then f.title:SetShadowOffset(0,0) end
 f.clock=f:CreateFontString(nil,'OVERLAY','GameFontHighlight')
 f.clock:SetPoint('TOPRIGHT',-5,-3);f.clock:SetSize(40,16);f.clock:SetJustifyH('RIGHT')
 f.hint=f:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
 f.hint:SetPoint('BOTTOMLEFT',45,6);f.hint:SetSize(170,14)
 for _,line in ipairs({f.title,f.hint}) do line:SetJustifyH('LEFT');line:SetWordWrap(false) end
 f.progress=f:CreateTexture(nil,'ARTWORK');f.progress:SetPoint('BOTTOMLEFT',45,3);f.progress:SetHeight(3)
 return f
end
local units={'target','focus','mouseover','party1target','party2target','party3target','party4target'}
function S:Preview()
 return display()
end
for i=1,40 do units[#units+1]='nameplate'..i end
local function higher(a,b)
 if a.priority~=b.priority then return a.priority>b.priority end
 if a.finish~=b.finish then return a.finish<b.finish end
 return a.guid<b.guid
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
local colors={INTERRUPT={.44,.62,.53},STUN={.71,.60,.40},CC={.71,.60,.40},
 DEFENSIVE={.46,.59,.70},MOVE={.75,.49,.46}}
local sounds={INTERRUPT='Interrupt',STUN='Stun',CC='Control',DEFENSIVE='Watch',MOVE='Watch'}

-- One surface per cast. Only actionable stops belong next to the target.
local function positionAdvice(f,c)
 local layout=ReboundLayout
 local mode,x,y='free'
 local stop=c.action=='INTERRUPT' or c.action=='STUN' or c.action=='CC'
 if not layout.open then
  local left,bottom,right=layout:TargetBounds()
  if stop and right and ((c.sample and c.action=='INTERRUPT') or c.guid==UnitGUID('target')) then
   mode,x,y='target',right+6,bottom-4
  elseif not layout:Moved('advice') and ReboundGuide and ReboundGuide.PveProfile and ReboundGuide:PveProfile() then
   mode,x,y='pack',UIParent:GetWidth()/2,UIParent:GetHeight()/2+124
  end
 end
 local k=layout:Size('advice')/100
 if mode=='target' and (x+42*k>UIParent:GetWidth() or y<42*k) then
  mode,x,y='pack',UIParent:GetWidth()/2,UIParent:GetHeight()/2+124
 end
 if mode~=f.mode then
  local small=mode=='target'
  f:SetSize(small and 42 or 220,42)
  for _,element in ipairs({f.title,f.hint,f.clock,f.band}) do
   if small then element:Hide() else element:Show() end
  end
  f.progress:ClearAllPoints()
  f.progress:SetPoint('BOTTOMLEFT',small and 3 or 45,small and 1 or 3)
  f.mode=mode;f.lastAction=nil
  if mode=='free' then layout:Attach(f,'advice') end
 end
 if mode~='free' then
  f:ClearAllPoints()
  f:SetPoint(mode=='target' and 'TOPLEFT' or 'TOP',UIParent,'BOTTOMLEFT',x/k,y/k)
 end
end
function S:Render(f,c,now)
 if not ReboundLayout:Enabled('advice') then f:Hide();return end
 positionAdvice(f,c)
 local left=c.finish-now
 local color=colors[c.action]
 f.clock:SetText(('%.1f'):format(left))
 f.progress:SetWidth(math.max(1,(f.mode=='target' and 36 or 170)*math.min(1,left/c.duration)))
 if f.lastAction~=c.action then
  f.lastAction=c.action
  f.edge:SetColorTexture(unpack(color))
  f.band:SetColorTexture(unpack(color))
  f.progress:SetColorTexture(unpack(color))
  f.title:SetText(c.action)
  for i,part in ipairs(f.symbol) do
   local box=f.mode~='target' and symbols[c.action][i]
   if box then
    part:ClearAllPoints();part:SetPoint('TOPLEFT',46+box[1],-5-box[2])
    part:SetSize(box[3],box[4]);part:Show()
   else part:Hide() end
  end
 end
 f.icon:SetTexture(c.ability and GetSpellTexture(c.ability) or c.icon or GetSpellTexture(c.id))
 if c.sample then f.key:SetText(c.sampleKey or '')
 elseif f.lastAbility~=c.ability or now>=(f.keyDue or 0) then
  f.lastAbility,f.keyDue=c.ability,now+.4
  f.key:SetText(c.ability and ReboundGuide and ReboundGuide:AdviceKey(c.ability) or '')
 end
 local mark=c.unit and GetRaidTargetIndex(c.unit)
 local tag=mark and ('|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_'..mark..':14|t ') or ''
 f.hint:SetText((c.sample and 'TEST  ' or tag)..(c.name or '?'))
 f:Show()
 if (c.sample or critical[c.id]) and ReboundTimerTools then
  ReboundTimerTools:Cue(sounds[c.action],c.guid..'/'..tostring(c.start),now)
 end
end

-- Anchor independent, non-interactive badges to live nameplates, including
-- when target/focus was the first unit token found for this GUID.
function S:ClearPlates()
 for _,f in pairs(self.plates) do f:Hide();f.guid=nil end
end
function S:Mark(c,plate,primary)
 local f=self.plates[plate]
 if not f then
  f=CreateFrame('Frame',nil,plate)
  f:EnableMouse(false);f:SetPoint('RIGHT',plate,'LEFT',-4,0)
  f.accent=f:CreateTexture(nil,'BACKGROUND')
  f.accent:SetPoint('TOPLEFT',plate,'BOTTOMLEFT',0,0)
  f.accent:SetPoint('TOPRIGHT',plate,'BOTTOMRIGHT',0,0);f.accent:SetHeight(3)
  f.rim=f:CreateTexture(nil,'BACKGROUND');f.rim:SetAllPoints()
  f.icon=f:CreateTexture(nil,'ARTWORK')
  f.icon:SetPoint('TOPLEFT',2,-2);f.icon:SetPoint('BOTTOMRIGHT',-2,2)
  f.icon:SetTexCoord(.07,.93,.07,.93)
  self.plates[plate]=f
 end
 f.active=true;f.guid=c.guid
 local size=primary and 26 or 19
 f:SetSize(size,size)
 if primary then
  f.accent:SetColorTexture(unpack(colors[c.action]));f.accent:Show()
  f.rim:SetAlpha(1)
 else f.rim:SetAlpha(.8);f.accent:Hide() end
 f.icon:SetTexture(c.ability and GetSpellTexture(c.ability) or c.icon or GetSpellTexture(c.id))
 f.rim:SetColorTexture(unpack(colors[c.action] or {.56,.59,.63}))
 f:SetAlpha(primary and 1 or .7)
 f:Show()
end

function S:Tick(dt)
 self.elapsed=self.elapsed+dt
 if self.elapsed<.1 then return end
 self.elapsed=0
 local now=GetTime()
 local list,seen,plates={},{},{}
 for guid,v in pairs(self.stopped) do if now-v.at>.6 then self.stopped[guid]=nil end end
 for guid,spells in pairs(self.history) do
  for id,p in pairs(spells) do if now-p.seen>90 then spells[id]=nil end end
  if not next(spells) then self.history[guid]=nil end
 end
 for guid,expires in pairs(self.recent) do if expires<now then self.recent[guid]=nil end end
 for key,expires in pairs(self.immune) do if expires<now then self.immune[key]=nil end end
 for _,unit in ipairs(units) do
  local guid=UnitGUID(unit)
  if guid and unit:match('^nameplate') then plates[guid]=unit end
  local npc=guid and not seen[guid] and trash(guid)
  if npc and UnitCanAttack('player',unit) and UnitClassification(unit)~='worldboss' then
   seen[guid]=true
   local name,_,_,icon,start,ms,_,_,block,id=UnitCastingInfo(unit)
   if not name then name,_,_,icon,start,ms,_,block,id=UnitChannelInfo(unit) end
   if name and ms and ms>now*1000 then
    id=(id and id~=0 and id) or names[name] or (self.casts[guid] and self.casts[guid].id)
    self:Track(guid,npc,id,start,name,icon,now)
    self.casts[guid]=nil
    self.recent[guid]=now+.35
    local stop=self.stopped[guid]
    if id and (watch[id] or block==false) and not (stop and stop.id==id and (start or 0)<=stop.at*1000) then
     local c={guid=guid,unit=unit,start=start or ms,duration=math.max(.1,(ms-(start or ms))/1000),
      finish=ms/1000,id=id,name=name,icon=icon,locked=block~=false,priority=critical[id] and 2 or 1}
     c.action,c.ability=self:Advice(c,now)
     list[#list+1]=c
    end
   elseif self.history[guid] and not UnitAffectingCombat(unit) then self.history[guid]=nil end
  end
 end
 for guid,c in pairs(self.casts) do
  if c.finish<=now then self.casts[guid]=nil
  elseif not seen[guid] then self.recent[guid]=now+.35 end
 end
 local primary
 local enabled=ReboundLayout:Enabled('advice') and not (ReboundTimerTools and ReboundTimerTools.demo)
 if enabled then
  for _,c in ipairs(list) do
   if c.action and (not primary or higher(c,primary)) then primary=c end
  end
  if C_NamePlate and C_NamePlate.GetNamePlateForUnit then
   for _,c in ipairs(list) do
    local unit=plates[c.guid]
    local plate=unit and C_NamePlate.GetNamePlateForUnit(unit)
    if plate then self:Mark(c,plate,c==primary) end
   end
  end
 end
 for _,f in pairs(self.plates) do
  if not f.active and f.guid then f:Hide();f.guid=nil end
  f.active=nil
 end
 if primary then
  self.frame=self.frame or display()
  self:Render(self.frame,primary,now)
 elseif self.frame then self.frame:Hide() end
end
