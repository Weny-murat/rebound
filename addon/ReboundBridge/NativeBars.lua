-- Legion action slots are owned by the client. Reuse Blizzard's main and
-- multi-action buttons (paging, drags, flyouts and bindings) without copying slots.
local B={groups={},pageFrames={},original={},byButton={}}
ReboundBars=B
local prefixes={"ActionButton","MultiBarBottomRightButton","MultiBarBottomLeftButton",
    "MultiBarLeftButton","MultiBarRightButton","ReboundUtilityButton"}
local commands={"ACTIONBUTTON","MULTIACTIONBAR2BUTTON","MULTIACTIONBAR1BUTTON",
    "MULTIACTIONBAR4BUTTON","MULTIACTIONBAR3BUTTON"}
local pages={1,5,6,4,3,2}
local groups={
    {"mainBars",1,2},{"extraBars",3,4},
    {"sideBar",5,5},{"utilityBar",6,6},
}
local function config()
    return ReboundGuide:GetState()
end
function B:Command(bar,index)
    if bar==6 then return "CLICK ReboundUtilityButton"..index..":LeftButton" end
    return commands[bar]..index
end
function B:Index(command)
    return tonumber(command:match("^CLICK ReboundUtilityButton(%d+):LeftButton$"))
end
function B:Slot(bar,i)
    if bar==1 then
        local b=_G[prefixes[1]..i]
        return b and b.action or ((GetActionBarPage()-1)*12+i)
    end
    return (pages[bar]-1)*12+i
end
function B:Button(bar,i)
    return _G[prefixes[bar]..i]
end
local function utility(root,i)
    local b=CreateFrame("CheckButton",prefixes[6]..i,root,"SecureActionButtonTemplate")
    local slot=12+i
    b:SetSize(36,36)
    b:SetAttribute("type","action")
    b:SetAttribute("action",slot)
    b:RegisterForClicks("AnyUp")
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnDragStart",function()
        if not InCombatLockdown() and (IsShiftKeyDown() or not GetCVarBool("lockActionBars")) then PickupAction(slot) end
    end)
    b:SetScript("OnReceiveDrag",function()
        if not InCombatLockdown() and GetCursorInfo() then PlaceAction(slot) end
    end)
    b:SetScript("OnEnter",function()
        GameTooltip:SetOwner(b,"ANCHOR_RIGHT");GameTooltip:SetAction(slot)
    end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    b.icon=b:CreateTexture(nil,"ARTWORK")
    b.icon:SetAllPoints()
    b.icon:SetTexCoord(.07,.93,.07,.93)
    b:SetHighlightTexture("Interface/Buttons/ButtonHilight-Square")
    b.cd=CreateFrame("Cooldown",nil,b,"CooldownFrameTemplate")
    b.cd:SetAllPoints()
    b.count=b:CreateFontString(nil,"OVERLAY","NumberFontNormal")
    b.count:SetPoint("BOTTOMRIGHT",-1,2)
    b.key=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    b.key:SetPoint("TOPRIGHT",-1,-2)
    return b
end
function B:Paint()
    if not self.running then return end
    for i=1,12 do
        local b=self:Button(6,i)
        local slot=12+i
        local icon=GetActionTexture(slot)
        b.icon:SetTexture(icon)
        local cur,cap,started,duration=GetActionCharges(slot)
        local charges=cap and cap>1
        local n=charges and cur or GetActionCount(slot)
        b.count:SetText(n and (charges or n>1) and tostring(n) or "")
        local start,d,enabled=GetActionCooldown(slot)
        if charges and cur<cap and duration and duration>0 then start,d,enabled=started,duration,1 end
        if start and d and d>0 and enabled~=0 then b.cd:Show();b.cd:SetCooldown(start,d) else b.cd:Hide() end
        local key=GetBindingKey(self:Command(6,i)) or GetBindingKey("ELVUIBAR6BUTTON"..i)
        b.key:SetText(key and (key:gsub("SHIFT%-","S-"):gsub("CTRL%-","C-"):gsub("ALT%-","A-")) or "")
        local v=IsUsableAction(slot) and .93 or .51
        b.icon:SetVertexColor(v,v,v)
    end
end
local function restore(b,t)
    b:ClearAllPoints()
    if b:GetParent()~=t.parent then b:SetParent(t.parent) end
    b:SetScale(t.scale)
    for _,point in ipairs(t.points) do b:SetPoint(unpack(point)) end
end
local function remember(b)
    if not B.original[b] then
        local t={parent=b:GetParent(),scale=b:GetScale(),points={}}
        for i=1,b:GetNumPoints() do t.points[i]={b:GetPoint(i)} end
        B.original[b]=t
    end
end
-- The Legion art frame also owns the real main buttons and their paging.
-- Remove just its artwork. Hiding that parent disables the buttons as well.
local faded={}
local function suppress(r)
    if not r or not r.GetAlpha then return end
    if faded[r]==nil then faded[r]=r:GetAlpha() end
    r:SetAlpha(0)
end
local function trim(frame)
    if not frame or not frame.GetRegions then return end
    for _,r in ipairs({frame:GetRegions()}) do
        if r:GetObjectType()=="Texture" then suppress(r) end
    end
end
local function dock(f,point,x,y,scale)
    if not f or not f:GetParent() then return end
    remember(f)
    f:ClearAllPoints()
    f:SetScale(scale*UIParent:GetEffectiveScale()/f:GetParent():GetEffectiveScale())
    f:SetPoint(point,UIParent,point,x/scale,y/scale)
end
-- Legion uses separate secure frames for extra actions and zone spells.
-- Keep Blizzard in charge of visibility, input, cooldowns and action IDs.
local questOriginal={}
local function questAnchor(f,key,on)
    if not f or not f:GetParent() then return end
    local c=on and ReboundLayout:MapTool(key)
    local old=questOriginal[f]
    if not c or not c.enabled then
        if old then
            f.ignoreFramePositionManager=old.ignore
            restore(f,old)
            questOriginal[f]=nil
        end
        return
    end
    if not old then
        old={parent=f:GetParent(),scale=f:GetScale(),points={},ignore=f.ignoreFramePositionManager}
        for i=1,f:GetNumPoints() do old.points[i]={f:GetPoint(i)} end
        questOriginal[f]=old
    end
    f.ignoreFramePositionManager=true
    local scale=c.size/100
    f:ClearAllPoints()
    f:SetScale(scale*UIParent:GetEffectiveScale()/f:GetParent():GetEffectiveScale())
    f:SetPoint("CENTER",UIParent,"CENTER",c.x/scale,c.y/scale)
end
local function layoutQuest(on)
    if InCombatLockdown() then B.pending=true;return end
    questAnchor(ExtraActionBarFrame,"questAction",on)
    questAnchor(ZoneAbilityFrame,"zoneAbility",on)
end
local oldMouse,petMouse
local function layoutChrome()
    trim(MainMenuBarArtFrame)
    trim(MainMenuBar)
    suppress(MainMenuBarLeftEndCap)
    suppress(MainMenuBarRightEndCap)
    suppress(MainMenuBarPageNumber)
    suppress(MainMenuBarMaxLevelBar)
    for i=0,3 do suppress(_G["MainMenuBarTexture"..i]) end
    if MainMenuBar and MainMenuBar.IsMouseEnabled then
        if oldMouse==nil then oldMouse=MainMenuBar:IsMouseEnabled() end
        MainMenuBar:EnableMouse(false)
    end
    -- Keep the client's own tooltips, bag clicks, menus and progress bars.
    local micro=MICRO_BUTTONS or {}
    local width=UIParent:GetWidth()
    local k=math.min(.78,math.max(.48,(width/2-205)/(194+30*#micro)))
    local x=8
    for _,name in ipairs({"MainMenuBarBackpackButton","CharacterBag0Slot","CharacterBag1Slot",
        "CharacterBag2Slot","CharacterBag3Slot"}) do
        local f=_G[name]
        if f then
            dock(f,"BOTTOMRIGHT",-x,5,k)
            x=x+(f:GetWidth()+2)*k
        end
    end
    x=x+6
    for i=#micro,1,-1 do
        local f=_G[micro[i]]
        if f then
            dock(f,"BOTTOMRIGHT",-x,4,k)
            x=x+math.max(1,f:GetWidth()-2)*k
        end
    end
    -- Fit the current Blizzard XP and secondary progress tracks below row 3.
    local span=math.min(440,width*.30)
    local tracks={}
    for _,name in ipairs({"MainMenuExpBar","ReputationWatchBar","ArtifactWatchBar","HonorWatchBar"}) do
        local f=_G[name]
        if f and f:IsShown() and f:GetWidth()>0 then tracks[#tracks+1]=f end
    end
    for i,f in ipairs(tracks) do
        local height=24/#tracks
        dock(f,"BOTTOM",0,2+(i-1)*height,math.min(.56,span/f:GetWidth(),(height-1)/math.max(1,f:GetHeight())))
    end
    for i,name in ipairs({"ActionBarDownButton","ActionBarUpButton"}) do
        local f=_G[name]
        if f and f:GetParent() then
            remember(f)
            f:SetScale(.70*UIParent:GetEffectiveScale()/f:GetParent():GetEffectiveScale())
            f:ClearAllPoints()
            f:SetPoint("LEFT",B.groups.mainBars,"RIGHT",4,i==1 and -12 or 12)
        end
    end
end
local function restoreChrome()
    for region,alpha in pairs(faded) do
        if region:GetAlpha()==0 then region:SetAlpha(alpha) end
        faded[region]=nil
    end
    if oldMouse~=nil then MainMenuBar:EnableMouse(oldMouse);oldMouse=nil end
    if petMouse~=nil then PetActionBarFrame:EnableMouse(petMouse);petMouse=nil end
end
-- In Legion each MultiBar button inherits actionpage from its immediate
-- parent. A layout group can contain two different pages, so give each its
-- own secure parent. If the main row pages onto it, show it only there.
local function pageFrame(root,bar)
    if bar==1 or bar==6 then return root end
    local frame=B.pageFrames[bar]
    if not frame then
        frame=CreateFrame("Frame",nil,root,"SecureHandlerStateTemplate")
        frame:SetAllPoints(root)
        frame:SetAttribute("actionpage",pages[bar])
        B.pageFrames[bar]=frame
    end
    RegisterStateDriver(frame,"visibility","[bar:"..pages[bar].."] hide; show")
    return frame
end
local function updateSlot(b)
    if ActionButton_UpdateAction and ActionButton_CalculateAction and b.action~=ActionButton_CalculateAction(b) then
        ActionButton_UpdateAction(b,true)
    end
end
-- A hidden slot keeps its action, binding, native parent and paging.
local hiddenButtons,guarded={},{}
local function setHidden(b,hide)
    local old=hiddenButtons[b]
    if hide then
        if not old then hiddenButtons[b]={alpha=b:GetAlpha(),mouse=b:IsMouseEnabled()} end
        -- Blizzard can show its grid while the player drags a spell.
        if hooksecurefunc and not guarded[b] then
            guarded[b]=true
            hooksecurefunc(b,"SetAlpha",function(r)
                if hiddenButtons[r] and r:GetAlpha()~=0 then r:SetAlpha(0) end
            end)
        end
        b:SetAlpha(0);b:EnableMouse(false)
    elseif old then
        hiddenButtons[b]=nil
        b:SetAlpha(old.alpha);b:EnableMouse(not not old.mouse)
    end
end
function B:Included(bar,i)
    if not ReboundLayout or not ReboundLayout.BarGrid then return true end
    for _,g in ipairs(groups) do
        if bar>=g[2] and bar<=g[3] then
            local _,n=ReboundLayout:BarGrid(g[1])
            local db=ReboundLayoutDB and ReboundLayoutDB[ReboundHUD:Spec()]
            return not (db and db[g[1]] and db[g[1]].barHidden) and (bar-g[2])*12+i<=n
        end
    end
    return true
end
local function position(b,root,x,y,step,bar,gap)
    if bar~=6 then remember(b) end
    -- Main buttons keep their secure owner and native form/vehicle state.
    if bar~=1 and bar~="pet" and b:GetParent()~=root then b:SetParent(root) end
    if type(bar)=="number" and bar>1 and bar<6 then updateSlot(b) end
    b:ClearAllPoints()
    local ratio=root:GetEffectiveScale()/b:GetParent():GetEffectiveScale()
    b:SetScale((step-gap)*ratio/b:GetWidth())
    local k=root:GetEffectiveScale()/b:GetEffectiveScale()
    b:SetPoint("TOPLEFT",root,"TOPLEFT",x*k,-y*k)
end
-- Pet commands have their own slots and binding commands. Keep Blizzard's
-- pet parent for summons, dismissals, autocast, vehicles and pet battles.
local function layoutCommands(key,prefix,capacity)
    if not _G[prefix..1] then return end
    local c=ReboundLayout:MapTool(key)
    local root=B.groups[key]
    if not root then
        root=CreateFrame("Frame",nil,UIParent)
        B.groups[key]=root
    end
    root:ClearAllPoints()
    root:SetSize(c.w,c.h)
    root:SetPoint("CENTER",UIParent,"CENTER",c.x,c.y)
    root:Show()
    if key=="petBar" then
        suppress(SlidingActionBarTexture0)
        suppress(SlidingActionBarTexture1)
        if PetActionBarFrame then
            if petMouse==nil then petMouse=PetActionBarFrame:IsMouseEnabled() end
            PetActionBarFrame:EnableMouse(false)
        end
    end
    local step,gap=c.w/c.cols,c.spacing
    for i=1,capacity do
        local b=_G[prefix..i]
        if b and b:GetWidth()>0 then
            local n=i<=c.count and i-1 or 0
            position(b,root,n%c.cols*step+gap/2,math.floor(n/c.cols)*step+gap/2,step,"pet",gap)
            setHidden(b,c.barHidden or i>c.count)
        end
    end
end
local function layoutPet()
    layoutCommands("petBar","PetActionButton",NUM_PET_ACTION_SLOTS or 10)
    if GetNumShapeshiftForms and GetNumShapeshiftForms()>0 then
        layoutCommands("stanceBar","StanceButton",NUM_STANCE_SLOTS or 10)
    end
end
function B:RefreshKeys()
    if self.refreshingKeys then return end
    if InCombatLockdown() then self.keysPending=true;return end
    self.keysPending=nil
    local keys,signature={},{}
    -- Recognize old saved utility commands without rewriting personal key sets.
    for i=1,self.running and 12 or 0 do
        local legacy="ELVUIBAR6BUTTON"..i
        for _,key in ipairs({GetBindingKey(legacy)}) do
            if GetBindingAction(key)==legacy then
                keys[key]=i
                signature[#signature+1]=key.."="..i
            end
        end
    end
    local current=table.concat(signature,"/")
    if current==(self.keySignature or "") then return end
    self.keySignature=current
    self.refreshingKeys=true
    ClearOverrideBindings(self.events)
    for key,i in pairs(keys) do
        SetOverrideBindingClick(self.events,false,key,prefixes[6]..i,"LeftButton")
    end
    self.refreshingKeys=nil
end
function B:Refresh()
    if InCombatLockdown() then self.pending=true;return end
    self.pending=nil
    local on=config().standalone==true or self.binding~=nil
    if not on then
        layoutQuest(false)
        if not self.running then return end
        for b in pairs(hiddenButtons) do setHidden(b,false) end
        for b,t in pairs(self.original) do
            restore(b,t)
            local info=self.byButton[b]
            if info and info.bar>1 then updateSlot(b) end
        end
        for _,f in pairs(self.pageFrames) do UnregisterStateDriver(f,"visibility") end
        restoreChrome()
        self.original={}
        for _,f in pairs(self.groups) do UnregisterStateDriver(f,"visibility");f:Hide() end
        self.running=false
        self:RefreshKeys()
        return
    end
    for bar=1,5 do for i=1,12 do
        local b=self:Button(bar,i)
        if not b or not b:GetWidth() or b:GetWidth()<=0 then error("Missing Blizzard button "..prefixes[bar]..i) end
    end end
    self.running=true
    for _,g in ipairs(groups) do
        local key,first,last=unpack(g)
        local c=ReboundLayout:MapTool(key)
        local root=self.groups[key]
        if not root then
            root=CreateFrame("Frame",nil,UIParent)
            root:SetFrameStrata("LOW")
            self.groups[key]=root
            root.cells={}
        end
        root:ClearAllPoints()
        root:SetPoint("CENTER",UIParent,"CENTER",c.x,c.y)
        root:SetSize(c.w,c.h)
        local cols=c.cols
        local step,gap=c.w/cols,c.spacing
        for bar=first,last do
            local owner=pageFrame(root,bar)
            for i=1,12 do
                local n=(bar-first)*12+i-1
                local x,y=(n%cols)*step+gap/2,math.floor(n/cols)*step+gap/2
                local bg=root.cells[n]
                if not bg then
                    bg=root:CreateTexture(nil,"BACKGROUND")
                    bg:SetColorTexture(.13,.17,.19,.77)
                    root.cells[n]=bg
                end
                bg:SetShown(not c.barHidden and n<c.count)
                bg:ClearAllPoints()
                if n<c.count then bg:SetSize(step-1,step-1);bg:SetPoint("TOPLEFT",x-gap/2+.5,.5-y+gap/2)
                else x,y=1.5,1.5 end
                local b=self:Button(bar,i) or utility(root,i)
                self.byButton[b]={bar=bar,index=i,root=root}
                position(b,owner,x,y,step,bar,gap)
                setHidden(b,c.barHidden or n>=c.count)
            end
        end
        local hidePage=first==6 and "[bar:2]" or ""
        RegisterStateDriver(root,"visibility",hidePage.."[petbattle][vehicleui][overridebar][possessbar] hide; show")
    end
    layoutPet()
    layoutChrome()
    layoutQuest(true)
    self:RefreshKeys()
    self:Paint()
end
function B:Set(on)
    if InCombatLockdown() then error("Leave combat first.") end
    local s=config()
    local old=s.standalone
    s.standalone=on
    local ok,err=pcall(self.Refresh,self)
    if not ok then s.standalone=old;self:Refresh();error(err) end
end
local barKeys={"mainBars","extraBars","sideBar","utilityBar","petBar","stanceBar","questAction","zoneAbility"}
local function copyBar(value)
    if not value then return end
    local result={}
    for k,v in pairs(value) do result[k]=v end
    return result
end
function B:Capture()
    local db=ReboundLayoutDB and ReboundLayoutDB[ReboundHUD:Spec()]
    local snapshot={standalone=config().standalone==true,positions={},commands=true,quest=true}
    for _,key in ipairs(barKeys) do snapshot.positions[key]=copyBar(db and db[key]) end
    return snapshot
end
function B:Restore(snapshot)
    if not snapshot or snapshot.standalone==nil then return end
    local id=ReboundHUD:Spec()
    ReboundLayoutDB=ReboundLayoutDB or {}
    ReboundLayoutDB[id]=ReboundLayoutDB[id] or {}
    for i,key in ipairs(barKeys) do
        if i<=4 or (i<=6 and snapshot.commands) or snapshot.quest then ReboundLayoutDB[id][key]=copyBar(snapshot.positions[key]) end
    end
    self:Set(snapshot.standalone)
end
-- Capture only inside the explicit, out-of-combat binding session.
local function finish(save)
    local draft=B.binding
    if not draft then return end
    if save then
        if InCombatLockdown() or draft.set~=GetCurrentBindingSet() or draft.spec~=GetSpecialization() then return end
        local keys={}
        for k in pairs(draft.keys) do
            if (GetBindingAction(k) or "")~=draft.old[k] then
                B.prompt:SetText("Bindings changed. Cancel and reopen.");return
            end
            keys[#keys+1]=k
        end
        local function write(data)
            for _,k in ipairs(keys) do
                if not SetBinding(k,data[k]~="" and data[k] or nil) then return false end
            end
            return SaveBindings(draft.set)~=false
        end
        if #keys>0 and not write(draft.keys) then
            B.prompt:SetText(write(draft.old) and "Save failed. Previous keys restored." or "Restore failed. Check key bindings.")
            return
        end
        config().standalone=true
    end
    B.binding=nil
    B.panel:Hide()
    for _,pad in pairs(B.pads) do pad:Hide() end
    B:Refresh()
end
local function stage(key)
    local d=B.binding
    if not d or InCombatLockdown() then return end
    if key=="ESCAPE" then finish(false);return end
    if not d.hover or key:match("^[LR]SHIFT$") or key:match("^[LR]CTRL$") or key:match("^[LR]ALT$")
        or key=="UNKNOWN" or key=="PRINTSCREEN" then return end
    key=(IsAltKeyDown() and "ALT-" or "")..(IsControlKeyDown() and "CTRL-" or "")..(IsShiftKeyDown() and "SHIFT-" or "")..key
    local old=GetBindingAction(key) or ""
    local new=d.hover
    if old~="" and old~=new and d.confirm~=key..new then
        d.confirm=key..new
        B.prompt:SetText(key.." replaces "..old..". Press again to confirm.")
        return
    end
    d.confirm=nil;d.keys[key]=new;d.old[key]=old
    B.prompt:SetText(key.."  →  "..new.."   /   Save to apply")
end
function B:Bind()
    if InCombatLockdown() or self.binding then return end
    if ReboundHUD then ReboundHUD:Close() end
    local set=GetCurrentBindingSet()
    self.binding={keys={},old={},set=set,spec=GetSpecialization()}
    local ok,err=pcall(self.Refresh,self)
    if not ok then self.binding=nil;self:Refresh();error(err) end
    if not self.panel then
        local p=CreateFrame("Frame",nil,UIParent)
        self.panel=p;self.pads={}
        p:SetSize(540,74);p:SetPoint("TOP",0,-35)
        p:SetFrameStrata("FULLSCREEN_DIALOG");ReboundUI:Panel(p)
        p:EnableKeyboard(true)
        p:SetScript("OnKeyDown",function(_,key)stage(key)end)
        self.prompt=p:CreateFontString(nil,"OVERLAY","GameFontHighlight")
        self.prompt:SetPoint("TOP",0,-10);self.prompt:SetWidth(520)
        for i,title in ipairs({"Save","Cancel"}) do
            local save=i==1
            local b=ReboundUI:NewButton(p)
            b:SetSize(110,25);b:SetText(title);b:SetPoint("BOTTOM",(i-1.5)*124,8)
            b:SetScript("OnClick",function()finish(save)end)
            if save then self.save=b end
        end
    end
    for b,info in pairs(self.byButton) do
        local pad=self.pads[b]
        if not pad then
            pad=CreateFrame("Frame",nil,info.bar==1 and UIParent or b:GetParent())
            pad:SetFrameStrata("DIALOG")
            pad:EnableMouse(true);pad:EnableMouseWheel(true)
            pad:SetAllPoints(b)
            local cmd=self:Command(info.bar,info.index)
            pad:SetScript("OnEnter",function()
                local d=B.binding
                if not d then return end
                d.hover=cmd;d.confirm=nil
                local shown={}
                for _,key in ipairs({GetBindingKey(cmd)}) do
                    if not d.keys[key] then shown[#shown+1]=key end
                end
                for key,target in pairs(d.keys) do
                    if target==cmd then shown[#shown+1]=key end
                end
                B.prompt:SetText(("Bar %d / %d   %s   |   Right click clears"):format(
                    info.bar,info.index,#shown>0 and table.concat(shown,", ") or "Unbound"))
            end)
            pad:SetScript("OnLeave",function()if B.binding then B.binding.hover=nil end end)
            pad:SetScript("OnMouseDown",function(_,btn)
                if btn=="RightButton" and B.binding then
                    local d=B.binding
                    for k,target in pairs(d.keys) do
                        if target==cmd then d.keys[k]=nil end
                    end
                    for _,k in ipairs({GetBindingKey(cmd)}) do
                        if not d.keys[k] then d.keys[k]="";d.old[k]=cmd end
                    end
                    B.prompt:SetText("Keys cleared in preview. Save to apply.")
                    return
                end
                local key=btn=="MiddleButton" and "BUTTON3" or btn:upper():match("^BUTTON%d+$")
                if key then stage(key) end
            end)
            pad:SetScript("OnMouseWheel",function(_,d)stage(d>0 and "MOUSEWHEELUP" or "MOUSEWHEELDOWN")end)
            local hi=pad:CreateTexture(nil,"HIGHLIGHT")
            hi:SetAllPoints();hi:SetColorTexture(.32,.75,.7,.42)
            self.pads[b]=pad
        end
        pad:SetShown(not hiddenButtons[b])
    end
    if ReboundNativeWorkspaceFrame then ReboundNativeWorkspaceFrame:Hide() end
    self.prompt:SetText((set==1 and "Account" or "Character").." / Hover a button and press a key. Esc cancels.")
    self.panel:Show()
end
local events=CreateFrame("Frame")
B.events=events
-- Blizzard can re-anchor the menu and progress tracks after our login event.
-- Coalesce changes and let PLAYER_REGEN_ENABLED handle combat deferral.
local queued=false
local function settle()
    queued=false
    if InCombatLockdown() or (UnitHasVehicleUI and UnitHasVehicleUI("player"))
        or (C_PetBattles and C_PetBattles.IsInBattle()) then return end
    if B.running then
        -- Damage meters can acquire their window bounds after PLAYER_ENTERING_WORLD.
        for _,key in ipairs({"sideBar","utilityBar"}) do
            local f=B.groups[key]
            local c=ReboundLayout:MapTool(key)
            f:ClearAllPoints();f:SetPoint("CENTER",UIParent,"CENTER",c.x,c.y)
        end
        layoutChrome();layoutPet();layoutQuest(true)
    end
    if ReboundTrackers then ReboundTrackers:Refresh() end
end
local function queueLayout()
    if not queued and C_Timer then queued=true;C_Timer.After(.15,settle) end
end
local watchedQuest={}
local function watchQuest(f)
    if not f or watchedQuest[f] then return end
    watchedQuest[f]=true
    f:HookScript("OnShow",function()if B.running then queueLayout() end end)
end
events:RegisterEvent("UPDATE_EXTRA_ACTIONBAR")
for _,e in ipairs({"UPDATE_SHAPESHIFT_FORMS","UNIT_EXITED_VEHICLE","PET_BATTLE_CLOSE","PLAYER_LEVEL_UP","UPDATE_FACTION","UNIT_PET"}) do
    events:RegisterEvent(e)
end
for _,e in ipairs({"PLAYER_ENTERING_WORLD","PLAYER_REGEN_ENABLED","PLAYER_REGEN_DISABLED",
    "PLAYER_SPECIALIZATION_CHANGED","UPDATE_BINDINGS","UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED"}) do events:RegisterEvent(e) end
events:SetScript("OnEvent",function(_,e,unit)
    if e=="PLAYER_ENTERING_WORLD" or e=="UPDATE_EXTRA_ACTIONBAR" then
        watchQuest(ExtraActionBarFrame);watchQuest(ZoneAbilityFrame)
        if e=="UPDATE_EXTRA_ACTIONBAR" then
            if B.running then layoutQuest(true) end
            return
        end
    end
    if e=="PLAYER_SPECIALIZATION_CHANGED" and unit and unit~="player" then return end
    if (e=="UNIT_EXITED_VEHICLE" or e=="UNIT_PET") and unit~="player" then return end
    if e=="UPDATE_SHAPESHIFT_FORMS" or e=="UNIT_PET" or e=="UNIT_EXITED_VEHICLE" or e=="PET_BATTLE_CLOSE" or e=="PLAYER_LEVEL_UP" or e=="UPDATE_FACTION" then
        if B.running then queueLayout() end
        return
    end
    if e=="UPDATE_BINDINGS" then if B.running then B:RefreshKeys() end;return end
    if B.binding then finish(false) end
    if e~="PLAYER_REGEN_DISABLED" then B:Refresh() end
    if e=="PLAYER_ENTERING_WORLD" or e=="PLAYER_SPECIALIZATION_CHANGED" then queueLayout() end
end)
local elapsed=0
events:SetScript("OnUpdate",function(_,dt)
    if not B.running then return end
    elapsed=elapsed+dt
    if elapsed>.16 then elapsed=0;B:Paint() end
end)
