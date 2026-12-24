-- Preview-only integration. WeakAuras owns installation and its own saved data.
ReboundAuras = {}
local function copy(value)
  if type(value)~='table' then return value end
  local result={}; for k,v in pairs(value) do result[k]=copy(v) end
  return result
end
local function modern()
  return WeakAuras and WeakAuras.InternalVersion and WeakAuras.InternalVersion()==86
end
-- The schema86 port keeps UID lookup private. Read its display index without
-- mutating SavedVariables or accessing the addon's private namespace.
function ReboundAuras:FindByUID(uid)
  if not WeakAuras then return nil end
  if type(WeakAuras.GetDataByUID)=='function' then return WeakAuras.GetDataByUID(uid) end
  local found
  for _,data in pairs(WeakAurasSaved and WeakAurasSaved.displays or {}) do
    if data.uid==uid then
      if found then error('Duplicate aura UID. Inspect the affected groups in /wa; nothing overwritten.') end
      found=data
    end
  end
  return found
end
local function check()
  if InCombatLockdown() then error('Leave combat before opening the aura import.') end
  local version,build=GetBuildInfo()
  if version~='7.3.5' or tostring(build)~='26972' then error('This aura prototype requires Legion 7.3.5 build 26972.') end
  local index=GetSpecialization and GetSpecialization()
  local spec=index and GetSpecializationInfo(index)
  local defs=ReboundAuraPackages[spec]
  if not defs or select(2,UnitClass('player'))~=defs.class then error('No matching Legion spec package. Select an active specialization, then reopen Auras.') end
  if not WeakAuras then error('Enable WeakAuras and restart WoW.') end
  local legacy=GetAddOnMetadata('WeakAuras','Version')=='2.16.3' and
    WeakAuras.InternalVersion and WeakAuras.InternalVersion()==26
  local supportedModern=modern() and type(WeakAuras.IsLegion)=='function' and WeakAuras.IsLegion()
  if not legacy and not supportedModern then
    error('Unsupported WeakAuras version. Supported: Legion schema 26 (2.16.3) or schema 86 Legion port.')
  end
  local required={'Import','GetData','PreAdd','IsLoginFinished'}
  if legacy then
    required[#required+1]='GetDataByUID'; required[#required+1]='LoadOptions'
  else
    required[#required+1]='OpenOptions'; required[#required+1]='IsOptionsOpen'
    if not WeakAurasSaved or type(WeakAurasSaved.displays)~='table' then
      error('WeakAuras display index is not ready. Wait for login to finish.')
    end
  end
  for _,name in ipairs(required) do
    if type(WeakAuras[name])~='function' then error('WeakAuras is missing '..name..'. Restart with the complete addon installed.') end
  end
  if not WeakAuras.IsLoginFinished() then error('Wait for WeakAuras login to finish, then try again.') end
  if legacy and (not WeakAuras.regionTypes or not WeakAuras.regionTypes.icon or not WeakAuras.regionTypes.aurabar or not WeakAuras.regionTypes.dynamicgroup) then
    error('WeakAuras regions are not ready. Wait for login to finish and try again.')
  end
  return defs
end
-- Windwalker v9 and earlier split-ID pairs had standalone cooldowns.
-- Offer WA's Update preview only for the exact previous set.
local function mergedChildren(defs,version,linked)
  local legacyWW=defs.specId==269 and version==9
  local count=0
  for _,def in ipairs(defs.trackers) do
    local cd=def.recharge
    if cd and (legacyWW or (def.pairedCast and version<=15)) then
      local child=WeakAuras.GetData(cd.id)
      local marker=child and child.reboundAura
      if not linked[cd.id] or not marker or marker.owner~='Rebound' or marker.key~=cd.key
          or marker.version~=version or marker.compatibility~=86 or child.version~=version
          or child.id~=cd.id or child.uid~=cd.uid or child.parent~=defs.group.id
          or child.internalVersion~=86 or child.regionType~='icon' or child.controlledChildren
          or ReboundAuras:FindByUID(cd.uid)~=child then return 0 end
      count=count+1
    end
  end
  return count
end
local function installed(defs)
  local expected={defs.group}
  for _,def in ipairs(defs.trackers) do expected[#expected+1]=def end
  local found=0
  local group,version
  for _,def in ipairs(expected) do
    local byName=WeakAuras.GetData(def.id)
    local byUID=ReboundAuras:FindByUID(def.uid)
    local existing=byUID or byName
    if existing then
      local marker=existing.reboundAura
      if modern() and marker and marker.owner=='Rebound' and marker.compatibility~=86 then
        error('Older Rebound package installed. Export a backup if needed, delete only this spec package group with its children in /wa, then import again for schema 86.')
      end
      if not marker or marker.owner~='Rebound' or marker.key~=def.key or existing.uid~=def.uid or
          type(marker.version)~='number' or marker.version>defs.templateVersion or
          (byName and byUID and byName~=byUID) then
        error('Aura name/UID conflict: '..def.id..'. Nothing overwritten. Inspect and back up the conflicting display in /wa.')
      end
      if marker.version<defs.templateVersion and not modern() then
        error('Older Rebound package installed. Export a backup in /wa, remove only this Rebound spec group and its children, then reopen this panel to import. This WA build cannot update in place.')
      end
      if version and version~=marker.version then error('Mixed Rebound versions. Inspect this group in /wa.') end
      version=marker.version
      if version<defs.templateVersion and (existing.id~=def.id or byName~=byUID or
          existing.internalVersion~=86 or existing.version~=version) then
        error('Changed Rebound identity or version. Nothing overwritten. Inspect '..def.id..' in /wa.')
      end
      found=found+1
      if def==defs.group then group=existing end
    end
  end
  if found==0 then return false end
  if found==1 and group and (group.regionType=='group' or group.regionType=='dynamicgroup') and group.id==defs.group.id and not group.parent then
    -- 0.18.0 could install only the parent, then fail while Options followed
    -- its not-yet-installed child IDs. Only this exact empty-group case is repairable.
    local allowed={}
    for _,def in ipairs(defs.trackers) do allowed[def.id]=true end
    for _,id in pairs(group.controlledChildren or {}) do
      if not allowed[id] or WeakAuras.GetData(id) then
        error('Partial group contains unrelated or existing children. Nothing changed; inspect it in /wa.')
      end
    end
    return false,group
  end
  if found~=#expected or not group or group.regionType~='dynamicgroup' then
    error('Partial Rebound aura installation. Nothing overwritten. Back up and inspect the group in /wa; remove the entire prototype there before a fresh import.')
  end
  local linked,count={},0
  for _,id in pairs(group.controlledChildren or {}) do
    if linked[id] then error('Group contains duplicate links. Nothing overwritten.') end
    if not WeakAuras.GetData(id) then error('Partial Rebound group: a linked display is missing. Inspect it in /wa.') end
    count=count+1
    linked[id]=true
  end
  for _,def in ipairs(defs.trackers) do
    local child=ReboundAuras:FindByUID(def.uid)
    if not linked[child.id] or child.parent~=group.id then
      error('Partial Rebound group: trackers exist but their parent links are incomplete. Nothing overwritten; inspect it in /wa.')
    end
  end
  if version<defs.templateVersion then
    if group.parent or (count~=#defs.trackers and count~=#defs.trackers+mergedChildren(defs,version,linked)) then
      error('Group contains extra links or is nested. Nothing overwritten. Inspect it in /wa.')
    end
    for _,child in pairs(WeakAurasSaved.displays) do
      if child.parent==group.id and (not linked[child.id] or child.controlledChildren) then
        error('Unexpected child in Rebound group. Nothing overwritten.')
      end
    end
    return true,nil,group
  end
  return true
end
-- A saved display is not proof of a loaded trigger or a visible frame.
local function displayStatus(id)
  if WeakAuras.loaded[id]~=true then return 'not loaded' end
  if not WeakAuras.IsTriggerActive(id) then return 'inactive' end
  local region=WeakAuras.GetRegion(id)
  if not region or not region:IsVisible() or region:GetEffectiveAlpha()<=0.01 then return 'hidden' end
  if region.GetLeft and UIParent then
    local scale=region:GetEffectiveScale()/UIParent:GetEffectiveScale()
    if not region:GetLeft() or region:GetRight()<=0 or region:GetTop()<=0
      or region:GetLeft()*scale>=UIParent:GetWidth() or region:GetBottom()*scale>=UIParent:GetHeight() then return 'off screen' end
  end
  return 'visible'
end
function ReboundAuras:DisplayStatus(id)
  if not WeakAuras or not WeakAuras.loaded or not WeakAuras.IsTriggerActive or not WeakAuras.GetRegion then return end
  return displayStatus(id)
end
function ReboundAuras:RuntimeStatus(defs)
  if not WeakAuras or not WeakAuras.GetData or not WeakAuras.GetData(defs.group.id) then return end
  if WeakAuras.IsOptionsOpen and WeakAuras.IsOptionsOpen() then return 'Close /wa to check live displays.' end
  if WeakAuras.IsPaused and WeakAuras.IsPaused() then return 'WeakAuras is paused.' end
  if not WeakAuras.loaded or not WeakAuras.IsTriggerActive or not WeakAuras.GetRegion then return end
  local loaded,visible,blocked=0,0,0
  local keyStates={}
  for _,def in ipairs(defs.trackers)do
    local status=displayStatus(def.id)
    if status~='not loaded' then loaded=loaded+1 end
    if status=='visible' then visible=visible+1 end
    if status=='hidden' or status=='off screen' then blocked=blocked+1 end
    if def.combatAnchor or def.kind=='resource' or def.kind=='power' then
      keyStates[#keyStates+1]=(def.label or def.key)..' '..status
    end
  end
  return ('%d/%d loaded, %d visible, %d hidden or off screen.\n%s'):format(loaded,#defs.trackers,visible,blocked,table.concat(keyStates,', '))
end
if CreateFrame and C_Timer and C_Timer.After then
  local monitor=CreateFrame('Frame')
  monitor:RegisterEvent('PLAYER_REGEN_DISABLED')
  monitor:SetScript('OnEvent',function()
    C_Timer.After(1.5,function()
      if not InCombatLockdown() then return end
      local index=GetSpecialization()
      local defs=index and ReboundAuraPackages[GetSpecializationInfo(index)]
      if not defs then return end
      local ok,status=pcall(ReboundAuras.RuntimeStatus,ReboundAuras,defs)
      if ok and status then
        ReboundPlannerDB=ReboundPlannerDB or {drafts={}}
        ReboundPlannerDB.auraCombat=ReboundPlannerDB.auraCombat or {}
        local group=WeakAuras.GetData(defs.group.id)
        ReboundPlannerDB.auraCombat[defs.specId]={version=group.version,time=time(),status=status}
      end
    end)
  end)
end
function ReboundAuras:Review()
  local defs=check()
  local complete,repair,update=installed(defs)
  if update then
    return true,([[%s

Update v%d to v%d  /  %d trackers%s

Choose Update in WeakAuras. Keep Conditions (including sounds), Display, Trigger and Load Conditions selected. Leave Size & Position unchecked to keep your placement.

Custom edits to selected categories may be replaced. Cancel in WeakAuras to keep the existing group unchanged.]]):format(defs.group.id,update.reboundAura.version,defs.templateVersion,#defs.trackers,
      #update.controlledChildren>#defs.trackers and '\nKeep Remove Obsolete Auras selected for the merged cooldown icons.' or ''),nil,update
  end
  if repair and modern() then
    return false,'Incomplete Rebound group. Export a backup if needed, delete only this spec group with its children in /wa, then import again. Automatic repair is unavailable for schema 86.'
  end
  if repair then
    return true,([[INCOMPLETE SPEC IMPORT: 0 / %d TRACKERS

The Rebound group exists but none of its trackers were installed.

Complete WA import first saves a copy of this empty group in Rebound's repair backup, then clears only its references to missing Rebound children. Existing auras are not removed or overwritten. The group's position/settings are preserved.

WeakAuras will then offer an update of this same group. Finish the update there to add the missing trackers. Cancelling leaves a valid empty group; reopen Auras to retry.]]):format(#defs.trackers),repair
  end
  if complete then
    local current=self:RuntimeStatus(defs)
    local last=ReboundPlannerDB and ReboundPlannerDB.auraCombat and ReboundPlannerDB.auraCombat[defs.specId]
    local report=current and ('\n\nNow: '..current) or ''
    if last and last.version==defs.templateVersion then
      report=report..'\n\nCombat sample ('..date('%d %b %H:%M',last.time)..'): '..last.status
    end
    return false,defs.group.id..' v'..defs.templateVersion..' is already installed.'..report
  end
  if defs.specId~=267 then
    if defs.class=='HUNTER' then
      return true,defs.summary..'\n\nCyan = available / maximum charges. Gold = buff stacks. White = seconds remaining. Custom Lua arranges the rows and combines effect and cooldown triggers. Finish the import in WeakAuras.'
    end
    return true,defs.summary..[[

Import includes only this spec. Custom Lua handles layout, effect priority and the 45-second standalone cooldown filter. WW also tracks the last successful attack. Talent gates update in game. It never casts, changes bindings or assumes a personal aura package exists.

Source-reviewed prototype; live acceptance and complete gear/set coverage are pending. Finish or cancel in the WeakAuras import window.]]
  end
  return true,[[DESTRUCTION - SELF-CONTAINED TRACKERS

Soul Shards, Immolate and Conflagrate; talent-gated Life Tap buff, Backdraft and Eradication; one Havoc icon for active time then remaining cooldown, Rift, active talent cooldowns and Demonfire channel.

With Empowered Life Tap selected, the icon shows remaining time or turns red when missing even between pulls without a target. Low mana is a separate combat warning. Burning Rush, defenses, Healthstone and pet/Sacrifice preparation are included.

Talent/spec gates update in game. Missing/ready checks do not cast anything. Native aura/resource triggers; custom Lua handles layout, effect priority and the 45-second standalone cooldown filter. No new bindings.

Still unverified: Roaring Blaze bonus stacks, exact absorb amounts, item-set/legendary coverage and server-specific aura behavior. This is not an all-class or fully live-certified package.

Finish or cancel in the WeakAuras import window.]]
end
-- The Legion port only migrates legacy class/spec fields on Retail. Its
-- built-in talent check reads group 1 even when a different group is active.
local function modernLoad(data,spec)
  data.load.use_class_and_spec=true
  data.load.class_and_spec={single=spec,multi={}}
  data.reboundAura.compatibility=86
end
-- The WA condition owns activation. One shared timer serializes short spoken
-- cues and rechecks the live condition before each delayed or repeated call.
local voices={
  soul_shards={word='Shard',every=5},
  life_tap_buff={word='Tap',missing=true,every=8},
  low_mana={word='Mana',every=10},
  immolate={word='Immolate',missing=true,target=true,delay=2,every=9},
  eradication={word='Bolt',missing=true,target=true,delay=4,every=12},
  sacrifice={word='Sacrifice',prep=true,delay=2,every=15},
  demonfire={word='Demonfire'},
  pet_missing={word='Pet',prep=true,delay=2,every=15},
  healthstone_missing={word='Stone',prep=true,delay=4,every=20},
  havoc_active={word='Havoc'},harvest_buff={word='Harvest'},
  conflagration_proc={word='Proc'},
}
local samples={'Shard','Tap','Immolate','Bolt','Mana','Havoc','Harvest','Proc','Sacrifice','Pet','Stone','Demonfire'}
local seenVoice={}
-- Read fractional Destruction power directly when available. The installed
-- v19 native conditions still fire at cap/expiry, so both paths use one queue.
local function shards(state)
  if UnitPower and UnitPowerMax then
    local raw,max=UnitPower('player',7,true),UnitPowerMax('player',7,true)
    if raw and max and max>5 then return raw*5/max end
  end
  return tonumber(state and state.power) or 0
end
local function early(key,state)
  if not state or not state.show then return false end
  if key=='soul_shards' then return shards(state)>=3.5 end
  if key=='sacrifice' then
    local left=(tonumber(state.expirationTime) or 0)-GetTime()
    return state.active and left>0 and left<=120 or false
  end
  if not voices[key].missing or not state.active or state.paused then return false end
  local expires=tonumber(state.expirationTime)
  return expires and expires>0 and expires-GetTime()<=5 or false
end
local function speak(word)
  local ok,played=pcall(PlaySoundFile,[[Interface\AddOns\ReboundBridge\Voice]]..word..'.mp3','Master')
  local result=not ok and 'error' or played==false and 'failed' or played and 'started' or 'requested'
  -- Keep the existing VoiceProc file path for installed clients.
  local label=word=='Proc' and 'Conflag - Conflagration of Chaos' or word
  return label..' ('..result..')'
end
local pending,last={},{}
local scheduled,nextVoice=false,0
-- 2.16.3 exposes loaded[] and trigger states, not the schema86 callbacks.
local function legacyActive(wa,id,key,cue)
  if not wa.loaded or not wa.loaded[id] or not wa.GetRegion or wa.IsOptionsOpen()
    or wa.InLoadingScreen() or not GetSpecialization() or GetSpecializationInfo(GetSpecialization())~=267 then return false end
  local region=wa.GetRegion(id)
  local trigger=region and region.states and region.states[1]
  if not region or not region.toShow or not trigger or not trigger.show then return false end
  if UnitIsDeadOrGhost('player') or IsMounted() or UnitInVehicle('player') then return false end
  if key=='sacrifice' and early(key,trigger) then return not IsResting() end
  local combat=UnitAffectingCombat('player')
  if cue.prep then
    if combat or IsResting() then return false end
  elseif not combat then return false end
  if (cue.target or cue.prep) and (not UnitCanAttack('player','target') or UnitIsDeadOrGhost('target')) then return false end
  if cue.missing then return not trigger.active or early(key,trigger) end
  if key=='soul_shards' then return early(key,trigger) end
  if key=='pet_missing' or key=='sacrifice' then
    for i=1,255 do
      local name,_,_,_,_,_,_,_,_,_,spell=UnitBuff('player',i)
      if not name then break end
      if spell==196099 or spell==108503 then return false end
    end
    local sacrifice=IsPlayerSpell(108503)
    if GetTalentInfo then
      for col=1,3 do
        local _,_,_,selected,_,spell=GetTalentInfo(6,col,GetActiveSpecGroup() or 1)
        if selected and spell then sacrifice=spell==108503;break end
      end
    end
    if (key=='sacrifice')~=(not not sacrifice) then return false end
  end
  return true
end
local function validVoice(entry)
  local wa=WeakAuras
  if wa and entry.index==0 then return legacyActive(wa,entry.id,entry.key,entry.cue) end
  if not wa or wa.IsOptionsOpen() or wa.InLoadingScreen() or not wa.IsAuraLoaded(entry.id) then return false end
  local region=wa.GetRegion(entry.id)
  if not region or not region.toShow then return false end
  if entry.key=='sacrifice' and entry.early then
    return early(entry.key,region.states and region.states[1]) and not IsResting()
      and not UnitIsDeadOrGhost('player') and not IsMounted() and not UnitInVehicle('player')
  end
  if not wa.GetActiveConditions(entry.id,'')[entry.index] and not
    (UnitAffectingCombat('player') and early(entry.key,region.states and region.states[1])) then return false end
  if UnitIsDeadOrGhost('player') or IsMounted() or UnitInVehicle('player') then return false end
  if entry.cue.prep and (IsResting() or UnitAffectingCombat('player')) then return false end
  if (entry.cue.target or entry.cue.prep) and (not UnitCanAttack('player','target') or UnitIsDeadOrGhost('target')) then return false end
  return true
end
local function voiceTick()
  scheduled=false
  local now=GetTime()
  local due
  for key,entry in pairs(pending) do
    if not validVoice(entry) then
      pending[key]=nil
    elseif (entry.cue.target or entry.cue.prep) and not (entry.key=='sacrifice' and entry.early) and entry.guid~=UnitGUID('target') then
      entry.guid=UnitGUID('target')
      entry.at=now+entry.cue.delay
    elseif entry.at<=now and (not due or entry.at<due.at) then
      -- One warning at 3.5. Repeat only if the resource is actually capped.
      local canPlay=true
      if entry.key=='soul_shards' and entry.repeatCue then
        local r=WeakAuras.GetRegion(entry.id)
        canPlay=shards(r and r.states and r.states[1])>=5
      end
      if canPlay then due=entry end
    end
  end
  if due and now>=nextVoice then
    local cue=due.cue
    ReboundAuras.lastCue=speak(cue.word)
    nextVoice=now+1
    last[due.key]=now
    if cue.every and not (due.key=='sacrifice' and due.early) then
      due.repeatCue=true;due.at=now+cue.every
    else pending[due.key]=nil end
  end
  if next(pending) then
    scheduled=true
    C_Timer.After(0.25,voiceTick)
  end
end
function ReboundAuras:Voice(key,id,index)
  local cue=voices[key]
  if not cue or not id or not C_Timer or not WeakAuras or WeakAuras.IsOptionsOpen() then return end
  local now=GetTime()
  if index~=0 then seenVoice[key]=true end
  local region=WeakAuras.GetRegion(id)
  local state=region and region.states and region.states[1]
  local soon=early(key,state)
  local previous=pending[key]
  if previous and previous.id==id and previous.index==index and
    (not cue.target or previous.guid==UnitGUID('target')) and previous.early then return end
  pending[key]={key=key,id=id,index=index,cue=cue,guid=(cue.target or cue.prep) and UnitGUID('target'),
    early=soon,at=math.max(now+(soon and 0 or cue.delay or 0),(last[key] or -10)+3)}
  if not scheduled then
    scheduled=true
    C_Timer.After(0.05,voiceTick)
  end
end

-- Recover a missed WA callback only while the installed voice condition is
-- actually active. A removed condition or an unloaded tracker stays silent.
local borders={}
local function mark(region,on)
  local lines=borders[region]
  if not lines and on and region.CreateTexture then
    lines={}
    for _,edge in ipairs({'TOP','BOTTOM','LEFT','RIGHT'}) do
      local t=region:CreateTexture(nil,'OVERLAY',nil,6)
      t:SetColorTexture(1,.60,.10,1)
      if edge=='TOP' or edge=='BOTTOM' then
        t:SetPoint(edge..'LEFT',region,edge..'LEFT');t:SetPoint(edge..'RIGHT',region,edge..'RIGHT');t:SetHeight(2)
      else
        t:SetPoint('TOP'..edge,region,'TOP'..edge);t:SetPoint('BOTTOM'..edge,region,'BOTTOM'..edge);t:SetWidth(2)
      end
      lines[#lines+1]=t
    end
    borders[region]=lines
  end
  if lines then for _,t in ipairs(lines) do t:SetShown(on) end end
end
local function modernFeedback(self,wa,defs)
  local group=wa.GetData(defs.group.id)
  local enabled=group and group.uid==defs.group.uid and group.reboundAura and group.reboundAura.owner=='Rebound'
    and (group.reboundAura.version==19 or group.reboundAura.version==20 or group.reboundAura.version==21 or group.reboundAura.version==22 or group.reboundAura.version==defs.templateVersion)
    and GetSpecialization() and GetSpecializationInfo(GetSpecialization())==267
    and not wa.IsOptionsOpen() and not wa.InLoadingScreen()
  local marked={}
  if enabled then
    for _,def in ipairs(defs.trackers) do
      local key,id=def.key,def.id
      local cue=voices[key]
      if cue then
        local active
        local data=wa.GetData(id)
        local r=data and data.uid==def.uid and data.parent==group.id and wa.IsAuraLoaded(id) and wa.GetRegion(id)
        if r and r.toShow then
          local state=r.states and r.states[1]
          if state and state.show and ((cue.missing and state.active==false) or cue.prep or key=='low_mana' or key=='demonfire') then
            marked[r]=true;mark(r,true)
          end
          for i,c in ipairs(data.conditions or {}) do
            local change=c.changes and c.changes[1]
            local code=change and change.property=='customcode' and change.value and change.value.custom
            if code and code:find("ReboundAuras:Voice('"..key.."'",1,true) and
              (wa.GetActiveConditions(id,'')[i] or ((key=='sacrifice' or UnitAffectingCombat('player')) and early(key,state))) then
              active=true
              if not seenVoice[key] and not pending[key] then self:Voice(key,id,i) end
              break
            end
          end
        end
        if not active then seenVoice[key]=nil end
      end
    end
  else
    seenVoice={}
  end
  for r in pairs(borders) do if not marked[r] then mark(r,false) end end
end
local activeLegacy={}
function ReboundAuras:LegacyTick()
  local wa=WeakAuras
  local defs=ReboundAuraPackages and ReboundAuraPackages[267]
  if defs and wa and wa.InternalVersion and wa.InternalVersion()==86 and wa.GetData and wa.IsAuraLoaded
    and wa.GetActiveConditions and wa.GetRegion then return modernFeedback(self,wa,defs) end
  if not defs or not wa or not wa.InternalVersion or wa.InternalVersion()~=26 or not wa.GetData
    or not wa.GetRegion or not wa.IsOptionsOpen or not wa.InLoadingScreen then return end
  local group=wa.GetData(defs.group.id)
  if not group or group.uid~=defs.group.uid or not group.reboundAura or group.reboundAura.owner~='Rebound'
    or not GetSpecialization() or GetSpecializationInfo(GetSpecialization())~=267 then
    if next(activeLegacy) then activeLegacy={} end
    return
  end
  for _,def in ipairs(defs.trackers) do
    local key,id=def.key,def.id
    local cue=voices[key]
    if cue then
      local data=wa.GetData(id)
      local meta=data and data.reboundAura
      local ours=meta and meta.owner=='Rebound' and meta.key==key and data.uid==def.uid
        and data.parent==group.id and meta.version==group.reboundAura.version
      if ours and key=='soul_shards' then
        local region=wa.GetRegion(id)
        for _,part in ipairs(region and region.subRegions or {}) do
          local text=part.type=='subtext' and part.text
          if text and (text:GetText() or ''):match('^Soul Shards:') then part:Hide() end
        end
      end
      local active=ours and (key~='demonfire' or meta.version==20 or meta.version==21 or meta.version==22 or meta.version==23) and legacyActive(wa,id,key,cue)
      if active and not activeLegacy[key] then self:Voice(key,id,0) end
      activeLegacy[key]=active or nil
    end
  end
end

local function prepareVoice(data,key)
  local cue=voices[key]
  if not cue then return end
  -- Replace the legacy sound condition only. Keep all color/timer changes.
  local conditions=data.conditions
  if conditions[1] and conditions[#conditions].changes[1].property=='sound' then
    table.remove(conditions)
  end
  local active={trigger=1,variable='show',value=1}
  if cue.missing or key=='sacrifice' then active={trigger=1,variable='buffed',value=0}
  elseif key=='soul_shards' then active={trigger=1,variable='power',op='>=',value=5} end
  local gate=cue.prep and 'attackabletarget' or 'incombat'
  local callback=("if ReboundAuras and ReboundAuras.Voice then ReboundAuras:Voice('%s',aura_env.id,%d) end"):format(key,#conditions+1)
  conditions[#conditions+1]={
    check={trigger=-2,variable='AND',checks={{trigger=-1,variable=gate,value=1},active}},
    changes={{property='customcode',value={custom=callback}}},
  }
end
function ReboundAuras:PrepareModern(payload,defs)
  modernLoad(payload.d,defs.specId)
  for i,child in ipairs(payload.c) do
    modernLoad(child,defs.specId)
    local def=defs.trackers[i]
    if defs.specId==267 then prepareVoice(child,def.key) end
    if defs.specId==267 and (def.talent or def.talents) then
      child.load.use_talent=nil
      child.load.talent=nil
      -- The two pet warnings already check the active talent and buff together.
      if def.key~='pet_missing' and def.key~='sacrifice' then
        local row=math.ceil((def.talent or def.talents[1])/3)
        local test
        if def.talentId then test='spell=='..def.talentId
        else
          local options={}
          for _,index in ipairs(def.talents) do options[#options+1]='col=='..((index-1)%3+1) end
          test=table.concat(options,' or ')
        end
        local ts=child.triggers
        ts[#ts+1]={trigger={type='custom',custom_type='status',check='event',
          events='PLAYER_TALENT_UPDATE ACTIVE_TALENT_GROUP_CHANGED PLAYER_SPECIALIZATION_CHANGED SPELLS_CHANGED PLAYER_ENTERING_WORLD',
          custom=([=[function()
            local group=GetActiveSpecGroup() or 1
            for col=1,3 do
              local _,_,_,selected,_,spell=GetTalentInfo(%d,col,group)
              if selected then return %s end
            end
            return false
          end]=]):format(row,test)},untrigger={}}
        if ts.disjunctive=='custom' then
          ts.customTriggerLogic='function(t) return t['..#ts..'] and ('..ts.customTriggerLogic..')(t) end'
        end
      end
    end
  end
end
function ReboundAuras:OpenImport(expectedSpec)
  local reviewed=check()
  if expectedSpec and reviewed.specId~=expectedSpec then
    return false,'Specialization changed. Reopen Auras to review the active spec package before importing.'
  end
  local allowed,message,repair,update=self:Review() -- Recheck spec, combat and conflicts immediately before opening.
  if not allowed then return false,message end
  local target
  if repair then
    if modern() then error('Incomplete Rebound group. Back up and remove only this Rebound group in /wa, then retry. Automatic legacy repair is disabled for schema 86.') end
    if type(WeakAuras.Add)~='function' or type(WeakAuras.SetImporting)~='function' then
      error('WeakAuras repair APIs are unavailable. Nothing changed.')
    end
    ReboundSettings=ReboundSettings or {}
    ReboundSettings.auraRepairBackups=ReboundSettings.auraRepairBackups or {}
    local backups=ReboundSettings.auraRepairBackups
    -- Preserve the original failure snapshot across retries/cancelled previews.
    backups[repair.uid]=backups[repair.uid] or copy(repair)
    local cleaned=copy(repair); cleaned.controlledChildren={}
    WeakAuras.Add(cleaned)
    WeakAuras.SetImporting(false) -- The failed import coroutine never reached its cleanup.
    target=WeakAuras.GetDataByUID(repair.uid)
    if not target then error('Empty-group repair could not be confirmed. Original group is backed up.') end
  end
  local loaded
  if modern() then
    if not WeakAuras.IsOptionsOpen() then WeakAuras.OpenOptions() end
    loaded=WeakAuras.IsOptionsOpen()
  else
    loaded=WeakAuras.LoadOptions()
  end
  if not loaded then error('WeakAuras options could not load. Wait for login to finish or enable WeakAurasOptions and try again.') end
  -- Build fresh data: PreAdd/Import may mutate the supplied tables.
  local payload=ReboundAuraTemplates:Build(check())
  if reviewed.specId==267 and not modern() then
    -- The legacy runtime reads the real trigger state. Avoid a second stock chime.
    for _,child in ipairs(payload.c) do
      local conditions=child.conditions
      local tail=conditions and conditions[#conditions]
      if tail and tail.changes[1].property=='sound' then table.remove(conditions) end
    end
  end
  if modern() then
    -- Legacy transport lets WA construct the group links and run its own
    -- schema26 -> schema86 migration; never relabel old data as schema86.
    payload.v=1421; payload.m='d'
    self:PrepareModern(payload,reviewed)
    for _,child in ipairs(payload.c) do
      for _,entry in ipairs(child.triggers) do
        local t=entry.trigger
        if t.type=='custom' and t.events then
          t.events=t.events:gsub('COMBAT_LOG_EVENT_UNFILTERED ', 'COMBAT_LOG_EVENT_UNFILTERED:SPELL_CAST_SUCCESS ')
        end
      end
    end
  end
  if repair and target then payload.d=copy(target); payload.d.controlledChildren={} end
  if update then target=update.uid end
  local ok,result,detail=pcall(WeakAuras.Import,payload,target)
  if not ok then error('WeakAuras preview failed: '..tostring(result)) end
  -- The inspected port returns false for a nil update target even after opening preview.
  if result==false and (update or detail~='Invalid update target. Importing as an unknown payload.') then
    error('WeakAuras preview failed: '..tostring(detail))
  end
  if result==nil and (not modern() or detail~=nil) then error('WeakAuras preview did not confirm opening: '..tostring(detail)) end
  return true,'WeakAuras preview requested. Finish or cancel in its Import window. This is not installation confirmation. Reopen Auras afterwards to check whether the group exists.'
end
function ReboundAuras:ShowUI()
  if not self.frame then
    local f=CreateFrame('Frame','ReboundAurasFrame',UIParent)
    f:SetSize(600,430); f:SetPoint('CENTER'); f:SetFrameStrata('DIALOG'); f:EnableMouse(true)
    ReboundUI:Panel(f)
    f:SetMovable(true); f:SetClampedToScreen(true); f:RegisterForDrag('LeftButton')
    f:SetScript('OnDragStart',function(s) s:StartMoving() end)
    f:SetScript('OnDragStop',function(s) s:StopMovingOrSizing() end)
    local title=f:CreateFontString(nil,'OVERLAY','GameFontNormalLarge')
    title:SetPoint('TOP',0,-20); title:SetText('Rebound / Spec Auras')
    local close=ReboundUI:NewButton(f);close:SetPoint('TOPRIGHT',-5,-5);ReboundUI:Close(close,f)
    local body=f:CreateFontString(nil,'OVERLAY','GameFontHighlight')
    body:SetPoint('TOPLEFT',22,-55); body:SetSize(556,320); body:SetJustifyH('LEFT'); body:SetJustifyV('TOP')
    local open=ReboundUI:NewButton(f)
    open:SetSize(200,28); open:SetPoint('BOTTOM',0,20); open:SetText('Open WA import')
    open:SetScript('OnClick',function()
      open:Disable()
      local ok,opened,msg=pcall(self.OpenImport,self,self.reviewedSpec)
      if not ok then body:SetText(tostring(opened)); return end
      body:SetText(msg)
      if opened then f:Hide() end
    end)
    local test=ReboundUI:NewButton(f)
    test:SetSize(130,28);test:SetPoint('BOTTOMRIGHT',-22,20);test:SetText('Test voice')
    test:SetScript('OnClick',function()
      self.sampleIndex=(self.sampleIndex or 0)%#samples+1
      local result=speak(samples[self.sampleIndex])
      test:SetText(('Test voice %d/%d'):format(self.sampleIndex,#samples))
      print('Rebound: '..result..' / Master '..math.floor(100*(tonumber(GetCVar('Sound_MasterVolume')) or 0)+.5)..'%')
    end)
    self.testVoice=test
    self.frame=f; self.body=body; self.open=open
  end
  local ok,allowed,message,repair,update=pcall(self.Review,self)
  local index=GetSpecialization and GetSpecialization()
  self.reviewedSpec=ok and index and GetSpecializationInfo(index) or nil
  if not ok and self.reviewedSpec==nil and index then
    local defs=ReboundAuraPackages[GetSpecializationInfo(index)]
    if defs and tostring(allowed):find('Older Rebound package installed',1,true) then
      local success,status=pcall(self.RuntimeStatus,self,defs)
      if success and status then allowed=tostring(allowed)..'\n\nCurrent package: '..status end
      local sample=ReboundPlannerDB and ReboundPlannerDB.auraCombat and ReboundPlannerDB.auraCombat[defs.specId]
      if sample then allowed=tostring(allowed)..'\n\nLast combat sample: '..sample.status end
    end
  end
  local detail=ok and message or tostring(allowed)
  local defs=index and ReboundAuraPackages[GetSpecializationInfo(index)]
  local wa=WeakAuras
  if defs and wa and wa.GetData and wa.InternalVersion then
    local group=wa.GetData(defs.group.id)
    local m=group and group.reboundAura
    if m and m.owner=='Rebound' and group.uid==defs.group.uid then
      local info=('Installed v%s'):format(m.version)
      if defs.specId==267 and wa.InternalVersion()==26 then
        info=info..'  /  Bridge voice support'
        if m.version==14 and detail:find('Older Rebound package installed',1,true) then
          detail='Bridge handles the shard label and voice reminders at runtime. The saved v14 triggers are unchanged. This WA build cannot update the full group in place.'
        end
      end
      detail=info..'\n\n'..detail
    end
  end
  if defs and wa and wa.InternalVersion and GetAddOnMetadata then
    if wa.InternalVersion()==86 then
      detail='Keep this WA build. Use the Bridge-only update.\n'..detail
    end
    detail=('Bridge %s  /  WeakAuras %s  /  Schema %s  /  Template v%s\n'):format(
      GetAddOnMetadata('ReboundBridge','Version') or '?',GetAddOnMetadata('WeakAuras','Version') or '?',
      wa.InternalVersion(),defs.templateVersion)..detail
  end
  self.testVoice:SetShown(defs and defs.specId==267 or false)
  if defs and defs.specId==267 and GetCVar then
    detail=detail..('\nVoice: Master %d%%   /   Last cue: %s'):format(math.floor(100*(tonumber(GetCVar('Sound_MasterVolume')) or 0)+.5),self.lastCue or 'none this session')
  end
  self.body:SetText(detail)
  self.open:SetText(update and 'Update WA package' or repair and 'Complete WA import' or 'Open WA import')
  if ok and allowed then self.open:Enable() else self.open:Disable() end
  self.frame:Show()
end
