-- A layout is a small, versioned data format. Imported text never runs as Lua.
local P,H={},ReboundHUD
ReboundProfiles=P
local limits={x=12000,y=12000,w=480,h=100,opacity=100,bg=100,border=3,font=24,power=10,
    gap=12,threshold=100,size=160,cols=24,count=24,spacing=10}
local mins={x=-12000,y=-12000,w=60,h=8,opacity=20,font=9,cols=1,count=1,size=10}
local choices={color="Class Mint Sky Gold Violet Rose Grey",texture="Flat Classic",
    typeface="Default Arial Friz",alignment="Left Center Right",source="Auto Primary Mana",
    text="Both Health Percent Missing Power Off",corner="TOPLEFT TOPRIGHT BOTTOMLEFT BOTTOMRIGHT",
    flow="Across Vertical"}
local flags={locked=true,enabled=true,name=true,portrait=true,number=true,segments=true,
    stockChoice=true,hideStock=true,barHidden=true}
local function module(m)
    if m.native then return "Frames" end
    if m.barGroup then return "Bars" end
    if m.uid then return "Auras" end
    if m.tool or m.bigwigs then return "Tools" end
end
local function allowed(m,c,k)
    if k=="enabled" and not (m.native or m.optional or m.tool=="raidList" or m.tool=="groupCD") then return end
    if (k=="w" or k=="h") and not m.native then return end
    if k=="size" and not m.tool then return end
    return c[k]~=nil and (limits[k] or choices[k] or flags[k])
end
local function value(k,s)
    if flags[k] then
        if s=="1" then return true elseif s=="0" then return false end
    elseif choices[k] then
        if (" "..choices[k].." "):find(" "..s.." ",1,true) then return s end
    elseif limits[k] then
        local n=tonumber(s)
        if n and n>=(mins[k] or 0) and n<=limits[k] and (k=="x" or k=="y" or n==math.floor(n)) then return n end
    end
end
function P:Export()
    local id=H:Spec()
    if not id then return end
    local layout=setmetatable({editId=id,history={},draft=H:Profile(id),locker=false,items=false},{__index=H})
    layout:InitMap()
    local lines={"RB1/"..id}
    for _,key in ipairs(layout.keys) do
        local m,c=layout.items[key],layout.draft[key]
        if module(m) then
            local fields={}
            for k,v in pairs(c) do
                if allowed(m,c,k) then
                    local s=type(v)=="boolean" and (v and "1" or "0") or
                        (type(v)=="number" and ("%.3f"):format(v) or v)
                    fields[#fields+1]=k.."="..s
                end
            end
            if m.rank and c.inline then fields[#fields+1]="icon="..c.w end
            if m.bigwigs or m.uid then fields[#fields+1]="pin="..(c.pinned and 1 or 0) end
            table.sort(fields)
            lines[#lines+1]=key..","..table.concat(fields,",")
        end
    end
    return table.concat(lines,";")
end
local function loadLayout(raw,scope)
    local source,body=raw:match("^RB1/(%d+);(.+)$")
    assert(source and not body:find(";;") and not body:find(",,") and body:sub(-1)~=";")
    local used,applied={},0
    for line in body:gmatch("[^;]+") do
        local key,values=line:match("^([%w_:%(%)]+),(.+)$")
        assert(key and not used[key] and values:sub(-1)~=",")
        used[key]=true
        local m,c=H.items[key],H.draft[key]
        local aura=key:sub(1,3)=="wa:"
        local other=aura and tonumber(source)~=H.editId
        assert(other or (m and c and module(m)) or key=="petBar" or key=="stanceBar" or key=="bwNormal" or key=="bwUrgent")
        if m and c and not other and (scope=="All" or module(m)==scope) then
            local seen={}
            if m.rank then c.inline,c.gap=nil,nil end
            for kv in values:gmatch("[^,]+") do
                local k,s=kv:match("^(%a+)=([%w%.%-]+)$")
                assert(k and not seen[k]);seen[k]=true
                if k=="icon" and m.rank then
                    local n=tonumber(s);assert(n and n>=18 and n<=48 and n==math.floor(n))
                    c.w,c.h,c.inline=n,n,true
                elseif k=="pin" and (m.bigwigs or aura) then
                    assert(s=="0" or s=="1");c.pinned=s=="1"
                else
                    assert(allowed(m,c,k) or k=="gap" and m.rank)
                    local v=value(k,s);assert(v~=nil);c[k]=v
                end
            end
            assert(seen.x and seen.y)
            if key=="resource" then assert(c.color~="Class") end
            if c.inline then assert(c.gap and c.gap>=2 and c.gap<=10 and c.pinned) end
            if m.native then H:Fit(key,c)
            else
                local pin=c.pinned
                H:FitExtra(key,c)
                if aura or m.bigwigs then c.pinned=pin end
            end
            applied=applied+1
        end
    end
    assert(applied>0)
    H:Refresh()
end
function P:Preview(text,scope)
    if H.draft or InCombatLockdown() or ReboundBars.binding or not H:Spec() then return false end
    if type(text)~="string" or #text>60000 then return false end
    H:Unlock("profile")
    if not H.mapping then return false end
    local ok=pcall(loadLayout,text:gsub("%s+",""),scope or "All")
    if not ok then H:Close();return false end
    return true
end
function P:Remember(id,before)
    if not before then return end
    ReboundLayoutDB.previous=ReboundLayoutDB.previous or {}
    ReboundLayoutDB.previous[id]=before
end
function P:Previous()
    local t=ReboundLayoutDB and ReboundLayoutDB.previous
    return t and t[H:Spec()]
end
