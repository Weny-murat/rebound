-- Shared restrained styling for Rebound-owned panels; never skins other addons.
ReboundUI={}
function ReboundUI:Button(b)
 -- UIPanelButtonTemplate has separate border segments, not just NormalTexture.
 -- Strip template art once; repeated styling must not hide our own backdrop.
 if b.reboundButtonSkinned~=true then
  for _,region in ipairs({b:GetRegions()}) do if region:GetObjectType()=='Texture' then region:Hide() end end
  for _,key in ipairs({'Left','Middle','Right','TopLeft','TopRight','BottomLeft','BottomRight'}) do
   local region=b[key];if region and type(region)~='function' and region.Hide then region:Hide() end
  end
  b.reboundButtonSkinned=true
 end
 if not b:GetFontString() then
  local label=b:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');label:SetPoint('CENTER');b:SetFontString(label)
 end
 b:SetDisabledTexture('')
 b:SetNormalTexture('');b:SetPushedTexture('');b:SetNormalFontObject('GameFontHighlightSmall');b:SetDisabledFontObject('GameFontDisableSmall')
 b:SetHighlightTexture('Interface/Buttons/WHITE8X8','ADD')
 local highlight=b:GetHighlightTexture();if highlight then highlight:SetVertexColor(.12,.25,.3,.25) end
 b:SetBackdrop({bgFile='Interface/AddOns/ReboundBridge/ThemeSurface',edgeFile='Interface/Buttons/WHITE8X8',edgeSize=1})
 b:SetBackdropColor(.08,.12,.15,.96);b:SetBackdropBorderColor(.25,.34,.38,1)
end
function ReboundUI:NewButton(parent)
 local b=CreateFrame('Button',nil,parent);self:Button(b)
 b:EnableMouse(true);b:RegisterForClicks('LeftButtonUp')
 b:HookScript('OnShow',function()self:MenuIcon(b,b:GetText())end);return b
end
function ReboundUI:MenuIcon(b,label)
 local icons={['Bind keys']='INV_Misc_Key_03',['Done binding']='INV_Misc_Key_03',Preview='INV_Misc_Eye_01',Apply='INV_Misc_Gear_01',Save='INV_Misc_Book_09',Generate='Spell_Holy_MagicalSentry',Utility='INV_Misc_Bag_10',['Utility bar']='INV_Misc_Bag_10',Mounts='Ability_Mount_RidingHorse',['Macro draft']='INV_Misc_Note_01',['Edit keys']='INV_Misc_Key_03',['Saved sets']='INV_Misc_Book_09'}
 if type(label)~='string' or #label<2 then return end
 local width=b:GetWidth();if type(width)=='number' and width<80 then return end
 local lower=label:lower()
 local iconName=icons[label]
 local workspaceIcons={['Start fresh']='Spell_Holy_Renew',['Undo reset']='Spell_Holy_Resurrection',['Add missing']='INV_Misc_Book_09',['Apply additions']='Spell_Holy_SealOfWisdom',['Place actions']='INV_Misc_Book_09',['Apply placement']='Spell_Holy_SealOfWisdom',['Bind on bars']='INV_Misc_Key_03',['Raid tools / ExRT']='Ability_Warrior_RallyingCry',Details='INV_Misc_Note_01',DBM='INV_Misc_PocketWatch_01',Settings='INV_Misc_Gear_01'}
 iconName=workspaceIcons[label] or iconName
 local groups={
  {'boss mods','INV_Misc_PocketWatch_01'},{'test bars','INV_Misc_PocketWatch_01'},
  {'group tools','Ability_Warrior_RallyingCry'},{'group frames','Ability_Warrior_RallyingCry'},
  {'save','INV_Misc_Book_09'},{'set','INV_Misc_Book_09'},{'load','INV_Misc_Book_09'},
  {'prev','INV_Misc_Eye_01'},{'next','Ability_Rogue_Sprint'},
  {'close','Spell_Shadow_Teleport'},{'cancel','Spell_Shadow_Teleport'},{'back','Spell_Shadow_Teleport'},{'done','Spell_Holy_SealOfWisdom'},
  {'clear','INV_Misc_Trash_01'},{'delete','INV_Misc_Trash_01'},{'reset','Spell_Holy_Renew'},{'restore','Spell_Holy_Renew'},
  {'mount','Ability_Mount_RidingHorse'},{'portal','Spell_Arcane_PortalStormWind'},{'teleport','Spell_Arcane_TeleportStormWind'},
  {'macro','INV_Misc_Note_01'},{'draft','INV_Misc_Note_01'},{'import','INV_Misc_Note_01'},
  {'talent','Ability_Marksmanship'},{'spell','INV_Misc_Book_09'},{'aura','Spell_Holy_MagicalSentry'},
  {'move','Ability_Rogue_Sprint'},{'strafe','Ability_Rogue_Sprint'},{'turn','Ability_Rogue_Sprint'},
  {'practice','Ability_Warrior_OffensiveStance'},{'help','INV_Misc_Book_09'},{'report','INV_Misc_Note_01'},
  {'belt','INV_Belt_03'},{'cloak','INV_Misc_Cape_02'},{'trinket','INV_Jewelry_TrinketPVP_01'},
 }
 if not iconName then for _,group in ipairs(groups) do if lower:find(group[1],1,true) then iconName=group[2];break end end end
 iconName=iconName or 'INV_Misc_Gear_01'
 local icon=b.reboundMenuIcon
 if not icon or type(icon)=='function' then icon=b:CreateTexture(nil,'ARTWORK');b.reboundMenuIcon=icon end
 if not icon then return end;icon:SetSize(20,20);icon:SetPoint('LEFT',8,0);icon:SetTexture('Interface/Icons/'..iconName);icon:SetTexCoord(.07,.93,.07,.93)
 local font=b:GetFontString();if font then font:ClearAllPoints();font:SetPoint('LEFT',34,0);font:SetPoint('RIGHT',-8,0);font:SetJustifyH('CENTER') end
end
function ReboundUI:Panel(panel)
 panel:SetBackdrop({bgFile='Interface/AddOns/ReboundBridge/ThemeSurface',edgeFile='Interface/Buttons/WHITE8X8',edgeSize=1})
 panel:SetBackdropColor(.035,.05,.065,.96);panel:SetBackdropBorderColor(.25,.32,.36,1)
end
function ReboundUI:Input(edit)
 if edit.reboundTypingFeedback~=true then
  edit.reboundTypingFeedback=true
  edit:HookScript('OnEditFocusGained',function()
   if ReboundPlanner and ReboundPlanner.PauseInputCapture then ReboundPlanner:PauseInputCapture() end
  end)
  edit:HookScript('OnKeyDown',function(_,key)
   if ReboundPlanner and ReboundPlanner.TextInputFeedback then ReboundPlanner:TextInputFeedback(key) end
  end)
 end
 if edit.reboundInputSkinned~=true then
  for _,region in ipairs({edit:GetRegions()}) do if region:GetObjectType()=='Texture' then region:Hide() end end
  edit.reboundInputSkinned=true
 end
 edit:SetBackdrop({bgFile='Interface/Buttons/WHITE8X8',edgeFile='Interface/Buttons/WHITE8X8',edgeSize=1})
 edit:SetBackdropColor(.025,.04,.05,1);edit:SetBackdropBorderColor(.2,.3,.34,1)
 edit:SetTextInsets(8,8,4,4)
end
function ReboundUI:Close(b,parent)
 self:Button(b);b:SetDisabledTexture('');b:SetText('x');b:SetSize(23,23)
 b:SetScript('OnClick',function()parent:Hide()end)
end
function ReboundUI:Tree(root)
 for _,child in ipairs({root:GetChildren()}) do
  if child:GetObjectType()=='Button' and child:GetText() and child:GetText()~='' then self:Button(child);self:MenuIcon(child,child:GetText()) end
  if child:GetObjectType()=='EditBox' then self:Input(child) end
  self:Tree(child)
 end
end
local f = CreateFrame('Frame', 'ReboundBridgeFrame', UIParent)
f:SetSize(740, 710); f:SetPoint('CENTER'); f:SetFrameStrata('DIALOG')
ReboundUI:Panel(f)
f:SetBackdropColor(0.06,0.08,0.12,1); f:EnableMouse(true); f:Hide()
local title = f:CreateFontString(nil,'OVERLAY','GameFontNormalLarge')
title:SetPoint('TOP',0,-20); title:SetText('Rebound / Control panel')
f:SetMovable(true); f:SetClampedToScreen(true); f:RegisterForDrag('LeftButton')
f:SetScript('OnDragStart',function(self) self:StartMoving() end)
f:SetScript('OnDragStop',function(self) self:StopMovingOrSizing() end)
local close = ReboundUI:NewButton(f); close:SetPoint('TOPRIGHT',-5,-5);ReboundUI:Close(close,f)
local learning=ReboundUI:NewButton(f)
learning:SetSize(105,24); learning:SetPoint('TOPRIGHT',-40,-14); learning:SetText('Learning UI')
local nativeRestore=ReboundUI:NewButton(f)
nativeRestore:SetSize(160,24); nativeRestore:SetPoint('TOPLEFT',24,-14); nativeRestore:SetText('Restore native layout')
nativeRestore:SetScript('OnClick',function() if ReboundGuide then local ok,err=pcall(ReboundGuide.Restore,ReboundGuide); if not ok then print('Rebound: '..tostring(err)) end end end)
local scroll = CreateFrame('ScrollFrame',nil,f,'UIPanelScrollFrameTemplate')
scroll:SetPoint('TOPLEFT',24,-185); scroll:SetSize(665,345)
local input = CreateFrame('EditBox','ReboundImportText',scroll)
input:SetMultiLine(true); input:SetFontObject(ChatFontNormal); input:SetWidth(660); input:SetAutoFocus(false); input:SetMaxLetters(100000); scroll:SetScrollChild(input)
local outputScroll = CreateFrame('ScrollFrame',nil,f,'UIPanelScrollFrameTemplate')
outputScroll:SetPoint('TOPLEFT',24,-185); outputScroll:SetSize(665,345); outputScroll:Hide()
local output = CreateFrame('EditBox','ReboundOutputText',outputScroll)
output:SetMultiLine(true); output:SetFontObject(ChatFontNormal); output:SetWidth(660); output:SetAutoFocus(false); output:SetMaxLetters(200000); outputScroll:SetScrollChild(output)
local section = f:CreateFontString(nil,'OVERLAY','GameFontHighlight')
section:SetPoint('TOPLEFT',24,-152); section:SetSize(680,28); section:SetJustifyH('LEFT')
section:SetText('Import: paste the web app export here (Ctrl+V), then Preview.')
local status = f:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
status:SetPoint('TOPLEFT',24,-550); status:SetSize(690,85); status:SetJustifyH('LEFT'); status:SetJustifyV('TOP')
status:SetText('Paste import text, then preview. Apply overwrites the listed keys in the current account/character binding set. Restore overwrites those keys with the previous values.')
local pending, apply, nativeReview
local advancedControls, dailyControls={},{}
ReboundPanel={}
function ReboundPanel:RegisterAdvanced(control)
  advancedControls[#advancedControls+1]=control; control:Hide()
end
function ReboundPanel:SetAdvanced(enabled)
  for _,control in ipairs(advancedControls) do if enabled then control:Show() else control:Hide() end end
  for _,control in ipairs(dailyControls) do if enabled then control:Hide() else control:Show() end end
  self.advanced=enabled
end
local function setNativeReview(review)
  nativeReview=review
  learning:SetText(review and 'Apply' or 'Learning UI')
end
local function currentSpec()
  local index=GetSpecialization and GetSpecialization()
  return index and GetSpecializationInfo and GetSpecializationInfo(index)
end
local reserveToggle=CreateFrame('CheckButton','ReboundReserveSpellsToggle',f,'UICheckButtonTemplate')
reserveToggle:SetSize(26,26); reserveToggle:SetPoint('TOPLEFT',24,-118)
local reserveText=reserveToggle:CreateFontString(nil,'OVERLAY','GameFontHighlight')
reserveText:SetPoint('LEFT',reserveToggle,'RIGHT',4,0)
reserveText:SetText('Reserve unlearned active-spec spells')
ReboundSettings=ReboundSettings or {}
if ReboundSettings.reserveUnlearned==nil then ReboundSettings.reserveUnlearned=true end
reserveToggle:SetChecked(ReboundSettings.reserveUnlearned)
reserveToggle:SetScript('OnClick',function(self)
  ReboundSettings.reserveUnlearned=self:GetChecked() and true or false
  pending=nil; if apply then apply:Disable() end
end)
local function inCurrentCatalog(id)
  for _,spellId in ipairs((ReboundSpecActions or {})[currentSpec()] or {}) do
    if spellId==id then return true end
  end
  return false
end
local labelToggle=CreateFrame('CheckButton','ReboundBindingLabelsToggle',f,'UICheckButtonTemplate')
labelToggle:SetSize(26,26); labelToggle:SetPoint('TOPLEFT',24,-88)
local labelText=labelToggle:CreateFontString(nil,'OVERLAY','GameFontHighlight')
labelText:SetPoint('LEFT',labelToggle,'RIGHT',4,0)
labelText:SetText('Show direct bindings on bars  (cyan: direct key; S=Shift, C=Ctrl, A=Alt, M=mouse)')
labelToggle:SetChecked(ReboundBindingLabels and ReboundBindingLabels:IsEnabled())
labelToggle:SetScript('OnClick',function(self)
  if ReboundBindingLabels then ReboundBindingLabels:SetEnabled(self:GetChecked()) end
end)
local function showOutput(heading,text,selectAll)
  setNativeReview(nil)
  input:ClearFocus(); scroll:Hide(); outputScroll:Show(); outputScroll:SetVerticalScroll(0)
  section:SetText(heading); output:SetText(text)
  if selectAll then output:SetFocus(); output:HighlightText() else output:ClearFocus() end
end
local mouseoverToggle=CreateFrame('CheckButton','ReboundNativeMouseover',f,'UICheckButtonTemplate')
mouseoverToggle:SetSize(26,26); mouseoverToggle:SetPoint('TOPLEFT',420,-118)
local mouseoverText=mouseoverToggle:CreateFontString(nil,'OVERLAY','GameFontHighlight')
mouseoverText:SetPoint('LEFT',mouseoverToggle,'RIGHT',4,0); mouseoverText:SetText('Native mouseover macros')
mouseoverToggle:SetChecked(ReboundSettings.nativeMouseover~=false)
mouseoverToggle:SetScript('OnClick',function(self)
  ReboundSettings.nativeMouseover=self:GetChecked() and true or false
  pending=nil; setNativeReview(nil); if apply then apply:Disable() end
  status:SetText('Native targeting preference changed. Preview the layout again.')
end)
local function nativePreview()
 local ok,err=pcall(function()
  if not ReboundPlanner or not ReboundPlanner.PreviewPlan then error('Planner is unavailable. Reload the updated addon.') end
  ReboundPlanner:PreviewPlan(true);f:Hide()
 end)
 if not ok then status:SetText(tostring(err));print('Rebound: '..tostring(err)) end
end
learning:SetScript('OnClick',nativePreview)
if ReboundGuide then ReboundGuide.OpenPreview=function() setNativeReview(nil); f:Show(); nativePreview() end end
local function showImport()
  ReboundPanel:SetAdvanced(false)
  setNativeReview(nil)
  pending=nil; if apply then apply:Disable() end
  output:ClearFocus(); outputScroll:Hide(); scroll:Show()
  section:SetText('Import: paste the web app export here (Ctrl+V), then Preview.')
  status:SetText('Your draft is preserved while viewing reports/help. Preview shows every change before Apply is enabled.')
  input:SetFocus()
end
local function button(label,x,action)
  local b=ReboundUI:NewButton(f)
  -- Legion multiline edit boxes can receive clicks beyond the scroll viewport.
  -- Keep footer controls above both editors, including long preview reports.
  b:SetFrameLevel(math.max(input:GetFrameLevel(),output:GetFrameLevel())+5)
  b:SetSize(180,28); b:SetPoint('BOTTOMLEFT',x,24); b:SetText(label); b:SetScript('OnClick',action)
  return b
end
local allowed={['1']=true,['2']=true,['3']=true,['4']=true,['5']=true,W=true,A=true,S=true,D=true,UP=true,DOWN=true,LEFT=true,RIGHT=true,Q=true,E=true,R=true,T=true,F=true,G=true,Z=true,X=true,C=true,V=true,B=true,BUTTON4=true,BUTTON5=true}
local movementActions={MOVEFORWARD=true,MOVEBACKWARD=true,TURNLEFT=true,TURNRIGHT=true,STRAFELEFT=true,STRAFERIGHT=true}
local rezMacros={[20707]='ReboundSoulstone',[61999]='ReboundRaiseAlly',[20484]='ReboundRebirth'}
local function checkedMacro(id,spellName)
  local name=rezMacros[id]
  if not name then return end
  local index=GetMacroIndexByName(name)
  if not index or index==0 then return end
  local _,_,body=GetMacroInfo(index)
  local expected='#showtooltip '..spellName..'\n/cast [@mouseover,help,dead][help,dead] '..spellName
  if not body or ReboundCustomMacros:Normalize(body)~=expected then return end
  return name
end
-- Full planner keyboard: explicit portable WoW tokens only. F8 belongs to Learning UI.
for code=65,90 do allowed[string.char(code)]=true end
for digit=0,9 do allowed[tostring(digit)]=true end
for index=1,12 do if index~=8 then allowed['F'..index]=true end end
for _,key in ipairs({'TAB','SPACE','BACKSPACE','INSERT','DELETE','HOME','END','PAGEUP','PAGEDOWN','BUTTON3','MOUSEWHEELUP','MOUSEWHEELDOWN'}) do allowed[key]=true end
local function validKey(key)
  if not key then return false end
  local base=key:gsub('^CTRL%-',''):gsub('^ALT%-',''):gsub('^SHIFT%-','')
  local prefix=''
  if key:find('CTRL%-') then prefix=prefix..'CTRL-' end
  if key:find('ALT%-') then prefix=prefix..'ALT-' end
  if key:find('SHIFT%-') then prefix=prefix..'SHIFT-' end
  return allowed[base] and key==prefix..base
end
local function owner() return UnitName('player')..'-'..GetRealmName() end
local function ready()
  if ReboundLoadouts and ReboundLoadouts:IsBusy() then status:SetText('Wait for the current set switch to finish.'); return false end
  if InCombatLockdown() then status:SetText('Leave combat first.'); return false end
  local version=GetBuildInfo()
  if version~='7.3.5' then status:SetText('Only client 7.3.5 is supported.'); return false end
  return true
end
local function restore(b)
  if b.native then
    if not ReboundGuide then return false end
    local ok,err=pcall(ReboundGuide.RestoreSnapshot,ReboundGuide,b.native)
    b.failedRecovery=not ok
    return ok,err
  end
  local ok=true
  for key,command in pairs(b.keys) do
    local result
    if command=='' then result=SetBinding(key) else result=SetBinding(key,command) end
    if not result then ok=false end
  end
  if SaveBindings(b.set)==false then ok=false end
  b.failedRecovery=not ok
  return ok
end
local function backupKey()
  return owner()..':'..tostring(currentSpec() or 0)..':'..GetCurrentBindingSet()
end
local function importBackups()
  ReboundImportBackups=ReboundImportBackups or {}
  -- Only migrate backups with an explicit spec. Old unscoped backups remain
  -- available in SavedVariables, but cannot safely be applied to a guessed spec.
  local b=ReboundBackup
  if b and b.spec and b.owner==owner() then
    local key=b.owner..':'..b.spec..':'..b.set
    if not ReboundImportBackups[key] then ReboundImportBackups[key]=b end
    ReboundBackup=nil
  end
  return ReboundImportBackups
end
local function previewImport(payload)
  pending=nil; apply:Disable()
  if not ready() then return end
  -- Button callbacks pass a frame. API callers pass the authoritative payload;
  -- never round-trip saved sets through an EditBox to validate or apply them.
  local source=type(payload)=='string' and payload or input:GetText()
  if not source or source=='' then status:SetText('Paste a Rebound export first.'); return end
  if source:match('^REBOUND_SET:') then
    if not ReboundLoadouts then status:SetText('Saved sets module is unavailable. Reinstall the complete addon.'); return end
    input:ClearFocus()
    local ok,err=pcall(ReboundLoadouts.Open,ReboundLoadouts,source)
    if not ok then status:SetText('Cannot open set preview: '..tostring(err)); return end
    status:SetText('Set review opened. Apply saves and switches to this set.'); return
  end
  local rows,seen,spells,report,actions,oldKeys={},{},{},{},{},{}
  local header=false
  local version
  for line in source:gmatch('[^\r\n]+') do
    if not header then
      if line~='REBOUND:1:70305' and line~='REBOUND:2:70305' and line~='REBOUND:3:70305' and line~='REBOUND:4:70305' and line~='REBOUND:5:70305' then status:SetText('Invalid header.'); return end
      version=line
      header=true
    else
      local action,movementKey=line:match('^MOVE:([A-Z]+)=([A-Z0-9]+)$')
      if action then
        if version=='REBOUND:1:70305' or not movementActions[action] or actions[action] or (movementKey~='NONE' and (not validKey(movementKey) or seen[movementKey])) then status:SetText('Invalid or duplicate movement command.'); return end
        actions[action]=true
        for _,oldKey in ipairs({GetBindingKey(action)}) do
          oldKeys[oldKey]=GetBindingAction(oldKey) or ''
          report[#report+1]='Clear old movement: '..oldKey..' ('..action..')'
        end
        if movementKey~='NONE' then
          oldKeys[movementKey]=GetBindingAction(movementKey) or ''
          rows[#rows+1]={key=movementKey,command=action}
          seen[movementKey]=true
        end
        report[#report+1]=action..' -> '..movementKey
      elseif line:sub(1,7)=='CUSTOM:' then
        if version~='REBOUND:5:70305' or not ReboundCustomMacros then status:SetText('Custom macros require Bridge 0.6 / V5.'); return end
        local nameHex,bodyHex,key=line:match('^CUSTOM:(%x+):(%x+)=([A-Z0-9%-]+)$')
        local name=ReboundCustomMacros:Decode(nameHex,64)
        local body=ReboundCustomMacros:Decode(bodyHex,1024)
        if not name or not body or not validKey(key) or seen[key] or spells['macro:'..name] then status:SetText('Invalid or duplicate custom macro/key.'); return end
        local index,err=ReboundCustomMacros:Check(name,body)
        if not index then status:SetText(err); return end
        oldKeys[key]=GetBindingAction(key) or ''
        rows[#rows+1]={key=key,macro=name,customBody=body,customIndex=index}
        seen[key],spells['macro:'..name]=true,true
        report[#report+1]=key..' -> MACRO '..name..' [previous: '..(oldKeys[key]~='' and oldKeys[key] or 'unbound')..']'
        report[#report+1]='Verified macro text: '..name..'\n'..body
      else
        local itemId,itemKey=line:match('^ITEM:(%d+)=([A-Z0-9%-]+)$')
        if itemId then
          itemId=tonumber(itemId)
          if (version~='REBOUND:4:70305' and version~='REBOUND:5:70305') or itemId~=5512 or not validKey(itemKey) or seen[itemKey] or spells['item:'..itemId] then status:SetText('Invalid or duplicate item/key.'); return end
          local itemName=GetItemInfo(itemId) or 'Healthstone (item:5512)'
          oldKeys[itemKey]=GetBindingAction(itemKey) or ''
          rows[#rows+1]={key=itemKey,itemId=itemId,name=itemName}
          report[#report+1]=itemKey..' -> ITEM '..itemName..' [previous: '..(oldKeys[itemKey]~='' and oldKeys[itemKey] or 'unbound')..']'..(GetItemCount(itemId)==0 and ' [WARNING: none in bags]' or '')
          seen[itemKey],spells['item:'..itemId]=true,true
        else
        local isMacro=line:sub(1,6)=='MACRO:'
        if isMacro and version~='REBOUND:3:70305' and version~='REBOUND:4:70305' and version~='REBOUND:5:70305' then status:SetText('Macro import requires version 3, 4 or 5.'); return end
        local spellLine=isMacro and line:sub(7) or line
        local id,key=spellLine:match('^(%d+)=([A-Z0-9%-]+)$'); id=tonumber(id)
        if not id or not validKey(key) or seen[key] or spells[id] then status:SetText('Invalid or duplicate spell/key: '..line); return end
        local name=GetSpellInfo(id)
        if not name then status:SetText('Unknown spell: '..id); return end
        local reserved=not (IsPlayerSpell(id) or (ReboundSpellbook and ReboundSpellbook:HasPlayerAction(id)))
        if reserved then
          if not reserveToggle:GetChecked() then
            status:SetText('Key reservation is OFF for unlearned spell '..id..'. Enable Reserve keys above, then Preview again.'); return
          end
          if not currentSpec() then
            status:SetText('No active specialization. Choose a specialization in WoW before reserving spell '..id..'.'); return
          end
          if not inCurrentCatalog(id) then
            status:SetText('Spell '..id..' is outside active spec '..currentSpec()..'. Select the matching spec/profile.'); return
          end
        end
        local macro=isMacro and checkedMacro(id,name) or nil
        if isMacro and not macro then status:SetText('Create the exact combat rez macro from Rebound first: '..(rezMacros[id] or tostring(id))); return end
        if macro and spells['macro:'..macro] then status:SetText('Duplicate macro assignment.'); return end
        if macro then spells['macro:'..macro]=true end
        local old=GetBindingAction(key) or ''
        oldKeys[key]=old
        rows[#rows+1]={key=key,name=name,id=id,macro=macro,reserved=reserved}
        report[#report+1]=key..' -> '..(macro and ('MACRO '..macro) or name)..(old~='' and (' [replaces '..old..']') or '')..(reserved and ' [RESERVED: unavailable until learned; check level, talents and artifact]' or '')
        seen[key],spells[id]=true,true
        end
      end
    end
  end
  if version~='REBOUND:1:70305' then
    local missing={}
    for action in pairs(movementActions) do if not actions[action] then missing[#missing+1]=action end end
    if #missing>0 then table.sort(missing); status:SetText('Incomplete movement profile. Missing: '..table.concat(missing,', ')); return end
  end
  if (#rows==0 and not (ReboundGuide and ReboundGuide.requestedUtility and next(ReboundGuide.requestedUtility))) or #rows>80 then status:SetText('Expected 1 to 80 assignments.'); return end
  local native
  if ReboundGuide and ReboundGuide:IsActive() then
    if version~='REBOUND:1:70305' then
      for key,command in pairs(ReboundGuide:ManagedBindings()) do
        if not seen[key] then oldKeys[key]=command; report[#report+1]='Clear removed native assignment: '..key end
      end
    end
    local ok,result=pcall(ReboundGuide.Preview,ReboundGuide,rows,oldKeys)
    if not ok then status:SetText('Native preview failed: '..tostring(result)); return end
    native=result; report[#report+1]=result.text
  end
  pending={rows=rows,keys=oldKeys,set=GetCurrentBindingSet(),owner=owner(),spec=currentSpec(),movement=version~='REBOUND:1:70305',native=native}
  for _,line in ipairs(report) do print('Rebound: '..line) end
  showOutput('Preview: review all changes below; nothing has been applied.',table.concat(report,'\n'))
  status:SetText('Preview ready. Apply changes uses the current account/character binding set.\n'..(pending.movement and 'All movement bindings will be replaced, including secondary keys.\n' or '')..'Return to Import text to edit the draft.'); apply:Enable()
end
local previewButton=button('1. Preview',24,function()
  if ReboundLoadouts then
    local ok,err=pcall(ReboundLoadouts.Open,ReboundLoadouts,input:GetText())
    if not ok then status:SetText(tostring(err)) end
  else previewImport() end
end)
dailyControls[#dailyControls+1]=previewButton
local lastApplySuccess=false
local function applyImport()
  lastApplySuccess=false
  if not ready() or not pending then return end
  local previous=importBackups()[backupKey()]
  if previous and previous.failedRecovery then status:SetText('Recovery is incomplete. Retry Restore last import before importing again.'); return end
  if ReboundGuide and ReboundGuide:GetState().recovery then status:SetText('Recovery is pending. Restore native layout before importing again.'); return end
  if pending.spec~=currentSpec() then status:SetText('Spec changed. Preview again.'); return end
  if pending.set~=GetCurrentBindingSet() or pending.owner~=owner() then status:SetText('Binding set changed. Preview again.'); return end
  if ReboundGuide and (pending.native or ReboundGuide:IsActive()) then
    local ok,err=pcall(ReboundGuide.ValidatePreview,ReboundGuide,pending.native,pending.rows,pending.keys)
    if not ok then pending=nil; apply:Disable(); status:SetText(tostring(err)); return end
  end
  for _,row in ipairs(pending.rows) do
    if row.id and not row.reserved and not (IsPlayerSpell(row.id) or (ReboundSpellbook and ReboundSpellbook:HasPlayerAction(row.id))) then status:SetText('Spells changed. Preview again.'); return end
    if row.reserved and (not reserveToggle:GetChecked() or not inCurrentCatalog(row.id) or GetSpellInfo(row.id)~=row.name) then status:SetText('Reserved spell changed. Preview again.'); return end
    if row.customBody then
      if ReboundCustomMacros:Check(row.macro,row.customBody)~=row.customIndex then status:SetText('Custom macro changed. Preview again.'); return end
    elseif row.macro and checkedMacro(row.id,row.name)~=row.macro then status:SetText('Macro changed. Preview again.'); return end
  end
  for key,old in pairs(pending.keys) do
    if (GetBindingAction(key) or '')~=old then status:SetText('Bindings changed. Preview again.'); return end
  end
  if pending.movement then
    for action in pairs(movementActions) do
      for _,key in ipairs({GetBindingKey(action)}) do
        if pending.keys[key]==nil then status:SetText('Movement changed. Preview again.'); return end
      end
    end
  end
  local backup={keys=pending.keys,set=pending.set,owner=owner(),spec=currentSpec()}
  importBackups()[backupKey()]=backup
  for key in pairs(backup.keys) do
    if not SetBinding(key) then
      local restored=restore(backup)
      status:SetText(restored and 'Could not clear keys. Restored.' or 'Clear and restore failed. Check manually.')
      pending=nil; apply:Disable(); return
    end
  end
  for _,row in ipairs(pending.rows) do
    local ok
    if row.command then ok=SetBinding(row.key,row.command)
    elseif row.itemId then ok=SetBindingItem(row.key,'item:'..row.itemId)
    elseif row.macro then ok=SetBindingMacro(row.key,row.macro)
    elseif row.reserved then ok=SetBinding(row.key,'SPELL '..row.name)
    else ok=SetBindingSpell(row.key,row.name) end
    if not ok then
      local restored=restore(backup)
      status:SetText(restored and 'Import failed. Previous bindings restored.' or 'Import and rollback failed. Check bindings manually.')
      pending=nil; apply:Disable(); return
    end
  end
  local ok,err=pcall(function()
    if ReboundGuide and ReboundGuide:IsActive() then
      ReboundGuide:Setup(function(snapshot)
        -- Setup sees the newly imported direct commands. Recovery must instead
        -- restore the commands from before the import, including movement keys.
        for key,command in pairs(backup.keys) do snapshot.keys[key]=command end
        backup.native=snapshot
      end)
    end
    if SaveBindings(backup.set)==false then error('Could not save imported bindings.') end
  end)
  pending=nil; apply:Disable()
  if not ok then
    local restored,recoveryError=restore(backup)
    status:SetText('Import failed: '..tostring(err)..(restored and ' Previous layout restored.' or ' Recovery retained; retry Restore last import: '..tostring(recoveryError)))
    return
  end
  status:SetText('Saved. Test spells outside combat. Restore last import restores this import; Restore native layout returns to the first native setup backup.')
  lastApplySuccess=true
end
apply=button('2. Apply changes',274,applyImport)
dailyControls[#dailyControls+1]=apply
ReboundImportAPI={
  IsValidKey=validKey,
  Read=function() return input:GetText() end,
  Validate=function(payload)
    local reserved=reserveToggle:GetChecked()
    reserveToggle:SetChecked(true)
    local ok,err=pcall(previewImport,payload)
    reserveToggle:SetChecked(reserved)
    if not ok then error(err) end
    if not pending then error(status:GetText()) end
    local rows=pending.rows; pending=nil; apply:Disable(); return rows
  end,
  Apply=function(payload)
    previewImport(payload)
    if not pending then error(status:GetText()) end
    applyImport()
    if not lastApplySuccess then error(status:GetText()) end
  end,
}
apply:Disable()
input:SetScript('OnTextChanged',function() pending=nil; apply:Disable() end)
local restoreImport=button('Restore last import',524,function()
  if not ready() then return end
  local backups=importBackups(); local key=backupKey(); local backup=backups[key]
  if not backup then status:SetText('No backup for this character/spec/binding set.'); return end
  local ok,err=restore(backup)
  if ok then
    status:SetText('Previous import layout restored.'); backups[key]=nil
  else status:SetText('Restore incomplete; backup retained. Retry Restore last import: '..tostring(err)) end
  pending=nil; apply:Disable()
end)
SLASH_REBOUNDBRIDGE1='/rb'
SLASH_REBOUNDBRIDGE2='/rebound'
SlashCmdList.REBOUNDBRIDGE=function(message)
  local command=(message or ''):match('^%s*(.-)%s*$'):lower()
  if (command=='keep' or command=='cancel') and ReboundPreferences then
    if not ReboundPreferences.deadline then print('Rebound: no appearance preview is active.');return end
    if command=='keep' then ReboundPreferences:Keep() else ReboundPreferences:Cancel() end
    return
  end
  if command=='lock' and ReboundHUD then ReboundHUD:Commit();return end
  if command=='compact' and ReboundPreferences then ReboundPreferences:CompactPreview();return end
  if (command=='quest' or command=='zone') and ReboundHUD then
    if InCombatLockdown() then print('Rebound: leave combat before moving quest buttons.');return end
    if not ReboundBars.running then print('Rebound: enable bars from /rb first.');return end
    local zone=command=='zone' or (ZoneAbilityFrame and ZoneAbilityFrame:IsVisible() and not (ExtraActionBarFrame and ExtraActionBarFrame:IsVisible()))
    ReboundHUD:Unlock(zone and 'zoneAbility' or 'questAction');return
  end
  local page=({settings="Display",chat="Chat",skins="Skins",profiles="Profiles",plates="Combat"})[command]
  if page and ReboundPreferences then ReboundPreferences:Open(page);return end
  if command=='tools' and ReboundNativeWorkspace then ReboundNativeWorkspace:ShowTools();return end
  if command=='bind' and ReboundBars then ReboundBars:Bind();return end
  if command=='matte' and ReboundMatte then ReboundMatte:Open();return end
  if command:match('^icd%s') and ReboundTrackers then ReboundTrackers:Configure(command:sub(5));return end
  local tool=({bw='bwNormal',bigwigs='bwNormal',bars='mainBars',petbar='petBar',raidcd='raidList',buffs='buffs',icd='internalCD',cast='playerCast'})[command]
  if tool and ReboundHUD then
    ReboundHUD:Unlock(tool)
    return
  end
  if command=='edit' then
    if ReboundHUD and ReboundHUD.Open then ReboundHUD:Open()
    else print('Rebound: Edit Mode not loaded. Restart the client after updating.') end
    return
  end
  if (command=='move' or command=='unlock') and ReboundHUD and ReboundHUD.InitMap then
    ReboundHUD:Unlock()
    return
  end
  if command=='move' or command=='legacy' then
    if ReboundHUD then ReboundHUD:Close() end
    if not ReboundLayout or not ReboundTimerTools then
      print('Rebound: layout tools failed to load. Check Logs/FrameXML.log for ReboundBridge errors.')
      return
    end
    ReboundLayout:Toggle()
    return
  end
  local groupSize=({['test pt']=5,['test party']=5,['test raid']=20,['test raid40']=40})[command]
  if command=='test' or groupSize then
    ReboundTimerTools:Test(true,groupSize)
    return
  end
  if command=='test artifact' then
    local ok,err=pcall(ReboundMechanicTests.CaptureArtifact,ReboundMechanicTests)
    if not ok then print('Rebound: '..tostring(err)) end
    return
  end
  local testRow,testCol=command:match('^test talent ([1-7]) ([1-3])$')
  if testRow or command=='test restore talents' then
    local ok,err=pcall(function()
      if not ReboundMechanicTests then error('Mechanic tests are not loaded.') end
      if testRow then ReboundMechanicTests:SelectTestTalent(tonumber(testRow),tonumber(testCol))
      else ReboundMechanicTests:RestoreTestTalents() end
    end)
    if not ok then print('Rebound: '..tostring(err)) end
    return
  end
  if command=='test results' or command=='test start' or command=='test stop' or command=='test pets' or command=='test multi' or command=='test ground' or command=='test ground pets' then
    local ok,err=pcall(function()
      if not ReboundMechanicTests then error('Mechanic tests are not loaded.') end
      if command=='test start' then ReboundMechanicTests:Start()
      elseif command=='test pets' then ReboundMechanicTests:Start('pet')
      elseif command=='test ground pets' then ReboundMechanicTests:Start('pet')
      elseif command=='test multi' or command=='test ground' then ReboundMechanicTests:Start('multi')
      elseif command=='test stop' then ReboundMechanicTests:Stop() end
      if command=='test ground' or command=='test ground pets' then ReboundMechanicTests:Hide() else ReboundMechanicTests:Show() end
    end)
    if not ok then print('Rebound: '..tostring(err)) end
    return
  end
  if (command=='' or command=='plan') and ReboundPlanner and ReboundPlanner.Show then
    local ok,err=pcall(ReboundPlanner.Show,ReboundPlanner)
    if not ok then print('Rebound: '..tostring(err)) end
    return
  end
  if command=='plater' or command:match('^plater%s') then
    local ok,message=ReboundPlater:Run(command:match('^plater%s+(.+)$'))
    print('Rebound: '..message); return
  end
  if command=='ui' then
    if ReboundPanel.OpenLearning then ReboundPanel:OpenLearning();return end
    -- A command opens a fresh review; repeating it must never apply a layout.
    setNativeReview(nil); f:Show(); nativePreview(); return
  end
  if f:IsShown() then f:Hide() else f:Show(); showImport() end
end
input:SetScript('OnEscapePressed',function(self) self:ClearFocus(); f:Hide() end)
output:SetScript('OnEscapePressed',function(self) self:ClearFocus(); f:Hide() end)
f:SetScript('OnHide',function() input:ClearFocus(); output:ClearFocus(); pending=nil; setNativeReview(nil); apply:Disable() end)

-- Read-only evidence collection; never changes bindings or casts abilities.
local function clientReport()
  local version,build=GetBuildInfo()
  local report={'REBOUND CLIENT CHECK','Bridge: '..tostring(GetAddOnMetadata and GetAddOnMetadata('ReboundBridge','Version') or '0.17.0'),'Client: '..tostring(version)..' build '..tostring(build)}
  report[#report+1]='Override API available: '..tostring(type(FindSpellOverrideByID)=='function')
  local spec=GetSpecialization and GetSpecialization()
  local specId,specName
  if spec and GetSpecializationInfo then
    specId,specName=GetSpecializationInfo(spec)
    report[#report+1]='Spec: '..tostring(specId)..' '..tostring(specName)
  end
  if UnitClass then
    local className,classToken=UnitClass('player')
    report[#report+1]='Class: '..tostring(className)..' / '..tostring(classToken)
  end
  if GetTalentInfo then
    local group=GetActiveSpecGroup and GetActiveSpecGroup() or 1
    for tier=1,7 do
      for column=1,3 do
        local talentId,talentName,_,selected=GetTalentInfo(tier,column,group)
        if selected then report[#report+1]='Talent row '..tier..': '..tostring(talentId)..' '..tostring(talentName) end
      end
    end
  end
  if UnitCreatureFamily then report[#report+1]='Pet family: '..tostring(UnitCreatureFamily('pet')) end
  if UnitExists then report[#report+1]='Pet exists: '..tostring(UnitExists('pet')) end
  if GetInventoryItemLink then report[#report+1]='Main hand: '..tostring((GetInventoryItemLink('player',16))) end
  if GetInventoryItemLink then report[#report+1]='Off hand: '..tostring((GetInventoryItemLink('player',17))) end
  local ids,seen,bookEvidence={},{},{}
  local function include(id)
    if type(id)=='number' and id>0 and not seen[id] then seen[id]=true; ids[#ids+1]=id end
  end
  for _,id in ipairs(ReboundSpecSpells and ReboundSpecSpells[specId] or {}) do include(id) end
  -- Keep the original review probes for older reports and source discrepancies.
  if not specId or specId==265 or specId==266 or specId==267 or specId==250 or specId==251 or specId==252 then
    for _,id in ipairs({196586,216698,190778,205223,234153,198590,17877,17962,48018,48020,108503,119898,119910,119905,119907,119909,119914,171140,171152,20707,61999}) do include(id) end
  end
  -- Spellbook evidence includes learned actions missing from the planner catalog.
  -- SPELL entries only: never expand flyouts into unlearned or other-spec spells.
  if GetNumSpellTabs and GetSpellTabInfo and GetSpellBookItemInfo then
    for tab=1,GetNumSpellTabs() do
      local tabName,_,offset,count,_,offSpecID,hidden=GetSpellTabInfo(tab)
      if offset and count and (not offSpecID or offSpecID==0) and not hidden then
        for slot=offset+1,offset+count do
          local kind,id=GetSpellBookItemInfo(slot,'spell')
          if kind=='SPELL' and type(id)=='number' then
            include(id)
            bookEvidence[id]={source=tabName or 'player',passive=IsPassiveSpell and IsPassiveSpell(slot,'spell') or false}
          end
        end
      end
    end
  end
  local missing={}
  for id,evidence in pairs(bookEvidence) do
    if not evidence.passive and not inCurrentCatalog(id) then missing[#missing+1]=id end
  end
  table.sort(missing)
  report[#report+1]='Active spellbook entries outside catalog: '..#missing..' (review candidates, not automatic recommendations)'
  for _,id in ipairs(missing) do
    local name=GetSpellInfo(id)
    report[#report+1]='BOOK '..id..' '..tostring(name)..' source='..bookEvidence[id].source
  end
  local petCount=HasPetSpells and HasPetSpells() or 0
  report[#report+1]='Current pet spellbook slots: '..tostring(petCount or 0)
  if type(petCount)=='number' and GetSpellBookItemInfo then
    for slot=1,petCount do
      local kind,id=GetSpellBookItemInfo(slot,'pet')
      if kind=='PETACTION' or kind=='SPELL' then
        local name=GetSpellBookItemName and GetSpellBookItemName(slot,'pet')
        report[#report+1]='PET '..tostring(id)..' '..tostring(name)..' passive='..tostring(IsPassiveSpell and IsPassiveSpell(slot,'pet') or false)
      end
    end
  end
  table.sort(ids)
  report[#report+1]='Spell checks: '..#ids
  for _,id in ipairs(ids) do
    local name=GetSpellInfo(id)
    local override=FindSpellOverrideByID and FindSpellOverrideByID(id)
    local known=IsSpellKnown and IsSpellKnown(id)
    local usable,noResource
    if IsUsableSpell then usable,noResource=IsUsableSpell(id) end
    local evidence=bookEvidence[id]
    report[#report+1]=id..' '..tostring(name)..' learned='..tostring(IsPlayerSpell(id))..' known='..tostring(known)..' usable='..tostring(usable)..' resourceBlocked='..tostring(noResource)..' override='..tostring(override)..' catalogAction='..tostring(inCurrentCatalog(id))..' book='..tostring(evidence and evidence.source or 'absent')..' passive='..tostring(evidence and evidence.passive)
    if GetSpellDescription and (id==17877 or id==108503 or id==48018) then
      report[#report+1]=GetSpellDescription(id) or '(no description)'
    end
  end
  report[#report+1]='Healthstones in bags: '..tostring(GetItemCount(5512))
  report[#report+1]='Read-only report. Import this text nowhere; copy it for review.'
  pending=nil; apply:Disable(); f:Show(); showOutput('Client report: selected for copying (Ctrl+C). Import draft is preserved.',table.concat(report,'\n'),true)
  status:SetText('Client report selected. Ctrl+C to copy. No bindings were changed. Test casts manually using the checklist.')
end

local function menuButton(label,x,action)
  local b=ReboundUI:NewButton(f)
  b:SetFrameLevel(math.max(input:GetFrameLevel(),output:GetFrameLevel())+5)
  b:SetSize(112,28); b:SetPoint('TOPLEFT',x,-52); b:SetText(label); b:SetScript('OnClick',action)
  if label~='Import text' then ReboundPanel:RegisterAdvanced(b) end
  return b
end
-- A scrolled multiline editor can overlap header controls on Legion clients.
for _,control in ipairs({close,learning,nativeRestore,reserveToggle,labelToggle,mouseoverToggle}) do
  control:SetFrameLevel(math.max(input:GetFrameLevel(),output:GetFrameLevel())+5)
end
menuButton('Import text',24,showImport)
local creationRequest
menuButton('Create macros',140,function()
  pending=nil; apply:Disable()
  if not ready() then return end
  local payload=input:GetText()
  local plan,err=ReboundCustomMacros:CreationPlan(payload)
  if not plan then creationRequest=nil; status:SetText(err); return end
  if #plan==0 then creationRequest=nil; status:SetText('All custom macros already exist with matching text. Preview to bind them.'); return end
  if not creationRequest or creationRequest.payload~=payload or creationRequest.owner~=owner() or creationRequest.spec~=currentSpec() then
    creationRequest={payload=payload,owner=owner(),spec=currentSpec()}
    local report={'NEW CHARACTER MACROS â€” review before creation'}
    for _,macro in ipairs(plan) do report[#report+1]='\n'..macro.name..'\n'..macro.body end
    showOutput('Macro creation preview: nothing created yet.',table.concat(report,'\n'))
    status:SetText('Review names and full text above. Click Create macros again to confirm. Existing macros will not be edited; no macro is executed.')
    return
  end
  creationRequest=nil
  local count,message=ReboundCustomMacros:CreateMissing(payload)
  status:SetText(count and ('Created '..count..' character macros. Now click Preview, then Apply to bind them.') or message)
end)
menuButton('Client report',256,clientReport)
menuButton('Character spells',372,function()
  if not ReboundSpellbook then status:SetText('Restart WoW completely to load the updated addon files, then try again.'); return end
  local ok,result=pcall(function() return ReboundSpellbook:Export() end)
  pending=nil; apply:Disable()
  if not ok then status:SetText(tostring(result)); return end
  showOutput('Copy into the web planner: Character spells. No bindings changed.',result,true)
  status:SetText('Ctrl+C to copy. Active player/profession and current pet actions only; review before adding in the web planner.')
end)
menuButton('Auras',488,function()
  pending=nil; setNativeReview(nil); apply:Disable()
  if not ReboundAuras then status:SetText('Restart WoW completely to load the new Auras files.'); return end
  input:ClearFocus(); output:ClearFocus(); f:Hide(); ReboundAuras:ShowUI()
end)
menuButton('Help',604,function()
  pending=nil; apply:Disable()
  showOutput('Help: one entry command, /rb.',
    'WEB IMPORT\n\n1. In the browser, choose your spec, talents and set name. Artifact actions are included; reserved actions become usable when learned and available.\n2. Choose Copy to WoW and copy the import string.\n3. Open /rb, click Import text and paste with Ctrl+V.\n4. Preview opens the complete set review. Choose Learning UI if wanted, then click Apply once to save and switch. Review macro bodies before saving. Talent changes require game permission outside combat.\n\nUNLEARNED ACTIONS\nReserve unlearned active-spec spells is enabled by default. Keep it enabled to prepare artifact keys before learning the ability. Native bars use a macro fallback. Learning an ability does not bypass equipment, resource or cooldown requirements.\n\nRECOVERY\nRestore last import restores previous keys and native slots for the current spec/binding set. Restore native layout uses the first native backup. If recovery fails, retry the operation shown in the error. Generated macros are retained.\n\nHEALTHSTONE\nUse Healthstone requires a stone in your bags. Preview shows its key.\n\nCLIENT REPORT\nClick Client report and copy the text. This is read-only. Apply and Restore are blocked during combat.')
  status:SetText('Nothing has been changed. Click Import text to begin. The panel can be moved by dragging its background.')
end)

-- Daily import/set switching stays separate from optional setup and recovery.
for _,control in ipairs({learning,nativeRestore,reserveToggle,labelToggle,mouseoverToggle,restoreImport}) do
  ReboundPanel:RegisterAdvanced(control)
end
local settings=ReboundUI:NewButton(f)
settings:SetSize(200,28); settings:SetPoint('TOPLEFT',140,-52)
settings:SetFrameLevel(math.max(input:GetFrameLevel(),output:GetFrameLevel())+5)
settings:SetText('Settings & recovery')
settings:SetScript('OnClick',function()
  pending=nil; apply:Disable(); ReboundPanel:SetAdvanced(true)
  showOutput('Settings & recovery', 'Preferences are remembered.\n\nLearning UI: preview or reapply the visual layout.\nAuras: review the current spec package; personal auras are never replaced automatically.\nClient report: copy diagnostics.\nRecovery: use the saved backup for the current character/spec.\n\nClick Import text to return. Your draft is preserved.')
end)
dailyControls[#dailyControls+1]=settings
local planButton=ReboundUI:NewButton(f)
planButton:SetSize(120,28); planButton:SetPoint('TOPLEFT',350,-52); planButton:SetText('Plan')
planButton:SetScript('OnClick',function()
  if not ReboundPlanner then status:SetText('Restart WoW completely to load Plan.');return end
  local ok,err=pcall(ReboundPlanner.Show,ReboundPlanner);if not ok then status:SetText(tostring(err)) end
end)
dailyControls[#dailyControls+1]=planButton
ReboundPanel:SetAdvanced(false)

-- Legacy Learning UI opens the same complete draft review as Preview.
function ReboundPanel:OpenLearning() nativePreview() end
f:HookScript('OnShow',function()ReboundUI:Panel(f);ReboundUI:Tree(f)end)
if ReboundGuide then ReboundGuide.OpenPreview=function()ReboundPanel:OpenLearning()end end
