-- One edit transaction for Rebound frames, encounter tools and spec displays.
local H=ReboundHUD
local floor,abs,min,max=math.floor,math.abs,math.min,math.max
local function copy(c)
    local t={}
    for k,v in pairs(c) do t[k]=v end
    return t
end
local function pve()
    return ReboundGuide and ReboundGuide.PveProfile and ReboundGuide:PveProfile()
end
local kinds={buff="Player buff",debuff="Target debuff",group_aura="Group buff",
    multi_aura="Multi-target",own_aura="Target DoT",cooldown="Cooldown",charges="Charges",
    power="Resource",resource="Resource",channel="Channel",rune="Rune",combo="Combo",
    item_cd="Item cooldown",service_cd="Cooldown",item_missing="Missing item",
    pet_missing="Pet reminder",low_mana="Mana warning"}
local function watchItems(self,add,db)
    local defs=ReboundAuraPackages and ReboundAuraPackages[self.editId]
    local api=ReboundAuraTemplates
    if not defs or not api then return end
    local pack=api:Build(defs)
    local group,region=api:StockGroup(defs)
    local profile=pve()
    local top=profile and profile.reboundHudTop
    local slots=top and api:HudSlots(defs,pack.c,top)
    self.watchRegion=region
    local byKey={}
    for _,d in ipairs(defs.trackers) do byKey[d.key]=d end
    for index,d in ipairs(pack.c) do
        local a=d.reboundAura
        local def=byKey[a.key]
        local name=def.label or def.id:match("[^/]+$"):match("^%s*(.-)%s*$")
        local pos=slots and slots[d.uid]
        local height=d.height
        local x=pos and pos[1] or a.slotX
        local y=(pos and pos[2] or a.slotY)+280+(height-UIParent:GetHeight())/2
        if pos and a.key=="soul_shards" and height==22 then height=10 end
        local saved=db.watch and db.watch[d.uid]
        local data=group and WeakAuras.GetData(d.id)
        local live=data and data.parent==group.id and data.uid==d.uid and data.reboundAura
            and data.reboundAura.owner=="Rebound"
        local spell=def.auraId or def.castId
        local icon=d.displayIcon or (type(spell)=="number" and GetSpellTexture(spell))
        if not icon and def.itemId and GetItemIcon then icon=GetItemIcon(def.itemId) end
        local kind=kinds[def.kind] or "Reminder"
        if def.unit and def.unit~="player" and def.unit~="target" then kind=def.unit.." "..def.kind end
        local info={uid=d.uid,label=name,icon=icon,def=def,kind=kind,
            homeX=x,homeY=y,live=live,bar=d.regionType=="aurabar",spell=spell}
        local width=d.width
        if ReboundBars and not info.bar and a.layout=="icon" then
            -- Keep summons next to each other even if their triggers use
            -- different cooldown or buff templates.
            local pet=({[18540]=1,[1122]=2,[111859]=3,[119898]=4})[def.castId]
            local lane=({core=1,mechanic=2,cooldown=4})[a.lane] or 2
            info.rank=pet and 3000+pet or lane*1000+index
            -- Old Lock all saved a flag even for untouched template slots.
            -- Such a flag has no position to protect. Do keep named pins.
            if saved and not saved.x and not db.aligned then saved=nil end
            if saved and saved.size then width=saved.size;height=width end
        end
        local sx,sy=api:WatchPosition(saved,width,height)
        add("wa:"..d.uid,info,{w=width,h=height,x=sx or x,y=sy or y,
            inline=saved and saved.inline,gap=saved and saved.gap,
            locked=saved and saved.locked or false,pinned=saved and saved.x~=nil or false,enabled=true})
    end
end
function H:InitMap()
    if self.items then return end
    self.items,self.keys={},{}
    self.filter="All"
    self.offset=0
    self.scene=IsInRaid() and "Raid" or "Party"
    local db=ReboundLayoutDB and ReboundLayoutDB[self.editId] or {}
    local function add(k,meta,c)
        self.keys[#self.keys+1]=k
        self.items[k]=meta
        if c then
            meta.base=copy(c)
            self.draft[k]=c
            for _,snapshot in ipairs(self.history) do snapshot[k]=copy(c) end
        end
    end
    for _,k in ipairs(self.order) do add(k,{label=self.types[k].label,native=true}) end
    if not ReboundBars and ReboundGroupTools and ReboundGroupTools.MapFrames then ReboundGroupTools:MapFrames(add) end
    if ReboundLayout and ReboundLayout.MapTool then
        local tools={"timers","groupCD","raidList"}
        if ReboundBars then
            for _,k in ipairs({"buffs","internalCD","playerCast","targetCast","focusCast","petCast",
                "mainBars","extraBars","sideBar","utilityBar","questAction","zoneAbility"}) do tools[#tools+1]=k end
            if PetActionButton1 then tools[#tools+1]="petBar" end
            if StanceButton1 and GetNumShapeshiftForms and GetNumShapeshiftForms()>0 then tools[#tools+1]="stanceBar" end
        end
        for _,k in ipairs(tools) do
            local c,m=ReboundLayout:MapTool(k)
            m.tool=k
            add(k,m,c)
        end
    end
    watchItems(self,add,db)
    if ReboundMatte then ReboundMatte:MapItems(add,db) end
    if ReboundBars and not db.aligned then self:AlignIcons(true) end
end
function H:FitExtra(k,c)
    local m=self.items[k]
    if m.tool then
        c.size=min(m.max,max(m.min,c.size))
        local w,h=m.w,m.h
        if m.barGroup then c.cols,c.count,w,h=ReboundLayout:BarGrid(k,c) end
        if c.flow then local _,_,gw,gh=ReboundLayout:TrackerGrid(k,c.flow);w,h=gw,gh end
        c.w,c.h=w*c.size/100,h*c.size/100
    end
    local dx=max(0,(UIParent:GetWidth()-c.w)/2-2)
    local dy=max(0,(UIParent:GetHeight()-c.h)/2-2)
    c.x,c.y=min(dx,max(-dx,c.x)),min(dy,max(-dy,c.y))
    if m.uid or m.bigwigs then c.pinned=true end
end
-- Mutually exclusive group modes and a replaced class resource never conflict.
function H:Replaced(k)
    local d=self.items[k].def
    if not d then return false end
    local c=self.draft.resource
    return self:ResourceMatch(d,c.enabled and self:PowerKind(c,self.editId),
        self:StripPower(self.draft),self.draft.playerCast and self.draft.playerCast.enabled)
end
function H:InScene(k)
    local m,c=self.items[k],self.draft[k]
    if m.barGroup and c.barHidden then return false end
    if m.barGroup and self.locker and self.locker:IsShown() then return true end
    if k=="raid" or k=="raidList" or m.style=="raid" or m.style=="raid40" then
        if self.scene=="Party" or (m.elv and (self.scene=="Raid 40")~=(m.style=="raid40")) then return false end
    elseif k=="party" or k=="groupCD" or m.style=="party" then
        if self.scene~="Party" then return false end
    end
    if self:Replaced(k) then return false end
    return c.enabled
end
local function rect(k,c,m)
    local w,h=c.w,c.h
    if m.native then local _,_,rw,rh=H:Bounds(k,c);w,h=rw,rh end
    local offset=k=="target" and H.debuffHeight/2 or 0
    return {key=k,x=c.x,y=c.y+offset,offset=offset,w=w,h=h+offset*2,fixed=c.locked or m.elv or m.bigwigs or c.inline}
end
local function crosses(a,b)
    return 2*abs(a.x-b.x)<a.w+b.w-.01 and 2*abs(a.y-b.y)<a.h+b.h-.01
end
function H:Collisions()
    local list,hits,count={},{},0
    if ReboundMatte and self.draft.bwNormal then
        ReboundMatte:Reservations(function(key,_,l,b,r,t)
            local c=self.draft[key]
            if c and not c.pinned and not c.locked then
                c.x,c.y=(l+r-UIParent:GetWidth())/2,(b+t-UIParent:GetHeight())/2
            end
        end)
    end
    if ReboundBars and ReboundLayout and ReboundLayout.RightInset then
        local w,h=UIParent:GetWidth(),UIParent:GetHeight()
        local function reserve(key,label,width,top,bottom)
            self.items[key]={label=label}
            list[#list+1]={key=key,x=(w-width)/2,y=(h-top-bottom)/2,
                w=width,h=bottom-top,fixed=true}
        end
        reserve("minimap","Minimap",220,0,192)
        reserve("objectives","Quest tracker",ReboundLayout:RightInset(),192,max(192,h*.62))
        local function external(key,label,l,b,r,t)
            l,b,r,t=max(0,l),max(0,b),min(w,r),min(h,t)
            if l>=r or b>=t then return end
            self.items[key]={label=label}
            list[#list+1]={key=key,x=(l+r-w)/2,y=(b+t-h)/2,w=r-l,h=t-b,fixed=true,external=label}
        end
        ReboundLayout:MeterBoxes(external)
    end
    for _,k in ipairs(self.keys) do
        if self:InScene(k) then
            local r=rect(k,self.draft[k],self.items[k])
            for _,other in ipairs(list) do
                if crosses(r,other) then
                    hits[k]=hits[k] or other.key
                    hits[other.key]=hits[other.key] or k
                    count=count+1
                end
            end
            list[#list+1]=r
        end
    end
    return list,hits,count
end
local function free(r,placed)
    for _,b in ipairs(placed) do if crosses(r,b) then return false end end
    return true
end
-- Find one continuous horizontal band, never scatter individual icons
-- around unrelated widgets. Existing locks and all non-icon bars are obstacles.
function H:AlignIcons(force,size,gap)
    local keys,member={},{}
    for _,k in ipairs(self.keys) do
        local m,c=self.items[k],self.draft[k]
        if m.rank and not c.locked and (force or not c.pinned or c.inline) then
            keys[#keys+1]=k;member[k]=true
            if c.inline then size=size or c.w;gap=gap or c.gap end
        end
    end
    if #keys==0 then return end
    table.sort(keys,function(a,b)return self.items[a].rank<self.items[b].rank end)
    local obstacles={}
    for _,r in ipairs(self:Collisions()) do
        if not member[r.key] then obstacles[#obstacles+1]=r end
    end
    size=max(18,min(48,size or 30));gap=max(2,min(10,gap or 4))
    local w,h=UIParent:GetWidth(),UIParent:GetHeight()
    local first=self.draft[keys[1]]
    local ox=first.inline and first.x+(#keys-1)*(first.w+first.gap)/2 or 0
    local oy=first.inline and first.y or (h>=940 and -236 or 44)
    for side=size,18,-1 do
        local width=#keys*(side+gap)-gap
        local dx,dy=(w-width)/2-4,(h-side)/2-4
        if dx>=0 and dy>=0 then
            local xs,ys={ox,0,-dx,dx},{oy,-dy,dy}
            for _,b in ipairs(obstacles) do
                local x,y=(b.w+width)/2+5,(b.h+side)/2+5
                xs[#xs+1]=b.x-x;xs[#xs+1]=b.x+x
                ys[#ys+1]=b.y-y;ys[#ys+1]=b.y+y
            end
            local best,bx,by
            for _,x in ipairs(xs) do for _,y in ipairs(ys) do
                local dist=(x-ox)^2+(y-oy)^2
                if abs(x)<=dx and abs(y)<=dy and (not best or dist<best)
                  and free({x=x,y=y,w=width,h=side},obstacles) then best,bx,by=dist,x,y end
            end end
            if best then
                for i,k in ipairs(keys) do
                    local c=self.draft[k]
                    c.x,c.y=bx+(i-(#keys+1)/2)*(side+gap),by
                    c.w,c.h,c.gap,c.inline,c.pinned=side,side,gap,true,true
                end
                return true
            end
        end
    end
    print("Rebound: no clear row for all icons. Move a bar or lower spacing.")
end
-- Use the same obstacles and ordering before the first editor save. This
-- scratch layout never opens the editor or writes the character's settings.
local automatic
function H:AutoWatch(id,saved)
    if not ReboundBars or not ReboundTrackers or not ReboundLayout or self.id~=id or not self.active then return end
    local w,h=UIParent:GetWidth(),UIParent:GetHeight()
    local old=automatic
    if old and old.id==id and old.w==w and old.h==h and old.profile==self.active and old.saved==saved
      and old.anchor==BigWigsAnchor then return old.watch end
    local layout=setmetatable({editId=id,history={},draft=self:Profile(id),locker=false,items=false},{__index=H})
    layout:InitMap()
    local watch=copy(saved and saved.watch or {})
    for _,key in ipairs(layout.keys) do
        local m,c=layout.items[key],layout.draft[key]
        if m.rank and c.inline then
            watch[m.uid]={x=c.x,y=c.y,size=c.w,gap=c.gap,inline=true}
        end
    end
    automatic={id=id,w=w,h=h,profile=self.active,saved=saved,watch=watch,anchor=BigWigsAnchor}
    return watch
end
-- Compact PvE only fits untouched spec icons. Explicit Separate also
-- considers the user's unlocked frames and saved positions.
function H:Separate(templatesOnly)
    local list=self:Collisions()
    if templatesOnly then
        for _,r in ipairs(list) do
            if not self.items[r.key].uid or self.draft[r.key].pinned then r.fixed=true end
        end
    end
    table.sort(list,function(a,b)
        if (not not a.fixed)~=(not not b.fixed) then return not not a.fixed end
        if a.w*a.h~=b.w*b.h then return a.w*a.h>b.w*b.h end
        return a.key<b.key
    end)
    local placed={}
    for _,r in ipairs(list) do
        if not r.fixed then
            local c,m=self.draft[r.key],self.items[r.key]
            local pinned=c.pinned
            if m.native then self:Fit(r.key,c) else self:FitExtra(r.key,c) end
            if m.uid and c.x==r.x and c.y==r.y then c.pinned=pinned end
            r.x,r.y=c.x,c.y+r.offset
            if not free(r,placed) then
                local dx,dy=(UIParent:GetWidth()-r.w)/2-2,(UIParent:GetHeight()-r.h)/2-2
                local xs,ys={r.x,-dx,dx},{r.y,-dy,dy}
                for _,b in ipairs(placed) do
                    local w,h=(r.w+b.w)/2+3,(r.h+b.h)/2+3
                    xs[#xs+1]=b.x-w;xs[#xs+1]=b.x+w
                    ys[#ys+1]=b.y-h;ys[#ys+1]=b.y+h
                end
                local best,bx,by
                for _,x in ipairs(xs) do
                    for _,y in ipairs(ys) do
                        local dist=(x-c.x)^2+(y-c.y-r.offset)^2
                        if abs(x)<=dx and abs(y)<=dy and (not best or dist<best) then
                            r.x,r.y=x,y
                            if free(r,placed) then best,bx,by=dist,x,y end
                        end
                    end
                end
                if best then c.x,c.y=bx,by-r.offset;if m.uid then c.pinned=true end end
                r.x,r.y=c.x,c.y+r.offset
            end
        end
        placed[#placed+1]=r
    end
end
function H:SaveMap()
    if not self.items then return end
    local db=ReboundLayoutDB[self.editId]
    local watch=copy(db.watch or {})
    for _,k in ipairs(self.keys) do
        local m,c=self.items[k],self.draft[k]
        if m.uid then
            watch[m.uid]=nil
            if c.inline then db.aligned=true end
            if c.pinned or c.locked then
                watch[m.uid]={x=c.pinned and c.x or nil,y=c.pinned and c.y or nil,locked=c.locked,
                    inline=c.inline,gap=c.gap,size=m.rank and c.w or nil}
            end
        elseif m.bigwigs then
            db[k]=(c.pinned or c.locked) and {x=c.x,y=c.y,locked=c.locked} or nil
        elseif m.tool then ReboundLayout:SaveTool(m.tool,c,m.base) end
    end
    db.watch=next(watch) and watch or nil
    self:RefreshMapTargets()
end
function H:RefreshMapTargets()
    if ReboundLayout then ReboundLayout:Refresh() end
    if ReboundBars then ReboundBars:Refresh() end
    if ReboundTrackers then ReboundTrackers:Refresh() end
    if ReboundAuraTemplates then ReboundAuraTemplates:SyncHud(pve()) end
end
function H:MoveExternal()
    local pending={}
    for _,k in ipairs(self.keys or {}) do
        local m,c=self.items[k],self.draft[k]
        if m.elv and (m.base.x~=c.x or m.base.y~=c.y) then
            local revert=ReboundGroupTools:MoveMapped(k,m,c,true)
            if not revert then error("ElvUI profile or mover changed") end
            pending[#pending+1]={key=k,revert=revert}
        end
    end
    for i,action in ipairs(pending) do
        local k=action.key
        local ok,moved=pcall(ReboundGroupTools.MoveMapped,ReboundGroupTools,k,self.items[k],self.draft[k])
        if not ok or not moved then
            for j=i,1,-1 do pcall(pending[j].revert) end
            error("Unable to save "..k)
        end
    end
end
function H:MapMask(hide)
    local r=self.watchRegion
    if not r or not r.GetAlpha or not r.SetAlpha then return end
    if hide and self.watchAlpha==nil then
        self.watchAlpha=r:GetAlpha()
        r:SetAlpha(0)
    elseif not hide and self.watchAlpha then
        if r:GetAlpha()==0 then r:SetAlpha(self.watchAlpha) end
        self.watchAlpha=nil
    end
end

local pageSize=10
local function category(m)
    if m.barGroup then return "Bars" end
    if m.uid then return "Auras" end
    if m.tool or m.bigwigs then return "Tools" end
    return "Frames"
end
local function choose(k)
    H.selected=k
    H.focusRow=true
    H:Refresh()
end
function H:SelectTool(k)
    if not self.mapping or not self.items[k] then return end
    self.filter=category(self.items[k])
    if k=="raidList" then self.scene="Raid" end
    choose(k)
end
local function scroll(n)
    H.offset=max(0,min(H.offset+n,max(0,#H.filtered-pageSize)))
    H:Refresh()
end
function H:BuildMapPanel(text,button,tint,handle)
    local p=CreateFrame("Frame",nil,self.panel)
    self.mapPanel=p
    p:SetAllPoints()
    p:SetFrameLevel(self.panel:GetFrameLevel()+20)
    p:EnableMouse(true)
    p:EnableMouseWheel(true)
    p:SetScript("OnMouseWheel",function(_,d) scroll(-d*3) end)
    p:RegisterForDrag("LeftButton")
    p:SetScript("OnDragStart",function() H.panel:StartMoving() end)
    p:SetScript("OnDragStop",function() H.panel:StopMovingOrSizing();H.panelMoved=true end)
    ReboundUI:Panel(p)
    p:SetBackdropColor(.035,.05,.065,1)
    p.tint,p.handle=tint,handle
    p.title=text(p,14,9,220,26,"GameFontNormalLarge")
    p.title:SetText("REBOUND  /  Movers")
    button(p,226,9,140,26,"Frame settings",function() H:MapMode(false) end)
    p.tabs={}
    local tabs=ReboundBars and {"All","Frames","Bars","Auras","Tools"} or {"All","Auras","Frames","Tools"}
    local step=floor(356/#tabs)
    for i,tab in ipairs(tabs) do
        local t=tab
        p.tabs[t]=button(p,14+(i-1)*step,44,step-4,25,t,function()
            H.filter=t;H.offset=0;H.focusRow=nil;H:Refresh()
            if H.filtered[1] then choose(H.filtered[1]) end
        end)
    end
    p.scene=button(p,14,77,90,26,"",function()
        H.scene=H.scene=="Party" and "Raid" or H.scene=="Raid" and "Raid 40" or "Party"
        H:Refresh()
    end)
    p.hits=button(p,110,77,138,26,"",function()
        local first
        for _,k in ipairs(H.keys) do
            if H.hits[k] then
                first=first or k
                if H.currentHit then first=k;break end
            end
            if k==H.selected then H.currentHit=true end
        end
        H.currentHit=nil
        if first then H.filter="All";choose(first) end
    end)
    p.fix=button(p,254,77,112,26,"Separate",function() H:Action("separate") end)
    p.rows={}
    for i=1,pageSize do
        local r
        r=button(p,14,111+(i-1)*26,352,24,"",function() if r.key then choose(r.key) end end)
        r.icon=r:CreateTexture(nil,"OVERLAY")
        r.icon:SetPoint("LEFT",4,0);r.icon:SetSize(18,18)
        r.name=text(r,28,0,205,24)
        r.name:SetWordWrap(false)
        r.kind=text(r,235,0,111,24)
        r.kind:SetJustifyH("RIGHT")
        p.rows[i]=r
    end
    p.prev=button(p,14,374,48,24,"<",function()scroll(-pageSize)end)
    p.page=text(p,68,374,240,24)
    p.page:SetJustifyH("CENTER")
    p.next=button(p,318,374,48,24,">",function()scroll(pageSize)end)
    p.selected=text(p,14,402,352,22,"GameFontHighlight")
    p.selected:SetWordWrap(false)
    p.detail=text(p,14,426,352,39)
    p.corner=button(p,14,431,174,26,"",function()H:Action("corner")end)
    p.flow=button(p,192,431,174,26,"",function()H:Action("flow")end)
    p.conflict=text(p,14,464,352,22)
    p.conflict:SetWordWrap(false)
    p.lock=button(p,14,492,84,26,"",function()H:Action("lock")end)
    p.all=button(p,103,492,88,26,"",function()H:Action("all")end)
    p.toggle=button(p,196,492,170,26,"",function()
        local m=H.items[H.selected]
        if m.uid or m.bigwigs then H:Action("home")
        elseif not m.elv and not m.barGroup then H:Action("toggle") end
    end)
    p.snap=button(p,14,525,84,26,"",function()H:Action("snap")end)
    p.undo=button(p,103,525,88,26,"Undo",function()H:Action("undo")end)
    p.legacy=button(p,196,525,170,26,"Legacy tools",function()
        if ReboundBars then H:Action("stock");return end
        if #H.history>0 and not H.confirmLegacy then
            H.confirmLegacy=true;p.legacy:SetText("Discard & switch");return
        end
        H:Close();ReboundLayout:Toggle()
    end)
    p.note=text(p,14,553,352,32)
    p.note:SetText("Shift + drag moves unlocked auras of the same type.\nSeparate keeps locked items and other addons fixed.")
    button(p,14,590,148,30,"Cancel",function()H:Close()end)
    tint(button(p,168,590,198,30,"Apply & close",function()H:Commit()end),true)
    p:Hide()
end
local corners={TOPLEFT="Top left",TOPRIGHT="Top right",BOTTOMLEFT="Bottom left",BOTTOMRIGHT="Bottom right"}
local function directions(c)
    local across=c.corner:find("RIGHT") and "Left" or "Right"
    local vertical=c.corner:find("TOP") and "Down" or "Up"
    if c.flow=="Across" then return across,vertical end
    return vertical,across
end
local function extra(f,k,m,c)
    f:ClearAllPoints()
    f:SetSize(c.w,c.h)
    f:SetPoint("CENTER",UIParent,"CENTER",c.x,c.y)
    if not f.icon then
        f.icon=f:CreateTexture(nil,"ARTWORK")
        f.icon:SetAllPoints()
        f.caption=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        f.caption:SetPoint("CENTER")
        f.caption:SetWordWrap(false)
        f:SetBackdrop({bgFile="Interface/Buttons/WHITE8X8"})
        f:SetScript("OnEnter",function()
            local info=H.items and H.items[k]
            if not info or not GameTooltip then return end
            GameTooltip:SetOwner(f,"ANCHOR_RIGHT")
            GameTooltip:SetText(info.label)
            GameTooltip:AddLine(info.kind or (info.elv and "ElvUI" or "Encounter tools"),.38,.89,.8)
            if type(info.spell)=="number" then GameTooltip:AddLine("Spell ID "..info.spell) end
            GameTooltip:Show()
        end)
        f:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
    end
    local portrait=m.uid and not m.bar
    if portrait then f.icon:SetTexture(m.icon or "Interface/Icons/INV_Misc_QuestionMark") end
    f.icon:SetShown(not not portrait)
    f.caption:SetWidth(max(1,c.w-4))
    local title=m.label
    if m.barGroup then
        title=title..(c.barHidden and " [Hidden] " or "  ")..c.cols.." x "..math.ceil(c.count/c.cols)
        f.cells=f.cells or {}
        local step=c.w/c.cols
        for i=1,m.capacity do
            local cell=f.cells[i]
            if not cell then
                cell=f:CreateTexture(nil,"BORDER")
                cell:SetColorTexture(.05,.10,.13,.7)
                f.cells[i]=cell
            end
            cell:SetShown(i<=c.count)
            if i<=c.count then
                local gap=c.spacing
                cell:SetSize(step-gap,step-gap);cell:ClearAllPoints()
                cell:SetPoint("TOPLEFT",(i-1)%c.cols*step+gap/2,-math.floor((i-1)/c.cols)*step-gap/2)
            end
        end
    end
    f.caption:SetText(portrait and "" or title)
    if c.corner then
        local first,nextDir=directions(c)
        f.caption:SetText(m.label.."  /  "..first..(k=="internalCD" and c.flow=="Vertical" and "" or " then "..nextDir))
    end
    if m.elv then f:SetBackdropColor(.18,.23,.33,.83)
    elseif m.uid then f:SetBackdropColor(.19,.39,.38,.92)
    else f:SetBackdropColor(.13,.22,.29,.93) end
end
function H:RenderMap()
    local p=self.mapPanel
    self.confirmLegacy=nil
    p.legacy:SetText(ReboundBars and (self.draft.player.hideStock and "Blizzard: replace" or "Blizzard: keep") or "Legacy tools")
    local boxes,hits,count=self:Collisions()
    self.reserved=self.reserved or {}
    for _,f in pairs(self.reserved) do f:Hide() end
    for _,r in ipairs(boxes) do
        if r.external then
            local f=self.reserved[r.key]
            if not f then
                f=CreateFrame("Frame",nil,self.canvas)
                self.reserved[r.key]=f
                f:SetBackdrop({edgeFile="Interface/Buttons/WHITE8X8",edgeSize=1})
                f.label=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
                f.label:SetPoint("TOP",0,-3)
            end
            f:SetBackdropBorderColor(.65,.56,.34,.75)
            f.label:SetText(r.external.."  /  Fixed")
            f:SetSize(r.w,r.h);f:ClearAllPoints()
            f:SetPoint("CENTER",UIParent,"CENTER",r.x,r.y);f:Show()
        end
    end
    self.hits=hits
    self.overlaps=count
    local key=self.selected
    local m,c=self.items[key],self.draft[key]
    local filtered,all={},true
    if self.focusRow and self.filter~="All" and category(m)~=self.filter then self.filter="All" end
    for _,k in ipairs(self.keys) do
        local info,v=self.items[k],self.draft[k]
        if not v.locked then all=false end
        local active=self:InScene(k)
        if not self:Replaced(k) and (self.filter=="All" or category(info)==self.filter) then
            filtered[#filtered+1]=k
            if self.focusRow and k==key and (#filtered<=self.offset or #filtered>self.offset+pageSize) then
                self.offset=floor((#filtered-1)/pageSize)*pageSize
            end
        end
        local f=self.handles[k]
        if active or v.barHidden or (k==key and not v.enabled) then
            f=f or p.handle(k)
            self.handles[k]=f
            if info.native then self:Preview(f,k,v,self.editId) else extra(f,k,info,v) end
            if hits[k] then f.ring:SetBackdropBorderColor(1,.19,.16,1)
            elseif key==k then f.ring:SetBackdropBorderColor(.22,1,.8,1)
            elseif v.locked then f.ring:SetBackdropBorderColor(.97,.74,.37,.9)
            else f.ring:SetBackdropBorderColor(.53,.76,.86,.55) end
            f:Show()
        elseif f then f:Hide() end
    end
    self.focusRow=nil
    if self.handles[key] then self.handles[key]:Raise() end
    self.filtered=filtered
    self.offset=min(self.offset,max(0,#filtered-pageSize))
    p.scene:SetText(self.scene)
    p.hits:SetText(count>0 and ("|cffff7166"..count.." overlaps  >|r") or "No overlaps")
    p.hits:SetEnabled(count>0)
    p.fix:SetEnabled(count>0)
    for name,b in pairs(p.tabs) do p.tint(b,name==self.filter) end
    for i,r in ipairs(p.rows) do
        local k=filtered[i+self.offset]
        r.key=k
        r:SetShown(k~=nil)
        if k then
            local info,v=self.items[k],self.draft[k]
            p.tint(r,k==key)
            r.icon:SetShown(not not info.icon)
            if info.icon then r.icon:SetTexture(info.icon) end
            local prefix=(hits[k] and "|cffff7166! |r" or "")..(v.locked and "|cffffcb70* |r" or "")
            r.name:SetText(prefix..info.label)
            r.kind:SetText(not v.enabled and "Off" or not self:InScene(k) and "Inactive" or
                info.kind or (info.bigwigs and "BigWigs" or info.elv and "ElvUI" or info.tool and v.size.."%" or "Frame"))
        end
    end
    p.prev:SetEnabled(self.offset>0)
    p.next:SetEnabled(self.offset+pageSize<#filtered)
    p.page:SetText(("%s  /  %d - %d of %d"):format(self.specName,#filtered>0 and self.offset+1 or 0,
        min(#filtered,self.offset+pageSize),#filtered))
    p.selected:SetText(m.label.."   |cff92b4c2"..floor(c.w).." x "..floor(c.h).."   X "..floor(c.x).."  Y "..floor(c.y).."|r")
    local hint=m.uid and ((m.live and "Rebound WA" or "Template only - requires Rebound WA")..
        "  /  "..m.kind..(type(m.spell)=="number" and "  /  "..m.spell or "")) or
        m.bigwigs and "Drag to move this BigWigs stack for the current spec." or
        m.elv and "Moving changes the shared ElvUI profile on Apply." or
        m.barGroup and (c.enabled and "Drag to move. Wheel changes size." or "Preview only. Enable bars from /rb.") or
        m.tool and "Wheel changes size. Drag to pin the position." or
        "Use Frame settings to edit appearance and size."
    if not self:InScene(key) and c.enabled then hint=hint.."\nHidden in this scene or replaced by Resource." end
    p.detail:SetText(hint)
    p.detail:SetShown(not c.corner)
    p.corner:SetShown(not not c.corner);p.flow:SetShown(not not c.corner)
    if c.corner then
        p.corner:SetText("Start: "..corners[c.corner])
        p.flow:SetText("Grow: "..directions(c))
        p.corner:SetEnabled(not c.locked);p.flow:SetEnabled(not c.locked)
    end
    p.conflict:SetText(hits[key] and "|cffff8276Overlaps  /  "..self.items[hits[key]].label.."|r" or
        (c.locked and "|cffffcb70Locked|r" or "Unlocked"))
    p.lock:SetText(c.locked and "Unlock" or "Lock")
    p.all:SetText(all and "Unlock all" or "Lock all")
    p.toggle:SetText(m.bigwigs and "Reset BigWigs position" or m.uid and "Reset aura position" or m.elv and "Shared profile" or m.barGroup and "Managed by /rb" or c.enabled and "In game: ON" or "Enable in game")
    p.toggle:SetEnabled(not c.locked and not m.elv and not m.barGroup)
    p.snap:SetText(self.snap and "Grid: 8" or "Grid: 1")
    p.undo:SetEnabled(#self.history>0)
end
function H:MapMode(on)
    if self.drag then return end
    if not on and self.locker then self.inspector:Hide();self.locker:Hide();self.panel:Show() end
    if on then
        self:InitMap()
        if not self.draft[self.selected].enabled then
            for _,k in ipairs(self.keys) do
                if self.items[k].uid and self:InScene(k) then self.selected=k;self.focusRow=true;break end
            end
        end
    end
    self.mapping=on
    self.mapPanel:SetShown(on)
    self:MapMask(on)
    if not on then
        for k,f in pairs(self.handles) do if not self.types[k] then f:Hide() end end
        for _,f in pairs(self.reserved or {}) do f:Hide() end
        if not self.types[self.selected] then self.selected="resource" end
    end
    self:Refresh()
end
function H:EndMap()
    for _,f in pairs(self.reserved or {}) do f:Hide() end
    self:MapMask(false)
    self.mapPanel:Hide()
    self.items,self.keys,self.mapping,self.watchRegion=nil,nil,nil,nil
    if GameTooltip then GameTooltip:Hide() end
end
