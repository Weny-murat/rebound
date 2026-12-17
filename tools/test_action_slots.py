"""All-spec talent slot and native role layout regressions; mocked Legion, not live."""
from pathlib import Path
import runpy
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/test_planner_sets.py'))['lua']
for name in ['ActionSlots.lua']:
 lua.execute((ROOT/'addon/ReboundBridge'/name).read_text(encoding='utf-8'))
lua.execute(r"""
local names={}
for _,catalog in pairs(ReboundPlannerData)do for id,a in pairs(catalog.actions)do names[id]=a.name end end
function GetSpellInfo(id)return names[id] or ('Spell '..tostring(id)),nil,'icon' end
local specs,groups,long=0,0,{}
for sid in pairs(ReboundPlannerData)do
 specs=specs+1
 local gs=ReboundActionSlots:Groups(sid)
 for _,g in ipairs(gs)do
  groups=groups+1
  local plain=function(id)return ReboundGuide:SpellMacroBody(id)end
  local macro,err=ReboundActionSlots:Macro(sid,g.choices[1].id,plain)
  if not macro then long[#long+1]=sid..':'..g.row..' '..tostring(err)
  else
   assert(#macro.body<=255 and macro.body:find('[talent:',1,true))
   for _,choice in ipairs(g.choices)do assert(macro.body:find('talent:'..g.row..'/'..choice.col,1,true))end
  end
  -- Every active choice can inherit a locked slot without reserving another key.
  for _,choice in ipairs(g.choices)do
   local first=g.choices[1].id
   local d={spec=sid,talents={[g.row]=choice.talent},bindings={[first]='SHIFT-E'},locks={[first]=true},included={}}
   ReboundPlanner:SyncTalentSlots(d,{{id=choice.id}})
   assert(d.bindings[choice.id]=='SHIFT-E' and d.locks[choice.id])
   local n=0;for _ in pairs(d.bindings)do n=n+1 end;assert(n==1)
  end
 end
end
assert(specs==36)
assert(#long==0,table.concat(long,'; '))
names[219272]='Demon Skin'
for _,sid in ipairs({265,266,267}) do
 local function plain(id)return ReboundGuide:SpellMacroBody(id) end
 local m=ReboundActionSlots:Macro(sid,108416,plain)
 assert(m.body==ReboundActionSlots:Macro(sid,111400,plain).body)
 assert(m.name=='RB_T'..sid..'R5')
 assert(m.body:match('^#showtooltip %[talent:5/1%] Demon Skin;'))
 assert(m.body:match('/cast (.*)')=='[talent:5/2] Burning Rush; [talent:5/3] Dark Pact')
end
-- Passive selections retain their reservation; explicit different keys survive.
local g=ReboundActionSlots:Group(267,6789)
assert(g and #g.choices>=2)
local d={spec=267,talents={},bindings={[6789]='Q'},locks={[6789]=true},included={}}
ReboundPlanner:SyncTalentSlots(d,{})
assert(d.bindings[6789]=='Q')
d.talents[g.row]=g.choices[1].talent;d.bindings={[g.choices[1].id]='Q',[g.choices[2].id]='E'};d.included={[g.choices[1].id]=true,[g.choices[2].id]=true}
ReboundPlanner:SyncTalentSlots(d,{{id=g.choices[1].id}})
assert(d.bindings[g.choices[2].id]=='E')
assert(ReboundActionSlots:Role(267,{kind='item',id=5512})=='support')
assert(ReboundActionSlots:Role(267,{kind='spell',id=20707})=='support')
assert(ReboundActionSlots:Role(267,{kind='spell',id=698})=='preparation')
assert(ReboundActionSlots:Role(267,{kind='macro',name='User',body='/use 13'})=='support')
assert(ReboundActionSlots:Role(267,{kind='macro',name='RBM_123',body='#showtooltip Mount\n/cast [nomounted,nocombat] Mount'})=='preparation')
""")

lua.execute(r"""
-- V5 transport survives editing, including a passive choice with the key reserved.
function GetSpecializationInfo()return 267 end
ReboundPlannerDB=nil
local p=ReboundPlanner;local d=p:Draft();d.movement={};d.bindings={};d.locks={};d.included={};d.utility={};d.macroActions={};d.mouseover=false
local g=ReboundActionSlots:Group(267,6789)
d.bindings[6789]='Q';d.locks[6789]=true;d.talents[g.row]=g.choices[2].talent;d.talentSpells[g.row]=g.choices[2].talent
local payload=p:Export(d,{{id=6789}})
assert(payload:find('CUSTOM:',1,true) and payload:find('LAYOUT:ROLE',1,true))
local set=ReboundLoadouts:Decode(payload);set.planner=d;set.mouseover=false
local loaded=p:LoadSet(set)
assert(loaded.bindings[6789]=='Q' and not next(loaded.macroActions))
d.talents[g.row]=nil;d.talentSpells[g.row]=nil
payload=p:Export(d,{})
assert(payload:find('CUSTOM:',1,true))
""")

print('PASS: all 36 specs, talent macro size/conditions, slot/lock transfer, passive reservations, manual keys and combat utility safety.')

# Exercise native placement, actual macro creation, visibility and rollback together.
native=runpy.run_path(str(ROOT/'tools/test_native_workflows.py'))['lua']
for name in ['PlannerData.lua','ActionSlots.lua']:
 native.execute((ROOT/'addon/ReboundBridge'/name).read_text(encoding='utf-8'))
native.execute(r"""
fresh();ReboundSettings.nativeMouseover=false
function GetSpecializationInfo()return 267 end
local names,ids={},{}
for _,catalog in pairs(ReboundPlannerData)do for id,a in pairs(catalog.actions)do names[id]=a.name;ids[a.name]=id end end
function GetSpellInfo(id)local n=type(id)=='number' and id or ids[id];return names[n],nil,'icon',nil,nil,nil,n end
function IsPlayerSpell(id)return true end
function IsSpellKnown(id)return true end
function GetTalentInfo(row,col)return row*10+col,'Talent',nil,col==2,true end
function SetBinding(k,c)bindings[k]=c;return true end
function UnregisterStateDriver(frame)frame.driver=nil end
local function row(id,key)return {kind='spell',id=id,name=GetSpellInfo(id),key=key}end
local rows={row(29722,'S'),row(6789,'Q'),row(698,'ALT-G'),row(20707,'SHIFT-E')}
local plan=ReboundGuide:Plan(rows)
assert(plan.roleLayout)
local ordered=ReboundGuide:Plan({row(29722,'1'),row(6789,'2'),row(20707,'3'),row(698,'SHIFT-3')})
assert(ordered.rows[1].bar==2 and ordered.rows[1].slot==49)
assert(ordered.rows[2].bar==2 and ordered.rows[2].slot==50)
assert(ordered.rows[3].bar==2 and ordered.rows[3].slot==51)
assert(ordered.rows[4].bar==3 and ordered.rows[4].slot==63)
assert(plan.rows[1].bar==2 and plan.rows[2].bar==2 and plan.rows[3].bar==4 and plan.rows[4].bar==3,table.concat({plan.rows[1].bar,plan.rows[2].bar,plan.rows[3].bar,plan.rows[4].bar},',')..' core role '..ReboundPlannerData[267].actions[29722].role)
assert(plan.rows[2].name=='RB_T267R3' and plan.rows[2].body:find('talent:3/3',1,true))
-- Bind and apply through real Setup; the conditional macro stays the same on talent change.
slots={};bindings={S='SPELL Incinerate',Q='SPELL Mortal Coil',['ALT-G']='SPELL Ritual of Summoning',['SHIFT-E']='SPELL Soulstone'}
ReboundGuide:Setup()
local index=GetMacroIndexByName('RB_T267R3');assert(index>0)
local old=macros[index].body
local before=bindings.Q
function GetTalentInfo(row,col)return row*10+col,'Talent',nil,col==3,true end
ReboundGuide:Setup()
assert(GetMacroIndexByName('RB_T267R3')==index and macros[index].body==old and bindings.Q==before)
assert(not ElvUI[1].data.profile.actionbar.bar4.visibility:find('[combat]',1,true))
assert(ElvUI[1].data.profile.actionbar.bar2.alpha==1)
assert(ElvUI[1].data.profile.actionbar.bar1.alpha==.85)
-- Mixed utility keeps combat rez visible; only the mount gets a secure combat gate.
local mount={kind='macro',name='RBM_123',body='#showtooltip Mount\n/cast [nomounted,nocombat] Mount'}
CreateMacro(mount.name,'icon',mount.body,true)
ElvUI_Bar6Button1=setmetatable({Show=function(self)self.shown=true end},{__index=ElvUI_Bar2Button6})
ElvUI_Bar6Button2=setmetatable({Show=function(self)self.shown=true end},{__index=ElvUI_Bar2Button6})
ReboundGuide.requestedUtility={[1]=mount,[2]=20707}
local utility=ElvUI[1].data.profile.actionbar.bar6
utility.visibility='hide';utility.mouseover=true;utility.inheritGlobalFade=true;utility.buttons=1
ReboundGuide:Setup();ReboundGuide.requestedUtility=nil
assert(utility.enabled and utility.buttons==12 and not utility.mouseover and not utility.inheritGlobalFade)
assert(utility.visibility=='[petbattle] hide; show')
assert(ReboundGuide.preparationDrivers[1]==ElvUI_Bar6Button1 and not ReboundGuide.preparationDrivers[2])
assert(ElvUI_Bar6Button1.visibility:find('[combat]',1,true))
-- A personal edit is not reinterpreted/replaced as a managed talent macro.
macros[index].body='/say personal'
local edited=ReboundGuide:Plan()
local kept=false;for _,r in ipairs(edited.rows)do if r.key=='Q' then assert(r.body=='/say personal');kept=true end end;assert(kept)
ReboundGuide:Restore()
assert(current=='Original')
local oldEdit,oldTalent,oldAction,oldPlayer,oldKnown=EditMacro,GetTalentInfo,GetActionInfo,IsPlayerSpell,IsSpellKnown
fresh()
names[219272]='Demon Skin'
ReboundGuide:GetState().native=true
local m=ReboundActionSlots:Macro(267,108416,function(id)return ReboundGuide:SpellMacroBody(id)end)
local slot=CreateMacro(m.name,'INV_Misc_QuestionMark',m.previous..'\n',true)
function EditMacro(id,name,icon,body)assert(id==slot and not combat);macros[id].body=body end
combat=true;ReboundGuide:RefreshAdaptiveMacros();assert(macros[slot].body~=m.body)
combat=false;ReboundGuide:RefreshAdaptiveMacros();assert(macros[slot].body==m.body)
function GetTalentInfo(row,col)return 1,nil,nil,col==1 end
function GetActionInfo()return 'macro',slot end
function IsPlayerSpell()return false end
function IsSpellKnown()return false end
assert(not ReboundGuide:IsUnlearned(1))
macros[slot].body=m.previous..'\n/stopmacro'
ReboundGuide:RefreshAdaptiveMacros();assert(macros[slot].body:find('stopmacro'))
EditMacro,GetTalentInfo,GetActionInfo,IsPlayerSpell,IsSpellKnown=oldEdit,oldTalent,oldAction,oldPlayer,oldKnown
fresh()
""")
print('PASS: role native setup, dynamic talent macro reuse, stable key/slot, safe personal edits, preparation visibility and original profile restore.')
