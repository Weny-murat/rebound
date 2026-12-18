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
        error('Older Rebound package installed. This WeakAuras version does not support in-place updates.')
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
    if group.parent or count~=#defs.trackers then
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

Update v%d to v%d  /  %d trackers

Choose Update in WeakAuras. Keep Conditions (including sounds), Display, Trigger and Load Conditions selected. Leave Size & Position unchecked to keep your placement.

Custom edits to selected categories may be replaced. Cancel in WeakAuras to keep the existing group unchanged.]]):format(defs.group.id,update.reboundAura.version,defs.templateVersion,#defs.trackers),nil,update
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

Import includes only this spec. Custom Lua handles layout, effect priority and the 45-second cooldown filter. WW also tracks the last successful attack. Talent gates update in game. It never casts, changes bindings or assumes a personal aura package exists.

Source-reviewed prototype; live acceptance and complete gear/set coverage are pending. Finish or cancel in the WeakAuras import window.]]
  end
  return true,[[DESTRUCTION - SELF-CONTAINED TRACKERS

Soul Shards, Immolate and Conflagrate; talent-gated Life Tap buff, Backdraft and Eradication; one Havoc icon for active time then remaining cooldown, Rift, active talent cooldowns and Demonfire channel.

With Empowered Life Tap selected, the icon shows remaining time or turns red when missing even between pulls without a target. Low mana is a separate combat warning. Burning Rush, defenses, Healthstone and pet/Sacrifice preparation are included.

Talent/spec gates update in game. Missing/ready checks do not cast anything. Native aura/resource triggers; custom Lua handles layout, effect priority and the 45-second cooldown filter. No new bindings.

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
  pet_missing={word='Pet',prep=true,delay=2,every=15},
  healthstone_missing={word='Stone',prep=true,delay=4,every=20},
  havoc_active={word='Havoc'},harvest_buff={word='Harvest'},
  conflagration_proc={word='Proc'},
}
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
  local combat=UnitAffectingCombat('player')
  if cue.prep then
    if combat or IsResting() then return false end
  elseif not combat then return false end
  if (cue.target or cue.prep) and (not UnitCanAttack('player','target') or UnitIsDeadOrGhost('target')) then return false end
  if cue.missing then return not trigger.active end
  if key=='soul_shards' then return (tonumber(trigger.power) or UnitPower('player',7) or 0)>=5 end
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
  if not region or not region.toShow or not wa.GetActiveConditions(entry.id,'')[entry.index] then return false end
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
    elseif (entry.cue.target or entry.cue.prep) and entry.guid~=UnitGUID('target') then
      entry.guid=UnitGUID('target')
      entry.at=now+entry.cue.delay
    elseif entry.at<=now and (not due or entry.at<due.at) then
      due=entry
    end
  end
  if due and now>=nextVoice then
    local cue=due.cue
    PlaySoundFile([[Interface\AddOns\ReboundBridge\Voice]]..cue.word..'.mp3','SFX')
    nextVoice=now+1
    last[due.key]=now
    if cue.every then due.at=now+cue.every else pending[due.key]=nil end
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
  pending[key]={key=key,id=id,index=index,cue=cue,guid=(cue.target or cue.prep) and UnitGUID('target'),
    at=math.max(now+(cue.delay or 0),(last[key] or -10)+3)}
  if not scheduled then
    scheduled=true
    C_Timer.After(0.05,voiceTick)
  end
end

local activeLegacy={}
function ReboundAuras:LegacyTick()
  local wa=WeakAuras
  local defs=ReboundAuraPackages and ReboundAuraPackages[267]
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
      local active=ours and legacyActive(wa,id,key,cue)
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
  if cue.missing then active={trigger=1,variable='buffed',value=0}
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
      local info=('Installed v%s  /  Bundled v%s  /  WA schema %s'):format(m.version,defs.templateVersion,wa.InternalVersion())
      if defs.specId==267 and wa.InternalVersion()==26 then
        info=info..'  /  Bridge voice support'
        if m.version==14 and detail:find('Older Rebound package installed',1,true) then
          detail='Bridge handles the shard label and voice reminders at runtime. The saved v14 triggers are unchanged. This WA build cannot update the full group in place.'
        end
      end
      detail=info..'\n\n'..detail
    end
  end
  self.body:SetText(detail)
  self.open:SetText(update and 'Update WA package' or repair and 'Complete WA import' or 'Open WA import')
  if ok and allowed then self.open:Enable() else self.open:Disable() end
  self.frame:Show()
end
