-- Native ElvUI action bars. No independent spell display or cooldown renderer.
BINDING_HEADER_REBOUND='Rebound'
-- Separate Plater profile; never edit the user's source profile or scripts.
ReboundPlater={}
local function plateStatus()
  local db=Plater and Plater.db
  local profile=db and db.GetCurrentProfile and db:GetCurrentProfile() or 'unavailable'
  local target='select an enemy'
  if UnitExists and UnitExists('target') and UnitCanAttack('player','target') then
    target='API unavailable'
    if C_NamePlate and C_NamePlate.GetNamePlateForUnit then
      local plate=C_NamePlate.GetNamePlateForUnit('target')
      target='absent'
      if plate then
        local frame=plate.UnitFrame or plate
        target=frame:IsVisible() and 'visible' or 'hidden'
        if frame.GetEffectiveAlpha then target=target..(' (%.0f%%)'):format(frame:GetEffectiveAlpha()*100) end
      end
    end
  end
  return ('Plater %s | enemies=%s all=%s distance=%s target=%s. /rb plater apply or /rb plater restore'):format(
    profile,GetCVar('nameplateShowEnemies') or '?',GetCVar('nameplateShowAll') or '?',GetCVar('nameplateMaxDistance') or '?',target)
end
local function plateCVars()
  return {nameplateMotion=GetCVar('nameplateMotion'),nameplateOverlapV=GetCVar('nameplateOverlapV'),
    nameplateShowEnemies=GetCVar('nameplateShowEnemies'),nameplateShowAll=GetCVar('nameplateShowAll')}
end
local function enableEnemyPlates(p,backup,cvars)
  local range,idle=p.range_check_alpha,p.not_affecting_combat_alpha
  local ok,err=pcall(function()
    for _,name in ipairs({'nameplateShowEnemies','nameplateShowAll'}) do
      if cvars[name] then
        if backup and backup.cvars[name]==nil then backup.cvars[name]=cvars[name] end
        if cvars[name]~='1' then SetCVar(name,'1') end
        if GetCVar(name)~='1' then error(name..' is disabled') end
      end
    end
    p.range_check_alpha=math.max(range or 0,.85)
    p.not_affecting_combat_alpha=math.max(idle or 0,.8)
    Plater:RefreshConfig()
  end)
  if not ok then
    p.range_check_alpha,p.not_affecting_combat_alpha=range,idle
    for name,value in pairs(cvars) do
      if GetCVar(name)~=value then pcall(SetCVar,name,value) end
    end
    error(err)
  end
  p.reboundProfileVersion=3
  if backup then backup.visibilityVersion=3 end
end
-- Plater profiles are shared, but the V toggle and its backup belong to each character.
function ReboundPlater:UpgradeVisibility()
  local db=Plater and Plater.db
  local backups=ReboundSettings and ReboundSettings.platerBackups
  if not backups or not db or not db.GetCurrentProfile or not Plater.RefreshConfig or InCombatLockdown() then return end
  if db:GetCurrentProfile()~='Rebound' or not db.profile or not db.profile.reboundProfileVersion then return end
  local backup=backups[(UnitName('player') or '')..' - '..(GetRealmName() or '')]
  if not backup or not backup.cvars or backup.visibilityVersion then return end
  local ok,err=pcall(enableEnemyPlates,db.profile,backup,plateCVars())
  if not ok then print('Rebound Plater: '..tostring(err)) end
end
function ReboundPlater:Run(command)
  if command~='apply' and command~='restore' then
    return true,plateStatus()
  end
  if InCombatLockdown() then return false,'Leave combat before changing Plater profiles.' end
  local db=Plater and Plater.db
  if not db or not db.GetCurrentProfile or not db.SetProfile or not db.CopyProfile or not db.GetProfiles or not Plater.RefreshConfig then
    return false,'Compatible Plater profile API is unavailable.'
  end
  local current=db:GetCurrentProfile()
  local key=(UnitName('player') or '')..' - '..(GetRealmName() or '')
  ReboundSettings=ReboundSettings or {}
  ReboundSettings.platerBackups=ReboundSettings.platerBackups or {}
  local backups=ReboundSettings.platerBackups
  local backup=backups[key]
  local exists=false
  for _,name in ipairs(db:GetProfiles()) do if name=='Rebound' then exists=true end end
  if command=='restore' then
    if not backup then return false,'No previous Plater profile saved for this character.' end
    local found=false
    for _,name in ipairs(db:GetProfiles()) do if name==backup.profile then found=true end end
    if not found then return false,'Previous Plater profile is missing; backup retained.' end
    local ok,err=pcall(function()
      db:SetProfile(backup.profile)
      for name,value in pairs(backup.cvars) do SetCVar(name,value) end
      Plater:RefreshConfig()
    end)
    if not ok then return false,'Plater restore failed; backup retained: '..tostring(err) end
    backups[key]=nil
    return true,'Previous Plater profile and nameplate spacing restored.'
  end
  if exists and not (db.profiles and db.profiles.Rebound and db.profiles.Rebound.reboundProfileVersion) then
    return false,'An unowned Rebound Plater profile already exists. Rename it in Plater first.'
  end
  if not db.profile.plate_config or not db.profile.plate_config.enemynpc or not db.profile.plate_config.enemyplayer then
    return false,'Unsupported Plater plate configuration; nothing changed.'
  end
  local cvars=plateCVars()
  if current~='Rebound' and not backup then
    backup={profile=current,cvars=cvars}; backups[key]=backup
  end
  local ok,err=pcall(function()
    db:SetProfile('Rebound')
    if not exists then db:CopyProfile(current) end
    local p=db.profile
    p.reboundProfileVersion=p.reboundProfileVersion or 2; p.hide_enemy_castbars=false
    for _,kind in ipairs({'enemynpc','enemyplayer'}) do
      local plate=p.plate_config[kind]
      plate.health={120,12}; plate.health_incombat={120,12}
      plate.cast={120,14}; plate.cast_incombat={120,14}
      -- Installed Legion Plater: order3 puts cast below health; side8 is
      -- above the parent, side10/11 are inside left/right of the cast bar.
      plate.plate_order=3
      plate.actorname_text_anchor={side=8,x=0,y=3}
      plate.spellname_text_anchor={side=10,x=2,y=0}
      plate.spellpercent_text_anchor={side=11,x=-2,y=0}
      plate.actorname_text_size=12; plate.actorname_text_font='Expressway'; plate.actorname_text_shadow=true
      plate.spellname_text_size=11; plate.spellname_text_font='Expressway'; plate.spellname_text_shadow=true
      plate.spellpercent_text_enabled=true; plate.spellpercent_text_size=10
      plate.percent_text_enabled=true; plate.percent_text_size=10
      plate.level_text_enabled=false; plate.buff_frame_y_offset=20
    end
    SetCVar('nameplateMotion','1'); SetCVar('nameplateOverlapV','1.1')
    enableEnemyPlates(p,backup,cvars)
  end)
  if not ok then
    pcall(function() db:SetProfile(current); for name,value in pairs(cvars) do SetCVar(name,value) end end)
    return false,'Plater apply failed; original profile retained: '..tostring(err)
  end
  return true,'Rebound Plater applied. Original profile preserved. Undo: /rb plater restore'
end
BINDING_NAME_REBOUND_TOGGLE_GUIDE='Show / hide Rebound action bars'
ReboundGuide={}
local api=ReboundGuide
local order={2,3,4,5,1} -- Bar 6 is reserved for manually placed utility actions.
local pages={1,5,6,4,3,2}
local commands={'ACTIONBUTTON','MULTIACTIONBAR2BUTTON','MULTIACTIONBAR1BUTTON','MULTIACTIONBAR4BUTTON','MULTIACTIONBAR3BUTTON','ELVUIBAR6BUTTON'}
-- Resolve the active bar page, including the displayed spell of a talent macro.
local function activeKey(command)
 for _,key in ipairs({GetBindingKey(command)}) do
  if GetBindingAction(key,true)==command then
   return (key:gsub('CTRL%-','C-'):gsub('SHIFT%-','S-'):gsub('ALT%-','A-'):gsub('BUTTON','M'):gsub('NUMPAD','N'))
  end
 end
end
function api:AdviceKey(spell)
 local name=GetSpellInfo(spell)
 local direct=name and activeKey('SPELL '..name)
 if direct then return direct end
 for bar=1,6 do
  for i=1,12 do
   local buttonName=ReboundBars and ReboundBars:Button(bar,i) and ReboundBars:Button(bar,i):GetName() or 'ElvUI_Bar'..bar..'Button'..i
   local button=_G[buttonName]
   local kind,id
   if ReboundBars then kind,id='action',ReboundBars:Slot(bar,i)
   elseif button and button.GetAction then kind,id=button:GetAction()
   else
    local page=bar==1 and GetActionBarPage and GetActionBarPage() or pages[bar]
    kind,id='action',(page-1)*12+i
   end
   if kind=='action' and id then kind,id=GetActionInfo(id) end
   local macro
   if kind=='macro' and id and GetMacroSpell then
    macro=GetMacroInfo(id)
    local first,_,displayed=GetMacroSpell(id)
    id=displayed or tonumber(first)
   end
   if (kind=='spell' or macro) and id==spell then
    local key=activeKey(commands[bar]..i) or activeKey('CLICK '..buttonName..':LeftButton')
     or (macro and activeKey('MACRO '..macro))
    if key then return key end
   end
  end
 end
end
local bases={'1','2','3','4','5','Q','E','R','T','F','G','S','Z','X','C','V','B','W','A','D','UP','DOWN','LEFT','RIGHT','BUTTON4','BUTTON5'}
local primary={'1','2','3','4','5','Q','E','R','T','F','G','S'}
local fixedBars={['']=2,['SHIFT-']=3,['ALT-']=4,['CTRL-']=5}
local prefixes={'','SHIFT-','ALT-','CTRL-','ALT-SHIFT-','CTRL-SHIFT-','CTRL-ALT-','CTRL-ALT-SHIFT-'}
local function copy(value)
  if type(value)~='table' then return value end
  local result={}; for k,v in pairs(value) do result[k]=copy(v) end; return result
end
local function contextKey(spec,set) return tostring(spec or 0)..':'..tostring(set) end
local function state()
  ReboundGuideState=ReboundGuideState or {}
  local root=ReboundGuideState
  if not root.contexts then
    local legacy=copy(root)
    root.contexts={}
    local b=legacy.nativeBackup
    local key=contextKey(b and b.spec or GetSpecialization(),b and b.set or GetCurrentBindingSet())
    root.contexts[key]=legacy
    for k in pairs(legacy) do root[k]=nil end
  end
  local key=contextKey(GetSpecialization(),GetCurrentBindingSet())
  root.contexts[key]=root.contexts[key] or {}
  return root.contexts[key]
end
function api:GetState() return state() end
function api:IsActive() return state().native==true end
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
local function learned(id)
  return IsPlayerSpell(id) or (IsSpellKnown and IsSpellKnown(id))
end
function api:EffectiveSpell(id)
  local spec=GetSpecialization and GetSpecialization()
  local specID=spec and GetSpecializationInfo and GetSpecializationInfo(spec)
  if id==186263 and specID==256 and not learned(id) and learned(2061) then return 2061 end
  return id
end
function api:SpellMacroBody(id,forceMouseover,displayID)
  local name=GetSpellInfo(displayID or self:EffectiveSpell(id))
  if not name then return end
  local mode=(forceMouseover or not ReboundSettings or ReboundSettings.nativeMouseover~=false) and targeting[id]
  local condition=mode=='help' and '[@mouseover,help,nodead][help,nodead][@player] '
    or mode=='harm' and '[@mouseover,harm,nodead][harm,nodead] '
    or mode=='hybrid' and '[@mouseover,help,nodead][@mouseover,harm,nodead][help,nodead][harm,nodead][@player] '
    or mode=='rez' and '[@mouseover,help,dead][help,dead] '
    or mode=='soulstone' and '[@mouseover,help][help][@player] ' or ''
  return '#showtooltip '..name..'\n/cast '..condition..name
end
local function healingBody(name,body)
  if name~='RB_M186263' and name~='RB_S186263' then return false end
  for _,id in ipairs({186263,2061}) do
    for _,mouseover in ipairs({true,false}) do
      local expected
      if mouseover then expected=api:SpellMacroBody(186263,true,id)
      else local spell=GetSpellInfo(id);expected=spell and '#showtooltip '..spell..'\n/cast '..spell end
      if expected and norm(body)==expected then return true,mouseover end
    end
  end
  return false
end
local function warlockTier(sid)
  if ReboundActionSlots and (sid==265 or sid==266 or sid==267) then
    return ReboundActionSlots:Macro(sid,108416,function(id)return api:SpellMacroBody(id)end)
  end
end
local function adaptiveBody(name,body)
  local sid=tonumber((name or ''):match('^RB_T(%d+)R5$'))
  if not sid then return healingBody(name,body) end
  local macro=warlockTier(sid)
  return macro and macro.previous and (norm(body)==macro.previous or norm(body)==macro.body)
end
local function generatedSpell(row)
  if row.kind~='macro' or not row.name then return end
  if healingBody(row.name,row.body) then return 186263 end
  if ReboundActionSlots then
    local id=ReboundActionSlots:Identify(row.name,row.body,function(id)return api:SpellMacroBody(id)end)
    if id then return id end
  end
  local id=tonumber(row.name:match('^RB_[SM](%d+)$'))
  local name=id and GetSpellInfo(id)
  if name and (norm(row.body)=='#showtooltip '..name..'\n/cast '..name or norm(row.body)==api:SpellMacroBody(id,true)) then return id end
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
  local i=ReboundBars and ReboundBars:Index(command)
  if i then return action(12+i) end
  local kind,value=command:match('^(%u+) (.+)$')
  if kind=='SPELL' then return {kind='spell',id=findSpell(value),name=value}
  elseif kind=='ITEM' then
    local _,link=GetItemInfo(value)
    local id=tonumber(value) or tonumber(value:match('item:(%d+)')) or (link and tonumber(link:match('item:(%d+)')))
    -- SetBindingItem may persist a name instead of an ID. Legion can return no
    -- item link for that name when the stone is absent or its cache is cold.
    -- Healthstone is the built-in item supported by our binding import.
    if not id and (value=='Healthstone' or value==GetItemInfo(5512)) then id=5512 end
    return {kind='item',id=id,name=value}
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
local function flyoutBookSlot(wanted)
  if not GetNumSpellTabs or not GetSpellTabInfo or not GetSpellBookItemInfo then return end
  for tab=1,GetNumSpellTabs() do
    local _,_,offset,count=GetSpellTabInfo(tab)
    if offset and count then for slot=offset+1,offset+count do
      local kind,id=GetSpellBookItemInfo(slot,'spell')
      if kind=='FLYOUT' and id==wanted then return slot end
    end end
  end
end
function api:ResolveTravelMenu(menu)
  if menu~='PORTAL' and menu~='TELEPORT' then error('Unsupported travel menu.') end
  if not GetFlyoutInfo or not GetFlyoutSlotInfo or not GetNumSpellTabs then error('Travel flyout API unavailable.') end
  for tab=1,GetNumSpellTabs() do
    local _,_,offset,count=GetSpellTabInfo(tab)
    if offset and count then for slot=offset+1,offset+count do
      local kind,id=GetSpellBookItemInfo(slot,'spell')
      if kind=='FLYOUT' then
        local name,_,size,known=GetFlyoutInfo(id)
        if known then for index=1,size do
          local spell,override,learned=GetFlyoutSlotInfo(id,index)
          if learned and ((ReboundTravelDestinations or {})[spell]==menu or (ReboundTravelDestinations or {})[override]==menu) then
            return {kind='flyout',id=id,name=name or menu}
          end
        end end
      end
    end end
  end
  error('No learned '..menu..' flyout found in your spellbook. Learn a destination first.')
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
      if norm(body)~=norm(row.body) and not (adaptiveBody(row.name,row.body) and adaptiveBody(row.name,body)) then error('Macro changed: '..row.name) end
    end
    PickupMacro(id)
  elseif row.kind=='flyout' then
    local slot=flyoutBookSlot(row.id)
    if not slot then error('Flyout is no longer in your spellbook: '..tostring(row.id)) end
    PickupSpellBookItem(slot,'spell')
  elseif row.kind=='summonmount' then
    -- Legion Pickup takes a filtered display index, not the action's mount ID.
    -- Match the cursor ID so journal sorting cannot restore the wrong mount.
    local journal=C_MountJournal
    if not journal or not journal.Pickup or not journal.GetNumDisplayedMounts then error('Mount journal API unavailable.') end
    for index=0,journal.GetNumDisplayedMounts() do
      journal.Pickup(index)
      local kind,id=GetCursorInfo()
      if kind=='mount' and id==row.id then return true end
      ClearCursor()
    end
    error('Cannot restore mount '..tostring(row.id)..'. Clear mount journal search/filters and retry.')
  elseif row.kind=='equipmentset' then PickupEquipmentSet(row.id)
  elseif row.kind=='companion' then PickupCompanion(row.subtype,row.id)
  elseif row.kind then error('Unsupported action type: '..tostring(row.kind)) end
  return GetCursorInfo()~=nil
end
-- Legion may store the base spell while the spellbook shows its replacement.
function api:ActiveActionSpell(id)
  local override=id and FindSpellOverrideByID and FindSpellOverrideByID(id)
  return type(override)=='number' and override>0 and override or id
end
local function matchesPlacement(row,kind,id,expected)
  if kind~=row.kind or not id then return false end
  if kind=='spell' then return id==expected or api:ActiveActionSpell(id)==api:ActiveActionSpell(expected) end
  if kind=='macro' and row.name then
    local name,_,body=GetMacroInfo(id)
    return name==row.name and (norm(body)==norm(row.body) or adaptiveBody(name,body) and adaptiveBody(name,row.body))
  end
  return id==expected
end
local function fallbackMacro(row)
  local item=row.kind=='item'
  local name=(item and 'RB_I' or 'RB_S')..row.id
  local spell=not item and GetSpellInfo(row.id)
  local body=item and ('#showtooltip item:'..row.id..'\n/use item:'..row.id) or spell and ('#showtooltip '..spell..'\n/cast '..spell)
  local id,err,reason=ReboundCustomMacros:Check(name,body)
  if not id and reason~='missing' then error(err) end
  if not id then
    local account,character=GetNumMacros()
    local personal=character<(MAX_CHARACTER_MACROS or 18)
    if not personal and account>=(MAX_ACCOUNT_MACROS or 120) then error('No free macro slot for '..name) end
    if #body>255 or #name>16 then error('Macro exceeds client limit: '..name) end
    id=CreateMacro(name,'INV_Misc_QuestionMark',body,personal)
    if not id or ReboundCustomMacros:Check(name,body)~=id then error('Cannot create '..name) end
  end
  return {kind='macro',id=id,name=name,body=body}
end
local function put(slot,row,allowFallback)
  if row.kind then
    local vacant=allowFallback and not GetActionInfo(slot)
    local picked=pickup(row)
    if not picked and row.kind=='spell' then
      -- Old talent spells can remain in action slots after becoming unlearned.
      -- Legion cannot pick those up by ID; preserve their cast via a macro.
      if GetSpellInfo(row.id) then
        row=fallbackMacro(row)
        picked=pickup(row)
      end
    end
    if not picked then error('Could not pick up '..tostring(row.name or row.id)) end
    PlaceAction(slot); ClearCursor()
    local kind,id=GetActionInfo(slot)
    if vacant and not kind and pickup(row) then
      PlaceAction(slot); ClearCursor()
      kind,id=GetActionInfo(slot)
    end
    local expected=row.kind=='macro' and GetMacroIndexByName(row.name) or row.id
    if not matchesPlacement(row,kind,id,expected) then
      local detail=('Slot %d: expected %s %s (%s), got %s %s'):format(slot,row.kind,tostring(expected),
        tostring(row.name or row.key or '-'),kind or 'empty',tostring(id or '-'))
      if vacant and (row.kind=='spell' or row.kind=='item') then
        -- Only undo our own failed write. Never replace a pre-existing button.
        if kind then PickupAction(slot); ClearCursor() end
        if GetActionInfo(slot) then error(detail..'. Failed to clear placement.') end
        local ok,why=pcall(function() put(slot,fallbackMacro(row)) end)
        if not ok then error(detail..'. Macro retry failed: '..tostring(why)) end
        return
      end
      error(detail)
    end
  elseif GetActionInfo(slot) then PickupAction(slot); ClearCursor() end
end
local function supportedAction(row)
  return not row.kind or row.kind=='spell' or row.kind=='item' or row.kind=='macro'
    or row.kind=='flyout' or row.kind=='summonmount'
end
local function validBackup(row)
  if row.kind=='summonmount' then
    local ok,result=pcall(pickup,row); ClearCursor()
    if not ok then error(result) end
    return result
  end
  return supportedAction(row)
end
-- A full workspace snapshot observes every button, including actions that
-- cannot be reconstructed by pickup(). Never clear or replay those buttons.
function api:CheckProtectedSlots(backup)
  local keep={}
  for slot,row in pairs(backup.slots) do
    local current=action(slot)
    if not supportedAction(row) or not supportedAction(current) then
      if current.kind~=row.kind or current.id~=row.id or current.subtype~=row.subtype then
        error('Protected action changed in slot '..slot..' ('..tostring(current.kind or row.kind)..'). Restore stopped before changing bars.')
      end
      keep[slot]=true
    elseif row.kind=='summonmount' and current.kind==row.kind and current.id==row.id then
      keep[slot]=true
    end
  end
  return keep
end
local function restoreBackup(backup)
  if InCombatLockdown() or GetCursorInfo() then error('Leave combat and clear the cursor first.') end
  if backup.set~=GetCurrentBindingSet() or backup.spec~=GetSpecialization() or backup.owner~=UnitName('player')..'-'..GetRealmName() then error('Return to the original character, spec and binding set first.') end
  local keep=api:CheckProtectedSlots(backup)
  api:ClearKeyColumns()
  api:ClearPreparationDrivers()
  for slot,row in pairs(backup.slots) do if not keep[slot] then put(slot,row) end end
  for key,command in pairs(backup.keys) do
    if not SetBinding(key,command~='' and command or nil) then error('Could not restore key '..key) end
  end
  if next(backup.keys) and SaveBindings(backup.set)==false then error('Could not save restored bindings.') end
end
local profileFields={'actionbar','movers','reboundUtilityConfigured','reboundStanceConfigured','reboundResourceOriginal',
  'reboundGridVersion','reboundSpareBar','reboundShowSpare'}
local stateFields={'native','nativeBars','managedSlots','visible','utilityBar','previousProfile','previousF8','extraKeys','utilitySpells','fixedPositions','roleLayout','roleSlots','preparationButtons','emptyKeys','workspace','workspaceUtilityOverflow','workspaceSideChoices'}
local compactName='Rebound Compact'
-- Legion ElvUI builds secure aura buttons from even-sized XML templates.
-- Repair only our former preset before ElvUI creates its headers on login.
local compactAuraSize=24
function api:RepairCompactAuras(db)
  if not db or db.reboundCompact~=1 or not db.auras then return false end
  local changed=false
  for _,kind in ipairs({'buffs','debuffs'}) do
    local icons=db.auras[kind]
    if icons and icons.size==25 then icons.size=compactAuraSize;changed=true end
  end
  return changed
end
local function repairStoredCompact()
  if ReboundBars then return end
  api:RepairCompactAuras(ElvDB and ElvDB.profiles and ElvDB.profiles[compactName])
end
repairStoredCompact()
local auraLoad=CreateFrame('Frame')
auraLoad:RegisterEvent('ADDON_LOADED')
auraLoad:SetScript('OnEvent',function(_,_,name)
  if name=='ElvUI' then repairStoredCompact() end
end)
local function isCompact(E)
  return E.data:GetCurrentProfile()==compactName and E.data.profile.reboundCompact==1
end
local function hasLayout(E)
  return E.data:GetCurrentProfile()=='Rebound' or isCompact(E)
end
local function captureProfile()
  if ReboundBars then return ReboundBars:Capture() end
  local E=engine()
  local current=E.data:GetCurrentProfile()
  local source=E.data.profiles and E.data.profiles.Rebound
  if hasLayout(E) or not source then source=E.data.profile end
  local snapshot={current=current,fields={},classbarCaptured=true,classbar=copy(source.unitframe and source.unitframe.units and source.unitframe.units.player and source.unitframe.units.player.classbar)}
  for _,key in ipairs(profileFields) do snapshot.fields[key]=copy(source[key]) end
  return snapshot
end
-- Restore tables in place so AceDB defaults/metatables and ElvUI references survive.
local function replace(target,source)
  for key in pairs(target) do if source[key]==nil then target[key]=nil end end
  for key,value in pairs(source) do
    if type(value)=='table' and type(target[key])=='table' then replace(target[key],value)
    else target[key]=copy(value) end
  end
end
local function restoreProfile(snapshot)
  if ReboundBars then return ReboundBars:Restore(snapshot) end
  if not snapshot then return end -- legacy backups only recorded the profile name
  local E=engine()
  local target=E.data.profiles and E.data.profiles[snapshot.current==compactName and compactName or 'Rebound']
  if not target and E.data:GetCurrentProfile()=='Rebound' then target=E.data.profile end
  if target then
    local player=target.unitframe and target.unitframe.units and target.unitframe.units.player
    if player then
      local original=snapshot.classbarCaptured and snapshot.classbar or target.reboundResourceOriginal
      if original then replace(player.classbar,original) end
    end
    for _,key in ipairs(profileFields) do
      local value=snapshot.fields[key]
      if type(value)=='table' and type(target[key])=='table' then replace(target[key],value)
      else target[key]=copy(value) end
    end
  end
  E.data:SetProfile(snapshot.current)
  if isCompact(E) then api:CompactGrid(E.data.profile) end
  E:UpdateAll(true)
  api:SyncElvAuras()
end
function api:ClearPreparationDrivers()
 for _,button in pairs(self.preparationDrivers or {}) do
  UnregisterStateDriver(button,'visibility');button:Show()
 end
 self.preparationDrivers={}
end
function api:RestoreSnapshot(backup)
  -- Resolve ElvUI before touching slots/keys; keep the caller's backup on any error.
  if not ReboundBars then engine() end
  restoreBackup(backup)
  restoreProfile(backup.profile)
  if backup.labels~=nil and ReboundBindingLabels then ReboundBindingLabels:SetEnabled(backup.labels) end
  if backup.metadata then
    for _,key in ipairs(stateFields) do state()[key]=copy(backup.metadata[key]) end
    state().nativeBackup=copy(backup.firstBackup)
  end
  state().recovery=nil
  local ok,err=pcall(self.Refresh,self)
  if not ok then print('Rebound: layout restored; display refresh failed: '..tostring(err)) end
end
function api:Plan(rows)
  if InCombatLockdown() then error('Leave combat first.') end
  if GetCursorInfo() then error('Finish dragging the current item/spell first.') end
  if self.requestedWorkspace and UnitHasVehicleUI and UnitHasVehicleUI('player') then error('Leave the vehicle before arranging action bars.') end
  local edit=self.requestedWorkspace and self.utilityEdit
  if edit then rows=self:UtilityRows(edit)
  else rows=self.requestedWorkspace and self:WorkspaceRows() or rows or self:Collect() end
  local utility=self.requestedWorkspace and {} or self.requestedUtility or state().utilitySpells or {}
  for button=1,12 do
    local id=utility[button]
    if id then
      local row
      if type(id)=='table' then
        ReboundCustomMacros:ValidateDefinition(id)
        local index,err=ReboundCustomMacros:Check(id.name,id.body)
        if not index then error(err) end
        row={kind='macro',id=index,name=id.name,body=id.body}
      elseif type(id)=='string' then row=self:ResolveTravelMenu(id)
      else
        local name=GetSpellInfo(id)
        if not name then error('Unknown click-only spell: '..tostring(id)) end
        row={kind='spell',id=id,name=name}
      end
      row.key='CLICK:6:'..button; row.clickOnly=true; row.utilityButton=button
      rows[#rows+1]=row
    end
  end
  if #rows==0 and not self.requestedWorkspace then error('No spell/item/macro bindings found. Apply an import string first.') end
  local plan={rows=rows,macros={},bars={},backup={slots={},keys={},set=GetCurrentBindingSet(),spec=GetSpecialization(),owner=UnitName('player')..'-'..GetRealmName()}}
  plan.fixedPositions=self.requestedFixedPositions
  if plan.fixedPositions==nil then plan.fixedPositions=state().fixedPositions==true end
  plan.roleLayout=self.requestedRoleLayout
  if plan.roleLayout==nil then plan.roleLayout=ReboundActionSlots~=nil end
  plan.workspace=self.requestedWorkspace==true
  if edit then
    plan.utilityOnly=true;plan.utilitySource=edit.source
    if edit.value then plan.bars[6]=12 end
  end
  if plan.workspace then plan.fixedPositions=false;plan.roleLayout=false end
  plan.roleSlots={};plan.preparationButtons={}
  plan.utilitySpells=copy(utility)
  plan.extraKeys={}
  local active={}; for _,row in ipairs(rows) do active[row.key]=true end
  for key,index in pairs(state().extraKeys or (ReboundSettings and ReboundSettings.nativeExtraKeys) or {}) do
    if active[key] then plan.extraKeys[key]=index end
  end
  local function reusable(index)
    local old=action(index); local owned=(state().managedSlots or {})[index]
    return not old.kind or (owned and old.kind==owned.kind and
      (old.kind=='macro' and old.name==owned.name and (norm(old.body)==norm(owned.body) or adaptiveBody(old.name,old.body) and adaptiveBody(owned.name,owned.body)) or
       old.kind~='macro' and old.id==owned.id))
  end
  local function destination(key)
    for prefix,bar in pairs(fixedBars) do
      for index,base in ipairs(primary) do if key==prefix..base then return bar,index end end
    end
    local index=plan.extraKeys[key]
    if not index then
      local used={}; for _,value in pairs(plan.extraKeys) do used[value]=true end
      for candidate=1,12 do if not used[candidate] and reusable(candidate) then index=candidate; break end end
      if not index then error('The 12 fixed extra-key positions are full. No bars changed; use the 48 primary key positions or remove an extra assignment.') end
      plan.extraKeys[key]=index
    end
    return 1,index
  end
  -- Explicitly separate alternative keys are never collapsed by a native setup.
  local separate={}
  if ReboundActionSlots then
    local groupKeys={}
    for _,row in ipairs(rows) do
      local id=generatedSpell(row) or row.kind=='spell' and row.id
      local g=id and ReboundActionSlots:Group(ReboundActionSlots:Spec(),id)
      if g then
        if groupKeys[g.row] and groupKeys[g.row]~=row.key then separate[g.row]=true end
        groupKeys[g.row]=row.key
      end
    end
  end
  -- Only rows with assignments are visible; preserve fixed key positions.
  local byBody={}
  local accountUsed,charUsed=GetNumMacros()
  for _,row in ipairs(rows) do
    -- Keep the exact action collected from this key before converting spell -> macro.
    -- Saved ownership can describe the previous spec's action slots.
    row.sourceAction={kind=row.kind,id=row.id,name=row.name,body=row.body}
    local generated=not row.workspaceUpgrade and generatedSpell(row)
    if generated then
      row.kind,row.id,row.name,row.body='spell',generated,GetSpellInfo(generated),nil
    end
    local bar,button
    row.role=ReboundActionSlots and ReboundActionSlots:Role(ReboundActionSlots:Spec(),row) or 'support'
    if row.workspaceBar then
      bar,button=row.workspaceBar,row.workspaceButton
      if bar==6 and row.role=='preparation' then plan.preparationButtons[button]=true end
    elseif row.clickOnly then
      bar,button=6,row.utilityButton
      if plan.roleLayout and row.role=='preparation' then plan.preparationButtons[button]=true end
    else
      bar,button=destination(row.key)
      if plan.roleLayout then plan.roleSlots[row.key]={bar=bar,button=button,role=row.role} end
    end
    row.bar=bar; row.slot=(pages[bar]-1)*12+button; row.command=ReboundBars and ReboundBars:Command(bar,button) or commands[bar]..button
    plan.bars[bar]=math.max(plan.bars[bar] or 0,button)
    if not row.clickOnly then plan.backup.keys[row.key]=GetBindingAction(row.key) or ''
    elseif not plan.workspace and GetBindingKey(row.command) then error('Bar 6 button '..button..' already has a key. Unbind it before importing a click-only action.') end
    if (not row.id or row.id<=0) and not (plan.workspace and row.kind=='macro' and row.body) then error('Cannot resolve '..tostring(row.key)..': '..tostring(row.name or GetBindingAction(row.key))..'. For uncached items, use an item-ID macro.') end
    if row.kind=='flyout' or row.kind=='summonmount' then
      if not pickup(row) then error('Cannot pick up travel menu.') end; ClearCursor()
    elseif row.kind=='macro' then
      if not row.name or not row.body then error('Missing macro at '..row.key) end
      if plan.workspace then
        local id,err,reason=ReboundCustomMacros:Check(row.name,row.body)
        if not id and reason~='missing' then error(err) end
        if not id and not byBody[row.name] then
          ReboundCustomMacros:ValidateDefinition(row)
          local personal=charUsed<(MAX_CHARACTER_MACROS or 18)
          if personal then charUsed=charUsed+1 else accountUsed=accountUsed+1 end
          if accountUsed>(MAX_ACCOUNT_MACROS or 120) then error('Not enough macro slots.') end
          byBody[row.name]=true;plan.macros[#plan.macros+1]={name=row.name,body=row.body,perCharacter=personal,icon=row.icon}
        end
        row.id=id
      end
    elseif row.kind=='spell' or row.kind=='item' then
      local useMouseover=row.kind=='spell' and targeting[row.id] and (not ReboundSettings or ReboundSettings.nativeMouseover~=false)
      local talentMacro,talentError
      if row.kind=='spell' and ReboundActionSlots then
        local group=ReboundActionSlots:Group(ReboundActionSlots:Spec(),row.id)
        local draft=ReboundPlannerDB and ReboundPlannerDB.drafts and ReboundPlannerDB.drafts[ReboundActionSlots:Spec()]
        if group and not separate[group.row] and (plan.workspace or not ReboundActionSlots:Separate(group,draft and draft.bindings)) then talentMacro,talentError=ReboundActionSlots:Macro(group.spec,row.id,function(id)return self:SpellMacroBody(id)end) end
      end
      if talentError then error(talentError) end
      local canPlace=not talentMacro and not useMouseover and row.id~=186263 and (row.kind~='spell' or IsPlayerSpell(row.id)) and pickup(row)
      ClearCursor()
      if not canPlace then
        local name=row.kind=='spell' and GetSpellInfo(row.id) or ('item:'..row.id)
        if not name then error('Missing spell name: '..row.id) end
        local body=talentMacro and talentMacro.body or row.kind=='spell' and self:SpellMacroBody(row.id) or ('#showtooltip '..name..'\n/use '..name)
        local macroName=talentMacro and talentMacro.name or 'RB_'..(row.kind=='item' and 'I' or (useMouseover and 'M' or 'S'))..row.id
        local id,err,reason=ReboundCustomMacros:Check(macroName,body)
        if not id and adaptiveBody(macroName,body) then
          local existing=GetMacroIndexByName(macroName)
          local _,_,old=GetMacroInfo(existing or 0)
          if existing and existing>0 and adaptiveBody(macroName,old) then id=existing;body=old end
        end
        if not id and reason~='missing' then error(err) end
        if #body>255 or #macroName>16 then error('Generated macro exceeds client limits: '..macroName) end
        if not id and not byBody[macroName] then
          local perCharacter=charUsed<(MAX_CHARACTER_MACROS or 18)
          if perCharacter then charUsed=charUsed+1 else accountUsed=accountUsed+1 end
          if accountUsed>(MAX_ACCOUNT_MACROS or 120) then error('Not enough free macro slots for unlearned spells.') end
          byBody[macroName]=true
          local _,_,icon=GetSpellInfo(row.id)
          plan.macros[#plan.macros+1]={name=macroName,body=body,perCharacter=perCharacter,icon=talentMacro and 'INV_Misc_QuestionMark' or row.kind=='spell' and icon or nil}
        end
        row.kind,row.id,row.name,row.body='macro',id,macroName,body
      end
    else error('Unsupported assignment: '..tostring(row.kind)) end
  end
  local function same(a,b)
    return a and b and a.kind==b.kind and (a.kind=='macro' and a.name==b.name and (norm(a.body)==norm(b.body) or adaptiveBody(a.name,a.body) and adaptiveBody(b.name,b.body)) or a.kind~='macro' and a.id==b.id)
  end
  -- Live Utility never changes bindings or other bars. Limit recovery to the
  -- selected destination and, when moving, its verified source.
  if plan.utilityOnly then
    for _,row in ipairs(rows) do plan.backup.slots[row.slot]=action(row.slot) end
    if plan.utilitySource then
      local slot=12+plan.utilitySource
      plan.backup.slots[slot]=action(slot)
    end
    return plan
  end
  -- Add missing and Start fresh reserve every occupied button. Only
  -- same-slot talent upgrades can replace an existing action here.
  if plan.workspace then
    for _,row in ipairs(rows) do
      local old=action(row.slot)
      if old.kind and (not row.workspaceUpgrade or not validBackup(old)) then
        error('Occupied workspace slot '..row.slot..' ('..tostring(old.kind)..'). Preview again. No bars changed.')
      end
    end
    self:WorkspaceBindings(plan)
    return plan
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
  plan.clear={}; plan.clearKeys={}
  for slot,previous in pairs(owned) do
    local old=action(slot)
    if same(old,previous) and supportedAction(old) then plan.clear[slot]=true; plan.backup.slots[slot]=old end
  end
  for _,row in ipairs(rows) do
    local old=action(row.slot)
    if not validBackup(old) then error('Cannot back up slot '..row.slot..' ('..tostring(old.kind)..', ID '..tostring(old.id)..'). Move this action to an unused bar before retrying. No bars changed.') end
    local currentBoundSource=GetBindingAction(row.key)==row.command and same(old,row.sourceAction)
    if (state().native or row.clickOnly) and old.kind and not plan.clear[row.slot] and not same(old,row) and not currentBoundSource then
      error('Slot '..row.slot..' contains a manually placed action. Move it to another empty slot before assigning '..row.key..'. No bars changed.')
    end
    plan.backup.slots[row.slot]=old
    if not row.clickOnly then
      for _,key in ipairs({GetBindingKey(row.command)}) do
        if not active[key] then
          plan.backup.keys[key]=GetBindingAction(key) or ''
          plan.clearKeys[key]=true
        end
      end
    end
  end
  -- Clear obsolete, unbound primary-bar actions with a restorable snapshot.
  -- Bar 6 is explicitly click-only and must retain manual utility actions.
  local destinations={}; for _,row in ipairs(rows) do destinations[row.slot]=true end
  for _,bar in ipairs(order) do
    for index=1,12 do
      local slot=(pages[bar]-1)*12+index
      local old=action(slot)
      if old.kind and not destinations[slot] and not GetBindingKey(commands[bar]..index) and validBackup(old) then
        plan.backup.slots[slot]=old; plan.clear[slot]=true
      end
    end
  end
  plan.emptyKeys={}
  if plan.roleLayout or plan.fixedPositions then
    local blocked=copy((self.requestedPlanner or {}).excluded or {})
    for _,key in pairs((self.requestedPlanner or {}).movement or {}) do blocked[key]=true end
    local movement={MOVEFORWARD=true,MOVEBACKWARD=true,TURNLEFT=true,TURNRIGHT=true,STRAFELEFT=true,STRAFERIGHT=true}
    for prefix,bar in pairs(fixedBars) do if plan.bars[bar] then
      for index,base in ipairs(primary) do
        local key=prefix..base;local slot=(pages[bar]-1)*12+index;local command=commands[bar]..index
        local current=GetBindingAction(key) or ''
        if not active[key] and not blocked[base] and not blocked[key] and not movement[GetBindingAction(base)]
          and not destinations[slot] and (not action(slot).kind or plan.clear[slot])
          and (current=='' or (state().emptyKeys or {})[key]==current) then
          plan.emptyKeys[key]=command;plan.backup.keys[key]=current
        end
      end
    end end
  end
  for key,command in pairs(state().emptyKeys or {}) do
    if not active[key] and not plan.emptyKeys[key] and GetBindingAction(key)==command then
      plan.backup.keys[key]=command;plan.clearKeys[key]=true
    end
  end
  return plan
end
local function hasClassResourceAura()
  if not WeakAuras then return false end
  local find=WeakAuras.GetDataByUID or (ReboundAuras and function(uid) return ReboundAuras:FindByUID(uid) end)
  if not find then return false end
  local index=GetSpecialization and GetSpecialization()
  local spec=index and GetSpecializationInfo and GetSpecializationInfo(index)
  local defs=ReboundAuraPackages and ReboundAuraPackages[spec]
  if not defs then return false end
  local group=find(defs.group.uid)
  if not group or (group.load and group.load.use_never) then return false end
  for _,def in ipairs(defs.trackers) do
    if def.kind=='rune' or def.kind=='power' or
      (def.kind=='resource' and ({[4]=true,[7]=true,[9]=true,[12]=true,[16]=true})[def.powerType]) then
      local data=find(def.uid)
      if not data or not data.reboundAura or data.reboundAura.owner~='Rebound' or
        (data.load and data.load.use_never) then return false end
      if data.id and ReboundAuras and ReboundAuras.DisplayStatus then
        local status=ReboundAuras:DisplayStatus(data.id)
        if status and status~='visible' then return false end
      end
      -- All class resource segments (e.g. six runes) must be present.
    end
  end
  for _,def in ipairs(defs.trackers) do
    if def.kind=='rune' or def.kind=='power' or
      (def.kind=='resource' and ({[4]=true,[7]=true,[9]=true,[12]=true,[16]=true})[def.powerType]) then return true end
  end
  return false
end
function api:RefreshResources()
  if ReboundBars then return end
  if InCombatLockdown() or not ElvUI or not ElvUI[1] then return end
  if WeakAuras and WeakAuras.IsOptionsOpen and WeakAuras.IsOptionsOpen() then return end
  local E=ElvUI[1]
  if not E.data or not hasLayout(E) then return end
  local db=E.data.profile
  local player=db.unitframe and db.unitframe.units and db.unitframe.units.player
  if not player or not player.classbar or not db.reboundResourceOriginal then return end
  local enabled=db.reboundResourceOriginal.enable and not hasClassResourceAura() or false
  if player.classbar.enable~=enabled then
    player.classbar.enable=enabled
    E:UpdateAll(true)
  end
end
-- Apply geometry and text only; retain healing indicators, aura filters and
-- visibility rules from the user's profile.
local function unitFrames(db)
  local units=db.unitframe and db.unitframe.units
  if not units then return end
  local sizes={player={180,44},target={180,44},focus={180,36},
    pet={140,26},targettarget={140,26},party={170,46},raid={82,42},raid40={82,42}}
  for name,size in pairs(sizes) do
    local unit=units[name]
    if unit then
      local custom=db.reboundFrameStyle and db.reboundFrameStyle[name]
      if not (custom and custom.resized) then unit.width=size[1]; unit.height=size[2] end
      if unit.name then
        unit.name.text_format='[namecolor][name:short]'
        unit.name.position='TOPLEFT'; unit.name.attachTextTo='Health'
        unit.name.xOffset=4; unit.name.yOffset=-3
      end
      if unit.health then
        unit.health.text_format=name=='party' and '[health:current] - [health:percent-nostatus]'
          or (name=='raid' or name=='raid40') and '[health:deficit]' or '[health:percent]'
        unit.health.position='BOTTOMRIGHT'; unit.health.attachTextTo='Health'
        unit.health.xOffset=-4; unit.health.yOffset=3
      end
      if unit.power then
        unit.power.height=(name=='player' or name=='target') and 7 or 4
        unit.power.text_format=''
      end
      if unit.castbar then
        if not (custom and custom.resized) then unit.castbar.width=size[1] end
        unit.castbar.height=18
      end
      if name=='party' or name=='raid' or name=='raid40' then
        unit.growthDirection='UP_RIGHT'; unit.groupsPerRowCol=1
        unit.horizontalSpacing=4; unit.verticalSpacing=4; unit.groupSpacing=4
        unit.startFromCenter=false
      end
    end
  end
end
local function auraPresentation(db)
  -- One ElvUI presentation: timed icons, never an additional aura-bar stack.
  db.general=db.general or {}
  db.general.talkingHeadFrameScale=0.6
  db.movers.TalkingHeadFrameMover='TOP,ElvUIParent,TOP,0,-80'
  if db.auras then
    db.auras.font='Expressway'; db.auras.fontOutline='OUTLINE'
    for _,kind in ipairs({'buffs','debuffs'}) do
      local icons=db.auras[kind]
      if icons then
        icons.size=28; icons.wrapAfter=10; icons.maxWraps=kind=='buffs' and 4 or 2
        icons.horizontalSpacing=4; icons.verticalSpacing=16
        icons.durationFontSize=12; icons.countFontSize=12
        icons.growthDirection='LEFT_DOWN'
      end
    end
    db.movers.BuffsMover='TOPRIGHT,ElvUIParent,TOPRIGHT,-240,-20'
    db.movers.DebuffsMover='TOPRIGHT,ElvUIParent,TOPRIGHT,-240,-210'
  end
  local units=db.unitframe and db.unitframe.units
  for _,name in ipairs({'player','target','focus'}) do
    local unit=units and units[name]
    if unit then
      if unit.aurabar then unit.aurabar.enable=false end
      for _,kind in ipairs({'buffs','debuffs'}) do
        local icons=unit[kind]
        if icons then
          if name~='player' then icons.enable=true end
          icons.perrow=8; icons.numrows=1; icons.fontSize=12
          icons.attachTo='FRAME'; icons.anchorPoint='TOPLEFT'
          icons.xOffset=0; icons.yOffset=kind=='buffs' and 76 or 42
          if name~='player' then
            icons.attachTo=kind=='buffs' and 'DEBUFFS' or 'FRAME'
            icons.yOffset=4
          end
        end
      end
      if name=='player' and db.auras and unit.buffs then unit.buffs.enable=false end
    end
  end
end
function ReboundGuide:CompactRow(bar)
  return 'BOTTOM,ElvUIParent,BOTTOM,0,'..(28+(bar-1)*32)
end
-- PvE overrides are opt-in. Existing Compact profiles keep their old mirror
-- and geometry until the user chooses PvE HUD.
-- Preserve the inner edges and bottom baseline so the cast and WA lanes
-- stay clear. Only migrate untouched anchors and stock dimensions at login.
local function mainAnchors(db,top,repair)
  local m=db.movers
  if not m or not top then return false end
  local changed=false
  local function anchor(name,x,oldX)
    local key='ElvUF_'..name..'Mover'
    local function at(offset) return 'BOTTOM,ElvUIParent,BOTTOM,'..offset..','..(top-34) end
    if not repair or m[key]==at(oldX) then
      m[key]=at(x);changed=true
    end
  end
  for _,name in ipairs({'Player','Target'}) do
    local key=name:lower()
    local u=db.unitframe.units[key]
    local custom=db.reboundFrameStyle and db.reboundFrameStyle[key]
    local sign=name=='Player' and -1 or 1
    if u and (not repair or (u.width==170 and u.height==34 and m['ElvUF_'..name..'Mover']=='BOTTOM,ElvUIParent,BOTTOM,'..(sign*235)..','..(top-34)
      and not (custom and (custom.moved or custom.resized)))) then
      u.width=208;u.height=44
      if u.portrait then u.portrait.width=42 end
      if name=='Target' and u.castbar and (not repair or u.castbar.width==170) then u.castbar.width=208 end
      anchor(name,sign*254,sign*235)
      anchor(name=='Player' and 'Pet' or 'TargetTarget',sign*384,sign*346)
    end
  end
  return changed
end
function api:RepairPveFrames(db)
  if db.reboundHudRevision~=2 or not db.reboundPve or db.reboundFrameSizeVersion then return false end
  db.reboundFrameSizeVersion=1
  return mainAnchors(db,db.reboundHudTop,true)
end
-- Match the midpoint of the 32px Destruction maintenance icons. Track the
-- last automatic center so a scale change cannot overwrite a manual move.
function api:HudCenter(top,height)
  return math.max(top+36,math.floor(height/2)-112)
end
function api:AlignPveFrames(db,height,reset)
  local top,m=db.reboundHudTop,db.movers
  if not top or not m or not db.reboundPve or db.reboundHudRevision~=2 then return false end
  local center=self:HudCenter(top,height)
  local prior=not reset and db.reboundHudCenter
  if prior==center then return false end
  local changed=false
  local function move(name,x,delta,oldY)
    local key='ElvUF_'..name..'Mover'
    local style=db.reboundFrameStyle and db.reboundFrameStyle[name:lower()]
    local prefix='BOTTOM,ElvUIParent,BOTTOM,'..x..','
    if reset or (not (style and style.moved) and m[key]==prefix..(prior and prior+delta or oldY)) then
      m[key]=prefix..(center+delta)
      changed=true
      return true
    end
  end
  if move('Player',-254,-22,top-34) then move('Pet',-384,-17,top-34) end
  if move('Target',254,-22,top-34) then
    move('TargetTarget',384,-17,top-34)
    move('Focus',236,118,top+118)
  end
  db.reboundHudCenter=center
  return changed
end
local function pveFrames(db,top,height)
  local units,m=db.unitframe.units,db.movers
  local colors=db.unitframe.colors
  if colors then
    colors.castClassColor=false;colors.castReactionColor=false;colors.transparentCastbar=false
    colors.castColor={r=.71,g=.60,b=.40}
    colors.castNoInterrupt={r=.68,g=.36,b=.34}
  end
  for _,name in ipairs({'player','target','focus'}) do
    local u=units[name]
    local player,focus=name=='player',name=='focus'
    if u then
      u.enable=true;u.width=focus and 156 or 208;u.height=focus and 30 or 44
      u.smartAuraPosition='DISABLED'
      if not focus then
        u.orientation=player and 'LEFT' or 'RIGHT'
        u.portrait=u.portrait or {}
        u.portrait.enable=db.reboundIcons==true;u.portrait.style='2D';u.portrait.overlay=false;u.portrait.width=42
      elseif u.portrait then u.portrait.enable=false end
      if u.name then
        u.name.text_format=player and '' or '[name:short]';u.name.position='TOPLEFT';u.name.yOffset=-1
      end
      if u.health then
        u.health.position=player and 'RIGHT' or 'BOTTOMRIGHT';u.health.yOffset=player and 0 or 1
        u.health.text_format='[health:current] - [health:percent-nostatus]'
      end
      if u.power then
        u.power.enable=true;u.power.detachFromFrame=false;u.power.height=focus and 3 or 6
        u.power.offset=0
      end
      local cast=u.castbar
      if cast then
        cast.enable=true;cast.insideInfoPanel=false;cast.icon=true;cast.iconAttached=true
        cast.format='REMAINING';cast.displayTarget=false
        cast.width=player and 220 or u.width;cast.height=focus and 18 or 22
      end
      if u.debuffs then
        u.debuffs.enable=true;u.debuffs.sizeOverride=0
        u.debuffs.anchorPoint=player and 'TOPRIGHT' or focus and 'BOTTOMLEFT' or 'TOPLEFT'
        u.debuffs.yOffset=player and (u.classbar and u.classbar.enable and 18 or 5) or focus and -5 or 5
      end
      if not player and u.buffs then
        u.buffs.attachTo='FRAME';u.buffs.sizeOverride=0
        u.buffs.yOffset=focus and 26 or 36
      end
    end
  end
  -- Keep a 300px centre lane for both old and new dynamic groups.
  mainAnchors(db,top,false)
  db.reboundFrameSizeVersion=1
  -- Keep the cast clear of the centre-anchored Warlock reminder at -235.
  local castY=top-103
  m.ElvUF_PlayerCastbarMover='BOTTOM,ElvUIParent,BOTTOM,0,'..castY
  m.ElvUF_TargetCastbarMover='TOPLEFT,ElvUF_Target,BOTTOMLEFT,0,-4'
  api:AlignPveFrames(db,height,true)
  m.ElvUF_FocusCastbarMover='BOTTOMLEFT,ElvUF_Focus,TOPLEFT,0,4'
  for _,name in ipairs({'Pet','TargetTarget'}) do
    local u=units[name:lower()]
    if u then
      u.width=42;u.height=34
      if u.name then u.name.text_format='' end
      if u.health then
        u.health.position='CENTER';u.health.text_format='[health:percent]'
        u.health.xOffset=0;u.health.yOffset=0
      end
      if u.portrait then u.portrait.enable=false end
      if u.castbar then u.castbar.width=126 end
    end
  end
end
-- Isolated visual preset. Never bind keys, move actions or write aura data.
-- Bar 6 is the click-only Utility destination. Keep the entire row usable,
-- even when an item was previously classified as out-of-combat preparation.
function api:CombatUtility(db,repairOnly)
  local bar=db.actionbar and db.actionbar.bar6
  if not bar or not db.reboundPve or db.reboundHudRevision~=2 then return false end
  if repairOnly and bar.visibility~='[petbattle][combat] hide; show' then return false end
  bar.enabled=true;bar.buttons=12;bar.alpha=1
  bar.mouseover=false;bar.inheritGlobalFade=false
  bar.visibility='[petbattle] hide; show'
  return true
end
-- Two real 4x3 ElvUI bars share the same baseline. Preserve button IDs,
-- paging, bindings and both utility movers, including on existing profiles.
function api:CompactGrid(db,reset)
  if InCombatLockdown() or not db.reboundPve or db.reboundHudRevision~=2 or not db.movers or not db.actionbar
    or (not reset and db.reboundGridVersion==1) then return false end
  local b,m=db.actionbar,db.movers
  local first=db.reboundHudBars and db.reboundHudBars[1]
  if first~=1 and first~=2 then return false end
  for bar=first,first+2 do if not b['bar'..bar] then return false end end
  local anchor='BOTTOM,ElvUIParent,BOTTOM,'
  for bar=first,first+1 do
    local c=b['bar'..bar]
    c.enabled=true;c.buttons=12;c.buttonsPerRow=4;c.buttonsize=34;c.buttonspacing=2
    c.point='TOPLEFT';c.widthMult=1;c.heightMult=1;c.backdrop=false;c.showGrid=true
    m['ElvAB_'..bar]=anchor..(bar==first and '-72' or '72')..',3'
  end
  local spare=first+2
  local c=b['bar'..spare]
  c.buttons=12;c.buttonsPerRow=4;c.buttonsize=25;c.buttonspacing=2
  c.visibility=db.reboundShowSpare and '[petbattle] hide; show' or 'hide'
  m['ElvAB_'..spare]=anchor..'-384,8'
  if reset or m.PetAB==anchor..'0,109' then m.PetAB=anchor..'0,116' end
  if first==2 and (reset or m.ElvAB_1==anchor..'0,109') then m.ElvAB_1=anchor..'0,116' end
  db.reboundHudBars={first,first+1}
  db.reboundSpareBar=spare
  db.reboundGridVersion=1
  return true
end
function api:CompactGeometry(db,height)
  db.movers=db.movers or {}
  local m,b=db.movers,db.actionbar
  local top=math.floor(math.min(360,math.max(274,height*.355)))
  -- Existing Rebound WA packs grow upward from y=280. Leave their lane clear.
  if db.reboundPve then top=math.floor(math.min(275,math.max(246,height*.28)))
  elseif WeakAuras then top=274 end
  db.reboundHudTop=top
  unitFrames(db)
  auraPresentation(db)
  local units=db.unitframe.units
  db.unitframe.font='Expressway';db.unitframe.fontSize=12;db.unitframe.fontOutline='OUTLINE'
  db.unitframe.thinBorders=true
  local colors=db.unitframe.colors
  if colors then
    colors.healthclass=true;colors.colorhealthbyvalue=false;colors.transparentHealth=false
    colors.customhealthbackdrop=true;colors.classbackdrop=false
    colors.health_backdrop={r=.075,g=.08,b=.085}
  end
  b.font='Expressway';b.fontSize=12;b.fontOutline='OUTLINE';b.hotkeytext=true;b.macrotext=false
  b.cooldown=b.cooldown or {};b.cooldown.enable=true
  for _,name in ipairs({'player','target'}) do
    local u=units[name]
    u.enable=true;u.width=182;u.height=35
    if u.portrait then u.portrait.enable=false end
    if u.health then
      u.health.text_format='[health:current-percent]'
      u.health.position=name=='player' and 'RIGHT' or 'BOTTOMRIGHT'
      u.health.yOffset=name=='player' and 0 or 2
    end
    if u.name then u.name.text_format=name=='player' and '' or '[name:short]' end
    if u.power then u.power.height=4 end
    if u.castbar then u.castbar.enable=true;u.castbar.width=182;u.castbar.height=16;u.castbar.detachFromFrame=true end
    if u.debuffs then u.debuffs.yOffset=4 end
  end
  local player=units.player
  if player.classbar then
    db.reboundResourceOriginal=db.reboundResourceOriginal or copy(player.classbar)
    player.classbar.detachFromFrame=false
    player.classbar.enable=db.reboundResourceOriginal.enable and not hasClassResourceAura() or false
    if player.debuffs then player.debuffs.yOffset=20 end
  end
  for _,name in ipairs({'Player','Target'}) do
    local x=name=='Player' and -222 or 222
    m['ElvUF_'..name..'Mover']='BOTTOM,ElvUIParent,BOTTOM,'..x..','..(top-35)
    m['ElvUF_'..name..'CastbarMover']='TOPLEFT,ElvUF_'..name..',BOTTOMLEFT,0,-3'
  end
  m.ElvUF_PetMover='BOTTOM,ElvUIParent,BOTTOM,-243,'..(top-85)
  m.ElvUF_TargetTargetMover='BOTTOM,ElvUIParent,BOTTOM,243,'..(top-85)
  m.ElvUF_PetCastbarMover='TOPLEFT,ElvUF_Pet,BOTTOMLEFT,0,-3'
  m.ElvUF_FocusMover='BOTTOM,ElvUIParent,BOTTOM,243,'..(top+99)
  m.ElvUF_FocusCastbarMover='TOPLEFT,ElvUF_Focus,BOTTOMLEFT,0,-3'
  if db.reboundPve then
    pveFrames(db,top,height)
    m.ObjectiveFrameMover='TOPRIGHT,ElvUIParent,TOPRIGHT,-110,-194'
    db.general.objectiveFrameHeight=math.max(160,math.floor(height-405))
    m.TooltipMover='BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-24,192'
    if db.tooltip then db.tooltip.cursorAnchor=false end
  end
  for _,name in ipairs({'Party','Raid','Raid40'}) do
    local left=db.reboundPve and name=='Party' and 208 or 12
    m['ElvUF_'..name..'Mover']='BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,'..left..','..math.floor(height*.45)
  end
  if db.general.minimap then db.general.minimap.size=166 end
  m.MinimapMover='TOPRIGHT,ElvUIParent,TOPRIGHT,-5,-5'
  m.BuffsMover='TOPRIGHT,ElvUIParent,TOPRIGHT,-182,-5'
  m.DebuffsMover='TOPRIGHT,ElvUIParent,TOPRIGHT,-182,-166'
  if db.auras then for _,kind in ipairs({'buffs','debuffs'}) do
    local a=db.auras[kind];if a then a.size=compactAuraSize;a.horizontalSpacing=3;a.verticalSpacing=13 end
  end end
  -- Keep the existing action pages and binding commands. Bar 1 can be vehicle-only.
  local vehicle=(b.bar1.visibility or ''):find('overridebar',1,true) and (b.bar1.visibility or ''):match('show;%s*hide%s*$')
  local main=vehicle and {2,3,4} or {1,2,3}
  db.reboundHudBars=main
  for i,bar in ipairs(main) do
    local c=b['bar'..bar]
    c.enabled=true;c.buttons=12;c.buttonsPerRow=12;c.buttonsize=30;c.buttonspacing=2
    c.point='BOTTOMLEFT';c.widthMult=1;c.heightMult=1;c.backdrop=false;c.alpha=1
    c.inheritGlobalFade=false;c.mouseover=false;c.showGrid=true
    if not c.visibility or c.visibility=='hide' then c.visibility='[petbattle] hide; show' end
    -- Keep action pages and HUD order intact. The primary row sits closest to combat.
    m['ElvAB_'..bar]='BOTTOM,ElvUIParent,BOTTOM,0,'..(71-(i-1)*34)
  end
  if vehicle then m.ElvAB_1='BOTTOM,ElvUIParent,BOTTOM,0,'..(db.reboundPve and 109 or 146) end
  for bar,offset in pairs({[4]=-261,[5]=261,[6]=384}) do
    if bar~=main[3] then
      local c=b['bar'..bar]
      c.buttons=12;c.buttonsPerRow=4;c.buttonsize=25;c.buttonspacing=2;c.backdrop=false
      c.widthMult=1;c.heightMult=1;c.alpha=1;c.mouseover=false;c.inheritGlobalFade=false;c.showGrid=false
      m['ElvAB_'..bar]='BOTTOM,ElvUIParent,BOTTOM,'..offset..',8'
    end
  end
  for _,key in ipairs({'barPet','stanceBar'}) do
    local c=b[key] or {};b[key]=c;c.enabled=true;c.buttonsPerRow=10;c.buttonsize=22
    c.buttonspacing=2;c.backdrop=false;c.mouseover=false;c.alpha=1;c.inheritGlobalFade=false
  end
  b.barPet.buttons=10;b.barPet.visibility='[petbattle] hide;[pet,novehicleui,nooverridebar,nopossessbar] show;hide'
  m.PetAB='BOTTOM,ElvUIParent,BOTTOM,0,109'
  m.ShiftAB='BOTTOM,ElvUIParent,BOTTOM,-261,109'
  if db.reboundPve then
    self:CombatUtility(db)
    m.ElvAB_6='BOTTOM,ElvUIParent,BOTTOM,384,8'
    self:CompactGrid(db,true)
  end
end
function api:SelectCompact(restore)
  if ReboundBars then return ReboundBars:Set(not restore) end
  if InCombatLockdown() then error('Leave combat before switching profiles.') end
  local E=engine();local data=E.data;local old=data:GetCurrentProfile()
  local exists=false
  for _,name in ipairs(data:GetProfiles()) do if name==compactName then exists=true end end
  if restore then
    local previous=ReboundGuideState and ReboundGuideState.beforeCompact
    if not isCompact(E) or not previous then error('No compact profile to restore on this character.') end
    local found=false;for _,name in ipairs(data:GetProfiles()) do if name==previous then found=true end end
    if not found then error('The previous ElvUI profile is unavailable.') end
    data:SetProfile(previous);E:UpdateAll(true);self:Refresh();return
  end
  if exists and not (data.profiles and data.profiles[compactName] and data.profiles[compactName].reboundCompact==1) then
    error('An unrelated Rebound Compact profile exists. Rename it in ElvUI first.')
  end
  state()
  local ok,err=pcall(function()
    if old~=compactName then data:SetProfile(compactName) end
    if not exists then data:CopyProfile(old) end
    local db=data.profile;db.reboundCompact=1;db.reboundPve=true;db.reboundHudRevision=2
    self:ClearKeyColumns()
    self:CompactGeometry(db,UIParent:GetHeight())
    E:UpdateAll(true)
  end)
  if not ok then data:SetProfile(old);E:UpdateAll(true);error(err) end
  if old~=compactName then ReboundGuideState.beforeCompact=old end
  self:Refresh()
end
local function profile(plan,preservePresentation)
  if ReboundBars then return ReboundBars:Set(true) end
  local E=engine()
  local previous=E.data:GetCurrentProfile()
  if isCompact(E) then
    local db=E.data.profile
    for bar in pairs(plan.bars) do db.actionbar['bar'..bar].enabled=true end
    if next(plan.utilitySpells or {}) then db.actionbar.bar6.enabled=true end
    api:CompactGeometry(db,UIParent:GetHeight());E:UpdateAll(true);return
  end
  local exists=false
  for _,name in ipairs(E.data:GetProfiles()) do if name=='Rebound' then exists=true end end
  if previous~='Rebound' then state().previousProfile=previous end
  E.data:SetProfile('Rebound')
  if not exists then E.data:CopyProfile(previous) end
  local db=E.data.profile
  local personal
  if preservePresentation then
    personal={unitframe=copy(db.unitframe),general=copy(db.general),auras=copy(db.auras),
      pet=copy(db.actionbar.barPet),movers=copy(db.movers or {})}
  end
  db.actionbar.hotkeytext=true; db.actionbar.macrotext=false
  -- Keep labels readable independently of the machine's global UI scale.
  db.actionbar.font='Expressway'; db.actionbar.fontSize=14; db.actionbar.fontOutline='OUTLINE'
  if db.unitframe then
    db.unitframe.font='Expressway'; db.unitframe.fontSize=14; db.unitframe.fontOutline='OUTLINE'
  end
  db.actionbar.cooldown=db.actionbar.cooldown or {}; db.actionbar.cooldown.enable=true
  db.movers=db.movers or {}
  if not db.reboundGroupDefaults then unitFrames(db) end
  auraPresentation(db)
  local y=28
  for _,bar in ipairs(order) do
    local config=db.actionbar['bar'..bar]
    config.enabled=plan.bars[bar]~=nil
    if config.enabled then
      config.point='BOTTOMLEFT'; config.buttons=plan.fixedPositions and 12 or plan.bars[bar]; config.buttonsPerRow=12; config.buttonsize=32; config.buttonspacing=3
      config.mouseover=false; config.alpha=1; config.showGrid=plan.workspace==true; config.backdrop=false; config.inheritGlobalFade=false
      config.visibility='[petbattle] hide; show'
      if plan.workspace and bar~=1 then config.paging={} end
      db.movers['ElvAB_'..bar]='BOTTOM,ElvUIParent,BOTTOM,0,'..y
    end
    if plan.fixedPositions or config.enabled then y=y+38 end
  end
  if plan.roleLayout then
    local positions={[2]='BOTTOM,ElvUIParent,BOTTOM,0,28',[3]='BOTTOM,ElvUIParent,BOTTOM,0,72',
      [4]='BOTTOM,ElvUIParent,BOTTOM,0,116',[5]='BOTTOM,ElvUIParent,BOTTOM,0,156',
      [1]='BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-18,330'}
    for _,bar in ipairs(order) do
      local c=db.actionbar['bar'..bar]
      c.buttons=bar==1 and (plan.bars[bar] or 1) or 12;c.buttonsPerRow=bar==1 and 4 or 12
      c.buttonsize=bar==1 and 28 or 32
      c.alpha=bar==1 and .85 or 1;c.backdrop=false;c.showGrid=true
      c.visibility='[petbattle] hide; show'
      db.movers['ElvAB_'..bar]=positions[bar]
    end
  end
  if plan.workspace then
    local c=db.actionbar.bar1
    c.buttonsPerRow=12;c.alpha=1;c.enabled=true;c.buttons=12
    c.visibility='[petbattle] hide; show'
    for bar=1,5 do
      local row=db.actionbar['bar'..bar]
      if row and not (bar==5 and plan.utilityOverflow) then
        row.buttonsize=29;row.buttonspacing=2
        db.movers['ElvAB_'..bar]=ReboundGuide:CompactRow(bar)
      end
    end
    db.reboundRowPositions=nil
    if ReboundGuide.MainRowOnTop then ReboundGuide:MainRowOnTop(db) end
    if plan.utilityOverflow then
      local extra=db.actionbar.bar5;extra.buttonsPerRow=4;extra.alpha=.9
      db.movers.ElvAB_5='BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-18,340'
    end
  end
  -- GroupTools owns the responsive movers whenever its preset is active.
  local managed=ReboundGroupTools and (not ReboundSettings or ReboundSettings.groupTools~=false)
  if not managed then
    for _,name in ipairs({'Party','Raid','Raid40'}) do
      local key='ElvUF_'..name..'Mover'
      if not exists or not db.movers[key] then
        db.movers[key]=name=='Party' and 'BOTTOMLEFT,ElvUIParent,BOTTOM,-392,380'
          or 'BOTTOMLEFT,ElvUIParent,BOTTOMLEFT,132,380'
      end
    end
    local styles=db.reboundFrameStyle or {}
    if not exists or not db.movers.ElvUF_PlayerMover or not (styles.player and styles.player.moved) then
      db.movers.ElvUF_PlayerMover='BOTTOM,ElvUIParent,BOTTOM,-250,280'
    end
    if not exists or not db.movers.ElvUF_TargetMover or not (styles.target and styles.target.moved) then
      db.movers.ElvUF_TargetMover='BOTTOM,ElvUIParent,BOTTOM,250,280'
    end
    db.movers.ElvUF_PetMover='BOTTOM,ElvUIParent,BOTTOM,-250,242'
    db.movers.ElvUF_TargetTargetMover='BOTTOM,ElvUIParent,BOTTOM,250,218'
    db.movers.ElvUF_FocusMover='BOTTOM,ElvUIParent,BOTTOM,250,410'
    -- Cast bars follow their owning frame instead of retaining old centre movers.
    for _,unit in ipairs({'Player','Target','Focus'}) do
      db.movers['ElvUF_'..unit..'CastbarMover']='BOTTOMLEFT,ElvUF_'..unit..',TOPLEFT,0,8'
    end
    for _,unit in ipairs({'Target','Focus'}) do
      db.movers['ElvUF_'..unit..'CastbarMover']='TOPLEFT,ElvUF_'..unit..',BOTTOMLEFT,0,-6'
    end
    db.movers.ElvUF_PlayerCastbarMover='BOTTOMLEFT,ElvUF_Player,TOPLEFT,0,28'
    db.movers.ElvUF_PetCastbarMover='TOPLEFT,ElvUF_Pet,BOTTOMLEFT,0,-8'
  end
  local player=db.unitframe and db.unitframe.units and db.unitframe.units.player
  if player and player.classbar then
    if not db.reboundResourceOriginal then db.reboundResourceOriginal=copy(player.classbar) end
    player.classbar.detachFromFrame=false
    player.classbar.enable=db.reboundResourceOriginal.enable and not hasClassResourceAura() or false
  end
  local utility=db.actionbar.bar6
  utility.enabled=false; utility.showGrid=false
  for slot=13,24 do if GetActionInfo(slot) then utility.enabled=true; break end end
  if not db.reboundUtilityConfigured then
    utility.buttons=12; utility.buttonsPerRow=2; utility.buttonsize=32; utility.buttonspacing=3
    utility.mouseover=false; utility.alpha=1; utility.inheritGlobalFade=false
    utility.visibility='[petbattle] hide; show'
    db.movers.ElvAB_6='RIGHT,ElvUIParent,RIGHT,-8,-80'
    db.reboundUtilityConfigured=true
  end
  utility.buttonsize=32; utility.buttonspacing=3
  if plan.workspace then utility.paging={} end
  -- Reapply functional visibility even on profiles configured by older versions.
  -- Combat hiding is per preparation button, never the whole mixed Utility bar.
  utility.buttons=12;utility.mouseover=false;utility.inheritGlobalFade=false;utility.alpha=1
  utility.visibility='[petbattle] hide; show'
  if plan.roleLayout or plan.workspace then
    utility.buttonsPerRow=4;utility.buttonsize=28;utility.alpha=.9;utility.backdrop=false
    db.movers.ElvAB_6='BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-18,220'
  end
  -- Pet commands need their own lane even when all five fixed rows are used.
  -- Main rows end at 212 (+frame padding); WA resources start at 280.
  local pet=db.actionbar.barPet or {}
  db.actionbar.barPet=pet
  pet.enabled=true; pet.buttons=10; pet.buttonsPerRow=10
  pet.point='BOTTOMLEFT'; pet.buttonsize=24; pet.buttonspacing=3
  pet.widthMult=1; pet.heightMult=1; pet.backdrop=false
  pet.mouseover=false; pet.alpha=1; pet.inheritGlobalFade=false
  pet.visibility='[petbattle] hide;[pet,novehicleui,nooverridebar,nopossessbar] show;hide'
  db.movers.PetAB='BOTTOM,ElvUIParent,BOTTOM,0,230'
  local stance=db.actionbar.stanceBar
  stance.enabled=true; stance.mouseover=false; stance.alpha=1; stance.inheritGlobalFade=false
  stance.visibility='[petbattle] hide; show'
  if not db.reboundStanceConfigured then
    stance.buttonsize=24; stance.buttonspacing=2; stance.buttonsPerRow=10
    db.movers.ShiftAB='BOTTOM,ElvUIParent,BOTTOM,-260,28'
    db.reboundStanceConfigured=true
  end
  if personal then
    db.unitframe=personal.unitframe; db.general=personal.general; db.auras=personal.auras
    db.actionbar.barPet=personal.pet
    for key in pairs(db.movers) do
      if not key:match('^ElvAB_') then db.movers[key]=personal.movers[key] end
    end
    for key,value in pairs(personal.movers) do
      if not key:match('^ElvAB_') then db.movers[key]=value end
    end
  end
  if managed then
    local spec=GetSpecialization()
    local role=spec and select(5,GetSpecializationInfo(spec)) or 'DAMAGER'
    ReboundGroupTools:Style(db,role,true)
  end
  E:UpdateAll(true)
  api:SyncElvAuras()
end
local function encode(value)
  if type(value)~='table' then return string.format('%q',tostring(value)) end
  local keys={}; for key in pairs(value) do keys[#keys+1]=key end
  table.sort(keys,function(a,b) return tostring(a)<tostring(b) end)
  local parts={}; for _,key in ipairs(keys) do parts[#parts+1]=encode(key)..'='..encode(value[key]) end
  return '{'..table.concat(parts,',')..'}'
end
function api:ManagedBindings()
  local result={}
  for _,row in ipairs(self:Collect()) do
    local command=GetBindingAction(row.key) or ''
    for bar,prefix in ipairs(commands) do
      local index=tonumber(command:match('^'..prefix..'(%d+)$'))
      local slot=index and (pages[bar]-1)*12+index
      local owned=slot and (state().managedSlots or {})[slot]
      if owned and row.kind==owned.kind and
        (row.kind=='macro' and row.name==owned.name and (norm(row.body)==norm(owned.body) or adaptiveBody(row.name,row.body) and adaptiveBody(owned.name,owned.body)) or row.kind~='macro' and row.id==owned.id) then result[row.key]=command end
    end
  end
  return result
end
function api:ImportRows(imported,cleared)
  local replaced={}; for _,row in ipairs(imported) do replaced[row.key]=true end
  for key in pairs(cleared or {}) do replaced[key]=true end
  local rows={}
  for _,row in ipairs(self:Collect()) do if not replaced[row.key] then rows[#rows+1]=row end end
  for _,row in ipairs(imported) do
    local command=row.macro and ('MACRO '..row.macro) or row.itemId and ('ITEM item:'..row.itemId) or row.id and ('SPELL '..row.name)
    if command then local action=resolve(command); action.key=row.key; rows[#rows+1]=action end
  end
  table.sort(rows,function(a,b) return a.key<b.key end)
  return rows
end
function api:Preview(imported,cleared)
  if not ReboundBars then engine() end
  local plan=self:Plan(imported and self:ImportRows(imported,cleared) or nil)
  local account,character=GetNumMacros()
  local lines={'NATIVE LAYOUT PREVIEW — no bindings, bars or macros changed.',
    plan.freshKeys and 'START FRESH - clear action shortcuts and fill gaps. Existing buttons stay in place.' or plan.workspace and 'ADD MISSING: existing slots, keys and layout are preserved. Only unbound empty slots receive new actions.' or '',
    plan.workspace and 'Combat actions: central bars. Mounts, professions and Utility: side bars. Pet and stance actions retain their own bars.' or plan.roleLayout and 'Key layout: Normal, Shift, Alt, Ctrl; fixed physical columns. Utility stays in its corner; preparation buttons hide in combat. Talent alternatives share one conditional macro; passive choices do not cast.' or 'Legacy keyboard layout.',
    plan.workspace and 'Talent spells may become conditional macros IN THEIR CURRENT SLOT. Personal macros and duplicates are retained. No changes when nothing is missing.' or 'Only assigned rows are shown (32px buttons). Obsolete unbound primary slots are backed up and cleared; Bar 6 utilities are retained.',
    plan.workspace and 'If a direct spell or item fails verification in an empty slot, Rebound may create a fallback macro.' or '',
    plan.workspace and 'Existing bar positions, unit frames and visibility settings are retained. Hidden existing actions are reported, not moved.' or 'Unit frames keep their positions. Action bars are shown after applying.',
    'Targeting: '..((not ReboundSettings or ReboundSettings.nativeMouseover~=false) and 'classified spells use mouseover' or 'original spell targeting'),
    'New macros: '..#plan.macros..'. Used account: '..account..'/'..(MAX_ACCOUNT_MACROS or 120)..'; character: '..character..'/'..(MAX_CHARACTER_MACROS or 18)..'.',
    'Generated macros remain after restore. Custom macros are never rewritten. F8 visibility changes wait until combat ends.'}
  local resetKeys={}
  if plan.freshKeys then
    for key in pairs(plan.clearKeys)do resetKeys[#resetKeys+1]=key end
    table.sort(resetKeys)
    lines[#lines+1]='KEEP plain 1-0, - and =. Modified shortcuts such as Shift+1 can be cleared.'
    for _,entry in ipairs(plan.restoreNumbers)do
      lines[#lines+1]='RESTORE '..entry.key..' -> '..entry.command
    end
    lines[#lines+1]=(plan.backup.set==1 and 'ACCOUNT-WIDE (affects other characters)' or 'CHARACTER-SPECIFIC')..' - all specs. Undo reset restores the previous layout.'
    lines[#lines+1]='CLEAR '..#resetKeys..' SHORTCUTS - bars 1-6 and direct actions represented on these bars'
    for _,key in ipairs(resetKeys)do lines[#lines+1]=key..'  ->  '..plan.backup.keys[key] end
    lines[#lines+1]='ADD OR UPGRADE '..#plan.rows..' BUTTONS'
  end
  for _,row in ipairs(plan.rows) do
    lines[#lines+1]=row.key..(plan.roleLayout and ' ['..row.role..']' or '')..' -> bar '..row.bar..', slot '..row.slot..': '..(row.name or tostring(row.id))
    if row.body then lines[#lines+1]=row.body end
  end
  for _,macro in ipairs(plan.macros) do
    lines[#lines+1]='CREATE '..macro.name..' ('..(macro.perCharacter and 'character' or 'account')..'): '..macro.body
  end
  return {text=table.concat(lines,'\n'),resetCount=#resetKeys,signature=encode({plan=plan,profile=captureProfile(),account=account,character=character,native=state().native,extras=state().extraKeys,mouseover=not ReboundSettings or ReboundSettings.nativeMouseover~=false})}
end
function api:ValidatePreview(review,imported,cleared)
  if not review or self:Preview(imported,cleared).signature~=review.signature then error('Native layout changed. Preview again before applying.') end
end
function api:Setup(onPrepared,review)
  if ReboundLoadouts and ReboundLoadouts:IsBusy() then error('Wait for the current set switch.') end
  if not ReboundBars then engine() end
  if review then self:ValidatePreview(review) end
  if state().recovery then error('An incomplete recovery is pending. Use Restore native layout before setting up again.') end
  local plan=self:Plan()
  plan.backup.profile=captureProfile()
  plan.backup.metadata={}
  for _,key in ipairs(stateFields) do plan.backup.metadata[key]=copy(state()[key]) end
  plan.backup.firstBackup=copy(state().nativeBackup)
  plan.backup.labels=ReboundSettings and ReboundSettings.showBindingLabels
  if not plan.utilityOnly then plan.backup.keys.F8=GetBindingAction('F8') or '' end
  if onPrepared then onPrepared(copy(plan.backup)) end
  -- Preflight completes before creating any macro or replacing any action.
  for _,macro in ipairs(plan.macros) do
    local id=CreateMacro(macro.name,macro.icon or 'INV_Misc_QuestionMark',macro.body,macro.perCharacter)
    if not id or not ReboundCustomMacros:Check(macro.name,macro.body) then error('Macro creation failed: '..macro.name..'. No bars changed; created macros retained.') end
  end
  -- Unlearned spells cannot resolve #showtooltip yet; retain their actual icon.
  for _,row in ipairs(plan.rows) do
    local spellID=generatedSpell(row)
    if spellID and not row.name:match('^RB_T') then
      local name,_,icon=GetSpellInfo(self:EffectiveSpell(spellID))
      if name and icon then
        local id=ReboundCustomMacros:Check(row.name,row.body)
        if id then EditMacro(id,nil,icon,nil) end
      end
    end
  end
  local saved=state()
  saved.recovery=plan.backup
  if plan.workspace then
    local ok,err=pcall(function()
      for _,row in ipairs(plan.rows)do put(row.slot,row,not plan.backup.slots[row.slot].kind) end
      if plan.utilitySource then
        local slot=12+plan.utilitySource
        put(slot,{})
        if GetActionInfo(slot) then error('Could not clear Utility button '..plan.utilitySource) end
      end
      self:WorkspacePresentation(plan)
      if plan.freshKeys and (next(plan.clearKeys) or #plan.restoreNumbers>0) then
        for key in pairs(plan.clearKeys)do
          if not SetBinding(key) or (GetBindingAction(key) or '')~='' then error('Cannot clear '..key) end
        end
        for _,entry in ipairs(plan.restoreNumbers)do
          if (GetBindingAction(entry.key) or '')~='' or not SetBinding(entry.key,entry.command) or GetBindingAction(entry.key)~=entry.command then
            error('Cannot restore '..entry.key)
          end
        end
        if SaveBindings(plan.backup.set)==false then error('Could not save action shortcuts.') end
      end
    end)
    if not ok then
      local restored,why=pcall(self.RestoreSnapshot,self,plan.backup)
      if restored then saved.recovery=nil end
      error(tostring(err)..(restored and ' Previous layout restored.' or ' Recovery retained: '..tostring(why)))
    end
    saved.recovery=nil
    -- Retain ownership/presentation metadata; do not claim existing personal slots.
    saved.managedSlots=saved.managedSlots or {}
    for _,row in ipairs(plan.rows)do saved.managedSlots[row.slot]=action(row.slot) end
    if plan.utilityOnly then
      saved.nativeBars=saved.nativeBars or {};saved.nativeBars[6]=12
      saved.preparationButtons=saved.preparationButtons or {}
      saved.workspaceSideChoices=saved.workspaceSideChoices or {}
      if plan.utilitySource then
        saved.managedSlots[12+plan.utilitySource]=nil
        saved.workspaceSideChoices[plan.utilitySource]=nil
        saved.preparationButtons[plan.utilitySource]=nil
      end
      for _,row in ipairs(plan.rows) do
        local actual=self:ReadWorkspaceAction(row.slot)
        saved.workspaceSideChoices[row.workspaceButton]=self:WorkspaceActionKey(actual)
        saved.preparationButtons[row.workspaceButton]=ReboundActionSlots:Role(ReboundActionSlots:Spec(),actual)=='preparation' or nil
      end
      self:Refresh()
    end
    local original=saved.nativeBackup
    if original and original.owner==plan.backup.owner and original.spec==plan.backup.spec and original.set==plan.backup.set then
      for slot,row in pairs(plan.backup.slots)do if original.slots[slot]==nil then original.slots[slot]=row end end
    else saved.nativeBackup=plan.backup end
    if plan.utilityOnly then return end
    if plan.freshKeys then print('Rebound: action keys reset. Use Bind on bars to assign new keys.');return end
    print('Rebound: '..#plan.rows..' additions / same-slot talent upgrades. Existing keys and layout preserved.')
    return
  end
  local ok,err=pcall(function()
    for key in pairs(plan.clearKeys) do if not SetBinding(key) then error('Cannot clear obsolete key '..key) end end
    for slot in pairs(plan.clear) do put(slot,{}) end
    for _,row in ipairs(plan.rows) do
      put(row.slot,row)
      if not row.clickOnly and not SetBinding(row.key,row.command) then error('Cannot assign '..row.key) end
      for _,key in ipairs(row.liveKeys or {}) do if not SetBinding(key,row.command) then error('Cannot retain '..key) end end
    end
    for key,command in pairs(plan.emptyKeys) do if not SetBinding(key,command) then error('Cannot reserve empty key '..key) end end
    if plan.workspace then self:ClearKeyColumns();saved.roleLayout=false end
    profile(plan,onPrepared~=nil and self:IsActive())
    if GetBindingAction('F8')~='REBOUND_TOGGLE_GUIDE' then
      saved.previousF8=GetBindingAction('F8') or ''
      if not SetBinding('F8','REBOUND_TOGGLE_GUIDE') then error('Cannot assign F8.') end
    end
    if SaveBindings(plan.backup.set)==false then error('Could not save native bindings.') end
  end)
  if not ok then
    local restored,restoreError=pcall(self.RestoreSnapshot,self,plan.backup)
    if restored then saved.recovery=nil end
    error(tostring(err)..(restored and ' Previous slots, keys and profile restored.' or ' Recovery retained; use Restore native layout to retry: '..tostring(restoreError)))
  end
  saved.recovery=nil
  -- Preserve the first snapshot, extending it when a later import uses more slots/keys.
  local original=saved.nativeBackup
  if original and original.owner==plan.backup.owner and original.spec==plan.backup.spec and original.set==plan.backup.set then
    for slot,row in pairs(plan.backup.slots) do if original.slots[slot]==nil then original.slots[slot]=row end end
    for key,command in pairs(plan.backup.keys) do if original.keys[key]==nil then original.keys[key]=command end end
  else saved.nativeBackup=plan.backup end
  saved.workspaceUtilityOverflow=plan.utilityOverflow==true
  saved.workspace=plan.workspace
  saved.emptyKeys=copy(plan.emptyKeys)
  saved.utilitySpells=copy(plan.utilitySpells)
  saved.extraKeys=plan.extraKeys
  saved.fixedPositions=plan.fixedPositions
  saved.roleLayout=plan.roleLayout;saved.roleSlots=copy(plan.roleSlots);saved.preparationButtons=copy(plan.preparationButtons)
  saved.managedSlots={}
  for _,row in ipairs(plan.rows) do saved.managedSlots[row.slot]=action(row.slot) end
  saved.utilityBar=true; saved.nativeBars=plan.bars; saved.visible=true; saved.native=true
  if ReboundSettings then ReboundSettings.showBindingLabels=false end
  if ReboundBindingLabels then ReboundBindingLabels:SetEnabled(false) end
  self:Refresh()
  print('Rebound: action bars ready. Toggle with '..(GetBindingKey('REBOUND_TOGGLE_GUIDE') or '/rbguide'))
end
-- Only classify exact generated spell macros; arbitrary burst/pet macros may
-- still do useful work when their displayed spell is unavailable.
function api:IsUnlearned(slot)
  local kind,id=GetActionInfo(slot)
  if kind=='macro' then
    local name,_,body=GetMacroInfo(id)
    if name and name:match('^RB_T%d+R5$') and adaptiveBody(name,body) then
      local macro=warlockTier(ReboundActionSlots:Spec())
      if macro and macro.name==name and not ReboundActionSlots:Representative(macro.group) then return false end
    end
    id=generatedSpell({kind='macro',name=name,body=body})
    if not id then return false end
    local spell=GetSpellInfo(id)
    if not spell then return false end
  elseif kind~='spell' then return false end
  return id and not learned(self:EffectiveSpell(id)) or false
end
function api:RefreshAdaptiveMacros()
  if self.refreshingAdaptive or InCombatLockdown() then return end
  local spec=GetSpecialization and GetSpecialization()
  local specID=spec and GetSpecializationInfo and GetSpecializationInfo(spec)
  local warlock=specID==265 or specID==266 or specID==267
  if not warlock and specID~=256 and specID~=258 then return end
  self.refreshingAdaptive=true
  local ok,err=pcall(function()
    if warlock then
      if not state().native or not ReboundActionSlots then return end
      local name='RB_T'..specID..'R5'
      local index=GetMacroIndexByName(name)
      if not index or index<=0 then return end
      local _,_,old=GetMacroInfo(index)
      local macro=warlockTier(specID)
      if macro and macro.previous and norm(old)==macro.previous then
        EditMacro(index,nil,nil,macro.body)
      end
      return
    end
    for _,name in ipairs({'RB_M186263','RB_S186263'}) do
      local index=GetMacroIndexByName(name)
      if index and index>0 then
        local _,_,old=GetMacroInfo(index)
        local owned,mouseover=adaptiveBody(name,old)
        if owned then
          local id=self:EffectiveSpell(186263)
          local spell,_,icon=GetSpellInfo(id)
          local body=mouseover and self:SpellMacroBody(186263,true,id) or spell and '#showtooltip '..spell..'\n/cast '..spell
          if body and norm(old)~=body then EditMacro(index,nil,icon,body) end
        end
      end
    end
  end)
  self.refreshingAdaptive=false
  if not ok then print('Rebound: macro refresh deferred: '..tostring(err)) end
end
local markers={}
function api:RefreshAvailability()
  if ReboundBars then return end
  local E=ElvUI and ElvUI[1]
  local active=state().native and E and E.data and hasLayout(E)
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
-- Only presentation changes: action slots and their bindings never move.
function api:ClearKeyColumns()
 for button,original in pairs(self.columnButtons or {}) do
  button:SetAlpha(original.alpha);button:EnableMouse(original.mouse)
 end
 self.columnButtons={}
end
function api:KeyColumns()
 local saved=state();local keep,cells={},{}
 for bar=2,5 do if (saved.nativeBars or {})[bar] then
  cells[bar]={}
  for index=1,12 do
   local command=commands[bar]..index;local bound=false
   for _,key in ipairs({GetBindingKey(command)}) do if GetBindingAction(key,true)==command then bound=true end end
   local used=GetActionInfo((pages[bar]-1)*12+index)~=nil or bound
   cells[bar][index]=used;if used then keep[index]=true end
  end
 end end
 local columns={};for index=1,12 do if keep[index] then columns[#columns+1]=index end end
 return columns,cells
end
function api:RefreshEmptyHotkeys()
  if ReboundBars then return end
 local saved=state();local E=ElvUI and ElvUI[1]
 if not saved.native or not E or not E.data or not hasLayout(E) then return end
 for bar=2,5 do if (saved.nativeBars or {})[bar] then
  for index=1,12 do
   if not GetActionInfo((pages[bar]-1)*12+index) then
    local b=_G['ElvUI_Bar'..bar..'Button'..index];local hotkey=b and b.HotKey
    if hotkey and type(hotkey)~='function' then
     local command=commands[bar]..index;local active
     for _,key in ipairs({GetBindingKey(command)}) do if GetBindingAction(key,true)==command then active=key;break end end
     if active then
      hotkey:SetText(active:gsub('SHIFT%-','S-'):gsub('CTRL%-','C-'):gsub('ALT%-','A-'));hotkey:Show()
     else hotkey:Hide() end
    end
   end
  end
 end end
end
function api:CompactKeyColumns()
 if InCombatLockdown() then return end
 local saved=state();local E=ElvUI and ElvUI[1]
 if not saved.native or not saved.roleLayout or not E or not E.data or E.data:GetCurrentProfile()~='Rebound' then self:ClearKeyColumns();return end
 local columns,cells=self:KeyColumns();local positions={};for x,index in ipairs(columns) do positions[index]=x-1 end
 self.columnButtons=self.columnButtons or {}
 for bar,used in pairs(cells) do
  local frame=_G['ElvUI_Bar'..bar];local config=E.data.profile.actionbar['bar'..bar]
  if frame then
   local size,spacing=config.buttonsize or 32,config.buttonspacing or 3
   if E.Scale then size=E:Scale(size);spacing=E:Scale(spacing) end
   for index=1,12 do
    local button=_G['ElvUI_Bar'..bar..'Button'..index]
    if button and button.ClearAllPoints and button.SetPoint and button.EnableMouse then
     if not self.columnButtons[button] then
      local alpha=button.GetAlpha and button:GetAlpha();local mouse=button.IsMouseEnabled and button:IsMouseEnabled()
      self.columnButtons[button]={alpha=type(alpha)=='number' and alpha or 1,mouse=mouse~=false}
     end
     button:SetAlpha(used[index] and 1 or 0);button:EnableMouse(used[index]==true)
     if positions[index] then button:ClearAllPoints();button:SetPoint('BOTTOMLEFT',frame,'BOTTOMLEFT',positions[index]*(size+spacing),0) end
    end
   end
   if frame.SetWidth then frame:SetWidth(math.max(1,#columns*(size+spacing)-spacing)) end
  end
 end
 if not self.columnHook and E.GetModule and hooksecurefunc then
  local AB=E:GetModule('ActionBars',true)
  if AB and AB.PositionAndSizeBar then
   self.columnHook=true;hooksecurefunc(AB,'PositionAndSizeBar',function()self:CompactKeyColumns()end)
  end
 end
end
function api:Refresh()
  self:RefreshAdaptiveMacros()
  if ReboundBars then return end
  local saved=state()
  self:RefreshAvailability()
  self:RefreshEmptyHotkeys()
  if not InCombatLockdown() then self:ClearPreparationDrivers() end
  for _,label in pairs(self.emptyLabels or {}) do label:Hide() end
  if not saved.native or not ElvUI or not ElvUI[1].data or not hasLayout(ElvUI[1]) then if not InCombatLockdown() then self:ClearKeyColumns() end;return end
  if InCombatLockdown() then return end
  self:CompactKeyColumns()
  local hidePreparation=not self:PveProfile() and (saved.roleLayout or saved.workspace)
  for index in pairs(hidePreparation and saved.preparationButtons or {}) do
    local button=_G['ElvUI_Bar6Button'..index]
    if button then RegisterStateDriver(button,'visibility','[petbattle][combat] hide; show');self.preparationDrivers[index]=button end
  end
  for bar in pairs(saved.nativeBars or {}) do
    local frame=_G['ElvUI_Bar'..bar]
    if frame then
      frame:SetAlpha(ElvUI[1].data.profile.actionbar['bar'..bar].alpha or 1)
      RegisterStateDriver(frame,'visibility',bar~=6 and saved.visible==false and 'hide' or ElvUI[1].data.profile.actionbar['bar'..bar].visibility or '[petbattle] hide; show')
    end
  end
end
local function runBarToggle()
  if InCombatLockdown() then print('Rebound: leave combat to toggle bars.');return end
  ReboundBars:Set(not state().standalone)
end
function api:Toggle()
  if ReboundBars then return runBarToggle() end
  if not state().native then print('Rebound: use /rb > Learning UI to place actions on native ElvUI bars.'); return end
  state().visible=not state().visible
  if InCombatLockdown() then print('Rebound: bar visibility change queued until combat ends.') end
  self:Refresh()
end
function api:Restore()
  if ReboundLoadouts and ReboundLoadouts:IsBusy() then error('Wait for the current set switch.') end
  if InCombatLockdown() or GetCursorInfo() then error('Leave combat and clear the cursor first.') end
  local saved=state(); local backup=saved.recovery or saved.nativeBackup
  if not backup then error('No native-bar backup.') end
  if backup.set~=GetCurrentBindingSet() or backup.spec~=GetSpecialization() or backup.owner~=UnitName('player')..'-'..GetRealmName() then error('Return to the original character, spec and binding set first.') end
  local recovering=saved.recovery~=nil
  local previousProfile,previousF8=saved.previousProfile,saved.previousF8
  self:RestoreSnapshot(backup)
  if not backup.profile then -- migrate old recoverable snapshots without discarding them
    if previousProfile and not ReboundBars then engine().data:SetProfile(previousProfile);self:SyncElvAuras() end
    if previousF8 and GetBindingAction('F8')=='REBOUND_TOGGLE_GUIDE' then
      if not SetBinding('F8',previousF8~='' and previousF8 or nil) then error('Could not restore F8.') end
      if SaveBindings(backup.set)==false then error('Could not save restored bindings.') end
    end
  end
  if recovering then saved.recovery=nil
  else saved.native=false; saved.nativeBackup=nil; saved.managedSlots=nil; saved.previousF8=nil end
  self:RefreshAvailability()
  print('Rebound: previous slots and bindings restored. Generated macros retained.')
end
local function run(fn) local ok,err=pcall(fn,api); if not ok then print('Rebound: '..tostring(err)) end end
SLASH_REBOUNDUI1='/reboundui'
SlashCmdList.REBOUNDUI=function(message)
  if message and message:match('^%s*restore%s*$') then run(api.Restore)
  elseif api.OpenPreview then api.OpenPreview()
  else print('Rebound: open /rb and choose Learning UI to preview.') end
end
SLASH_REBOUNDGUIDE1='/rbguide'
SlashCmdList.REBOUNDGUIDE=function() api:Toggle() end
-- ElvUI stores its Auras switches in the character's private DB, outside
-- the copied presentation profile. Keep the prior switches across spec swaps.
local auraPending=false
local auraDatabase
function api:SyncElvAuras()
  if ReboundBars then return end
  if InCombatLockdown() then auraPending=true;return end
  local E=ElvUI and ElvUI[1]
  local options=E and E.private and E.private.auras
  if not E or not E.initialized or not E.data or not options then return end
  auraPending=false
  if auraDatabase~=E.data and E.data.RegisterCallback then
    auraDatabase=E.data
    E.data.RegisterCallback(self,'OnProfileChanged',function() auraPending=true end)
  end
  local prior=ReboundGuideState and ReboundGuideState.elvAuraBackup
  if not hasLayout(E) then
    if not prior then return end
    local changed=false
    for key,original in pairs(prior) do
      if options[key]==true then options[key]=original;changed=true end
    end
    ReboundGuideState.elvAuraBackup=nil
    if changed and E.StaticPopup_Show then E:StaticPopup_Show('PRIVATE_RL') end
    return
  end
  if options.enable and options.disableBlizzard then return end
  local start=not options.enable
  state() -- finish legacy migration before writing account-independent metadata
  prior=prior or {}
  ReboundGuideState.elvAuraBackup=prior
  for _,key in ipairs({'enable','disableBlizzard'}) do
    if options[key]==false then prior[key]=false;options[key]=true end
  end
  -- The installed Legion module exits early when disabled at login. Run
  -- its own initializer once, never recreate its secure headers or movers.
  if start and not ElvUIPlayerBuffs and not ElvUIPlayerDebuffs and not BuffsMover and not DebuffsMover then
    local module=E.GetModule and E:GetModule('Auras',true)
    if module and module.Initialize then
      local ok,err=pcall(module.Initialize,module)
      if not ok then print('Rebound: ElvUI Auras initialization failed: '..tostring(err)) end
      if ok and ElvUIPlayerBuffs and ElvUIPlayerDebuffs then return end
    end
  end
  if E.StaticPopup_Show then E:StaticPopup_Show('PRIVATE_RL') end
end
-- Only touch the runtime oUF palette while the PvE preset is active.
-- ElvUI rebuilds this table in UpdateColors before refreshing individual units.
local accents={WARLOCK={.54,.60,1},DEMONHUNTER={.90,.29,.70}}
local tinted={}
function api:HudPalette()
  for token,entry in pairs(tinted) do
    if entry.colors[token]==entry.applied then entry.colors[token]=entry.before end
    tinted[token]=nil
  end
  if not self:PveProfile() or not RAID_CLASS_COLORS then return end
  local colors=ElvUF_Player and ElvUF_Player.colors and ElvUF_Player.colors.class
  if not colors or colors==RAID_CLASS_COLORS then return end
  for token,c in pairs(RAID_CLASS_COLORS) do
    local a=accents[token]
    local applied=a and {a[1],a[2],a[3]} or {c.r*.9+.04,c.g*.9+.04,c.b*.9+.04}
    tinted[token]={colors=colors,before=colors[token],applied=applied}
    colors[token]=applied
  end
end
local function installPalette(E)
  if api.paletteHook or not hooksecurefunc or not E or not E.GetModule then return end
  local uf=E:GetModule('UnitFrames',true)
  if not uf or not uf.UpdateColors then return end
  api.paletteHook=true
  hooksecurefunc(uf,'UpdateColors',function() api:HudPalette() end)
  if api:PveProfile() and uf.Update_AllFrames then uf:Update_AllFrames() end
end
local events=CreateFrame('Frame')
events:RegisterEvent('UI_SCALE_CHANGED');events:RegisterEvent('DISPLAY_SIZE_CHANGED')
events:RegisterEvent('UPDATE_BINDINGS');events:RegisterEvent('PLAYER_ENTERING_WORLD'); events:RegisterEvent('PLAYER_REGEN_ENABLED')
for _,event in ipairs({'SPELLS_CHANGED','LEARNED_SPELL_IN_TAB','PLAYER_LEVEL_UP','PLAYER_SPECIALIZATION_CHANGED','ACTIONBAR_SLOT_CHANGED','UPDATE_MACROS'}) do events:RegisterEvent(event) end
events:SetScript('OnEvent',function(_,event)
  if event=='PLAYER_ENTERING_WORLD' or event=='PLAYER_REGEN_ENABLED' then ReboundPlater:UpgradeVisibility() end
  if ReboundBars then api:Refresh();return end
  if (event=='PLAYER_ENTERING_WORLD' or event=='PLAYER_REGEN_ENABLED' or event=='UI_SCALE_CHANGED' or event=='DISPLAY_SIZE_CHANGED') and not InCombatLockdown() then
    local E=ElvUI and ElvUI[1]
    installPalette(E)
    if E and E.data and isCompact(E) then
      local db=E.data.profile
      local changed=api:RepairCompactAuras(db)
      if db.reboundHudRevision==2 then
        if api:CompactGrid(db) then changed=true end
        if api:CombatUtility(db,true) then changed=true end
        if api:RepairPveFrames(db) then changed=true end
        if api:AlignPveFrames(db,UIParent:GetHeight()) then changed=true end
        for _,name in ipairs({'player','target'}) do
          local u=db.unitframe.units[name]
          local prior=name=='player' and '[health:current-percent]' or '[health:percent]'
          if u and u.health and u.health.text_format==prior then
            u.health.text_format='[health:current] - [health:percent-nostatus]'
            if name=='target' then
              u.health.position='BOTTOMRIGHT';u.health.yOffset=1
              if u.name then u.name.position='TOPLEFT';u.name.yOffset=-1 end
            end
            changed=true
          end
        end
      end
      if changed then E:UpdateAll(true) end
    end
  end
  if event=='PLAYER_ENTERING_WORLD' or event=='PLAYER_REGEN_ENABLED' and auraPending then api:SyncElvAuras() end
  api:Refresh();api:RefreshResources()
end)
local resourceElapsed,hotkeyElapsed=0,0
-- Imports/deletions in WA do not emit a standard WoW event.
-- Fade only our compact action bars. Keep state drivers and button bindings intact.
local faded={}
function api:PveProfile()
  if ReboundBars then return end
  local E=ElvUI and ElvUI[1]
  local db=E and E.data and E.data.profile
  if db and db.reboundHudRevision==2 and db.reboundPve and isCompact(E) then return db end
end
function api:HudOption(field)
  local db=self:PveProfile()
  if not db or InCombatLockdown() then error('Apply PvE HUD outside combat first.') end
  if field=='reboundShowSpare' then
    self:CompactGrid(db)
    if not db.reboundSpareBar then error('Apply PvE HUD first.') end
  end
  db[field]=not db[field]
  if field=='reboundIcons' then
    for _,name in ipairs({'player','target'}) do db.unitframe.units[name].portrait.enable=db[field] end
    ElvUI[1]:UpdateAll(true)
  elseif field=='reboundShowSpare' then
    local spare=db.actionbar['bar'..db.reboundSpareBar]
    spare.enabled=true
    spare.visibility=db[field] and '[petbattle] hide; show' or 'hide'
    ElvUI[1]:UpdateAll(true)
    self:Refresh()
  end
  return db[field]
end
function api:UpdateHudBars(db)
  if not db then
    for frame,saved in pairs(faded) do
      if frame:GetAlpha()==saved.last then frame:SetAlpha(saved.before) end
      faded[frame]=nil
    end
    return
  end
  local full=db.reboundLearning or (ElvUI_KeyBinder and ElvUI_KeyBinder.active) or (KeyBindingFrame and KeyBindingFrame:IsShown())
    or (ReboundNativeWorkspaceFrame and ReboundNativeWorkspaceFrame:IsShown())
    or (UnitHasVehicleUI and UnitHasVehicleUI('player'))
    or (HasOverrideActionBar and HasOverrideActionBar())
  local alpha=full and 1 or InCombatLockdown() and .72 or .90
  for i=1,5 do
    local f=_G['ElvUI_Bar'..i]
    if f and f.GetAlpha and f.IsMouseOver then
      local v=f:IsMouseOver() and 1 or alpha
      local current=f:GetAlpha()
      if not faded[f] then faded[f]={before=current} end
      if math.abs(current-v)>.001 then f:SetAlpha(v) end
      faded[f].last=f:GetAlpha()
    end
  end
end
local fadeElapsed,previewOpen=0,false
events:SetScript('OnUpdate',function(_,elapsed)
  fadeElapsed=fadeElapsed+elapsed
  if fadeElapsed>=.1 then fadeElapsed=0;api:UpdateHudBars(api:PveProfile()) end
  hotkeyElapsed=hotkeyElapsed+elapsed
  if hotkeyElapsed>=.25 then
    hotkeyElapsed=0;api:RefreshEmptyHotkeys()
    if ReboundAuras and ReboundAuras.LegacyTick then ReboundAuras:LegacyTick() end
    -- The WA options editor can rebuild the group's grow function when
    -- selecting or editing displays. Rebind it promptly, including on close.
    if ReboundBars and ReboundAuraTemplates and ReboundAuraTemplates.SyncHud then
      local open=WeakAuras and WeakAuras.IsOptionsOpen and WeakAuras.IsOptionsOpen()
      if open or previewOpen then ReboundAuraTemplates:SyncHud(nil) end
      previewOpen=open
    end
  end
  if auraPending and not InCombatLockdown() and ElvUI and ElvUI[1].initialized then api:SyncElvAuras() end
  resourceElapsed=resourceElapsed+elapsed
  if resourceElapsed>=2 then resourceElapsed=0; api:RefreshResources()
    if not previewOpen and ReboundAuraTemplates and ReboundAuraTemplates.SyncHud then
      ReboundAuraTemplates:SyncHud(api:PveProfile())
    end end
end)

function api:DescribeWorkspaceAction(row)
 if not row then return end
 if row.kind=='spell' then row.name=GetSpellInfo(row.id)
 elseif row.kind=='item' then row.name=GetItemInfo(row.id)
 elseif row.kind=='summonmount' and C_MountJournal and C_MountJournal.GetMountInfoByID then row.name=C_MountJournal.GetMountInfoByID(row.id)
 elseif row.kind=='flyout' and GetFlyoutInfo then row.name=GetFlyoutInfo(row.id) end
 return row
end
function api:ReadWorkspaceAction(slot)return self:DescribeWorkspaceAction(action(slot))end
function api:ResolveWorkspaceBinding(command)return self:DescribeWorkspaceAction(resolve(command))end
function api:CaptureWorkspace()
 if InCombatLockdown() or GetCursorInfo() then error('Leave combat and clear the cursor first.') end
 local snapshot={slots={},keys=self:LiveBindingMap(),profile=captureProfile(),metadata={},firstBackup=copy(state().nativeBackup),set=GetCurrentBindingSet(),spec=GetSpecialization(),owner=UnitName('player')..'-'..GetRealmName()}
 for slot=1,72 do
  local row=action(slot)
  if row.kind=='summonmount' then validBackup(row) end
  snapshot.slots[slot]=row
 end
 for _,key in ipairs(stateFields) do snapshot.metadata[key]=copy(state()[key]) end
 return snapshot
end

function api:WorkspaceIdentity(row)
 local item=row.kind=='macro' and row.name and tonumber(row.name:match('^RB_I(%d+)$'))
 if item and norm(row.body)=='#showtooltip item:'..item..'\n/use item:'..item then return 'item:'..item end
 local id=generatedSpell(row)
 return id and ('spell:'..id) or row.kind=='macro' and ('macro:'..tostring(row.name)..':'..tostring(norm(row.body))) or tostring(row.kind)..':'..tostring(row.id)
end
