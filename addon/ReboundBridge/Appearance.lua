-- Opt-in runtime decoration. Do not write chat tabs or other addons' databases.
local P={current={}}
ReboundPreferences=P
local channels={S="say",W="w",P="p",R="raid",I="i",G="g"}
local colors={S={.84,.86,.88},W={.80,.54,.81},P={.54,.72,.92},R={.94,.66,.40},I={.80,.65,.46},G={.43,.81,.56}}
local chat,shade,buttons,prior=nil,nil,{},nil
local tabs,views,selected,groupBar,byID={},{}, "All",nil,{}
local groupsEnabled=false
local function reading()
    local active=SELECTED_DOCK_FRAME or ChatFrame1
    if active==ChatFrame1 and views[selected] and views[selected]:IsVisible() then return views[selected] end
    return active
end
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
    local frame=reading()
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
local function geometry(f)
    local g={w=f:GetWidth(),h=f:GetHeight(),scale=f:GetScale()}
    for i=1,f:GetNumPoints() do g[i]={f:GetPoint(i)} end
    return g
end
local function restore(f,g)
    f:ClearAllPoints();f:SetScale(g.scale)
    if g.w and g.h and g.w>0 and g.h>0 then f:SetSize(g.w,g.h) end
    for _,p in ipairs(g) do f:SetPoint(unpack(p)) end
end
local accents,watched={},{}
local tooltipOwner
local function watchLinks(f)
    if watched[f] or not f.HookScript then return end
    watched[f]=true
    f:HookScript("OnHyperlinkEnter",function(owner,link)
        if not P.current.chat or InCombatLockdown() or not GameTooltip then return end
        local token=link and link:match("^(%a+):")
        if token~="item" and token~="spell" and token~="achievement" and token~="currency" then return end
        GameTooltip:SetOwner(owner,"ANCHOR_CURSOR")
        if pcall(GameTooltip.SetHyperlink,GameTooltip,link) then
            tooltipOwner=owner;GameTooltip:Show()
        else GameTooltip:Hide() end
    end)
    f:HookScript("OnHyperlinkLeave",function(owner)
        if tooltipOwner==owner then
            if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
            tooltipOwner=nil
        end
    end)
end
-- Mirror only messages already delivered to General. No filters, new channel
-- memberships, saved chat contents or changes to Blizzard's dock.
local groupNames={"All","Group","Guild","Whisper","Loot","World"}
local routes={
    Group="PARTY PARTY_LEADER RAID RAID_LEADER RAID_WARNING INSTANCE_CHAT INSTANCE_CHAT_LEADER BATTLEGROUND BATTLEGROUND_LEADER",
    Guild="GUILD OFFICER GUILD_ACHIEVEMENT",
    Whisper="WHISPER WHISPER_INFORM BN_WHISPER BN_WHISPER_INFORM",
    Loot="LOOT MONEY CURRENCY",
    World="CHANNEL",
}
local function selectGroup(key)
    selected=key
    for name,b in pairs(tabs) do
        local current=name==key
        if current then b.dot:Hide() end
        b.mark:SetShown(current)
        if current then b:SetBackdropColor(.12,.27,.28,1)
        else b:SetBackdropColor(.055,.08,.10,.96) end
        local v=views[name]
        if v then
            v:SetShown(current)
            if current then v:ScrollToBottom() end
        end
    end
end
local function mirror(_,msg,r,g,b,id)
    if not groupsEnabled or type(msg)~="string" then return end
    local key=byID[id]
    local v=views[key]
    if not v then return end
    v:AddMessage(msg,r or 1,g or 1,b or 1)
    v.empty:Hide()
    if (selected~="All" and key~=selected) or not ChatFrame1:IsVisible() then tabs[key].dot:Show() end
end
local function setupGroups(f,c)
    if not (c.chat and c.compactChat and c.chatGroups~=false and f.AddMessage) then
        groupsEnabled=false
        if groupBar then
            groupBar:Hide();selectGroup("All")
            for key,v in pairs(views) do v:Clear();v.empty:Show();tabs[key].dot:Hide() end
        end
        return
    end
    byID={}
    for key,list in pairs(routes) do
        for token in list:gmatch("%S+") do
            local info=ChatTypeInfo[token]
            if info and info.id then byID[info.id]=key end
        end
    end
    for token,info in pairs(ChatTypeInfo) do
        if type(token)=="string" and token:match("^CHANNEL%d+$") and info.id then byID[info.id]="World" end
    end
    local first=not groupBar
    if first then
        groupBar=CreateFrame("Frame",nil,f)
        groupBar:SetPoint("TOPLEFT",f,"BOTTOMLEFT",0,-4);groupBar:SetHeight(21)
        for _,key in ipairs(groupNames) do
            local name=key
            local b=ReboundUI:NewButton(groupBar);tabs[name]=b
            b:SetText(name);b:SetScript("OnClick",function()selectGroup(name)end)
            b.mark=b:CreateTexture(nil,"OVERLAY");b.mark:SetColorTexture(.39,.78,.71,1)
            b.mark:SetPoint("BOTTOMLEFT",1,0);b.mark:SetPoint("BOTTOMRIGHT",-1,0);b.mark:SetHeight(2)
            b.dot=b:CreateTexture(nil,"OVERLAY");b.dot:SetColorTexture(.95,.73,.37,1)
            b.dot:SetSize(4,4);b.dot:SetPoint("TOPRIGHT",-2,-2);b.dot:Hide()
            if name~="All" then
                local v=CreateFrame("ScrollingMessageFrame",nil,f)
                views[name]=v
                v:SetAllPoints(f);v:SetFrameLevel(f:GetFrameLevel()+3)
                v:SetMaxLines(150);v:SetFading(false);v:SetJustifyH("LEFT")
                local bg=v:CreateTexture(nil,"BACKGROUND")
                bg:SetAllPoints();bg:SetColorTexture(.04,.061,.078,1)
                v.empty=v:CreateFontString(nil,"OVERLAY","GameFontDisableSmall")
                v.empty:SetPoint("CENTER");v.empty:SetText("Waiting for "..name.." messages")
                v:EnableMouse(true);v:EnableMouseWheel(true);v:SetHyperlinksEnabled(true)
                v:SetScript("OnMouseWheel",function(owner,delta)
                    if delta>0 then owner:ScrollUp() else owner:ScrollDown() end
                end)
                v:SetScript("OnHyperlinkClick",function(_,link,text,button)SetItemRef(link,text,button,f)end)
                watchLinks(v);v:Hide()
            end
        end
        hooksecurefunc(f,"AddMessage",mirror)
    end
    local w=f:GetWidth()
    local font,_,flags=f:GetFont()
    groupBar:SetWidth(w);groupBar:Show()
    for i,key in ipairs(groupNames) do
        local b=tabs[key]
        b:ClearAllPoints();b:SetPoint("LEFT",(i-1)*w/6,0);b:SetSize(w/6-2,21)
        if views[key] then views[key]:SetFont(font or STANDARD_TEXT_FONT,c.font,flags or "") end
    end
    local seed=not groupsEnabled
    groupsEnabled=true
    if seed and f.GetNumMessages and f.GetMessageInfo then
        for i=math.max(1,f:GetNumMessages()-149),f:GetNumMessages() do mirror(f,f:GetMessageInfo(i)) end
    end
    selectGroup(selected)
end
local function chatVisibility()
    local active=SELECTED_DOCK_FRAME or ChatFrame1
    local edit=ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow() or ChatFrame1EditBox
    local typing=edit and edit:IsShown()
    chat:SetShown(active:IsVisible() and not typing)
    if groupsEnabled then groupBar:SetShown(not typing and active==ChatFrame1) end
    local view=reading()
    if buttons.Latest then buttons.Latest:SetShown(view.AtBottom and not view:AtBottom() or false) end
    for i=1,(NUM_CHAT_WINDOWS or 10) do
        local name="ChatFrame"..i
        local f,tab=_G[name],_G[name.."Tab"]
        if f and tab and (i==1 or f.isDocked or f==active) then
            local a=accents[f]
            if not a then
                a={};accents[f]=a
                a.line=tab:CreateTexture(nil,"OVERLAY")
                a.line:SetPoint("BOTTOMLEFT",6,2);a.line:SetPoint("BOTTOMRIGHT",-6,2);a.line:SetHeight(2)
                local box=_G[name.."EditBox"]
                if box then
                    a.input=box:CreateTexture(nil,"BACKGROUND",nil,-7)
                    a.input:SetAllPoints(box);a.input:SetColorTexture(.025,.045,.055,.96)
                    a.edge=box:CreateTexture(nil,"OVERLAY")
                    a.edge:SetPoint("BOTTOMLEFT",2,1);a.edge:SetPoint("BOTTOMRIGHT",-2,1);a.edge:SetHeight(2)
                    a.edge:SetColorTexture(.2,.72,.65,1)
                end
                watchLinks(f)
            end
            if a.selected~=(f==active) then
                a.selected=f==active
                if a.selected then a.line:SetColorTexture(.2,.78,.7,1)
                else a.line:SetColorTexture(.29,.37,.43,.7) end
            end
            a.line:Show()
            if a.input then a.input:Show();a.edge:Show() end
        elseif f and accents[f] then
            accents[f].line:Hide()
            if accents[f].input then accents[f].input:Hide();accents[f].edge:Hide() end
        end
    end
end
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
    if c.chat and c.compactChat then
        prior.geometry=prior.geometry or geometry(f)
        local k=UIParent:GetEffectiveScale()/f:GetEffectiveScale()
        f:ClearAllPoints()
        f:SetSize(math.min(356,math.max(290,UIParent:GetWidth()*.28))*k,
            math.min(142,math.max(112,UIParent:GetHeight()*.15))*k)
        f:SetPoint("BOTTOMLEFT",UIParent,"BOTTOMLEFT",26*k,c.chatGroups~=false and 58*k or 48*k)
    elseif prior.geometry then
        restore(f,prior.geometry);prior.geometry=nil
    end
    if font[1] then f:SetFont(font[1],c.chat and c.font or font[2],font[3]) end
    f:SetMovable(prior.movable and not (c.chat and c.chatLock))
    chat:SetShown(not not c.chat);shade:SetShown(not not c.chat)
    setupGroups(f,c)
    chat:ClearAllPoints();chat:SetPoint("TOPLEFT",f,"BOTTOMLEFT",0,groupBar and groupBar:IsShown() and -27 or -4)
    for _,b in pairs(buttons) do b:Hide() end
    if not c.chat then
        for _,a in pairs(accents) do
            a.line:Hide()
            if a.input then a.input:Hide();a.edge:Hide() end
        end
        if tooltipOwner and GameTooltip:IsOwned(tooltipOwner) then GameTooltip:Hide() end
        tooltipOwner=nil;prior=nil;return
    end
    local x=0
    local function place(k)
        local b=buttons[k] or channelButton(k)
        b:ClearAllPoints();b:SetPoint("LEFT",x,0);b:Show()
        x=x+b:GetWidth()+3
    end
    for key in c.channels:gmatch(".") do if c[key] then place(key) end end
    if c.copy then place("Copy");place("Links") end
    place("Latest")
    buttons.Latest:SetScript("OnClick",function()
        local active=reading()
        active:ScrollToBottom();buttons.Latest:Hide()
    end)
    chat:SetWidth(math.max(1,x))
    chat:SetScale(math.min(1,(f:GetWidth() or 300)/math.max(1,x)))
    chatVisibility()
    shade:SetColorTexture(.035,.051,.064,c.opacity/100)
end

-- Keep the real Legion buttons under their original bag parents. Only
-- their geometry changes. No bag API overrides or item transfers.
local inventory,layout
-- Item buttons stay parented to Blizzard's containers. Anchors do not
-- propagate strata, so keep them above the inventory's mouse surface.
local bagStrata,bagLevel="FULLSCREEN",80
local function layer(f,offset)
    f:SetFrameStrata(bagStrata)
    f:SetFrameLevel((inventory and inventory:GetFrameLevel() or bagLevel)+offset)
end
local decorations={}
local function decorate(b)
    if decorations[b] then return decorations[b] end
    -- Render directly under our panel, independent of the stock frame's
    -- fade, icon tint and search overlays. Blizzard still handles all clicks.
    local d=CreateFrame("Frame",nil,inventory)
    d:SetAllPoints(b);d:EnableMouse(false)
    d.edge=d:CreateTexture(nil,"BACKGROUND");d.edge:SetAllPoints(d)
    d.empty=d:CreateTexture(nil,"BORDER")
    d.empty:SetPoint("TOPLEFT",1,-1);d.empty:SetPoint("BOTTOMRIGHT",-1,1)
    d.empty:SetColorTexture(.15,.19,.23,1)
    d.image=d:CreateTexture(nil,"ARTWORK")
    d.image:SetAllPoints(d.empty);d.image:SetTexCoord(.06,.94,.06,.94)
    d.image:SetBlendMode("BLEND");d.image:SetVertexColor(1,1,1,1);d.image:SetAlpha(1)
    d.cd=CreateFrame("Cooldown",nil,d,"CooldownFrameTemplate")
    d.cd:SetAllPoints(d.image);d.cd:EnableMouse(false);d.cd:Hide()
    d.label=CreateFrame("Frame",nil,d);d.label:SetAllPoints(d);d.label:EnableMouse(false)
    d.count=d.label:CreateFontString(nil,"OVERLAY","NumberFontNormalSmall")
    d.count:SetPoint("BOTTOMRIGHT",-2,2)
    d.level=d.label:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
    d.level:SetPoint("TOPLEFT",2,-2)
    for _,font in ipairs({d.level,d.count}) do font:SetShadowColor(0,0,0,1);font:SetShadowOffset(1,-1) end
    d.match=d:CreateTexture(nil,"OVERLAY",nil,7)
    d.match:SetPoint("BOTTOMLEFT",2,2);d.match:SetPoint("BOTTOMRIGHT",-2,2)
    d.match:SetHeight(3);d.match:SetColorTexture(.49,.89,.80,1);d.match:Hide()
    local hover=d:CreateTexture(nil,"OVERLAY")
    hover:SetAllPoints(d.image);hover:SetColorTexture(1,1,1,.13);hover:Hide()
    b:HookScript("OnEnter",function()if d:IsVisible() then hover:Show() end end)
    b:HookScript("OnLeave",function()hover:Hide()end)
    d:SetScript("OnHide",function()hover:Hide()end)
    decorations[b]=d
    return d
end
local function refreshItems()
    if not layout or not layout.dirty then return end
    layout.dirty=false
    local query=(inventory.search:GetText() or ""):lower():match("^%s*(.-)%s*$")
    local filtering=query~="" or inventory.filter~=nil
    local matches,gray=0,0
    for _,item in ipairs(layout.ordered) do
        local b=item.button
        local icon,count,locked,quality,_,_,link,_,noValue=GetContainerItemInfo(item.bag,b:GetID())
        local d=decorate(b)
        local r,g,blue=.36,.43,.49
        local label,search,category="","",nil
        if icon and link then
            local name,_,rarity,base,_,class,sub,_,equip,_,price=GetItemInfo(link)
            quality=quality or rarity
            if quality and quality>1 then r,g,blue=GetItemQualityColor(quality) end
            if equip and equip~="" and equip~="INVTYPE_NON_EQUIP" and equip~="INVTYPE_BAG" and equip~="INVTYPE_QUIVER" then
                label=tostring((GetDetailedItemLevelInfo and GetDetailedItemLevelInfo(link)) or base or "")
                category="Gear"
            elseif quality==0 and not noValue then
                gray=gray+(price or 0)*(count or 1);label="J";category="Junk"
            end
            search=table.concat({name or link,class or "",sub or "",label}," "):lower()
        end
        local hit=(not inventory.filter or category==inventory.filter) and (query=="" or search:find(query,1,true))
        if hit and icon then matches=matches+1 end
        if filtering and not hit then r,g,blue=.24,.29,.33 end
        d.edge:SetColorTexture(r,g,blue,1)
        d.level:SetText(hit and label or "")
        if icon then
            d.image:SetTexture(icon)
            d.image:SetDesaturated(not not locked)
            d.image:Show()
        else d.image:Hide() end
        d.count:SetText(icon and count and count>1 and tostring(count) or "")
        local start,duration,enabled
        if icon and GetContainerItemCooldown then
            start,duration,enabled=GetContainerItemCooldown(item.bag,b:GetID())
        end
        if start and start>0 and duration and duration>0 and enabled~=0 then
            d.cd:SetCooldown(start,duration);d.cd:Show()
        else d.cd:Hide() end
        d.match:SetShown(filtering and icon and hit and true or false)
        d:Show()
    end
    inventory.summary:SetText((query~="" or inventory.filter=="Gear") and (matches.." matches") or ("Junk  "..GetCoinTextureString(gray)))
    inventory.gold:SetText(GetCoinTextureString(GetMoney()))
end
local function releaseBags()
    if not layout then return end
    for button,g in pairs(layout.slots) do
        if decorations[button] then decorations[button]:Hide() end
        button:SetFrameStrata(g.strata);button:SetFrameLevel(g.level)
        restore(button,g)
    end
    for r,a in pairs(layout.alpha) do r:SetAlpha(a) end
    for r,enabled in pairs(layout.mouse) do r:EnableMouse(enabled) end
    layout=nil;inventory.search:ClearFocus();inventory.search:SetText("")
    inventory.filter=nil;inventory.filterButton:SetText("All");inventory:Hide()
end
local function createInventory()
    local p=CreateFrame("Frame","ReboundInventory",UIParent)
    layer(p,0);p:SetClampedToScreen(true);p:EnableMouse(false)
    p:SetPoint("BOTTOMRIGHT",UIParent,"BOTTOMRIGHT",-132,76)
    p.rim=p:CreateTexture(nil,"BACKGROUND");p.rim:SetAllPoints(p)
    p.rim:SetColorTexture(.29,.35,.40,1)
    p.surface=p:CreateTexture(nil,"BORDER")
    p.surface:SetPoint("TOPLEFT",1,-1);p.surface:SetPoint("BOTTOMRIGHT",-1,1)
    p.surface:SetColorTexture(.065,.085,.105,1)
    p:SetMovable(true)
    local grip=CreateFrame("Frame",nil,p)
    grip:SetPoint("TOPLEFT");grip:SetPoint("TOPRIGHT",-40,0);grip:SetHeight(30)
    grip:EnableMouse(true);grip:RegisterForDrag("LeftButton")
    grip:SetScript("OnDragStart",function()if not InCombatLockdown() then p:StartMoving() end end)
    grip:SetScript("OnDragStop",function()p:StopMovingOrSizing()end)
    grip:SetScript("OnHide",function()p:StopMovingOrSizing()end)
    p.title=p:CreateFontString(nil,"OVERLAY","GameFontNormal")
    p.title:SetPoint("TOPLEFT",12,-12)
    p.free=p:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    p.free:SetPoint("TOPRIGHT",-46,-14)
    local search=CreateFrame("EditBox",nil,p)
    p.search=search
    search:SetAutoFocus(false);search:SetFontObject("ChatFontNormal");search:SetMaxLetters(64)
    search:SetPoint("TOPLEFT",10,-34);search:SetPoint("TOPRIGHT",-135,-34);search:SetHeight(24)
    ReboundUI:Input(search)
    local hint=search:CreateFontString(nil,"OVERLAY","GameFontDisableSmall")
    hint:SetPoint("LEFT",9,0);hint:SetText("Search")
    search:SetScript("OnTextChanged",function(self)
        hint:SetShown(self:GetText()=="")
        if layout then layout.dirty=true end
    end)
    search:SetScript("OnEscapePressed",function(self)self:SetText("");self:ClearFocus()end)
    search:SetScript("OnEnterPressed",function(self)self:ClearFocus()end)
    local filter=ReboundUI:NewButton(p)
    p.filterButton=filter;filter:SetSize(56,24);filter:SetPoint("TOPRIGHT",-74,-34);filter:SetText("All")
    filter:SetScript("OnClick",function(self)
        p.filter=not p.filter and "Gear" or p.filter=="Gear" and "Junk" or nil
        self:SetText(p.filter or "All")
        if layout then layout.dirty=true end
    end)
    local sort=ReboundUI:NewButton(p)
    p.sort=sort;sort:SetSize(59,24);sort:SetPoint("TOPRIGHT",-10,-34);sort:SetText("Sort")
    sort:SetEnabled(type(SortBags)=="function")
    sort:SetScript("OnClick",function()
        if layout and not InCombatLockdown() and not P.deadline and not GetCursorInfo() and SortBags then SortBags() end
    end)
    p.summary=p:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    p.summary:SetPoint("BOTTOMLEFT",12,10)
    p.gold=p:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    p.gold:SetPoint("BOTTOMRIGHT",-12,10)
    local close=ReboundUI:NewButton(p)
    for _,control in ipairs({grip,search,filter,sort,close}) do
        layer(control,6);control:EnableMouse(true)
    end
    close:SetSize(24,22);close:SetText("X");close:SetPoint("TOPRIGHT",-7,-6)
    close:SetScript("OnClick",function()
        for id=0,4 do if IsBagOpen(id) then CloseBag(id) end end
    end)
    return p
end
local function canCombine(c)
    return c.unified and ContainerFrame1 and GetContainerNumSlots and
        not (BankFrame and BankFrame:IsShown()) and not (Bagnon or AdiBags or ArkInventory)
end
-- The client can open several frames inside one ToggleAllBags call. Mask
-- only that opening paint and finish the whole batch before the next draw.
local watchedBags,openingAlpha={},{}
local bagsChanged=false
local function reveal(f)
    local alpha=openingAlpha[f]
    if alpha~=nil then
        openingAlpha[f]=nil
        if f:GetAlpha()==0 then f:SetAlpha(alpha) end
    end
end
local function bagShown(f)
    if not canCombine(P.current) or InCombatLockdown() then return end
    local id=f:GetID()
    if not id or id<0 or id>4 then return end
    bagsChanged=true
    if openingAlpha[f]==nil then openingAlpha[f]=f:GetAlpha();f:SetAlpha(0) end
end
local function bagHidden(f)
    reveal(f)
    if layout then bagsChanged=true end
end
local function watchBags()
    for i=1,(NUM_CONTAINER_FRAMES or 13) do
        local f=_G["ContainerFrame"..i]
        if f and not watchedBags[f] then
            watchedBags[f]=true
            f:HookScript("OnShow",bagShown)
            f:HookScript("OnHide",bagHidden)
        end
    end
end
local function inventoryUpdate(c,secondPass)
    if InCombatLockdown() then
        if layout then
            inventory:SetShown(IsBagOpen(0))
            if inventory:IsShown() then refreshItems() end
        end
        return
    end
    if not canCombine(c) then
        releaseBags();return
    end
    local frames,open,total,free={},0,0,0
    for i=1,(NUM_CONTAINER_FRAMES or 13) do
        local f=_G["ContainerFrame"..i]
        if f and f:IsShown() then
            local id=f:GetID()
            if not id or id<0 or id>4 then releaseBags();return end
            frames[id]=f;open=open+1
        end
    end
    if open==0 then releaseBags();return end
    if layout and open<layout.open then
        releaseBags()
        for id in pairs(frames) do CloseBag(id) end
        return
    end
    local signature,opening={},false
    for id=0,4 do
        local n=GetContainerNumSlots(id) or 0
        if n>0 then
            if not frames[id] then
                releaseBags()
                if not secondPass and not IsBagOpen(id) then OpenBag(id) end
                opening=true
            else
                total=total+n;free=free+(GetContainerNumFreeSlots(id) or 0)
                signature[#signature+1]=frames[id]:GetName()..":"..id..":"..n
            end
        end
    end
    if opening and not secondPass then return inventoryUpdate(c,true) end
    if opening or total==0 then releaseBags();return end
    local key=table.concat(signature,",")..":"..UIParent:GetWidth()..":"..UIParent:GetHeight()
    if layout and layout.key==key then
        inventory:Show();inventory.free:SetText(free.." / "..total.." free")
        inventory.sort:SetEnabled(not P.deadline and type(SortBags)=="function")
        refreshItems();return
    end
    releaseBags()
    local buttons,ordered={},{}
    for id=0,4 do
        local f=frames[id]
        if f then
            local n=GetContainerNumSlots(id)
            for i=1,n do
                local b=_G[f:GetName().."Item"..i]
                if not b or not b:IsShown() or b:GetWidth()<=0 then return end
                buttons[b]=geometry(b)
                buttons[b].strata=b:GetFrameStrata();buttons[b].level=b:GetFrameLevel()
                ordered[#ordered+1]={button=b,bag=id,order=id*1000+b:GetID()}
            end
        end
    end
    table.sort(ordered,function(a,b)return a.order<b.order end)
    inventory=inventory or createInventory()
    local cols=math.min(12,math.max(8,math.ceil(math.sqrt(total))))
    local rows=math.ceil(total/cols)
    local step=math.min(37,math.floor((UIParent:GetHeight()-186)/rows),math.floor((UIParent:GetWidth()*.46-22)/cols))
    if step<20 then return end
    inventory:SetSize(cols*step+20,rows*step+96)
    inventory.title:SetText("Inventory")
    inventory.free:SetText(free.." / "..total.." free")
    layout={slots=buttons,mouse={},alpha={},open=open,key=key,ordered=ordered,dirty=true}
    for _,f in pairs(frames) do
        -- OnShow may run mid-fade. Do not inherit that partial alpha for
        -- the whole session, and restore it on return to stock bags.
        layout.alpha[f]=openingAlpha[f] or f:GetAlpha()
        f:SetAlpha(1)
        layout.mouse[f]=f:IsMouseEnabled();f:EnableMouse(false)
        for _,r in ipairs({f:GetRegions()}) do layout.alpha[r]=r:GetAlpha();r:SetAlpha(0) end
        for _,r in ipairs({f:GetChildren()}) do
            if not buttons[r] then
                layout.alpha[r]=r:GetAlpha();r:SetAlpha(0)
                layout.mouse[r]=r:IsMouseEnabled();r:EnableMouse(false)
            end
        end
    end
    for i,item in ipairs(ordered) do
        local b=item.button
        layer(b,3)
        local d=decorate(b)
        layer(d,4);layer(d.cd,5);layer(d.label,6)
        b:ClearAllPoints()
        b:SetScale((step-3)/b:GetWidth()*UIParent:GetEffectiveScale()/b:GetParent():GetEffectiveScale())
        local k=UIParent:GetEffectiveScale()/b:GetEffectiveScale()
        b:SetPoint("TOPLEFT",inventory,"TOPLEFT",(11+(i-1)%cols*step)*k,-(66+math.floor((i-1)/cols)*step)*k)
    end
    inventory:Show()
    inventory.sort:SetEnabled(not P.deadline and type(SortBags)=="function")
    refreshItems()
end
local function syncInventory(c)
    local ok,err=pcall(inventoryUpdate,c)
    bagsChanged=false
    -- Never leave an invisible stock bag behind, even on client errors.
    for f in pairs(openingAlpha) do reveal(f) end
    if not ok then
        c.unified=false
        if not InCombatLockdown() then releaseBags() end
        print("Rebound: using standard bags. "..tostring(err))
    end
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
    if c.bags and not layout then for i=1,13 do border(_G["ContainerFrame"..i],"bags") end end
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
    ReboundHUD:SetMatteFrames(c.matteFrames~=false)
    styleChat(c)
    if c.unified then watchBags() end
    syncInventory(c)
    for _,b in pairs(borders) do if not c[b.owner] or layout and b.owner=="bags" then b:Hide() end end
    skins(c);plateUpdate(c)
    if ReboundGroupTools and ReboundGroupTools.LayoutChanged then ReboundGroupTools:LayoutChanged() end
end
local events=CreateFrame("Frame")
for _,ev in ipairs({"BAG_UPDATE_DELAYED","BAG_UPDATE_COOLDOWN","PLAYER_MONEY","GET_ITEM_INFO_RECEIVED","ITEM_LOCK_CHANGED"}) do events:RegisterEvent(ev) end
events:SetScript("OnEvent",function()if layout then layout.dirty=true end end)
local elapsed=0
events:SetScript("OnUpdate",function(_,dt)
    elapsed=elapsed+dt
    local c=P.current
    local urgent=bagsChanged
    if urgent then syncInventory(c) end
    if elapsed<.15 then return end
    elapsed=0
    if c.chat and shade then
        chatVisibility()
        local hover=c.hover and (ChatFrame1:IsMouseOver() or chat:IsMouseOver())
        shade:SetColorTexture(.035,.051,.064,(hover and math.max(70,c.opacity) or c.opacity)/100)
    end
    if not urgent and (c.unified or layout) then syncInventory(c) end
    skins(c);plateUpdate(c)
    if P.deadline then P:Countdown() end
end)
