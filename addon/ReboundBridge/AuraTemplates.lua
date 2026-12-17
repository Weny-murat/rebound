ReboundAuraTemplates = {}
-- Resolve pairs before both import and installed-group validation. Keep the
-- effect's identity. Cast bars and maintenance warnings have separate jobs.
for _,defs in pairs(ReboundAuraPackages) do
  local effects={}
  for _,d in ipairs(defs.trackers) do
    if d.castId and not d.missing and not d.missingOnly and
       (d.kind=='buff' or d.kind=='debuff' or d.kind=='multi_aura' or d.kind=='group_aura') then
      effects[d.castId]=d
    end
  end
  local keep={}
  for _,d in ipairs(defs.trackers) do
    local effect=effects[d.castId]
    if effect and (d.kind=='cooldown' or d.kind=='charges') and effect.talent==d.talent
       and not d.talents and not effect.talents then
      effect.recharge=d
    else
      keep[#keep+1]=d
    end
  end
  defs.trackers=keep
end
local function text(value,point,size)
  return {type='subtext',text_text=value,text_anchorPoint=point or 'CENTER',
    text_selfPoint='AUTO',text_font='Friz Quadrata TT',text_fontSize=size or 14,
    text_fontType='OUTLINE',text_color={1,1,1,1},text_visible=true,text_justify='CENTER',
    text_shadowXOffset=0,text_shadowYOffset=0}
end
local function base(def,regionType,all)
  return {id=def.id,uid=def.uid,regionType=regionType,internalVersion=26,
    version=all.templateVersion,semver='0.2.0',tocbuild=70300,
    reboundAura={owner='Rebound',key=def.key,version=all.templateVersion},
    load={use_class=true,class={single=all.class,multi={}},use_spec=true,spec={single=all.specIndex,multi={}}},
    actions={init={},start={},finish={}},conditions={},
    animation={start={type='none'},main={type='none'},finish={type='none'}},
    triggers={activeTriggerMode=1,disjunctive='all'},
    anchorFrameType='SCREEN',anchorPoint='CENTER',selfPoint='CENTER',
    xOffset=0,yOffset=0,alpha=1,width=32,height=32,auto=true,icon=true,
    config={},authorOptions={},subRegions={},color={1,1,1,1}}
end
local function trigger(data,t)
  data.triggers[#data.triggers+1]={trigger=t,untrigger={}}
end
-- Legion ports can ignore legacy talent indexes. Check the learned spell and
-- the actual player aura independently, so the two reminders cannot coexist.
local function petReminder(data,wantSacrifice)
  local source=[=[function()
    local spec=GetSpecialization()
    if not spec or GetSpecializationInfo(spec)~=267 then return false end
    for i=1,255 do
      local name,_,_,_,_,_,_,_,_,_,id=UnitBuff('player',i)
      if not name then break end
      if id==196099 or id==108503 then return false end
    end
    local group=GetActiveSpecGroup() or 1
    local sacrifice=IsPlayerSpell(108503)
    for col=1,3 do
      local _,_,_,selected,_,spell=GetTalentInfo(6,col,group)
      if selected and spell then sacrifice=spell==108503;break end
    end
    return ]=]
  trigger(data,{type='custom',custom_type='status',check='event',
    events='UNIT_AURA:player UNIT_PET:player PLAYER_TALENT_UPDATE ACTIVE_TALENT_GROUP_CHANGED PLAYER_SPECIALIZATION_CHANGED SPELLS_CHANGED PLAYER_ENTERING_WORLD',
    custom=source..(wantSacrifice and 'sacrifice' or 'not sacrifice')..' end'})
end
local function durationGate(data,checks)
  trigger(data,{type='custom',custom_type='status',check='event',
    events='SPELL_UPDATE_COOLDOWN SPELL_UPDATE_CHARGES SPELLS_CHANGED PLAYER_TALENT_UPDATE',
    custom=ReboundAuraTemplates.longCooldownGate..' return '..table.concat(checks,' or ')..' end',
    custom_hide='timed'})
end
local function combineEffect(data,def,defs,hunter)
  local cd=def.recharge
  local ts=data.triggers
  -- WA 2.16 first_active (-10) takes progress, texture and %p from the
  -- lowest active index. Put both time sources before all boolean guards.
  local charges=cd.showCharges or cd.kind=='charges'
  table.insert(ts,2,{trigger={type='status',event='Cooldown Progress (Spell)',unevent='auto',
    spellName=cd.castId,use_exact_spellName=true,use_genericShowOn=true,
    genericShowOn=hunter and 'showAlways' or 'showOnCooldown',
    track=charges and 'charges' or 'auto',use_showgcd=false,
    use_ignoreSpellKnown=false,use_matchedRune=defs.class=='DEATHKNIGHT'},untrigger={}})
  local alive=#ts
  local active={'t[1]'}
  for i=3,alive-1 do active[#active+1]='t['..i..']' end
  if hunter then
    trigger(data,{type='status',event='Conditions',unevent='auto',use_incombat=true})
  elseif def.kind~='multi_aura' then
    durationGate(data,{'long('..cd.castId..')'})
  end
  ts.activeTriggerMode=-10
  ts.disjunctive='custom'
  -- Havoc can have a shorter real cooldown with Wreak Havoc. The native
  -- spell trigger already ignores GCD and stops exactly when ready.
  local gate=#ts>alive and (' and t['..#ts..']') or ''
  ts.customTriggerLogic='function(t) return t['..alive..'] and (('..table.concat(active,' and ')..
    ') or (not t[1] and t[2]'..gate..')) end'
  local check={trigger=1,variable='show',value=0}
  if hunter then
    local exhausted=charges and {trigger=2,variable='charges',op='==',value=0}
      or {trigger=2,variable='onCooldown',value=1}
    check={trigger=-2,variable='AND',checks={check,exhausted}}
  end
  data.conditions={{check=check,changes={{property='desaturate',value=true}}}}
  if #data.subRegions>1 then
    data.conditions[2]={check={trigger=1,variable='show',value=0},
      changes={{property='sub.1.text_visible',value=false}}}
  end
  if charges then
    local time=data.subRegions[#data.subRegions]
    time.text_anchorPoint=#data.subRegions==2 and 'CENTER' or 'INNER_TOPRIGHT';time.text_fontSize=10
    local count=text('%{2.charges}/%{2.maxCharges}','INNER_BOTTOMLEFT',9)
    -- Fit stacks, duration and charges in three distinct bands (Dire Frenzy).
    if #data.subRegions==2 then
      data.subRegions[1].text_fontSize=8
      time.text_fontSize=8
      count.text_fontSize=8
    end
    count.text_color={.25,.9,1,1}
    data.subRegions[#data.subRegions+1]=count
    if not hunter then
      data.conditions[#data.conditions+1]={check={trigger=2,variable='show',value=0},
        changes={{property='sub.'..#data.subRegions..'.text_visible',value=false}}}
    end
  end
end
-- Use native WA condition transitions, including for effects sharing a CD icon.
local destroSounds={
  soul_shards='RobotBlip.ogg', low_mana='HeartbeatSingle.ogg',
  havoc_active='DoubleWhoosh.ogg', harvest_buff='AcousticGuitar.ogg',
  conflagration_proc='Glass.mp3',
}
local function destroSound(data,key)
  local file=destroSounds[key]
  if not file then return end
  local active=key=='soul_shards' and {trigger=1,variable='power',op='>=',value=5}
    or {trigger=1,variable='show',value=1}
  data.conditions[#data.conditions+1]={
    check={trigger=-2,variable='AND',checks={{trigger=-1,variable='incombat',value=1},active}},
    changes={{property='sound',value={sound_type='Play',sound_channel='SFX',
      sound=[[Interface\AddOns\WeakAuras\Media\Sounds\]]..file}}},
  }
end
local function missingLabel(defs)
  if defs.specId==267 then return {property='sub.1.text_visible',value=false} end
  return {property='sub.1.text_text',value='Missing'}
end
local function shardVisual(data)
  -- Keep the native fractional Power trigger. The four boundaries mark whole
  -- shards without new children, custom scripts, or changes to the import graph.
  local width,height=tonumber(data.width),tonumber(data.height)
  if not width or width<=0 or not height or height<=0 then error('Invalid Soul Shard bar dimensions.') end
  for i=1,4 do
    local divider=text('|','CENTER',height+8)
    divider.text_fontType='None'; divider.text_color={0.02,0.02,0.03,1}
    divider.text_shadowXOffset=0; divider.text_shadowYOffset=0
    divider.text_selfPoint='CENTER'; divider.text_anchorXOffset=width*(i/5-0.5)
    data.subRegions[#data.subRegions+1]=divider
  end
end
function ReboundAuraTemplates:Build(defs)
  defs=defs or ReboundAuraDefinitions
  local group=base(defs.group,'dynamicgroup',defs)
  group.controlledChildren={}; group.scale=1
  group.anchorPoint='BOTTOM'; group.selfPoint='BOTTOM'; group.yOffset=280
  local hunter=defs.class=='HUNTER'
  group.grow='CUSTOM'; group.customGrow=ReboundAuraTemplates.fixedGrow
  group.sort='none'; group.animate=false; group.useLimit=false
  group.space=4; group.rowSpace=4; group.columnSpace=4
  group.desc=defs.summary or 'Rebound Destruction: resources, talent-gated Life Tap/Backdraft/Eradication, Havoc, combat cooldowns, defenses and preparation. Independent of personal aura packs. Includes read-only talent and pet checks.'
  local children={}
  for _,def in ipairs(defs.trackers) do
    local data=base(def,(def.kind=='power' or def.kind=='channel' or def.kind=='resource') and 'aurabar' or 'icon',defs)
    -- Import transport is not an installed display graph. WA installs the group
    -- before children, then links them itself (Transmission.importPendingData).
    data.cooldown=true; data.cooldownSwipe=true; data.cooldownTextDisabled=true
    if def.kind=='power' then
      data.width=240; data.height=22; data.icon=false; data.texture='Blizzard'
      data.orientation='HORIZONTAL'; data.barColor={0.65,0.25,0.9,1}; data.backgroundColor={0.05,0.03,0.08,0.8}
      data.subRegions={{type='aurabar_bar'}}
      trigger(data,{type='status',event='Power',unevent='auto',use_unit=true,unit='player',
        use_powertype=true,powertype=def.powerType,use_showCost=false})
      shardVisual(data)
    elseif def.kind=='own_aura' then
      data.xOffset=-108; data.yOffset=-42; data.displayIcon=def.castId and GetSpellTexture(def.castId)
      data.subRegions={text('%p'),text('Immolate','OUTER_BOTTOM',11)}
      trigger(data,{type='aura2',unit='target',debuffType='HARMFUL',ownOnly=true,
        useExactSpellId=true,auraspellids={tostring(def.auraId)},useName=false,
        matchesShowOn='showAlways',unitExists=false})
      trigger(data,{type='status',event='Unit Characteristics',unevent='auto',use_unit=true,
        unit='target',use_attackable=true})
      trigger(data,{type='status',event='Health',unevent='auto',use_unit=true,
        unit='target',use_health=true,health_operator='>',health='0'})
      data.conditions={{check={trigger=1,variable='buffed',value=0},changes={
        {property='desaturate',value=true},{property='color',value={1,0.25,0.25,1}},
        missingLabel(defs),
      }}}
    elseif def.kind=='charges' and not def.label then
      data.xOffset=-36; data.yOffset=-42; data.displayIcon=def.castId and GetSpellTexture(def.castId)
      data.subRegions={text('%charges/%maxCharges','INNER_TOP',13),text('%p','INNER_BOTTOM',11),text('Conflagrate','OUTER_BOTTOM',11)}
      trigger(data,{type='status',event='Cooldown Progress (Spell)',unevent='auto',
        spellName=def.castId,use_exact_spellName=true,use_genericShowOn=true,
        genericShowOn='showAlways',track='charges',use_showgcd=false,use_ignoreSpellKnown=false})
    elseif def.label then
      data.xOffset=def.x; data.yOffset=def.y; data.displayIcon=def.castId and GetSpellTexture(def.castId)
      data.subRegions={text('%p'),text(def.caption or def.label,'OUTER_BOTTOM',def.caption and 8 or 10)}
      if def.talent then
        data.load.use_talent=true; data.load.talent={single=def.talent,multi={}}
      elseif def.talents then
        data.load.use_talent=false; data.load.talent={multi={}}
        for _,index in ipairs(def.talents) do data.load.talent.multi[index]=true end
      end
      if def.combat~=nil then data.load.use_combat=def.combat end
      if def.kind=='resource' then
        data.width=240; data.height=18; data.icon=false; data.texture='Blizzard'; data.orientation='HORIZONTAL'
        data.barColor={0.2,0.75,1,1}; data.backgroundColor={0.03,0.03,0.05,0.8}
        data.subRegions={{type='aurabar_bar'},text(def.powerType==99 and 'Stagger: %percentpower%' or '%power / %t','CENTER',11)}
        trigger(data,{type='status',event='Power',unevent='auto',use_unit=true,unit='player',use_powertype=true,powertype=def.powerType})
      elseif def.kind=='rune' then
        data.width=32; data.height=32
        data.subRegions={text('%p'),text(def.label,'OUTER_BOTTOM',9)}
        trigger(data,{type='status',event='Death Knight Rune',unevent='auto',use_rune=true,rune=def.rune,
          use_genericShowOn=true,genericShowOn='showAlways'})
        data.conditions={{check={trigger=1,variable='onCooldown',value=1},changes={{property='desaturate',value=true},{property='color',value={0.4,0.4,0.4,1}}}}}
      elseif def.kind=='combo' then
        data.subRegions={text('%n','OUTER_BOTTOM',11)}
        trigger(data,{type='custom',custom_type='stateupdate',check='event',
          events='COMBAT_LOG_EVENT_UNFILTERED PLAYER_ENTERING_WORLD PLAYER_SPECIALIZATION_CHANGED PLAYER_DEAD',
          custom=ReboundAuraTemplates.comboTrigger})
      elseif def.kind=='buff' or def.kind=='debuff' or def.kind=='multi_aura' or def.kind=='group_aura' then
        local unit=def.kind=='group_aura' and 'group' or def.kind=='multi_aura' and 'multi'
          or def.unit or (def.kind=='buff' and 'player' or 'target')
        trigger(data,{type='aura2',unit=unit,debuffType=(def.kind=='buff' or def.kind=='group_aura') and 'HELPFUL' or 'HARMFUL',
          ownOnly=unit~='pet',useExactSpellId=true,auraspellids={tostring(def.auraId)},useName=false,
          matchesShowOn=def.missing and 'showAlways' or def.missingOnly and 'showOnMissing' or 'showOnActive',
          unitExists=false,showClones=false,combineMode='showLowest',
          -- WA 2.16 classifies multi as a group. matchesShowOn alone lets
          -- zero matches emit a visible fallback with infinite expiration.
          useMatch_count=unit=='multi' or nil,match_countOperator='>',match_count='0',
          useGroup_count=def.kind=='group_aura' or nil,group_countOperator='>',group_count='0'})
        if def.stacks then
          data.subRegions[1]=text(def.maxStacks and ('%stacks/'..def.maxStacks) or hunter and '%stacks' or '%s','INNER_TOPRIGHT',11)
          if hunter then data.subRegions[1].text_color={1,.82,.22,1} end
          data.subRegions[#data.subRegions+1]=text('%p','INNER_BOTTOMLEFT',10)
        end
        if def.kind=='group_aura' then
          data.subRegions[1]=text('%unitCount','INNER_TOPRIGHT',11)
          data.subRegions[#data.subRegions+1]=text('%p','INNER_BOTTOMLEFT',10)
        end
        if def.missing then
          data.conditions={{check={trigger=1,variable='buffed',value=0},changes={
            {property='desaturate',value=true},{property='color',value={1,0.25,0.25,1}},
            missingLabel(defs),
          }}}
        end
        if def.missingOnly then data.subRegions[1].text_text='Missing'; data.color={1,0.4,0.2,1} end
        if def.kind=='debuff' and unit=='target' then
          trigger(data,{type='status',event='Unit Characteristics',unevent='auto',use_unit=true,unit='target',use_attackable=true})
          trigger(data,{type='status',event='Health',unevent='auto',use_unit=true,unit='target',use_health=true,health_operator='>',health='0'})
        end
      elseif def.kind=='cooldown' or def.kind=='charges' then
        trigger(data,{type='status',event='Cooldown Progress (Spell)',unevent='auto',spellName=def.castId,
          use_exact_spellName=true,use_genericShowOn=true,genericShowOn=(hunter or def.kind=='charges') and 'showAlways' or 'showOnCooldown',
          track=(def.showCharges or def.kind=='charges') and 'charges' or 'auto',use_showgcd=false,use_ignoreSpellKnown=false,
          use_matchedRune=defs.class=='DEATHKNIGHT'})
        if hunter then
          data.progressPrecision=0
          if def.showCharges then
            data.subRegions={text('%charges/%maxCharges','INNER_TOPRIGHT',11),text('%p','INNER_BOTTOMLEFT',10)}
            data.subRegions[1].text_color={.25,.9,1,1}
          end
          -- A partial recharge still leaves the spell usable. Never grey it
          -- solely because the recharge clock is running.
          local unavailable=def.showCharges and {trigger=1,variable='charges',op='==',value=0}
            or {trigger=1,variable='onCooldown',value=1}
          data.conditions={{check=unavailable,changes={{property='desaturate',value=true}}}}
        end
        if def.kind=='charges' then data.subRegions[1].text_text='%charges/%maxCharges' end
      elseif def.kind=='service_cd' then
        data.triggers.disjunctive='any'; data.triggers.activeTriggerMode=-10
        for _,id in ipairs(def.spellIds) do
          trigger(data,{type='status',event='Cooldown Progress (Spell)',unevent='auto',spellName=id,
            use_exact_spellName=true,use_genericShowOn=true,genericShowOn='showOnCooldown',
            track='auto',use_showgcd=false,use_ignoreSpellKnown=false})
        end
      elseif def.kind=='channel' then
        data.width=240; data.height=18; data.icon=false; data.texture='Blizzard'; data.orientation='HORIZONTAL'
        data.barColor={1,0.4,0.1,1}; data.backgroundColor={0,0,0,0.7}
        data.subRegions={{type='aurabar_bar'},text('%p')}
        trigger(data,{type='status',event='Cast',unevent='auto',use_unit=true,unit='player',use_spellId=true,spellId=tostring(def.castId)})
      elseif def.kind=='low_mana' then
        data.subRegions[1].text_text='Mana'; data.color={0.3,0.6,1,1}
        trigger(data,{type='status',event='Power',unevent='auto',use_unit=true,unit='player',
          use_powertype=true,powertype=0,use_percentpower=true,percentpower_operator='<',percentpower='20'})
      elseif def.kind=='pet_missing' then
        data.subRegions[1].text_text='No pet'; data.color={1,0.4,0.2,1}
        trigger(data,{type='status',event='Conditions',unevent='auto',use_HasPet=false})
      elseif def.kind=='item_missing' then
        data.subRegions[1].text_text='Empty'; data.color={1,0.4,0.2,1}
        trigger(data,{type='status',event='Item Count',unevent='auto',itemName=def.itemId,
          use_count=true,count_operator='==',count='0',use_includeBank=false,use_includeCharges=false})
      elseif def.kind=='item_cd' then
        trigger(data,{type='status',event='Cooldown Progress (Item)',unevent='auto',itemName=def.itemId,
          use_genericShowOn=true,genericShowOn='showOnCooldown'})
      else error('Unsupported Rebound aura template: '..tostring(def.kind)) end
      if defs.specId==267 and (def.key=='pet_missing' or def.key=='sacrifice') then
        petReminder(data,def.key=='sacrifice')
      end
      -- Do not warn a dead/ghost player to maintain buffs, mana or preparation.
      -- Focus has no maintenance warning. Let the native Power trigger drive
      -- the bar independently of the mount / vehicle Conditions trigger.
      if def.kind~='service_cd' and def.kind~='combo' and not (def.kind=='resource' and def.powerType==2) then
        trigger(data,{type='status',event='Conditions',unevent='auto',use_alive=true,use_vehicle=false,use_mounted=false,use_HasPet=def.petRequired and true or nil})
      end
    else
      error('Unsupported Rebound aura template: '..tostring(def.kind))
    end
    -- Standalone warning icons already convey their state through color.
    if defs.specId==267 and (def.missingOnly or def.kind=='low_mana' or
        def.kind=='pet_missing' or def.kind=='item_missing') then
      data.subRegions={}
    end
    -- Shared visual policy for every spec: icons communicate spells; only
    -- state (time, stacks, counts and warnings) uses text.
    if data.regionType=='icon' then
      local kept={}
      for _,sub in ipairs(data.subRegions) do
        if sub.type~='subtext' or sub.text_anchorPoint~='OUTER_BOTTOM' then
          kept[#kept+1]=sub
        elseif def.kind=='combo' then
          sub.text_anchorPoint='INNER_BOTTOM'; sub.text_fontSize=8
          kept[#kept+1]=sub
        end
      end
      for _,sub in ipairs(kept) do
        if sub.type=='subtext' and sub.text_anchorPoint=='OUTER_TOP' then
          sub.text_anchorPoint='INNER_TOP'; sub.text_fontSize=8
        end
      end
      local labels={}
      for _,sub in ipairs(kept) do if sub.type=='subtext' then labels[#labels+1]=sub end end
      if #labels==2 then
        for i,sub in ipairs(labels) do
          local bottom=sub.text_text=='%p' or (labels[1].text_text~='%p' and labels[2].text_text~='%p' and i==2)
          sub.text_anchorPoint=bottom and 'INNER_BOTTOMLEFT' or 'INNER_TOPRIGHT'
          sub.text_fontSize=math.min(sub.text_fontSize,bottom and 10 or 11)
        end
      end
      data.subRegions=kept
    end
    -- A common hierarchy: mechanic state first, recharge information second.
    local secondary=not def.combatAnchor and (def.kind=='cooldown' or def.kind=='charges' or def.kind=='service_cd' or def.kind=='item_cd')
    if hunter and def.kind=='cooldown' then
      data.load.use_combat=true
      -- Dire Frenzy replaces Dire Beast. Avoid two icons on clients which
      -- still report the base spell as known after a talent change.
      if defs.specId==253 and def.castId==120679 then
        data.load.use_talent=false;data.load.talent={multi={[4]=true,[6]=true}}
      end
    elseif def.kind=='cooldown' or def.kind=='charges' or def.kind=='service_cd' then
      -- Keep native cooldown timing. A separate duration gate suppresses short
      -- rotational CDs without hiding the last seconds of a major cooldown.
      local ids=def.spellIds or {def.castId}
      local checks={}
      for _,id in ipairs(ids) do checks[#checks+1]='long('..id..')' end
      local count=#data.triggers
      for _,entry in ipairs(data.triggers) do
        if entry.trigger.event=='Cooldown Progress (Spell)' then entry.trigger.genericShowOn='showOnCooldown' end
      end
      durationGate(data,checks)
      if def.kind=='service_cd' then
        local terms={}; for i=1,count do terms[#terms+1]='t['..i..']' end
        data.triggers.disjunctive='custom'
        data.triggers.customTriggerLogic='function(t) return ('..table.concat(terms,' or ')..') and t['..(count+1)..'] end'
      end
    end
    if def.recharge then combineEffect(data,def,defs,hunter) end
    data.reboundAura.lane=secondary and 'cooldown' or 'mechanic'
    if def.combatAnchor or (def.recharge and def.recharge.combatAnchor) then data.reboundAura.lane='core' end
    if secondary then
      data.width=24; data.height=24
      -- Native showOnCooldown hides ready icons on its own. Unloading at
      -- combat end loses the countdown. Hunter ready references stay combat-only.
      data.load.use_combat=hunter and def.kind=='cooldown' or nil
      for _,sub in ipairs(data.subRegions or {}) do
        if sub.type=='subtext' then sub.text_fontSize=def.kind=='charges' and 9 or 10 end
      end
    end
    data.xOffset=0; data.yOffset=0
    data.reboundAura.layout=def.kind=='rune' and 'rune' or data.regionType=='aurabar' and 'bar' or 'icon'
    if defs.specId==267 then destroSound(data,def.key) end
    children[#children+1]=data
  end
  self:AssignSlots(children,hunter)
  return {d=group,c=children}
end

-- GetSpellBaseCooldown returns milliseconds; charges expose seconds. Use the
-- whole recharge duration, never remaining time. Unknown data fails closed.
ReboundAuraTemplates.longCooldownGate = [[function()
  local function long(id)
    local base=GetSpellBaseCooldown and GetSpellBaseCooldown(id)
    local _,duration=GetSpellCooldown(id)
    local charges,maxCharges,start,recharge=GetSpellCharges(id)
    return (tonumber(base) or 0)>=45000 or (tonumber(duration) or 0)>=45
      or (tonumber(recharge) or 0)>=45
  end
]]

-- Legion CLEU passes arguments directly. Only player successful eligible casts
-- change history; damage ticks, pets, failed casts and non-combo utility are ignored.
-- Eligibility is NOT the planner's Movement/Utility role. Legion FSK and ToD
-- count as combo fillers in Babylonius' tested 2016 ability matrix:
-- https://www.peakofserenity.com/2016/07/26/spotlight-hit-combo-and-mastery/
-- This establishes the historical list, not Tauri-specific CLEU acceptance.
ReboundAuraTemplates.comboTrigger = [[function(states,event,...)
  if event=='OPTIONS' then return false end
  if event=='PLAYER_ENTERING_WORLD' or event=='PLAYER_DEAD' or event=='PLAYER_SPECIALIZATION_CHANGED' then
    if event=='PLAYER_SPECIALIZATION_CHANGED' and (...)~='player' then return false end
    aura_env.lastAttack=nil; aura_env.lastStamp=nil
    if states[''] then states[''].show=false; states[''].changed=true; return true end
    return false
  end
  if event~='COMBAT_LOG_EVENT_UNFILTERED' then return false end
  local timestamp,subevent,_,sourceGUID,_,_,_,_,_,_,_,spellID=...
  if subevent~='SPELL_CAST_SUCCESS' or sourceGUID~=UnitGUID('player') then return false end
  local eligible={ [100780]=true,[100784]=true,[107428]=true,[113656]=true,
    [101546]=true,[117952]=true,[123986]=true,[115098]=true,[116847]=true,
    [152175]=true,[205320]=true,[115080]=true,[101545]=true }
  if not eligible[spellID] then return false end
  if aura_env.lastStamp==timestamp and aura_env.lastAttack==spellID then return false end
  local repeated=aura_env.lastAttack==spellID
  aura_env.lastAttack=spellID; aura_env.lastStamp=timestamp
  states['']={show=true,changed=true,progressType='static',value=1,total=1,
    icon=GetSpellTexture(spellID),name=repeated and 'Repeated\nchange attack' or 'Last attack\navoid repeat',spellId=spellID}
  return true
end]]

-- Allocate from the complete spec manifest once, never from the visible
-- subset. Hidden effects leave an empty location, not a placeholder icon.
function ReboundAuraTemplates:AssignSlots(children,hunter)
  local lanes={bar={},rune={},core={},mechanic={},cooldown={}}
  for _,d in ipairs(children) do
    local meta=d.reboundAura
    local lane=lanes[meta.layout] or lanes[meta.lane]
    lane[#lane+1]=d
  end
  local y=0
  for _,bar in ipairs(lanes.bar) do
    bar.reboundAura.slotX=0;bar.reboundAura.slotY=y
    y=y+bar.height+4
  end
  local function row(items,columns,step)
    for start=1,#items,columns do
      local count=math.min(columns,#items-start+1)
      for n=1,count do
        local meta=items[start+n-1].reboundAura
        meta.slotX=(n-(count+1)/2)*step
        meta.slotY=y
      end
      y=y+step
    end
  end
  row(lanes.rune,6,36)
  row(lanes.core,8,36)
  if hunter then row(lanes.cooldown,10,28) end
  row(lanes.mechanic,8,36)
  if not hunter then row(lanes.cooldown,10,28) end
end

ReboundAuraTemplates.fixedGrow = [[function(positions, active)
  for i,region in ipairs(active) do
    local meta=region.data.reboundAura
    positions[i]={meta.slotX,meta.slotY,true}
  end
end]]
