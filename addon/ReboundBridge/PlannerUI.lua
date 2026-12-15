local api=ReboundPlanner
local frame,draft,actions,selected,selectedKey,layer,page,search,capture
local keyButtons,spellButtons={},{}
local message,heading,nameInput,searchInput,petButton,modeButton,mouseButton,serviceButton,sharedButton
local dialogStatus
local compact,compactHint,compactSummary
local compactKeys,compactLayers,compactUtility={},{},{}
local compactUtilityLabel
local feedbackKeys,feedbackTimers={},{}
local inputObservers={}
local bindButtons,bindOwner,bindTarget={},nil,nil
local refresh
local selectionTitle
local layerButtons={}
local movementNames={MOVEFORWARD='Move Forward',MOVEBACKWARD='Move Backward',TURNLEFT='Turn Left',TURNRIGHT='Turn Right',STRAFELEFT='Strafe Left',STRAFERIGHT='Strafe Right'}
local layers={'','SHIFT-','ALT-','CTRL-'}
-- Dialogs are separate screens: hiding an opener must not hide its child.
local function dialog(parent,width,height)
 local previous=parent or (compact and compact:IsShown() and compact or frame)
 local shown=previous and previous:IsShown();local previousStatus=dialogStatus
 local w=CreateFrame('Frame',nil,UIParent)
 w:SetSize(width,height);w:SetPoint('CENTER');w:SetFrameStrata('FULLSCREEN_DIALOG');w:SetFrameLevel(20);w:EnableMouse(true);w:SetClampedToScreen(true)
 ReboundUI:Panel(w)
 w:SetBackdrop({bgFile='Interface/Buttons/WHITE8X8',edgeFile='Interface/Buttons/WHITE8X8',edgeSize=1})
 w:SetBackdropColor(.035,.05,.065,1)
 if GetScreenWidth and GetScreenHeight then w:SetScale(math.min(1,(GetScreenWidth()-40)/width,(GetScreenHeight()-40)/height)) end
 if shown then previous.reboundSuspended=true;previous:Hide();previous.reboundSuspended=false end
 w:HookScript('OnHide',function()if w.reboundSuspended~=true and shown then previous:Show();dialogStatus=previousStatus end end)
 return w
end
local function note(text) message:SetText(text);if compact and compact:IsShown() then compactHint:SetText(text) end end
local function run(fn) local ok,err=pcall(fn);if not ok then note(tostring(err));if dialogStatus then dialogStatus:SetText(tostring(err)) end end end
local function texture(id) if id<0 and id~=-5512 then return 'Interface/Icons/INV_Misc_QuestionMark' end return id==-5512 and 'Interface/Icons/INV_Stone_04' or GetSpellTexture(id) end
local function button(parent,label,x,y,w,h,fn)
 local b=CreateFrame('Button',nil,parent);ReboundUI:Button(b);b:SetSize(w,h);b:SetPoint('TOPLEFT',x,y);b:SetText(label)
 local text=b:GetFontString();if text then text:SetWidth(w-16);text:SetWordWrap(false) end
 b:SetFrameLevel(parent:GetFrameLevel()+10)
 ReboundUI:MenuIcon(b,label)
 b:SetScript('OnClick',function(self,mouse)bindTarget=nil;run(function()fn(self,mouse)end)end);return b
end
local function find(id)for _,a in ipairs(actions or {}) do if a.id==id then return a end end end
local function idAt(key)for id,k in pairs(draft.bindings) do if k==key then return id end end end
local function feedbackSurface(b,key)
 local glow=b:CreateTexture(nil,'OVERLAY');glow:SetAllPoints();glow:SetColorTexture(.15,.8,1,.4);glow:Hide()
 b.pressGlow=glow;feedbackKeys[key]=feedbackKeys[key] or {};table.insert(feedbackKeys[key],glow)
end
local function flashKey(key)
 key=key:upper():gsub(' ', '')
 local aliases={SHIFT='LSHIFT',CTRL='LCTRL',CONTROL='LCTRL',ALT='LALT',RETURN='ENTER'}
 key=aliases[key] or key
 for _,glow in ipairs(feedbackKeys[key] or {}) do glow:Show();feedbackTimers[glow]=.4 end
 local ctrl=IsControlKeyDown and IsControlKeyDown();local alt=IsAltKeyDown and IsAltKeyDown();local shift=IsShiftKeyDown and IsShiftKeyDown()
 for _,modifier in ipairs({{'LCTRL','RCTRL',ctrl},{'LALT','RALT',alt},{'LSHIFT','RSHIFT',shift}}) do
  if modifier[3] then for i=1,2 do for _,glow in ipairs(feedbackKeys[modifier[i]] or {}) do glow:Show();feedbackTimers[glow]=.4 end end end
 end
 local combo=(ctrl and 'CTRL-' or '')..(alt and 'ALT-' or '')..(shift and 'SHIFT-' or '')..key
 local id=draft and idAt(combo);local a=id and find(id)
 note('Pressed: '..combo..(a and ' / '..a.name or ''))
end
function api:TextInputFeedback(key) if message then flashKey(key) end end
function api:SetBindMode(enabled,owner)
 capture=enabled==true;bindOwner=capture and owner or nil;bindTarget=nil
 selected=nil;selectedKey=nil
 for _,b in ipairs(bindButtons) do b:SetText(capture and 'Done binding' or 'Bind keys') end
 if capture then
  if nameInput then nameInput:ClearFocus() end
  if searchInput then searchInput:ClearFocus() end
 end
 for _,panel in ipairs(inputObservers) do panel:SetPropagateKeyboardInput(not capture);panel:EnableKeyboard(true) end
 if message then note(capture and 'BIND MODE: hover a spell or movement action, then press a key. Delete clears; Esc finishes. Preview before Apply.' or 'Binding finished. Review changes with Preview, then Apply.') end
end
function api:PauseInputCapture()
 if capture then self:SetBindMode(false) end
 for _,panel in ipairs(inputObservers) do panel:SetPropagateKeyboardInput(true);panel:EnableKeyboard(false) end
end
function api:HandleBindInput(panel,key)
 if not panel:IsShown() then if bindOwner==panel then self:SetBindMode(false) end;return false end
 if GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus() then
  self:PauseInputCapture();return false
 end
 if not capture or bindOwner~=panel then panel:SetPropagateKeyboardInput(true);return false end
 panel:SetPropagateKeyboardInput(false)
 if key=='ESCAPE' then self:SetBindMode(false);panel:SetPropagateKeyboardInput(false);return true end
 if ({SHIFT=true,CTRL=true,ALT=true,LSHIFT=true,RSHIFT=true,LCTRL=true,RCTRL=true,LALT=true,RALT=true})[key] then return true end
 if not bindTarget then note('Hover a spell icon, a spell in the list, or a movement action first.');return true end
 run(function()
  if InCombatLockdown() then self:SetBindMode(false);error('Finish binding outside combat.') end
  if self:Draft().spec~=draft.spec then self:SetBindMode(false);error('Specialization changed. Reopen Plan.') end
  local target=bindTarget
  if key=='DELETE' then
   if target.command then draft.movement[target.command]=nil else self:Clear(draft,target.id) end
  else
   local combo=(IsControlKeyDown() and 'CTRL-' or '')..(IsAltKeyDown() and 'ALT-' or '')..(IsShiftKeyDown() and 'SHIFT-' or '')..key
   if target.command then self:AssignMovement(draft,target.command,combo)
   else self:Rebind(draft,target.id,combo) end
  end
  if panel==compact then self:ShowCompact() else refresh() end
  note((key=='DELETE' and 'Cleared: ' or 'Draft binding updated: ')..target.name..'. Esc finishes; Preview then Apply.')
 end)
 return true
end
local function hoverTarget(b,resolve)
 b:HookScript('OnEnter',function()if capture then bindTarget=resolve();if bindTarget then note('Bind '..bindTarget.name..': press a combination. Delete clears; Esc finishes.') end end end)
 b:HookScript('OnLeave',function()bindTarget=nil end)
 b:EnableMouseWheel(true)
 b:HookScript('OnMouseWheel',function(_,delta)if capture and bindOwner then api:HandleBindInput(bindOwner,delta>0 and 'MOUSEWHEELUP' or 'MOUSEWHEELDOWN') end end)
 b:HookScript('OnMouseUp',function(_,mouse)
  local key=({MiddleButton='BUTTON3',Button4='BUTTON4',Button5='BUTTON5'})[mouse]
  if key and capture and bindOwner then api:HandleBindInput(bindOwner,key) end
 end)
end
local function keyTarget(k)
 local id=idAt(layers[layer]..k);local a=id and find(id)
 if a then return {id=id,name=a.name} end
 if layer==1 then for command,key in pairs(draft.movement) do if key==k then return {command=command,name=movementNames[command]} end end end
end
local function observeInput(panel)
 inputObservers[#inputObservers+1]=panel
 panel:EnableKeyboard(true);panel:SetPropagateKeyboardInput(true)
 panel:SetScript('OnKeyDown',function(_,key)
  if api:HandleBindInput(panel,key) then return end
  if not (GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()) then flashKey(key) end
 end)
 panel:EnableMouseWheel(true)
 panel:SetScript('OnMouseWheel',function(_,delta)if not capture then flashKey(delta>0 and 'MOUSEWHEELUP' or 'MOUSEWHEELDOWN') end end)
 panel:HookScript('OnHide',function()if bindOwner==panel then api:SetBindMode(false) end end)
 local mouseWasDown={}
 panel:SetScript('OnUpdate',function(_,elapsed)
  local typing=GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()
  if typing then api:PauseInputCapture() else panel:EnableKeyboard(true) end
  if capture and InCombatLockdown() then api:SetBindMode(false) end
  for glow,left in pairs(feedbackTimers) do
   left=left-elapsed;if left<=0 then glow:Hide();feedbackTimers[glow]=nil else feedbackTimers[glow]=left end
  end
  if IsMouseButtonDown and not capture then
   for i=3,5 do
    local down=IsMouseButtonDown(i==3 and 'MiddleButton' or 'Button'..i)
    if down and not mouseWasDown[i] then flashKey('BUTTON'..i) end
    mouseWasDown[i]=down
   end
  end
 end)
end
local function current()
 local d=api:Draft();if draft and d.spec~=draft.spec then error('Specialization changed. Reopen Plan.') end;draft=d
end
refresh=function()
 current();actions=api:Actions(draft)
 heading:SetText('Rebound / Plan — '..ReboundPlannerData[draft.spec].name)
 for _,b in ipairs(keyButtons) do
  local key=layers[layer]..b.key;local id=idAt(key);local a=id and find(id)
  local move;for command,k in pairs(draft.movement) do if k==b.key then move=command end end
  local caption=draft.excluded[b.key] and 'Blocked' or move and movementNames[move] or id and (draft.locks[id] and 'Locked' or not a and 'Parked' or '') or ''
  b:SetText('')
  b.keyLabel:SetText(b.displayLabel or b.key)
  b.caption:SetText(caption)
  local symbols={MOVEFORWARD='^',MOVEBACKWARD='v',TURNLEFT='<',TURNRIGHT='>',STRAFELEFT='<<',STRAFERIGHT='>>'}
  b.movementGlyph:SetText(move and symbols[move] or '')
  b.icon:SetTexture(a and texture(id) or nil)
  local chosen=selectedKey==key
  if chosen then b:SetBackdropBorderColor(.35,.85,1,1)
  elseif draft.excluded[b.key] then b:SetBackdropBorderColor(.65,.25,.25,1)
  elseif move then b:SetBackdropBorderColor(.3,.65,.55,1)
  else b:SetBackdropBorderColor(.3,.36,.44,1) end
  b:SetBackdropColor(chosen and .12 or .07,chosen and .23 or .1,chosen and .3 or .15,1)
 end
 for i,b in ipairs(layerButtons) do b:SetText((i==layer and '|cff66ddff' or '|cffbbbbbb')..({'Normal','Shift','Alt','Ctrl'})[i]..'|r') end
 local description='Click a key to assign movement or choose a spell on the right.'
 if selectedKey then
  local id=idAt(selectedKey);local move
  for command,key in pairs(draft.movement) do if key==selectedKey:match('([^-]+)$') then move=command end end
  description=selectedKey..'  /  '..(move and movementNames[move] or id and (find(id) and find(id).name or 'Parked talent') or 'Unassigned')
 end
 local missing=api:Unassigned(draft)
 selectionTitle:SetText(description..'  |  Unassigned: '..#missing..' (see Preview)')
 local filtered={};local query=(search or ''):lower()
 for _,a in ipairs(actions) do if a.name:lower():find(query,1,true) then filtered[#filtered+1]=a end end
 page=math.max(1,math.min(page,math.max(1,math.ceil(#filtered/14))))
 for i,b in ipairs(spellButtons) do
  local a=filtered[(page-1)*14+i];b.action=a
  if a then
   local key=draft.bindings[a.id]
   for slot,id in pairs(draft.utility) do if id==a.id then key='Utility '..slot end end
   local auto=api:ShouldRecommend(draft,a)
   b:SetText((selected==a.id and '> ' or '')..a.name:sub(1,27)..'  '..(key or (not auto and draft.included[a.id]==false and 'Excluded' or draft.included[a.id]==true and '+' or auto and 'Auto' or 'Optional')))
   b.icon:SetTexture(texture(a.id));b:Show()
  else b:Hide() end
 end
 modeButton:SetText(draft.mode=='raid' and 'Raid' or 'M+')
 mouseButton:SetText(draft.mouse and 'Mouse: 2 side keys' or 'Mouse: standard')
 petButton:SetText('Pet: '..draft.pet)
 serviceButton:SetText('Service: '..draft.servicePet)
 if draft.spec==265 or draft.spec==266 or draft.spec==267 then petButton:Show();serviceButton:Show() else petButton:Hide();serviceButton:Hide() end
 sharedButton:SetText(draft.shared==false and 'Role keys: off' or 'Role keys: on')
end
local function assign(id,key)
 current();actions=api:Actions(draft);if not find(id) then error('Spell is no longer available. Refresh Plan.') end
 api:Assign(draft,id,key);selected=nil;selectedKey=key;refresh();note('Draft saved: '..find(id).name..' → '..key..'. Preview & Apply when ready.')
end
local function keyClick(b,mouse)
 if capture then return end
 current();local key=layers[layer]..b.key;selectedKey=key
 local id=idAt(key)
 if mouse=='RightButton' then
  if id then draft.locks[id]=not draft.locks[id];refresh();note(draft.locks[id] and 'Spell locked.' or 'Spell unlocked.') end
 elseif selected and find(selected) then assign(selected,key)
 else selected=nil;refresh();note('Key selected: '..key..'. Choose a spell from the list, or use Clear / Block below.') end
end
local function movementWindow()
 local w=CreateFrame('Frame',nil,frame)
 w:SetSize(450,300);w:SetPoint('CENTER');w:SetFrameStrata('FULLSCREEN_DIALOG');w:EnableMouse(true)
 ReboundUI:Panel(w)
 local edits={}
 for i,command in ipairs(api.movementOrder) do
  local t=w:CreateFontString(nil,'OVERLAY','GameFontHighlight');t:SetPoint('TOPLEFT',16,-20-(i-1)*33);t:SetText(command)
  local e=CreateFrame('EditBox',nil,w,'InputBoxTemplate');e:SetSize(120,24);e:SetPoint('TOPLEFT',240,-15-(i-1)*33);e:SetAutoFocus(false);e:SetText(draft.movement[command] or '');edits[command]=e;ReboundUI:Input(e)
 end
 button(w,'Save movement',20,-240,170,28,function()
  current();local staged={movement={},bindings=draft.bindings,excluded=draft.excluded}
  for _,m in ipairs(api.movementOrder) do api:SetMovement(staged,m,edits[m]:GetText():upper():gsub('%s','')) end
  draft.movement=staged.movement;w:Hide();selected=nil;refresh()
 end)
 button(w,'Cancel',240,-240,120,28,function()w:Hide()end)
end
local function talentWindow()
 local w=CreateFrame('Frame',nil,frame)
 w:SetSize(790,340);w:SetPoint('CENTER');w:SetFrameStrata('FULLSCREEN_DIALOG');w:EnableMouse(true)
 ReboundUI:Panel(w)
 local staged={};for row,id in pairs(draft.talents) do staged[row]=id end
 local choices={}
 local function paint()for _,b in ipairs(choices) do b:SetText((staged[b.row]==b.id and '* ' or '')..b.label)end end
 for row,ts in ipairs(ReboundPlannerData[draft.spec].talents) do for col,t in ipairs(ts) do
  local b=button(w,t.name,15+(col-1)*255,-15-(row-1)*37,250,30,function()staged[row]=t.id;paint()end)
  b.row=row;b.id=t.id;b.label=t.name;choices[#choices+1]=b
 end end
 paint()
 button(w,'Keep planned talents',20,-290,220,28,function()
  current();draft.talents=staged;draft.talentSpells={};for row,id in pairs(staged) do draft.talentSpells[row]=id end
  draft.plannedTalents=true;w:Hide();selected=nil;refresh();note('Planned talents saved. Nothing learned yet; Preview & Apply confirms changes.')
 end)
 button(w,'Use current talents',270,-290,210,28,function()draft.plannedTalents=nil;w:Hide();selected=nil;refresh()end)
 button(w,'Cancel',540,-290,180,28,function()w:Hide()end)
end
function api:ShowEditor()
 if InCombatLockdown() then error('Open Plan outside combat.') end
 if ReboundBridgeFrame then ReboundBridgeFrame:Hide() end
 if not frame then
  frame=CreateFrame('Frame','ReboundPlannerFrame',UIParent);frame:SetSize(1400,760);frame:SetPoint('CENTER');frame:SetFrameStrata('DIALOG');frame:EnableMouse(true)
  ReboundUI:Panel(frame)
  frame:SetMovable(true);frame:SetClampedToScreen(true);frame:RegisterForDrag('LeftButton');frame:SetScript('OnDragStart',function(s)s:StartMoving()end);frame:SetScript('OnDragStop',function(s)s:StopMovingOrSizing()end)
  heading=frame:CreateFontString(nil,'OVERLAY','GameFontHighlightLarge');heading:SetPoint('TOPLEFT',22,-18)
  local close=CreateFrame('Button',nil,frame);close:SetPoint('TOPRIGHT',-5,-5);ReboundUI:Close(close,frame)
  nameInput=CreateFrame('EditBox',nil,frame,'InputBoxTemplate');nameInput:SetSize(180,26);nameInput:SetPoint('TOPLEFT',24,-55);nameInput:SetAutoFocus(false);nameInput:SetMaxLetters(80)
  nameInput:SetScript('OnTextChanged',function(self)if draft then draft.name=self:GetText()end end)
  modeButton=button(frame,'Raid',220,-55,70,26,function()current();api:Draft(draft.mode=='raid' and 'dungeon' or 'raid');api:ShowEditor()end)
  mouseButton=button(frame,'Mouse',300,-55,160,26,function()draft.mouse=not draft.mouse;refresh()end)
  petButton=button(frame,'Pet',470,-55,150,26,function()
   local pets={'none','felhunter','felguard','imp','voidwalker','succubus','doomguard','infernal'}
   for i,p in ipairs(pets) do if p==draft.pet then draft.pet=pets[i%#pets+1];break end end;refresh()
  end)
  for i,label in ipairs({'Normal','Shift','Alt','Ctrl'}) do layerButtons[i]=button(frame,label,24+(i-1)*105,-100,100,28,function()layer=i;selected=nil;selectedKey=nil;refresh()end)end
  serviceButton=button(frame,'Service',470,-100,150,28,function()
   local pets={'felhunter','felguard','imp','voidwalker','succubus'}
   for i,p in ipairs(pets) do if p==draft.servicePet then draft.servicePet=pets[i%#pets+1];break end end;refresh()
  end)
  local function keyStyle(b,width)
   b:SetNormalTexture('');b:SetPushedTexture('')
   b:SetBackdrop({bgFile='Interface/Buttons/WHITE8X8',edgeFile='Interface/Buttons/WHITE8X8',edgeSize=1})
   b.keyLabel=b:CreateFontString(nil,'OVERLAY','GameFontHighlight');b.keyLabel:SetPoint('TOPRIGHT',-5,-4);b.keyLabel:SetShadowColor(0,0,0,1);b.keyLabel:SetShadowOffset(1,-1)
   b.movementGlyph=b:CreateFontString(nil,'OVERLAY','GameFontHighlightLarge');b.movementGlyph:SetPoint('CENTER',0,2);b.movementGlyph:SetTextColor(.45,.8,.7)
   b.caption=b:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');b.caption:SetPoint('BOTTOM',0,7);b.caption:SetSize(width-8,22);b.caption:SetShadowColor(0,0,0,1);b.caption:SetShadowOffset(1,-1)
   b.icon=b:CreateTexture(nil,'ARTWORK');b.icon:SetPoint('TOPLEFT',3,-3);b.icon:SetPoint('BOTTOMRIGHT',-3,3);b.icon:SetTexCoord(.08,.92,.08,.92)
  end
  -- Full keyboard silhouette. Unsupported/system keys are read-only, never fake bindings.
  local layout={}
  local function cap(key,label,x,y,width,modifier)
   layout[#layout+1]={key=key,label=label or key,x=x,y=y,w=width or 49,modifier=modifier}
  end
  cap('ESCAPE','Esc',24,145)
  for i=1,12 do cap('F'..i,nil,125+(i-1)*51+math.floor((i-1)/4)*16,145) end
  local function row(y,entries)
   local x=24
   for _,entry in ipairs(entries) do
    local key,label,width,modifier
    if type(entry)=='table' then key,label,width,modifier=unpack(entry) else key=entry end
    cap(key,label,x,y,width,modifier);x=x+(width or 49)+3
   end
  end
  row(207,{{'GRAVE','`'},'1','2','3','4','5','6','7','8','9','0',{'MINUS','-'},{'EQUALS','='},{'BACKSPACE','Backspace',101}})
  row(259,{{'TAB','Tab',75},'Q','W','E','R','T','Y','U','I','O','P',{'LBRACKET','['},{'RBRACKET',']'},{'BACKSLASH','\\',75}})
  row(311,{{'CAPSLOCK','Caps',88},'A','S','D','F','G','H','J','K','L',{'SEMICOLON',';'},{'QUOTE',"'"},{'ENTER','Enter',114}})
  row(363,{{'LSHIFT','Shift',114,2},'Z','X','C','V','B','N','M',{'COMMA',','},{'PERIOD','.'},{'SLASH','/'},{'RSHIFT','Shift',140,2}})
  row(415,{{'LCTRL','Ctrl',75,4},{'LWIN','Win',49},{'LALT','Alt',75,3},{'SPACE','Space',335},{'RALT','Alt',75,3},{'MENU','Menu',75},{'RCTRL','Ctrl',75,4}})
  for i,key in ipairs({'INSERT','HOME','PAGEUP','DELETE','END','PAGEDOWN'}) do
   cap(key,({ 'Ins','Home','PgUp','Del','End','PgDn'})[i],830+((i-1)%3)*52,207+math.floor((i-1)/3)*52)
  end
  cap('UP','Up',882,363);cap('LEFT','Left',830,415);cap('DOWN','Down',882,415);cap('RIGHT','Right',934,415)
  cap('MOUSEWHEELUP','Wheel +',1000,207,64);cap('BUTTON3','Mouse 3',1000,259,64);cap('MOUSEWHEELDOWN','Wheel -',1000,311,64)
  cap('BUTTON4','Mouse 4',1000,363,64);cap('BUTTON5','Mouse 5',1000,415,64)
  for _,entry in ipairs(layout) do
   local k=entry.key
   local supported=ReboundImportAPI.IsValidKey(k)
   local b=button(frame,k,entry.x,-entry.y,entry.w,49,function(self,mouse)
    flashKey(k)
    if entry.modifier then layer=entry.modifier;selected=nil;selectedKey=nil;refresh()
    elseif supported then keyClick(self,mouse)
    else note(k=='F8' and 'F8 is reserved for Learning UI visibility.' or entry.label..' is shown for keyboard context; editing this system key is not supported yet.') end
   end)
   b.layout=entry;b.key=k;b.displayLabel=entry.label;b:RegisterForClicks('LeftButtonUp','RightButtonUp')
   b:EnableKeyboard(false)
   keyStyle(b,entry.w)
   feedbackSurface(b,k)
   if not supported then
    b.keyLabel:SetText(entry.label);b:SetBackdropColor(.04,.06,.08,1);b:SetBackdropBorderColor(.15,.2,.25,1)
    b.keyLabel:SetTextColor(.45,.5,.55)
   end
   b:SetScript('OnEnter',function(self)
    GameTooltip:SetOwner(self,'ANCHOR_RIGHT');local id=idAt(layers[layer]..self.key)
    GameTooltip:SetText(id and (find(id) and find(id).name or 'Unavailable talent assignment') or k=='F8' and 'F8: Learning UI visibility' or not supported and 'System key / modifier' or 'Click this key, then choose a spell or movement action')
    GameTooltip:AddLine('Bind keys: hover this action and press a key. Right click outside bind mode: lock / unlock.',1,1,1,true);GameTooltip:Show()
   end)
   b:SetScript('OnLeave',function()GameTooltip:Hide()end)
   hoverTarget(b,function()return keyTarget(k)end)
   b:SetScript('OnReceiveDrag',function(self)
    run(function()if capture then return end;if not supported then error('This key is read-only.') end;local kind,_,_,id=GetCursorInfo();if kind~='spell' or not id then error('Drag a learned player spell or choose it from the list.') end;assign(id,layers[layer]..self.key);ClearCursor()end)
   end)
   if supported then keyButtons[#keyButtons+1]=b end
  end
  searchInput=CreateFrame('EditBox',nil,frame,'InputBoxTemplate');searchInput:SetSize(285,26);searchInput:SetPoint('TOPLEFT',1085,-55);searchInput:SetAutoFocus(false)
  searchInput:SetScript('OnTextChanged',function(self)search=self:GetText();page=1;if draft then refresh()end end)
  for i=1,14 do
   local b=button(frame,'',1110,-94-(i-1)*30,265,28,function(self,mouse)
    local a=self.action;if not a or capture then return end
    if mouse=='RightButton' then
     if draft.locks[a.id] then error('Unlock this spell first.') end
     draft.included[a.id]=not api:ShouldRecommend(draft,a)
     draft.explicitExcluded=draft.explicitExcluded or {};draft.explicitExcluded[a.id]=not draft.included[a.id] or nil
     if not draft.included[a.id] then draft.bindings[a.id]=nil end
    else if not selectedKey then note('Click a keyboard key first, or use Bind keys and hover this spell.');return end;assign(a.id,selectedKey);selectedKey=nil end
    refresh();note('Choose a key. Right click a spell to include/exclude it from Generate.')
   end)
   hoverTarget(b,function()local a=b.action;return a and {id=a.id,name=a.name}end)
   b:RegisterForClicks('LeftButtonUp','RightButtonUp');b:RegisterForDrag('LeftButton')
   b:SetScript('OnDragStart',function(self)if not capture and self.action and self.action.id>0 then PickupSpell(self.action.id)end end)
   b.icon=b:CreateTexture(nil,'OVERLAY');b.icon:SetSize(24,24);b.icon:SetPoint('RIGHT',b,'LEFT',-3,0);spellButtons[i]=b
  end
  button(frame,'Previous',1085,-550,135,26,function()page=math.max(1,page-1);refresh()end)
  button(frame,'Next',1230,-550,135,26,function()page=page+1;refresh()end)
  selectionTitle=frame:CreateFontString(nil,'OVERLAY','GameFontHighlight');selectionTitle:SetPoint('TOPLEFT',24,-480);selectionTitle:SetSize(590,24);selectionTitle:SetJustifyH('LEFT')
  for i,command in ipairs({'STRAFELEFT','STRAFERIGHT','MOVEFORWARD','TURNLEFT','TURNRIGHT','MOVEBACKWARD'}) do
   local movementButton=button(frame,movementNames[command],24+((i-1)%3)*196,-510-math.floor((i-1)/3)*32,188,28,function()
    if capture then return end
    current();if not selectedKey then error('Click a keyboard key first, then choose its movement action.') end
    if layer~=1 then error('Movement uses the Normal layer. Select Normal and click a key.') end
    api:AssignMovement(draft,command,selectedKey);selected=nil;refresh();note(selectedKey..' → '..movementNames[command]..'. Saved in draft; Preview & Apply when ready.')
   end)
   hoverTarget(movementButton,function()return {command=command,name=movementNames[command]}end)
  end
  button(frame,'Clear key',650,-510,120,28,function()if not selectedKey then error('Select a key first.')end;local id=idAt(selectedKey);if id then api:Clear(draft,id)end;for command,key in pairs(draft.movement) do if key==selectedKey then draft.movement[command]=nil end end;selected=nil;refresh()end)
  button(frame,'Block / unblock',780,-510,150,28,function()
   if not selectedKey then error('Select a key first.')end
   local key=selectedKey:match('([^-]+)$')
   for _,k in pairs(draft.bindings) do if k:match('([^-]+)$')==key then error('Clear assignments on this physical key before blocking.')end end
   for _,k in pairs(draft.movement) do if k==key then error('Remove the movement assignment first.')end end
   draft.excluded[key]=not draft.excluded[key];refresh()
  end)
  bindButtons[#bindButtons+1]=button(frame,'Bind keys',650,-548,150,28,function()api:SetBindMode(not capture,frame)end)
  button(frame,'Save',650,-595,120,28,function()api:ShowSaveMenu()end)
  button(frame,'Utility bar',910,-595,150,28,function()api:ShowUtility()end)
  button(frame,'Practice',1100,-600,180,28,function()frame:Hide();ReboundMechanicTests:Show()end)
  button(frame,'Restore previous draft',810,-55,200,26,function()api:RestoreDraftBeforeLoad();api:ShowEditor();note('Previous draft restored; game state is unchanged.')end)
  button(frame,'Edit active set',650,-55,150,26,function()api:LoadActive();api:ShowEditor();note('Loaded the last applied Rebound set. Manual in-game changes after Apply are not captured.')end)
  button(frame,'Movement',24,-595,120,28,movementWindow)
  button(frame,'Talents',154,-595,120,28,talentWindow)
  button(frame,'Refresh spells',284,-595,150,28,function()selected=nil;selectedKey=nil;refresh()end)
  sharedButton=button(frame,'Role keys',444,-595,160,28,function()draft.shared=draft.shared==false;refresh();note('Role keys reserve common shortcuts (e.g. Shift-R interrupt). Turn off for strict Normal → Shift → Alt → Ctrl allocation.')end)
  message=frame:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');message:SetPoint('TOPLEFT',24,-635);message:SetSize(940,44);message:SetJustifyH('LEFT')
  button(frame,'Generate',24,-700,150,32,function()
   current();actions=api:Actions(draft);api:Generate(draft,actions);selected=nil;selectedKey=nil;refresh()
   local utilityIds={};for _,id in pairs(draft.utility) do utilityIds[id]=true end
   local missing=0;for _,a in ipairs(actions) do if not utilityIds[a.id] and api:ShouldRecommend(draft,a) and not draft.bindings[a.id] then missing=missing+1 end end
   note('Draft generated; locks and blocked keys preserved. Unassigned recommended actions: '..missing..'. Review before Apply.')
  end)
  button(frame,'Preview',190,-700,180,32,function()api:PreviewPlan()end)
  button(frame,'Import / settings',550,-700,180,32,function()frame:Hide();ReboundBridgeFrame:Show()end)
  button(frame,'Compact view',1100,-700,180,32,function()api:ShowCompact()end)
  button(frame,'Reset draft',795,-700,170,32,function()
   current()
   local w=CreateFrame('Frame',nil,frame);w:SetSize(420,135);w:SetPoint('CENTER');w:SetFrameStrata('FULLSCREEN_DIALOG');w:EnableMouse(true)
   ReboundUI:Panel(w)
   local t=w:CreateFontString(nil,'OVERLAY','GameFontHighlight');t:SetPoint('TOPLEFT',15,-20);t:SetSize(390,45);t:SetText('Reset this spec draft? Saved sets and game bindings stay unchanged. Current movement keys will be read again.')
   button(w,'Reset',20,-85,170,28,function()current();api:Reset(draft);w:Hide();api:Show()end)
   button(w,'Cancel',230,-85,170,28,function()w:Hide()end)
  end)
  frame:SetScript('OnHide',function()nameInput:ClearFocus();searchInput:ClearFocus()end)
  observeInput(frame)
 end
 api:SetBindMode(false);draft=nil;selected=nil;selectedKey=nil;layer=1;page=1;search=''
 if GetScreenHeight and GetScreenWidth then frame:SetScale(math.min(1,(GetScreenHeight()-40)/760,(GetScreenWidth()-40)/1400)) end
 if ReboundUI then ReboundUI:Panel(frame);ReboundUI:Input(nameInput);ReboundUI:Input(searchInput) end
 current();nameInput:SetText(draft.name);searchInput:SetText('');refresh();frame:Show()
 note('Click a key, then choose Strafe / Turn / Move below or a spell on the right. Cyan = selected; green = movement. Changes stay in draft until Apply.')
end

-- Compact draft preview: occupied keys only, keyboard positions retained.
-- Editing remains explicit; this is not a secure combat action bar.
function api:Show()
 self:ShowEditor()
 self:ShowCompact()
end
function api:ShowCompact()
 current();actions=self:Actions(draft)
 if not compact then
  compact=CreateFrame('Frame','ReboundCompactPlanner',UIParent)
  compact:SetPoint('CENTER');compact:SetFrameStrata('DIALOG');compact:EnableMouse(true)
  compact:SetBackdrop({bgFile='Interface/AddOns/ReboundBridge/ThemeSurface',edgeFile='Interface/Buttons/WHITE8X8',edgeSize=1})
  compact:SetBackdropColor(.035,.05,.065,.88);compact:SetBackdropBorderColor(.26,.32,.36,.9)
  compact:SetMovable(true);compact:SetClampedToScreen(true);compact:RegisterForDrag('LeftButton')
  compact:SetScript('OnDragStart',function(s)s:StartMoving()end);compact:SetScript('OnDragStop',function(s)s:StopMovingOrSizing()end)
  local title=compact:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');title:SetPoint('TOPLEFT',16,-16);title:SetText('REBOUND / DRAFT')
  local close=CreateFrame('Button',nil,compact);close:SetPoint('TOPRIGHT',-5,-5);ReboundUI:Close(close,compact)
  bindButtons[#bindButtons+1]=button(compact,'Bind keys',270,-6,150,28,function()api:SetBindMode(not capture,compact)end)
  button(compact,'Edit keys',16,-44,118,32,function()compact:Hide();api:ShowEditor()end)
  button(compact,'Preview',142,-44,118,32,function()api:PreviewPlan()end)
  button(compact,'Generate',268,-44,118,32,function()current();api:Generate(draft,api:Actions(draft));api:ShowCompact()end)
  for i,label in ipairs({'Normal','Shift','Alt','Ctrl'}) do
   compactLayers[i]=button(compact,label,16+(i-1)*126,-88,118,28,function()layer=i;api:ShowCompact()end)
  end
  button(compact,'Save',394,-44,118,32,function()api:ShowSaveMenu()end)
  compactHint=compact:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');compactHint:SetPoint('BOTTOMLEFT',10,8)
  compactHint:SetSize(496,36);compactHint:SetJustifyH('LEFT');compactHint:SetText('Bind keys: hover an action and press a key. Empty keys stay visible. Utility stays separate.')
  local practice=button(compact,'Practice',0,0,118,32,function()compact:Hide();ReboundMechanicTests:Show()end);practice:ClearAllPoints();practice:SetPoint('BOTTOMRIGHT',-142,16)
  local utility=button(compact,'Utility',0,0,118,32,function()compact:Hide();api:ShowEditor();api:ShowUtility()end);utility:ClearAllPoints();utility:SetPoint('BOTTOMRIGHT',-16,16)
  for _,source in ipairs(keyButtons) do
   local k=source.key
   local b=CreateFrame('Button',nil,compact);b:SetSize(38,38)
   b:SetBackdrop({bgFile='Interface/Buttons/WHITE8X8',edgeFile='Interface/Buttons/WHITE8X8',edgeSize=1})
   b:SetBackdropColor(.045,.065,.08,.9);b:SetBackdropBorderColor(.26,.3,.32,1)
   b.icon=b:CreateTexture(nil,'ARTWORK');b.icon:SetPoint('TOPLEFT',1,-1);b.icon:SetPoint('BOTTOMRIGHT',-1,1);b.icon:SetTexCoord(.07,.93,.07,.93)
   b.label=b:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');b.label:SetPoint('TOPRIGHT',-2,-2);b.label:SetShadowColor(0,0,0,1);b.label:SetShadowOffset(1,-1)
   b.glyph=b:CreateFontString(nil,'OVERLAY','GameFontHighlightLarge');b.glyph:SetPoint('CENTER');b.glyph:SetTextColor(.4,.65,.6)
   b:SetScript('OnClick',function()
    if capture then return end
    local chosenLayer=layer;compact:Hide();api:ShowEditor();layer=chosenLayer;selectedKey=layers[layer]..k;selected=nil;refresh()
   end)
   b:SetScript('OnEnter',function(self)
    GameTooltip:SetOwner(self,'ANCHOR_RIGHT');GameTooltip:SetText(self.description or k);GameTooltip:AddLine('Click to edit this assignment.',.7,.8,.8);GameTooltip:Show()
   end)
   b:SetScript('OnLeave',function()GameTooltip:Hide()end)
   hoverTarget(b,function()return keyTarget(k)end)
   feedbackSurface(b,k)
   compactKeys[k]=b
  end
  observeInput(compact)
 end
 -- Use occupied keys across all layers to keep geometry stable when switching.
 local occupied,rows,minX,maxX={}, {},nil,nil
 for _,source in ipairs(keyButtons) do
  local k=source.key;local used=({['1']=true,['2']=true,['3']=true,['4']=true,['5']=true,Q=true,W=true,E=true,R=true,T=true,A=true,S=true,D=true,F=true,G=true,Z=true,X=true,C=true,V=true})[k]==true
  for _,key in pairs(draft.bindings) do if key:match('([^-]+)$')==k then used=true end end
  for _,key in pairs(draft.movement) do if key==k then used=true end end
  if used then
   occupied[k]=true
   if not k:find('BUTTON') and not k:find('MOUSEWHEEL') then
    local x=source.layout.x;minX=math.min(minX or x,x);maxX=math.max(maxX or x,x);rows[source.layout.y]=true
   end
  end
 end
 local sorted={};for y in pairs(rows) do sorted[#sorted+1]=y end;table.sort(sorted)
 local rowIndex={};for i,y in ipairs(sorted) do rowIndex[y]=i end
 local mainWidth=minX and (maxX-minX)*.78+38 or 200
 local mouseRow=0
 local mousePositions={}
 for _,source in ipairs(keyButtons) do
  local k=source.key
  if occupied[k] and (k:find('BUTTON') or k:find('MOUSEWHEEL')) then mousePositions[k]=mouseRow;mouseRow=mouseRow+1 end
 end
 for _,source in ipairs(keyButtons) do
  local k=source.key;local b=compactKeys[k];local id=idAt(layers[layer]..k);local a=id and find(id);local move
  if layer==1 then for action,key in pairs(draft.movement) do if key==k then move=action end end end
  if occupied[k] then
   local x,y
   if k:find('BUTTON') or k:find('MOUSEWHEEL') then x=mainWidth+28;y=132+mousePositions[k]*40
   else x=12+(source.layout.x-minX)*.78;y=132+(rowIndex[source.layout.y]-1)*40 end
   b:ClearAllPoints();b:SetPoint('TOPLEFT',x,-y)
   b.icon:SetTexture(a and texture(id) or nil)
   b.label:SetText(k:gsub('BUTTON','M'):gsub('MOUSEWHEELUP','W+'):gsub('MOUSEWHEELDOWN','W-'))
   local symbols={MOVEFORWARD='^',MOVEBACKWARD='v',TURNLEFT='<',TURNRIGHT='>',STRAFELEFT='<<',STRAFERIGHT='>>'}
   b.glyph:SetText(move and symbols[move] or '')
   b.description=(layers[layer]..k)..' / '..(a and a.name or move and movementNames[move] or 'Unassigned');b:Show()
  else b:Hide() end
 end
 local width=math.max(528,mainWidth+(mouseRow>0 and 80 or 24))
 local utilityTop=132+math.max(#sorted,mouseRow,1)*40+8
 local utilityCount=0
 for slot=1,12 do
  local id=draft.utility[slot]
  local b=compactUtility[slot]
  if id then
   if not b then
    b=ReboundUI:NewButton(compact);b:SetSize(38,38)
    b.icon=b:CreateTexture(nil,'ARTWORK');b.icon:SetPoint('TOPLEFT',1,-1);b.icon:SetPoint('BOTTOMRIGHT',-1,1);b.icon:SetTexCoord(.07,.93,.07,.93)
    b.label=b:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');b.label:SetPoint('TOPRIGHT',-2,-2);b.label:SetShadowColor(0,0,0,1);b.label:SetShadowOffset(1,-1)
    b:SetScript('OnClick',function()compact:Hide();api:ShowUtility()end)
    b:SetScript('OnEnter',function(self)GameTooltip:SetOwner(self,'ANCHOR_RIGHT');GameTooltip:SetText(self.description);GameTooltip:AddLine('Draft / no key. Preview then Apply to install.',.7,.8,.8);GameTooltip:Show()end)
    b:SetScript('OnLeave',function()GameTooltip:Hide()end)
    compactUtility[slot]=b
   end
   b:ClearAllPoints();b:SetPoint('TOPLEFT',16+(utilityCount%6)*44,-utilityTop-28-math.floor(utilityCount/6)*44)
   b.icon:SetTexture(type(id)=='table' and (id.icon or 'Interface/Icons/INV_Misc_QuestionMark') or type(id)=='number' and texture(id) or 'Interface/Icons/Spell_Arcane_PortalStormWind')
   b.label:SetText(slot);b.description='Utility '..slot..' / '..(type(id)=='table' and (id.displayName or id.name) or type(id)=='string' and id or GetSpellInfo(id) or tostring(id));b:Show()
   utilityCount=utilityCount+1
  elseif b then b:Hide() end
 end
 if not compactUtilityLabel then compactUtilityLabel=compact:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall') end
 compactUtilityLabel:ClearAllPoints();compactUtilityLabel:SetPoint('TOPLEFT',16,-utilityTop);compactUtilityLabel:SetSize(width-32,20);compactUtilityLabel:SetJustifyH('LEFT')
 compactUtilityLabel:SetText(utilityCount>0 and ('UTILITY / '..utilityCount..' actions - no key') or 'UTILITY / Empty')
 local missing=api:Unassigned(draft);local talents=0;for _,a in ipairs(missing) do if a.talent then talents=talents+1 end end
 local statusTop=utilityTop+28+math.ceil(utilityCount/6)*44+12
 if not compactSummary then compactSummary=compact:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall') end
 compactSummary:ClearAllPoints();compactSummary:SetPoint('TOPLEFT',16,-statusTop);compactSummary:SetSize(width-32,28);compactSummary:SetJustifyH('LEFT')
 compactSummary:SetText('Unassigned: '..#missing..' / Talent actions: '..talents..' - see Preview')
 compactHint:ClearAllPoints();compactHint:SetPoint('TOPLEFT',16,-statusTop-32);compactHint:SetSize(width-32,36)
 local height=statusTop+120
 compact:SetSize(width,height)
 if GetScreenWidth then compact:SetScale(math.min(1,(GetScreenWidth()-40)/width,(GetScreenHeight()-40)/height)) end
 for i,b in ipairs(compactLayers) do b:SetText((i==layer and '|cff77ddee' or '|cff88999a')..({'Normal','Shift','Alt','Ctrl'})[i]..'|r') end
 frame:Hide();compact:Show()
end

function api:ShowSaveAs()
 current()
 local w=dialog(nil,440,176)
 local label=w:CreateFontString(nil,'OVERLAY','GameFontHighlight');label:SetPoint('TOPLEFT',18,-18);label:SetText('Save a new set (does not apply it)');label:SetSize(400,30);dialogStatus=label;w:HookScript('OnHide',function()if dialogStatus==label then dialogStatus=nil end end)
 local input=CreateFrame('EditBox',nil,w,'InputBoxTemplate');input:SetSize(400,28);input:SetPoint('TOPLEFT',20,-50);input:SetAutoFocus(false);input:SetMaxLetters(80);input:SetText(draft.name..' copy');ReboundUI:Input(input)
 button(w,'Save new set',20,-120,192,32,function()current();api:SaveDraft(draft,input:GetText(),true);w:Hide();nameInput:SetText(draft.name);note('New set saved; the original set is unchanged.')end)
 button(w,'Cancel',220,-120,192,32,function()w:Hide()end)
end
function api:ShowUtility(onDone)
 current()
 local w=dialog(nil,760,656)
 frame:Hide();if compact then compact:Hide() end
 local chosen,utilityPage,query=nil,1,''
 local destination,source
 local liveUI=onDone and ReboundNativeWorkspace
 local slots,list={},{}
 local title=w:CreateFontString(nil,'OVERLAY','GameFontHighlightLarge');title:SetPoint('TOPLEFT',18,-18);title:SetText('Utility / Bar 6 — no key required')
 local hint=w:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');hint:SetPoint('TOPLEFT',18,-48);hint:SetSize(380,50);hint:SetJustifyH('LEFT');hint:SetText(liveUI and 'Choose a free button and an action in either order. Changes are live. Right-click clears a Rebound action.' or 'Select a spell and slot. Right click clears. Mounts and macros fill a free slot. Apply from the main Preview.')
 dialogStatus=hint;w:HookScript('OnHide',function()if dialogStatus==hint then dialogStatus=nil end end)
 w:HookScript('OnShow',function()dialogStatus=hint end)
 local function name(id)return type(id)=='table' and (id.displayName or id.name) or type(id)=='string' and id or GetSpellInfo(id) or ('Spell '..id)end
 local function paint()
  current()
  for slot,b in ipairs(slots) do
   local id=draft.utility[slot];local label=id and name(id) or 'Empty'
   local icon
   if liveUI then
    local live=ReboundGuide:ReadWorkspaceAction(12+slot)
    id=nil;label='Empty'
    if live.kind then
     label=live.name or live.kind
     if ReboundGuide:UtilityOwned(slot,live) and draft.utility[slot] then label=name(draft.utility[slot]) end
     icon=GetActionTexture(12+slot)
    elseif GetBindingKey('ELVUIBAR6BUTTON'..slot) then label='Reserved' end
   end
   if #label>22 then label=label:sub(1,19)..'...' end;b:SetText(((destination==slot or source==slot) and '> ' or '')..slot..'\n'..label)
   b.icon:SetTexture(icon or (id and (type(id)=='table' and (id.icon or 'Interface/Icons/INV_Misc_QuestionMark') or type(id)=='number' and texture(id) or 'Interface/Icons/Spell_Arcane_PortalStormWind') or nil))
  end
  local candidates={}
  if liveUI then
   for i=1,12 do
    local v=draft.utility[i]
    if type(v)=='table' and name(v):lower():find(query,1,true) then
     candidates[#candidates+1]={id=v,name='Saved / '..name(v)}
    end
   end
  end
  for _,a in ipairs(api:Actions(draft)) do if a.id>0 and a.name:lower():find(query,1,true) then candidates[#candidates+1]=a end end
  utilityPage=math.max(1,math.min(utilityPage,math.max(1,math.ceil(#candidates/12))))
  for i,b in ipairs(list) do
   local a=candidates[(utilityPage-1)*12+i];b.action=a
   if a then b:SetText((chosen==a.id and '> ' or '')..a.name);b:Show() else b:Hide() end
  end
 end
 local function place(slot,value,from)
  current()
  liveUI:PlaceUtility(slot,value,from)
  chosen,destination,source=nil,nil,nil
  paint()
  hint:SetText(value and ('Bar 6 / '..slot..'  -  '..name(value)) or ('Cleared button '..slot..'.'))
 end
 local function selectAction(value)
  current()
  if liveUI and destination then place(destination,value);return end
  chosen=value;source=nil
  hint:SetText(name(value)..' selected. Click an empty button.')
  paint()
 end
 local search=CreateFrame('EditBox',nil,w,'InputBoxTemplate');search:SetSize(320,26);search:SetPoint('TOPLEFT',420,-65);search:SetAutoFocus(false);ReboundUI:Input(search)
 search:SetScript('OnTextChanged',function(self)query=self:GetText():lower();utilityPage=1;if #slots==12 then paint()end end)
 for slot=1,12 do
  local b=button(w,'',18+((slot-1)%4)*94,-105-math.floor((slot-1)/4)*96,88,88,function(_,mouse)
   current()
   if liveUI then
    if mouse=='RightButton' then place(slot,nil);return end
    if destination==slot or source==slot then
     chosen,destination,source=nil,nil,nil;hint:SetText('Selection cleared.');paint();return
    end
    if chosen then place(slot,chosen,source);return end
    local live=ReboundGuide:ReadWorkspaceAction(12+slot)
    if live.kind then
     if not ReboundGuide:UtilityOwned(slot,live) or not draft.utility[slot] then error('Occupied. Choose an empty button.') end
     source,chosen,destination=slot,draft.utility[slot],nil
     hint:SetText('Click an empty button to move '..name(chosen)..'.')
    else
     if ReboundGuide:UtilityBound(slot) then error('Reserved shortcut. Choose an empty button.') end
     destination=slot;hint:SetText('Button '..slot..' selected. Choose a spell, mount or macro.')
    end
    paint();return
   end
   if mouse=='RightButton' then draft.utility[slot]=nil
   else
    if not chosen and draft.utility[slot] then chosen=draft.utility[slot];hint:SetText('Selected '..name(chosen)..'. Click an empty slot to move it; Macro draft opens its text.');paint();return end
    if not chosen then error('Select a spell, mount or macro first.') end
    api:PlaceUtility(draft,slot,chosen)
   end
   paint();refresh()
  end)
  b:RegisterForClicks('LeftButtonUp','RightButtonUp')
  local text=b:GetFontString();if text then text:SetWordWrap(true);text:SetHeight(64) end
  b.icon=b:CreateTexture(nil,'ARTWORK');b.icon:SetPoint('TOPLEFT',4,-4);b.icon:SetPoint('BOTTOMRIGHT',-4,4);b.icon:SetAlpha(.35)
  b:SetScript('OnReceiveDrag',function()run(function()
   local kind,_,_,id=GetCursorInfo()
   if kind~='spell' or not id then error('Drag a learned player spell.')end
   current()
   if liveUI then ClearCursor();place(slot,id);return end
   api:PlaceUtility(draft,slot,id);ClearCursor();paint();refresh()
  end)end)
  slots[slot]=b
 end
 for i=1,12 do
  list[i]=button(w,'',420,-112-(i-1)*36,320,32,function(b)if b.action then selectAction(b.action.id) end end)
 end
 button(w,'Previous spells',420,-552,156,32,function()utilityPage=utilityPage-1;paint()end)
 button(w,'Next spells',584,-552,156,32,function()utilityPage=utilityPage+1;paint()end)
 if draft.spec==62 or draft.spec==63 or draft.spec==64 then
  button(w,'Teleport menu',18,-412,182,32,function()selectAction('TELEPORT')end)
  button(w,'Portal menu',208,-412,182,32,function()selectAction('PORTAL')end)
 end
 local function add(row)
  if liveUI then selectAction(row);return end
  current();local slot=api:AddUtility(draft,row);chosen=row;paint();refresh()
  hint:SetText('Draft '..slot..': '..name(row)..'. Included in your plan.')
 end
 button(w,'Mounts',18,-456,182,32,function()
  api:ShowMountPicker(add,w)
 end)
 button(w,'Macro draft',208,-456,182,32,function()
  api:ShowMacroDraft(add,w,type(chosen)=='table' and chosen or nil)
 end)
 button(w,'Done',584,-600,156,32,function()w:Hide();selected=nil;selectedKey=nil;if onDone then onDone() else api:ShowCompact() end end)
 paint()
end

function api:ShowMacroDraft(onSelected,parent,initial)
 local w=dialog(parent,660,492)
 local title=w:CreateFontString(nil,'OVERLAY','GameFontHighlightLarge');title:SetPoint('TOPLEFT',24,-20);title:SetText('Utility macro')
 local info=w:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');info:SetPoint('TOPLEFT',24,-52);info:SetSize(612,44);info:SetJustifyH('LEFT');info:SetText('Name: max 16 bytes. Body: max 255 bytes. Existing personal macros are never overwritten; use a new name for a changed body.')
 local name=CreateFrame('EditBox',nil,w,'InputBoxTemplate');name:SetPoint('TOPLEFT',24,-104);name:SetSize(612,28);name:SetAutoFocus(false);name:SetText(initial and initial.name or 'RB_Utility');ReboundUI:Input(name)
 local scroll=CreateFrame('ScrollFrame',nil,w,'UIPanelScrollFrameTemplate');scroll:SetPoint('TOPLEFT',24,-144);scroll:SetSize(588,180)
 local body=CreateFrame('EditBox',nil,scroll);body:SetWidth(580);body:SetMultiLine(true);body:SetAutoFocus(false);body:SetFontObject(ChatFontNormal);body:SetMaxLetters(255);body:SetText(initial and initial.body or '#showtooltip\n/use 13');ReboundUI:Input(body);scroll:SetScrollChild(body)
 w:HookScript('OnHide',function()name:ClearFocus();body:ClearFocus()end)
 local function template(label,x,slot)button(w,label,x,-344,147,32,function()name:SetText('RB_Use'..slot);body:SetText('#showtooltip '..slot..'\n/use '..slot)end)end
 template('Belt',24,6);template('Cloak',179,15);template('Trinket 1',334,13);template('Trinket 2',489,14)
 button(w,'Trinket burst',24,-384,190,32,function()name:SetText('RB_Trinkets');body:SetText('#showtooltip 13\n/use 13\n/use 14');info:SetText('Uses equipped slots 13 then 14. Shared cooldowns may prevent the second use. Add your chosen /cast burst spell below if desired; no automatic rotation.')end)
 button(w,'Use draft',24,-436,302,32,function()
  local ok,row=pcall(api.CustomUtilityMacro,api,name:GetText(),body:GetText())
  if not ok then info:SetText(tostring(row));return end
  local added,err=pcall(onSelected,row);if not added then info:SetText(tostring(err));return end;w:Hide()
 end)
 button(w,'Cancel',334,-436,302,32,function()w:Hide()end)
end
function api:ShowMountPicker(onSelected,parent)
 current();local mounts=self:CollectedMounts();local mountPage,query=1,''
 local w=dialog(parent,720,704)
 local title=w:CreateFontString(nil,'OVERLAY','GameFontHighlightLarge');title:SetPoint('TOPLEFT',24,-24);title:SetText('Collected mounts')
 local hint=w:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');hint:SetPoint('TOPLEFT',24,-56);hint:SetSize(672,32);hint:SetJustifyH('LEFT');hint:SetText('Right click a mount: Ground / Flying / Aquatic. These are your preferred roles; local riding and zone restrictions still apply.')
 local prefs=w:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');prefs:SetPoint('TOPLEFT',24,-576);prefs:SetSize(672,48);prefs:SetJustifyH('LEFT')
 local rows={};local menu
 local function paint()
  local filtered={};for _,m in ipairs(mounts) do if m.name:lower():find(query,1,true) then filtered[#filtered+1]=m end end
  mountPage=math.max(1,math.min(mountPage,math.max(1,math.ceil(#filtered/12))))
  for i,b in ipairs(rows) do
   local m=filtered[(mountPage-1)*12+i];b.mount=m
   if m then b:SetText(m.name..(m.usable and '' or ' (unavailable here)'));b.icon:SetTexture(m.icon);b:Show() else b:Hide() end
  end
  local text={};for _,role in ipairs({'ground','flying','water'}) do local m=(draft.mountChoices or {})[role];text[#text+1]=role..': '..(m and m.name or 'not selected') end
  prefs:SetText(table.concat(text,'\n'))
 end
 local function choose(m,b)
  if menu then menu:Hide() end
  menu=dialog(w,360,210)
  local title=menu:CreateFontString(nil,'OVERLAY','GameFontHighlight');title:SetPoint('TOPLEFT',16,-16);title:SetSize(328,28);title:SetText(m.name)
  for i,role in ipairs({'ground','flying','water'}) do
   button(menu,({'Use as ground mount','Use as flying mount','Use as aquatic mount'})[i],16,-52-(i-1)*36,328,32,function()
    current();local ok,row=pcall(api.MountMacro,api,draft,m.id,role)
    if not ok then hint:SetText(tostring(row));menu:Hide();return end
    local added,err=pcall(onSelected,row);menu:Hide();if not added then hint:SetText(tostring(err));return end;w:Hide()
   end)
  end
  button(menu,'Cancel',16,-164,328,32,function()menu:Hide()end)
 end
 for i=1,12 do
  local b=button(w,'',60,-132-(i-1)*36,636,32,function(self)if self.mount then choose(self.mount,self)end end)
  b:RegisterForClicks('LeftButtonUp','RightButtonUp');b.icon=b:CreateTexture(nil,'ARTWORK');b.icon:SetSize(26,26);b.icon:SetPoint('RIGHT',b,'LEFT',-5,0);rows[i]=b
 end
 local search=CreateFrame('EditBox',nil,w,'InputBoxTemplate');search:SetPoint('TOPLEFT',24,-96);search:SetSize(672,28);search:SetAutoFocus(false);ReboundUI:Input(search)
 search:SetScript('OnTextChanged',function(self)query=self:GetText():lower();mountPage=1;if menu then menu:Hide()end;paint()end)
 button(w,'Previous',24,-648,162,32,function()mountPage=mountPage-1;if menu then menu:Hide()end;paint()end)
 button(w,'Next',194,-648,162,32,function()mountPage=mountPage+1;if menu then menu:Hide()end;paint()end)
 button(w,'Smart mount',364,-648,162,32,function()
  current();local ok,row=pcall(api.SmartMountMacro,api,draft)
  if not ok then hint:SetText(tostring(row));return end
  local added,err=pcall(onSelected,row);if not added then hint:SetText(tostring(err));return end;w:Hide()
 end)
 button(w,'Close',534,-648,162,32,function()if menu then menu:Hide()end;w:Hide()end)
 paint()
end
-- Every planner entry point previews the latest complete draft.
function api:PreviewPlan(withLayout)
 if ReboundNativeWorkspace then return ReboundNativeWorkspace:Show() end
 local d=self:Draft()
 local set=self:BuildSet(d)
 if withLayout or d.native==nil then set.native=true end
 ReboundLoadouts:Open(self:Export(d,self:Actions(d)),set)
 if frame then frame:Hide() end
 if compact then compact:Hide() end
end
function api:ShowSaveMenu()
 current()
 local w=dialog(nil,440,296)
 local t=w:CreateFontString(nil,'OVERLAY','GameFontHighlight');t:SetPoint('TOPLEFT',18,-18);t:SetSize(400,32);t:SetText('Save / Sets - saving does not apply changes')
 dialogStatus=t;w:HookScript('OnHide',function()if dialogStatus==t then dialogStatus=nil end end)
 button(w,'Save current set',20,-64,400,32,function()current();api:SaveDraft(draft,draft.name,false);w:Hide();note('Set saved. Nothing applied.')end)
 button(w,'Save as',20,-104,192,32,function()w:Hide();api:ShowSaveAs()end)
 button(w,'Saved sets',228,-104,192,32,function()w:Hide();ReboundLoadouts:Open('')end)
 local entry,saveSnapshot
 button(w,'Save current game layout',20,-144,400,32,function()
  if entry then entry:SetFocus();return end
  entry=CreateFrame('EditBox',nil,w,'InputBoxTemplate');entry:SetSize(400,28);entry:SetPoint('TOPLEFT',20,-192);entry:SetAutoFocus(false);ReboundUI:Input(entry);entry:SetText(draft.name..' - live')
  button(w,'Save snapshot',20,-240,192,32,function()
   local name=entry:GetText();local sets=((ReboundLoadoutDB or {}).sets or {})[draft.spec] or {}
   if sets[name] then error('Use a new snapshot name; existing sets are preserved.') end
   api:CaptureCurrentSet(name);w:Hide();note('Current game bindings and Utility saved. Draft unchanged.')
  end)
  w:SetHeight(296)
 end)
 button(w,'Close',228,-240,192,32,function()w:Hide()end)
end
