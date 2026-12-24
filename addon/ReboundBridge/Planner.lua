-- In-game drafts never write bindings until the existing reviewed set flow applies.
ReboundPlanner={}
local api=ReboundPlanner
local movementOrder={'MOVEFORWARD','MOVEBACKWARD','TURNLEFT','TURNRIGHT','STRAFELEFT','STRAFERIGHT'}
local defaults={MOVEFORWARD='W',MOVEBACKWARD='S',TURNLEFT='A',TURNRIGHT='D',STRAFELEFT='Q',STRAFERIGHT='E'}
local easy={'S','A','D','W','E','Q','R','F','1','2','3','4','T','G','Z','X','C','V','5'}
local shift={'E','Q','R','F','S','D','A','W','C','V','X','T','G','Z','1','2','3','4','5'}
local function copy(t) if type(t)~='table' then return t end local r={} for k,v in pairs(t or {}) do r[k]=type(v)=='table' and copy(v) or v end return r end
local function base(key) return key:match('([^-]+)$') end
local function finger(key)
 key=base(key)
 if ({['1']=true,Q=true,A=true,Z=true})[key] then return 1 end
 if ({['2']=true,W=true,S=true,X=true})[key] then return 2 end
 if ({['3']=true,['4']=true,['5']=true,E=true,R=true,T=true,D=true,F=true,G=true,C=true,V=true})[key] then return 3 end
 if key=='BUTTON4' or key=='BUTTON5' then return 4 end
end
local function spec() local i=GetSpecialization(); return i and GetSpecializationInfo(i) end
local function held(d,key) for _,k in pairs(d.movement) do if k==base(key) then return true end end return false end
local function blocked(d,key) return d.excluded[key] or d.excluded[base(key)] or held(d,key) end
local function talentSet(d) local t={} for _,id in pairs(d.talents or {}) do t[id]=true end return t end
function api:Priority(d,a)
 local t=talentSet(d); local id=a.id
 if d.spec==267 and id==1454 then if t[205148] then return nil end return t[235157] and 18 or 22 end
 if d.spec==263 and id==187837 then return t[210727] and 18 or nil end
 if id==119898 then
  if t[108503] or d.pet=='none' then return nil end
  if d.pet=='felhunter' then return 25 end
  if d.pet=='felguard' then return 40 end
  if d.pet=='imp' then return 31 end
  if d.pet=='doomguard' and t[152107] then return 25 end
  if d.pet=='infernal' and t[152107] then return 30 end
  if d.pet=='succubus' and d.mode=='dungeon' then return 34 end
  return nil
 end
 local service={felhunter=111897,felguard=111898,imp=111859,voidwalker=111895,succubus=111896}
 for _,spell in pairs(service) do if id==spell then return id==service[d.servicePet or (d.spec==266 and 'felguard' or 'felhunter')] and 39 or nil end end
 return a[d.mode or 'raid']
end
function api:Shared(d,a)
 if a.id==119898 and (d.pet=='felhunter' or d.pet=='doomguard') then return d.mouse and 'BUTTON4' or 'SHIFT-R' end
 if a.id==119898 then return nil end
 if a.mouse and d.mouse then return a.mouse end
 return a.shared
end
function api:IsSelectedTalentAction(d,id)
 if id<=0 or IsPassiveSpell and IsPassiveSpell(id) then return false end
 local catalog=ReboundPlannerData[d.spec]
 for row,choices in ipairs(catalog and catalog.talents or {}) do
  for _,choice in ipairs(choices) do if (d.talents or {})[row]==choice.id then
   for _,grant in ipairs(choice.grants or {}) do if grant==id then return true end end
  end end
 end
 return false
end
function api:ShouldRecommend(d,a)
 if (d.explicitExcluded or {})[a.id] then return false end
 if self:IsSelectedTalentAction(d,a.id) then return true end
 return d.included[a.id]==true or self:Priority(d,a)~=nil or d.locks[a.id]==true
end
local function cost(d,a,key)
 local f=finger(key);local forward=finger(d.movement.MOVEFORWARD or '')
 if a.stationary then if base(key)=='S' then return 0 end return f and forward and f==forward and 1 or 2 end
 local value=f and forward and f==forward and 10 or 0
 -- Nearby letter keys remain preferable to farther keys even when sharing
 -- a movement finger. A freed movement key is never spell-type restricted.
 if not base(key):match('^[SADWEQRF]$') then value=value+20 end
 for _,m in ipairs({'STRAFELEFT','STRAFERIGHT','TURNLEFT','TURNRIGHT'}) do if f and d.movement[m] and finger(d.movement[m])==f then value=value+1 end end
 return value
end
-- Spatial mispress risk: never special-case a class or a preferred spell key.
local keyPositions={}
for y,row in ipairs({'12345','QWERT','ASDFG','ZXCVB'}) do
 for x=1,#row do keyPositions[row:sub(x,x)]={x=x+(y-1)*.2,y=y} end
end
function api:MispressGroup(d,a)
 local cooldown=a.baseCooldown
 if cooldown==nil and GetSpellBaseCooldown and a.id>0 then
  local ok,ms=pcall(GetSpellBaseCooldown,a.id);if ok and type(ms)=='number' and ms>0 then cooldown=ms/1000 end
 end
 if cooldown and cooldown>=120 then return 'protected' end
 if not cooldown and (a.role=='Cooldown' or a.role=='Talent' and (self:Priority(d,a) or 0)>=39) then return 'protected' end
 local priority=self:Priority(d,a)
 if a.role=='Control' or a.role=='Interrupt' or priority and priority<=35 then return 'frequent' end
 return 'other'
end
function api:MispressRisk(d,a,key,placed,definitions,groups)
 local group=groups and groups[a.id] or self:MispressGroup(d,a);local risk=0
 for id,otherKey in pairs(placed) do
  local other=definitions[id];local otherGroup=other and (groups and groups[id] or self:MispressGroup(d,other))
  if group=='protected' and otherGroup=='frequent' or group=='frequent' and otherGroup=='protected' then
   local k,j=base(key),base(otherKey)
   if k==j then risk=risk+3
   elseif key:sub(1,#key-#k)==otherKey:sub(1,#otherKey-#j) then
    local p,q=keyPositions[k],keyPositions[j]
    if p and q and math.abs(p.x-q.x)<=1.25 and math.abs(p.y-q.y)<=1 then risk=risk+2 end
   end
  end
 end
 return risk
end
-- Transfer only an unambiguous shared slot; distinct manual/locked keys remain separate.
function api:SyncTalentSlots(d,actions)
 if not ReboundActionSlots then return end
 local active={};for _,a in ipairs(actions) do active[a.id]=true end
 local groups=ReboundActionSlots:Groups(d.spec)
 for _,g in ipairs(groups) do
  local selected
  for _,c in ipairs(g.choices) do if d.talents[g.row]==c.talent then selected=c.id end end
  if not selected and g.base and active[g.base] then selected=g.base end
  local key,ambiguous,locked,include,explicit,manual
  local ids={};for id in pairs(g.ids) do ids[#ids+1]=id end;table.sort(ids)
  for _,id in ipairs(ids) do
   local k=d.bindings[id]
   if k then
    if d.locks[id] or (d.manual or {})[id]==k or d.included[id]==true then
     if explicit and explicit~=k then ambiguous=true end
     explicit=k
    end
    manual=manual or (d.manual or {})[id]==k
    key=key or k;locked=locked or d.locks[id];include=include or d.included[id]
   end
  end
  key=explicit or selected and d.bindings[selected] or key
  if selected and active[selected] and key and not ambiguous then
   for id in pairs(g.ids) do if id~=selected then d.bindings[id]=nil;d.locks[id]=nil end end
   d.bindings[selected]=key;d.locks[selected]=locked;d.included[selected]=include
   if manual then d.manual=d.manual or {};d.manual[selected]=key end
  end
 end
end
function api:Generate(d,actions)
 self:SyncTalentSlots(d,actions)
 d.recoveredRecommendations={}
 for _,a in ipairs(actions) do
  if d.included[a.id]==false and self:ShouldRecommend(d,a) then
   d.included[a.id]=nil;d.recoveredRecommendations[#d.recoveredRecommendations+1]=a.name
  end
 end
 table.sort(d.recoveredRecommendations)
 local utilityIds={};for _,id in pairs(d.utility or {}) do utilityIds[id]=true end
 local ordered,used,result={},{},{}
 local available,definitions,groups={},{},{};for _,a in ipairs(actions) do available[a.id]=true;definitions[a.id]=a;groups[a.id]=self:MispressGroup(d,a) end
 -- Keep absent talent slots reserved so returning talents cannot collide.
 for id,key in pairs(d.bindings) do if not available[id] then used[key]=true;result[id]=key end end
 for _,a in ipairs(actions) do
  if d.bindings[a.id] and (d.locks[a.id] or (d.manual or {})[a.id]==d.bindings[a.id]) then
   local k=d.bindings[a.id]
   if blocked(d,k) or used[k] then error('Locked key conflicts: '..k..'. Unlock or unblock it first.') end
   used[k]=true;result[a.id]=k
  end
  if not utilityIds[a.id] and self:ShouldRecommend(d,a) then
   if self:IsSelectedTalentAction(d,a.id) then d.included[a.id]=true end
   ordered[#ordered+1]=a
  end
 end
 table.sort(ordered,function(a,b) local x,y=self:Priority(d,a) or 90,self:Priority(d,b) or 90;return x==y and a.id<b.id or x<y end)
 local function place(a,key) if key and not blocked(d,key) and not used[key] then result[a.id]=key;used[key]=true;return true end end
 if d.shared~=false then for _,a in ipairs(ordered) do if not result[a.id] then local key=self:Shared(d,a);if key and self:MispressRisk(d,a,key,result,definitions,groups)==0 then place(a,key) end end end end
 local pools={easy,shift,easy,easy};local prefixes={'','SHIFT-','ALT-','CTRL-'}
 for _,a in ipairs(ordered) do
  if not result[a.id] then
   local mouse=a.mouse
   if a.id==119898 and (d.pet=='felhunter' or d.pet=='doomguard') then mouse='BUTTON4' end
   if not (d.mouse and mouse and self:MispressRisk(d,a,mouse,result,definitions,groups)==0 and place(a,mouse)) then
    local best,bestRisk,bestLayer,bestCost
    for layer,pool in ipairs(pools) do
     for _,k in ipairs(pool) do
      local key=prefixes[layer]..k
      if not blocked(d,key) and not used[key] then
       local risk=self:MispressRisk(d,a,key,result,definitions,groups);local c=cost(d,a,key)
       if not best or risk<bestRisk or risk==bestRisk and (layer<bestLayer or layer==bestLayer and c<bestCost) then
        best,bestRisk,bestLayer,bestCost=key,risk,layer,c
       end
      end
     end
    end
    if best then place(a,best) end
   end
  end
 end
 -- Unavailable talent actions remain parked; returning to the talent restores them.
 for id,key in pairs(d.bindings) do
  local available=false;for _,a in ipairs(actions) do if a.id==id then available=true;break end end
  if not available then result[id]=key end
 end
 d.bindings=result
 d.generateSafetyWarnings={}
 for _,a in ipairs(ordered) do
  local key=result[a.id]
  if key and groups[a.id]=='protected' and self:MispressRisk(d,a,key,result,definitions,groups)>0 then
   d.generateSafetyWarnings[#d.generateSafetyWarnings+1]=a.name..' ('..key..'): close to a frequent/reactive action; manual keys or available space limit separation.'
  end
 end
 return result
end
-- Compatibility with the uncommitted local 0.25 planner. Keep its source
-- records intact, and expose custom macros as protected imported actions.
local function migrateLocal025(db)
 if not db.local025ModesMigrated then
  for sid,modes in pairs(db.modes or {}) do
   db.modeDrafts[sid]=db.modeDrafts[sid] or {}
   for _,mode in ipairs({'raid','dungeon'}) do
    if modes[mode] and not db.modeDrafts[sid][mode] then db.modeDrafts[sid][mode]=copy(modes[mode]) end
   end
  end
  db.local025ModesMigrated=true
 end
end
local function migrateLocalMacros(d)
 if d.local025MacrosMigrated or not d.macros then return end
 local function encode(s)return (s:gsub('.',function(c)return string.format('%02X',string.byte(c))end))end
 d.macroActions=d.macroActions or {};d.explicitExcluded=d.explicitExcluded or {}
 for id,m in pairs(d.macros) do
  if not d.macroActions[id] and type(m.name)=='string' and type(m.body)=='string' then
   d.macroActions[id]={name=m.name,prefix='CUSTOM:'..encode(m.name)..':'..encode(m.body)}
   d.locks[id]=true;d.included[id]=true
   if m.replaces then d.explicitExcluded[m.replaces]=true end
  end
 end
 d.local025MacrosMigrated=true
end
function api:Draft(requestedMode)
 local sid=spec();if not ReboundPlannerData[sid] then error('Select a supported specialization.') end
 ReboundPlannerDB=ReboundPlannerDB or {drafts={}}
 local db=ReboundPlannerDB
 db.modeDrafts=db.modeDrafts or {};db.selectedMode=db.selectedMode or {}
 migrateLocal025(db)
 db.modeDrafts[sid]=db.modeDrafts[sid] or {}
 local legacy=db.drafts[sid]
 if legacy and not db.modeDrafts[sid][legacy.mode or 'raid'] then db.modeDrafts[sid][legacy.mode or 'raid']=legacy end
 local mode=requestedMode or db.selectedMode[sid] or (legacy and legacy.mode) or 'raid'
 if mode~='raid' and mode~='dungeon' then error('Invalid draft mode.') end
 db.selectedMode[sid]=mode
 local d=db.modeDrafts[sid][mode]
 if not d then
  d={spec=sid,name='My plan',mode=mode,bindings={},locks={},excluded={},included={},movement=copy(defaults),mouse=false,shared=true,pet='none',servicePet=sid==266 and 'felguard' or 'felhunter'}
  for _,action in ipairs(movementOrder) do local key=GetBindingKey(action);d.movement[action]=key and ReboundImportAPI.IsValidKey(key) and key or nil end
  db.modeDrafts[sid][mode]=d
 end
 db.drafts[sid]=d -- compatibility alias for the currently selected mode
 d.utility=d.utility or {};d.imported=d.imported or {};d.macroActions=d.macroActions or {}
 migrateLocalMacros(d)
 if d.plannedTalents then return d end
 d.talents={};d.talentSpells={}
 local group=GetActiveSpecGroup and GetActiveSpecGroup() or 1
 for row=1,7 do for col=1,3 do
  local id,_,_,selected,_,spell=GetTalentInfo(row,col,group)
  if selected then d.talents[row]=spell;d.talentSpells[row]=spell end
 end end
 return d
end
function api:Actions(d)
 local catalog=ReboundPlannerData[d.spec]
 local defs=catalog.actions;local actions,seen={},{}
 local hidden,granted,replaced={},{},{}
 for row,talents in ipairs(catalog.talents) do for _,talent in ipairs(talents) do
  if d.talents[row]==talent.id then
   for _,id in ipairs(talent.grants) do granted[id]=true end
   for _,id in ipairs(talent.replaces) do hidden[id]=true;replaced[id]=true end
  else for _,id in ipairs(talent.grants) do hidden[id]=true end end
 end end
 for id in pairs(granted) do if not replaced[id] then hidden[id]=nil end end
 for _,row in ipairs(ReboundSpellbook:Collect()) do
  if row.kind=='spell' and not hidden[row.id] and not seen[row.id] and not (IsPassiveSpell and IsPassiveSpell(row.id)) then
   seen[row.id]=true
   local a=copy(defs[row.id] or {id=row.id,name=row.name,role='Character / optional'})
   a.name=row.name;actions[#actions+1]=a
  end
 end
 for id in pairs(granted) do
  if not seen[id] and not hidden[id] and not (IsPassiveSpell and IsPassiveSpell(id)) then
   local a=copy(defs[id] or {id=id,role='Talent'});a.name=GetSpellInfo(id) or a.name or ('Spell '..id);actions[#actions+1]=a;seen[id]=true
  end
 end
 -- Only the Healthstone item is synthesized; no passive/unknown/unlearned spells.
 local hs=copy(defs[-5512] or {id=-5512,name='Use Healthstone',raid=28,dungeon=28,shared='SHIFT-E'})
 actions[#actions+1]=hs
 for id in pairs(d.imported or {}) do
  if not seen[id] and id~=-5512 and not hidden[id] and not (IsPassiveSpell and IsPassiveSpell(id)) then
   local name=GetSpellInfo(id)
   if name then actions[#actions+1]=copy(defs[id] or {id=id,name=name,role='Imported'});seen[id]=true end
  end
 end
 for id,row in pairs(d.macroActions or {}) do actions[#actions+1]={id=id,name=row.name,role='Imported macro'} end
 table.sort(actions,function(a,b)return a.name<b.name end)
 self:SyncTalentSlots(d,actions)
 return actions
end
function api:Assign(d,id,key)
 if not ReboundImportAPI.IsValidKey(key) or blocked(d,key) then error('Key is invalid, blocked or used for movement.') end
 if d.locks[id] and d.bindings[id]~=key then error('Unlock this spell first.') end
 for other,k in pairs(d.bindings) do if other~=id and k==key then error('This key already has a spell. Clear it first.') end end
 for slot,value in pairs(d.utility or {}) do if value==id then d.utility[slot]=nil end end
 d.bindings[id]=key;d.included[id]=true;d.manual=d.manual or {};d.manual[id]=key
 if d.explicitExcluded then d.explicitExcluded[id]=nil end
end
function api:Clear(d,id)
 if d.locks[id] then error('Unlock this spell first.') end
 -- Clearing a key is not opting out of future recommendations.
 d.bindings[id]=nil;if d.manual then d.manual[id]=nil end
end
-- Explicit bind-mode replacement is atomic and never displaces a locked action.
function api:Rebind(d,id,key)
 local staged=copy(d)
 for other,value in pairs(staged.bindings) do
  if other~=id and value==key then self:Clear(staged,other) end
 end
 self:Assign(staged,id,key)
 d.bindings=staged.bindings;d.manual=staged.manual;d.included=staged.included
 d.explicitExcluded=staged.explicitExcluded;d.utility=staged.utility
end
function api:Reset(d)
 if d.spec~=spec() then error('Spec changed; reopen Plan.') end
 ReboundPlannerDB.lastReset=copy(d)
 ReboundPlannerDB.drafts[d.spec]=nil
 ReboundPlannerDB.modeDrafts[d.spec][d.mode]=nil
 return self:Draft()
end
function api:SetMovement(d,action,key)
 local known=false;for _,m in ipairs(movementOrder) do if m==action then known=true end end
 if not known then error('Unknown movement action.') end
 if key=='' then d.movement[action]=nil;return end
 if not ReboundImportAPI.IsValidKey(key) or key:find('-') then error('Use a single valid movement key or leave it blank.') end
 for other,k in pairs(d.movement) do if other~=action and k==key then error('Movement key already used.') end end
 for _,k in pairs(d.bindings) do if base(k)==key then error('Clear spell assignments on this physical key first.') end end
 if d.excluded[key] then error('Unblock this key first.') end
 d.movement[action]=key
end
-- A direct key choice replaces another movement action on that key atomically.
function api:AssignMovement(d,action,key)
 local staged={movement=copy(d.movement),bindings=d.bindings,excluded=d.excluded}
 for command,value in pairs(staged.movement) do if value==key then staged.movement[command]=nil end end
 self:SetMovement(staged,action,key)
 d.movement=staged.movement
end
local function hex(s)return (s:gsub('.',function(c)return string.format('%02X',string.byte(c))end))end
function api:Export(d,actions)
 if d.spec~=spec() then error('Spec changed; reopen Plan.') end
 local name=d.name or 'My plan';if name=='' or #name>80 or name:find('%c') then error('Use a set name of 1-80 bytes.') end
 local lines={'REBOUND_SET:4:70305','SPEC:'..d.spec,'NAME:'..hex(name),'LAYOUT:'..(d.roleLayout~=false and 'ROLE' or d.fixedPositions==false and 'COMPACT' or 'FIXED')}
 for row=1,7 do if d.talentSpells[row] then lines[#lines+1]='TALENT:'..row..':'..d.talentSpells[row] end end
 local utilityCount=0
 for slot=1,12 do
  local id=(d.utility or {})[slot]
  if id then
   if type(id)=='number' and d.bindings[id] then error('Utility spell also has a key: '..id) end
   if type(id)=='table' then
    ReboundCustomMacros:ValidateDefinition(id);lines[1]='REBOUND_SET:5:70305'
    lines[#lines+1]='SLOT:6:'..slot..':CUSTOM:'..hex(id.name)..':'..hex(id.body)
   else lines[#lines+1]='SLOT:6:'..slot..':'..(type(id)=='string' and 'FLYOUT:'..id or id) end
   utilityCount=utilityCount+1
  end
 end
 lines[#lines+1]='BINDINGS';lines[#lines+1]=next(d.macroActions or {}) and 'REBOUND:5:70305' or 'REBOUND:4:70305'
 local payloadHeader=#lines
 for _,m in ipairs(movementOrder) do lines[#lines+1]='MOVE:'..m..'='..(d.movement[m] or 'NONE') end
 local exportActions={};local seenActions={}
 for _,a in ipairs(actions) do exportActions[#exportActions+1]=a;seenActions[a.id]=true end
 if ReboundActionSlots then
  for id in pairs(d.bindings) do
   local g=ReboundActionSlots:Group(d.spec,id)
   if not seenActions[id] and g and not ReboundActionSlots:Separate(g,d.bindings) then exportActions[#exportActions+1]={id=id} end
  end
 end
 table.sort(exportActions,function(a,b)return a.id<b.id end)
 local count=0
 local used={};for _,m in ipairs(movementOrder) do if d.movement[m] then used[d.movement[m]]=true end end
 for _,a in ipairs(exportActions) do
  local key=d.bindings[a.id]
  if key then
   if not ReboundImportAPI.IsValidKey(key) then error('Invalid key: '..tostring(key)) end
   if blocked(d,key) or used[key] then error('Conflicting/blocked key: '..key) end
   local prefix=(d.macroActions or {})[a.id] and d.macroActions[a.id].prefix or a.id==-5512 and 'ITEM:5512' or tostring(a.id)
   local g=ReboundActionSlots and ReboundActionSlots:Group(d.spec,a.id)
   if g and not ReboundActionSlots:Separate(g,d.bindings) then
    local old=ReboundSettings.nativeMouseover;ReboundSettings.nativeMouseover=d.mouseover~=false
    local ok,macro,err=pcall(ReboundActionSlots.Macro,ReboundActionSlots,d.spec,a.id,function(id)return ReboundGuide:SpellMacroBody(id)end)
    ReboundSettings.nativeMouseover=old
    if not ok then error(macro) end
    if err then error(err) end
    if macro then
     prefix='CUSTOM:'..hex(macro.name)..':'..hex(macro.body)
     lines[1]='REBOUND_SET:5:70305';lines[payloadHeader]='REBOUND:5:70305'
    end
   end
   used[key]=true;lines[#lines+1]=prefix..'='..key
   count=count+1
  end
 end
 if count==0 and utilityCount==0 then error('Assign at least one spell or Utility slot before preview.') end
 return table.concat(lines,'\n')
end
api.movementOrder=movementOrder

-- Add without an invisible second selection step; never replace an occupied slot.
function api:AddUtility(d,id)
 local identity=ReboundCustomMacros:UtilityIdentity(id)
 for slot=1,12 do
  if d.utility[slot] and ReboundCustomMacros:UtilityIdentity(d.utility[slot])==identity then
   self:PlaceUtility(d,slot,id);return slot
  end
 end
 for slot=1,12 do if not d.utility[slot] then self:PlaceUtility(d,slot,id);return slot end end
 error('Utility bar is full. Clear a slot before adding another action.')
end
function api:PlaceUtility(d,slot,id)
 if type(slot)~='number' or slot%1~=0 or slot<1 or slot>12 then error('Choose Utility slot 1-12.') end
 local old=d.utility[slot]
 local same=old==id or type(old)=='table' and type(id)=='table' and old.kind==id.kind and old.name==id.name and old.body==id.body
 if old and not same then error('Clear this Utility slot first.') end
 if type(id)=='table' then
  ReboundCustomMacros:ValidateDefinition(id)
  for action,macro in pairs(d.macroActions or {}) do
   if macro.name==id.name and d.bindings[action] then error('This macro already has a key. Clear its key first.') end
  end
 elseif type(id)=='string' then
  if not (d.spec==62 or d.spec==63 or d.spec==64) or (id~='PORTAL' and id~='TELEPORT') then error('Invalid travel menu.') end
 else
  local found=false;for _,a in ipairs(self:Actions(d)) do if a.id==id then found=true end end
  if not found or id<=0 then error('Choose a spell. Item, mount and custom-macro Utility slots are coming later.') end
  if d.locks[id] and d.bindings[id] then error('Unlock the key assignment before moving it to Utility.') end
 end
 for other,value in pairs(d.utility) do if ReboundCustomMacros:UtilityIdentity(value)==ReboundCustomMacros:UtilityIdentity(id) then d.utility[other]=nil end end
 if type(id)~='table' then d.bindings[id]=nil end
 d.utility[slot]=copy(id)
end
function api:BuildSet(d)
 local set=ReboundLoadouts:Decode(self:Export(d,self:Actions(d)))
 local native=d.native
 if native==nil then native=ReboundSettings.importNativeBars;if native==nil then native=ReboundGuide:IsActive() end end
 set.native=next(d.utility)~=nil or native==true
 local mouseover=d.mouseover;if mouseover==nil then mouseover=ReboundSettings.nativeMouseover end
 set.mouseover=mouseover~=false
 set.planner=copy(d)
 return set
end
function api:SaveDraft(d,name,asNew)
 local saved=((ReboundLoadoutDB or {}).sets or {})[d.spec] or {}
 if saved[name] and (asNew or d.sourceName~=name) then error('That set name exists. Open it to update, or choose a new name.') end
 local staged=copy(d);staged.name=name;staged.sourceName=name
 local set=self:BuildSet(staged)
 ReboundLoadouts:Review(set) -- validation only: no talent, macro or binding writes
 ReboundLoadouts:Save(name,set)
 d.name=name;d.sourceName=name
 return set
end
function api:LoadSet(set,mode)
 if not set or set.spec~=spec() or not set.payload then error('No editable Rebound set for this spec.') end
 if ReboundLoadouts:IsBusy() then error('Wait for the current set switch.') end
 ReboundLoadouts:ValidateStructure(set)
 mode=mode or (set.planner and set.planner.mode) or (ReboundPlannerDB and ReboundPlannerDB.selectedMode and ReboundPlannerDB.selectedMode[set.spec]) or 'raid'
 if mode~='raid' and mode~='dungeon' then error('Invalid draft mode.') end
 -- Stage the entire conversion before replacing a draft, preserving opaque macro bodies.
 local d={spec=set.spec,mode=mode,name=set.name,sourceName=set.name,bindings={},locks={},excluded={},included={},movement={},utility=copy(set.utility or {}),imported={},macroActions={},talents=copy(set.talents or {}),talentSpells=copy(set.talents or {}),plannedTalents=true,pet='none',servicePet=set.spec==266 and 'felguard' or 'felhunter',mouse=false,shared=true,native=set.native,mouseover=set.mouseover,fixedPositions=set.fixedPositions==true,roleLayout=set.roleLayout==true}
 local meta=set.planner
 if meta then for _,key in ipairs({'locks','manual','excluded','explicitExcluded','included','mouse','shared','pet','servicePet','mountChoices'}) do if meta[key]~=nil then d[key]=copy(meta[key]) end end end
 local used={};local first=true;local macroId=-1000000
 for line in set.payload:gmatch('[^\r\n]+') do
  if first then if not line:match('^REBOUND:[1-5]:70305$') then error('Unsupported set payload.') end;first=false
  else
   local action,key=line:match('^MOVE:(%u+)=([A-Z0-9%-]+)$')
   if action then
    local known=false;for _,m in ipairs(movementOrder) do if m==action then known=true end end
    if not known or (key~='NONE' and not ReboundImportAPI.IsValidKey(key)) then error('Invalid movement in set.') end
    if key~='NONE' then if used[key] then error('Duplicate key in set.') end;used[key]=true;d.movement[action]=key end
   else
    local prefix;prefix,key=line:match('^(.+)=([A-Z0-9%-]+)$')
    if not key or not ReboundImportAPI.IsValidKey(key) or used[key] then error('Invalid or duplicate key in set.') end
    used[key]=true
    local id=tonumber(prefix)
    if prefix=='ITEM:5512' then id=-5512 end
    if not id then
     local macroName,body=prefix:match('^CUSTOM:(%x+):(%x+)$')
     local rez=tonumber(prefix:match('^MACRO:(%d+)$'))
     if macroName then macroName=ReboundCustomMacros:Decode(macroName,64);body=ReboundCustomMacros:Decode(body,1024);if not macroName or not body then error('Invalid custom macro in set.') end
     elseif rez and (rez==20707 or rez==61999 or rez==20484) then macroName='Mouseover '..(GetSpellInfo(rez) or rez)
     else error('Unsupported action in set; original and current draft were not changed.') end
     local group
     if ReboundActionSlots and body then
      local old=ReboundSettings.nativeMouseover;ReboundSettings.nativeMouseover=d.mouseover~=false
      id,group=ReboundActionSlots:Identify(macroName,body,function(spell)return ReboundGuide:SpellMacroBody(spell)end)
      ReboundSettings.nativeMouseover=old
      if group then
       for _,c in ipairs(group.choices) do if d.talents[group.row]==c.talent then id=c.id end end
       if meta then for previous,k in pairs(meta.bindings or {}) do if k==key and group.ids[previous] then id=previous end end end
      end
     end
     if not id then macroId=macroId-1;id=macroId;d.macroActions[id]={name=macroName,prefix=prefix};d.locks[id]=true end
    elseif id~=-5512 then
     if id<=0 or not GetSpellInfo(id) then error('Unknown spell in set; current draft was not changed.') end
     d.imported[id]=true
    end
    if d.bindings[id] then error('Duplicate spell in set.') end
    d.bindings[id]=key;d.included[id]=true
    if not meta then d.manual=d.manual or {};d.manual[id]=key end
   end
  end
 end
 if meta then for slot,row in pairs(d.utility) do
  local original=(meta.utility or {})[slot]
  if type(row)=='table' and type(original)=='table' and row.name==original.name and row.body==original.body then row.icon=original.icon;row.displayName=original.displayName end
 end end
 for _,id in pairs(d.utility) do if d.bindings[id] then error('Utility/key conflict in set.') end end
 -- Preserve draft-only talent assignments that were intentionally parked at save time.
 if meta then for id,key in pairs(meta.bindings or {}) do
  if not d.bindings[id] and not used[key] and not (meta.macroActions or {})[id] then d.bindings[id]=key end
 end end
 ReboundPlannerDB=ReboundPlannerDB or {drafts={}}
 local db=ReboundPlannerDB;db.modeDrafts=db.modeDrafts or {};db.modeDrafts[d.spec]=db.modeDrafts[d.spec] or {};db.selectedMode=db.selectedMode or {}
 db.beforeLoad=copy(db.modeDrafts[d.spec][mode])
 db.modeDrafts[d.spec][mode]=d;db.selectedMode[d.spec]=mode;db.drafts[d.spec]=d
 return d
end
function api:LoadActive()
 local set=ReboundLoadoutDB and ReboundLoadoutDB.active and ReboundLoadoutDB.active[tostring(spec())..':'..GetCurrentBindingSet()]
 if not set then error('No applied Rebound set recorded. Use Saved sets first.') end
 return self:LoadSet(set)
end

function api:RestoreDraftBeforeLoad()
 local db=ReboundPlannerDB
 local old=db and db.beforeLoad
 if not old or old.spec~=spec() then error('No previous draft for this spec.') end
 local restored=copy(old);db.beforeLoad=copy(self:Draft())
 db.modeDrafts[restored.spec][restored.mode]=restored;db.selectedMode[restored.spec]=restored.mode;db.drafts[restored.spec]=restored
 return restored
end

function api:CollectedMounts()
 local journal=C_MountJournal
 if not journal or not journal.GetMountIDs or not journal.GetMountInfoByID then error('Mount journal API unavailable on this client.') end
 local result={}
 for _,id in ipairs(journal.GetMountIDs()) do
  local name,spell,icon,_,usable,_,_,_,_,hidden,collected=journal.GetMountInfoByID(id)
  if collected and not hidden and name and spell then result[#result+1]={id=id,name=name,spell=spell,icon=icon,usable=usable} end
 end
 table.sort(result,function(a,b)return a.name<b.name end)
 return result
end
function api:MountMacro(d,mountId,role)
 if role~='ground' and role~='flying' and role~='water' then error('Choose ground, flying or aquatic.') end
 local found;for _,mount in ipairs(self:CollectedMounts()) do if mount.id==mountId then found=mount end end
 if not found then error('This mount is no longer collected or available to this character.') end
 local name=GetSpellInfo(found.spell) or found.name
 if name:find('[%c;%[%]/]') then error('Cannot safely encode this mount name.') end
 local row={kind='macro',name='RBM_'..found.spell,body='#showtooltip '..name..'\n/cast [nomounted,nocombat] '..name,icon=found.icon,displayName=found.name}
 ReboundCustomMacros:ValidateDefinition(row)
 d.mountChoices=d.mountChoices or {};d.mountChoices[role]=copy(found)
 return row
end
function api:CustomUtilityMacro(name,body)
 return ReboundCustomMacros:ValidateDefinition({kind='macro',name=name,body=body})
end

function api:SmartMountMacro(d)
 local choices=d.mountChoices or {};if not choices.ground then error('Select a ground mount first.') end
 local clauses={}
 for _,role in ipairs({'water','flying','ground'}) do
  if choices[role] then
   local row=self:MountMacro(d,choices[role].id,role)
   local mountName=row.body:match('/cast %[[^%]]+%] (.+)$')
   clauses[#clauses+1]='[nomounted,nocombat'..(role=='water' and ',swimming' or role=='flying' and ',flyable' or '')..'] '..mountName
  end
 end
 local body='#showtooltip\n/cast '..table.concat(clauses,'; ')
 local hash=0;for i=1,#body do hash=(hash*33+body:byte(i))%2147483647 end
 return ReboundCustomMacros:ValidateDefinition({kind='macro',name='RBS_'..string.format('%08X',hash),body=body,displayName='Smart mount'})
end

-- Advisory only: never blocks saving/applying or silently includes ignored spells.
function api:Unassigned(d)
 local missing={};local placed={};local talents={}
 for id in pairs(d.bindings or {}) do placed[id]=true end
 for _,id in pairs(d.utility or {}) do if type(id)=='number' then placed[id]=true end end
 for row,choices in ipairs(ReboundPlannerData[d.spec].talents) do
  for _,choice in ipairs(choices) do if d.talents[row]==choice.id then
   for _,id in ipairs(choice.grants) do talents[id]=true end
  end end
 end
 for _,a in ipairs(self:Actions(d)) do
  if a.id>0 and not placed[a.id] and not (IsPassiveSpell and IsPassiveSpell(a.id)) then
   missing[#missing+1]={id=a.id,name=a.name,talent=talents[a.id]==true,excluded=d.included[a.id]==false}
  end
 end
 table.sort(missing,function(a,b)if a.talent~=b.talent then return a.talent end;return a.name<b.name end)
 return missing
end
function api:CaptureCurrentSet(name)
 if InCombatLockdown() then error('Leave combat before capturing the current layout.') end
 local lines={'REBOUND:5:70305'};local utility={};local covered={}
 for _,command in ipairs(movementOrder) do
  local key=GetBindingKey(command)
  if key and not ReboundImportAPI.IsValidKey(key) then error('Unsupported movement key: '..key) end
  lines[#lines+1]='MOVE:'..command..'='..(key or 'NONE')
 end
 for _,row in ipairs(ReboundGuide:Collect()) do
  if not ReboundImportAPI.IsValidKey(row.key) then error('Unsupported current key: '..row.key) end
  local prefix
  if row.kind=='spell' then prefix=tostring(row.id)
  elseif row.kind=='macro' then prefix='CUSTOM:'..hex(row.name)..':'..hex(row.body)
  elseif row.kind=='item' and tonumber(row.id)==5512 then prefix='ITEM:5512'
  else error('Unsupported bound action on '..row.key..'; nothing saved.') end
  lines[#lines+1]=prefix..'='..row.key
  covered[GetBindingAction(row.key)]=true
 end
 local commands={'ACTIONBUTTON','MULTIACTIONBAR2BUTTON','MULTIACTIONBAR1BUTTON','MULTIACTIONBAR4BUTTON','MULTIACTIONBAR3BUTTON','ELVUIBAR6BUTTON'}
 local pages={1,5,6,4,3,2}
 for bar=1,6 do for button=1,12 do
  local kind,id=GetActionInfo((pages[bar]-1)*12+button)
  if kind and not covered[commands[bar]..button] and not (ReboundBars and covered[ReboundBars:Command(bar,button)]) then
   if bar~=6 then error('Unbound action on bar '..bar..', button '..button..'. Give it a key or move it to Utility before saving; nothing saved.') end
   if kind=='spell' then utility[button]=id
   elseif kind=='macro' then local n,_,body=GetMacroInfo(id);utility[button]={kind='macro',name=n,body=body}
   elseif kind=='flyout' then
    for _,menu in ipairs({'TELEPORT','PORTAL'}) do local ok,flyout=pcall(ReboundGuide.ResolveTravelMenu,ReboundGuide,menu);if ok and flyout.id==id then utility[button]=menu end end
    if not utility[button] then error('Unsupported Utility flyout; nothing saved.') end
   else error('Unsupported Utility action in slot '..button..'; nothing saved.') end
  end
 end end
 local talents={};for row=1,7 do for col=1,3 do local _,_,_,chosen,_,id=GetTalentInfo(row,col,GetActiveSpecGroup and GetActiveSpecGroup() or 1);if chosen then talents[row]=id end end end
 local set={name=name,spec=spec(),talents=talents,payload=table.concat(lines,'\n'),utility=utility,native=ReboundGuide:IsActive(),mouseover=ReboundSettings.nativeMouseover~=false,roleLayout=true,fixedPositions=false}
 ReboundLoadouts:Review(set)
 ReboundLoadouts:Save(name,set)
 return set
end
