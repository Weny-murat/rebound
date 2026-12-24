-- Opt-in runtime decoration. Do not write chat tabs or other addons' databases.
local P={current={}}
ReboundPreferences=P
local channels={S="say",W="w",P="p",R="raid",I="i",G="g"}
local colors={S={.84,.86,.88},W={.80,.54,.81},P={.54,.72,.92},R={.94,.66,.40},I={.80,.65,.46},G={.43,.81,.56}}
local chat,shade,buttons,prior=nil,nil,{},nil
local function channelButton(key)
    local b=ReboundUI:NewButton(chat)
    b:SetSize(27,20);b:SetText(key)
    if channels[key] then
        b:GetFontString():SetTextColor(unpack(colors[key]))
        b:SetScript("OnClick",function()
            ChatFrame_OpenChat("/"..channels[key].." ",SELECTED_DOCK_FRAME or ChatFrame1)
        end)
    else
        b:SetWidth(52)
        b:SetScript("OnClick",function()P:CopyChat(key=="Links")end)
    end
    buttons[key]=b
    return b
end
function P:CopyChat(raw)
    local frame=SELECTED_DOCK_FRAME or ChatFrame1
    if not frame or not frame.GetNumMessages then return end
    local lines={}
    local n=frame:GetNumMessages()
    for i=math.max(1,n-149),n do
        local s=frame:GetMessageInfo(i)
        if s then
            s=s:gsub("|T.-|t",""):gsub("|A.-|a",""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
            if not raw then s=s:gsub("|H.-|h(.-)|h","%1") end
            lines[#lines+1]=s
        end
    end
    self:TextBox(raw and "Chat with links" or "Chat history",table.concat(lines,"\n"))
end
local types={"SAY","YELL","PARTY","PARTY_LEADER","RAID","RAID_LEADER","INSTANCE_CHAT","WHISPER","GUILD","CHANNEL"}
local function styleChat(c)
    local f=ChatFrame1
    if not f or not (prior or c.chat) then return end
    if not chat then
        shade=f:CreateTexture(nil,"BACKGROUND",nil,-7)
        shade:SetPoint("TOPLEFT",-4,3);shade:SetPoint("BOTTOMRIGHT",4,-3)
        chat=CreateFrame("Frame",nil,UIParent)
        chat:SetSize(300,20)
        chat:SetClampedToScreen(true)
        chat:SetPoint("TOPLEFT",f,"BOTTOMLEFT",0,-4)
    end
    if not prior then
        prior={font={f:GetFont()},colors={},movable=f:IsMovable()}
        for _,k in ipairs(types) do
            local t=ChatTypeInfo and ChatTypeInfo[k]
            if t then prior.colors[k]={t.colorNameByClass} end
        end
    end
    for k,v in pairs(prior.colors) do
        local t=ChatTypeInfo[k]
        if c.chat and c.classes then t.colorNameByClass=true else t.colorNameByClass=v[1] end
    end
    local font=prior.font
    if font[1] then f:SetFont(font[1],c.chat and c.font or font[2],font[3]) end
    f:SetMovable(prior.movable and not (c.chat and c.chatLock))
    chat:SetShown(not not c.chat);shade:SetShown(not not c.chat)
    for _,b in pairs(buttons) do b:Hide() end
    if not c.chat then prior=nil;return end
    local x=0
    local function place(k)
        local b=buttons[k] or channelButton(k)
        b:ClearAllPoints();b:SetPoint("LEFT",x,0);b:Show()
        x=x+b:GetWidth()+3
    end
    for key in c.channels:gmatch(".") do if c[key] then place(key) end end
    if c.copy then place("Copy");place("Links") end
    chat:SetWidth(math.max(1,x))
    shade:SetColorTexture(.035,.051,.064,c.opacity/100)
end

-- Borders are separate, non-interactive frames. The target frame keeps its
-- own fonts, background, click regions, anchors and active profile.
local borders={}
local function border(frame,key)
    if not frame or (type(frame)~="table" and type(frame)~="userdata") or not frame.IsShown or not frame:IsShown() then return end
    local b=borders[frame]
    if not b then
        if InCombatLockdown() and frame.IsProtected and frame:IsProtected() then return end
        b=CreateFrame("Frame",nil,frame)
        b:SetPoint("TOPLEFT",-1,1);b:SetPoint("BOTTOMRIGHT",1,-1)
        b:SetBackdrop({edgeFile="Interface/Buttons/WHITE8X8",edgeSize=1})
        borders[frame]=b
    end
    b.owner=key
    b:SetBackdropBorderColor(.33,.56,.55,.92)
    b:Show()
    return b
end
local function skins(c)
    if c.tooltip then border(GameTooltip,"tooltip") end
    if c.map then border(Minimap,"map") end
    if c.bags then for i=1,13 do border(_G["ContainerFrame"..i],"bags") end end
    if c.menu then border(GameMenuFrame,"menu");border(InterfaceOptionsFrame,"menu") end
    if c.details then for i=1,10 do border(_G["DetailsBaseFrame"..i],"details") end end
    if c.skada and Skada and Skada.GetWindows then
        local ok,windows=pcall(Skada.GetWindows,Skada)
        if ok and type(windows)=="table" then
            for _,v in pairs(windows) do if type(v)=="table" then border(v.bargroup,"skada") end end
        end
    end
    if c.dbm then for i=1,64 do border(_G["DBT_Bar_"..i],"dbm") end end
    if c.bw then
        for _,name in ipairs({"BigWigsAnchor","BigWigsEmphasizeAnchor"}) do
            for bar in pairs(_G[name] and _G[name].bars or {}) do border(bar,"bw") end
        end
    end
    if c.wa and WeakAuras and WeakAuras.GetRegion and WeakAuras.GetData then
        local defs=ReboundAuraPackages[ReboundHUD:Spec()]
        for _,d in ipairs(defs and defs.trackers or {}) do
            local data=WeakAuras.GetData(d.id)
            if data and data.parent==defs.group.id and data.uid==d.uid and data.regionType=="icon" then
                border(WeakAuras.GetRegion(d.id),"wa")
            end
        end
    end
end
-- Decorate the existing enemy plate; leave its secure hit box intact.
local plates={}
local function plateUpdate(c)
    local on=c.plates and not (Plater or ElvUI or NDui) and C_NamePlate and C_NamePlate.GetNamePlateForUnit
    if not on and not next(plates) then return end
    for _,b in pairs(plates) do b.used=false end
    if on then
        for i=1,40 do
            local u="nameplate"..i
            local plate=C_NamePlate.GetNamePlateForUnit(u)
            local unit=plate and not (plate.IsForbidden and plate:IsForbidden()) and plate.UnitFrame
            local health=unit and unit.healthBar
            if health and health:IsVisible() and UnitCanAttack("player",u) then
                local b=plates[health]
                if not b then
                    b=CreateFrame("Frame",nil,UIParent)
                    b:SetFrameStrata("MEDIUM")
                    b:SetPoint("CENTER",health,"CENTER")
                    b:SetBackdrop({edgeFile="Interface/Buttons/WHITE8X8",edgeSize=2})
                    b.dot=b:CreateTexture(nil,"ARTWORK");b.dot:SetSize(16,16);b.dot:SetPoint("RIGHT",b,"LEFT",-3,0)
                    b.cast=b:CreateTexture(nil,"ARTWORK");b.cast:SetColorTexture(.38,.81,.71,1)
                    b.cast:SetPoint("TOPLEFT",b,"BOTTOMLEFT",0,-1);b.cast:SetPoint("TOPRIGHT",b,"BOTTOMRIGHT",0,-1);b.cast:SetHeight(2)
                    plates[health]=b
                end
                b.used=true
                b:SetSize(c.plateWidth,c.plateHeight)
                local target=UnitIsUnit(u,"target")
                local threat=UnitThreatSituation("player",u) or 0
                if target then b:SetBackdropBorderColor(.92,.74,.38,1)
                elseif threat>=2 then b:SetBackdropBorderColor(.81,.38,.32,1)
                else b:SetBackdropBorderColor(.25,.44,.46,.85) end
                local name,_,_,_,_,_,_,_,blocked=UnitCastingInfo(u)
                if not name then name,_,_,_,_,_,_,blocked=UnitChannelInfo(u) end
                b.cast:SetShown(not not (name and not blocked))
                b.dot:Hide()
                if target and not (unit.BuffFrame and unit.BuffFrame:IsVisible()) then
                    local _,_,icon=UnitDebuff(u,1,"PLAYER")
                    if icon then b.dot:SetTexture(icon);b.dot:Show() end
                end
                b:Show()
            end
        end
    end
    for _,b in pairs(plates) do if not b.used then b:Hide() end end
end
function P:Apply(c)
    self.current=c
    styleChat(c)
    for _,b in pairs(borders) do if not c[b.owner] then b:Hide() end end
    skins(c);plateUpdate(c)
    if ReboundGroupTools and ReboundGroupTools.LayoutChanged then ReboundGroupTools:LayoutChanged() end
end
local events=CreateFrame("Frame")
local elapsed=0
events:SetScript("OnUpdate",function(_,dt)
    elapsed=elapsed+dt
    if elapsed<.15 then return end
    elapsed=0
    local c=P.current
    if c.chat and shade then
        local hover=c.hover and (ChatFrame1:IsMouseOver() or chat:IsMouseOver())
        shade:SetColorTexture(.035,.051,.064,(hover and math.max(70,c.opacity) or c.opacity)/100)
    end
    skins(c);plateUpdate(c)
    if P.deadline then P:Countdown() end
end)
