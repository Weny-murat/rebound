-- Legion 7.3.5: client cast times are in ms. Internal cooldowns are
-- estimates from an observed effect, independent of its aura duration.
local T={roots={},expires={}}
ReboundTrackers=T
local casts={playerCast="player",targetCast="target",focusCast="focus",petCast="pet"}
local presets={[240447]=20,[207472]=30,[208052]=30}
local max,min=math.max,math.min
local function rule(id)
    local overrides=ReboundSettings and ReboundSettings.internalCD
    if overrides and overrides[id]~=nil then return overrides[id] end
    return presets[id]
end
function T:Configure(args)
    local id,value=args:match("^(%d+)%s+(%S+)$")
    id=tonumber(id)
    local seconds=tonumber(value)
    if not id or not GetSpellInfo(id) or not (value=="reset" or seconds and seconds>=0 and seconds<=3600) then
        print("Rebound: /rb icd <effect spell ID> <seconds, 0 to disable, or reset>");return
    end
    ReboundSettings.internalCD=ReboundSettings.internalCD or {}
    ReboundSettings.internalCD[id]=seconds
    self.expires[id]=nil
    print("Rebound: "..GetSpellInfo(id).." / "..(rule(id) or 0).." s")
end
local function text(f,size)
    local t=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    t:SetFont(STANDARD_TEXT_FONT,size,"OUTLINE")
    t:SetWordWrap(false);t:SetTextColor(.92,.93,.90)
    return t
end
local function panel(f)
    f:SetBackdrop({bgFile="Interface/Buttons/WHITE8X8",edgeFile="Interface/Buttons/WHITE8X8",edgeSize=1})
    f:SetBackdropColor(.105,.14,.16,.92)
    f:SetBackdropBorderColor(.27,.33,.35,.92)
end
local function arrange(root,f,i)
    local corner=root.corner or "TOPLEFT"
    local right=corner:find("RIGHT")~=nil
    local bottom=corner:find("BOTTOM")~=nil
    local x,y=0,0
    if root.cols then
        if root.flow=="Across" then x,y=(i-1)%root.cols,math.floor((i-1)/root.cols)
        else x,y=math.floor((i-1)/root.lines),(i-1)%root.lines end
    end
    f:ClearAllPoints()
    f:SetPoint(corner,root,corner,x*(f:GetWidth()+4)*(right and -1 or 1),
        y*(f:GetHeight()+2)*(bottom and 1 or -1))
    if root.cols and f.fill then
        local edge,sign=right and "RIGHT" or "LEFT",right and -1 or 1
        local h=f:GetHeight()
        f.icon:ClearAllPoints();f.icon:SetPoint(edge,sign,0)
        f.fill:ClearAllPoints();f.fill:SetPoint(edge,h*sign,0)
        f.name:ClearAllPoints();f.name:SetPoint(edge,(h+4)*sign,0);f.name:SetJustifyH(edge)
        f.time:ClearAllPoints();f.time:SetPoint(right and "LEFT" or "RIGHT",-4*sign,0)
    end
end
local function row(root,i,w,h,icons)
    if root.rows[i] then return root.rows[i] end
    local f=CreateFrame("Frame",nil,root)
    root.rows[i]=f
    f:SetSize(w,h);panel(f)
    f.icon=f:CreateTexture(nil,"ARTWORK")
    f.icon:SetSize(h-2,h-2);f.icon:SetPoint("LEFT",1,0)
    f.icon:SetTexCoord(.08,.92,.08,.92)
    f.icon:SetVertexColor(.84,.86,.85)
    f.time=text(f,icons and 10 or 11)
    if icons then
        f.time:SetPoint("BOTTOM",0,1)
        f.count=text(f,11);f.count:SetPoint("TOPRIGHT",-1,-1)
    else
        f.fill=f:CreateTexture(nil,"BORDER")
        f.fill:SetColorTexture(.29,.53,.52,.96)
        f.fill:SetPoint("LEFT",h,0);f.fill:SetHeight(h-2)
        f.name=text(f,11);f.name:SetPoint("LEFT",h+4,0);f.name:SetWidth(w-h-48);f.name:SetJustifyH("LEFT")
        f.time:SetPoint("RIGHT",-4,0)
    end
    arrange(root,f,i)
    return f
end
local function progress(f,ratio)
    f.fill:SetWidth(max(.1,(f:GetWidth()-f:GetHeight()-1)*min(1,max(0,ratio))))
end
local function bar(f,icon,name,left,ratio,blocked)
    if f.lastIcon~=icon then f.icon:SetTexture(icon);f.lastIcon=icon end
    if f.lastName~=name then f.name:SetText(name);f.lastName=name end
    local tenth=math.floor(left*10+.5)
    if f.tenth~=tenth then f.time:SetText(("%.1f"):format(tenth/10));f.tenth=tenth end
    progress(f,ratio)
    if f.blocked~=(not not blocked) then
        f.blocked=not not blocked
        if blocked then f.fill:SetColorTexture(.48,.40,.33,.94)
        else f.fill:SetColorTexture(.26,.49,.49,.95) end
    end
    if not f:IsShown() then f:Show() end
end
-- Fixed-count channels only. A duration alone cannot predict variable ticks.
local channelCounts={[198590]=6,[15407]=4,[64843]=4,[5143]=5,[12051]=3,[740]=4,[47540]=3}
local function marks(f,count)
    if f.tickCount==count then return end
    f.tickCount=count
    f.marks=f.marks or {}
    for i=1,count-1 do
        local t=f.marks[i] or f:CreateTexture(nil,"ARTWORK")
        f.marks[i]=t
        t:SetColorTexture(.055,.09,.105,.82);t:SetSize(1,f:GetHeight()-2)
        t:ClearAllPoints();t:SetPoint("LEFT",f:GetHeight()+(f:GetWidth()-f:GetHeight()-1)*i/count,0)
        t:Show()
    end
    for i=max(1,count),#f.marks do f.marks[i]:Hide() end
end
-- Resample on spell events and occasionally for lost events. Advance the
-- fill every rendered frame from the client's actual start and end times.
local function cast(root,unit,now,refresh)
    local f=root.rows[1]
    if refresh or root.dirty then
        root.dirty=nil
        local name,_,_,icon,start,finish,_,_,blocked=UnitCastingInfo(unit)
        local channel=not name
        local spellID
        if channel then name,_,_,icon,start,finish,_,blocked,spellID=UnitChannelInfo(unit) end
        root.ticks=0
        if channel and name then
            if not spellID then
                for id in pairs(channelCounts) do if GetSpellInfo(id)==name then spellID=id;break end end
            end
            root.ticks=channelCounts[spellID] or 0
            if spellID==47540 and unit=="player" and IsPlayerSpell and IsPlayerSpell(193134) then root.ticks=4 end
        end
        root.finish=nil
        if name and start and finish and finish>start then
            root.finish,root.duration=finish/1000,(finish-start)/1000
            root.spell,root.icon,root.channel,root.blocked=name,icon,channel,blocked
        end
    end
    if not root.finish or root.finish<=now then
        if f and f:IsShown() then f:Hide() end
        return
    end
    f=f or row(root,1,root:GetWidth(),root:GetHeight())
    local left=root.finish-now
    local ratio=left/root.duration
    marks(f,root.ticks)
    bar(f,root.icon,root.spell,left,root.channel and ratio or 1-ratio,root.blocked)
end
function T:Buffs()
    local list={}
    for i=1,40 do
        local name,_,icon,count,_,duration,expires,_,_,_,id=UnitBuff("player",i)
        if not name then break end
        if duration and duration>0 and duration<=180 and expires and expires>0 then
            list[#list+1]={icon=icon,count=count or 0,expires=expires,id=id or i}
        end
    end
    table.sort(list,function(a,b)
        if a.expires~=b.expires then return a.expires<b.expires end
        return a.id<b.id
    end)
    self.buffs=list
end
local function paintBuffs(root,now)
    local n=0
    for _,v in ipairs(T.buffs or {}) do
        local left=v.expires-now
        if left>0 and n<20 then
            n=n+1
            local f=row(root,n,30,30,true)
            f.icon:SetTexture(v.icon)
            f.count:SetText(v.count>1 and v.count or "")
            f.time:SetText(left<10 and ("%.1f"):format(left) or math.ceil(left))
            f:Show()
        end
    end
    for i=n+1,#root.rows do root.rows[i]:Hide() end
end
function T:Observe(kind,dest,id,now)
    if not id or (kind~="SPELL_AURA_APPLIED" and kind~="SPELL_AURA_REFRESH") or dest~=UnitGUID("player") then return end
    local duration=rule(id)
    if duration and duration>0 and (self.expires[id] or 0)<=now then self.expires[id]=now+duration end
end
local function internal(root,now)
    local ids={}
    for id,expires in pairs(T.expires) do
        if expires<=now then T.expires[id]=nil else ids[#ids+1]=id end
    end
    table.sort(ids,function(a,b)
        if T.expires[a]==T.expires[b] then return a<b end
        return T.expires[a]<T.expires[b]
    end)
    for i=1,min(6,#ids) do
        local id=ids[i]
        local name,_,icon=GetSpellInfo(id)
        local left=T.expires[id]-now
        local f=row(root,i,196,19)
        f.expires,f.duration=T.expires[id],rule(id)
        bar(f,icon,name or tostring(id),left,left/f.duration)
    end
    for i=#ids+1,#root.rows do root.rows[i]:Hide() end
end
local watcher=CreateFrame("Frame")
local elapsed=0
local function tick(_,dt)
    elapsed=elapsed+dt
    local refresh=elapsed>=.05
    if refresh then elapsed=elapsed%.05 end
    local now=GetTime()
    local show=not ReboundHUD.draft and not (C_PetBattles and C_PetBattles.IsInBattle())
    for k,root in pairs(T.roots) do
        if root.active then
            if root:IsShown()~=show then root:SetShown(show);root.dirty=true end
            if show then
                if casts[k] then cast(root,casts[k],now,refresh)
                elseif refresh then
                    if k=="buffs" then paintBuffs(root,now) else internal(root,now) end
                elseif k=="internalCD" then
                    for _,f in ipairs(root.rows) do
                        if f:IsShown() then progress(f,(f.expires-now)/f.duration) end
                    end
                end
            end
        end
    end
end
local stock={player="PlayerFrame",target="TargetFrame",focus="FocusFrame",pet="PetFrame",
    targettarget="TargetFrameToT",playerCast="CastingBarFrame",petCast="PetCastingBarFrame",
    targetCast="TargetFrameSpellBar",focusCast="FocusFrameSpellBar"}
-- Legion reads GetParent().auraRows on both target and focus spellbars.
-- Let hidden unit frames hide their children. Mask a child on its own only
-- when its stock unit frame is still in use.
local attached={targetCast=true,focusCast=true,targettarget=true}
local masked,hooked={},{}
local function maskShown(f)
    if masked[f] then f:SetAlpha(0) end
end
local parked={}
local hidden
local function stockVisibility(active)
    local replace=active and active.player.hideStock
    local wanted,children={},{}
    if replace then
        for k,name in pairs(stock) do
            if _G[name] and ((active[k] and active[k].enabled) or (T.roots[k] and T.roots[k].active)) then
                local f=_G[name]
                if attached[k] then children[f]=true else wanted[f]=true end
            end
        end
        if active.party.enabled then
            for i=1,4 do local f=_G["PartyMemberFrame"..i];if f then wanted[f]=true end end
        end
        if active.boss.enabled then
            for i=1,MAX_BOSS_FRAMES or 5 do local f=_G["Boss"..i.."TargetFrame"];if f then wanted[f]=true end end
        end
        if active.raid.enabled and CompactRaidFrameContainer then wanted[CompactRaidFrameContainer]=true end
    end
    for f,state in pairs(masked) do
        if not children[f] or wanted[f:GetParent()] then
            masked[f]=nil
            f:SetAlpha(state.alpha)
            if state.mouse then f:EnableMouse(true) end
        end
    end
    for f in pairs(children) do
        if not wanted[f:GetParent()] and not masked[f] then
            masked[f]={alpha=f:GetAlpha(),mouse=f:IsMouseEnabled()}
            if masked[f].mouse then f:EnableMouse(false) end
            if not hooked[f] then f:HookScript("OnShow",maskShown);hooked[f]=true end
            maskShown(f)
        end
    end
    for f,parent in pairs(parked) do
        if not wanted[f] then
            if f:GetParent()==hidden then f:SetParent(parent) end
            parked[f]=nil
        end
    end
    for f in pairs(wanted) do
        if not hidden then hidden=CreateFrame("Frame",nil,UIParent);hidden:Hide() end
        if not parked[f] then parked[f]=f:GetParent() or UIParent end
        if f:GetParent()~=hidden then f:SetParent(hidden) end
    end
end
function T:Refresh()
    if InCombatLockdown() then return end
    local any=false
    for _,k in ipairs({"playerCast","targetCast","focusCast","petCast","buffs","internalCD"}) do
        local c=ReboundLayout:MapTool(k)
        local root=self.roots[k]
        if c.enabled then
            if not root then
                root=CreateFrame("Frame",nil,UIParent)
                root.rows={}
                self.roots[k]=root
            end
            root.active=true;root.dirty=true;any=true
            local scale=c.size/100
            root:SetScale(scale)
            root:SetSize(c.w/scale,c.h/scale)
            if root.corner~=c.corner or root.flow~=c.flow then
                root.corner,root.flow=c.corner,c.flow
                root.cols,root.lines=ReboundLayout:TrackerGrid(k,c.flow)
                for i,f in ipairs(root.rows) do arrange(root,f,i) end
            end
            root:ClearAllPoints()
            root:SetPoint("CENTER",UIParent,"CENTER",c.x/scale,c.y/scale)
        elseif root then root.active=false;root:Hide() end
    end
    stockVisibility(ReboundHUD.active)
    if ReboundMatte then ReboundMatte:SyncAnchor() end
    if ReboundLayout:Enabled("buffs") then watcher:RegisterEvent("UNIT_AURA");self:Buffs()
    else watcher:UnregisterEvent("UNIT_AURA") end
    if ReboundLayout:Enabled("internalCD") then watcher:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    else watcher:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED") end
    watcher:SetScript("OnUpdate",any and tick or nil)
end
local changes={PLAYER_TARGET_CHANGED="target",PLAYER_FOCUS_CHANGED="focus",UNIT_PET="pet"}
for event in pairs(changes) do watcher:RegisterEvent(event) end
for _,suffix in ipairs({"START","STOP","DELAYED","INTERRUPTED","FAILED","CHANNEL_START",
    "CHANNEL_UPDATE","CHANNEL_STOP","INTERRUPTIBLE","NOT_INTERRUPTIBLE"}) do
    watcher:RegisterEvent("UNIT_SPELLCAST_"..suffix)
end
watcher:SetScript("OnEvent",function(_,event,...)
    if event=="UNIT_AURA" then
        if (...)=="player" then T:Buffs() end
    elseif event=="COMBAT_LOG_EVENT_UNFILTERED" then
        local _,kind,_,_,_,_,_,dest,_,_,_,spell=...
        T:Observe(kind,dest,spell,GetTime())
    else
        local unit=changes[event] or (...)
        local root=unit and T.roots[unit.."Cast"]
        if root then root.dirty=true end
    end
end)
