-- In-game drafts never write bindings until the existing reviewed set flow applies.
ReboundPlanner={}
local api=ReboundPlanner
local movementOrder={'MOVEFORWARD','MOVEBACKWARD','TURNLEFT','TURNRIGHT','STRAFELEFT','STRAFERIGHT'}
local defaults={MOVEFORWARD='W',MOVEBACKWARD='S',TURNLEFT='A',TURNRIGHT='D',STRAFELEFT='Q',STRAFERIGHT='E'}
local easy={'S','A','D','W','E','Q','R','F','1','2','3','4','T','G','Z','X','C','V','5'}
local shift={'E','Q','R','F','S','D','A','W','C','V','X','T','G','Z','1','2','3','4','5'}
local function copy(t) local r={} for k,v in pairs(t or {}) do r[k]=type(v)=='table' and copy(v) or v end return r end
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
local function cost(d,a,key)
 local f=finger(key);local forward=finger(d.movement.MOVEFORWARD or '')
 if a.stationary then if base(key)=='S' then return 0 end return f and forward and f==forward and 1 or 2 end
 local value=f and forward and f==forward and 10 or 0
 for _,m in ipairs({'STRAFELEFT','STRAFERIGHT','TURNLEFT','TURNRIGHT'}) do if f and d.movement[m] and finger(d.movement[m])==f then value=value+1 end end
 return value
end
function api:Generate(d,actions)
 local ordered,used,result={},{},{}
 local available={};for _,a in ipairs(actions) do available[a.id]=true end
 -- Keep absent talent slots reserved so returning talents cannot collide.
 for id,key in pairs(d.bindings) do if not available[id] then used[key]=true;result[id]=key end end
 for _,a in ipairs(actions) do
  if d.bindings[a.id] and d.locks[a.id] then
   local k=d.bindings[a.id]
   if blocked(d,k) or used[k] then error('Locked key conflicts: '..k..'. Unlock or unblock it first.') end
   used[k]=true;result[a.id]=k
  end
  if d.included[a.id]~=false and (d.included[a.id] or self:Priority(d,a)~=nil or d.locks[a.id]) then ordered[#ordered+1]=a end
 end
 table.sort(ordered,function(a,b) local x,y=self:Priority(d,a) or 90,self:Priority(d,b) or 90;return x==y and a.id<b.id or x<y end)
 local function suitable(a,key) return a.stationary or base(key)~='S' end
 local function place(a,key) if key and not blocked(d,key) and not used[key] and suitable(a,key) then result[a.id]=key;used[key]=true;return true end end
 if d.shared~=false then for _,a in ipairs(ordered) do if not result[a.id] then place(a,self:Shared(d,a)) end end end
 local pools={easy,shift,easy,easy};local prefixes={'','SHIFT-','ALT-','CTRL-'}
 for _,a in ipairs(ordered) do
  if not result[a.id] then
   local mouse=a.mouse
   if a.id==119898 and (d.pet=='felhunter' or d.pet=='doomguard') then mouse='BUTTON4' end
   if not (d.mouse and mouse and place(a,mouse)) then
    for layer,pool in ipairs(pools) do
     local best,score
     for _,k in ipairs(pool) do
      local key=prefixes[layer]..k
      if not blocked(d,key) and not used[key] and suitable(a,key) then
       local c=cost(d,a,key);if not score or c<score then best=key;score=c end
      end
     end
     if best then place(a,best);break end
    end
   end
  end
 end
 -- Unavailable talent actions remain parked; returning to the talent restores them.
 for id,key in pairs(d.bindings) do
  local available=false;for _,a in ipairs(actions) do if a.id==id then available=true;break end end
  if not available then result[id]=key end
 end
 d.bindings=result
 return result
end
function api:Draft()
 local sid=spec();if not ReboundPlannerData[sid] then error('Select a supported specialization.') end
 ReboundPlannerDB=ReboundPlannerDB or {drafts={}}
 local d=ReboundPlannerDB.drafts[sid]
 if not d then
  d={spec=sid,name='My plan',mode='raid',bindings={},locks={},excluded={},included={},movement=copy(defaults),mouse=false,shared=true,pet='none',servicePet=sid==266 and 'felguard' or 'felhunter'}
  for _,action in ipairs(movementOrder) do local key=GetBindingKey(action);d.movement[action]=key and ReboundImportAPI.IsValidKey(key) and key or nil end
  ReboundPlannerDB.drafts[sid]=d
 end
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
 local hidden,granted={},{}
 for row,talents in ipairs(catalog.talents) do for _,talent in ipairs(talents) do
  if d.talents[row]==talent.id then
   for _,id in ipairs(talent.grants) do granted[id]=true end
   for _,id in ipairs(talent.replaces) do hidden[id]=true end
  else for _,id in ipairs(talent.grants) do hidden[id]=true end end
 end end
 for id in pairs(granted) do hidden[id]=nil end
 for _,row in ipairs(ReboundSpellbook:Collect()) do
  if row.kind=='spell' and not hidden[row.id] and not seen[row.id] then
   seen[row.id]=true
   local a=copy(defs[row.id] or {id=row.id,name=row.name,role='Character / optional'})
   a.name=row.name;actions[#actions+1]=a
  end
 end
 for id in pairs(granted) do
  if not seen[id] and defs[id] and GetSpellInfo(id) then
   local a=copy(defs[id]);a.name=GetSpellInfo(id);actions[#actions+1]=a;seen[id]=true
  end
 end
 -- Only the Healthstone item is synthesized; no passive/unknown/unlearned spells.
 local hs=copy(defs[-5512] or {id=-5512,name='Use Healthstone',raid=28,dungeon=28,shared='SHIFT-E'})
 actions[#actions+1]=hs
 table.sort(actions,function(a,b)return a.name<b.name end)
 return actions
end
function api:Assign(d,id,key)
 if not ReboundImportAPI.IsValidKey(key) or blocked(d,key) then error('Key is invalid, blocked or used for movement.') end
 if d.locks[id] and d.bindings[id]~=key then error('Unlock this spell first.') end
 for other,k in pairs(d.bindings) do if other~=id and k==key then error('This key already has a spell. Clear it first.') end end
 d.bindings[id]=key;d.included[id]=true
end
function api:Clear(d,id)
 if d.locks[id] then error('Unlock this spell first.') end
 d.bindings[id]=nil;d.included[id]=false
end
function api:Reset(d)
 if d.spec~=spec() then error('Spec changed; reopen Plan.') end
 ReboundPlannerDB.lastReset=copy(d)
 ReboundPlannerDB.drafts[d.spec]=nil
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
 local lines={'REBOUND_SET:4:70305','SPEC:'..d.spec,'NAME:'..hex(name),'LAYOUT:FIXED'}
 for row=1,7 do if d.talentSpells[row] then lines[#lines+1]='TALENT:'..row..':'..d.talentSpells[row] end end
 lines[#lines+1]='BINDINGS';lines[#lines+1]='REBOUND:4:70305'
 for _,m in ipairs(movementOrder) do lines[#lines+1]='MOVE:'..m..'='..(d.movement[m] or 'NONE') end
 local count=0
 local used={};for _,m in ipairs(movementOrder) do if d.movement[m] then used[d.movement[m]]=true end end
 for _,a in ipairs(actions) do
  local key=d.bindings[a.id]
  if key then
   if not ReboundImportAPI.IsValidKey(key) then error('Invalid key: '..tostring(key)) end
   if blocked(d,key) or used[key] then error('Conflicting/blocked key: '..key) end
   used[key]=true; lines[#lines+1]=(a.id==-5512 and 'ITEM:5512' or tostring(a.id))..'='..key
   count=count+1
  end
 end
 if count==0 then error('Assign at least one spell before preview.') end
 return table.concat(lines,'\n')
end
api.movementOrder=movementOrder
