-- Optional BigWigs bar style API v1. No sound or encounter settings change.
local M={name="ReboundMatte"}
ReboundMatte=M
local old=setmetatable({},{__mode="k"})
local function restore(bar)
    local colors=old[bar]
    if not colors then return end
    bar.candyBarBar:SetStatusBarColor(unpack(colors.fill))
    bar.candyBarBackground:SetVertexColor(unpack(colors.bg))
    old[bar]=nil
end
local function style(bar)
    local f,bg=bar.candyBarBar,bar.candyBarBackground
    if not f or not bg or not f.GetStatusBarColor then return end
    if not old[bar] then old[bar]={fill={f:GetStatusBarColor()},bg={bg:GetVertexColor()}} end
    local r,g,b=unpack(old[bar].fill)
    f:SetStatusBarColor(.18+.46*r,.22+.46*g,.24+.46*b,.96)
    bg:SetVertexColor(.14,.18,.21,.92)
end
local function barOptions()
    local db=M.plugin and M.plugin.db
    return db and db.profile or {}
end
-- BigWigs 7.3.5 defaults normal bars to centre -120, on top of the cast
-- and power rows. Only offset that exact default. Never write its profile.
local function anchorPosition(f,profile)
    if not f or not f.GetPoint then return end
    local db=barOptions()
    local point,parent,relative,x,y=f:GetPoint(1)
    if db.BigWigsAnchor_x or db.BigWigsAnchor_y or point~="CENTER" or
        parent~=UIParent or relative~="CENTER" or not x or not y then return end
    local old=M.offset
    local ours=old and old.frame==f and math.abs(x-old.x)<.1 and math.abs(y-old.y)<.1
    if not ours and (math.abs(x)>.1 or math.abs(y+120)>.1) then return end
    local enabled=profile and (profile.resource.enabled or profile.player.enabled or profile.target.enabled)
        or profile and profile.playerCast and profile.playerCast.enabled
        or (not profile or not profile.playerCast) and ReboundLayout and ReboundLayout:Enabled("playerCast")
    if not enabled then return 0,-120 end
    local scale=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
    local left=math.min(316,UIParent:GetWidth()/2-280-f:GetWidth()*scale/2)
    local bottom=68
    -- At 720p put the normal stack below the group timers so its right
    -- edge stays clear of the wider emphasized stack.
    if left<286 then left=math.min(316,UIParent:GetWidth()/2-12-f:GetWidth()*scale/2);bottom=-26 end
    local dy=bottom/scale+f:GetHeight()/2
    if db.growup==false then dy=dy+5*(f:GetHeight()+math.max(4,db.spacing or 0)) end
    return -math.max(0,left)/scale,dy
end
local function defaultAnchor(self)
    if InCombatLockdown() then return end
    local f=BigWigsAnchor
    local dx,dy=anchorPosition(f,ReboundHUD and ReboundHUD.active)
    if not dx then self.offset=nil;return end
    local _,_,_,x,y=f:GetPoint(1)
    if math.abs(dx-x)>.1 or math.abs(dy-y)>.1 then
        f:ClearAllPoints();f:SetPoint("CENTER",UIParent,"CENTER",dx,dy)
    end
    self.offset=dy~=-120 and {frame=f,x=dx,y=dy} or nil
end
local anchors={bwNormal="BigWigsAnchor",bwUrgent="BigWigsEmphasizeAnchor"}
local pending={}
local function extent(f,db)
    local s=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
    return 5*(f:GetHeight()+math.max(4,db.spacing or 0))*s,s
end
-- Keep the original BigWigs attachment for a reset or spec switch. The
-- saved point is the centre of a six-bar preview, not the first bar.
function M:SyncAnchor()
    if InCombatLockdown() then return end
    local saved=ReboundLayoutDB and ReboundLayoutDB[ReboundHUD:Spec()]
    local options=barOptions()
    for key,name in pairs(anchors) do
        local f=_G[name]
        local pos=saved and saved[key]
        if f and f.GetPoint and f:GetPoint(1) then
            local old=pending[key]
            local p,parent,rel,x,y=f:GetPoint(1)
            local ours=old and old.frame==f and p=="CENTER" and parent==UIParent and rel=="CENTER"
                and math.abs(old.x-x)<.1 and math.abs(old.y-y)<.1
            if pos and pos.x and pos.y then
                if not ours then old={frame=f,points={p,parent,rel,x,y}};pending[key]=old end
                local span,scale=extent(f,options)
                local up=(key=="bwNormal" and options.growup~=false) or (key=="bwUrgent" and options.emphasizeGrowup)
                local cx,cy=ReboundAuraTemplates:WatchPosition(pos,f:GetWidth()*scale+8,span+f:GetHeight()*scale+8)
                old.x,old.y=cx/scale,(cy+(up and -span/2 or span/2))/scale
                f:ClearAllPoints();f:SetPoint("CENTER",UIParent,"CENTER",old.x,old.y)
            else
                if ours then f:ClearAllPoints();f:SetPoint(unpack(old.points)) end
                pending[key]=nil
                if key=="bwNormal" then defaultAnchor(self) end
            end
        end
    end
end
function M:Reservations(visit)
    local db=barOptions()
    local function stack(f,key,label,up)
        local l,b,r,t=ReboundLayout:FrameBounds(f)
        if not l then return end
        local spacing=math.max(4,db.spacing or 0)*f:GetEffectiveScale()/UIParent:GetEffectiveScale()
        local extent=5*(t-b+spacing)
        if up then t=t+extent else b=b-extent end
        for bar in pairs(f.bars or {}) do
            local x,y,x2,y2=ReboundLayout:FrameBounds(bar)
            if x then l,b,r,t=math.min(l,x),math.min(b,y),math.max(r,x2),math.max(t,y2) end
        end
        if f==BigWigsAnchor and ReboundHUD.draft and not pending[key] then
            local dx,dy=anchorPosition(f,ReboundHUD.draft)
            if dx then
                local _,_,_,x,y=f:GetPoint(1)
                local s=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
                dx,dy=(dx-x)*s,(dy-y)*s
                l,b,r,t=l+dx,b+dy,r+dx,t+dy
            end
        end
        visit(key,label,l-4,b-4,r+4,t+4)
    end
    stack(BigWigsAnchor,"bwNormal","BigWigs",db.growup~=false)
    if db.emphasize~=false and db.emphasizeMove~=false then
        stack(BigWigsEmphasizeAnchor,"bwUrgent","BigWigs emphasized",db.emphasizeGrowup)
    end
end
function M:MapItems(add,db)
    local seen={}
    local function item(key,label,x,y,w,h)
        local pos=db[key] or {}
        seen[key]=true
        local cx,cy=ReboundAuraTemplates:WatchPosition(pos,w,h)
        add(key,{label=label,bigwigs=true},{x=cx or x,y=cy or y,w=w,h=h,
            locked=pos.locked or false,enabled=true,pinned=cx~=nil})
    end
    self:Reservations(function(k,label,l,b,r,t)
        item(k,label,(l+r-UIParent:GetWidth())/2,(b+t-UIParent:GetHeight())/2,r-l,t-b)
    end)
    -- BigWigs loads its plugin on demand. Allow placement in town, too.
    if BigWigsLoader and not BigWigsAnchor then
        if not seen.bwNormal then item("bwNormal","BigWigs",-316,126,228,124) end
        if not seen.bwUrgent then item("bwUrgent","BigWigs emphasized",0,178,328,160) end
    end
end
function M:Register()
    if not BigWigs or not BigWigs.GetPlugin then return end
    local ok,plugin=pcall(BigWigs.GetPlugin,BigWigs,"Bars",true)
    if not ok or not plugin or not plugin.RegisterBarStyle then return end
    self.hooked=self.hooked or {}
    for _,name in pairs(anchors) do
        local f=_G[name]
        if f and f.RefixPosition and hooksecurefunc and not self.hooked[f] then
            self.hooked[f]=true
            hooksecurefunc(f,"RefixPosition",function()M:SyncAnchor()end)
        end
    end
    if self.plugin==plugin then self:SyncAnchor();return true end
    local registered=pcall(plugin.RegisterBarStyle,plugin,self.name,{
        apiVersion=1,version=1,GetStyleName=function() return "Rebound Matte" end,
        ApplyStyle=style,BarStopped=restore,GetSpacing=function()return 4 end})
    if registered then self.plugin=plugin;self:SyncAnchor();return true end
end
function M:Open()
    if InCombatLockdown() then return end
    if SlashCmdList.BigWigs then
        if ReboundNativeWorkspaceFrame then ReboundNativeWorkspaceFrame:Hide() end
        SlashCmdList.BigWigs("")
        self:Register()
        print("Rebound: BigWigs > Bars > Style > Rebound Matte. Select your previous style to revert.")
    else print("Rebound: enable BigWigs and its Bars plugin first.") end
end
local events=CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent",function(_,event,name)
    if event=="PLAYER_LOGIN" or name=="BigWigs_Plugins" or name=="BigWigs_Core" or name=="ReboundBridge" then
        M:Register()
    end
end)
