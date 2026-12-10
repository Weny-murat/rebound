-- Bounded Legion recorder: no casts, bindings or Details resets. Explicit
-- diagnostic talent commands below preserve and restore a separate backup.
ReboundMechanicTests={limit=4000,duration=300}
local api=ReboundMechanicTests
local frame=CreateFrame('Frame')
local events={'COMBAT_LOG_EVENT_UNFILTERED','UNIT_SPELLCAST_START','UNIT_SPELLCAST_SUCCEEDED',
 'UNIT_SPELLCAST_INTERRUPTED','UNIT_SPELLCAST_FAILED','UNIT_AURA','UNIT_POWER_FREQUENT',
 'PLAYER_EQUIPMENT_CHANGED','PLAYER_TALENT_UPDATE','PLAYER_SPECIALIZATION_CHANGED',
 'PLAYER_DEAD','PLAYER_LOGOUT','PLAYER_TARGET_CHANGED','UNIT_PET',
 'UNIT_STATS','COMBAT_RATING_UPDATE','SPELL_POWER_CHANGED','UNIT_SPELL_HASTE',
 'UNIT_SPELLCAST_DELAYED','UNIT_SPELLCAST_CHANNEL_START','UNIT_SPELLCAST_CHANNEL_UPDATE','UNIT_SPELLCAST_CHANNEL_STOP','UNIT_HEALTH','UNIT_ABSORB_AMOUNT_CHANGED','SPELL_UPDATE_COOLDOWN','SPELL_UPDATE_CHARGES'}
local function db()
 ReboundTestDB=ReboundTestDB or {history={}}
 ReboundTestDB.history=ReboundTestDB.history or {}
 return ReboundTestDB
end
local function safe(fn,...)
 if type(fn)~='function' then return nil end
 local ok,value=pcall(fn,...);if ok then return value end
end
local function aura()
 if not UnitBuff then return nil end
 for i=1,40 do
  local name,_,_,count,_,duration,expiration,source,_,_,id=UnitBuff('player',i)
  if not name then break end
  if id==117828 then return {stacks=count or 0,duration=duration,expiration=expiration,source=source} end
 end
 return {stacks=0}
end
local function stats()
 local result={haste=safe(UnitSpellHaste,'player'),mastery=safe(GetMasteryEffect),
  firePower=safe(GetSpellBonusDamage,3),shadowPower=safe(GetSpellBonusDamage,6),
  fireCrit=safe(GetSpellCritChance,3),shadowCrit=safe(GetSpellCritChance,6),ratings={}}
 if UnitStat then
  local ok,base,effective,positive,negative=pcall(UnitStat,'player',4)
  if ok then result.intellect={base=base,effective=effective,positive=positive,negative=negative} end
 end
 for _,name in ipairs({'CR_HASTE_SPELL','CR_CRIT_SPELL','CR_MASTERY','CR_VERSATILITY_DAMAGE_DONE'}) do
  local index=_G[name]
  if index then result.ratings[name]={raw=safe(GetCombatRating,index),bonus=safe(GetCombatRatingBonus,index)} end
 end
 return result
end
local function auras(fn,unit)
 local result={available=type(fn)=='function',entries={}}
 if not result.available then return result end
 for i=1,40 do
  local ok,name,_,_,count,_,duration,expiration,source,_,_,id=pcall(fn,unit,i)
  if not ok then result.available=false;result.error=true;break end
  if not name then break end
  result.entries[#result.entries+1]={spell=id,stacks=count,duration=duration,expiration=expiration,
   source=safe(UnitGUID,source)}
 end
 return result
end
local function signature(value)
 if type(value)~='table' then return tostring(value) end
 local keys={};for key in pairs(value) do keys[#keys+1]=key end
 table.sort(keys,function(a,b)return tostring(a)<tostring(b)end)
 local parts={};for _,key in ipairs(keys) do parts[#parts+1]=tostring(key)..'='..signature(value[key]) end
 return '{'..table.concat(parts,';')..'}'
end
local function cooldowns()
 local result={}
 for _,id in ipairs({80240,17962,17877,196586,196447,196098,104773,108416,6789}) do
  local entry={}
  if type(GetSpellCooldown)=='function' then
   local ok,start,duration,enabled=pcall(GetSpellCooldown,id)
   if ok then entry.start=start;entry.duration=duration;entry.enabled=enabled end
  end
  if type(GetSpellCharges)=='function' then
   local ok,count,maximum,start,duration=pcall(GetSpellCharges,id)
   if ok then entry.charges=count;entry.maxCharges=maximum;entry.rechargeStart=start;entry.rechargeDuration=duration end
  end
  result[id]=entry
 end
 return result
end
function api:ObserveTargets()
 local s=self.active;if not s then return end
 if self.targetSnapshotSession~=s then self.targetSnapshotSession=s;self.targetSnapshotCache={} end
 local units={'target','focus','pet'}
 for i=1,40 do units[#units+1]='nameplate'..i end
 local seen={}
 for _,unit in ipairs(units) do
  local guid=safe(UnitGUID,unit)
  if guid and not seen[guid] and (unit=='pet' or safe(UnitCanAttack,'player',unit)) then
   seen[guid]=true
   local value={guid=guid,role=unit=='pet' and 'pet' or 'hostile',health=safe(UnitHealth,unit),maximum=safe(UnitHealthMax,unit),
    combat=safe(UnitAffectingCombat,unit),dead=safe(UnitIsDead,unit),debuffs=auras(UnitDebuff,unit)}
   local key=signature(value)
   if self.targetSnapshotCache[guid]~=key then
    self.targetSnapshotCache[guid]=key;self:Record('targetSnapshot',value)
    if not self.active then return end
   end
  end
 end
end
function api:Observe(reason)
 local s=self.active;if not s then return end
 local state={stats=stats(),buffs=auras(UnitBuff,'player'),debuffs=auras(UnitDebuff,'target'),target=safe(UnitGUID,'target'),targetObserved=true}
 local key=signature(state)
 if key==self.lastStateSignature then return self.stateIndex end
 if #s.states>=512 then s.issues.stateLimit=true;self:Stop('state limit');return end
 state.t=GetTime()-s.clock;state.reason=reason
 s.states[#s.states+1]=state;self.stateIndex=#s.states;self.lastStateSignature=key
 return self.stateIndex
end
local function castWindow(channel)
 local fn=UnitCastingInfo;if channel then fn=UnitChannelInfo end
 if type(fn)~='function' then return {available=false} end
 local v={pcall(fn,'player')}
 if not v[1] or not v[2] then return {available=false} end
 -- Legion has the rank return slot; modern variants do not. Never guess a
 -- duration from an icon ID: require both timestamps to be numeric.
 local startMs,endMs=v[6],v[7]
 if type(startMs)~='number' or type(endMs)~='number' then startMs,endMs=v[5],v[6] end
 if type(startMs)~='number' or type(endMs)~='number' or endMs<startMs then return {available=false} end
 return {available=true,startMs=startMs,endMs=endMs,seconds=(endMs-startMs)/1000}
end
local inspectionTooltip
local function inspectTooltip(method,...)
 if not UIParent then return nil end
 if not inspectionTooltip then inspectionTooltip=CreateFrame('GameTooltip','ReboundMechanicInspectionTooltip',UIParent,'GameTooltipTemplate') end
 local tip=inspectionTooltip
 if type(tip[method])~='function' or not tip.SetOwner or not tip.NumLines then return nil end
 tip:SetOwner(UIParent,'ANCHOR_NONE');tip:ClearLines()
 local ok=pcall(tip[method],tip,...)
 local rows={}
 if ok then for i=1,math.min(tip:NumLines(),40) do
  for _,side in ipairs({'Left','Right'}) do
   local line=_G['ReboundMechanicInspectionTooltipText'..side..i]
   local value=line and line:GetText()
   if value then rows[#rows+1]=value:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','') end
  end
 end end
 tip:Hide();return ok and rows or nil
end
function api:ReadArtifactSnapshot()
 local a=C_ArtifactUI
 if type(a)~='table' then return {available=false,reason='Artifact API unavailable'} end
 local equipped=safe(a.GetEquippedArtifactInfo)
 local viewed=safe(a.GetArtifactInfo)
 if not equipped or equipped~=viewed then return {available=false,reason='Viewed artifact does not match equipped artifact'} end
 local powers=safe(a.GetPowers)
 if type(powers)~='table' or #powers==0 then return {available=false,reason='Artifact powers unavailable'} end
 local eq={a.GetEquippedArtifactInfo()}
 local result={available=true,itemID=equipped,weaponLink=safe(GetInventoryItemLink,'player',16),
  capturedAt=time(),pointsSpent=eq[6],tier=eq[13],powers={},relics={}}
 for _,powerID in ipairs(powers) do
  local v={a.GetPowerInfo(powerID)}
  local info=type(v[1])=='table' and v[1] or {spellID=v[1],currentRank=v[3],maxRank=v[4],bonusRanks=v[5]}
  if not info.spellID or info.currentRank==nil then return {available=false,reason='Incomplete artifact power data'} end
  result.powers[#result.powers+1]={powerID=powerID,spell=info.spellID,rank=info.currentRank,
   maximum=info.maxRank,bonusRanks=info.bonusRanks,description=safe(GetSpellDescription,info.spellID),
   tooltip=inspectTooltip('SetArtifactPowerByID',powerID)}
 end
 for slot=1,3 do
  local v={a.GetRelicInfo(slot)}
  result.relics[slot]={slot=slot,type=safe(a.GetRelicSlotType,slot),link=v[4],name=v[1],
   level=safe(GetDetailedItemLevelInfo,v[4]),tooltip=v[4] and inspectTooltip('SetHyperlink',v[4]) or nil}
 end
 return result
end
function api:CaptureArtifact()
 if self.active or InCombatLockdown() then error('Capture artifact outside a recording and combat.') end
 if type(SocketInventoryItem)~='function' or not C_Timer or not C_Timer.After then error('Artifact inspection unavailable.') end
 SocketInventoryItem(16) -- Inspection only: never purchase ranks or insert relics.
 C_Timer.After(1,function()
  local ok,result=pcall(self.ReadArtifactSnapshot,self)
  if not ok or not result.available then print('Rebound: artifact capture unavailable; no success recorded.');return end
  db().artifactSnapshot=result
  print('Rebound: equipped artifact traits and relics captured. No ranks or relics changed.')
 end)
end
local function context()
 local version,build=GetBuildInfo()
 local m={version=version,build=build,spec=safe(GetSpecializationInfo,safe(GetSpecialization)),
  level=safe(UnitLevel,'player'),talents={},gear={},haste=safe(UnitSpellHaste,'player'),
  mastery=safe(GetMasteryEffect),spellPower=safe(GetSpellBonusDamage,3),
  crit=safe(GetSpellCritChance,3),pet=safe(UnitGUID,'pet'),target=safe(UnitGUID,'target'),buffs={},
  targetLevel=safe(UnitLevel,'target'),rule='backdraft-observation-v1',addon='0.27.0'}
 for row=1,7 do for col=1,3 do
  local _,_,_,selected,_,id=GetTalentInfo(row,col,GetActiveSpecGroup and GetActiveSpecGroup() or 1)
  if selected then m.talents[row]=id end
 end end
 m.itemStats={};m.stats=stats()
 m.initialShards={raw=safe(UnitPower,'player',7,true),maximum=safe(UnitPowerMax,'player',7,true)}
 m.initialMana={value=safe(UnitPower,'player',0),maximum=safe(UnitPowerMax,'player',0)}
 m.initialCooldowns=cooldowns()
 m.initialHealth={value=safe(UnitHealth,'player'),maximum=safe(UnitHealthMax,'player'),absorbs=safe(UnitGetTotalAbsorbs,'player')}
 m.spellAvailability={}
 m.spellDescriptions={}
 for _,id in pairs(m.talents) do m.spellDescriptions[id]=safe(GetSpellDescription,id) end
 for _,id in ipairs({235156,235157,205690,196414}) do m.spellDescriptions[id]=safe(GetSpellDescription,id) end
 for _,id in ipairs({196447,196586,17962,116858,348,29722,80240,30283,108503,196408,196412,196406,205184,17877,196414,205148,196098,108501,196102,215941}) do
  m.spellAvailability[id]={learned=safe(IsPlayerSpell,id),known=safe(IsSpellKnown,id)}
 end
 if type(UnitRace)=='function' then
  local ok,_,race=pcall(UnitRace,'player');if ok then m.race=race end
 end
 for slot=1,19 do
  local link=safe(GetInventoryItemLink,'player',slot);m.gear[slot]=link
  if link then
   local item={available=type(GetItemStats)=='function',values=safe(GetItemStats,link)}
   -- Query the complete bonus/relic link, not the base item ID. Missing cache
   -- data remains unknown; never substitute a guessed scaling level.
   item.effectiveLevel=safe(GetDetailedItemLevelInfo,link)
   item.levelSource=item.effectiveLevel and 'GetDetailedItemLevelInfo/full-link' or 'unavailable'
   m.itemStats[slot]=item
   item.equippedTooltip=inspectTooltip('SetInventoryItem','player',slot)
  end
 end
 if UnitBuff then for i=1,40 do
  local name,_,_,count,_,duration,expiration,_,_,_,id=UnitBuff('player',i)
  if not name then break end
  m.buffs[#m.buffs+1]={spell=id,stacks=count,duration=duration,expiration=expiration}
 end end
 local saved=db().artifactSnapshot
 m.artifactTraits={available=false,reason='Run /rb test artifact before this experiment'}
 if saved and saved.weaponLink and saved.weaponLink==m.gear[16] then
  m.artifactTraits=saved;m.artifactSnapshotAge=time()-saved.capturedAt
 end
 if GetNetStats then local _,_,home,world=GetNetStats();m.latency={home=home,world=world} end
 return m
end
function api:DetailsSnapshot()
 local details=_G.Details or _G._detalhes
 if not details then return {status='not installed / not loaded'} end
 local result={status='unavailable',version=details.version or details.userversion}
 local ok,err=pcall(function()
  local combat=details:GetCurrentCombat()
  if not combat then return end
  result.segment=combat:GetCombatId()
  local actors=combat[1] and combat[1]._ActorTable
  if not actors then return end
  for _,actor in ipairs(actors) do
   if actor.serial==UnitGUID('player') then
    result.status='segment context only';result.total=actor.total;result.spells={}
    local count=0
    for id,spell in pairs(actor.spells and actor.spells._ActorTable or {}) do
     if count>=100 then break end
     result.spells[id]={total=spell.total,counter=spell.counter};count=count+1
    end
    break
   end
  end
 end)
 if not ok then result.status='unsupported Details API' end
 return result
end
function api:Record(kind,data)
 local s=self.active;if not s then return end
 if #s.events>=self.limit then s.overflow=true;self:Stop('event limit');return end
 data=data or {};data.kind=kind;data.t=GetTime()-s.clock;data.state=self.stateIndex;s.events[#s.events+1]=data
end
-- Explicit diagnostic commands only. Start/Stop never change talents.
local function talentGate(self)
 if self.active or InCombatLockdown() then error('Stop the test and leave combat before changing talents.') end
 if safe(GetSpecializationInfo,safe(GetSpecialization))~=267 then error('Talent test changes require Destruction.') end
 if type(LearnTalent)~='function' then error('Talent changing API unavailable.') end
end
function api:SelectTestTalent(row,col)
 talentGate(self)
 if not row or row<1 or row>7 or not col or col<1 or col>3 then error('Use test talent ROW COLUMN.') end
 local group=GetActiveSpecGroup and GetActiveSpecGroup() or 1
 local id=GetTalentInfo(row,col,group);if not id then error('Talent not available.') end
 local d=db()
 if not d.talentBackup then
  local backup={spec=267,group=group,ids={}}
  for r=1,7 do for c=1,3 do
   local selectedId,_,_,selected=GetTalentInfo(r,c,group)
   if selected then backup.ids[r]=selectedId end
  end end
  for r=1,7 do if not backup.ids[r] then error('Cannot capture a complete talent backup.') end end
  d.talentBackup=backup
 end
 if d.talentBackup.spec~=267 or d.talentBackup.group~=group then error('Talent backup scope differs; restore in its original spec group.') end
 LearnTalent(id)
 print('Rebound: talent change requested. Verify selected talents in the next recording; game restrictions may reject it. Use /rb test restore talents when finished.')
end
function api:RestoreTestTalents()
 talentGate(self)
 local d=db();local backup=d.talentBackup;if not backup then error('No test talent backup.') end
 local group=GetActiveSpecGroup and GetActiveSpecGroup() or 1
 if backup.spec~=267 or backup.group~=group then error('Restore in the original Destruction spec group.') end
 for r=1,7 do
  local matched=false
  for c=1,3 do local id,_,_,selected=GetTalentInfo(r,c,group);if id==backup.ids[r] and selected then matched=true end end
  if not matched then LearnTalent(backup.ids[r]) end
 end
 -- Keep the backup until observed confirmation, including across a reload.
 local confirmed=true
 for r=1,7 do
  local matched=false
  for c=1,3 do local id,_,_,selected=GetTalentInfo(r,c,group);if selected and id==backup.ids[r] then matched=true end end
  if not matched then confirmed=false end
 end
 if confirmed then d.talentBackup=nil;print('Rebound: original test talents verified and restored.')
 else print('Rebound: restoration requested; backup retained. Repeat /rb test restore talents to verify.') end
end
function api:Start(mode)
 if mode and mode~='pet' and mode~='multi' then error('Unknown test mode.') end
 if self.active then error('A test is already recording.') end
 local m=context()
 if m.version~='7.3.5' or m.spec~=267 then error('This experiment requires Legion 7.3.5 Destruction.') end
 if not UnitGUID('target') or not UnitCanAttack('player','target') or UnitIsDead('target') then error('Select a living hostile training target first.') end
 if InCombatLockdown() then error('Start outside combat so the recording includes the complete sequence.') end
 if not UnitBuff then error('Aura API unavailable; cannot observe Backdraft.') end
 if (aura() or {}).stacks~=0 then error('Wait for the existing Backdraft buff to expire before starting.') end
 local s={schema=2,clock=GetTime(),started=time(),player=UnitGUID('player'),metadata=m,
  events={},states={},casts={},issues={},summons={},allowPetTransitions=mode=='pet',allowTargetTransitions=mode=='multi',detailsStart=self:DetailsSnapshot(),status='recording'}
 self.active=s;db().active=s;self.cast=nil
 self.lastPowerSignature=nil
 self.lastManaSignature=nil
 self.lastHealthSignature=nil
 self.lastCooldownSignature=nil
 self.lastStateSignature=nil;self.stateIndex=nil;self:Observe('start')
 for _,event in ipairs(events) do frame:RegisterEvent(event) end
 self:Record('start',{aura=aura()})
end
function api:Stop(reason)
 local s=self.active;if not s then return end
 s.elapsed=GetTime()-s.clock;s.status=reason or 'stopped';s.detailsEnd=self:DetailsSnapshot()
 if self.cast then self.cast.outcome='incomplete';s.casts[#s.casts+1]=self.cast end
 for _,event in ipairs(events) do frame:UnregisterEvent(event) end
 self.active=nil;self.cast=nil;db().active=nil
 table.insert(db().history,1,s);while #db().history>5 do table.remove(db().history) end
 return s
end
function api:OnEvent(event,...)
 local s=self.active;if not s then return end
 local unit=...
 if event=='COMBAT_LOG_EVENT_UNFILTERED' then
  -- 7.3.5 passes CLEU arguments; a feature-detected adapter handles other shapes.
  local args={...};if #args==0 and CombatLogGetCurrentEventInfo then args={CombatLogGetCurrentEventInfo()} end
  if type(args[1])~='number' or type(args[2])~='string' then s.issues.eventShape=true;return end
  local src,dst=args[4],args[8]
  local owned=src==s.player or src==s.metadata.pet or (s.summons and s.summons[src])
  if not owned and dst~=s.player then return end
  local token,id=args[2],args[12]
  if token=='SPELL_SUMMON' and owned and dst then s.summons[dst]=true end
  if token=='SWING_DAMAGE' then
   self:Record('combat',{timestamp=args[1],event=token,source=src,destination=dst,spell=0,
    amount=args[12],overkill=args[13],school=args[14],resisted=args[15],blocked=args[16],absorbed=args[17],critical=args[18]})
  elseif token:match('^SPELL_') then
   local e={timestamp=args[1],event=token,source=src,destination=dst,spell=id}
   if token=='SPELL_DAMAGE' or token=='SPELL_PERIODIC_DAMAGE' then
    self:Observe('damage');if not self.active then return end
    e.amount=args[15];e.overkill=args[16];e.school=args[17];e.resisted=args[18];e.blocked=args[19];e.absorbed=args[20];e.critical=args[21]
   elseif token=='SPELL_HEAL' or token=='SPELL_PERIODIC_HEAL' then
    e.amount=args[15];e.overhealing=args[16];e.absorbed=args[17];e.critical=args[18]
   elseif token=='SPELL_CAST_FAILED' then e.failureReason=args[15]
   elseif token=='SPELL_MISSED' then e.missType=args[15]
   elseif token=='SPELL_ENERGIZE' or token=='SPELL_PERIODIC_ENERGIZE' then
    e.amount=args[15];e.energySuffix={args[15],args[16],args[17],args[18]}
    if type(args[17])=='number' then e.overEnergize=args[16];e.powerType=args[17];e.energyLayout='amount/overEnergize/powerType'
    else e.powerType=args[16];e.energyLayout='legacy amount/powerType' end
   elseif token=='SPELL_AURA_APPLIED_DOSE' or token=='SPELL_AURA_REMOVED_DOSE' then e.stacks=args[16] end
   self:Record('combat',e)
  end
 elseif event:match('^UNIT_SPELLCAST_') and unit=='player' then
  local args={...};local id
  -- Both old (unit, spell, rank, lineID, spellID) and newer event shapes.
  -- Read the spell slot, not an arbitrary numeric argument (line IDs can
  -- accidentally equal spell IDs). Include every player spell for later tests.
  id=type(args[5])=='number' and args[5] or (type(args[3])=='number' and args[3] or nil)
  if not id then return end
  self:Observe(event);if not self.active then return end
  if event=='UNIT_SPELLCAST_START' or event=='UNIT_SPELLCAST_CHANNEL_START' then
   if self.cast then self.cast.outcome='incomplete';s.casts[#s.casts+1]=self.cast end
   self.cast={spell=id,start=GetTime()-s.clock,before=aura(),haste=safe(UnitSpellHaste,'player'),
    stateBefore=self.stateIndex,channel=event=='UNIT_SPELLCAST_CHANNEL_START',planned=castWindow(event=='UNIT_SPELLCAST_CHANNEL_START')}
  elseif (event=='UNIT_SPELLCAST_DELAYED' or event=='UNIT_SPELLCAST_CHANNEL_UPDATE') and self.cast then
   self.cast.delayed=true;self.cast.revised=castWindow(self.cast.channel)
  elseif event=='UNIT_SPELLCAST_SUCCEEDED' or event=='UNIT_SPELLCAST_INTERRUPTED' or event=='UNIT_SPELLCAST_FAILED' or event=='UNIT_SPELLCAST_CHANNEL_STOP' then
   local c=self.cast
   if c and c.spell==id and not (c.channel and event=='UNIT_SPELLCAST_SUCCEEDED') then
    c.duration=GetTime()-s.clock-c.start;c.after=aura();c.hasteEnd=safe(UnitSpellHaste,'player');c.stateAfter=self.stateIndex
    c.outcome=event=='UNIT_SPELLCAST_CHANNEL_STOP' and 'channel ended (completion unverified)' or (event=='UNIT_SPELLCAST_SUCCEEDED' and 'success' or 'cancelled')
    s.casts[#s.casts+1]=c;self.cast=nil
   end
  end
  self:Record('cast',{event=event,spell=id,aura=aura()})
 elseif event=='UNIT_AURA' and (unit=='player' or unit=='target') then
  self:Observe(event);self:Record('aura',{unit=unit,aura=aura(),haste=safe(UnitSpellHaste,'player')})
 elseif event=='COMBAT_RATING_UPDATE' or event=='SPELL_POWER_CHANGED' or (event=='UNIT_STATS' or event=='UNIT_SPELL_HASTE') and unit=='player' then
  self:Observe(event);self:Record('stats',{event=event})
 elseif event=='UNIT_POWER_FREQUENT' and unit=='player' then
  local power={power=safe(UnitPower,'player',7),raw=safe(UnitPower,'player',7,true),maximum=safe(UnitPowerMax,'player',7,true)}
  local key=signature(power)
  if key~=self.lastPowerSignature then self.lastPowerSignature=key;self:Record('power',power) end
  if not self.active then return end
  local mana={value=safe(UnitPower,'player',0),maximum=safe(UnitPowerMax,'player',0)}
  local manaKey=signature(mana)
  if manaKey~=self.lastManaSignature then self.lastManaSignature=manaKey;self:Record('mana',mana) end
 elseif (event=='UNIT_HEALTH' or event=='UNIT_ABSORB_AMOUNT_CHANGED') and unit=='player' then
  local health={value=safe(UnitHealth,'player'),maximum=safe(UnitHealthMax,'player'),absorbs=safe(UnitGetTotalAbsorbs,'player')}
  local key=signature(health)
  if key~=self.lastHealthSignature then self.lastHealthSignature=key;self:Record('health',health) end
 elseif event=='SPELL_UPDATE_COOLDOWN' or event=='SPELL_UPDATE_CHARGES' then
  local values=cooldowns();local key=signature(values)
  if key~=self.lastCooldownSignature then self.lastCooldownSignature=key;self:Record('cooldowns',{spells=values}) end
 elseif event=='PLAYER_TARGET_CHANGED' then
  self:Observe('target changed');self:Record('target',{guid=UnitGUID('target')})
  s.issues[s.allowTargetTransitions and 'targetTransition' or 'targetChanged']=true
 elseif event=='UNIT_PET' and unit=='player' then
  local current=safe(UnitGUID,'pet')
  self:Record('pet',{previous=s.metadata.pet,current=current})
  if current~=s.metadata.pet then
   if s.allowPetTransitions then
    s.issues.petTransition=true
    if current then s.summons[current]=true end
    self:Observe('pet transition')
   else s.issues.contextChanged=true;self:Stop(event) end
  end
 elseif event=='PLAYER_EQUIPMENT_CHANGED' or event=='PLAYER_TALENT_UPDATE' or event=='PLAYER_SPECIALIZATION_CHANGED' or event=='PLAYER_DEAD' or event=='PLAYER_LOGOUT' then
  s.issues.contextChanged=true;self:Record('context',{event=event});self:Stop(event)
 end
end
-- Pure replay analysis. Missing events never imply a confirmed server bug.
function api:Analyze(s)
 local r={conflagrates=0,triggers=0,consumptions=0,baseline=0,buffed=0,cancelled=0,
  samples={},channels=0,status='Insufficient data',note='Numeric reduction and full talent correctness are NOT certified.'}
 local lastConflag,lastConsumer
 for _,e in ipairs(s.events or {}) do
  if e.kind=='combat' and e.source==s.player then
   if e.event=='SPELL_CAST_SUCCESS' and e.spell==17962 then r.conflagrates=r.conflagrates+1;lastConflag=e.t end
   if e.event=='SPELL_CAST_SUCCESS' and (e.spell==29722 or e.spell==116858) then lastConsumer=e.t end
   if e.spell==117828 and e.destination==s.player then
    if (e.event=='SPELL_AURA_APPLIED' or e.event=='SPELL_AURA_REFRESH' or e.event=='SPELL_AURA_APPLIED_DOSE') and lastConflag and e.t-lastConflag>=0 and e.t-lastConflag<=2 then
     r.triggers=r.triggers+1;lastConflag=nil
    elseif (e.event=='SPELL_AURA_REMOVED_DOSE' or e.event=='SPELL_AURA_REMOVED') and lastConsumer and e.t-lastConsumer>=0 and e.t-lastConsumer<=1 then
     r.consumptions=r.consumptions+1;lastConsumer=nil
    end
   end
  end
 end
 for _,c in ipairs(s.casts or {}) do
  if c.channel then r.channels=r.channels+1
  elseif c.outcome~='success' then r.cancelled=r.cancelled+1
  elseif (c.spell==29722 or c.spell==116858) and c.duration and c.before and c.haste==c.hasteEnd then
   local bucket=c.before.stacks>0 and 'buffed' or 'baseline';r[bucket]=r[bucket]+1
   r.samples[#r.samples+1]={spell=c.spell,mode=bucket,seconds=c.duration,haste=c.haste}
  end
 end
 local onlyPetTransition=s.allowPetTransitions and s.issues and s.issues.petTransition
 local onlyTargetTransition=s.allowTargetTransitions and s.issues and s.issues.targetTransition
 if onlyTargetTransition then for key in pairs(s.issues) do if key~='targetTransition' then onlyTargetTransition=false end end end
 if onlyPetTransition then for key in pairs(s.issues) do if key~='petTransition' then onlyPetTransition=false end end end
 if onlyTargetTransition and not s.overflow and (s.status=='recording' or s.status=='stopped') then
  r.status=s.status=='recording' and 'Recording / planned target transitions' or 'Target transitions recorded / review required'
 elseif onlyPetTransition and not s.overflow and (s.status=='recording' or s.status=='stopped') then
  r.status=s.status=='recording' and 'Recording / planned pet transitions' or 'Pet transitions recorded / review required'
 elseif s.overflow or next(s.issues or {}) then r.status='Incomplete / conditions changed'
 elseif s.status=='recording' then r.status='Recording / collecting evidence'
 elseif s.status~='stopped' then r.status='Incomplete / conditions changed'
 elseif r.triggers>=3 and r.consumptions>=3 and r.baseline>=3 and r.buffed>=3 then r.status='Trigger and consumption observed'
 end
 return r
end
function api:Report(s)
 if not s then return 'No test recorded yet.' end
 local r=self:Analyze(s)
 local rows={'Destruction observation / Backdraft sub-analysis',r.status,
  'Conflagrates: '..r.conflagrates..' | matched aura triggers: '..r.triggers..' | matched consumption events: '..r.consumptions,
  'Successful baseline casts: '..r.baseline..' | buffed: '..r.buffed..' | cancelled/incomplete: '..r.cancelled,
  'Events: '..#s.events..' | stop: '..s.status,r.note,
  'Channel records: '..r.channels..' (completion requires timing and damage review)',
  'Details: '..tostring((s.detailsEnd or s.detailsStart or {}).version or 'not loaded')..' / segment context only; not an exact session total.'}
 for i=math.max(1,#r.samples-9),#r.samples do
  local c=r.samples[i];rows[#rows+1]=string.format('%s: %s %.3fs (haste %s)',GetSpellInfo(c.spell) or c.spell,c.mode,c.seconds,type(c.haste)=='number' and string.format('%.2f%%',c.haste) or 'unknown')
 end
 return table.concat(rows,'\n')
end
local function quote(s)
 return '"'..s:gsub('[%z\1-\31\\"]',function(c)
  if c=='"' then return '\\"' elseif c=='\\' then return '\\\\' end
  return string.format('\\u%04x',string.byte(c))
 end)..'"'
end
function api:Export(s)
 if not s then error('Record a test first.') end
 local aliases={[s.player]='player'};local index=0
 local function anonymize(v)
  if v:match('^Player%-') or v:match('^Creature%-') or v:match('^Pet%-') or v:match('^Vehicle%-') then
   if not aliases[v] then index=index+1;aliases[v]='unit-'..index end
   return aliases[v]
  end
  return v
 end
 local function encode(v)
  if type(v)=='table' then
   local keys={};for k in pairs(v) do keys[#keys+1]=k end;table.sort(keys,function(a,b)return tostring(a)<tostring(b)end)
   local rows={};for _,k in ipairs(keys) do rows[#rows+1]=quote(anonymize(tostring(k)))..':'..encode(v[k]) end
   return '{'..table.concat(rows,',')..'}'
  elseif type(v)=='string' then
   return quote(anonymize(v))
  elseif type(v)=='number' or type(v)=='boolean' then return tostring(v) end
  return 'null'
 end
 return encode({format='REBOUND_TEST',schema=s.schema or 1,session=s,analysis=self:Analyze(s)})
end
frame:SetScript('OnEvent',function(_,event,...)
 if event=='PLAYER_LOGIN' then
  local old=db().active
  if old then old.status='interrupted reload';old.issues=old.issues or {};old.issues.interrupted=true
   table.insert(db().history,1,old);db().active=nil;while #db().history>5 do table.remove(db().history) end
  end
 else
  local ok,err=pcall(api.OnEvent,api,event,...)
  if not ok and api.active then
   api.active.issues.recorderError=tostring(err);api:Stop('recorder error')
  end
 end
end)
frame:RegisterEvent('PLAYER_LOGIN')
frame:SetScript('OnUpdate',function()
 if api.active and GetTime()-api.active.clock>=api.duration then api:Stop('time limit') end
 if api.active and (not api.nextTargetSample or GetTime()>=api.nextTargetSample) then
  api.nextTargetSample=GetTime()+0.25
  local ok,err=pcall(api.ObserveTargets,api)
  if not ok and api.active then api.active.issues.recorderError=tostring(err);api:Stop('target sampler error') end
 end
end)
