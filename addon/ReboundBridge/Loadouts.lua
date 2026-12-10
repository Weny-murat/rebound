-- Named same-spec PvE sets. Talent learning is confirmed by game state, not API return values.
ReboundLoadouts={}
local api=ReboundLoadouts
local job
function api:IsBusy() return job~=nil and not job.applying end
local function copy(value)
  if type(value)~='table' then return value end
  local result={}; for k,v in pairs(value) do result[k]=copy(v) end; return result
end
local function spec()
  local index=GetSpecialization(); return index and GetSpecializationInfo(index)
end
local function store()
  ReboundLoadoutDB=ReboundLoadoutDB or {sets={},backups={}}
  return ReboundLoadoutDB
end
local function scope() return tostring(spec())..':'..GetCurrentBindingSet() end
local function currentTalents()
  local result={}; local group=GetActiveSpecGroup and GetActiveSpecGroup() or 1
  for row=1,7 do for col=1,3 do
    local _,_,_,selected,_,spell=GetTalentInfo(row,col,group)
    if selected then result[row]=spell end
  end end
  return result
end
function api:Decode(text)
  if type(text)~='string' or #text>110000 then error('Invalid or excessive import text.') end
  text=text:gsub('\r\n','\n'):gsub('\r','\n')
  if not text:match('^REBOUND_SET:') then
    if not text:match('^REBOUND:[1-5]:70305\n') then error('Paste a Rebound export first.') end
    return {spec=spec(),name='New set',talents=currentTalents(),payload=text}
  end
  local header,payload=text:match('^(.-)\nBINDINGS\n(.+)$')
  if not header or not payload:match('^REBOUND:[1-5]:70305\n') then error('Invalid set payload.') end
  local result={talents={},utility={},payload=payload}; local first=true; local version
  for line in header:gmatch('[^\n]+') do
    if first then
      if line~='REBOUND_SET:1:70305' and line~='REBOUND_SET:2:70305' and line~='REBOUND_SET:3:70305' and line~='REBOUND_SET:4:70305' and line~='REBOUND_SET:5:70305' then error('Unsupported set version.') end; version=line; first=false
    elseif line:match('^LAYOUT:') and (version=='REBOUND_SET:4:70305' or version=='REBOUND_SET:5:70305') and result.fixedPositions==nil then
      local mode=line:sub(8); if mode~='FIXED' and mode~='COMPACT' and mode~='ROLE' then error('Invalid layout mode.') end
      result.fixedPositions=mode=='FIXED';result.roleLayout=mode=='ROLE'
    elseif line:match('^SPEC:%d+$') and not result.spec then result.spec=tonumber(line:sub(6))
    elseif line:match('^NAME:%x+$') and not result.name then result.name=ReboundCustomMacros:Decode(line:sub(6),80)
    elseif line:match('^SLOT:') then
      local button,id=line:match('^SLOT:6:(%d+):(%d+)$'); id=tonumber(id)
      if not button and (version=='REBOUND_SET:3:70305' or version=='REBOUND_SET:4:70305' or version=='REBOUND_SET:5:70305') then button,id=line:match('^SLOT:6:(%d+):FLYOUT:(%u+)$') end
      if not button and version=='REBOUND_SET:5:70305' then
        local n,b;button,n,b=line:match('^SLOT:6:(%d+):CUSTOM:(%x+):(%x+)$')
        if button then id={kind='macro',name=ReboundCustomMacros:Decode(n,16),body=ReboundCustomMacros:Decode(b,255)};ReboundCustomMacros:ValidateDefinition(id) end
      end
      button=tonumber(button)
      if version=='REBOUND_SET:1:70305' or not button or button<1 or button>12 or not id or (type(id)=='number' and id<1) or (type(id)=='string' and id~='PORTAL' and id~='TELEPORT') or result.utility[button] then error('Invalid or duplicate click-only slot.') end
      for _,value in pairs(result.utility) do if ReboundCustomMacros:UtilityIdentity(value)==ReboundCustomMacros:UtilityIdentity(id) then error('Duplicate click-only action.') end end
      result.utility[button]=id
    else
      local row,id=line:match('^TALENT:([1-7]):(%d+)$'); row=tonumber(row); id=tonumber(id)
      if not row or not id or id==0 or result.talents[row] then error('Invalid or duplicate talent metadata.') end
      result.talents[row]=id
    end
  end
  if not result.spec or not result.name or result.name:find('%c') then error('Incomplete set metadata.') end
  if (version=='REBOUND_SET:4:70305' or version=='REBOUND_SET:5:70305') and result.fixedPositions==nil then error('Missing layout mode.') end
  return result
end
local function validateUtility(set)
  -- Reject mistyped keys at review/save, before a broken set can be persisted.
  local keys={}
  for line in (set.payload or ''):gmatch('[^\r\n]+') do
    if not line:match('^REBOUND:') then
      local key=line:match('=([^=]+)$')
      if not (line:match('^MOVE:') and key=='NONE') then
        if not key or not ReboundImportAPI.IsValidKey(key) then error('Invalid key in import line: '..line) end
        if keys[key] then error('Duplicate key '..key..' in import line: '..line) end
        keys[key]=true
      end
    end
  end
  local ids={}; for _,id in ipairs((ReboundSpecActions or {})[set.spec] or {}) do ids[id]=true end
  local count=0;local identities={}
  for button,id in pairs(set.utility or {}) do
    count=count+1
    if type(button)~='number' or button%1~=0 or button<1 or button>12 then error('Invalid click-only button.') end
    local identity=ReboundCustomMacros:UtilityIdentity(id)
    if identities[identity] then error('Duplicate Utility action.') end;identities[identity]=true
    if type(id)=='table' then
      ReboundCustomMacros:ValidateDefinition(id)
      for line in set.payload:gmatch('[^\r\n]+') do
        local n=line:match('^CUSTOM:(%x+):')
        if n and ReboundCustomMacros:Decode(n,64)==id.name then error('Utility macro also has a key assignment.') end
      end
    elseif type(id)=='string' then
      if (set.spec~=62 and set.spec~=63 and set.spec~=64) or (id~='PORTAL' and id~='TELEPORT') then error('Travel menus require a Mage spec.') end
    elseif not GetSpellInfo(id) or (not ids[id] and not (set.spec==spec() and ReboundSpellbook and ReboundSpellbook:HasPlayerAction(id))) then error('Click-only spell must belong to this spec or the current active player spellbook.') end
    if type(id)=='number' and (set.payload:find('\n'..id..'=',1,true) or set.payload:find('\nMACRO:'..id..'=',1,true)) then error('Click-only spell also has a key assignment.') end
  end
  if count>0 and not set.native then error('Enable Native bars for click-only actions.') end
end
function api:ValidateStructure(set) validateUtility(set) end
function api:Save(name,set)
  validateUtility(set)
  if job then error('Wait for the current set switch.') end
  if type(name)~='string' or #name==0 or #name>80 or name:find('%c') then error('Use a set name of 1–80 bytes.') end
  if set.spec~=spec() then error('Select the matching specialization before saving.') end
  local db=store(); db.sets[set.spec]=db.sets[set.spec] or {}
  local count=0; for _ in pairs(db.sets[set.spec]) do count=count+1 end
  if count>=10 and not db.sets[set.spec][name] then error('At most 10 sets per spec.') end
  local saved=copy(set); saved.name=name; db.sets[set.spec][name]=saved
end
local function changes(set)
  if spec()~=set.spec then error('Switch to the matching specialization first.') end
  local group=GetActiveSpecGroup and GetActiveSpecGroup() or 1
  local result={}
  for row,wanted in pairs(set.talents) do
    local found
    for col=1,3 do
      local id,_,_,selected,_,spell=GetTalentInfo(row,col,group)
      if spell==wanted then
        found=true
        if not selected then
          if not LearnTalent or not GetTalentInfoByID then error('Talent-changing API is unavailable.') end
          local _,_,_,_,available=GetTalentInfoByID(id,group,true)
          if not available then error('Talent row '..row..' cannot change now. Check combat, rested area/tome, level and cooldowns.') end
          result[#result+1]=id
        end
      end
    end
    if not found then error('Talent spell '..wanted..' is not in row '..row..' of this client/spec.') end
  end
  return result
end
local function macroPlan(payload,utility)
  for slot=1,12 do
    local row=(utility or {})[slot]
    if type(row)=='table' then
      ReboundCustomMacros:ValidateDefinition(row)
      payload=payload..'\nCUSTOM:'..ReboundCustomMacros:Hex(row.name)..':'..ReboundCustomMacros:Hex(row.body)..'=F1'
    end
  end
  local list,seen={},{}
  for line in payload:gmatch('[^\r\n]+') do
    local name,body
    if line:match('^CUSTOM:') then
      local n,b=line:match('^CUSTOM:(%x+):(%x+)=[A-Z0-9%-]+$')
      name=ReboundCustomMacros:Decode(n,64); body=ReboundCustomMacros:Decode(b,1024)
      if not name or not body then error('Invalid custom macro.') end
    else
      local id=tonumber(line:match('^MACRO:(%d+)='))
      if id then
        name=({[20707]='ReboundSoulstone',[61999]='ReboundRaiseAlly',[20484]='ReboundRebirth'})[id]
        local spell=GetSpellInfo(id)
        if not name or not spell then error('Invalid resurrection macro.') end
        body='#showtooltip '..spell..'\n/cast [@mouseover,help,dead][help,dead] '..spell
      end
    end
    if name then
      if seen[name] then error('Duplicate macro name in set.') end; seen[name]=true
      local index,err,reason=ReboundCustomMacros:Check(name,body)
      if not index then
        if reason~='missing' then error(err) end
        if #name>16 or #body>255 then error('New macro exceeds 16-byte name / 255-byte body limit: '..name) end
        list[#list+1]={name=name,body=body}
      end
    end
  end
  local _,used=GetNumMacros()
  if used+#list>(MAX_CHARACTER_MACROS or 18) then error('Not enough character macro slots.') end
  return list
end
function api:Review(set)
  validateUtility(set)
  if set.spec~=spec() then error('Select the matching spec first.') end
  local macros=macroPlan(set.payload,set.utility)
  local lines={'SET: '..set.name,'Spec: '..set.spec,'Native bars: '..tostring(set.native==true),
    'Layout: '..(set.roleLayout and 'Normal / Shift / Alt / Ctrl; fixed key columns' or set.fixedPositions and 'fixed coordinates / 12 columns' or 'compact rows'),
    'Mouseover: '..tostring(set.mouseover==true),'Missing custom/rez macros: '..#macros,
    'Apply saves this set and switches talents, macros and bindings. Talent changes require game permission.',
    'If interrupted, talents may be partially changed; Restore previous set retries the previous talents.',
    'Generated macros are retained. Equipment and specialization are not changed.'}
  if set.native then lines[#lines+1]='Empty slots in visible key rows reserve available keys for manual spell drops. Movement, excluded keys and other existing bindings are preserved.' end
  for row=1,7 do if set.talents[row] then lines[#lines+1]='Talent '..row..': '..tostring(GetSpellInfo(set.talents[row]) or set.talents[row]) end end
  if set.planner and ReboundPlanner and ReboundPlanner.Unassigned then
    for _,name in ipairs(set.planner.recoveredRecommendations or {}) do lines[#lines+1]='RECOVERED FROM OLD EXCLUSION: '..name end
    for _,warning in ipairs(set.planner.generateSafetyWarnings or {}) do lines[#lines+1]='KEY SAFETY: '..warning end
    local missing=ReboundPlanner:Unassigned(copy(set.planner))
    lines[#lines+1]='UNASSIGNED: '..#missing..' active spells have no key or Utility slot (advisory).'
    for _,a in ipairs(missing) do lines[#lines+1]=(a.talent and 'TALENT: ' or 'UNASSIGNED: ')..a.name..(a.excluded and ' [excluded from Generate]' or '') end
    lines[#lines+1]='Custom macros may cover spells indirectly; review their bodies before assigning duplicates.'
  end
  for _,m in ipairs(macros) do lines[#lines+1]='CREATE '..m.name..'\n'..m.body end
  if set.native then
    local previous=ReboundSettings.nativeMouseover; ReboundSettings.nativeMouseover=set.mouseover
    for line in set.payload:gmatch('[^\r\n]+') do
      local id=tonumber(line:match('^(%d+)='))
      if id then lines[#lines+1]='NATIVE TARGET RULE: '..tostring(ReboundGuide:SpellMacroBody(id)) end
    end
    ReboundSettings.nativeMouseover=previous
  end
  for button=1,12 do
    local id=(set.utility or {})[button]
    if type(id)=='table' then lines[#lines+1]='CLICK ONLY: Bar 6 / '..button..' -> macro '..id.name..' (no key)\n'..id.body
    elseif type(id)=='string' then lines[#lines+1]='CLICK ONLY: Bar 6 / '..button..' -> '..id..' (native learned-destination flyout)'
    elseif id then
      lines[#lines+1]='CLICK ONLY: Bar 6 / '..button..' -> '..GetSpellInfo(id)..' (no key)'
      local previous=ReboundSettings.nativeMouseover; ReboundSettings.nativeMouseover=set.mouseover
      lines[#lines+1]='Fallback macro: '..ReboundGuide:SpellMacroBody(id)
      ReboundSettings.nativeMouseover=previous
    end
  end
  lines[#lines+1]=set.payload
  return table.concat(lines,'\n')
end
local function notify(text)
  api.message=text; print('Rebound: '..text)
  if api.status then api.status:SetText(text) end
end
function api:Apply(set,restoring)
  if job then error('A set switch is already running.') end
  if GetBuildInfo()~='7.3.5' or InCombatLockdown() then error('Set switching requires client 7.3.5 outside combat.') end
  if GetCursorInfo() then error('Finish dragging the current action first.') end
  if ReboundGuide:GetState().recovery then error('Finish native recovery first.') end
  if set.payload and not set.native and ReboundGuide:IsActive() then error('Restore native layout first to switch to a direct-only set.') end
  validateUtility(set)
  local ids=changes(set)
  local macros=set.payload and macroPlan(set.payload,set.utility) or {}
  local db=store(); local key=scope(); db.incomplete=db.incomplete or {}
  if not restoring and not db.incomplete[key] then
    local previous=copy(db.active and db.active[key] or {name='Previous talents',spec=spec()})
    previous.talents=currentTalents(); db.backups[key]=previous
  end
  -- All talent gates are checked before creating missing macros. Macros are retained.
  for _,macro in ipairs(macros) do
    local id=CreateMacro(macro.name,'INV_Misc_QuestionMark',macro.body,true)
    if not id or ReboundCustomMacros:Check(macro.name,macro.body)~=id then error('Macro creation stopped. Created macros retained; talents and bindings unchanged.') end
  end
  if set.payload then
    local previous=ReboundSettings.nativeMouseover; ReboundSettings.nativeMouseover=set.mouseover
    ReboundGuide.requestedPlanner=set.planner
    ReboundGuide.requestedUtility=set.native and (set.utility or {}) or nil
    ReboundGuide.requestedFixedPositions=set.fixedPositions==true
    ReboundGuide.requestedRoleLayout=set.roleLayout==true
    local ok,err=pcall(function()
      local rows=ReboundImportAPI.Validate(set.payload)
      if set.native then ReboundGuide:Preview(rows) end
    end)
    ReboundGuide.requestedPlanner=nil
    ReboundGuide.requestedUtility=nil
    ReboundGuide.requestedFixedPositions=nil
    ReboundGuide.requestedRoleLayout=nil
    ReboundSettings.nativeMouseover=previous
    if not ok then error(err) end
  end
  job={set=copy(set),scope=key,elapsed=0,stable=0,restoring=restoring}
  db.incomplete[key]=true
  for _,id in ipairs(ids) do
    local ok,err=pcall(LearnTalent,id)
    if not ok then job=nil; notify('Talent change interrupted: '..tostring(err)..'. Restore previous set is available.'); return end
  end
  notify('Switching to '..set.name..'; waiting for talent confirmation...')
end
function api:Tick(delta)
  if not job then return end
  local task=job; task.elapsed=task.elapsed+delta
  if scope()~=task.scope or InCombatLockdown() or task.elapsed>10 then
    job=nil; notify('Set switch stopped (combat, changed spec/set or timeout). Talents may be partial; bindings were not applied. Restore previous set is available.'); return
  end
  local actual=currentTalents()
  for row,id in pairs(task.set.talents) do if actual[row]~=id then task.stable=0; return end end
  task.stable=task.stable+delta; if task.stable<0.3 then return end
  task.applying=true
  local ok,err=pcall(function()
    if task.set.payload then
      local old=ReboundSettings.nativeMouseover
      ReboundSettings.nativeMouseover=task.set.mouseover
      ReboundGuide.requestedPlanner=task.set.planner
      ReboundGuide.requestedUtility=task.set.native and (task.set.utility or {}) or nil
      ReboundGuide.requestedFixedPositions=task.set.fixedPositions==true
      ReboundGuide.requestedRoleLayout=task.set.roleLayout==true
      local applied,message=pcall(function()
        ReboundImportAPI.Apply(task.set.payload)
        if task.set.native and not ReboundGuide:IsActive() then ReboundGuide:Setup() end
      end)
      ReboundGuide.requestedPlanner=nil
    ReboundGuide.requestedUtility=nil
      ReboundGuide.requestedFixedPositions=nil
    ReboundGuide.requestedRoleLayout=nil
      if not applied then ReboundSettings.nativeMouseover=old; error(message) end
    end
  end)
  job=nil
  if not ok then notify('Set incomplete: '..tostring(err)..'. Talents may have changed. Use Restore previous set; layout recovery remains in /rb.'); return end
  local db=store(); db.active=db.active or {}; db.active[task.scope]=copy(task.set); db.incomplete[task.scope]=nil
  notify('Active set: '..task.set.name..(task.set.payload and '' or ' (talents only; use Restore last import for layout)'))
end
function api:Restore()
  local backup=store().backups[scope()]; if not backup then error('No previous set for this spec/binding set.') end
  self:Apply(backup,true)
end
local watcher=CreateFrame('Frame')
watcher:SetScript('OnUpdate',function(_,delta) api:Tick(delta) end)

-- Persistent named sets UI; the first save previews, the second saves/replaces.
local panel=CreateFrame('Frame','ReboundSetsFrame',UIParent)
panel:SetSize(690,660); panel:SetPoint('CENTER'); panel:SetFrameStrata('FULLSCREEN_DIALOG')
ReboundUI:Panel(panel)
panel:SetBackdropColor(.06,.08,.12,1); panel:EnableMouse(true); panel:Hide()
local title=panel:CreateFontString(nil,'OVERLAY','GameFontNormalLarge'); title:SetPoint('TOP',0,-18); title:SetText('Rebound / Saved sets')
local close=ReboundUI:NewButton(panel); close:SetPoint('TOPRIGHT',-5,-5);if ReboundUI then ReboundUI:Close(close,panel) end
local name=CreateFrame('EditBox','ReboundSetName',panel,'InputBoxTemplate'); name:SetSize(200,26); name:SetPoint('TOPLEFT',24,-52); name:SetAutoFocus(false); name:SetMaxLetters(80)
local native=CreateFrame('CheckButton',nil,panel,'UICheckButtonTemplate'); native:SetPoint('TOPLEFT',235,-50)
local nt=native:CreateFontString(nil,'OVERLAY','GameFontHighlight'); nt:SetPoint('LEFT',native,'RIGHT',0,0); nt:SetText('Learning UI')
local status=panel:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall'); status:SetPoint('BOTTOMLEFT',24,20); status:SetSize(640,80); status:SetJustifyH('LEFT'); api.status=status
local scroll=CreateFrame('ScrollFrame',nil,panel,'UIPanelScrollFrameTemplate'); scroll:SetPoint('TOPLEFT',24,-100); scroll:SetSize(610,170)
local text=CreateFrame('EditBox',nil,scroll); text:SetMultiLine(true); text:SetFontObject(ChatFontNormal); text:SetWidth(600); text:SetAutoFocus(false); scroll:SetScrollChild(text)
for _,control in ipairs({close,name,native}) do control:SetFrameLevel(text:GetFrameLevel()+5) end
local rows,staged,reviewed={}
local function button(label,x,y,width,fn)
  local b=CreateFrame('Button',nil,panel); if ReboundUI then ReboundUI:Button(b) end; b:SetSize(width,24); b:SetPoint('TOPLEFT',x,y); b:SetText(label)
  ReboundUI:MenuIcon(b,label)
  b:SetFrameLevel(text:GetFrameLevel()+5)
  if ReboundUI then ReboundUI:Button(b) end
  b:SetScript('OnClick',function() local ok,err=pcall(fn); if not ok then notify(tostring(err)) end end); return b
end
local function refresh()
  for _,b in ipairs(rows) do b:Hide() end; rows={}
  if panel.reviewing then return end
  local sets=store().sets[spec()] or {}; local names={}; for n in pairs(sets) do names[#names+1]=n end; table.sort(names)
  for i,n in ipairs(names) do
    local saved=sets[n]
    rows[#rows+1]=button('Preview '..n,24,-280-(i-1)*23,300,function() api:Open(saved.payload,saved) end)
    rows[#rows+1]=button('Edit',334,-280-(i-1)*23,100,function()if not ReboundPlanner then error('Planner is unavailable.')end;ReboundPlanner:LoadSet(saved);panel:Hide();ReboundPlanner:ShowEditor()end)
    rows[#rows+1]=button('Delete',450,-280-(i-1)*23,100,function() if job then error('Wait for the switch.') end; sets[n]=nil; refresh() end)
  end
end
local confirm
local function previewStaged()
  reviewed=nil
  if not staged then if confirm then confirm:Disable() end; return end
  staged.name=name:GetText(); staged.native=native:GetChecked() and true or false
  staged.mouseover=staged.requestedMouseover~=nil and staged.requestedMouseover or staged.requestedMouseover==nil and ReboundSettings.nativeMouseover~=false
  local ok,review=pcall(api.Review,api,staged)
  if not ok then text:SetText(tostring(review)); if confirm then confirm:Disable() end; return end
  reviewed=review; text:SetText(review)
  if confirm then confirm:Enable() end
  local replacing=(store().sets[spec()] or {})[staged.name]~=nil
  notify((replacing and 'Apply will replace this saved name. ' or '')..'Review talents, macros and bindings above. Apply saves and switches to this set.')
end
confirm=button('Apply',400,-52,130,function()
  if not staged or not reviewed then error('Import a valid set first.') end
  staged.name=name:GetText(); staged.native=native:GetChecked() and true or false
  staged.mouseover=staged.requestedMouseover~=nil and staged.requestedMouseover or staged.requestedMouseover==nil and ReboundSettings.nativeMouseover~=false
  if api:Review(staged)~=reviewed then previewStaged(); error('The review changed. Check it and click Apply again.') end
  api:Save(staged.name,staged)
  ReboundSettings.importNativeBars=staged.native
  api:Apply(staged)
  reviewed=nil; confirm:Disable(); refresh()
end)
name:SetScript('OnTextChanged',previewStaged)
native:SetScript('OnClick',previewStaged)
local restorePrevious=button('Restore previous set',24,-525,190,function() api:Restore() end)
local captureTalents=button('Capture current talents',235,-525,190,function()
  staged=api:Decode(ReboundImportAPI.Read()); staged.talents=currentTalents(); previewStaged()
end)
function api:Open(payload,sourceSet)
  if ReboundUI then ReboundUI:Panel(panel);ReboundUI:Input(name) end
  panel.reviewing=payload~=nil and payload~=''
  title:SetText(panel.reviewing and 'Rebound / Plan preview' or 'Rebound / Saved sets')
  scroll:SetHeight(panel.reviewing and 410 or 170)
  panel:Show(); refresh(); staged=nil; reviewed=nil; confirm:Disable()
  status:SetText('Review the imported set before saving. Nothing has been applied.')
  local source=payload or ReboundImportAPI.Read()
  if source and source~='' then
    local ok,result=pcall(function()return sourceSet and copy(sourceSet) or self:Decode(source)end)
    if ok then
      name:SetText(result.name)
      local preference=ReboundSettings.importNativeBars
      if sourceSet then preference=sourceSet.native end
      if preference==nil then preference=ReboundGuide:IsActive() end
      native:SetChecked(next(result.utility or {})~=nil or preference)
      if sourceSet then result.planner=copy(sourceSet.planner);result.requestedMouseover=sourceSet.mouseover end
      staged=result; previewStaged()
    else staged=nil; notify(tostring(result)) end
  else staged=nil; name:SetText(''); text:SetText('Paste or load an export in /rb first. Existing sets can be applied below.') end
  ReboundBridgeFrame:Hide()
end
local open=ReboundUI:NewButton(ReboundBridgeFrame); open:SetSize(70,24); open:SetPoint('TOPRIGHT',-150,-14); open:SetText('Sets')
open:SetFrameLevel(math.max(ReboundImportText:GetFrameLevel(),ReboundOutputText:GetFrameLevel())+5)
open:SetScript('OnClick',function() api:Open() end)

local options=button('Recovery',540,-52,120,function()
  local show=not restorePrevious:IsShown()
  if show then restorePrevious:Show(); captureTalents:Show() else restorePrevious:Hide(); captureTalents:Hide() end
end)
button('Back to plan',450,-570,190,function()panel:Hide();if ReboundPlanner then ReboundPlanner:Show() end end)
restorePrevious:Hide(); captureTalents:Hide()
