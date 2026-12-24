-- Slot planning and explicit key capture use the active action bar provider.
ReboundNativeWorkspace={}
local ui=ReboundNativeWorkspace
local guide=ReboundGuide
local pages={1,5,6,4,3,2}
local numberRow={'1','2','3','4','5','6','7','8','9','0','-','='}
local protectedKeys={}
for _,key in ipairs(numberRow)do protectedKeys[key]=true end
local commands={'ACTIONBUTTON','MULTIACTIONBAR2BUTTON','MULTIACTIONBAR1BUTTON','MULTIACTIONBAR4BUTTON','MULTIACTIONBAR3BUTTON','ELVUIBAR6BUTTON'}
local function copy(t)if type(t)~='table' then return t end;local r={};for k,v in pairs(t)do r[k]=copy(v)end;return r end
function guide:LiveBindingMap()
 local map={}
 if GetNumBindings and GetBinding then
  for i=1,GetNumBindings() do
   local binding={GetBinding(i)}
   for j=3,#binding do local key=binding[j];if key then map[key]=GetBindingAction(key) or '' end end
  end
 else
  for _,row in ipairs(self:Collect())do map[row.key]=GetBindingAction(row.key) or '' end
 end
 return map
end
local function isBarCommand(command)
 if ReboundBars and ReboundBars:Index(command) then return true end
 for _,prefix in ipairs(commands)do local n=tonumber(command:match('^'..prefix..'(%d+)$'));if n and n>=1 and n<=12 then return true end end
 return false
end
local function liveDraft()
 local d=copy(ReboundPlanner:Draft())
 -- Only current talents: this operation never learns a planned talent.
 d.plannedTalents=nil;d.talents={};d.talentSpells={};d.imported={}
 for row=1,7 do for col=1,3 do local _,_,_,chosen,_,id=GetTalentInfo(row,col,GetActiveSpecGroup and GetActiveSpecGroup() or 1);if chosen then d.talents[row]=id end end end
 return d
end
function guide:WorkspaceSpell(sid,row)
 local id=tonumber(self:WorkspaceIdentity(row):match('^spell:(%d+)$'))
 if not id and row.kind=='macro' and GetMacroSpell then
  local index=row.id or row.name and GetMacroIndexByName(row.name)
  if index and index>0 then
   local _,_,displayed=GetMacroSpell(index)
   if ReboundPlannerData[sid] and ReboundPlannerData[sid].actions[displayed] then id=displayed end
  end
 end
 return id
end
function guide:WorkspaceRole(sid,row)
 local id=self:WorkspaceSpell(sid,row)
 local canonical=id and {kind='spell',id=id} or row
 return ReboundActionSlots and ReboundActionSlots:Role(sid,canonical) or 'support'
end
function guide:WorkspaceUtility(sid,row,professions,hint)
 if row.kind=='macro' and row.body and (row.name=='RB_Use13' or row.name=='RB_Use14' or row.name=='RB_Trinkets') then return false end
 local identity=self:WorkspaceIdentity(row)
 local id=self:WorkspaceSpell(sid,row)
 -- Known spell semantics always win over old slot/draft metadata, including generated macros.
 if id then return (professions or {})[id]==true or self:WorkspaceRole(sid,row)=='preparation' end
 if identity=='item:5512' then return false end
 if row.kind=='summonmount' or row.kind=='flyout' or row.kind=='item' then return true end
 if self:WorkspaceRole(sid,row)=='preparation' then return true end
 return hint==true
end
function guide:WorkspaceCandidates()
 local d=liveDraft();local professions={}
 for _,a in ipairs(ReboundSpellbook:Collect())do if a.profession then professions[a.id]=true end end
 local rows,seen={},{}
 local keys={}
 for key,command in pairs(self:LiveBindingMap())do
  local a=self:ResolveWorkspaceBinding(command)
  if a and a.kind then local id=self:WorkspaceIdentity(a);keys[id]=keys[id] or {};keys[id][#keys[id]+1]=key end
 end
 local function add(row,utility)
  if not row or not row.kind then return end
  local identity=self:WorkspaceIdentity(row)
  if seen[identity] then return end
  row=copy(row);row.liveKeys=keys[identity] or {};table.sort(row.liveKeys)
  row.workspaceUtility=self:WorkspaceUtility(d.spec,row,professions,utility);row.clickOnly=true;seen[identity]=row;rows[#rows+1]=row
 end
 for slot=1,12 do
  local value=d.utility[slot]
  if type(value)=='table' then add(value,true)
  elseif type(value)=='string' then add(self:ResolveTravelMenu(value),true)
  elseif type(value)=='number' then add({kind='spell',id=value,name=GetSpellInfo(value)},true) end
 end
 -- Only confirmed profession/preparation actions go to the side; unknown combat actions stay central.
 local catalog=ReboundPlannerData[d.spec].actions
 for _,a in ipairs(ReboundPlanner:Actions(d))do
  if a.id>0 then
   local role=ReboundActionSlots and ReboundActionSlots:Role(d.spec,{kind='spell',id=a.id})
   add({kind='spell',id=a.id,name=a.name},not catalog[a.id] or role=='preparation')
  elseif a.id==-5512 then add({kind='item',id=5512,name='Healthstone'},false)
  elseif d.macroActions[a.id] then add(d.macroActions[a.id],true) end
 end
 -- Keep personal bar actions, including mounts/items/flyouts, even if absent from the catalog.
 -- Reserve every active-capable tier even when the currently selected choice is passive.
 for _,group in ipairs(ReboundActionSlots:Groups(d.spec))do
  local id=ReboundActionSlots:Representative(group) or group.choices[1].id
  add({kind='spell',id=id,name=GetSpellInfo(id)},false)
 end
 for _,row in ipairs(ReboundSpellbook.CollectFlyouts and ReboundSpellbook:CollectFlyouts() or {})do add(row,true) end
 for bar=1,6 do for button=1,12 do
  local a=self:ReadWorkspaceAction((pages[bar]-1)*12+button)
  add(a,bar==6 or a.kind=='summonmount' or a.kind=='item' and a.id~=5512)
 end end
 -- Only exact generated macros / spells participate. Personal macros keep their bodies.
 local compact,groups={},{}
 for _,row in ipairs(rows)do
  local id=tonumber(self:WorkspaceIdentity(row):match('^spell:(%d+)$'))
  local g=id and ReboundActionSlots:Group(d.spec,id)
  local macro=g and ReboundActionSlots:Macro(d.spec,id,function(spell)return self:SpellMacroBody(spell)end)
  if macro then
   local prior=groups[g.row]
   if prior then
    local have={};for _,key in ipairs(prior.liveKeys)do have[key]=true end
    for _,key in ipairs(row.liveKeys)do if not have[key] then prior.liveKeys[#prior.liveKeys+1]=key;have[key]=true end end
    table.sort(prior.liveKeys)
   else
    local representative=ReboundActionSlots:Representative(g) or id
    row.kind='spell';row.id=representative;row.name=GetSpellInfo(representative);row.body=nil
    row.workspaceUtility=self:WorkspaceUtility(d.spec,row,professions,false)
    groups[g.row]=row;compact[#compact+1]=row
   end
  else compact[#compact+1]=row end
 end
 rows=compact
 table.sort(rows,function(a,b)
  if a.workspaceUtility~=b.workspaceUtility then return not a.workspaceUtility end
  local ar=self:WorkspaceRole(d.spec,a)
  local br=self:WorkspaceRole(d.spec,b)
  local rank={core=1,support=2,cooldown=3,preparation=4}
  if (rank[ar] or 2)~=(rank[br] or 2) then return (rank[ar] or 2)<(rank[br] or 2) end
  local aid,bid=self:WorkspaceSpell(d.spec,a),self:WorkspaceSpell(d.spec,b)
  local ad,bd=catalog[aid],catalog[bid]
  local ap=ad and (ad[d.mode] or ad.raid) or 100
  local bp=bd and (bd[d.mode] or bd.raid) or 100
  if ap~=bp then return ap<bp end
  local an,bn=a.name or '',b.name or ''
  if an~=bn then return an<bn end
  return self:WorkspaceIdentity(a)<self:WorkspaceIdentity(b)
 end)
 return rows
end
function guide:WorkspaceActionKey(row)
 local id=tonumber(self:WorkspaceIdentity(row):match('^spell:(%d+)$'))
 local group=id and ReboundActionSlots:Group(ReboundActionSlots:Spec(),id)
 if group and ReboundActionSlots:Macro(group.spec,id,function(spell)return self:SpellMacroBody(spell)end) then return 'talent:'..group.row end
 if id then return 'spell:'..self:ActiveActionSpell(id) end
 return self:WorkspaceIdentity(row)
end
function guide:WorkspaceEquipment()
 return {{kind='macro',name='RB_Use13',body='#showtooltip 13\n/use 13',workspaceUtility=false},
 {kind='macro',name='RB_Use14',body='#showtooltip 14\n/use 14',workspaceUtility=false}}
end
-- Live Utility edits never spill into another button or apply unrelated drafts.
function guide:UtilityBound(i)
 if ReboundBars and GetBindingKey(ReboundBars:Command(6,i)) then return true end
 local cmd=commands[6]..i
 local click='CLICK ElvUI_Bar6Button'..i..':'
 if GetBindingKey(cmd) then return true end
 for _,command in pairs(self:LiveBindingMap())do
  if command==cmd or command:sub(1,#click)==click then return true end
 end
 return false
end
function guide:UtilityOwned(i,actual)
 local saved=self:GetState()
 local owned=saved.managedSlots and saved.managedSlots[12+i]
 return owned and actual.kind and saved.workspaceSideChoices and
  saved.workspaceSideChoices[i]==self:WorkspaceActionKey(actual) and
  self:WorkspaceIdentity(actual)==self:WorkspaceIdentity(owned)
end
function guide:UtilityRows(edit)
 local i,value,source=edit.button,edit.value,edit.source
 local function validate(index)
  if type(index)~='number' or index%1~=0 or index<1 or index>12 then error('Choose button 1-12.') end
  if self:UtilityBound(index) then error('Button '..index..' has a shortcut. Choose a free button.') end
 end
 validate(i)
 if source then
  validate(source)
  local from=self:ReadWorkspaceAction(12+source)
  if not self:UtilityOwned(source,from) then error('Only unchanged Rebound Utility actions can be moved or cleared.') end
  if value and self:WorkspaceActionKey(from)~=self:WorkspaceActionKey(edit.row) then error('Source changed. Select it again.') end
 end
 if not value then return {} end
 local old=self:ReadWorkspaceAction(12+i)
 if old.kind then error('Button '..i..' is occupied. Choose an empty button.') end
 local row=copy(edit.row)
 row.workspaceBar=6;row.workspaceButton=i;row.key='BAR:6:'..i
 row.liveKeys={};row.clickOnly=true
 return {row}
end
function ui:PlaceUtility(i,value,source)
 if InCombatLockdown() then error('Leave combat before editing Utility.') end
 local d=ReboundPlanner:Draft()
 local edit={button=i,value=copy(value),source=source}
 if value then
  if type(value)=='table' then edit.row=copy(ReboundCustomMacros:ValidateDefinition(value))
  elseif type(value)=='string' then edit.row=guide:ResolveTravelMenu(value)
  else edit.row={kind='spell',id=value,name=GetSpellInfo(value)} end
 else edit.source=i end
 self:WithWorkspace(function()guide:Setup()end,false,edit)
 if edit.source then d.utility[edit.source]=nil end
 if value then
  local identity=ReboundCustomMacros:UtilityIdentity(value)
  for slot,v in pairs(d.utility)do
   if ReboundCustomMacros:UtilityIdentity(v)==identity then d.utility[slot]=nil end
  end
  d.utility[i]=copy(value)
 end
end
function guide:WorkspaceRows()
 local occupied,present,reserved,upgrades={},{},{},{}
 local hud=self:PveProfile()
 local grid=hud and hud.reboundGridVersion==1 and hud.reboundHudBars
 if grid and hud.reboundShowSpare then grid={grid[1],grid[2],hud.reboundSpareBar} end
 for bar=1,6 do for button=1,12 do
  local slot=(pages[bar]-1)*12+button;local row=self:ReadWorkspaceAction(slot)
  if row.kind then
   occupied[slot]=true;present[self:WorkspaceActionKey(row)]=true
   local id=tonumber(self:WorkspaceIdentity(row):match('^spell:(%d+)$'))
   local group=id and ReboundActionSlots:Group(ReboundActionSlots:Spec(),id)
   if group and not (grid and bar==hud.reboundSpareBar) and not (row.kind=='macro' and row.name and row.name:match('^RB_T')) then
    local macro=ReboundActionSlots:Macro(group.spec,id,function(spell)return self:SpellMacroBody(spell)end)
    if macro then
     upgrades[#upgrades+1]={kind='macro',name=macro.name,body=macro.body,workspaceBar=bar,workspaceButton=button,key='BAR:'..bar..':'..button,clickOnly=true,liveKeys={},workspaceUpgrade=true}
    end
   end
  end
 end end
 -- A bound empty button is the player's reservation, not free space.
 for key,command in pairs(self:LiveBindingMap())do
  for bar,prefix in ipairs(commands)do
   if bar==6 and ReboundBars and ReboundBars:Index(command) and (not self.freshKeys or protectedKeys[key]) then reserved[12+ReboundBars:Index(command)]=true end
   local button=tonumber(command:match('^'..prefix..'(%d+)$'))
   if button and (not self.freshKeys or protectedKeys[key]) then reserved[(pages[bar]-1)*12+button]=true end
  end
 end
 local candidates=self:WorkspaceCandidates()
 for _,row in ipairs(self:WorkspaceEquipment())do candidates[#candidates+1]=row end
 local rows=upgrades;local overflow=self:GetState().workspaceUtilityOverflow
 for _,row in ipairs(candidates)do
  local identity=self:WorkspaceActionKey(row)
  if not present[identity] then
   local combatBars=ReboundBars and (overflow and {1,2,3,4} or {1,2,3,4,5}) or (overflow and {2,3,4} or {2,3,4,5})
   local bars=row.workspaceUtility and (overflow and {6,5} or {6}) or grid or combatBars
   local destination,index
   for _,bar in ipairs(bars)do
    for button=1,12 do local slot=(pages[bar]-1)*12+button
     if not occupied[slot] and not reserved[slot] and
      (not ReboundBars or not ReboundBars.Included or ReboundBars:Included(bar,button)) then
      destination,index=bar,button;break
     end
    end
    if destination then break end
   end
   if not destination then
    local hint=grid and not row.workspaceUtility and not hud.reboundShowSpare and ' Enable Spare bar for 12 more buttons.' or ''
    error((row.workspaceUtility and 'Utility' or 'Combat')..' capacity exceeded: no unbound empty slot for '..tostring(row.name or row.id)..'. Existing actions and keys are preserved; nothing applied.'..hint)
   end
   row.workspaceBar=destination;row.workspaceButton=index;row.key='BAR:'..destination..':'..index
   row.clickOnly=true;row.liveKeys={} -- Never transfer or invent a key in additive mode.
   occupied[(pages[destination]-1)*12+index]=true;present[identity]=true;rows[#rows+1]=row
  end
 end
 return rows
end
local function centerRow(bar)
 return 'BOTTOM,ElvUIParent,BOTTOM,0,'..(28+(bar-1)*38)
end
-- Old Rebound workspaces hid bar 1 behind bar 2. ACTIONBUTTON still fires
-- page 1 in normal play. Keep ElvUI's class and vehicle paging intact.
local function migrateMainBar(E)
 local db=E.data.profile
 local main=db.actionbar and db.actionbar.bar1
 if not main or E.data:GetCurrentProfile()~='Rebound'
  or main.visibility~='[vehicleui][possessbar][overridebar] show; hide' then return false end
 local movers=db.movers or {}
 db.movers=movers
 main.enabled=true;main.buttons=12;main.buttonsPerRow=12
 main.alpha=1;main.mouseover=false;main.inheritGlobalFade=false
 main.visibility='[petbattle] hide; show'
 movers.ElvAB_1=movers.ElvAB_1 or centerRow(1)
 if movers.ElvAB_1==centerRow(1) then
  for bar=2,5 do
   local key='ElvAB_'..bar
   if movers[key]==centerRow(bar-1) then movers[key]=centerRow(bar) end
  end
 end
 return true
end
-- Convert only matching Rebound rows, leaving personal movers and utility alone.
local function compactRows(E)
 local db=E.data.profile
 if E.data:GetCurrentProfile()~='Rebound' or not db.movers or not db.actionbar then return false end
 local changed=false
 for bar=1,5 do
  local row=db.actionbar['bar'..bar]
  local key='ElvAB_'..bar
  if row and row.buttonsize==32 and row.buttonspacing==3 and row.buttonsPerRow==12
    and db.movers[key]==centerRow(bar) then
   row.buttonsize=29;row.buttonspacing=2;db.movers[key]=guide:CompactRow(bar);changed=true
  end
 end
 return changed
end
-- Put ACTIONBUTTON1-12 nearest the character. Never exchange slot contents.
function guide:MainRowOnTop(db)
 if not db.movers or not db.actionbar then return false end
 local active={}
 local previous=db.reboundRowPositions or {}
 for bar=1,5 do
  local cfg=db.actionbar['bar'..bar]
  local key='ElvAB_'..bar
  local pos=db.movers[key]
  if cfg and cfg.enabled and pos and pos:match('^BOTTOM,ElvUIParent,BOTTOM,0,') then
   if pos~=(previous[key] or self:CompactRow(bar)) or cfg.buttonsize~=29 or cfg.buttonspacing~=2 or cfg.buttonsPerRow~=12 then return false end
   active[#active+1]=key
  end
 end
 if active[1]~='ElvAB_1' or #active<2 then return false end
 local changed=false
 for i,key in ipairs(active)do
  local pos=self:CompactRow(#active+1-i)
  if db.movers[key]~=pos then db.movers[key]=pos;changed=true end
  previous[key]=pos
 end
 db.reboundRowPositions=previous
 return changed
end
function guide:RepairWorkspaceBar()
 if ReboundBars then return end
 local E=ElvUI and ElvUI[1]
 if InCombatLockdown() or not E or not E.initialized or not E.data then return end
 local migrated=migrateMainBar(E)
 local compacted=compactRows(E)
 local reordered=E.data:GetCurrentProfile()=='Rebound' and self:MainRowOnTop(E.data.profile)
 if reordered or compacted or migrated then E:UpdateAll(true);self:Refresh() end
end
local migration=CreateFrame('Frame')
migration:RegisterEvent('PLAYER_ENTERING_WORLD')
migration:SetScript('OnEvent',function()
 C_Timer.After(0,function()
  if InCombatLockdown() then migration:RegisterEvent('PLAYER_REGEN_ENABLED');return end
  migration:UnregisterEvent('PLAYER_REGEN_ENABLED')
  guide:RepairWorkspaceBar()
 end)
end)
-- Reveal new destinations without changing personal paging or movers.
function guide:WorkspacePresentation(plan)
 if ReboundBars then return ReboundBars:Set(true) end
 local E=ElvUI[1];local db=E.data.profile
 local migrated=not plan.utilityOnly and migrateMainBar(E)
 for bar,count in pairs(plan.bars)do
  local config=db.actionbar['bar'..bar]
  if not config then error('ElvUI bar '..bar..' is unavailable.') end
  if not config.enabled then
   config.enabled=true;config.visibility='[petbattle] hide; show';config.alpha=1;config.mouseover=false;config.inheritGlobalFade=false
   config.paging={}
   if db.reboundCompact~=1 then
    config.buttonsPerRow=bar==6 and 4 or 12;config.buttonsize=bar==6 and 28 or 29;config.buttonspacing=bar==6 and 3 or 2
   end
   db.movers=db.movers or {}
   db.movers['ElvAB_'..bar]=db.movers['ElvAB_'..bar] or (bar==6 and 'BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-18,220' or self:CompactRow(bar))
  end
  config.buttons=math.max(config.buttons or 0,count)
  if bar==6 and self:PveProfile() then self:CombatUtility(db) end
  if plan.utilityOnly and bar==6 and E.data:GetCurrentProfile()=='Rebound' then
   config.visibility='[petbattle] hide; show';config.mouseover=false;config.inheritGlobalFade=false
   if (config.alpha or 1)<=.01 then config.alpha=.9 end
   config.buttons=12;config.paging={}
  end
 end
 if not plan.utilityOnly and E.data:GetCurrentProfile()=='Rebound' then self:MainRowOnTop(db) end
 if migrated or next(plan.bars)then E:UpdateAll(true)end
end
function guide:WorkspaceCoverage()
 local d=liveDraft();local expected,seen,professions={},{},{}
 local function identityOf(row)
  local identity=self:WorkspaceIdentity(row)
  local id=tonumber(identity:match('^spell:(%d+)$'))
  local group=id and ReboundActionSlots:Group(d.spec,id)
  if group and ReboundActionSlots:Macro(d.spec,id,function(spell)return self:SpellMacroBody(spell)end) then return 'talent:'..group.row end
  return identity
 end
 local function expect(row,utilityHint)
  local identity=identityOf(row)
  if not seen[identity] then seen[identity]=true;expected[#expected+1]={identity=identity,name=row.name or tostring(row.id),row=row,utilityHint=utilityHint} end
 end
 for _,a in ipairs(ReboundSpellbook:Collect())do if a.profession then professions[a.id]=true end end
 for _,a in ipairs(ReboundPlanner:Actions(d))do
  if a.id>0 then expect({kind='spell',id=a.id,name=a.name})
  elseif a.id==-5512 then expect({kind='item',id=5512,name='Healthstone'})
  elseif d.macroActions[a.id] then expect(d.macroActions[a.id],true) end
 end
 for _,row in ipairs(self:WorkspaceEquipment())do expect(row,false) end
 for _,value in pairs(d.utility)do
  if type(value)=='table' then expect(value,true)
  elseif type(value)=='number' then expect({kind='spell',id=value,name=GetSpellInfo(value)})
  elseif type(value)=='string' then local ok,row=pcall(self.ResolveTravelMenu,self,value);if ok then expect(row) end end
 end
 for _,row in ipairs(ReboundSpellbook.CollectFlyouts and ReboundSpellbook:CollectFlyouts() or {})do expect(row,true) end
 local locations,bound={},{}
 local E=not ReboundBars and ElvUI and ElvUI[1];local config=E and E.data and E.data.profile and E.data.profile.actionbar
 for bar=1,6 do for index=1,12 do
  local row=self:ReadWorkspaceAction((pages[bar]-1)*12+index)
  if row.kind then
   local identity=identityOf(row);local c=config and config['bar'..bar]
   local button=_G['ElvUI_Bar'..bar..'Button'..index];local panel=_G['ElvUI_Bar'..bar]
   local visible,reason=nil,'Visibility not available'
   if ReboundBars then button=ReboundBars:Button(bar,index);panel=button and button:GetParent() end
   if c and (c.enabled==false or type(c.buttons)=='number' and index>c.buttons) then visible=false;reason='Disabled / outside visible button count'
   elseif button and type(button.IsShown)=='function' then
    visible=button:IsShown()==true;reason=visible and 'Visible' or 'Hidden button'
    for _,surface in ipairs({button,panel})do
     if surface and type(surface.IsShown)=='function' and not surface:IsShown() then visible=false;reason='Hidden bar' end
     if surface and type(surface.GetEffectiveAlpha)=='function' then local alpha=surface:GetEffectiveAlpha();if type(alpha)=='number' and alpha<=.01 then visible=false;reason='Transparent bar' end end
    end
    if type(button.GetAction)=='function' then local kind,slot=button:GetAction();if kind=='action' and slot~=(pages[bar]-1)*12+index then visible=false;reason='Different action page' end end
   end
   locations[identity]=locations[identity] or {};locations[identity][#locations[identity]+1]={bar=bar,button=index,visible=visible,reason=reason}
  end
 end end
 for key,command in pairs(self:LiveBindingMap())do local ok,row=pcall(self.ResolveWorkspaceBinding,self,command);if ok and row and row.kind then bound[identityOf(row)]=true end end
 local report={total=#expected,missing={},hidden={},unknown={},unbound={},misplaced={}}
 for _,a in ipairs(expected)do
  local places=locations[a.identity] or {};local visible,unknown=false,false
  local utility=self:WorkspaceUtility(d.spec,a.row,professions,a.utilityHint)
  for _,place in ipairs(places)do
   visible=visible or place.visible==true;unknown=unknown or place.visible==nil
   local side=(place.bar==6 or place.bar==5 and self:GetState().workspaceUtilityOverflow)==true
   local choices=self:GetState().workspaceSideChoices
   local intentional=place.bar==6 and choices and choices[place.button]==a.identity
   if self:GetState().workspace and side~=utility and not intentional then report.misplaced[#report.misplaced+1]=a.name..' (bar '..place.bar..')' end
  end
  if #places==0 then report.missing[#report.missing+1]=a.name
  elseif not visible and unknown then report.unknown[#report.unknown+1]=a.name
  elseif not visible then report.hidden[#report.hidden+1]=a.name..' ('..places[1].reason..')' end
  if not bound[a.identity] then report.unbound[#report.unbound+1]=a.name end
 end
 local lines={'COVERAGE / '..report.total..' active or prepared actions'}
 for _,entry in ipairs({{'missing','MISSING FROM BARS'},{'hidden','NOT VISIBLE'},{'misplaced','WRONG SECTION'},{'unknown','VISIBILITY UNVERIFIED'},{'unbound','NO KEY (clickable if visible)'}})do
  local values=report[entry[1]];table.sort(values);lines[#lines+1]=entry[2]..': '..#values
  if #values>0 then lines[#lines+1]=table.concat(values,', ') end
 end
 report.text=table.concat(lines,'\n');return report
end
function guide:WorkspaceBindings(plan)
 -- Full read-only snapshot also makes intervening manual edits invalidate Preview.
 plan.clear={};plan.clearKeys={};plan.emptyKeys={}
 plan.backup.slots={};plan.backup.keys=self:LiveBindingMap()
 for slot=1,72 do plan.backup.slots[slot]=self:ReadWorkspaceAction(slot) end
 plan.freshKeys=self.freshKeys==true
 if plan.freshKeys then
  if not GetNumBindings or not GetBinding then error('A complete binding list is required to reset keys.') end
  local placed={}
  for _,row in pairs(plan.backup.slots)do
   if row.kind then placed[self:WorkspaceActionKey(row)]=true end
  end
  for _,row in ipairs(plan.rows)do placed[self:WorkspaceActionKey(row)]=true end
  for key,command in pairs(plan.backup.keys)do
   if protectedKeys[key] then -- Keep even a custom number-row binding.
   elseif isBarCommand(command) then plan.clearKeys[key]=true
   elseif command:match('^SPELL ') or command:match('^ITEM ') or command:match('^MACRO ') then
    local row=self:ResolveWorkspaceBinding(command)
    if row and row.id and placed[self:WorkspaceActionKey(row)] then plan.clearKeys[key]=true end
   end
  end
  plan.restoreNumbers={}
  for index,key in ipairs(numberRow)do
   local command=GetBindingAction(key) or ''
   plan.backup.keys[key]=command
   if command=='' then
    table.insert(plan.restoreNumbers,{key=key,command='ACTIONBUTTON'..index})
   end
  end
 end
 plan.utilityOverflow=self:GetState().workspaceUtilityOverflow==true
end
function ui:WithWorkspace(fn,fresh,edit)
 if self.busy then error('A bar operation is already running.') end
 self.busy=true;guide.requestedWorkspace=true;guide.freshKeys=fresh==true;guide.utilityEdit=edit
 local ok,result=pcall(fn)
 guide.requestedWorkspace=nil;guide.freshKeys=nil;guide.utilityEdit=nil;self.busy=false;self.refreshPending=true
 if not ok then error(result) end
 return result
end
function ui:Preview(fresh)
 local review=self:WithWorkspace(function()return guide:Preview()end,fresh)
 review.freshKeys=fresh==true
 return review
end
function ui:Apply(review)
 if not review then error('Preview the bar placement first.') end
 self:WithWorkspace(function()
  local before=review.freshKeys and guide:CaptureWorkspace()
  guide:Setup(nil,review)
  if before then
   ReboundPlannerDB.beforeFresh=ReboundPlannerDB.beforeFresh or {}
   local id=tostring(before.spec)..':'..before.set
   -- Repairing an older reset must not displace its undo snapshot.
   if review.resetCount>0 or not ReboundPlannerDB.beforeFresh[id] then ReboundPlannerDB.beforeFresh[id]=before end
  end
 end,review.freshKeys)
end
function ui:Bind()
 if InCombatLockdown() then error('Leave combat before binding.') end
 if ReboundBars then return ReboundBars:Bind() end
 local E=ElvUI and ElvUI[1];local AB=E and E:GetModule('ActionBars',true)
 if not AB or not AB.ActivateBindMode then error('ElvUI keybind mode is unavailable. Enable ElvUI action bars.') end
 if ElvUI_KeyBinder and ElvUI_KeyBinder.active then error('Finish the current ElvUI keybind session first.') end
 if self.frame then self.frame:Hide() end
 if ReboundPlannerFrame then ReboundPlannerFrame:Hide() end
 if ReboundCompactPlanner then ReboundCompactPlanner:Hide() end
 AB:ActivateBindMode()
end
local function scope()return tostring(GetSpecialization())..':'..GetCurrentBindingSet()end
function ui:Save()
 ReboundPlanner:Draft()
 local snapshot=guide:CaptureWorkspace()
 ReboundPlannerDB.nativeSnapshots=ReboundPlannerDB.nativeSnapshots or {}
 ReboundPlannerDB.nativeSnapshots[scope()]=snapshot
end
function ui:RestoreSaved(undo)
 local store=ReboundPlannerDB and ReboundPlannerDB[undo and 'beforeFresh' or 'nativeSnapshots']
 local saved=store and store[scope()]
 if not saved and undo then error('No Start fresh backup for this spec / binding set.') end
 if not saved then error('No saved native layout for this spec / binding set.') end
 guide:CheckProtectedSlots(saved)
 local before=guide:CaptureWorkspace();local restore=copy(saved)
 for key in pairs(before.keys)do if restore.keys[key]==nil then restore.keys[key]='' end end
 for key in pairs(restore.keys)do if before.keys[key]==nil then before.keys[key]='' end end
 local ok,err=pcall(guide.RestoreSnapshot,guide,restore)
 if not ok then local reverted,why=pcall(guide.RestoreSnapshot,guide,before);if not reverted then guide:GetState().recovery=before end;error(tostring(err)..(reverted and ' Previous layout restored.' or ' Recovery failed: '..tostring(why))) end
 guide:RepairWorkspaceBar()
end
local frame,status,preview,scroll,apply,coverage
local review;local restoring=false
local function menuState()
 if not ui.cancelPreview then return end
 local db=ReboundPlannerDB or {}
 local index=scope()
 ui.cancelPreview:SetShown(not not (review or restoring or scroll:IsShown()))
 ui.undoReset:SetShown(not not (db.beforeFresh and db.beforeFresh[index]))
 ui.restoreSaved:SetShown(not not (db.nativeSnapshots and db.nativeSnapshots[index]))
end
function ui:OpenTool(command)
 -- Legion moves registered handlers into SlashCmdList's __index proxy after
 -- the first chat command. pairs() alone cannot see already registered tools.
 local names={['/details']='DETAILS',['/exrt']='exrtSlash',['/dbm']='DEADLYBOSSMODS'}
 local handler=SlashCmdList and names[command] and SlashCmdList[names[command]]
 if type(handler)=='function' then
  if self.frame then self.frame:Hide() end
  handler(command=='/details' and 'options' or '');return
 end
 for name,handler in pairs(SlashCmdList or {})do
  for i=1,20 do
   local alias=_G['SLASH_'..name..i]
   if not alias then break end
   if alias==command and type(handler)=='function' then
    if self.frame then self.frame:Hide() end
    handler('');return
   end
  end
 end
 error('Tool is not loaded: '..command..'. Enable the compatible addon on this character.')
end
local function readOnlyText(parent,width)
 local child=CreateFrame('Frame',nil,parent);child:SetSize(width,1);child:EnableMouse(false)
 local text=child:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
 text:SetPoint('TOPLEFT',0,0);text:SetWidth(width);text:SetJustifyH('LEFT');text:SetJustifyV('TOP')
 child.SetText=function(self,value)
  text:SetText(value)
  local height=text:GetStringHeight();self:SetHeight(type(height)=='number' and math.max(1,height+16) or 1)
 end
 parent:SetScrollChild(child);return child
end
function ui:ShowError(err)
 self.lastError=tostring(err)
 review=nil;restoring=false
 if apply then apply:SetText('Add missing') end
 if preview then preview:SetText('ACTION STOPPED\n\n'..self.lastError..'\n\nCancel preview returns to the dashboard. A failed preview does not apply bars.');scroll:SetVerticalScroll(0);scroll:Show() end
 if status then status:SetText('Action stopped. Full details are shown below; you can cancel or retry.') end
 print('Rebound: '..self.lastError)
end
function ui:Refresh()
 if not frame then return end
 if self.busy then self.refreshPending=true;return end
 menuState()
 self.coverage=guide:WorkspaceCoverage();if coverage then coverage:SetText(self.coverage.text) end
end
function ui:ShowTools()
 if ReboundBars and ReboundBars.binding then error('Save or cancel binding mode before reopening Rebound.') end
 if InCombatLockdown() then error('Open Rebound outside combat.') end
 if ReboundBridgeFrame then ReboundBridgeFrame:Hide() end
 if ReboundPlannerFrame then ReboundPlannerFrame:Hide() end
 if ReboundCompactPlanner then ReboundCompactPlanner:Hide() end
 ReboundPlanner:Draft()
 if not frame then
  frame=CreateFrame('Frame','ReboundNativeWorkspaceFrame',UIParent);self.frame=frame
  frame:SetSize(940,660);frame:SetPoint('CENTER');frame:SetFrameStrata('FULLSCREEN_DIALOG');frame:EnableMouse(true);frame:SetClampedToScreen(true);ReboundUI:Panel(frame)
  local title=frame:CreateFontString(nil,'OVERLAY','GameFontHighlightLarge');title:SetPoint('TOPLEFT',20,-18);title:SetText('REBOUND / CONTROL CENTER   |cff90aaba'..(GetAddOnMetadata and GetAddOnMetadata('ReboundBridge','Version') or '')..'|r')
  status=frame:CreateFontString(nil,'OVERLAY','GameFontHighlight');status:SetPoint('TOPLEFT',20,-58);status:SetSize(900,48);status:SetJustifyH('LEFT')
  local function button(text,x,y,w,fn)
   local b=ReboundUI:NewButton(frame);b:SetFrameLevel(frame:GetFrameLevel()+(y<=-250 and 10 or 50));b:SetPoint('TOPLEFT',x,y);b:SetSize(w,32);b:SetText(text);ReboundUI:MenuIcon(b,text)
   b:SetScript('OnClick',function()local ok,err=pcall(fn);if not ok then self:ShowError(err) end;menuState() end);return b
  end
  local close=ReboundUI:NewButton(frame);close:SetFrameLevel(frame:GetFrameLevel()+50);close:SetPoint('TOPRIGHT',-5,-5);ReboundUI:Close(close,frame)
  apply=button('Add missing',20,-114,170,function()
   if restoring then self:RestoreSaved(restoring=='undo');restoring=false;review=nil;scroll:Hide();apply:SetText('Add missing');self:Refresh();status:SetText('Saved layout restored.');return end
   if review then
    self:Apply(review);review=nil;scroll:Hide();apply:SetText('Add missing');self:Refresh()
    status:SetText('Bars ready. Choose Bind on bars, hover a button and press a key. Save to apply.')
    return
   end
   review=nil;local prepared=self:Preview();preview:SetText(prepared.text);scroll:SetVerticalScroll(0);scroll:Show();review=prepared;apply:SetText('Apply additions');status:SetText('Review placement below. Only missing actions are added to empty unbound slots. Existing actions, keys and layout stay unchanged.')
  end)
  button('Start fresh',202,-114,170,function()
   restoring=false;review=nil
   local prepared=self:Preview(true)
   preview:SetText(prepared.text);scroll:SetVerticalScroll(0);scroll:Show();review=prepared
   apply:SetText('Apply reset')
   local affected=GetCurrentBindingSet()==1 and 'ACCOUNT-WIDE / all characters' or 'This character / all specs'
   status:SetText(affected..' - Clear '..prepared.resetCount..' shortcuts. Keep movement and plain 1-0, - and =. Restore unused number keys to bar 1. Review below before applying.')
  end)
  self.undoReset=button('Undo reset',384,-162,170,function()
   restoring='undo';review=nil;scroll:Hide();apply:SetText('Confirm undo')
   status:SetText('Restore bars, keys and layout from before the last reset? Later edits will be replaced. Click Confirm undo at the top left.')
  end)
  button('Bind on bars',384,-114,170,function()self:Bind()end)
  button('Mounts / Utility',202,-162,170,function()
   frame:Hide();ReboundPlanner:ShowEditor();ReboundPlannerFrame:Hide()
   ReboundPlanner:ShowUtility(function()self:Show()end)
  end)
  button('Save layout',566,-114,170,function()self:Save();status:SetText('Current bars, unbound actions, keys and layout saved for this spec / binding set.')end)
  button('Import / tools',748,-114,170,function()frame:Hide();ReboundBridgeFrame:Show()end)
  button('Back',748,-12,144,function()frame:Hide();self:Show()end)
  button('WeakAuras',20,-162,170,function()frame:Hide();ReboundAuras:ShowUI()end)
  self.restoreSaved=button('Restore saved',566,-162,170,function()restoring=true;review=nil;scroll:Hide();apply:SetText('Restore saved');status:SetText('Restore this spec / binding set snapshot? Click Restore saved at the top left to confirm.')end)
  self.cancelPreview=button('Cancel preview',748,-162,170,function()restoring=false;review=nil;scroll:Hide();apply:SetText('Add missing');status:SetText('Preview cancelled. No changes made.')end)
  local function description(text,x,y,width,height)
   local label=frame:CreateFontString(nil,'OVERLAY','GameFontHighlight')
   label:SetPoint('TOPLEFT',x,y);label:SetSize(width,height);label:SetJustifyH('LEFT');label:SetJustifyV('TOP');label:SetText(text)
  end
  description('CURRENT CHARACTER / ACTION COVERAGE',20,-216,570,24)
  local audit=CreateFrame('ScrollFrame',nil,frame,'UIPanelScrollFrameTemplate');audit:SetPoint('TOPLEFT',20,-250);audit:SetSize(560,330)
  coverage=readOnlyText(audit,540)
  description('COMBAT TOOLS',630,-216,268,24)
  button('Group tools',630,-250,268,function()ReboundGroupTools:Show();frame:Hide()end)
  button('Details',630,-292,268,function()self:OpenTool('/details')end)
  button('Boss mods',630,-334,268,function()ReboundTimerTools:Show();frame:Hide()end)
  button('BigWigs style',630,-376,268,function()ReboundMatte:Open()end)
  scroll=CreateFrame('ScrollFrame',nil,frame,'UIPanelScrollFrameTemplate');scroll:SetPoint('TOPLEFT',20,-212);scroll:SetSize(878,380);scroll:SetFrameLevel(frame:GetFrameLevel()+30);ReboundUI:Panel(scroll);scroll:SetBackdropColor(.035,.05,.065,1)
  preview=readOnlyText(scroll,860);scroll:Hide()
  local hint=frame:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');hint:SetPoint('BOTTOMLEFT',20,20);hint:SetSize(900,35);hint:SetJustifyH('LEFT');hint:SetText('Choose Back to unlock and arrange frames. Restoring a saved layout replaces later edits.')
  frame:RegisterEvent('UPDATE_BINDINGS');frame:RegisterEvent('ACTIONBAR_SLOT_CHANGED');frame:RegisterEvent('SPELLS_CHANGED');frame:RegisterEvent('PLAYER_SPECIALIZATION_CHANGED')
  frame:SetScript('OnEvent',function()self.refreshPending=true end)
  local elapsedSinceRefresh=0
  frame:SetScript('OnUpdate',function(_,elapsed)
   elapsedSinceRefresh=elapsedSinceRefresh+elapsed
   if not self.busy and (self.refreshPending and elapsedSinceRefresh>=.15 or elapsedSinceRefresh>=1) then
    elapsedSinceRefresh=0;self.refreshPending=false
    local ok,err=pcall(self.Refresh,self);if not ok then self:ShowError(err) end
   end
  end)
 end
 review=nil;restoring=false;scroll:Hide();apply:SetText('Add missing')
 if GetScreenWidth then frame:SetScale(math.min(1,(GetScreenWidth()-40)/940,(GetScreenHeight()-40)/660)) end
 status:SetText('Add missing keeps existing actions and keys. Start fresh previews an action key reset.')
 self:Refresh();frame:Show();frame:Raise()
end
-- Keep planning, imports and recovery off the everyday layout menu.
function ui:Show()
 if not ReboundBars or not ReboundHUD or not ReboundHUD.Unlock then return self:ShowTools() end
 if InCombatLockdown() or ReboundBars.binding then return end
 if ReboundPreferences then
  if ReboundPreferences.deadline then ReboundPreferences:Cancel() end
  if ReboundPreferences.panel then ReboundPreferences.panel:Hide() end
  if ReboundPreferences.box then ReboundPreferences.box:Hide() end
 end
 if frame then frame:Hide() end
 if ReboundBridgeFrame then ReboundBridgeFrame:Hide() end
 if ReboundHUD.draft then ReboundHUD:Unlock();return end
 local p=ReboundQuickMenu
 if not p then
  p=CreateFrame('Frame','ReboundQuickMenu',UIParent)
  p:SetSize(318,260);p:SetPoint('CENTER');p:SetFrameStrata('FULLSCREEN_DIALOG')
  p:EnableMouse(true);p:SetClampedToScreen(true);p:SetMovable(true)
  local grip=CreateFrame('Frame',nil,p)
  grip:SetPoint('TOPLEFT');grip:SetSize(275,38);grip:EnableMouse(true);grip:RegisterForDrag('LeftButton')
  grip:SetScript('OnDragStart',function()p:StartMoving()end)
  grip:SetScript('OnDragStop',function()p:StopMovingOrSizing()end)
  ReboundUI:Panel(p)
  local title=p:CreateFontString(nil,'OVERLAY','GameFontNormalLarge')
  title:SetPoint('TOPLEFT',16,-14);title:SetText('REBOUND')
  local close=ReboundUI:NewButton(p);close:SetPoint('TOPRIGHT',-6,-7);ReboundUI:Close(close,p)
  local function choice(key,label,x,y,w,fn)
   local b=ReboundUI:NewButton(p)
   b:SetFrameLevel(p:GetFrameLevel()+5);b:EnableMouse(true);b:RegisterForClicks('LeftButtonUp')
   b:SetPoint('TOPLEFT',x,-y);b:SetSize(w,32);b:SetText(label)
   b:SetScript('OnClick',function()
    if InCombatLockdown() then return end
    p:Hide()
    local ok,err=pcall(fn)
    if not ok then print('Rebound: '..tostring(err));p:Show() end
   end)
   p[key]=b
  end
  choice('unlock','Unlock UI',14,46,290,function()ReboundHUD:Unlock()end)
  p.unlock:SetBackdropColor(.06,.32,.31,1)
  local hint=p:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
  hint:SetPoint('TOP',0,-85);hint:SetText('Drag to move. Right-click for settings.')
  choice('bars','Enable bars',14,114,142,function()guide:SelectCompact(ReboundBars.running==true);self:Show()end)
  choice('bind','Bind on bars',162,114,142,function()ReboundBars:Bind()end)
  choice('compact','Compact PvE',14,154,142,function()ReboundHUD:Unlock('compact')end)
  choice('auras','WeakAuras',162,154,142,function()ReboundAuras:ShowUI()end)
  choice('settings','Settings',14,205,142,function()ReboundPreferences:Open()end)
  choice('tools','Actions & tools',162,205,142,function()self:ShowTools()end)
  p:RegisterEvent('PLAYER_REGEN_DISABLED')
  p:SetScript('OnEvent',function()p:Hide()end)
 end
 p.bars:SetText(ReboundBars.running and 'Restore bars' or 'Enable bars')
 p:Show();p:Raise()
end
function ReboundPlanner:Show()ui:Show()end


-- Mirror actual action pages. No secure buttons, keyboard capture or slot writes.
function ui:HudSlots(bars)
 local slots,seen={},{}
 for _,bar in ipairs(bars) do
  for index=1,12 do
   local button=_G['ElvUI_Bar'..bar..'Button'..index]
   local slot=(pages[bar]-1)*12+index
   if button and button.GetAction then
    local kind,value=button:GetAction()
    if kind=='action' and type(value)=='number' then slot=value end
   end
   local kind,id=GetActionInfo(slot)
   if kind=='spell' or kind=='macro' or kind=='item' then
    local identity=kind..':'..tostring(id)
    if kind=='macro' and GetMacroSpell then
     local _,_,spell=GetMacroSpell(id)
     if spell and spell>0 then identity='spell:'..spell end
    end
    if not seen[identity] and GetActionTexture(slot) then
     seen[identity]=true;slots[#slots+1]=slot
     if #slots==14 then return slots end
    end
   end
  end
 end
 return slots
end
local function createHud()
 local root=CreateFrame('Frame','ReboundCombatHUD',UIParent)
 root:SetSize(256,72);root:SetFrameStrata('LOW');root:EnableMouse(false)
 root.cells={}
 for i=1,14 do
  local cell=CreateFrame('Frame',nil,root)
  cell:SetSize(35,35);cell:EnableMouse(false)
  local edge=cell:CreateTexture(nil,'BACKGROUND');edge:SetAllPoints();edge:SetColorTexture(.02,.02,.02,.98)
  local icon=cell:CreateTexture(nil,'ARTWORK');icon:SetPoint('TOPLEFT',1,-1);icon:SetPoint('BOTTOMRIGHT',-1,1);icon:SetTexCoord(.075,.925,.075,.925)
  local cd=CreateFrame('Cooldown',nil,cell,'CooldownFrameTemplate')
  cd:SetAllPoints(icon);cd:EnableMouse(false);cd:SetDrawEdge(false)
  if cd.SetHideCountdownNumbers then cd:SetHideCountdownNumbers(true) end
  local labels=CreateFrame('Frame',nil,cell);labels:SetAllPoints();labels:SetFrameLevel(cd:GetFrameLevel()+2)
  local count=labels:CreateFontString(nil,'OVERLAY','NumberFontNormalSmall')
  count:SetPoint('BOTTOMRIGHT',-2,2);count:SetTextColor(1,1,1)
  local time=labels:CreateFontString(nil,'OVERLAY','NumberFontNormal')
  time:SetPoint('TOPLEFT',2,-3);time:SetTextColor(1,.87,.53)
  cell.icon=icon;cell.cooldown=cd;cell.count=count;cell.time=time
  root.cells[i]=cell
 end
 root:Hide()
 return root
end
local function refreshHud(root,db)
 local slots=ui:HudSlots(db.reboundHudBars)
 root:ClearAllPoints();root:SetPoint('TOP',UIParent,'BOTTOM',0,db.reboundHudTop)
 for i,cell in ipairs(root.cells) do
  local slot=slots[i];cell.slot=slot;cell.start=nil;cell.duration=nil
  if slot then
   local n=math.min(7,#slots-(i>7 and 7 or 0))
   cell:ClearAllPoints();cell:SetPoint('TOP',root,'TOP',((i-1)%7-(n-1)/2)*37,i>7 and -37 or 0)
   cell.icon:SetTexture(GetActionTexture(slot));cell:Show()
  else cell:Hide() end
 end
 root:SetShown(#slots>0)
end
local function tickHud(root)
 local now=GetTime()
 for _,cell in ipairs(root.cells) do
  local slot=cell.slot
  if slot then
   local start,duration,enabled=GetActionCooldown(slot)
   local charges,maxCharges,chargeStart,chargeDuration=GetActionCharges(slot)
   local multi=maxCharges and maxCharges>1 and charges~=nil
   if multi and charges<maxCharges and chargeDuration and chargeDuration>0 and (duration or 0)<=1.6 then
    start,duration,enabled=chargeStart,chargeDuration,1
   end
   start=start or 0;duration=duration or 0
   if enabled==0 then start,duration=0,0 end
   if cell.start~=start or cell.duration~=duration then
    cell.cooldown:SetCooldown(start,duration);cell.start=start;cell.duration=duration
   end
   local remain=math.ceil(start+duration-now)
   cell.time:SetText(duration>1.6 and remain>0 and (remain>=60 and math.ceil(remain/60)..'m' or tostring(remain)) or '')
   local count=multi and charges or GetActionCount(slot) or 0
   cell.count:SetText((multi or count>1) and tostring(count) or '')
   local usable,resource=IsUsableAction(slot)
   cell.icon:SetDesaturated(not usable and not resource or (duration>1.6 and remain>0 and not (multi and charges>0)))
   cell.icon:SetVertexColor(resource and .45 or 1,resource and .65 or 1,1)
  end
 end
end
if GetActionTexture and GetActionCooldown and GetActionCharges and IsUsableAction then
 local watcher=CreateFrame('Frame')
 local root,active,dirty,elapsed,rescan=nil,nil,true,0,0
 for _,event in ipairs({'PLAYER_ENTERING_WORLD','ACTIONBAR_SLOT_CHANGED','ACTIONBAR_PAGE_CHANGED','UPDATE_MACROS','SPELLS_CHANGED','PLAYER_SPECIALIZATION_CHANGED','UPDATE_BONUS_ACTIONBAR'}) do watcher:RegisterEvent(event) end
 watcher:SetScript('OnEvent',function()dirty=true end)
 watcher:SetScript('OnUpdate',function(_,dt)
  elapsed=elapsed+dt;if elapsed<.1 then return end
  rescan=rescan+elapsed;elapsed=0
  local E=not ReboundBars and ElvUI and ElvUI[1];local db=E and E.data and E.data.profile
  if not db or db.reboundCompact~=1 or db.reboundPve or not db.reboundHudBars or E.data:GetCurrentProfile()~='Rebound Compact'
    or (C_PetBattles and C_PetBattles.IsInBattle()) or UnitHasVehicleUI('player')
    or (HasOverrideActionBar and HasOverrideActionBar()) or (HasPossessBar and HasPossessBar()) then
   if root and active then root:Hide() end;active=nil;return
  end
  if not root then root=createHud() end
  if active~=db or dirty or rescan>=2 then
   refreshHud(root,db);active=db;dirty=false;rescan=0
  end
  if root:IsShown() then tickHud(root) end
 end)
end
