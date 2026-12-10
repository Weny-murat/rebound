local api=ReboundMechanicTests
local panel,body,toggle,status,historyIndex,exportBox
function api:Hide()if panel then panel:Hide() end end
local function session()return api.active or (ReboundTestDB and ReboundTestDB.history or {})[historyIndex or 1] end
local function refresh()
 toggle:SetText(api.active and 'Stop test' or 'Start test')
 local s=session()
 status:SetText(api.active and 'Recording / Destruction' or 'Mechanic test / Destruction')
 body:SetText(api:Report(s)..'\n\n'..(api.active and
  (api.active.allowTargetTransitions and
   'Planned target transitions are recorded and marked. Keep gear and pet unchanged. Review per-target damage; target changes are not fixed-target evidence.' or api.active.allowPetTransitions and
   'Planned pet transitions are recorded and marked. Keep gear and target unchanged. Pet damage is tracked by ownership; review the report after stopping.' or
   'Follow your test sequence. Casts, channels, damage, resources and aura changes are recorded. Keep gear, pet and target unchanged. Stop when finished.') or
  'Select Destruction and a living hostile training target. Start outside combat with no Backdraft buff. Record one controlled experiment at a time. The addon never casts automatically.'))
end
function api:Show()
 historyIndex=1
 if not panel then
  panel=CreateFrame('Frame','ReboundMechanicTestPanel',UIParent);panel:SetSize(720,540);panel:SetPoint('CENTER');panel:SetFrameStrata('DIALOG');panel:EnableMouse(true);ReboundUI:Panel(panel)
  if GetScreenHeight then panel:SetScale(math.min(1,(GetScreenHeight()-60)/540)) end
  local title=panel:CreateFontString(nil,'OVERLAY','GameFontHighlightLarge');title:SetPoint('TOPLEFT',20,-18);title:SetText('Practice / Server mechanics')
  local close=ReboundUI:NewButton(panel);close:SetPoint('TOPRIGHT',-5,-5);ReboundUI:Close(close,panel)
  status=panel:CreateFontString(nil,'OVERLAY','GameFontHighlight');status:SetPoint('TOPLEFT',20,-54)
  body=panel:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');body:SetPoint('TOPLEFT',20,-85);body:SetSize(680,375);body:SetJustifyH('LEFT');body:SetJustifyV('TOP')
  local function button(label,x,width,fn)
   local b=ReboundUI:NewButton(panel);b:SetSize(width,30);b:SetPoint('BOTTOMLEFT',x,20);b:SetText(label)
   b:SetScript('OnClick',function()local ok,err=pcall(fn);if not ok then status:SetText(tostring(err))end end);return b
  end
  toggle=button('Start test',20,160,function()
   if api.active then api:Stop() else api:Start() end;historyIndex=1;refresh()
  end)
  button('Previous result',190,160,function()
   if api.active then error('Stop this recording before browsing history.') end
   local count=#(ReboundTestDB and ReboundTestDB.history or {})
   historyIndex=count>0 and ((historyIndex or 1)%count)+1 or 1;refresh()
   status:SetText('Saved result '..historyIndex..' / '..count)
  end)
  button('Copy report',360,160,function()
   local text=api:Export(session())
   if not exportBox then
    local w=CreateFrame('Frame',nil,panel);w:SetSize(680,430);w:SetPoint('CENTER');w:SetFrameStrata('FULLSCREEN_DIALOG');ReboundUI:Panel(w);w:EnableMouse(true)
    local label=w:CreateFontString(nil,'OVERLAY','GameFontHighlight');label:SetPoint('TOPLEFT',15,-15);label:SetText('Ctrl+C to copy. Report only; do not import into WoW.')
    local scroll=CreateFrame('ScrollFrame',nil,w,'UIPanelScrollFrameTemplate');scroll:SetPoint('TOPLEFT',15,-50);scroll:SetSize(640,355)
    local edit=CreateFrame('EditBox',nil,scroll);edit:SetMultiLine(true);edit:SetFontObject(ChatFontNormal);edit:SetWidth(620);edit:SetAutoFocus(false);scroll:SetScrollChild(edit)
    edit:SetScript('OnEscapePressed',function()w:Hide()end);exportBox={window=w,edit=edit}
    local c=ReboundUI:NewButton(w);c:SetPoint('TOPRIGHT',-5,-5);ReboundUI:Close(c,w)
   end
   exportBox.window:Show();exportBox.edit:SetText(text);exportBox.edit:SetFocus();exportBox.edit:HighlightText()
  end)
  button('Back',530,170,function()panel:Hide();ReboundPlanner:Show()end)
  local elapsed=0
  panel:SetScript('OnUpdate',function(_,delta)
   elapsed=elapsed+delta;if elapsed<.5 then return end;elapsed=0
   if api.active then refresh() elseif toggle:GetText()=='Stop test' then historyIndex=1;refresh() end
  end)
 end
 refresh();panel:Show()
end
