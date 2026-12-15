-- DBM is a read-only timer source. Never modify its bars, warnings or saved data.
ReboundBossMods={pending={},active={}}
local B=ReboundBossMods
local events=CreateFrame('Frame')
function B:Data()
 ReboundTimerDB=ReboundTimerDB or {rows={},rules={},saved={},pull=0}
 return ReboundTimerDB
end
local function round(t) return math.floor(t*10+.5)/10 end
local predictions={cd=true,cdcount=true,cdsource=true,next=true,nextcount=true,nextsource=true}
local eye={
 ej13190={208697,'SPELL_CAST_START','Deathglare first cast'},
 ej13191={208929,'SPELL_CAST_START','Corruptor first cast'},
 ej13188={13188,'EMOTE','Nightmare Horror emote'},
 ['210984']={210984,'SPELL_CAST_SUCCESS'},
 ['215234']={215234,'SPELL_AURA_APPLIED'},
 ['215128']={215128,'SPELL_AURA_APPLIED'},
}
local function configure(t)
 local key=tostring(t.raw)
 local rule=B.encounter==1873 and eye[key]
 if rule then
  t.spell,t.event,t.label=unpack(rule)
 else
  t.spell=tonumber(key)
  if not t.spell then return false end
 end
 t.label=t.label or GetSpellInfo(t.spell) or key
 return true
end
local function identify(t)
 local base=table.concat({B.encounter,B.difficulty,t.mod,t.raw,t.kind,t.phase},'/')
 if not t.index then
  B.counts[base]=(B.counts[base] or 0)+1
  t.index=B.counts[base]
 end
 t.key=base..'/'..t.index..'/'..round(t.duration)
 t.override=B:Data().rules[t.key]
 t.due=t.start+(t.override or t.duration)
end
-- DBM can restart or cancel a timer in its own combat log handler before
-- Rebound sees that same event. Commit these changes after event dispatch.
function B:Flush(now)
 if not self.encounter then return end
 for _,op in ipairs(self.pending) do
  local t=self.active[op.id]
  if op.action=='start' then
   if op.at>=self.started-2 and configure(op) then
    self.dbmSeen=true
    op.phase=self.phase
    identify(op)
    self.active[op.id]=op
   end
  elseif op.action=='stop' then
   self.active[op.id]=nil
  elseif t then
   t.start=op.at-op.elapsed;t.duration=op.duration
   identify(t)
  end
 end
 if #self.pending>0 then self.pending={} end
 for id,t in pairs(self.active) do
  if now>math.max(t.due,t.start+t.duration)+15 then self.active[id]=nil end
 end
end
local function callback(event,id,msg,seconds,icon,kind,spell,_,mod)
 if not id or (not B.encounter and not IsInInstance()) then return end
 local now=GetTime()
 local op={id=id,at=now}
 if event=='DBM_TimerStart' then
  if not predictions[kind] or not spell or not tonumber(seconds) or tonumber(seconds)<=0 then return end
  op.action='start';op.start=now;op.duration=tonumber(seconds)
  op.kind=kind;op.raw=spell;op.mod=tostring(mod or '?');op.icon=icon
  op.guid=tostring(id):match('(Creature%-%S+)')
 elseif event=='DBM_TimerUpdate' then
  if not tonumber(msg) or not tonumber(seconds) or tonumber(seconds)<=0 then return end
  op.action='update';op.elapsed=tonumber(msg);op.duration=tonumber(seconds)
 else op.action='stop' end
 local q=B.pending
 if #q>=128 then table.remove(q,1) end
 q[#q+1]=op
end
function B:Connect()
 if self.connected or not DBM or not DBM.RegisterCallback then return end
 for _,event in ipairs({'DBM_TimerStart','DBM_TimerStop','DBM_TimerUpdate'}) do
  DBM:RegisterCallback(event,callback)
 end
 self.connected=true
end
function B:Begin(id,name,difficulty)
 local db=self:Data()
 db.pull=db.pull+1
 self.encounter,self.name,self.difficulty=id,name,difficulty
 self.started=GetTime()
 self.phase=id==1873 and 'Eye1' or 'Fight'
 self.active,self.counts,self.seen,self.last={},{},{},{}
 self.dbmSeen=false
 self.learned=ReboundServer:Scope('boss'..id,difficulty)
 self:Phase()
 events:RegisterEvent('COMBAT_LOG_EVENT_UNFILTERED')
 events:RegisterEvent('CHAT_MSG_RAID_BOSS_EMOTE')
end
-- Standalone opening estimates from Legion's Emerald Nightmare DBM module.
local function seed(phase,difficulty)
 if phase=='Heart1' or phase=='Heart2' then return {[215128]=15} end
 if phase=='Fight' then return {} end
 local second=phase=='Eye2'
 local data={[208689]=second and 12.1 or 12,[215234]=second and 6.1 or 6,
  [208697]=21.5,[208929]=second and 45 or difficulty==16 and 90 or difficulty==15 and 71.5 or 79}
 if difficulty==16 then data[218415]=second and 80 or 58.6 end
 return data
end
local repeats={[208689]=20.5,[215234]=10.9,[215128]=15}
local function schedule(self,spell,baseline)
 local key=self.phase..'/'..spell..'/'..(self.sequence[spell] or 1)
 local estimate=ReboundServer:Interval(self.learned,key)
 local duration=estimate or baseline
 if not duration then return end
 self.native[spell]={spell=spell,duration=duration,due=GetTime()+duration,
  label=(estimate and '~ ' or 'RB ')..(GetSpellInfo(spell) or spell),estimate=estimate}
end
function B:Phase()
 self.native,self.sequence,self.previous={},{},{}
 self.phaseStart=GetTime()
 self.seeds=seed(self.phase,self.difficulty)
 for spell,duration in pairs(self.seeds) do schedule(self,spell,duration) end
 if self.phase=='Fight' then
  for key in pairs(self.learned.timers) do
   local spell=tonumber(key:match('^Fight/(%d+)/1$'))
   if spell then schedule(self,spell) end
  end
 end
end
function B:Measure(event,src,spell,now)
 if self.phase=='Fight' then
  if event~='SPELL_CAST_START' then return end
  local boss=false
  for i=1,5 do if UnitGUID('boss'..i)==src then boss=true;break end end
  if not boss then return end
 elseif not self.seeds[spell] or event~=((spell==215128 or spell==215234) and 'SPELL_AURA_APPLIED' or 'SPELL_CAST_START') then return end
 local prev=self.previous[spell]
 if prev and now-prev<2 then return end
 local n=self.sequence[spell] or 1
 if n>40 then return end
 local actual=now-(prev or self.phaseStart)
 local t=self.native[spell]
 local result=t and ('%.1fs > %.1fs (%+.1fs)'):format(t.duration,actual,actual-t.duration) or ('Observed %.1fs'):format(actual)
 ReboundServer:Record(self.name,spell,result,('Difficulty %d / %s #%d / %s'):format(self.difficulty,self.phase,n,event))
 ReboundServer:Interval(self.learned,self.phase..'/'..spell..'/'..n,actual)
 self.sequence[spell]=n+1
 self.previous[spell]=now
 self.native[spell]=nil
 if n<40 then schedule(self,spell,self.encounter==1873 and repeats[spell]) end
end
function B:Finish()
 self.encounter=nil;self.pending={};self.active={};self.native={}
 events:UnregisterEvent('COMBAT_LOG_EVENT_UNFILTERED')
 events:UnregisterEvent('CHAT_MSG_RAID_BOSS_EMOTE')
end
function B:Observe(event,src,spell)
 if not self.encounter or not spell then return end
 local now=GetTime()
 if self.encounter==1873 then
  if spell==209915 then
   local old=self.phase
   if event=='SPELL_AURA_REMOVED' then self.phase=self.phase=='Eye1' and 'Heart1' or 'Heart2'
   elseif event=='SPELL_AURA_APPLIED' and self.phase=='Heart1' then self.phase='Eye2' end
   if old~=self.phase then self:Phase() end
   return
  end
  if (spell==208697 or spell==208929) and event=='SPELL_CAST_START' then
   if self.seen[src] then return end
   self.seen[src]=true
   if now-(self.last[spell] or -100)<10 then return end
   self.last[spell]=now
  end
 end
 self:Measure(event,src,spell,now)
 local match
 for _,t in pairs(self.active) do
  if t.spell==spell and (not t.guid or t.guid==src) and now-t.start>=.4 and now<=math.max(t.due,t.start+t.duration)+15 then
   local correct=t.event and event==t.event
   if not t.event then
    correct=event=='SPELL_CAST_START' or (event=='SPELL_CAST_SUCCESS' and select(4,GetSpellInfo(spell))==0)
   end
   if correct then
    if match then return end -- ambiguous concurrent predictions
    match=t
   end
  end
 end
 if not match then return end
 local t=match
 self.active[t.id]=nil
 local db=self:Data()
 if db.logging==false then return end
 local rows=db.rows
 local actual=now-t.start
 rows[#rows+1]={key=t.key,pull=db.pull,when=time(),boss=self.name,difficulty=self.difficulty,
  phase=t.phase,index=t.index,label=t.label,spell=spell,event=event,raw=t.raw,kind=t.kind,
  expected=round(t.duration),actual=round(actual),delta=round(actual-t.duration),override=t.override}
 if #rows>250 then table.remove(rows,1) end
end
function B:SetRule(row,value)
 if self.encounter or InCombatLockdown() or not row then return end
 if value and (value<1 or value>900) then return end
 local db=self:Data()
 db.rules[row.key]=value and round(value) or nil
 for i,r in ipairs(db.saved) do
  if r.key==row.key then table.remove(db.saved,i);break end
 end
 if value then
  local copy={}
  for k,v in pairs(row) do copy[k]=v end
  db.saved[#db.saved+1]=copy
 end
end
for _,e in ipairs({'ADDON_LOADED','PLAYER_LOGIN','ENCOUNTER_START','ENCOUNTER_END','PLAYER_ENTERING_WORLD'}) do
 events:RegisterEvent(e)
end
events:SetScript('OnEvent',function(_,e,...)
 if e=='ENCOUNTER_START' then B:Begin(...)
 elseif e=='ENCOUNTER_END' or e=='PLAYER_ENTERING_WORLD' then B:Finish()
 elseif e=='COMBAT_LOG_EVENT_UNFILTERED' then
  local _,kind,_,src,_,_,_,_,_,_,_,spell=...
  if src and (kind=='SPELL_CAST_START' or kind=='SPELL_CAST_SUCCESS' or kind=='SPELL_AURA_APPLIED' or kind=='SPELL_AURA_REMOVED')
   and (src:match('^Creature%-') or src:match('^Vehicle%-')) then B:Observe(kind,src,spell) end
 elseif e=='CHAT_MSG_RAID_BOSS_EMOTE' then
  local _,_,_,_,name=...
  if B.encounter==1873 and name and DBM and DBM.EJ_GetSectionInfo and name==DBM:EJ_GetSectionInfo(13188) then
   B:Observe('EMOTE','boss',13188)
  end
 else B:Connect() end
end)
local elapsed=0
events:SetScript('OnUpdate',function(_,dt)
 if not B.encounter then return end
 elapsed=elapsed+dt
 if #B.pending>0 or elapsed>=.25 then elapsed=0;B:Flush(GetTime()) end
end)
