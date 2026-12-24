-- Only a committed draft is read by the live HUD. All movers are unprotected.
local H=ReboundHUD
local min,max,floor=math.min,math.max,math.floor
local function clone(source)
    local out={}
    for k,c in pairs(source) do
        out[k]={}
        for name,v in pairs(c) do out[k][name]=v end
    end
    return out
end
local function busy()
    return InCombatLockdown() or (ReboundBossMods and ReboundBossMods.encounter)
end
local function push()
    H.history[#H.history+1]=clone(H.draft)
    if #H.history>32 then table.remove(H.history,1) end
end
local common={
    {"w","Width",60,480,4},{"h","Height",8,100,2},
    {"x","X",-10000,10000,1},{"y","Y",-10000,10000,1},
    {"opacity","Opacity",20,100,5},{"bg","Backdrop",0,100,5},
    {"border","Border",0,3,1},{"texture","Texture",{"Flat","Classic"}},
    {"color","Colour",{"Mint","Sky","Gold","Violet","Rose","Grey"}},
    {"font","Font size",9,24,1},
}
local unit={
    {"name","Name",{true,false}},{"text","Value",{"Both","Health","Percent","Missing","Power","Off"}},
    {"portrait","Portrait",{true,false}},{"power","Power bar",0,10,1},
    {"alignment","Text",{"Left","Center","Right"}},
}
local resource={
    {"source","Power",{"Auto","Primary","Mana"}},{"number","Value",{true,false}},
    {"segments","Points",{true,false}},{"gap","Spacing",0,12,1},
    {"threshold","Gold at %",0,100,5},
}
local classColors={"Class","Mint","Sky","Gold","Violet","Rose","Grey"}
local typeface={"typeface","Font",{"Default","Arial","Friz"}}
local function field(key,i)
    if i==16 then return typeface end
    if i<=#common then return common[i] end
    return (key=="resource" and resource or unit)[i-#common]
end
local function selectKey(key)
    H.selected=key
    if H.mapping then H.focusRow=true end
    H:Refresh()
end
local function edit(key,fn)
    if not H.draft or H.drag or busy() then return end
    local c=H.draft[key]
    if c.locked then return end
    push()
    fn(c)
    if H.types[key] then H:Fit(key,c) else H:FitExtra(key,c) end
    H:Refresh()
end
function H:Change(i,delta)
    local key=self.selected
    if self.mapping and not self.types[key] and i<=2 then
        local m=self.items[key]
        if m.tool then edit(key,function(c)c.size=c.size+delta*m.step end)
        elseif m.rank then self:Adjust("icons",delta) end
        return
    end
    if self.mapping and self.draft[key].inline and (i==3 or i==4) then
        local axis=i==3 and "x" or "y"
        for _,v in pairs(self.draft) do
            if v.inline and v.locked then return end
        end
        push()
        for k,v in pairs(self.draft) do
            if v.inline then v[axis]=v[axis]+delta;self:FitExtra(k,v) end
        end
        self:Refresh()
        return
    end
    local def=field(key,i)
    edit(key,function(c)
        local k,values=def[1],def[3]
        if type(values)=="table" then
            if k=="color" and key~="resource" then values=classColors end
            for j,v in ipairs(values) do
                if v==c[k] then c[k]=values[(j-1+delta)%#values+1];break end
            end
        else
            local factor=IsShiftKeyDown() and 5 or 1
            c[k]=min(def[4],max(values,c[k]+def[5]*delta*factor))
        end
    end)
end
function H:Action(action)
    if not self.draft or busy() or self.drag then return end
    local key=self.selected
    local c=self.draft[key]
    if action=="stock" then
        push()
        self.draft.player.hideStock=not self.draft.player.hideStock
        self.draft.player.stockChoice=true
    elseif self.mapping and c.corner and (action=="corner" or action=="flow") then
        edit(key,function(v)
            if action=="corner" then
                v.corner=({TOPLEFT="TOPRIGHT",TOPRIGHT="BOTTOMRIGHT",BOTTOMRIGHT="BOTTOMLEFT",BOTTOMLEFT="TOPLEFT"})[v.corner]
            else
                v.flow=v.flow=="Across" and "Vertical" or "Across"
                local _,_,w,h=ReboundLayout:TrackerGrid(key,v.flow)
                v.x=v.x+(w*v.size/100-v.w)*(v.corner:find("RIGHT") and -.5 or .5)
                v.y=v.y+(h*v.size/100-v.h)*(v.corner:find("BOTTOM") and -.5 or .5)
            end
        end)
        return
    elseif action=="align" and self.mapping then
        push();self:AlignIcons(true)
    elseif action=="separate" and self.mapping then
        push()
        self:Separate()
    elseif action=="home" and self.mapping and not c.locked then
        push()
        local m=self.items[key]
        if m.bigwigs then
            c.x,c.y,c.pinned=m.base.x,m.base.y,false
        else c.x,c.y,c.pinned,c.inline=m.homeX,m.homeY,false,nil end
    elseif action=="undo" then
        if #self.history>0 then self.draft=table.remove(self.history) end
    elseif action=="lock" then
        push()
        c.locked=not c.locked
    elseif action=="all" then
        push()
        local lock=false
        for _,k in ipairs(self.mapping and self.keys or self.order) do
            if not self.draft[k].locked then lock=true end
        end
        for _,k in ipairs(self.mapping and self.keys or self.order) do
            self.draft[k].locked=lock
        end
    elseif action=="snap" then
        self.snap=not self.snap
    elseif action=="compact" then
        if ReboundTrackers then self:InitMap() end
        push()
        if ReboundTrackers then
            for _,k in ipairs({"playerCast","targetCast","focusCast","petCast","buffs","internalCD"}) do
                if not self.draft[k].locked then self.draft[k].enabled=true end
            end
        end
        for _,k in ipairs({"player","target","pet","targettarget","focus","resource"}) do
            local v=self.draft[k]
            if not v.locked then
                local defaults=self:Default(k)
                v.w,v.h=defaults.w,defaults.h
                v.enabled=true
                self:Fit(k,v)
            end
        end
        if ReboundTrackers then
            local db=ReboundLayoutDB and ReboundLayoutDB[self.editId]
            self:AlignIcons(not (db and db.aligned));self:Separate(true)
        end
    elseif not c.locked then
        push()
        if action=="reset" then self.draft[key]=self:Default(key);self:Fit(key,self.draft[key])
        elseif action=="toggle" then c.enabled=not c.enabled
        elseif action=="center" then c.x,c.y=0,0
        elseif action=="match" then
            local other=key=="player" and "target" or "player"
            local dest=self.draft[other]
            if not dest.locked then
                local x,y,on,hide,choice=dest.x,dest.y,dest.enabled,dest.hideStock,dest.stockChoice
                for k,v in pairs(c) do dest[k]=v end
                dest.x,dest.y,dest.enabled=x,y,on
                dest.hideStock=hide
                dest.stockChoice=choice
                self:Fit(other,dest)
            end
        end
    end
    self:Refresh()
end
local function dragStart(key,frame)
    if not H.draft or H.drag or busy() then return end
    selectKey(key)
    if H.draft[key].locked then return end
    H.drag=frame
    H.dragKind=H.mapping and IsShiftKeyDown() and H.items[key].kind
    frame:StartMoving()
end
local function stop(frame,key)
    if H.drag~=frame then return end
    frame:StopMovingOrSizing()
    H.drag=nil
    local x,y=frame:GetCenter()
    if not x or not H.draft then return end
    local step=H.snap and 8 or 1
    edit(key,function(c)
        local oldX,oldY=c.x,c.y
        c.x=floor((x-UIParent:GetWidth()/2)/step+.5)*step
        c.y=floor((y-UIParent:GetHeight()/2)/step+.5)*step
        if c.inline then
            local dx,dy=c.x-oldX,c.y-oldY
            c.x,c.y=oldX,oldY
            local w,h=UIParent:GetWidth(),UIParent:GetHeight()
            for _,v in pairs(H.draft) do
                if v.inline then
                    if v.locked then dx,dy=0,0;break end
                    local mx,my=(w-v.w)/2-2,(h-v.h)/2-2
                    dx=min(dx,mx-v.x);dx=max(dx,-mx-v.x)
                    dy=min(dy,my-v.y);dy=max(dy,-my-v.y)
                end
            end
            for _,v in pairs(H.draft) do if v.inline then v.x,v.y=v.x+dx,v.y+dy end end
        elseif H.dragKind then
            for _,k in ipairs(H.keys) do
                local v=H.draft[k]
                if k~=key and H.items[k].kind==H.dragKind and not v.locked and not v.inline and H:InScene(k) then
                    v.x,v.y=v.x+c.x-oldX,v.y+c.y-oldY
                    H:FitExtra(k,v)
                end
            end
        end
    end)
    H.dragKind=nil
end
local function handle(key)
    local f=CreateFrame("Frame",nil,UIParent)
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:EnableMouseWheel(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnMouseDown",function(_,button)
        if H.drag or not H.draft then return end
        if H.inspector then H.inspector:Hide() end
        selectKey(key)
        if button=="RightButton" and H.mapping then H:Inspect(key) end
    end)
    f:SetScript("OnDragStart",function() dragStart(key,f) end)
    f:SetScript("OnDragStop",function() stop(f,key) end)
    f:SetScript("OnMouseWheel",function(_,d)
        if H.drag then return end
        H.selected=key
        H:Change(IsControlKeyDown() and 2 or 1,d>0 and 1 or -1)
    end)
    f.ring=CreateFrame("Frame",nil,f)
    f.ring:SetFrameLevel(f:GetFrameLevel()+6)
    f.ring:SetPoint("TOPLEFT",-2,2)
    f.ring:SetPoint("BOTTOMRIGHT",2,-2)
    f.ring:SetBackdrop({edgeFile="Interface/Buttons/WHITE8X8",edgeSize=1})
    return f
end
local function text(p,x,y,w,h,size)
    local a=p:CreateFontString(nil,"OVERLAY",size or "GameFontHighlightSmall")
    a:SetPoint("TOPLEFT",x,-y)
    a:SetSize(w,h)
    a:SetJustifyH("LEFT")
    return a
end
local function tint(b,on)
    if on then
        b:SetBackdropColor(.07,.31,.31,1)
        b:SetBackdropBorderColor(.2,.86,.78,1)
    else
        b:SetBackdropColor(.08,.12,.15,1)
        b:SetBackdropBorderColor(.25,.34,.38,1)
    end
end
local function button(p,x,y,w,h,title,fn)
    local b=CreateFrame("Button",nil,p)
    ReboundUI:Button(b)
    b:SetPoint("TOPLEFT",x,-y)
    b:SetSize(w,h)
    b:SetText(title)
    b:SetScript("OnClick",fn)
    return b
end
local function control(p,i)
    local x=14+(i-1)%2*178
    local y=205+floor((i-1)/2)*37
    local row={}
    row.name=text(p,x,y,79,30)
    row.less=button(p,x+79,y+3,21,24,"-",function()H:Change(i,-1)end)
    row.value=text(p,x+100,y,53,30)
    row.value:SetJustifyH("CENTER")
    row.more=button(p,x+153,y+3,21,24,"+",function()H:Change(i,1)end)
    return row
end
local directions={LEFT={3,-1},RIGHT={3,1},UP={4,1},DOWN={4,-1}}
local function build()
    local p=CreateFrame("Frame","ReboundEditMode",UIParent)
    H.panel=p
    H.handles={}
    H.tabs={}
    H.controls={}
    H.buttons={}
    p:SetSize(380,634)
    p:SetFrameStrata("FULLSCREEN_DIALOG")
    p:SetPoint("TOPLEFT",UIParent,"TOPLEFT",12,-12)
    p:SetMovable(true)
    p:EnableMouse(true)
    p:SetClampedToScreen(true)
    p:RegisterForDrag("LeftButton")
    p:SetScript("OnDragStart",function() p:StartMoving() end)
    p:SetScript("OnDragStop",function() p:StopMovingOrSizing();H.panelMoved=true end)
    p:EnableKeyboard(true)
    p:SetPropagateKeyboardInput(true)
    p:SetScript("OnKeyDown",function(_,key)
        if busy() then return end
        local dir=directions[key]
        if GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus() then p:SetPropagateKeyboardInput(true);return end
        p:SetPropagateKeyboardInput(not dir and key~="ESCAPE")
        if key=="ESCAPE" then H:Close()
        elseif dir then H:Change(dir[1],dir[2]) end
    end)
    ReboundUI:Panel(p)
    text(p,14,9,220,25,"GameFontNormalLarge"):SetText("REBOUND   /   Edit Mode")
    H.specLabel=text(p,226,9,137,25)
    if H.InitMap then
        H.specLabel:Hide()
        H.mapButton=button(p,226,9,140,25,"All movers",function() H:MapMode(true) end)
    end
    for i,key in ipairs(H.order) do
        local k=key
        H.tabs[k]=button(p,14+(i-1)%3*119,43+floor((i-1)/3)*30,114,26,H.types[k].label,
            function()
                if not H.panelMoved then
                    local x,_,width=H:Bounds(k,H.draft[k])
                    local right=x<0 and x+(UIParent:GetWidth()-width)/2<400
                    local side=right and "TOPRIGHT" or "TOPLEFT"
                    p:ClearAllPoints()
                    p:SetPoint(side,UIParent,side,right and -12 or 12,-12)
                end
                selectKey(k)
            end)
    end
    local function action(name,x,y,w,title)
        H.buttons[name]=button(p,x,y,w,26,title,function() H:Action(name) end)
    end
    action("toggle",14,140,150,"")
    action("lock",170,140,91,"")
    action("all",267,140,99,"")
    H.summary=text(p,14,173,352,24,"GameFontHighlight")
    for i=1,16 do H.controls[i]=control(p,i) end
    action("match",192,547,174,"Copy style to Target")
    action("center",14,509,82,"Centre")
    action("snap",101,509,85,"")
    action("reset",191,509,84,"Reset item")
    action("undo",280,509,86,"Undo")
    H.note=text(p,14,541,352,38)
    H.buttons.compact=button(p,14,590,114,30,"Compact PvE",function()H:Action("compact")end)
    H.buttons.cancel=button(p,134,590,100,30,"Cancel",function()H:Close()end)
    H.buttons.save=button(p,240,590,126,30,"Apply & close",function()H:Commit()end)
    tint(H.buttons.save,true)
    -- Intercept clicks on the old, still secure unit buttons while moving previews.
    H.canvas=CreateFrame("Frame",nil,UIParent)
    H.canvas:SetAllPoints()
    H.canvas:SetFrameStrata("HIGH")
    H.canvas:EnableMouse(true)
    if H.InitMap then H:BuildMapPanel(text,button,tint,handle) end
    H.guides={}
    for i=1,2 do
        local g=H.canvas:CreateTexture(nil,"BACKGROUND")
        g:SetColorTexture(.26,.86,.76,.42)
        g:SetPoint("CENTER")
        H.guides[i]=g
    end
end
function H:Refresh()
    if self.mapping then
        self:RenderMap()
        if self.locker then self:UpdateLocker() end
        return
    end
    local key=self.selected
    local selected=self.draft[key]
    local all=true
    local showRaid=key=="raid" or (key~="party" and self.draft.raid.enabled and
        (not self.draft.party.enabled or IsInRaid()))
    for _,k in ipairs(self.order) do
        local c=self.draft[k]
        if not c.locked then all=false end
        local tab=self.tabs[k]
        tint(tab,k==key)
        tab:SetText((c.enabled and "|cff77edd3+|r " or "")..self.types[k].label)
        local f=self.handles[k]
        if k==key or (c.enabled and not (k=="party" and showRaid or k=="raid" and not showRaid)) then
            f=f or handle(k)
            self.handles[k]=f
            self:Preview(f,k,c,self.editId)
            f.ring:SetBackdropBorderColor(.23,.94,.79,k==key and 1 or .26)
            f:Show()
        elseif f then f:Hide() end
    end
    self.handles[key]:Raise()
    local b=self.buttons
    b.toggle:SetText(selected.enabled and "In game: ON" or "Enable in game")
    tint(b.toggle,selected.enabled)
    b.lock:SetText(selected.locked and "Unlock" or "Lock")
    b.all:SetText(all and "Unlock all" or "Lock all")
    b.snap:SetText(self.snap and "Grid: 8" or "Grid: 1")
    local pair=key=="player" or key=="target"
    b.match:SetShown(pair)
    if pair then
        local dest=key=="player" and "target" or "player"
        b.match:SetText("Copy style to "..self.types[dest].label)
        b.match:SetEnabled(not self.draft[dest].locked and not selected.locked)
    end
    b.undo:SetEnabled(#self.history>0)
    for _,name in ipairs({"reset","center","toggle"}) do b[name]:SetEnabled(not selected.locked) end
    for i,row in ipairs(self.controls) do
        local def=field(key,i)
        local v=selected[def[1]]
        row.name:SetText(def[2])
        row.value:SetText(type(v)=="boolean" and (v and "On" or "Off") or tostring(v))
        row.less:SetEnabled(not selected.locked)
        row.more:SetEnabled(not selected.locked)
    end
    self.summary:SetText(("%s   |cff93b4c2%d x %d   /   X %d   Y %d|r"):format(
        self.types[key].label,selected.w,selected.h,selected.x,selected.y))
    local hint="Drag to move. Arrows nudge. Wheel changes width.\nCtrl + wheel changes height. Shift speeds up steps."
    self.note:SetWidth(pair and 174 or 352)
    if pair then hint="Drag to move. Wheel for width, Ctrl + wheel for height." end
    if selected.locked then hint="Locked for this spec. Unlock to edit this item."
    elseif key=="resource" and selected.source=="Mana" and UnitPowerMax("player",0)<=0 then
        hint="No mana in this form. This bar will hide in game."
    elseif not selected.enabled then
        hint="Preview only. Click Enable in game to show this item."
    elseif pair and oUF_Player then
        hint="Other addons' unit frames stay active."
    elseif key~="resource" and oUF_Player then
        hint="Extra Rebound frames. Other unit frames stay active.\nDrag to move. Arrows nudge. Ctrl + wheel resizes height."
    end
    self.note:SetText(hint)
end
local function showLive(visible)
    for key,root in pairs(H.frames) do
        local opacity=key=="resource" and H.active[key].opacity/100 or 1
        root:SetAlpha(visible and opacity or 0)
    end
end
function H:Close()
    if not self.draft then return end
    if self.drag then self.drag:StopMovingOrSizing();self.drag=nil end
    if self.items then self:EndMap() end
    if self.locker then self.locker:Hide();self.inspector:Hide() end
    self.panel:StopMovingOrSizing()
    self.panel:Hide()
    self.canvas:Hide()
    showLive(true)
    for _,f in pairs(self.handles) do f:Hide() end
    for _,g in ipairs(self.guides) do g:Hide() end
    self.draft,self.history,self.editId=nil,nil,nil
end
function H:Commit()
    if not self.draft or busy() or self.drag then return end
    if self.editId~=self:Spec() then self:Close();return end
    local profile={}
    for _,k in ipairs(self.order) do profile[k]=self.draft[k] end
    local previous=ReboundLayoutDB and ReboundLayoutDB[self.editId]
    local before=ReboundProfiles and ReboundProfiles:Export()
    local ok,err=pcall(function()
        self:Apply(profile)
        -- Stage replacements for our layout only. Tool settings use copy-on-write.
        local staged={}
        for k,v in pairs(previous or {}) do staged[k]=v end
        ReboundLayoutDB=ReboundLayoutDB or {}
        ReboundLayoutDB[self.editId]=staged
        self:Store(self.editId,clone(profile))
        if self.items then self:SaveMap();self:MoveExternal() end
        if before then ReboundProfiles:Remember(self.editId,before) end
    end)
    if not ok then
        if ReboundLayoutDB then ReboundLayoutDB[self.editId]=previous end
        local restored,reason=pcall(self.Apply,self)
        if self.items then pcall(self.RefreshMapTargets,self) end
        showLive(false)
        print("Rebound: layout not saved. "..tostring(err))
        if not restored then print("Rebound: reload to restore the saved layout. "..tostring(reason)) end
        return
    end
    self:Close()
end
function H:Open(map)
    if ReboundPreferences and ReboundPreferences.panel then ReboundPreferences.panel:Hide() end
    if ReboundBars and ReboundBars.binding then print("Rebound: save or cancel bindings first.");return end
    if self.draft and self.mapping~=nil and (not not map)~=self.mapping then
        self:MapMode(not not map);return
    end
    if self.draft then self:Close();return end
    if busy() then print("Rebound: edit outside combat and encounters.");return end
    local id,name
    local i=GetSpecialization()
    if i then id,name=GetSpecializationInfo(i) end
    if not id then print("Rebound: select a specialization first.");return end
    if ReboundLayout then ReboundLayout:Close() end
    if ReboundNativeWorkspaceFrame then ReboundNativeWorkspaceFrame:Hide() end
    if ReboundQuickMenu then ReboundQuickMenu:Hide() end
    if not self.panel then build() end
    self.selected="resource"
    self.history={}
    self.editId=id
    self.specName=name
    self.draft=self:Profile(id)
    self.specLabel:SetText(name)
    local w,h=UIParent:GetWidth(),UIParent:GetHeight()
    self.panel:SetScale(min(1,(h-12)/634,(w-12)/380))
    self.guides[1]:SetSize(1,h)
    self.guides[2]:SetSize(w,1)
    for _,g in ipairs(self.guides) do g:Show() end
    self.panel:Show()
    if self.InitMap then self:MapMode(not not map) else self:Refresh() end
    showLive(false)
    self.canvas:Show()
end


-- All controls below edit the same draft as the full item list. No protected
-- buttons, action slots or addon settings change while dragging a preview.
function H:Adjust(option,delta)
    if not self.mapping or self.drag or busy() then return end
    local k=self.selected
    local c,m=self.draft[k],self.items[k]
    if c.locked then return end
    if option=="icons" or option=="gap" then
        push()
        local size=c.inline and c.w or 30
        self:AlignIcons(true,size+(option=="icons" and delta*2 or 0),
            (c.gap or 4)+(option=="gap" and delta or 0))
        self:Refresh()
    elseif option=="spacing" then
        edit(k,function(v)v.spacing=min(10,max(0,v.spacing+delta))end)
    elseif option=="visibility" then
        edit(k,function(v)v.barHidden=not v.barHidden end)
    elseif option=="count" or option=="cols" then
        edit(k,function(v) v[option]=v[option]+delta end)
    elseif option=="twelve" then
        edit(k,function(v)v.cols,v.count=4,12 end)
    elseif option=="defaults" then
        edit(k,function(v)
            v.size=100
            if m.barGroup then v.cols,v.count,v.spacing,v.barHidden=m.defaultCols,m.capacity,3,false end
        end)
    elseif type(option)=="number" then self:Change(option,delta)
    else self:Action(option) end
end

local function floating(w,h)
    local f=CreateFrame("Frame",nil,UIParent)
    f:SetSize(w,h);f:SetClampedToScreen(true);f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:EnableMouse(true);f:SetMovable(true);f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function()f:StartMoving()end)
    f:SetScript("OnDragStop",function()f:StopMovingOrSizing()end)
    ReboundUI:Panel(f);f:SetBackdropColor(.045,.069,.086,.99)
    f:Hide()
    return f
end
local function buildLocker()
    local p=floating(590,44)
    H.locker=p
    p:SetPoint("TOP",UIParent,"TOP",0,-6)
    local function action(id,x,w,title,fn)
        p[id]=button(p,x,8,w,28,title,fn)
    end
    action("save",8,112,"Lock & save",function()H:Commit()end)
    tint(p.save,true)
    action("items",126,74,"Items",function()
        H.inspector:Hide();H.panel:SetShown(not H.panel:IsShown())
    end)
    action("align",206,88,"Align WA",function()H:Action("align")end)
    action("fix",300,116,"Separate",function()H:Action("separate")end)
    action("undo",422,72,"Undo",function()H:Action("undo")end)
    action("cancel",500,82,"Cancel",function()H:Close()end)
    p:EnableKeyboard(true);p:SetPropagateKeyboardInput(true)
    p:SetScript("OnKeyDown",function(_,key)
        if H.panel:IsShown() or busy() then p:SetPropagateKeyboardInput(true);return end
        p:SetPropagateKeyboardInput(key~="ESCAPE")
        if key=="ESCAPE" then
            if H.inspector:IsShown() then H.inspector:Hide() else H:Close() end
        end
    end)
    local q=floating(278,224)
    H.inspector=q
    q.title=text(q,12,10,217,22,"GameFontNormal")
    q.title:SetWordWrap(false)
    button(q,238,6,32,24,"X",function()q:Hide()end)
    q.rows={}
    for i=1,3 do
        local y=37+(i-1)*33
        local r={}
        q.rows[i]=r
        r.label=text(q,12,y,111,26)
        r.minus=button(q,126,y,31,26,"-",function()H:Adjust(r.option,-1)end)
        r.value=text(q,158,y,75,26);r.value:SetJustifyH("CENTER")
        r.plus=button(q,234,y,31,26,"+",function()H:Adjust(r.option,1)end)
    end
    q.corner=button(q,12,72,123,26,"",function()H:Action("corner")end)
    q.flow=button(q,141,72,124,26,"",function()H:Action("flow")end)
    q.note=text(q,12,135,253,42)
    q.twelve=button(q,12,139,253,28,"12 buttons / 4 columns",function()H:Adjust("twelve")end)
    q.lock=button(q,12,182,96,29,"",function()H:Action("lock")end)
    q.less=button(q,12,217,30,27,"-",function()H:Adjust("spacing",-1)end)
    q.space=text(q,44,217,80,27);q.space:SetJustifyH("CENTER")
    q.plus=button(q,124,217,30,27,"+",function()H:Adjust("spacing",1)end)
    q.visibleBar=button(q,158,217,107,27,"",function()H:Adjust("visibility")end)
    q.more=button(q,114,182,151,29,"",function()
        local m=H.items[H.selected]
        if m.native then
            q:Hide();p:Hide();H.panel:Show();H:MapMode(false)
        elseif m.bigwigs or m.uid and not m.rank then H:Action("home")
        elseif m.rank then H:Action("align")
        elseif m.barGroup then H:Adjust("defaults")
        else H:Action("toggle") end
    end)
end
function H:Inspect(k)
    if not self.mapping or not self.items[k] then return end
    if not self.locker then buildLocker() end
    self.selected=k
    local q,c=self.inspector,self.draft[k]
    q.key=k;q:ClearAllPoints()
    local right=c.x+c.w/2+300<UIParent:GetWidth()/2
    q:SetPoint(right and "LEFT" or "RIGHT",UIParent,"CENTER",c.x+(right and 1 or -1)*(c.w/2+12),c.y)
    q:Show();q:Raise();self:Refresh()
end
function H:UpdateLocker()
    local p,q=self.locker,self.inspector
    if p:IsShown() then
        p.undo:SetEnabled(#self.history>0)
        p.fix:SetText(self.overlaps>0 and ("Separate ("..self.overlaps..")") or "No overlaps")
        p.fix:SetEnabled(self.overlaps>0)
    end
    if not q:IsShown() then return end
    if self.selected~=q.key then q:Hide();return end
    local m,c=self.items[q.key],self.draft[q.key]
    q.title:SetText(m.label)
    local function row(i,name,value,option)
        local r=q.rows[i]
        r.option=option
        for _,f in ipairs({r.label,r.value,r.minus,r.plus}) do f:SetShown(option~=nil) end
        if option then
            r.label:SetText(name);r.value:SetText(tostring(value))
            r.minus:SetEnabled(not c.locked);r.plus:SetEnabled(not c.locked)
        end
    end
    for i=1,3 do row(i) end
    local note,more="Drag to move. Wheel to resize.",""
    q:SetHeight(m.barGroup and 256 or 224)
    q.space:SetShown(not not m.barGroup)
    for _,b in ipairs({q.less,q.plus,q.visibleBar}) do
        b:SetShown(not not m.barGroup);b:SetEnabled(not c.locked)
    end
    if m.barGroup then
        row(1,"Scale",c.size.."%",1)
        row(2,"Columns",c.cols,"cols");row(3,"Buttons",c.count,"count")
        q.space:SetText("Gap  "..c.spacing)
        q.visibleBar:SetText(c.barHidden and "Show bar" or "Hide bar")
        note=("%d columns x %d rows   /   %d of %d buttons"):format(c.cols,math.ceil(c.count/c.cols),c.count,m.capacity)
        if not c.enabled then note=note.."\nPreview only. Use Enable bars in /rb." end
        more="Reset grid"
    elseif m.native then
        row(1,"Width",c.w,1);row(2,"Height",c.h,2);row(3,"Opacity",c.opacity.."%",5)
        more="Frame settings"
    elseif m.rank then
        row(1,"Icon size",c.w,"icons");row(2,"Spacing",c.gap or 4,"gap")
        note="Size and spacing apply to the unlocked icons in the row."
        more="Align WA"
    elseif m.uid or m.bigwigs then
        note=m.bigwigs and "Drag the entire stack. BigWigs keeps its own style and timers." or "Drag to move this display."
        more="Reset position"
    else
        row(1,"Scale",c.size.."%",1)
        more=c.enabled and "Disable in game" or "Enable in game"
    end
    q.corner:SetShown(not not c.corner);q.flow:SetShown(not not c.corner)
    if c.corner then
        q.corner:SetText(self.mapPanel.corner:GetText());q.flow:SetText(self.mapPanel.flow:GetText())
        q.corner:SetEnabled(not c.locked);q.flow:SetEnabled(not c.locked)
    end
    local preset=m.capacity and m.capacity>=12 and (c.count~=12 or c.cols~=4)
    q.twelve:SetShown(not not preset);q.twelve:SetEnabled(not c.locked)
    q.note:SetShown(not preset)
    q.note:SetText(note);q.lock:SetText(c.locked and "Unpin" or "Pin")
    q.more:SetText(more);q.more:SetEnabled(not c.locked or m.native==true)
end
function H:Unlock(key)
    if busy() or (ReboundBars and ReboundBars.binding) then return end
    if not self.draft then self:Open(true) elseif not self.mapping then self:MapMode(true) end
    if not self.mapping then return end
    if not self.locker then buildLocker() end
    self.panel:Hide();self.locker:Show();self.inspector:Hide()
    local db=ReboundLayoutDB and ReboundLayoutDB[self.editId]
    if key=="compact" then self:Action("compact")
        if (not db or not next(db)) and self.overlaps>0 then self:Action("separate") end
    elseif key and self.items[key] then self:SelectTool(key);self:Inspect(key)
    else self:Refresh() end
end
