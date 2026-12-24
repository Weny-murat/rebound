-- Rebound's optional, per-specialization frames. The editor owns no secure buttons.
local H = {}
ReboundHUD = H
local floor, min, max = math.floor, math.min, math.max
local white = "Interface/Buttons/WHITE8X8"
local textures = {Flat=white, Classic="Interface/TargetingFrame/UI-StatusBar"}
local fonts = {Arial="Fonts/ARIALN.TTF",Friz="Fonts/FRIZQT__.TTF"}
local original = {
    Mint={.36,.69,.60}, Sky={.36,.59,.77}, Gold={.85,.69,.41},
    Violet={.61,.52,.76}, Rose={.78,.44,.48}, Grey={.55,.62,.67},
}
local soft = {
    Mint={.34,.55,.50}, Sky={.35,.50,.63}, Gold={.76,.62,.40},
    Violet={.53,.46,.63}, Rose={.64,.39,.41}, Grey={.47,.54,.58},
}
-- Keep Demon Hunter violet distinct from Warlock blue and Paladin rose.
local classFills = {
    DEATHKNIGHT={.55,.25,.30}, DEMONHUNTER={.44,.25,.62},
    DRUID={.59,.39,.24}, HUNTER={.43,.54,.31},
    MAGE={.29,.51,.59}, MONK={.24,.53,.43},
    PALADIN={.58,.39,.48}, PRIEST={.55,.56,.58},
    ROGUE={.58,.53,.29}, SHAMAN={.25,.39,.58},
    WARLOCK={.36,.41,.60}, WARRIOR={.53,.44,.34},
}
local colors=soft
H.colors=colors
function H:SetMatteFrames(enabled)
    colors=enabled and soft or original
    self.colors=colors
end
function H:MatteClass(token)
    if colors==soft then return classFills[token] end
end
H.order = {"resource","player","target","focus","pet","targettarget","boss","party","raid"}
H.types = {
    resource={label="Resource", w=240,h=16,x=0,y=-92},
    player={label="Player",w=200,h=40,x=-238,y=-126},
    target={label="Target",w=200,h=40,x=238,y=-126},
    focus={label="Focus",w=160,h=32,x=218,y=-48},
    pet={label="Pet",w=110,h=26,x=-193,y=-168},
    targettarget={label="Target of target",w=110,h=26,x=193,y=-168},
    boss={label="Boss",w=156,h=32,x=430,y=65,count=MAX_BOSS_FRAMES or 5},
    party={label="Party",w=148,h=36,x=-439,y=58,count=5},
    raid={label="Raid",w=86,h=32,x=-350,y=100,count=40,columns=5},
}
function H:Spec()
    local i=GetSpecialization()
    return i and GetSpecializationInfo(i)
end
function H:Default(key)
    local t=self.types[key]
    return {w=t.w,h=t.h,x=t.x,y=t.y,enabled=false,locked=false,opacity=100,
        color=key=="resource" and "Mint" or "Class",texture="Flat",border=1,bg=80,
        font=t.w<130 and 11 or 13,portrait=false,power=3,text=t.w<130 and "Percent" or "Both",
        name=true,gap=3,number=true,segments=true,threshold=100,source="Auto",alignment="Left",
        typeface="Default",hideStock=true,stockChoice=false}
end
function H:Profile(id)
    local saved=ReboundLayoutDB and ReboundLayoutDB[id]
    local result={}
    for _,key in ipairs(self.order) do
        local cfg=self:Default(key)
        local values=saved and saved.hud and saved.hud[key]
        if values then
            for k,v in pairs(cfg) do
                if type(values[k])==type(v) then cfg[k]=values[k] end
            end
        end
        -- 0.65.0 wrote hideStock=false even for an untouched default.
        -- Only replace matching units. Remember explicit Keep from now on.
        if key=="player" and not cfg.stockChoice then cfg.hideStock=true end
        self:Fit(key,cfg)
        result[key]=cfg
    end
    return result
end
-- Cap the whole grid on a smaller display, without writing back on login.
function H:Fit(key,c)
    local cols=self.types[key].columns or 1
    local rows=math.ceil((self.types[key].count or 1)/cols)
    local resource=key=="resource"
    c.w=max(resource and 60 or 68,min(c.w,480,floor(UIParent:GetWidth()/cols)-4))
    c.h=max(resource and 8 or 20,min(c.h,100,floor(UIParent:GetHeight()/rows)-4))
    c.border=max(0,min(3,c.border))
    if not resource then c.power=max(0,min(c.power,10,c.h-2*c.border-9)) end
    c.x,c.y=self:Bounds(key,c)
    if key=="target" then c.y=min(c.y,(UIParent:GetHeight()-c.h)/2-H.debuffHeight-2) end
end
function H:Store(id,profile)
    ReboundLayoutDB=ReboundLayoutDB or {}
    ReboundLayoutDB[id]=ReboundLayoutDB[id] or {}
    ReboundLayoutDB[id].hud=profile
end
-- Positions are offsets from the screen centre, including for the entire raid grid.
function H:Bounds(key,c)
    local t=self.types[key]
    local cols=t.columns or 1
    local rows=math.ceil((t.count or 1)/cols)
    local w,h=cols*(c.w+4)-4,rows*(c.h+4)-4
    local dx=max(0,floor((UIParent:GetWidth()-w)/2)-2)
    local dy=max(0,floor((UIParent:GetHeight()-h)/2)-2)
    return min(dx,max(-dx,c.x)),min(dy,max(-dy,c.y)),w,h
end
local function anchor(f,x,y,w,h)
    f:ClearAllPoints()
    f:SetSize(w,h)
    f:SetPoint("CENTER",UIParent,"CENTER",x,y)
end
local function rect(parent,layer)
    local r=parent:CreateTexture(nil,layer)
    r:SetTexture(white)
    return r
end
local function label(parent)
    local t=parent:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    t:SetWordWrap(false)
    t:SetShadowColor(0,0,0,1)
    t:SetShadowOffset(1,-1)
    return t
end
local function box(f,c)
    f:SetAlpha(c.opacity/100)
    f:SetBackdrop({bgFile=white,edgeFile=c.border>0 and white or nil,edgeSize=max(1,c.border)})
    f:SetBackdropColor(.115,.145,.17,c.bg/100)
    f:SetBackdropBorderColor(.012,.02,.029,1)
end
local function short(v)
    if v>=1000000 then return ("%.1fm"):format(v/1000000) end
    if v>=1000 then return ("%.0fk"):format(v/1000) end
    return tostring(v)
end
local function healthValue(c,hp,total)
    local pct=("%d%%"):format(floor(hp*100/total+.5))
    if c.text=="Both" then return short(hp).."   "..pct end
    if c.text=="Percent" then return pct end
    if c.text=="Health" then return short(hp) end
    if c.text=="Missing" then return hp<total and "-"..short(total-hp) or "" end
    return ""
end
local function unitToken(key,i)
    if key=="party" then return i==1 and "player" or "party"..(i-1) end
    if key=="raid" or key=="boss" then return key..i end
    return key
end
local function visibility(key,unit)
    local cond=key=="party" and ",group:party,nogroup:raid" or key=="raid" and ",group:raid" or ""
    return "[petbattle] hide; [@"..unit..",exists"..cond.."] show; hide"
end
local function makeUnit(parent,key,i,preview)
    local unit=unitToken(key,i)
    local f
    if preview then f=CreateFrame("Frame",nil,parent)
    else
        f=CreateFrame("Button","ReboundUnit_"..key..i,parent,"SecureUnitButtonTemplate")
        f:Hide()
        f:SetAttribute("unit",unit)
        f:SetAttribute("type1","target")
        f:SetAttribute("type2","focus")
        f:RegisterForClicks("AnyUp")
        f:SetScript("OnEnter",function(self)
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:SetUnit(unit)
        end)
        f:SetScript("OnLeave",function() GameTooltip:Hide() end)
    end
    f.token=unit
    f.health=rect(f,"ARTWORK")
    f.power=rect(f,"ARTWORK")
    f.face=f:CreateTexture(nil,"ARTWORK")
    f.title=label(f)
    f.value=label(f)
    return f
end
-- Reserve one row above the health bar. Build children during layout so
-- target changes in combat only update ordinary textures and labels.
H.debuffHeight=20
local function layoutDebuffs(f,c,sample)
    f.debuffs=f.debuffs or {}
    f.limit=min(8,floor((c.w+3)/21))
    for i=1,8 do
        local cell=f.debuffs[i]
        if not cell then
            cell=CreateFrame("Frame",nil,f)
            f.debuffs[i]=cell
            cell:SetSize(18,18)
            cell:SetPoint("BOTTOMLEFT",f,"TOPLEFT",(i-1)*21,2)
            cell.icon=rect(cell,"ARTWORK")
            cell.icon:SetAllPoints()
            if cell.icon.SetTexCoord then cell.icon:SetTexCoord(.08,.92,.08,.92) end
            cell.time=label(cell);cell.count=label(cell)
            cell.time:SetFont(STANDARD_TEXT_FONT,10,"OUTLINE")
            cell.count:SetFont(STANDARD_TEXT_FONT,9,"OUTLINE")
            cell.time:SetPoint("BOTTOM",0,0);cell.count:SetPoint("TOPRIGHT",0,0)
        end
        cell:SetShown(sample and i<=f.limit or false)
        if sample then
            cell.icon:SetTexture("Interface/Icons/Spell_Shadow_ShadowWordPain")
            cell.icon:SetVertexColor(.56,.64,.66)
            cell.time:SetText(10+i)
        end
    end
    f.dirtyAuras=true
end
local function paintDebuffs(f,now)
    if f.dirtyAuras then
        f.dirtyAuras=nil
        local n,others=0,{}
        local function add(icon,count,expires)
            if n>=f.limit then return end
            n=n+1
            local cell=f.debuffs[n]
            cell.icon:SetTexture(icon)
            cell.count:SetText(count and count>1 and count or "")
            cell.expires=expires or 0
            cell.lastTime=nil
            cell:Show()
        end
        if UnitDebuff and UnitGUID("target") and not UnitIsDeadOrGhost("target") then
            for i=1,40 do
                local name,_,icon,count,_,_,expires,caster=UnitDebuff("target",i)
                if not name then break end
                if caster=="player" or caster=="pet" or caster=="vehicle" then
                    add(icon,count,expires)
                elseif #others<f.limit then
                    others[#others+1]={icon,count,expires}
                end
                if n==f.limit then break end
            end
        end
        for _,v in ipairs(others) do add(v[1],v[2],v[3]) end
        for i=n+1,8 do f.debuffs[i]:Hide() end
        f.used=n
    end
    for i=1,f.used or 0 do
        local cell=f.debuffs[i]
        local left=cell.expires-now
        if cell.expires>0 and left<=0 then cell:Hide()
        else
            local t=cell.expires==0 and "" or left>=60 and math.ceil(left/60).."m" or math.ceil(left)
            if cell.lastTime~=t then cell.time:SetText(t);cell.lastTime=t end
        end
    end
end
local function layoutUnit(f,c)
    box(f,c)
    f:SetSize(c.w,c.h)
    local edge=c.border
    local portrait=c.portrait and min(c.h-2*edge,floor(c.w*.28)) or 0
    local left=portrait+edge
    f.inner=c.w-left-edge
    f.face:SetPoint("LEFT",edge,0)
    f.face:SetSize(max(1,portrait),max(1,portrait))
    f.face:SetShown(c.portrait)
    f.health:SetTexture(textures[c.texture])
    f.health:SetPoint("TOPLEFT",left,-edge)
    f.health:SetHeight(c.h-edge*2-c.power)
    f.power:SetPoint("BOTTOMLEFT",left,edge)
    f.power:SetHeight(max(1,c.power))
    local lines=c.name and c.text~="Off" and c.h-c.power-2*edge>=2*c.font+2
    local font=min(c.font,c.h-2*edge-c.power-1)
    local align=c.alignment:upper()
    for _,t in ipairs({f.title,f.value}) do
        t:ClearAllPoints()
        t:SetFont(fonts[c.typeface] or STANDARD_TEXT_FONT,font,"OUTLINE")
        t:SetJustifyH(align)
        t:SetWidth(f.inner-8)
    end
    f.title:SetPoint("LEFT",left+4,c.power/2+(lines and font*.54 or 0))
    f.value:SetPoint("LEFT",left+4,c.power/2-(lines and font*.54 or 0))
    f.title:SetShown(c.name)
    f.value:SetShown(c.text~="Off")
    f.lines=lines
    f.guid=nil
    f.last=nil
end
local function fill(r,width,amount)
    r:SetShown(amount>0)
    if amount>0 then r:SetWidth(max(.1,width*min(1,amount))) end
end
local function paintUnit(f,c,sample)
    local u=f.token
    local total=sample and 2400000 or max(1,UnitHealthMax(u))
    local hp=sample and 1789000 or UnitHealth(u)
    local name=sample or UnitName(u) or ""
    local guid=sample or UnitGUID(u)
    local kind=sample and 0 or UnitPowerType(u)
    -- A standalone primary resource replaces the player's thin power strip.
    -- Keep secondary resources (e.g. shards + mana) and pet power distinct.
    local strip=c.power
    if f.playerFrame and strip>0 then
        local profile=sample and H.draft or H.active
        local resource=profile and profile.resource
        local primary=UnitPowerType("player")
        if resource and resource.enabled and H:PowerKind(resource,sample and H.editId or H.id)==primary
          and (sample or UnitPowerMax("player",primary)>0) then strip=0 end
    end
    local power=sample and 62 or UnitPower(u)
    local cap=sample and 100 or max(1,UnitPowerMax(u))
    local state=not sample and (not UnitIsConnected(u) and "Offline" or UnitIsDeadOrGhost(u) and "Dead")
    local hostile=not sample and UnitCanAttack("player",u)
    -- Reuse the last set of values. In a full raid most buttons stay unchanged.
    if not sample then
        local last=f.last
        if last and last.palette==colors and f.guid==guid and last.hp==hp and last.total==total and last.name==name
          and last.kind==kind and last.power==power and last.cap==cap
          and last.state==state and last.hostile==hostile and last.strip==strip then return end
        last=last or {}
        last.palette=colors
        last.hp,last.total,last.name,last.kind=hp,total,name,kind
        last.power,last.cap,last.state,last.hostile,last.strip=power,cap,state,hostile,strip
        f.last=last
    end
    local _,class=UnitClass(sample and "player" or u)
    local classColor=class and RAID_CLASS_COLORS[class]
    if c.color=="Class" and classColor and (sample or UnitIsPlayer(u)) then
        local tint=H:MatteClass(class)
        if tint then f.health:SetVertexColor(unpack(tint))
        else f.health:SetVertexColor(.12+classColor.r*.51,.14+classColor.g*.51,.15+classColor.b*.51) end
    else
        local col=colors[c.color] or (hostile and colors.Rose or colors.Mint)
        f.health:SetVertexColor(col[1]*.75,col[2]*.75,col[3]*.75)
    end
    fill(f.health,f.inner,hp/total)
    if f.playerFrame then f.health:SetHeight(c.h-2*c.border-strip) end
    if strip>0 then
        local p=PowerBarColor[kind] or PowerBarColor.MANA
        if colors==soft then f.power:SetVertexColor(.20+p.r*.39,.24+p.g*.39,.27+p.b*.39)
        else f.power:SetVertexColor(.15+p.r*.59,.16+p.g*.59,.17+p.b*.59) end
        fill(f.power,f.inner,power/cap)
    else f.power:Hide() end
    if c.portrait and guid~=f.guid then SetPortraitTexture(f.face,sample and "player" or u) end
    f.guid=guid
    local text=c.text=="Power" and short(power).." / "..short(cap) or healthValue(c,hp,total)
    f.value:SetText(state or text)
    if c.name and not f.lines and c.text~="Off" then
        f.value:SetJustifyH("RIGHT")
        f.title:SetJustifyH("LEFT")
        if not state and f.value:GetStringWidth()>f.inner*.65 then
            if c.text=="Both" then f.value:SetText(("%d%%"):format(floor(hp*100/total+.5)))
            elseif c.text=="Power" then f.value:SetText(short(power)) end
        end
        f.title:SetWidth(max(1,f.inner-14-f.value:GetStringWidth()))
    end
    f.title:SetText(name)
end

-- Legion class points use a different power ID from the mana/energy bar.
local points={[4]=true,[7]=true,[9]=true,[12]=true,[16]=true}
local secondary={[103]=4,[259]=4,[260]=4,[261]=4,[70]=9,[269]=12,
    [265]=7,[266]=7,[267]=7,[62]=16,[250]=5,[251]=5,[252]=5}
function H:PowerKind(c,id)
    if c.source=="Mana" then return 0 end
    if c.source=="Auto" then
        local power=secondary[id]
        if power and (power==5 or UnitPowerMax("player",power)>0) then return power end
    end
    return UnitPowerType("player")
end
local function resourceValue(kind,id)
    if kind==5 then
        local ready=0
        for i=1,6 do
            local _,_,up=GetRuneCooldown(i)
            if up then ready=ready+1 end
        end
        return ready,6
    end
    if kind==7 and id==267 then
        local full=UnitPowerMax("player",7,true)
        if full>5 then return UnitPower("player",7,true)*5/full,5 end
    end
    return UnitPower("player",kind),UnitPowerMax("player",kind)
end
local function makeResource(parent)
    local f=CreateFrame("Frame",nil,parent)
    f.parts,f.slots={},{}
    for i=1,10 do
        f.parts[i]=rect(f,"ARTWORK")
        f.slots[i]=rect(f,"BORDER")
        f.slots[i]:SetVertexColor(.7,.8,.95,.16)
    end
    f.value=label(f)
    f.value:SetPoint("CENTER")
    return f
end
local function layoutResource(f,c)
    box(f,c)
    f:SetSize(c.w,c.h)
    f.value:SetFont(fonts[c.typeface] or STANDARD_TEXT_FONT,min(c.font,c.h-2),"OUTLINE")
    f.value:SetShown(c.number)
    f.layout=nil
end
local function paintResource(f,c,id,preview)
    local kind=H:PowerKind(c,id)
    local cur,cap=resourceValue(kind,id)
    if preview then
        cap=cap>0 and cap or 100
        cur=kind==7 and id==267 and 3.5 or floor(cap*.7)
    end
    f:SetShown(cap>0)
    if cap<=0 then return end
    local n=(kind==5 or (c.segments and points[kind])) and min(cap,10) or 1
    local gap=min(c.gap,max(0,floor((c.w-2*c.border)/n)-2))
    local width=(c.w-2*c.border-(n-1)*gap)/n
    local color=c.threshold>0 and cur*100>=cap*c.threshold and colors.Gold or colors[c.color]
    if f.layout~=n then
        for i,p in ipairs(f.parts) do
            p:Hide()
            local slot=f.slots[i]
            slot:SetShown(n>1 and i<=n)
            if i<=n then
                p:ClearAllPoints()
                p:SetPoint("LEFT",c.border+(width+gap)*(i-1),0)
                p:SetHeight(c.h-2*c.border)
                p:SetTexture(textures[c.texture])
                slot:ClearAllPoints()
                slot:SetPoint("LEFT",c.border+(width+gap)*(i-1),0)
                slot:SetSize(width,c.h-2*c.border)
            end
        end
        f.layout=n
    end
    for i=1,n do
        local ratio=cur*n/cap-i+1
        if kind==5 and not preview then
            local start,duration,ready=GetRuneCooldown(i)
            ratio=ready and 1 or (duration and duration>0 and (GetTime()-start)/duration or 0)
        end
        f.parts[i]:SetVertexColor(unpack(color))
        fill(f.parts[i],width,ratio)
    end
    if c.number then
        f.value:SetText(kind==7 and id==267 and ("%.1f / 5"):format(cur) or short(cur).." / "..short(cap))
    end
    f.kind=kind
end

-- Only mask matching resource art at runtime. Never edit another addon's profile.
function H:StripPower(profile)
    local c=profile.player
    if ReboundBars and c.enabled and c.power>0 then return UnitPowerType("player") end
end
function H:ResourceMatch(d,k,strip,cast)
    return (k==5 and d.kind=="rune") or (cast and d.kind=="channel") or
        ((d.kind=="power" or d.kind=="resource") and d.powerType~=nil
            and (d.powerType==k or d.powerType==strip))
end
function H:LiveBars()
    local f=self.frames.resource
    local k=self.active.resource.enabled and f and f:IsShown() and f.kind or nil
    return k,self:StripPower(self.active),ReboundTrackers and ReboundLayout:Enabled("playerCast")
end
local masked,guarded={},{}
-- WA can reset alpha when a trigger activates or the region is redrawn.
-- Intercept only writes to the matched Rebound region while we own it.
local function keepMasked(r,alpha)
    if masked[r]~=nil and alpha~=0 and r:GetAlpha()~=0 then
        masked[r]=r:GetAlpha()
        r:SetAlpha(0)
    end
end
local function maskResources(id)
    local wanted={}
    local function mark(r)
        if r and r.SetAlpha and r.GetAlpha then wanted[r]=true end
    end
    -- Standalone previews use the same power/interrupt ownership as combat.
    if ReboundBars or not (WeakAuras and WeakAuras.IsOptionsOpen and WeakAuras.IsOptionsOpen()) then
        local k,strip,cast=H:LiveBars()
        local defs=ReboundAuraPackages and ReboundAuraPackages[id]
        if defs and WeakAuras and WeakAuras.GetRegion and WeakAuras.GetData then
            for _,d in ipairs(defs.trackers) do
                if H:ResourceMatch(d,k,strip,cast) then
                    local data=WeakAuras.GetData(d.id)
                    if data and data.uid==d.uid and data.parent==defs.group.id
                      and data.reboundAura and data.reboundAura.owner=="Rebound" then
                        local r=WeakAuras.GetRegion(d.id)
                        mark(r)
                        if wanted[r] and hooksecurefunc and not guarded[r] then
                            hooksecurefunc(r,"SetAlpha",keepMasked)
                            guarded[r]=true
                        end
                    end
                end
            end
        end
        if points[k] or k==5 then
            local function classArt(frame)
                if not frame then return end
                local bar=frame[k==5 and "Runes" or "ClassPower"]
                if not bar then return end
                if bar.SetAlpha then mark(bar)
                else for _,p in ipairs(bar) do mark(p) end end
            end
            if not ReboundBars then classArt(ElvUF_Player) end
            if NDui then classArt(oUF_Player) end
        end
    end
    for r,alpha in pairs(masked) do
        if not wanted[r] then
            masked[r]=nil
            if r:GetAlpha()==0 then r:SetAlpha(alpha) end
        end
    end
    for r in pairs(wanted) do
        if masked[r]==nil then masked[r]=r:GetAlpha() end
        if r:GetAlpha()~=0 then r:SetAlpha(0) end
    end
end

-- The preview and live frames use the same renderer and different frame trees.
local function layoutGroup(root,key,c,preview)
    local t=H.types[key]
    local x,y,w,h=H:Bounds(key,c)
    anchor(root,x,y,w,h)
    local cols=t.columns or 1
    root.units=root.units or {}
    for i=1,t.count or 1 do
        local f=root.units[i] or makeUnit(root,key,i,preview)
        root.units[i]=f
        f.playerFrame=key=='player'
        layoutUnit(f,c)
        if key=="target" then layoutDebuffs(f,c,preview) end
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT",root,"TOPLEFT",((i-1)%cols)*(c.w+4),-floor((i-1)/cols)*(c.h+4))
        if preview then
            paintUnit(f,c,t.count and (t.label.." "..i) or t.label)
        elseif not f.registered then
            RegisterStateDriver(f,"visibility",visibility(key,f.token))
            f.registered=true
        end
    end
end
function H:Preview(frame,key,c,id)
    local x,y,w,h=self:Bounds(key,c)
    if key=="resource" then
        frame.bar=frame.bar or makeResource(frame)
        frame.bar:SetAllPoints()
        anchor(frame,x,y,w,h)
        layoutResource(frame.bar,c)
        paintResource(frame.bar,c,id,true)
    else
        layoutGroup(frame,key,c,true)
    end
end
H.frames={}
local watcher=CreateFrame("Frame")
local elapsed,check=0,0
local function update(_,dt)
    elapsed=elapsed+dt
    check=check+dt
    if elapsed<.08 then
        local r=H.frames.resource
        if r and H.active.resource.enabled and r.kind==5 then paintResource(r,H.active.resource,H.id,false) end
        return
    end
    elapsed=0
    local profile=H.active
    for key,root in pairs(H.frames) do
        local cfg=profile[key]
        if cfg.enabled then
            if key=="resource" then
                paintResource(root,cfg,H.id,false)
            else
                for _,f in ipairs(root.units) do
                    if f:IsVisible() then
                        paintUnit(f,cfg)
                        if key=="target" then paintDebuffs(f,GetTime()) end
                    end
                end
            end
        end
    end
    if check>=.5 then maskResources(H.id);check=0 end
end
function H:Apply(candidate)
    if InCombatLockdown() then self.pending=true;return end
    local id=self:Spec()
    if not id then return end
    self.pending=nil
    self.id=id
    self.active=candidate or self:Profile(id)
    local any=false
    for _,key in ipairs(self.order) do
        local c=self.active[key]
        local root=self.frames[key]
        if c.enabled then
            any=true
            if not root then
                root=key=="resource" and makeResource(UIParent) or CreateFrame("Frame",nil,UIParent)
                root:SetFrameStrata("MEDIUM")
                self.frames[key]=root
            end
            if key=="resource" then
                local x,y=self:Bounds(key,c)
                anchor(root,x,y,c.w,c.h)
                layoutResource(root,c)
            else
                layoutGroup(root,key,c,false)
            end
            root:Show()
        elseif root then root:Hide() end
    end
    watcher:SetScript("OnUpdate",any and update or nil)
    if any then update(nil,1) else maskResources(id) end
    if ReboundTrackers then ReboundTrackers:Refresh() end
    if not candidate and ReboundBars and ReboundAuraTemplates then ReboundAuraTemplates:SyncHud(nil) end
end
for _,event in ipairs({"PLAYER_ENTERING_WORLD","PLAYER_REGEN_ENABLED","PLAYER_REGEN_DISABLED",
    "PLAYER_SPECIALIZATION_CHANGED","UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED","ENCOUNTER_START"}) do
    watcher:RegisterEvent(event)
end
watcher:RegisterEvent("PLAYER_TARGET_CHANGED")
watcher:RegisterEvent("UNIT_AURA")
function H:Event(event,unit)
    if event=="UNIT_AURA" or event=="PLAYER_TARGET_CHANGED" then
        if event=="UNIT_AURA" and unit~="target" then return end
        local f=self.frames.target and self.frames.target.units[1]
        if f then
            f.dirtyAuras=true
            if event=="PLAYER_TARGET_CHANGED" then
                for _,cell in ipairs(f.debuffs) do cell:Hide() end
            end
        end
        return
    end
    if event=="PLAYER_SPECIALIZATION_CHANGED" and unit and unit~="player" then return end
    if event=="PLAYER_REGEN_ENABLED" then
        if self.pending then self:Apply() end
        return
    end
    if self.draft and (event~="PLAYER_SPECIALIZATION_CHANGED" or self:Spec()~=self.editId) then
        self:Close()
        print("Rebound: Edit Mode closed. Unsaved changes discarded.")
    end
    if event~="PLAYER_REGEN_DISABLED" and event~="ENCOUNTER_START" then self:Apply() end
end
watcher:SetScript("OnEvent",function(_,...) H:Event(...) end)
