-- Native ElvUI action bars. No independent spell display or cooldown renderer.
BINDING_HEADER_REBOUND='Rebound'
BINDING_NAME_REBOUND_TOGGLE_GUIDE='Show / hide Rebound action bars'
ReboundGuide={}
local api=ReboundGuide
local order={2,3,4,5,1} -- Bar 6 is reserved for manually placed utility actions.
local pages={1,5,6,4,3,2}
local commands={'ACTIONBUTTON','MULTIACTIONBAR2BUTTON','MULTIACTIONBAR1BUTTON','MULTIACTIONBAR4BUTTON','MULTIACTIONBAR3BUTTON','ELVUIBAR6BUTTON'}
local bases={'1','2','3','4','5','Q','E','R','T','F','G','S','Z','X','C','V','B','W','A','D','UP','DOWN','LEFT','RIGHT','BUTTON4','BUTTON5'}
local primary={'1','2','3','4','5','Q','E','R','T','F','G','S'}
local fixedBars={['']=2,['SHIFT-']=3,['ALT-']=4,['CTRL-']=5}
local prefixes={'','SHIFT-','ALT-','CTRL-','ALT-SHIFT-','CTRL-SHIFT-','CTRL-ALT-','CTRL-ALT-SHIFT-'}
local function state()
  ReboundGuideState=ReboundGuideState or {}
  return ReboundGuideState
end
local function engine()
  local E=ElvUI and ElvUI[1]
  if not E or not E.initialized or not E.data then error('ElvUI must be enabled and initialized.') end
  return E
end
local function norm(body) return ReboundCustomMacros:Normalize(body) end
-- Explicit targeting rules: no role-name inference (Drain Life is not a friendly heal,
-- ground AoE must keep its targeting reticle, and self buffs need no mouseover).
local targeting={}
local function targetRule(mode,ids) for _,id in ipairs(ids) do targeting[id]=mode end end
-- Friendly heals, absorbs, dispels and targeted support.
targetRule('help',{17,527,139,596,2060,2061,32546,33076,47788,33206,73325,1706,186263,194509,2050,34861,213634,
  635,19750,20473,633,53563,156910,1022,6940,1044,4987,213644,
  774,8936,5185,18562,33763,48438,102342,88423,2782,29166,
  8004,77472,61295,1064,73685,77130,51886,
  116670,124682,115175,115151,115450,116849,116694,
  475,1459,546,5697,34477,57934})
-- DoTs and hostile targeted control/utility.
targetRule('harm',{589,34914,204197,348,172,980,30108,27243,603,80240,
  8921,93402,164812,164815,1822,1079,155722,703,1943,
  5782,710,1098,605,9484,528,15487,118,51514,339,2637,115078,20066,2812,2094,6770,45524,111673,56222,62124,6795,355,115546,183752})
-- Targeted attacks, including channels and attacks that cleave from a unit.
-- Ground reticles, cones and player-centered AoE are deliberately not included.
targetRule('harm',{585,14914,8092,15407,32379,129250,214621,205351,205448,205065,
  29722,17962,116858,196586,17877,196447,234153,686,105174,104316,193440,157695,198590,48181,
  49143,49020,49184,49998,47541,55090,85948,77575,49576,195182,206930,194311,
  5176,194153,78674,5221,22568,33917,6807,
  133,116,30451,44425,44614,30455,11366,108853,157980,5143,
  403,51505,188196,8042,117014,421,17364,60103,193786,
  35395,20271,85256,184575,53600,31935,
  100,1464,12294,23881,85288,163201,23922,20243,772,5308,
  1752,2098,53,1329,8676,32645,193315,193455,185763,
  75,3044,19434,53209,34026,193455,186270,190928,185358,
  100780,100784,107428,113656,115098,121253,
  162243,162794,201427,203782,228477})
-- Penance and Holy Shock may heal or damage; hostile target remains a fallback.
targetRule('hybrid',{47540,20473,115098})
targetRule('rez',{61999,20484,2006,7328,2008,50769,115178})
targetRule('soulstone',{20707})
function api:SpellMacroBody(id)
  local name=GetSpellInfo(id)
  if not name then return end
  local mode=targeting[id]
  local condition=mode=='help' and '[@mouseover,help,nodead][help,nodead][@player] '
    or mode=='harm' and '[@mouseover,harm,nodead][harm,nodead] '
    or mode=='hybrid' and '[@mouseover,help,nodead][@mouseover,harm,nodead][help,nodead][harm,nodead][@player] '
    or mode=='rez' and '[@mouseover,help,dead][help,dead] '
    or mode=='soulstone' and '[@mouseover,help][help][@player] ' or ''
  return '#showtooltip '..name..'\n/cast '..condition..name
end
local function generatedSpell(row)
  if row.kind~='macro' or not row.name then return end
  local id=tonumber(row.name:match('^RB_[SM](%d+)$'))
  local name=id and GetSpellInfo(id)
  if name and (norm(row.body)=='#showtooltip '..name..'\n/cast '..name or norm(row.body)==api:SpellMacroBody(id)) then return id end
end
local function findSpell(name)
  local _,_,_,_,_,_,id=GetSpellInfo(name)
  if tonumber(id) and tonumber(id)>0 then return tonumber(id) end
  for _,ids in pairs(ReboundSpecSpells or {}) do
    for _,candidate in ipairs(ids) do if GetSpellInfo(candidate)==name then return candidate end end
  end
end
local function action(slot)
  local kind,id,subtype=GetActionInfo(slot)
  local row={kind=kind,id=id,subtype=subtype}
  if kind=='macro' then row.name,_,row.body=GetMacroInfo(id) end
  return row
end
local function resolve(command)
  local kind,value=command:match('^(%u+) (.+)$')
  if kind=='SPELL' then return {kind='spell',id=findSpell(value),name=value}
  elseif kind=='ITEM' then
    local _,link=GetItemInfo(value)
    return {kind='item',id=tonumber(value:match('item:(%d+)')) or (link and tonumber(link:match('item:(%d+)')))}
  elseif kind=='MACRO' then
    local id=tonumber(value) or GetMacroIndexByName(value)
    if not id or id<=0 then error('Missing macro: '..value) end
    local name,_,body=GetMacroInfo(id)
    return {kind='macro',id=id,name=name,body=body}
  end
  for bar,prefix in ipairs(commands) do
    local number=command:match('^'..prefix..'(%d+)$')
    if number then return action((pages[bar]-1)*12+tonumber(number)) end
  end
end
function api:Collect()
  local rows={}
  for _,prefix in ipairs(prefixes) do
    for _,base in ipairs(bases) do
      local key=prefix..base
      local command=GetBindingAction(key) or ''
      local row
      if not (state().utilityBar and command:match('^ELVUIBAR6BUTTON')) then row=resolve(command) end
      if row and row.kind then row.key=key; row.prefix=prefix; rows[#rows+1]=row end
    end
  end
  return rows
end
local function pickup(row)
  ClearCursor()
  if row.kind=='spell' then PickupSpell(row.id)
  elseif row.kind=='item' then PickupItem(row.id)
  elseif row.kind=='macro' then
    local id=row.id
    if row.name then
      id=GetMacroIndexByName(row.name)
      if not id or id<=0 then error('Missing macro: '..row.name) end
      local _,_,body=GetMacroInfo(id)
      if norm(body)~=norm(row.body) then error('Macro changed: '..row.name) end
    end
    PickupMacro(id)
  elseif row.kind=='flyout' then PickupSpellBookItem(row.id,'flyout')
  elseif row.kind=='equipmentset' then PickupEquipmentSet(row.id)
  elseif row.kind=='companion' then PickupCompanion(row.subtype,row.id)
  elseif row.kind then error('Unsupported action type: '..tostring(row.kind)) end
  return GetCursorInfo()~=nil
end
local function put(slot,row)
  if row.kind then
    if not pickup(row) then error('Could not pick up '..tostring(row.name or row.id)) end
    PlaceAction(slot); ClearCursor()
    local kind,id=GetActionInfo(slot)
    local expected=row.kind=='macro' and GetMacroIndexByName(row.name) or row.id
    if kind~=row.kind or id~=expected then error('Action slot verification failed: '..slot) end
  elseif GetActionInfo(slot) then PickupAction(slot); ClearCursor() end
end
local function validBackup(row)
  return not row.kind or row.kind=='spell' or row.kind=='item' or row.kind=='macro'
end
local function restoreBackup(backup)
  for slot,row in pairs(backup.slots) do put(slot,row) end
  for key,command in pairs(backup.keys) do
    if not SetBinding(key,command~='' and command or nil) then error('Could not restore key '..key) end
  end
  SaveBindings(backup.set)
end
function api:Plan(rows)
  if InCombatLockdown() then error('Leave combat first.') end
  if GetCursorInfo() then error('Finish dragging the current item/spell first.') end
  rows=rows or self:Collect()
  if #rows==0 then error('No spell/item/macro bindings found. Apply the desktop import first.') end
  local plan={rows=rows,macros={},bars={},backup={slots={},keys={},set=GetCurrentBindingSet(),spec=GetSpecialization(),owner=UnitName('player')..'-'..GetRealmName()}}
  plan.extraKeys={}
  for key,index in pairs(ReboundSettings and ReboundSettings.nativeExtraKeys or {}) do plan.extraKeys[key]=index end
  local function destination(key)
    for prefix,bar in pairs(fixedBars) do
      for index,base in ipairs(primary) do if key==prefix..base then return bar,index end end
    end
    local index=plan.extraKeys[key]
    if not index then
      local used={}; for _,value in pairs(plan.extraKeys) do used[value]=true end
      for candidate=1,12 do if not used[candidate] then index=candidate; break end end
      if not index then error('The 12 fixed extra-key positions are full. No bars changed; use the 48 primary key positions or remove an extra assignment.') end
      plan.extraKeys[key]=index
    end
    return 1,index
  end
  -- All four primary rows stay present, including empty positions.
  for _,bar in ipairs({2,3,4}) do plan.bars[bar]=12 end
  local byBody={}
  local accountUsed,charUsed=GetNumMacros()
  for _,row in ipairs(rows) do
    -- Keep the exact action collected from this key before converting spell -> macro.
    -- Saved ownership can describe the previous spec's action slots.
    row.sourceAction={kind=row.kind,id=row.id,name=row.name,body=row.body}
    local generated=generatedSpell(row)
    if generated and targeting[generated] and row.name:match('^RB_S') then
      row.kind,row.id,row.name,row.body='spell',generated,GetSpellInfo(generated),nil
    end
    local bar,button=destination(row.key)
    row.bar=bar; row.slot=(pages[bar]-1)*12+button; row.command=commands[bar]..button
    plan.bars[bar]=12
    plan.backup.keys[row.key]=GetBindingAction(row.key) or ''
    if not row.id or row.id<=0 then error('Cannot resolve action: '..tostring(row.name or row.key)) end
    if row.kind=='macro' then
      if not row.name or not row.body then error('Missing macro at '..row.key) end
    elseif row.kind=='spell' or row.kind=='item' then
      local useMouseover=row.kind=='spell' and targeting[row.id]
      local canPlace=not useMouseover and (row.kind~='spell' or IsPlayerSpell(row.id)) and pickup(row)
      ClearCursor()
      if not canPlace then
        local name=row.kind=='spell' and GetSpellInfo(row.id) or ('item:'..row.id)
        if not name then error('Missing spell name: '..row.id) end
        local body=row.kind=='spell' and self:SpellMacroBody(row.id) or ('#showtooltip '..name..'\n/use '..name)
        local macroName='RB_'..(row.kind=='item' and 'I' or (useMouseover and 'M' or 'S'))..row.id
        local id,err,reason=ReboundCustomMacros:Check(macroName,body)
        if not id and reason~='missing' then error(err) end
        if #body>255 or #macroName>16 then error('Generated macro exceeds client limits: '..macroName) end
        if not id and not byBody[macroName] then
          local perCharacter=charUsed<(MAX_CHARACTER_MACROS or 18)
          if perCharacter then charUsed=charUsed+1 else accountUsed=accountUsed+1 end
          if accountUsed>(MAX_ACCOUNT_MACROS or 120) then error('Not enough free macro slots for unlearned spells.') end
          byBody[macroName]=true
          local _,_,icon=GetSpellInfo(row.id)
          plan.macros[#plan.macros+1]={name=macroName,body=body,perCharacter=perCharacter,icon=row.kind=='spell' and icon or nil}
        end
        row.kind,row.id,row.name,row.body='macro',id,macroName,body
      end
    else error('Unsupported assignment: '..tostring(row.kind)) end
  end
  local function same(a,b)
    return a and b and a.kind==b.kind and (a.kind=='macro' and a.name==b.name and norm(a.body)==norm(b.body) or a.kind~='macro' and a.id==b.id)
  end
  local owned=state().managedSlots or {}
  -- Migration from versions that did not record ownership: actual native bindings.
  if state().native and not state().managedSlots then
    for _,row in ipairs(rows) do
      local command=GetBindingAction(row.key) or ''
      for bar,prefix in ipairs(commands) do
        local index=tonumber(command:match('^'..prefix..'(%d+)$'))
        if index and bar~=6 then local slot=(pages[bar]-1)*12+index; owned[slot]=action(slot) end
      end
    end
  end
  plan.clear={}
  for slot,previous in pairs(owned) do
    local old=action(slot)
    if same(old,previous) then plan.clear[slot]=true; plan.backup.slots[slot]=old end
  end
  for _,row in ipairs(rows) do
    local old=action(row.slot)
    if not validBackup(old) then error('Move the unsupported action from slot '..row.slot..' first.') end
    local currentBoundSource=GetBindingAction(row.key)==row.command and same(old,row.sourceAction)
    if state().native and old.kind and not plan.clear[row.slot] and not same(old,row) and not currentBoundSource then
      error('Slot '..row.slot..' contains a manually placed action. Move it to another empty slot before assigning '..row.key..'. No bars changed.')
    end
    plan.backup.slots[row.slot]=old
  end
  -- Keep manually populated optional rows accessible, but do not show empty ones.
  for _,bar in ipairs({5,1}) do
    for index=1,12 do
      local slot=(pages[bar]-1)*12+index
      if GetActionInfo(slot) and not plan.clear[slot] then plan.bars[bar]=12 end
    end
  end
  return plan
end
local function profile(plan)
  local E=engine()
  local previous=E.data:GetCurrentProfile()
  local exists=false
  for _,name in ipairs(E.data:GetProfiles()) do if name=='Rebound' then exists=true end end
  if previous~='Rebound' then state().previousProfile=previous end
  E.data:SetProfile('Rebound')
  if not exists then E.data:CopyProfile(previous) end
  local db=E.data.profile
  db.actionbar.hotkeytext=true; db.actionbar.macrotext=false
  db.actionbar.cooldown=db.actionbar.cooldown or {}; db.actionbar.cooldown.enable=true
  db.movers=db.movers or {}
  local y=28
  for _,bar in ipairs(order) do
    local config=db.actionbar['bar'..bar]
    config.enabled=plan.bars[bar]~=nil
    if config.enabled then
      config.point='BOTTOMLEFT'; config.buttons=plan.bars[bar]; config.buttonsPerRow=12; config.buttonsize=30; config.buttonspacing=2
      config.mouseover=false; config.alpha=1; config.showGrid=true; config.backdrop=false; config.inheritGlobalFade=false
      config.visibility='[petbattle] hide; show'
      db.movers['ElvAB_'..bar]='BOTTOM,ElvUIParent,BOTTOM,0,'..y
      y=y+36
    end
  end
  local utility=db.actionbar.bar6
  utility.enabled=false; utility.showGrid=true
  for slot=13,24 do if GetActionInfo(slot) then utility.enabled=true; break end end
  if not db.reboundUtilityConfigured then
    utility.buttons=12; utility.buttonsPerRow=2; utility.buttonsize=30; utility.buttonspacing=2
    utility.mouseover=false; utility.alpha=1; utility.inheritGlobalFade=false
    utility.visibility='[petbattle] hide; show'
    db.movers.ElvAB_6='RIGHT,ElvUIParent,RIGHT,-8,-80'
    db.reboundUtilityConfigured=true
  end
  local stance=db.actionbar.stanceBar
  stance.enabled=true; stance.mouseover=false; stance.alpha=1; stance.inheritGlobalFade=false
  stance.visibility='[petbattle] hide; show'
  if not db.reboundStanceConfigured then
    stance.buttonsize=24; stance.buttonspacing=2; stance.buttonsPerRow=10
    db.movers.ShiftAB='BOTTOM,ElvUIParent,BOTTOM,-260,28'
    db.reboundStanceConfigured=true
  end
  E:UpdateAll(true)
end
function api:Setup()
  engine()
  local plan=self:Plan()
  -- Preflight completes before creating any macro or replacing any action.
  for _,macro in ipairs(plan.macros) do
    local id=CreateMacro(macro.name,macro.icon or 'INV_Misc_QuestionMark',macro.body,macro.perCharacter)
    if not id or not ReboundCustomMacros:Check(macro.name,macro.body) then error('Macro creation failed: '..macro.name..'. No bars changed; created macros retained.') end
  end
  -- Unlearned spells cannot resolve #showtooltip yet; retain their actual icon.
  for _,row in ipairs(plan.rows) do
    local spellID=generatedSpell(row)
    if spellID then
      local name,_,icon=GetSpellInfo(spellID)
      if name and icon then
        local id=ReboundCustomMacros:Check(row.name,row.body)
        if id then EditMacro(id,nil,icon,nil) end
      end
    end
  end
  local saved=state()
  local ok,err=pcall(function()
    for slot in pairs(plan.clear) do put(slot,{}) end
    for _,row in ipairs(plan.rows) do
      put(row.slot,row)
      if not SetBinding(row.key,row.command) then error('Cannot assign '..row.key) end
    end
    profile(plan)
    SaveBindings(plan.backup.set)
  end)
  if not ok then
    local restored,restoreError=pcall(restoreBackup,plan.backup)
    error(tostring(err)..(restored and ' Previous slots and keys restored.' or ' Restore failed: '..tostring(restoreError)))
  end
  -- Preserve the first snapshot, extending it when a later import uses more slots/keys.
  local original=saved.nativeBackup
  if original and original.owner==plan.backup.owner and original.spec==plan.backup.spec and original.set==plan.backup.set then
    for slot,row in pairs(plan.backup.slots) do if original.slots[slot]==nil then original.slots[slot]=row end end
    for key,command in pairs(plan.backup.keys) do if original.keys[key]==nil then original.keys[key]=command end end
  else saved.nativeBackup=plan.backup end
  ReboundSettings=ReboundSettings or {}; ReboundSettings.nativeExtraKeys=plan.extraKeys
  saved.managedSlots={}
  for _,row in ipairs(plan.rows) do saved.managedSlots[row.slot]=action(row.slot) end
  saved.utilityBar=true; saved.nativeBars=plan.bars; saved.visible=true; saved.native=true
  if GetBindingAction('F8')~='REBOUND_TOGGLE_GUIDE' then saved.previousF8=GetBindingAction('F8') or ''; SetBinding('F8','REBOUND_TOGGLE_GUIDE'); SaveBindings(GetCurrentBindingSet()) end
  if ReboundSettings then ReboundSettings.showBindingLabels=false end
  if ReboundBindingLabels then ReboundBindingLabels:SetEnabled(false) end
  self:Refresh()
  print('Rebound: native ElvUI bars ready. GCD, cooldowns, charges and clicks are handled by ElvUI. Toggle: '..(GetBindingKey('REBOUND_TOGGLE_GUIDE') or '/rbguide'))
end
-- Only classify exact generated spell macros; arbitrary burst/pet macros may
-- still do useful work when their displayed spell is unavailable.
function api:IsUnlearned(slot)
  local kind,id=GetActionInfo(slot)
  if kind=='macro' then
    local name,_,body=GetMacroInfo(id)
    id=generatedSpell({kind='macro',name=name,body=body})
    if not id then return false end
    local spell=GetSpellInfo(id)
    if not spell then return false end
  elseif kind~='spell' then return false end
  return id and not IsPlayerSpell(id) and not (IsSpellKnown and IsSpellKnown(id)) or false
end
local markers={}
function api:RefreshAvailability()
  local active=state().native and ElvUI and ElvUI[1].data:GetCurrentProfile()=='Rebound'
  for bar=1,6 do
    for index=1,12 do
      local button=_G['ElvUI_Bar'..bar..'Button'..index]
      if button then
        local marker=markers[button]
        if not marker and active and not InCombatLockdown() then
          marker={}
          marker.shade=button:CreateTexture(nil,'OVERLAY',nil,1)
          marker.shade:SetAllPoints(button); marker.shade:SetColorTexture(0,0,0,0.6)
          marker.label=button:CreateFontString(nil,'OVERLAY','GameFontNormalSmall')
          marker.label:SetPoint('BOTTOMLEFT',button,'BOTTOMLEFT',2,2)
          marker.label:SetText('!'); marker.label:SetTextColor(1,0.7,0.15)
          markers[button]=marker
        end
        if marker then
          local kind,slot
          if button.GetAction then kind,slot=button:GetAction() end
          local unavailable=active and kind=='action' and slot and self:IsUnlearned(slot)
          marker.shade:SetShown(not not unavailable); marker.label:SetShown(not not unavailable)
        end
      end
    end
  end
end
function api:Refresh()
  local saved=state()
  self:RefreshAvailability()
  if not saved.native then return end
  for bar in pairs(saved.nativeBars or {}) do
    local frame=_G['ElvUI_Bar'..bar]
    if frame then frame:SetAlpha(saved.visible==false and 0 or 1) end
  end
end
function api:Toggle()
  if not state().native then print('Rebound: run /reboundui to place actions on native ElvUI bars.'); return end
  state().visible=not state().visible
  self:Refresh()
end
function api:Restore()
  if InCombatLockdown() or GetCursorInfo() then error('Leave combat and clear the cursor first.') end
  local saved=state(); local backup=saved.nativeBackup
  if not backup then error('No native-bar backup.') end
  if backup.set~=GetCurrentBindingSet() or backup.spec~=GetSpecialization() or backup.owner~=UnitName('player')..'-'..GetRealmName() then error('Return to the original character, spec and binding set first.') end
  restoreBackup(backup)
  saved.native=false; saved.nativeBackup=nil; saved.managedSlots=nil
  self:RefreshAvailability()
  local E=engine()
  if saved.previousProfile then E.data:SetProfile(saved.previousProfile) end
  if saved.previousF8 and GetBindingAction('F8')=='REBOUND_TOGGLE_GUIDE' then SetBinding('F8',saved.previousF8); SaveBindings(GetCurrentBindingSet()); saved.previousF8=nil end
  print('Rebound: previous slots, bindings and ElvUI profile restored. Generated macros retained.')
end
local function run(fn) local ok,err=pcall(fn,api); if not ok then print('Rebound: '..tostring(err)) end end
SLASH_REBOUNDUI1='/reboundui'
SlashCmdList.REBOUNDUI=function(message) run(message and message:match('^%s*restore%s*$') and api.Restore or api.Setup) end
SLASH_REBOUNDGUIDE1='/rbguide'
SlashCmdList.REBOUNDGUIDE=function() api:Toggle() end
local events=CreateFrame('Frame')
events:RegisterEvent('PLAYER_ENTERING_WORLD'); events:RegisterEvent('PLAYER_REGEN_ENABLED')
for _,event in ipairs({'SPELLS_CHANGED','LEARNED_SPELL_IN_TAB','PLAYER_SPECIALIZATION_CHANGED','ACTIONBAR_SLOT_CHANGED','UPDATE_MACROS'}) do events:RegisterEvent(event) end
events:SetScript('OnEvent',function() api:Refresh() end)
