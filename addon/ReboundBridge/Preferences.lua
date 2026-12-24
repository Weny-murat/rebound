-- No installer runs on login. Changes are staged and require an explicit Keep.
local P=ReboundPreferences
P.sections={
    Display="matteFrames",
    Chat="chat compactChat chatGroups opacity hover font classes chatLock copy channels S W P R I G",
    Skins="tooltip map bags unified menu bw dbm details skada wa",
    Combat="plates plateWidth plateHeight party iconSize order kick defensive dispel groupEffects effectSize",
}
local defaults={matteFrames=true,chat=false,compactChat=false,chatGroups=true,unified=false,opacity=45,hover=true,font=13,chatLock=false,classes=true,copy=true,
    channels="SWPRIG",S=true,W=true,P=true,R=true,I=true,G=true,party=false,kick=true,
    defensive=true,dispel=true,order="kick defensive dispel",iconSize=22,
    groupEffects=false,effectSize=16,plates=false,plateWidth=118,plateHeight=14,tooltip=false,map=false,bags=false,menu=false,
    bw=false,dbm=false,details=false,skada=false,wa=false}
local function copy(t)
    local out={}
    for k,v in pairs(t or {}) do out[k]=v end
    return out
end
local function display()
    return {scale=GetCVar("uiScale"),use=GetCVar("useUiScale"),glow=GetCVar("ffxGlow"),actual=UIParent:GetScale()}
end
local function resolved()
    local t=copy(defaults)
    local db=ReboundLayoutDB and ReboundLayoutDB.appearance
    local localStyle=db and db[ReboundHUD:Spec()]
    for k,v in pairs(ReboundSettings.appearance or {}) do if defaults[k]~=nil then t[k]=v end end
    for k,v in pairs(localStyle or {}) do if defaults[k]~=nil then t[k]=v end end
    return t,localStyle
end
local function busy()
    return InCombatLockdown() or ReboundHUD.draft or ReboundBars.binding or (ReboundBossMods and ReboundBossMods.encounter)
end
local function button(parent,x,y,w,label,fn)
    local b=ReboundUI:NewButton(parent)
    b:SetFrameLevel(parent:GetFrameLevel()+5);b:EnableMouse(true);b:RegisterForClicks("LeftButtonUp")
    b:SetPoint("TOPLEFT",x,-y);b:SetSize(w,26);b:SetText(label)
    b:SetScript("OnClick",fn)
    return b
end
local function text(parent,x,y,w,style)
    local t=parent:CreateFontString(nil,"OVERLAY",style or "GameFontHighlightSmall")
    t:SetPoint("TOPLEFT",x,-y);t:SetJustifyH("LEFT");t:SetWidth(w)
    return t
end
local function window(w,h)
    local p=CreateFrame("Frame",nil,UIParent)
    p:SetSize(w,h);p:SetPoint("CENTER");p:SetFrameStrata("FULLSCREEN_DIALOG")
    p:SetMovable(true);p:EnableMouse(true);p:SetClampedToScreen(true)
    local grip=CreateFrame("Frame",nil,p)
    grip:SetPoint("TOPLEFT");grip:SetSize(w-55,38)
    grip:EnableMouse(true);grip:RegisterForDrag("LeftButton")
    grip:SetScript("OnDragStart",function()p:StartMoving()end)
    grip:SetScript("OnDragStop",function()p:StopMovingOrSizing()end)
    ReboundUI:Panel(p)
    p:Hide()
    return p
end
function P:TextBox(title,contents,import)
    if not self.box then
        local p=window(532,358)
        self.box=p
        p.title=text(p,16,14,460,"GameFontNormal")
        local scroll=CreateFrame("ScrollFrame",nil,p,"UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT",16,-44);scroll:SetSize(474,254)
        local edit=CreateFrame("EditBox",nil,scroll)
        edit:SetMultiLine(true);edit:SetAutoFocus(false);edit:SetWidth(470)
        edit:SetFontObject("ChatFontNormal");edit:SetMaxLetters(60000)
        edit:SetScript("OnEscapePressed",function()p:Hide()end)
        edit:SetScript("OnCursorChanged",function(_,_,y,_,h)
            local offset=scroll:GetVerticalScroll()
            if -y<offset then scroll:SetVerticalScroll(-y)
            elseif -y+h>offset+254 then scroll:SetVerticalScroll(-y+h-254) end
        end)
        scroll:SetScrollChild(edit);p.edit=edit
        p:SetScript("OnHide",function()edit:ClearFocus();edit:SetText("")end)
        button(p,380,315,132,"Close",function()p:Hide()end)
        p.load=button(p,16,315,146,"Preview layout",function()
            local s=edit:GetText()
            p:Hide();P:Load(s)
        end)
        text(p,172,323,204):SetText("Ctrl+A    Ctrl+C / Ctrl+V")
    end
    local p=self.box
    p.title:SetText(title);p.load:SetShown(not not import)
    p:Show();p:Raise();p.edit:SetText(contents or "");p.edit:SetFocus();p.edit:HighlightText()
end
function P:Load(code)
    if busy() or self.deadline then return end
    if ReboundProfiles:Preview(code,self.module) then self.panel:Hide()
    else self.panel.status:SetText("No compatible layout found. Check the text and selected section.") end
end
local function restoreDisplay(p)
    if p.glowChanged then SetCVar("ffxGlow",p.before.glow);ReboundSettings.pendingGlow=nil end
    if p.scaleChanged then UIParent:SetScale(p.before.actual) end
end
local function stopSample(self)
    if self.sample then self.sample=nil;ReboundGroupTools:PreviewGroup(nil) end
end
function P:Cancel()
    stopSample(self)
    if self.prompt then self.prompt:Hide() end
    if self.deadline then
        self.deadline=nil
        if InCombatLockdown() then self.pending=true;return end
        restoreDisplay(self);self.before=nil
        self:Apply(resolved())
    end
end
function P:Countdown()
    local remain=math.ceil(self.deadline-GetTime())
    if remain<=0 then
        self:Cancel()
        self:Open(self.page)
        self.panel.status:SetText("Preview expired. Previous settings restored.")
    else self.prompt.status:SetText("Preview  "..remain.." s") end
end
function P:Preview()
    if busy() or self.deadline then return end
    self.before=display()
    self.deadline=GetTime()+15
    -- Only persist this recovery record while an unconfirmed client CVar
    -- is active. A reload during combat must not leave glow changed.
    if self.glow then ReboundSettings.pendingGlow=self.before.glow end
    self.scaleChanged=self.scale~=nil
    self.glowChanged=self.glow~=nil
    local ok,err=pcall(function()
        if self.scaleChanged then
            UIParent:SetScale(self.scale)
            self.panel:SetScale(math.min(1,(UIParent:GetHeight()-8)/612))
        end
        if self.glowChanged then SetCVar("ffxGlow",self.glow) end
        self:Apply(copy(self.draft))
        if self.page=="Combat" and ReboundGroupTools and ReboundGroupTools.PreviewGroup then
            self.sample=true;ReboundGroupTools:PreviewGroup(self.count,self.role)
        end
    end)
    if not ok then self:Cancel();self.panel.status:SetText(tostring(err));return end
    if not self.prompt then
        local bar=CreateFrame("Frame",nil,UIParent)
        self.prompt=bar
        bar:SetSize(370,46);bar:SetPoint("TOP",UIParent,"TOP",0,-28)
        bar:SetFrameStrata("FULLSCREEN_DIALOG");bar:SetClampedToScreen(true)
        ReboundUI:Panel(bar)
        bar.status=text(bar,12,16,108)
        bar.keep=button(bar,122,10,134,"Keep changes",function()self:Keep()end)
        bar.cancel=button(bar,262,10,98,"Cancel",function()self:Cancel()end)
    end
    self.panel:Hide()
    self.prompt:Show();self.prompt:Raise()
    self:Countdown()
end
function P:Keep()
    if not self.deadline or busy() or self.spec~=ReboundHUD:Spec() then return end
    if self.deadline<=GetTime() then self:Countdown();return end
    local index=self.spec
    stopSample(self)
    ReboundLayoutDB=ReboundLayoutDB or {}
    ReboundLayoutDB.appearance=ReboundLayoutDB.appearance or {}
    local db=ReboundLayoutDB.appearance
    local previous=resolved()
    if self.scaleChanged then
        SetCVar("useUiScale",self.restoreAuto and "0" or "1")
        SetCVar("uiScale",self.restoreAuto and self.restoreAuto or self.scale)
    end
    ReboundLayoutDB.lastStyle=ReboundLayoutDB.lastStyle or {}
    local last=ReboundLayoutDB.lastStyle[index] or {style=copy(previous)}
    local changed=false
    -- Keep the preceding complete section. A font-only edit should not
    -- roll back a previously confirmed channel order or chat background.
    for _,section in pairs(self.sections) do
        local dirty=false
        for k in section:gmatch("%S+") do if self.draft[k]~=previous[k] then dirty=true end end
        if dirty then
            changed=true
            for k in section:gmatch("%S+") do last.style[k]=previous[k] end
        end
    end
    if self.scaleChanged or self.glowChanged then
        last.display=self.before;last.scale=self.scaleChanged;last.glow=self.glowChanged
    end
    ReboundLayoutDB.lastStyle[index]=last
    ReboundSettings.pendingGlow=nil
    if self.shared then
        ReboundSettings.appearance=copy(self.draft)
        db[index]=nil
    elseif self.inherit then db[index]=nil
    elseif changed then db[index]=copy(self.draft) end
    self.deadline=nil;self.before=nil
    self.prompt:Hide()
    self.panel:Hide()
end
local tabs={"Display","Chat","Skins","Combat","Profiles"}
local names={S="Say",W="Whisper",P="Party",R="Raid",I="Instance",G="Guild"}
local function build()
    local p=window(526,612)
    P.panel=p
    text(p,16,16,400,"GameFontNormalLarge"):SetText("REBOUND  /  Settings")
    p.tabs={};p.rows={}
    local function cancel()
        P:Cancel();p:Hide()
    end
    button(p,478,9,34,"X",cancel)
    for i,name in ipairs(tabs) do
        local page=name
        p.tabs[i]=button(p,15+(i-1)*100,46,96,name,function()
            if not P.deadline then P.page=page;P:Render() end
        end)
    end
    p.note=text(p,17,82,493)
    for i=1,15 do
        local y=113+(i-1)*26.5
        local row={label=text(p,18,y+7,240)}
        p.rows[i]=row
        row.left=button(p,262,y,32,"-",function()row.action(-1)end)
        row.value=button(p,298,y,174,"",function()row.action(0)end)
        row.right=button(p,476,y,32,"+",function()row.action(1)end)
    end
    p.scope=button(p,16,513,492,"",function()
        P.shared=not P.shared;P.inherit=false;P:Render()
    end)
    p.status=text(p,17,549,490)
    p.preview=button(p,16,573,234,"Preview for 15 s",function()
        if P.deadline then P:Keep() else P:Preview() end
    end)
    p.preview:SetBackdropColor(.06,.32,.31,1)
    button(p,260,573,248,"Cancel",cancel)
    p:SetScript("OnHide",function()if P.box then P.box:Hide() end end)
end
local function move(s,key,delta,sep)
    local keys={}
    for k in s:gmatch(sep=="" and "." or "%a+") do keys[#keys+1]=k end
    for i,k in ipairs(keys) do
        if k==key then
            local j=(i-1+delta)%#keys+1
            keys[i],keys[j]=keys[j],keys[i]
            break
        end
    end
    return table.concat(keys,sep)
end
function P:Render()
    local p,c=self.panel,self.draft
    local n=0
    for i,b in ipairs(p.tabs) do b:SetEnabled(not self.deadline and self.page~=tabs[i]) end
    for _,row in ipairs(p.rows) do
        row.label:Hide();row.left:Hide();row.right:Hide();row.value:Hide()
    end
    p.status:SetText("")
    local function row(label,value,fn,steps,disabled)
        n=n+1
        local r=p.rows[n]
        r.label:SetText(label);r.label:Show()
        r.left:SetShown(not not steps);r.right:SetShown(not not steps);r.value:Show()
        for _,b in ipairs({r.left,r.right,r.value}) do b:SetEnabled(not disabled and not self.deadline) end
        r.value:SetText(value)
        r.action=function(d)
            if self.deadline or busy() then return end
            local stay=fn(d)
            if not stay then self:Render() end
        end
    end
    local function toggle(key,label,disabled)
        row(label,c[key] and "On" or "Off",function()c[key]=not c[key];self.inherit=false end,false,disabled)
    end
    local function number(key,label,lo,hi,step)
        row(label,tostring(c[key]),function(d)
            c[key]=math.max(lo,math.min(hi,c[key]+(d==-1 and -step or step)));self.inherit=false
        end,true)
    end
    local function reset(label,fields)
        row(label,"Restore previous",function()
            local prev=ReboundLayoutDB and ReboundLayoutDB.lastStyle and ReboundLayoutDB.lastStyle[self.spec]
            if not prev then p.status:SetText("No previous settings for this spec.");return true end
            for k in fields:gmatch("%S+") do
                c[k]=prev.style[k]
                if c[k]==nil then c[k]=defaults[k] end
            end
            self.inherit=false
            if self.page=="Display" and prev.display then
                if prev.scale then
                    self.scale=prev.display.actual
                    self.restoreAuto=prev.display.use=="0" and prev.display.scale or nil
                end
                if prev.glow then self.glow=prev.display.glow end
            end
        end)
    end
    local page=self.page
    if page=="Display" then
        p.note:SetText("Scale and glow affect the client. Unchanged values are left alone.\nPreview all selected changes together, then Keep or Cancel.")
        row("UI scale",("%.0f%%"):format((self.scale or UIParent:GetScale())*100),function(d)
            self.restoreAuto=nil
            self.scale=math.max(.64,math.min(1.15,(self.scale or UIParent:GetScale())+(d==-1 and -.02 or .02)))
        end,true)
        local glow=self.glow or GetCVar("ffxGlow")
        row("Full-screen glow",glow and (glow=="0" and "Off" or "On") or "Unavailable",function()
            self.glow=glow=="0" and "1" or "0"
        end,false,not glow)
        row("Use current display values","Discard display edits",function()self.scale=nil;self.glow=nil;self.restoreAuto=nil end)
        toggle("matteFrames","Matte frame colours")
        reset("Display",self.sections.Display)
        row("Shared appearance","Use account settings",function()
            self.draft=copy(defaults)
            for k,v in pairs(ReboundSettings.appearance or {}) do self.draft[k]=v end
            self.shared=false;self.inherit=true
        end)
        row("Visual modules","Turn all off",function()
            self.draft=copy(defaults);self.draft.matteFrames=false;self.shared=false;self.inherit=false
        end)
    elseif page=="Chat" then
        p.note:SetText("Compact left groups incoming messages from the main tab.\nThe lower row opens chat input. Use - and + to reorder channels.")
        row("Main chat",not c.chat and "Off" or c.compactChat and "Compact left" or "Styled",function()
            if not c.chat then c.chat=true;c.compactChat=true
            elseif c.compactChat then c.compactChat=false
            else c.chat=false end
            self.inherit=false
        end)
        number("opacity","Background %",10,90,5)
        toggle("hover","Darken on hover to 70%")
        number("font","Text size",9,22,1)
        toggle("classes","Class colours")
        toggle("chatLock","Lock chat position")
        toggle("copy","Copy and Links buttons")
        for key in c.channels:gmatch(".") do
            local k=key
            row(names[k],c[k] and "On" or "Off",function(d)
                if d==0 then c[k]=not c[k] else c.channels=move(c.channels,k,d,"") end
                self.inherit=false
            end,true)
        end
        toggle("chatGroups","Group tabs (Compact left)",not c.chat or not c.compactChat)
        reset("Chat",self.sections.Chat)
    elseif page=="Skins" then
        p.note:SetText("Matte borders follow visible windows. Disabled modules keep their own style.\nFor the full BigWigs / LittleWigs bar style, use /rb matte.")
        for _,v in ipairs({{"tooltip","Tooltip"},{"map","Minimap"},{"bags","Blizzard bags"},{"menu","Game menus"},
            {"bw","BigWigs / LittleWigs"},{"dbm","DBM timers"},{"details","Details"},{"skada","Skada"},{"wa","Rebound WA icons"}}) do toggle(v[1],v[2]) end
        toggle("unified","One inventory window")
        reset("Skins",self.sections.Skins)
    elseif page=="Combat" then
        p.note:SetText("Gold marks the target, red marks threat and teal marks interruptible casts.\nParty icons can be reordered. Raid cooldowns stay detached.")
        local other=Plater or ElvUI or NDui
        toggle("plates",other and "Plates managed externally" or "Enemy plate highlights",not not other)
        number("plateWidth","Highlight width",64,250,4)
        number("plateHeight","Highlight height",6,40,2)
        toggle("party","Custom party indicators")
        number("iconSize","Party icon size",16,32,2)
        for word in c.order:gmatch("%a+") do
            local k=word
            row(({kick="Interrupt",defensive="Defensive",dispel="Dispel"})[k],c[k] and "On" or "Off",function(d)
                if d==0 then c[k]=not c[k] else c.order=move(c.order,k,d," ") end
                self.inherit=false
            end,true)
        end
        toggle("groupEffects","Party / raid debuff icon")
        number("effectSize","Debuff icon size",12,22,2)
        row("Sample role",self.role,function()
            self.role=({DAMAGER="TANK",TANK="HEALER",HEALER="DAMAGER"})[self.role]
        end)
        row("Sample group",self.count.." players",function()
            self.count=({[5]=20,[20]=40,[40]=5})[self.count]
        end)
        reset("Combat",self.sections.Combat)
    else
        p.note:SetText("Share layout only. Keys, spells, macros and WA triggers are excluded.\nLoad opens a draft. Use Lock & save to commit or Cancel to discard.")
        local list={"All","Frames","Bars","Tools","Auras"}
        row("Section to load",self.module,function(d)
            for i,s in ipairs(list) do if self.module==s then self.module=list[(i-1+(d==-1 and -1 or 1))%#list+1];break end end
        end,true)
        row("Save current layout to account",self.confirm and "Confirm overwrite" or "Save shared",function()
            if ReboundSettings.sharedLayout and not self.confirm then self.confirm=true;return end
            ReboundSettings.sharedLayout=ReboundProfiles:Export();self.confirm=false
            self:Render();p.status:SetText("Shared layout saved.");return true
        end)
        row("Shared layout","Preview shared",function()self:Load(ReboundSettings.sharedLayout);return true end,false,not ReboundSettings.sharedLayout)
        row("Before last layout save","Preview previous",function()self:Load(ReboundProfiles:Previous());return true end,false,not ReboundProfiles:Previous())
        row("Current layout","Export",function()self:TextBox("Copy layout",ReboundProfiles:Export());return true end)
        row("Paste layout text","Import",function()self:TextBox("Paste a Rebound layout","",true);return true end)
    end
    p.scope:SetShown(page~="Profiles")
    p.scope:SetEnabled(not self.deadline)
    p.scope:SetText(self.shared and "Appearance  /  Account default" or self.inherit and "Appearance  /  Inherit account" or "Appearance  /  This character and spec")
    p.preview:SetText(self.deadline and "Keep changes" or "Preview for 15 s")
    p.preview:SetEnabled(page~="Profiles")
end
function P:Open(page)
    if busy() then return end
    if self.deadline then self:Cancel() end
    if not self.panel then build() end
    self.spec=ReboundHUD:Spec()
    if not self.spec then return end
    if ReboundQuickMenu then ReboundQuickMenu:Hide() end
    if ReboundNativeWorkspaceFrame then ReboundNativeWorkspaceFrame:Hide() end
    self.draft=resolved()
    self.page=page or "Display";self.module="All";self.count=5;self.role="DAMAGER"
    self.scale,self.glow,self.restoreAuto,self.inherit,self.confirm,self.shared=nil,nil,nil,false,false,false
    self.panel:SetScale(math.min(1,(UIParent:GetHeight()-8)/612))
    self:Render();self.panel:Show();self.panel:Raise()
end
function P:CompactPreview()
    if busy() then print("Rebound: finish combat or layout editing first.");return end
    self:Open("Skins")
    if not self.spec then return end
    self.draft.chat=true;self.draft.compactChat=true;self.draft.unified=true
    self:Preview()
    if self.deadline then print("Rebound: press B to inspect bags. Keep changes saves chat and bags for this spec.") end
end
local events=CreateFrame("Frame")
for _,k in ipairs({"PLAYER_ENTERING_WORLD","PLAYER_SPECIALIZATION_CHANGED","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","PLAYER_LOGOUT"}) do events:RegisterEvent(k) end
events:SetScript("OnEvent",function(_,event,unit)
    if event=="PLAYER_SPECIALIZATION_CHANGED" and unit~="player" and unit then return end
    if event=="PLAYER_REGEN_ENABLED" and not P.pending then return end
    if P.deadline then P:Cancel() end
    if event=="PLAYER_REGEN_DISABLED" and not P.deadline then
        if P.panel then P.panel:Hide() end
        if P.box then P.box:Hide() end
        return
    end
    if P.panel then P.panel:Hide() end
    if P.box then P.box:Hide() end
    if InCombatLockdown() then P.pending=true;return end
    if P.pending and P.before then restoreDisplay(P);P.before=nil end
    P.pending=nil
    if ReboundSettings.pendingGlow then
        SetCVar("ffxGlow",ReboundSettings.pendingGlow)
        ReboundSettings.pendingGlow=nil
    end
    if event~="PLAYER_LOGOUT" then P:Apply(resolved()) end
end)
