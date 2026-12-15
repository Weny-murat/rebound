ReboundAuraTemplates = {}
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
local function shardVisual(data)
  -- Keep the native fractional Power trigger. The four boundaries mark whole
  -- shards without new children, custom scripts, or changes to the import graph.
  local width,height=tonumber(data.width),tonumber(data.height)
  if not width or width<=0 or not height or height<=0 then error('Invalid Soul Shard bar dimensions.') end
  local label=data.subRegions[2]
  label.text_anchorPoint='CENTER'; label.text_selfPoint='CENTER'
  label.text_anchorXOffset=0; label.text_anchorYOffset=0
  label.text_fontSize=11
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
  group.grow='CUSTOM'; group.customGrow=hunter and ReboundAuraTemplates.hunterGrow or ReboundAuraTemplates.compactGrow
  group.sort='none'; group.animate=false; group.useLimit=false
  group.space=4; group.rowSpace=4; group.columnSpace=4
  group.desc=defs.summary or 'Rebound Destruction: resources, talent-gated Life Tap/Backdraft/Eradication, Havoc, combat cooldowns, defenses and preparation. Independent of personal aura packs. Built-in triggers only; live acceptance pending.'
  local children={}
  for _,def in ipairs(defs.trackers) do
    local data=base(def,(def.kind=='power' or def.kind=='channel' or def.kind=='resource') and 'aurabar' or 'icon',defs)
    -- Import transport is not an installed display graph. WA installs the group
    -- before children, then links them itself (Transmission.importPendingData).
    data.cooldown=true; data.cooldownSwipe=true; data.cooldownTextDisabled=true
    if def.kind=='power' then
      data.width=240; data.height=22; data.icon=false; data.texture='Blizzard'
      data.orientation='HORIZONTAL'; data.barColor={0.65,0.25,0.9,1}; data.backgroundColor={0.05,0.03,0.08,0.8}
      data.subRegions={{type='aurabar_bar'},text('Soul Shards: %power / %t')}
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
        {property='sub.1.text_text',value='Missing'},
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
          useGroup_count=def.kind=='group_aura' or nil,group_countOperator='>',group_count='0'})
        if def.stacks then
          data.subRegions[1]=text(def.maxStacks and ('%stacks/'..def.maxStacks) or hunter and '%stacks' or '%s','INNER_TOPRIGHT',11)
          if hunter then data.subRegions[1].text_color={1,.82,.22,1} end
          data.subRegions[#data.subRegions+1]=text('%p','INNER_BOTTOMLEFT',10)
        end
        if def.kind=='multi_aura' then data.subRegions[#data.subRegions+1]=text('%unitName','OUTER_TOP',10) end
        if def.kind=='group_aura' then
          data.subRegions[1]=text('%unitCount','INNER_TOPRIGHT',11)
          data.subRegions[#data.subRegions+1]=text('%p','INNER_BOTTOMLEFT',10)
        end
        if def.missing then
          data.conditions={{check={trigger=1,variable='buffed',value=0},changes={
            {property='desaturate',value=true},{property='color',value={1,0.25,0.25,1}},
            {property='sub.1.text_text',value='Missing'},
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
      -- Do not warn a dead/ghost player to maintain buffs, mana or preparation.
      -- Focus has no maintenance warning. Let the native Power trigger drive
      -- the bar independently of the mount / vehicle Conditions trigger.
      if def.kind~='service_cd' and def.kind~='combo' and not (def.kind=='resource' and def.powerType==2) then
        trigger(data,{type='status',event='Conditions',unevent='auto',use_alive=true,use_vehicle=false,use_mounted=false,use_HasPet=def.petRequired and true or nil})
      end
    else
      error('Unsupported Rebound aura template: '..tostring(def.kind))
    end
    -- Shared visual policy for every spec: icons communicate spells; only
    -- state (time, stacks, counts, target identity and warnings) uses text.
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
        if sub.type=='subtext' and sub.text_text=='%unitName' then
          sub.text_automaticWidth='Fixed'; sub.text_fixedWidth=data.width-2
          sub.text_wordWrap='Elide'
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
      trigger(data,{type='custom',custom_type='status',check='event',
        events='SPELL_UPDATE_COOLDOWN SPELL_UPDATE_CHARGES SPELLS_CHANGED PLAYER_TALENT_UPDATE',
        custom=ReboundAuraTemplates.longCooldownGate..' return '..table.concat(checks,' or ')..' end',
        custom_hide='timed'})
      if def.kind=='service_cd' then
        local terms={}; for i=1,count do terms[#terms+1]='t['..i..']' end
        data.triggers.disjunctive='custom'
        data.triggers.customTriggerLogic='function(t) return ('..table.concat(terms,' or ')..') and t['..(count+1)..'] end'
      end
    end
    data.reboundAura.lane=secondary and 'cooldown' or 'mechanic'
    if def.combatAnchor then data.reboundAura.lane='core' end
    if secondary then
      data.width=24; data.height=24
      data.load.use_combat=true
      for _,sub in ipairs(data.subRegions or {}) do
        if sub.type=='subtext' then sub.text_fontSize=def.kind=='charges' and 9 or 10 end
      end
    end
    data.xOffset=0; data.yOffset=0
    data.reboundAura.layout=def.kind=='rune' and 'rune' or data.regionType=='aurabar' and 'bar' or 'icon'
    children[#children+1]=data
  end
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

-- A proc coming or going must never move the Hunter's cooldown rows.
ReboundAuraTemplates.hunterGrow = [[function(positions, active)
  local lanes={bar={},core={},cooldown={},mechanic={}}
  for i,region in ipairs(active) do
    local meta=region.data.reboundAura or {}
    local row=meta.layout=='bar' and lanes.bar or lanes[meta.lane] or lanes.mechanic
    row[#row+1]=i
  end
  local y=0
  local function pack(row,columns,step)
    for start=1,#row,columns do
      local count=math.min(columns,#row-start+1)
      for n=1,count do
        local index=row[start+n-1]
        positions[index]={(n-(count+1)/2)*step,y,true}
      end
      y=y+step
    end
  end
  pack(lanes.bar,1,22)
  pack(lanes.core,8,36)
  pack(lanes.cooldown,10,28)
  pack(lanes.mechanic,8,36)
end]]

-- Presentation only: pack visible trackers without holes or spell-specific rules.
-- BOTTOM anchoring keeps resources fixed above the five learning bar rows.
ReboundAuraTemplates.compactGrow = [[function(positions, active)
  local bars,runes,icons,cooldowns={},{},{},{}
  for i,region in ipairs(active) do
    local layout=region.data.reboundAura and region.data.reboundAura.layout
    local bucket=layout=='bar' and bars or layout=='rune' and runes
      or region.data.reboundAura.lane=='cooldown' and cooldowns or icons
    bucket[#bucket+1]=i
  end
  local y=0
  for _,i in ipairs(bars) do
    positions[i]={0,y,true}
    y=y+(active[i].data.height or 18)+4
  end
  if #runes>0 then
    for n,i in ipairs(runes) do positions[i]={(n-(#runes+1)/2)*36,y,true} end
    y=y+36
  end
  for start=1,#icons,8 do
    local count=math.min(8,#icons-start+1)
    for n=1,count do
      local i=icons[start+n-1]
      positions[i]={(n-(count+1)/2)*36,y,true}
    end
    y=y+36
  end
  if #cooldowns>0 and #icons>0 then y=y+4 end
  for start=1,#cooldowns,10 do
    local count=math.min(10,#cooldowns-start+1)
    for n=1,count do
      local i=cooldowns[start+n-1]
      positions[i]={(n-(count+1)/2)*28,y,true}
    end
    y=y+28
  end
end]]
