ReboundAuraTemplates = {}
-- Each row selects actual aura IDs for urgency, and cast IDs for short timers.
-- No rotation prediction. Durations and available charges come from WeakAuras.
local priorities={
  [71] ={focus={208086,209706,60503},short={12294}}, -- Arms
  [72] ={focus={184362,200875,206316},short={23881,85288}},
  [73] ={focus={132404,190456},short={23922}},
  [65] ={focus={54149,216413,200025},short={20473,85222}},
  [66] ={focus={132403,188370},short={31935,184092}},
  [70] ={focus={197277,223819,224668},short={184575,205273}},
  [253]={focus={217200,118455}},
  [254]={focus={187131,194594,223138}},
  [255]={focus={190931,201081}},
  [259]={focus={703,1943,245389},short={703,200806}},
  [260]={focus={195627,193359},short={199804}},
  [261]={focus={185422,195452},short={209782}},
  [256]={focus={194384,198069},short={47540}},
  [257]={focus={114255,41635},short={2050,34861}},
  [258]={focus={194249,34914,589},short={8092,32379}},
  [250]={focus={195181,81141},short={50842,43265}},
  [251]={focus={51124,59052,194879},short={57330,194913}},
  [252]={focus={194310,191587,81340},short={43265,152280}},
  [262]={focus={77762,188389,210714},short={51505,117014}},
  [263]={focus={201846,215785,194084},short={17364}},
  [264]={focus={53390,61295},short={73920,5394}},
  [62] ={focus={79683,205025},short={116011}},
  [63] ={focus={48107,48108},short={108853,194466}},
  [64] ={focus={44544,190446},short={214634,157997}},
  [265]={focus={980,30108,216708},short={205179}},
  [266]={focus={205146,196606,603},short={104316,211714}},
  [267]={focus={157736,117828,80240},short={152108,17877}},
  [268]={focus={215479,228563},short={121253}},
  [269]={focus={196741,116768,195321},short={113656,107428,152175}},
  [270]={focus={119611,197206,202090},short={107428}},
  [102]={focus={164545,164547,164812,164815},short={202767}},
  [103]={focus={1079,155722,145152},short={202028}},
  [104]={focus={192081,192090,213708},short={33917}},
  [105]={focus={33763,16870,114108},short={18562}},
  [577]={focus={162264,208628,206491},short={188499,198013}},
  [581]={focus={203981,203819,178740},short={207407}},
}
-- Effect -> button. Do not guess pairings from a localized display name.
local spellPairs={
  [66]={[132403]=53600,[188370]=26573},
  [70]={[197277]=20271,[224668]=231895},
  [71]={[208086]=167105},
  [73]={[132404]=2565},
  [103]={[210723]=210722},
  [104]={[158792]=80313},
  [250]={[81256]=49028},
  [255]={[194858]=194855},
  [257]={[41635]=33076},
  [259]={[245389]=245388},
  [261]={[185422]=185313},
  [263]={[187878]=187874},
  [268]={[120954]=115203,[123725]=115181,[215479]=115308},
  [270]={[119611]=115151,[191840]=191837},
  [577]={[162264]=191427,[209426]=196718,[211048]=247938,[212800]=198589},
  [581]={[203819]=203720,[207744]=204021},
}
local chargeSpells={}
for _,spell in ipairs({116011,194466,53595,53600,204019,210191,202767,61336,202028,
    50842,221699,207317,205351,185313,193786,115308,122281,203720,194679,22842,217020,205181}) do
  chargeSpells[spell]=true
end
-- Only use a denominator for reviewed Legion stacks. Talent-dependent maxima
-- such as Agony and open-ended counters such as Juggernaut stay numeric.
local stackLimits={
  [79683]=3,[44544]=2,[114255]=2,[194594]=2,[190931]=6,[201081]=4,[53390]=2,
  [195181]=10,[194310]=8,[51714]=5,[194879]=3,[210714]=4,[205495]=3,
  [202090]=3,[195321]=10,[196741]=6,[145152]=2,[192090]=3,[212988]=5,
  [203981]=5,[217200]=3,[16246]=2,[216695]=12,[205025]=2,[203975]=3,
}
local function contains(list,id)
  for _,v in ipairs(list or {}) do if v==id then return true end end
end
ReboundAuraTemplates.priorities=priorities

-- Resolve pairs before both import and installed-group validation. Keep the
-- effect's identity. Cast bars and maintenance warnings have separate jobs.
for _,defs in pairs(ReboundAuraPackages) do
  local rules=priorities[defs.specId]
  local pairsForSpec=spellPairs[defs.specId] or {}
  local effects={}
  for _,d in ipairs(defs.trackers) do
    d.focus=contains(rules.focus,d.auraId)
    d.shortTimer=d.kind=='cooldown' and contains(rules.short,d.castId) or nil
    if stackLimits[d.auraId] then d.stacks=true;d.maxStacks=stackLimits[d.auraId] end
    if d.kind=='cooldown' and chargeSpells[d.castId] then d.showCharges=true end
    if d.castId and not d.missing and not d.missingOnly and
       (d.kind=='buff' or d.kind=='debuff' or d.kind=='multi_aura' or d.kind=='group_aura') then
      effects[pairsForSpec[d.auraId] or d.castId]=d
    end
  end
  local keep={}
  for _,d in ipairs(defs.trackers) do
    local effect=effects[d.castId]
    if effect and (d.kind=='cooldown' or d.kind=='charges') and effect.talent==d.talent
       and not d.talents and not effect.talents then
      effect.recharge=d
      effect.pairedCast=pairsForSpec[effect.auraId]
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
local function sacrificeTimer(data,seconds)
  data.subRegions={text('%p','CENTER',12)}
  data.color={1,.8,.35,1}
  trigger(data,{type='custom',custom_type='stateupdate',check='event',
    events='UNIT_AURA:player UNIT_PET:player PLAYER_ENTERING_WORLD PLAYER_TALENT_UPDATE PLAYER_SPECIALIZATION_CHANGED REBOUND_SACRIFICE_WINDOW',
    customVariables='{buffed={display="Demonic Power",type="bool"}}',
    custom=([=[function(states,event)
      if event=='OPTIONS' then return false end
      local now,window=GetTime(),%d
      local buffName=GetSpellInfo(196099)
      local expires,duration,icon
      for i=1,255 do
        local name,_,texture,_,_,length,finish,_,_,_,id=UnitBuff('player',i)
        if not name then break end
        if id==196099 or id==108503 or name==buffName then
          if not expires or (finish or 0)>expires then
            expires,duration,icon=finish or 0,length,texture
          end
        end
      end
      local env=aura_env
      if env.reboundExpires~=expires then
        if env.reboundTimer then env.reboundTimer:Cancel();env.reboundTimer=nil end
        env.reboundExpires=expires
        if expires and expires-now>window then
          env.reboundTimer=C_Timer.NewTimer(expires-now-window+.05,function()
            env.reboundTimer=nil
            WeakAuras.ScanEvents('REBOUND_SACRIFICE_WINDOW')
          end)
        end
      end
      local old=states['']
      if expires and (expires==0 or expires-now>window) then
        if not old or not old.show then return false end
        old.show=false;old.changed=true;return true
      end
      local active=expires~=nil and expires>now
      if old and old.show and old.buffed==active and old.expirationTime==(active and expires or nil) then return false end
      states['']={show=true,changed=true,active=active,buffed=active,
        icon=icon or GetSpellTexture(108503),spellId=108503,
        progressType=active and 'timed' or 'static',value=1,total=1,
        duration=active and (duration or window) or nil,expirationTime=active and expires or nil}
      return true
    end]=]):format(seconds)})
  data.conditions={{check={trigger=1,variable='buffed',value=0},changes={
    {property='desaturate',value=true},{property='color',value={1,.25,.25,1}},
    {property='sub.1.text_visible',value=false}}}}
end
local function petReminder(data,wantSacrifice)
  local source=[=[function()
    local spec=GetSpecialization()
    if not spec or GetSpecializationInfo(spec)~=267 then return false end
    if not %s then
      for i=1,255 do
        local name,_,_,_,_,_,_,_,_,_,id=UnitBuff('player',i)
        if not name then break end
        if id==196099 or id==108503 then return false end
      end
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
    custom=source:format(tostring(wantSacrifice))..(wantSacrifice and 'sacrifice' or 'not sacrifice')..' end'})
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
  end
  ts.activeTriggerMode=-10
  ts.disjunctive='custom'
  -- The effect already owns this slot. Let even a short native cooldown
  -- finish here. Only Hunter's always-visible reference needs a combat gate.
  local gate=#ts>alive and (' and t['..#ts..']') or ''
  ts.customTriggerLogic='function(t) return t['..alive..'] and (('..table.concat(active,' and ')..
    ') or (not t[1] and t[2]'..gate..')) end'
  local check={trigger=1,variable='show',value=0}
  if hunter or charges then
    local exhausted=charges and {trigger=2,variable='charges',op='==',value=0}
      or {trigger=2,variable='onCooldown',value=1}
    check={trigger=-2,variable='AND',checks={check,exhausted}}
  end
  data.conditions={{check=check,changes={{property='desaturate',value=true}}}}
  if #data.subRegions>1 or (defs.class=='MONK' and #data.subRegions==1) then
    data.conditions[2]={check={trigger=1,variable='show',value=0},
      changes={{property='sub.1.text_visible',value=false}}}
  end
  if charges then
    local time=data.subRegions[#data.subRegions]
    if time then
      time.text_anchorPoint=#data.subRegions==2 and 'CENTER' or 'INNER_TOPRIGHT';time.text_fontSize=10
    end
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
-- Use the native remaining-time clock so expiry warnings stop when the
-- cooldown takes over. Never tint the cooldown, a missing aura or a GCD.
local function emphasize(data,def)
  local function change(check,property,value)
    data.conditions[#data.conditions+1]={check=check,changes={{property=property,value=value}}}
  end
  if def.kind=='resource' or def.kind=='power' then
    local p=def.powerType or 7
    local mana=p==0
    data.barColor=mana and {.24,.48,.72,1} or p==99 and {.36,.62,.47,1} or {.32,.64,.69,1}
    local threshold=mana and 20 or p==99 and 40 or 90
    change({trigger=1,variable='percentpower',op=mana and '<=' or '>=',value=threshold},
      'barColor',{.84,.56,.28,1})
    return
  end
  if def.focus then
    local checks={{trigger=1,variable='show',value=1},{trigger=1,variable='duration',op='>',value=0},
      {trigger=1,variable='expirationTime',op='<=',value=3}}
    if def.missing or def.kind=='own_aura' then checks[#checks+1]={trigger=1,variable='buffed',value=1} end
    change({trigger=-2,variable='AND',checks=checks},'color',{1,.73,.45,1})
  end
  if def.maxStacks and def.auraId~=203981 then
    change({trigger=1,variable='stacks',op='>=',value=def.maxStacks},'sub.1.text_color',{1,.74,.36,1})
  end
  if def.auraId==195181 then
    change({trigger=-2,variable='AND',checks={{trigger=1,variable='buffed',value=1},
      {trigger=1,variable='stacks',op='<=',value=4}}},'sub.1.text_color',{1,.58,.43,1})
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
        data.subRegions={}
        data.conditions={{check={trigger=1,variable='repeated',value=1},
          changes={{property='color',value={1,.22,.18,1}}}}}
        trigger(data,{type='custom',custom_type='stateupdate',check='event',
          customVariables='{repeated={display="Repeated attack",type="bool"}}',
          events='COMBAT_LOG_EVENT_UNFILTERED PLAYER_ENTERING_WORLD PLAYER_SPECIALIZATION_CHANGED PLAYER_DEAD',
          custom=ReboundAuraTemplates.comboTrigger})
      elseif def.refreshSeconds then
        sacrificeTimer(data,def.refreshSeconds)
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
        if defs.specId==265 and def.auraId==30108 then
          -- SimC 735-02: five independent DoTs, not stacks on the cast ID.
          -- Also accept the base ID on servers that use it directly.
          data.triggers[1].trigger.auraspellids={'30108','233490','233496','233497','233498','233499'}
          data.subRegions={text('%matchCount','INNER_TOPRIGHT',11),text('%p','INNER_BOTTOMLEFT',10)}
        elseif def.stacks then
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
        if def.readyReminder then
          local cd=data.triggers[1].trigger
          cd.genericShowOn='showAlways'
          cd.use_remaining=true;cd.remaining_operator='<=';cd.remaining=tostring(def.readyReminder)
          data.subRegions={}
          trigger(data,{type='aura2',unit='multi',debuffType='HARMFUL',ownOnly=true,
            useExactSpellId=true,auraspellids={'157736'},useName=false,matchesShowOn='showOnActive',
            useMatch_count=true,match_countOperator='>',match_count='0',showClones=false,combineMode='showLowest'})
        elseif hunter or def.showCharges then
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
    elseif not def.readyReminder and not def.shortTimer and not def.showCharges and (def.kind=='cooldown' or def.kind=='charges' or def.kind=='service_cd') then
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
    -- Strip only timers before charge conditions bind their subregion indices.
    if defs.class=='MONK' then
      for i=#data.subRegions,1,-1 do
        if data.subRegions[i].text_text=='%p' then table.remove(data.subRegions,i) end
      end
    end
    local fragments=defs.specId==581 and def.auraId==203981
    if fragments then
      -- Make the cap readable without adding an extra display or a sound.
      data.width=32; data.height=32
      data.cooldown=false; data.cooldownSwipe=false
      data.subRegions={text('%stacks/5','CENTER',13)}
      data.conditions={}
      local function threshold(op,n,tint,size)
        table.insert(data.conditions,{check={trigger=1,variable='stacks',op=op,value=n},changes={
          {property='sub.1.text_color',value=tint},{property='sub.1.text_fontSize',value=size}}})
      end
      threshold('==',4,{1,.80,.44,1},15)
      threshold('>=',5,{1,.52,.39,1},16)
    end
    if def.recharge then combineEffect(data,def,defs,hunter) end
    data.reboundAura.lane=secondary and 'cooldown' or 'mechanic'
    if def.focus or def.combatAnchor or (def.recharge and def.recharge.combatAnchor) then data.reboundAura.lane='core' end
    if secondary then
      data.width=24; data.height=24
      -- Native showOnCooldown hides ready icons on its own. Unloading at
      -- combat end loses the countdown. Hunter ready references stay combat-only.
      data.load.use_combat=(def.readyReminder or hunter and def.kind=='cooldown') and true or nil
      for _,sub in ipairs(data.subRegions or {}) do
        if sub.type=='subtext' then sub.text_fontSize=def.kind=='charges' and 9 or 10 end
      end
    end
    data.xOffset=0; data.yOffset=0
    data.reboundAura.layout=def.kind=='rune' and 'rune' or data.regionType=='aurabar' and 'bar' or 'icon'
    emphasize(data,def)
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
  states['']={show=true,changed=true,progressType='static',value=1,total=1,repeated=repeated,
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

-- The PvE preset changes the runtime grow function only for stock Rebound
-- groups. The imported template, positions and personal groups stay untouched.
local function hudLane(def,d,actions)
  local meta=d.reboundAura
  if meta.layout=='bar' or meta.layout=='rune' then return meta.layout end
  local a=actions[def.castId]
  local role=a and a.role
  if (ReboundGroupTools and ReboundGroupTools.IsPersonalDefensive and ReboundGroupTools:IsPersonalDefensive(def.castId))
    or role=='Defensive' or role=='Healing' or def.kind=='item_cd' or def.kind=='item_missing'
    or def.kind=='pet_missing' or def.kind=='low_mana' or def.missingOnly
    or def.key=='life_tap_buff' then return 'player' end
  if def.kind=='debuff' then return 'target' end
  if meta.lane=='core' or def.kind=='own_aura' or def.kind=='multi_aura'
    or def.kind=='charges' or (def.kind=='cooldown' and (role=='Core' or role=='Frequent use'
    or role=='Area effect' or role=='Talent' and a.raid and a.raid<=22)) then return 'core' end
  if meta.lane=='cooldown' or def.recharge or def.kind=='cooldown' then return 'cd' end
  return 'proc'
end
-- Destruction: one reading line just below the character. Reserve the
-- two inner slots for maintenance even as targets and talent choices change.
local destroSlots={
  low_mana={-126,8},conflagrate={-90,8},backdraft={-54,8},
  life_tap_buff={-18,8},immolate={18,8},havoc_active={54,8},
  rift={90,8},conflagration_proc={126,8},
  soul_shards={0,-18},demonfire_channel={0,44},
  -- Spare positions also keep stale simultaneous talent states separate.
  eradication={-108,-54},harvest_buff={-72,-54},cataclysm={-36,-54},
  demonfire={0,-54},shadowburn={36,-54},burning_rush={72,-54},
  -- Lower cooldown strip above the player cast, then player-side defenses.
  soulstone_cd={-108,-78,true},command_demon={-81,-78,true},
  service_cd={-54,-78,true},doomguard={-27,-78,true},infernal={0,-78,true},
  coil_cd={27,-78,true},shadowfury_cd={54,-78,true},circle_cd={81,-78,true},
  resolve={-289,-70,true},dark_pact={-253,-70,true},healthstone_cd={-217,-70,true},
  sacrifice={-271,-105,true},pet_missing={-235,-105,true},healthstone_missing={-199,-105,true},
}
local function readingLine(top)
  local height=UIParent and UIParent.GetHeight and UIParent:GetHeight()
  if height and ReboundGuide and ReboundGuide.HudCenter then return ReboundGuide:HudCenter(top,height)-24 end
  return math.max(top+12,height and math.floor(height/2)-136 or top+12)
end
local function destroLayout(children,top)
  local slots,byKey={},{}
  local line=readingLine(top)
  for _,d in ipairs(children) do
    local key=d.reboundAura.key
    local pos=destroSlots[key]
    if not pos or (d.width>32 and key~='soul_shards' and key~='demonfire_channel')
      or (key=='soul_shards' and d.height>22) or (pos[2]==-78 and (d.width>24 or d.height>24)) then return end
    local y=pos[2]+(pos[3] and top or line)
    -- Reserve space for the pet cast directly below the new player row.
    if pos[1]<-150 then y=line+24+pos[2] end
    if pos[2]==8 then y=y+(32-d.height)/2 end
    slots[d.uid]={pos[1],y-280}
    byKey[key]=d.uid
  end
  local shared={}
  local function alternative(key,primary)
    if byKey[key] and byKey[primary] then shared[byKey[key]]=byKey[primary] end
  end
  alternative('eradication','life_tap_buff')
  alternative('shadowburn','backdraft')
  alternative('cataclysm','harvest_buff')
  alternative('pet_missing','sacrifice')
  alternative('shadowfury_cd','coil_cd')
  alternative('circle_cd','coil_cd')
  return slots,shared
end
function ReboundAuraTemplates:HudSlots(defs,children,top)
  local lanes={core={},cd={},player={},target={},proc={},bar={},rune={}}
  local info=ReboundPlannerData and ReboundPlannerData[defs.specId]
  local byKey,slots,tiers,shared={},{},{},{}
  for _,def in ipairs(defs.trackers) do byKey[def.key]=def end
  for _,d in ipairs(children) do
    local m=d.reboundAura
    local def=m and byKey[m.key]
    if not d.width or not d.height or d.width>240 or d.height>32 then return end
    if not def or d.uid~=def.uid or m.owner~='Rebound' or not m.slotX or not m.slotY then return end
    local role=hudLane(def,d,info and info.actions or {})
    local lane=lanes[role]
    -- One active alternative per talent row. Preserve separate fallback
    -- coordinates for options previews and stale simultaneous activations.
    if type(def.talent)=='number' and m.layout=='icon' then
      local key=role..'/'..math.ceil(def.talent/3)..'/'..d.width..'/'..d.height
      local first=tiers[key]
      if not first then tiers[key]={uid=d.uid,talent=def.talent}
      elseif first.talent~=def.talent then shared[d.uid]=first.uid end
    end
    lane[#lane+1]=d
  end
  if defs.specId==267 then
    local focus,alternatives=destroLayout(children,top)
    if focus then return focus,alternatives end
  end
  local function place(d,x,y)
    slots[d.uid]={x,top+y-280}
  end
  -- Each row reserves space even when individual effects disappear.
  local function row(items,limit,x,y)
    local width,height=0,0
    for i=1,math.min(#items,limit) do
      local d=items[i]
      width=width+d.width+3;height=math.max(height,d.height)
    end
    if width==0 then return y end
    local left=x-(width-3)/2
    for i=1,math.min(#items,limit) do
      local d=table.remove(items,1)
      place(d,left+d.width/2,y);left=left+d.width+3
    end
    return y+height+3
  end
  local cdWidth,cdCount=0,0
  for _,d in ipairs(lanes.cd) do
    if cdWidth+d.width>292 then break end
    cdWidth=cdWidth+d.width+3;cdCount=cdCount+1
  end
  row(lanes.cd,cdCount,0,-78)
  row(lanes.core,8,0,-43)
  row(lanes.player,5,-235,-70)
  row(lanes.player,5,-235,-105)
  row(lanes.target,5,235,-98)
  local y=-8
  for _,d in ipairs(lanes.bar) do place(d,0,y);y=y+d.height+3 end
  for _,key in ipairs({'rune','core','proc','cd','player','target'}) do
    local items=lanes[key]
    while #items>0 do y=row(items,8,0,y) end
  end
  return slots,shared
end
-- Apply only to stock bars in the live PvE layout. Restore the WA dimensions
-- when the editor opens or the HUD is released, without changing saved data.
local function shardHeight(region,data,small)
  if not region or not region.SetRegionHeight or not data or data.width~=240 or data.height~=22 then return end
  if region.width~=240 or region.height~=(small and 22 or 10) then return end
  region:SetRegionHeight(small and 10 or 22)
  for i,part in ipairs(region.subRegions or {}) do
    local spec=data.subRegions and data.subRegions[i]
    if spec and spec.text_text=='|' and spec.text_fontSize==30 and part.SetTextHeight then
      part:SetTextHeight(small and 14 or 30)
    end
  end
  return true
end
-- Only change the loaded Rebound group. Older Destruction imports used
-- full words on warning icons. Keep their art and all timers/stack counts.
local legacyWarnings={pet_missing="No pet",low_mana="Mana",healthstone_missing="Empty"}
local function resizeIcon(session,r,data,size)
  if not r or not r.SetRegionWidth or not r.SetRegionHeight or data.regionType~='icon' then return end
  if not session.sizes[r] then session.sizes[r]={w=r.width or data.width,h=r.height or data.height,applied=size} end
  if r.width~=size then r:SetRegionWidth(size) end
  if r.height~=size then r:SetRegionHeight(size) end
  local warning=legacyWarnings[data.reboundAura.key]
  if warning then
    for i,part in ipairs(r.subRegions or {}) do
      local cfg=data.subRegions and data.subRegions[i]
      if cfg and cfg.type=="subtext" and cfg.text_text==warning and part.IsShown and part:IsShown() then
        session.labels[part]={region=r,index=i,text=warning}
        part:Hide()
      end
    end
  end
end
local live
local function releaseHud()
  local old=live;live=nil
  if old then
    for part,info in pairs(old.labels) do
      -- WA recycles subregions when editing. Never show a reassigned label.
      if info.region.subRegions and info.region.subRegions[info.index]==part
        and part.text and part.text:GetText()==info.text then part:Show() end
    end
    for r,s in pairs(old.sizes) do
      if r.width==s.applied and r.height==s.applied then r:SetRegionWidth(s.w);r:SetRegionHeight(s.h) end
    end
  end
  if old and old.shard then shardHeight(old.shard,old.data,false) end
  if old and old.region.growFunc==old.grow then
    old.region.growFunc=old.original
    old.region:PositionChildren()
  end
end
function ReboundAuraTemplates:StockGroup(defs)
  local wa=WeakAuras
  if not defs or not wa or not wa.GetRegion or not wa.GetData then return end
  local group=wa.GetData(defs.group.id)
  if not group or group.grow~='CUSTOM' or not group.reboundAura or group.reboundAura.owner~='Rebound'
    or group.uid~=defs.group.uid or group.customGrow~=self.fixedGrow
    or group.yOffset~=280 or group.xOffset~=0 or group.anchorPoint~='BOTTOM'
    or group.selfPoint~='BOTTOM' or group.scale~=1 then return end
  local region=wa.GetRegion(group.id)
  if not region or not region.PositionChildren or type(region.growFunc)~='function' then return end
  return group,region
end
function ReboundAuraTemplates:WatchPosition(c,w,h)
  if not c or not c.x or not c.y then return end
  local dx=math.max(0,(UIParent:GetWidth()-w)/2-2)
  local dy=math.max(0,(UIParent:GetHeight()-h)/2-2)
  return math.min(dx,math.max(-dx,c.x)),math.min(dy,math.max(-dy,c.y))
end
function ReboundAuraTemplates:SyncHud(db)
  local wa=WeakAuras
  local idx=GetSpecialization and GetSpecialization()
  local defs=idx and ReboundAuraPackages[GetSpecializationInfo(idx)]
  local saved=defs and ReboundLayoutDB and ReboundLayoutDB[defs.specId]
  -- WA preview injects fake states into the same live group. Releasing
  -- here would resurrect both the imported slot grid and duplicate bars.
  local preview=wa and wa.IsOptionsOpen and wa.IsOptionsOpen()
  if not wa or (preview and not ReboundBars) then releaseHud();return end
  local group,region=self:StockGroup(defs)
  if not group then releaseHud();return end
  local moved=saved and saved.watch
  local hud=ReboundHUD
  local power,stripPower,casting
  if defs and wa and ReboundBars and hud and hud.id==defs.specId and hud.active then
    power,stripPower,casting=hud:LiveBars()
    if not (saved and saved.aligned) and hud.AutoWatch then moved=hud:AutoWatch(defs.specId,saved) or moved end
  end
  local top=db and db.reboundHudTop
  if not top and not moved then releaseHud();return end
  local line=top and defs.specId==267 and readingLine(top)
  local height,width=moved and UIParent:GetHeight(),moved and UIParent:GetWidth()
  if live and live.region==region and region.growFunc==live.grow and live.top==top and live.line==line
    and live.moved==moved and live.height==height and live.width==width
    and live.power==power and live.stripPower==stripPower and live.casting==casting then
    if preview~=live.preview then
      live.preview=preview
      region:PositionChildren()
    end
    return
  end
  releaseHud()
  local children={}
  for _,id in ipairs(group.controlledChildren or {}) do
    local child=wa.GetData(id)
    if not child or child.parent~=group.id then return end
    children[#children+1]=child
  end
  if #children==0 then return end
  local slots,shared=self:HudSlots(defs,children,top or 280)
  if not slots then return end
  if not top then
    shared={}
    for _,d in ipairs(children) do slots[d.uid]={d.reboundAura.slotX,d.reboundAura.slotY} end
  end
  local shard,shardData
  if top and defs.specId==267 then
    for _,d in ipairs(children) do
      if d.reboundAura.key=='soul_shards' then
        local bar=wa.GetRegion(d.id)
        if shardHeight(bar,d,true) then
          shard,shardData=bar,d
          slots[d.uid][2]=slots[d.uid][2]+6
        end
      end
    end
  end
  local session={sizes={},labels={}}
  -- WA 2.16.3 uses the third grow coordinate for control-point visibility.
  -- Suppress duplicate bars here as well as masking late-created regions.
  local hidden={}
  for _,d in ipairs(defs.trackers) do
    if hud and hud.ResourceMatch and hud:ResourceMatch(d,power,stripPower,casting) then hidden[d.uid]=true end
  end
  local strip={}
  local fixed=false
  -- Store offsets from the screen centre. WA anchors the bottom of each
  -- child to the group's BOTTOM at 280. Never alter imported data.
  if moved then
    for _,d in ipairs(children) do
      local c=moved[d.uid]
      local h=d==shardData and 10 or d.height
      local w=d.width
      if c and c.size and d.regionType=='icon' then
        w=math.max(18,math.min(48,c.size));h=w
        resizeIcon(session,wa.GetRegion(d.id),d,w)
        if c.inline then
          strip[#strip+1]=d.uid
          if c.locked then fixed=true end
        end
      end
      local x,y=self:WatchPosition(c,w,h)
      if x then slots[d.uid]={x,y+height/2-280-h/2} end
    end
    for alt,primary in pairs(shared) do
      if moved[alt] or moved[primary] then shared[alt]=nil end
    end
  end
  table.sort(strip,function(a,b)return slots[a][1]<slots[b][1] end)
  local original=region.growFunc
  local function grow(positions,active)
    local occupied={}
    for _,r in ipairs(active) do
      local id=r.data.uid
      if not slots[id] then return original(positions,active) end
      occupied[id]=true
      local cfg=moved and moved[id]
      if cfg and cfg.size then resizeIcon(session,r.region,r.data,cfg.size) end
    end
    local compact={}
    if #strip>0 and not fixed then
      local first,last=strip[1],strip[#strip]
      local step=moved[first].size+(moved[first].gap or 4)
      local centre=(slots[first][1]+slots[last][1])/2
      local n=0
      for _,id in ipairs(strip) do if occupied[id] then n=n+1 end end
      local x=centre-(n-1)*step/2
      for _,id in ipairs(strip) do
        if occupied[id] then compact[id]=x;x=x+step end
      end
    end
    for i,r in ipairs(active) do
      local id=r.data.uid
      local alt=shared[id]
      if alt and not occupied[alt] then id=alt;occupied[id]=true end
      local pos=slots[id]
      positions[i]={compact[id] or pos[1],pos[2],not hidden[id]}
    end
  end
  live={sizes=session.sizes,labels=session.labels,region=region,original=original,grow=grow,top=top,line=line,shard=shard,data=shardData,
    preview=preview,moved=moved,height=height,width=width,power=power,stripPower=stripPower,casting=casting}
  region.growFunc=grow
  region:PositionChildren()
end
