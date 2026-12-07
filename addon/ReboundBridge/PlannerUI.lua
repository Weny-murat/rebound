local api=ReboundPlanner
local frame,draft,actions,selected,selectedKey,layer,page,search,capture
local keyButtons,spellButtons={},{}
local message,heading,nameInput,searchInput,petButton,modeButton,mouseButton,serviceButton,sharedButton
local compact,compactHint
local compactKeys,compactLayers={},{}
local selectionTitle
local layerButtons={}
local movementNames={MOVEFORWARD='Move Forward',MOVEBACKWARD='Move Backward',TURNLEFT='Turn Left',TURNRIGHT='Turn Right',STRAFELEFT='Strafe Left',STRAFERIGHT='Strafe Right'}
local layers={'','SHIFT-','ALT-','CTRL-'}
local function note(text) message:SetText(text);if compact and compact:IsShown() then compactHint:SetText(text) end end
local function run(fn) local ok,err=pcall(fn);if not ok then note(tostring(err)) end end
local function texture(id) return id==-5512 and 'Interface/Icons/INV_Stone_04' or GetSpellTexture(id) end
local function button(parent,label,x,y,w,h,fn)
 local b=CreateFrame('Button',nil,parent,'UIPanelButtonTemplate');b:SetSize(w,h);b:SetPoint('TOPLEFT',x,y);b:SetText(label)
 if compact and parent==compact then
  b:SetNormalTexture('');b:SetPushedTexture('');b:SetNormalFontObject('GameFontHighlightSmall')
  b:SetBackdrop({bgFile='Interface/Buttons/WHITE8X8',edgeFile='Interface/Buttons/WHITE8X8',edgeSize=1})
  b:SetBackdropColor(.08,.12,.14,.8);b:SetBackdropBorderColor(.24,.32,.35,.8)
 end
 if ReboundUI then ReboundUI:Button(b) end
 b:SetScript('OnClick',function(self,mouse)run(function()fn(self,mouse)end)end);return b
end
local function find(id)for _,a in ipairs(actions or {}) do if a.id==id then return a end end end
local function idAt(key)for id,k in pairs(draft.bindings) do if k==key then return id end end end
local function current()
 local d=api:Draft();if draft and d.spec~=draft.spec then error('Specialization changed. Reopen Plan.') end;draft=d
end
local function refresh()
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
 selectionTitle:SetText(description)
 local filtered={};local query=(search or ''):lower()
 for _,a in ipairs(actions) do if a.name:lower():find(query,1,true) then filtered[#filtered+1]=a end end
 page=math.max(1,math.min(page,math.max(1,math.ceil(#filtered/14))))
 for i,b in ipairs(spellButtons) do
  local a=filtered[(page-1)*14+i];b.action=a
  if a then
   local key=draft.bindings[a.id]
   local auto=api:Priority(draft,a)~=nil
   b:SetText((selected==a.id and '> ' or '')..a.name:sub(1,27)..'  '..(key or (draft.included[a.id]==false and 'Excluded' or draft.included[a.id]==true and '+' or auto and 'Auto' or 'Optional')))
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
  frame:SetBackdrop({bgFile='Interface/Tooltips/UI-Tooltip-Background',edgeFile='Interface/Tooltips/UI-Tooltip-Border',tile=true,tileSize=16,edgeSize=16});frame:SetBackdropColor(.06,.08,.12,1)
  frame:SetMovable(true);frame:SetClampedToScreen(true);frame:RegisterForDrag('LeftButton');frame:SetScript('OnDragStart',function(s)s:StartMoving()end);frame:SetScript('OnDragStop',function(s)s:StopMovingOrSizing()end)
  heading=frame:CreateFontString(nil,'OVERLAY','GameFontHighlightLarge');heading:SetPoint('TOPLEFT',22,-18)
  local close=CreateFrame('Button',nil,frame,'UIPanelButtonTemplate');close:SetPoint('TOPRIGHT',-5,-5);ReboundUI:Close(close,frame)
  nameInput=CreateFrame('EditBox',nil,frame,'InputBoxTemplate');nameInput:SetSize(180,26);nameInput:SetPoint('TOPLEFT',24,-55);nameInput:SetAutoFocus(false);nameInput:SetMaxLetters(80)
  nameInput:SetScript('OnTextChanged',function(self)if draft then draft.name=self:GetText()end end)
  modeButton=button(frame,'Raid',220,-55,70,26,function()draft.mode=draft.mode=='raid' and 'dungeon' or 'raid';refresh()end)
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
    if entry.modifier then layer=entry.modifier;selected=nil;selectedKey=nil;refresh()
    elseif supported then keyClick(self,mouse)
    else note(k=='F8' and 'F8 is reserved for Learning UI visibility.' or entry.label..' is shown for keyboard context; editing this system key is not supported yet.') end
   end)
   b.layout=entry;b.key=k;b.displayLabel=entry.label;b:RegisterForClicks('LeftButtonUp','RightButtonUp')
   keyStyle(b,entry.w)
   if not supported then
    b.keyLabel:SetText(entry.label);b:SetBackdropColor(.04,.06,.08,1);b:SetBackdropBorderColor(.15,.2,.25,1)
    b.keyLabel:SetTextColor(.45,.5,.55)
   end
   b:SetScript('OnEnter',function(self)
    GameTooltip:SetOwner(self,'ANCHOR_RIGHT');local id=idAt(layers[layer]..self.key)
    GameTooltip:SetText(id and (find(id) and find(id).name or 'Unavailable talent assignment') or k=='F8' and 'F8: Learning UI visibility' or not supported and 'System key / modifier' or 'Click this key, then choose a spell or movement action')
    GameTooltip:AddLine('Right click: lock / unlock. Capture mode: hover and press a combination.',1,1,1,true);GameTooltip:Show()
    self:EnableKeyboard(supported and capture==true)
   end)
   b:SetScript('OnLeave',function(self)GameTooltip:Hide();self:EnableKeyboard(false)end)
   b:SetScript('OnKeyDown',function(self,key)
    self:SetPropagateKeyboardInput(false)
    if key=='ESCAPE' then capture=false;self:EnableKeyboard(false);return end
    if key=='SHIFT' or key=='L SHIFT' or key=='LSHIFT' or key=='RSHIFT' or key=='LCTRL' or key=='RCTRL' or key=='LALT' or key=='RALT' then return end
    run(function()
     local id=idAt(layers[layer]..self.key) or selected;if not id then error('Choose a spell first.') end
     local combo=(IsControlKeyDown() and 'CTRL-' or '')..(IsAltKeyDown() and 'ALT-' or '')..(IsShiftKeyDown() and 'SHIFT-' or '')..key
     assign(id,combo)
    end)
   end)
   b:SetScript('OnReceiveDrag',function(self)
    run(function()if not supported then error('This key is read-only.') end;local kind,_,_,id=GetCursorInfo();if kind~='spell' or not id then error('Drag a learned player spell or choose it from the list.') end;assign(id,layers[layer]..self.key);ClearCursor()end)
   end)
   if supported then keyButtons[#keyButtons+1]=b end
  end
  searchInput=CreateFrame('EditBox',nil,frame,'InputBoxTemplate');searchInput:SetSize(285,26);searchInput:SetPoint('TOPLEFT',1085,-55);searchInput:SetAutoFocus(false)
  searchInput:SetScript('OnTextChanged',function(self)search=self:GetText();page=1;if draft then refresh()end end)
  for i=1,14 do
   local b=button(frame,'',1110,-94-(i-1)*30,265,28,function(self,mouse)
    local a=self.action;if not a then return end
    if mouse=='RightButton' then
     if draft.locks[a.id] then error('Unlock this spell first.') end
     draft.included[a.id]=not (draft.included[a.id]==true or draft.included[a.id]==nil and api:Priority(draft,a)~=nil)
     if not draft.included[a.id] then draft.bindings[a.id]=nil end
    else selected=a.id;if selectedKey then assign(a.id,selectedKey);selectedKey=nil end end
    refresh();note('Choose a key. Right click a spell to include/exclude it from Generate.')
   end)
   b:RegisterForClicks('LeftButtonUp','RightButtonUp');b:RegisterForDrag('LeftButton')
   b:SetScript('OnDragStart',function(self)if self.action and self.action.id>0 then selected=self.action.id;PickupSpell(self.action.id)end end)
   b.icon=b:CreateTexture(nil,'OVERLAY');b.icon:SetSize(24,24);b.icon:SetPoint('RIGHT',b,'LEFT',-3,0);spellButtons[i]=b
  end
  button(frame,'Previous',1085,-550,135,26,function()page=math.max(1,page-1);refresh()end)
  button(frame,'Next',1230,-550,135,26,function()page=page+1;refresh()end)
  selectionTitle=frame:CreateFontString(nil,'OVERLAY','GameFontHighlight');selectionTitle:SetPoint('TOPLEFT',24,-480);selectionTitle:SetSize(590,24);selectionTitle:SetJustifyH('LEFT')
  for i,command in ipairs({'STRAFELEFT','STRAFERIGHT','MOVEFORWARD','TURNLEFT','TURNRIGHT','MOVEBACKWARD'}) do
   button(frame,movementNames[command],24+((i-1)%3)*196,-510-math.floor((i-1)/3)*32,188,28,function()
    current();if not selectedKey then error('Click a keyboard key first, then choose its movement action.') end
    if layer~=1 then error('Movement uses the Normal layer. Select Normal and click a key.') end
    api:AssignMovement(draft,command,selectedKey);selected=nil;refresh();note(selectedKey..' → '..movementNames[command]..'. Saved in draft; Preview & Apply when ready.')
   end)
  end
  button(frame,'Clear key',650,-510,120,28,function()if not selectedKey then error('Select a key first.')end;local id=idAt(selectedKey);if id then api:Clear(draft,id)end;for command,key in pairs(draft.movement) do if key==selectedKey then draft.movement[command]=nil end end;selected=nil;refresh()end)
  button(frame,'Block / unblock',780,-510,150,28,function()
   if not selectedKey then error('Select a key first.')end
   local key=selectedKey:match('([^-]+)$')
   for _,k in pairs(draft.bindings) do if k:match('([^-]+)$')==key then error('Clear assignments on this physical key before blocking.')end end
   for _,k in pairs(draft.movement) do if k==key then error('Remove the movement assignment first.')end end
   draft.excluded[key]=not draft.excluded[key];refresh()
  end)
  button(frame,'Capture: toggle',650,-548,150,28,function()capture=not capture;note(capture and 'Hover a key and press its new combination. Esc cancels capture.' or 'Capture off.')end)
  button(frame,'Movement',24,-595,120,28,movementWindow)
  button(frame,'Talents',154,-595,120,28,talentWindow)
  button(frame,'Refresh spells',284,-595,150,28,function()selected=nil;selectedKey=nil;refresh()end)
  sharedButton=button(frame,'Role keys',444,-595,160,28,function()draft.shared=draft.shared==false;refresh();note('Role keys reserve common shortcuts (e.g. Shift-R interrupt). Turn off for strict Normal → Shift → Alt → Ctrl allocation.')end)
  message=frame:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');message:SetPoint('TOPLEFT',24,-635);message:SetSize(940,44);message:SetJustifyH('LEFT')
  button(frame,'Generate',24,-700,150,32,function()
   current();actions=api:Actions(draft);api:Generate(draft,actions);selected=nil;selectedKey=nil;refresh()
   local missing=0;for _,a in ipairs(actions) do if draft.included[a.id]~=false and (draft.included[a.id] or api:Priority(draft,a)~=nil) and not draft.bindings[a.id] then missing=missing+1 end end
   note('Draft generated; locks and blocked keys preserved. Unassigned recommended actions: '..missing..'. Review before Apply.')
  end)
  button(frame,'Preview & Apply',190,-700,180,32,function()current();actions=api:Actions(draft);local payload=api:Export(draft,actions);ReboundLoadouts:Open(payload);frame:Hide()end)
  button(frame,'Saved sets',385,-700,150,32,function()ReboundLoadouts:Open('');frame:Hide()end)
  button(frame,'Import / settings',550,-700,180,32,function()frame:Hide();ReboundBridgeFrame:Show()end)
  button(frame,'Learning UI / ElvUI',1100,-650,180,32,function()frame:Hide();ReboundPanel:OpenLearning()end)
  button(frame,'Compact view',1100,-700,180,32,function()api:ShowCompact()end)
  button(frame,'Reset draft',795,-700,170,32,function()
   current()
   local w=CreateFrame('Frame',nil,frame);w:SetSize(420,135);w:SetPoint('CENTER');w:SetFrameStrata('FULLSCREEN_DIALOG');w:EnableMouse(true)
   ReboundUI:Panel(w)
   local t=w:CreateFontString(nil,'OVERLAY','GameFontHighlight');t:SetPoint('TOPLEFT',15,-20);t:SetSize(390,45);t:SetText('Reset this spec draft? Saved sets and game bindings stay unchanged. Current movement keys will be read again.')
   button(w,'Reset',20,-85,170,28,function()current();api:Reset(draft);w:Hide();api:Show()end)
   button(w,'Cancel',230,-85,170,28,function()w:Hide()end)
  end)
  frame:SetScript('OnHide',function()capture=false;for _,b in ipairs(keyButtons)do b:EnableKeyboard(false)end;nameInput:ClearFocus();searchInput:ClearFocus()end)
 end
 draft=nil;selected=nil;selectedKey=nil;layer=1;page=1;search='';capture=false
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
  local title=compact:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');title:SetPoint('TOPLEFT',10,-9);title:SetText('REBOUND / DRAFT')
  local close=CreateFrame('Button',nil,compact,'UIPanelButtonTemplate');close:SetPoint('TOPRIGHT',-5,-5);ReboundUI:Close(close,compact)
  button(compact,'Edit keys',140,-4,90,23,function()compact:Hide();api:ShowEditor()end)
  button(compact,'Preview',234,-4,80,23,function()current();ReboundLoadouts:Open(api:Export(draft,api:Actions(draft)));compact:Hide()end)
  button(compact,'Generate',318,-4,80,23,function()current();api:Generate(draft,api:Actions(draft));api:ShowCompact()end)
  for i,label in ipairs({'Normal','Shift','Alt','Ctrl'}) do
   compactLayers[i]=button(compact,label,10+(i-1)*66,-33,62,22,function()layer=i;api:ShowCompact()end)
  end
  button(compact,'Learning UI / ElvUI',278,-33,150,22,function()compact:Hide();ReboundPanel:OpenLearning()end)
  compactHint=compact:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');compactHint:SetPoint('BOTTOMLEFT',10,8)
  compactHint:SetSize(410,20);compactHint:SetJustifyH('LEFT');compactHint:SetText('Click an icon to edit. Empty keys: Edit keys.')
  for _,source in ipairs(keyButtons) do
   local k=source.key
   local b=CreateFrame('Button',nil,compact);b:SetSize(38,38)
   b:SetBackdrop({bgFile='Interface/Buttons/WHITE8X8',edgeFile='Interface/Buttons/WHITE8X8',edgeSize=1})
   b:SetBackdropColor(.045,.065,.08,.9);b:SetBackdropBorderColor(.26,.3,.32,1)
   b.icon=b:CreateTexture(nil,'ARTWORK');b.icon:SetPoint('TOPLEFT',1,-1);b.icon:SetPoint('BOTTOMRIGHT',-1,1);b.icon:SetTexCoord(.07,.93,.07,.93)
   b.label=b:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');b.label:SetPoint('TOPRIGHT',-2,-2);b.label:SetShadowColor(0,0,0,1);b.label:SetShadowOffset(1,-1)
   b.glyph=b:CreateFontString(nil,'OVERLAY','GameFontHighlightLarge');b.glyph:SetPoint('CENTER');b.glyph:SetTextColor(.4,.65,.6)
   b:SetScript('OnClick',function()
    local chosenLayer=layer;compact:Hide();api:ShowEditor();layer=chosenLayer;selectedKey=layers[layer]..k;selected=nil;refresh()
   end)
   b:SetScript('OnEnter',function(self)
    GameTooltip:SetOwner(self,'ANCHOR_RIGHT');GameTooltip:SetText(self.description or k);GameTooltip:AddLine('Click to edit this assignment.',.7,.8,.8);GameTooltip:Show()
   end)
   b:SetScript('OnLeave',function()GameTooltip:Hide()end)
   compactKeys[k]=b
  end
 end
 -- Use occupied keys across all layers to keep geometry stable when switching.
 local occupied,rows,minX,maxX={}, {},nil,nil
 for _,source in ipairs(keyButtons) do
  local k=source.key;local used=false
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
  if occupied[k] and (a or move) then
   local x,y
   if k:find('BUTTON') or k:find('MOUSEWHEEL') then x=mainWidth+28;y=70+mousePositions[k]*40
   else x=12+(source.layout.x-minX)*.78;y=70+(rowIndex[source.layout.y]-1)*40 end
   b:ClearAllPoints();b:SetPoint('TOPLEFT',x,-y)
   b.icon:SetTexture(a and texture(id) or nil)
   b.label:SetText(k:gsub('BUTTON','M'):gsub('MOUSEWHEELUP','W+'):gsub('MOUSEWHEELDOWN','W-'))
   local symbols={MOVEFORWARD='^',MOVEBACKWARD='v',TURNLEFT='<',TURNRIGHT='>',STRAFELEFT='<<',STRAFERIGHT='>>'}
   b.glyph:SetText(move and symbols[move] or '')
   b.description=(layers[layer]..k)..' / '..(a and a.name or movementNames[move]);b:Show()
  else b:Hide() end
 end
 local width=math.max(440,mainWidth+(mouseRow>0 and 80 or 24))
 local height=70+math.max(#sorted,mouseRow,1)*40+30
 compact:SetSize(width,height)
 if GetScreenWidth then compact:SetScale(math.min(1,(GetScreenWidth()-40)/width)) end
 for i,b in ipairs(compactLayers) do b:SetText((i==layer and '|cff77ddee' or '|cff88999a')..({'Normal','Shift','Alt','Ctrl'})[i]..'|r') end
 frame:Hide();compact:Show()
end
