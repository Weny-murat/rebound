-- Shared, catalog-driven action identity. No game writes; safe in previews.
ReboundActionSlots={}
local api=ReboundActionSlots
function api:Spec()
 local index=GetSpecialization and GetSpecialization()
 return index and GetSpecializationInfo and GetSpecializationInfo(index)
end
function api:Groups(sid)
 local catalog=ReboundPlannerData and ReboundPlannerData[sid]
 local groups,map={},{}
 if not catalog then return groups,map end
 for row,choices in ipairs(catalog.talents) do
  local g={row=row,spec=sid,choices={},ids={}}
  local count=0
  for col,t in ipairs(choices) do
   -- Share only the primary action; extra grants (e.g. pet commands) stay separate.
   local primary
   if #t.grants==1 then primary=t.grants[1]
   else for _,id in ipairs(t.grants) do if id==t.id then primary=id end end end
   if primary and #t.replaces<=1 then
    local id=primary
    g.choices[#g.choices+1]={col=col,id=id,talent=t.id};g.ids[id]=true;count=count+1
   end
  end
  if count>0 then
   -- A common replacement base shares the row's slot only when unambiguous.
   local replaced
   for _,t in ipairs(choices) do
    if #t.replaces==1 then
     if replaced and replaced~=t.replaces[1] then replaced=false;break end
     replaced=t.replaces[1]
    elseif #t.replaces>1 or (#t.grants>0 and #t.replaces==0) then replaced=false;break end
   end
   if replaced then g.base=replaced;g.ids[replaced]=true end
   if count>0 then
    groups[#groups+1]=g
    for id in pairs(g.ids) do
     if map[id]~=nil then map[id]=false else map[id]=g end
    end
   end
  end
 end
 return groups,map
end
function api:Group(sid,id)local _,map=self:Groups(sid);return map[id]end
function api:Representative(g)
 for _,c in ipairs(g.choices) do
  local _,_,_,selected=GetTalentInfo(g.row,c.col,GetActiveSpecGroup and GetActiveSpecGroup() or 1)
  if selected then return c.id end
 end
 return g.base
end
function api:Separate(g,bindings)
 local key
 for id in pairs(g.ids) do
  local k=(bindings or {})[id]
  if k then if key and key~=k then return true end;key=k end
 end
 return false
end
function api:Macro(sid,id,plain)
 local g=self:Group(sid,id);if not g then return end
 local branches={}
 for _,c in ipairs(g.choices) do
  local body=plain(c.id);if not body then return end
  local cast=body:match('/cast (.+)');if not cast then return end
  local cond='talent:'..g.row..'/'..c.col
  if cast:sub(1,1)=='[' then cast=cast:gsub('%[','['..cond..',') else cast='['..cond..'] '..cast end
  branches[#branches+1]=cast
 end
 if g.base then
  local name=GetSpellInfo(g.base);if not name then return end
  local exclusions={}
  local catalog=ReboundPlannerData[sid]
  for col,t in ipairs(catalog.talents[g.row]) do
   for _,replaced in ipairs(t.replaces) do if replaced==g.base then exclusions[#exclusions+1]='notalent:'..g.row..'/'..col end end
  end
  branches[#branches+1]='['..table.concat(exclusions,',')..'] '..name
 end
 local body='#showtooltip\n/cast '..table.concat(branches,'; ')
 local previous
 -- Keep a visible reminder on the same button when the passive is selected.
 -- The tooltip has three branches, but only active abilities may be cast.
 if g.ids[111400] and g.ids[108416] then
  local tips={}
  for col,t in ipairs(ReboundPlannerData[sid].talents[g.row]) do
   local name=GetSpellInfo(t.id) or t.name
   if not name then return end
   tips[#tips+1]='[talent:'..g.row..'/'..col..'] '..name
  end
  previous=body
  body='#showtooltip '..table.concat(tips,'; ')..'\n/cast '..table.concat(branches,'; ')
 end
 if #body>255 then return nil,'Talent macro exceeds 255 bytes; use individual assignments for this row.' end
 return {name='RB_T'..sid..'R'..g.row,body=body,previous=previous,group=g}
end
function api:Identify(name,body,plain)
 local sid,row=tostring(name):match('^RB_T(%d+)R(%d+)$');sid,row=tonumber(sid),tonumber(row)
 if sid~=self:Spec() then return end
 local groups=self:Groups(sid)
 for _,g in ipairs(groups) do if g.row==row then
  local m=self:Macro(sid,g.choices[1].id,plain)
  local normalized=ReboundCustomMacros:Normalize(body)
  if m and normalized and (normalized==m.body or normalized==m.previous) then return self:Representative(g) or g.choices[1].id,g end
 end end
end
-- Only known preparation actions are hidden in combat. Unknown/custom actions
-- remain visible; Healthstone, resurrection and combat potions are never inferred.
local preparation={ [698]=true,[6201]=true,[29893]=true,[43987]=true,[190336]=true,[11419]=true }
function api:Role(sid,row)
 if row.kind=='summonmount' or row.kind=='flyout' then return 'preparation' end
 if row.kind=='macro' then
  if row.name and (row.name:match('^RBM_%d+$') or row.name:match('^RBS_%x+$')) and row.body then
   local body=ReboundCustomMacros:Normalize(row.body)
   local cast=body:match('^#showtooltip[^\n]*\n/cast ([^\n]+)$')
   local safe=cast~=nil
   if cast then for branch in cast:gmatch('[^;]+') do
    if not branch:match('^%s*%[nomounted,nocombat[^%]]*%] [^/]+$') then safe=false end
   end end
   if safe then return 'preparation' end
  end
  return 'support'
 end
 local id=row.id
 if preparation[id] then return 'preparation' end
 if row.kind=='item' or id==-5512 then return 'support' end
 local d=ReboundPlannerData and ReboundPlannerData[sid]
 local g=self:Group(sid,id)
 if g then
  local common
  for _,c in ipairs(g.choices) do
   local r=d.actions[c.id] and d.actions[c.id].role or 'Optional'
   if common and common~=r then return 'support' end
   common=r
  end
  id=g.choices[1].id
 end
 local a=d and d.actions[id]
 local role=a and a.role
 if role=='Core' or role=='Frequent use' or role=='Area effect' or role=='Resource' or role=='Talent' and a.raid and a.raid<=22 then return 'core' end
 if role=='Cooldown' or role=='Artifact' or role=='Talent' and a.raid and a.raid>=39 or id==51271 or id==47568 then return 'cooldown' end
 return 'support'
end
