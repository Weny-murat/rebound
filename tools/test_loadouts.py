"""Saved PvE sets, talent confirmation, restrictions and import envelope tests."""
import pathlib
import runpy

ROOT = pathlib.Path(__file__).resolve().parent.parent
lua = runpy.run_path(str(ROOT / 'tools/test_native_workflows.py'))['lua']
lua.execute('''
selected={}; for row=1,7 do selected[row]=1 end
allowed=true; learnImmediately=true; learnedCalls=0
function GetActiveSpecGroup() return 1 end
function GetTalentInfo(row,col)
 return 1000+row*10+col,'Talent',nil,selected[row]==col,true,2000+row*10+col
end
function GetTalentInfoByID(id) return id,'Talent',nil,false,allowed end
function LearnTalent(id)
 learnedCalls=learnedCalls+1
 if learnImmediately then local value=id-1000; selected[math.floor(value/10)]=value%10 end
end
''')
lua.execute((ROOT / 'addon/ReboundBridge/Loadouts.lua').read_text(encoding='utf-8'))
lua.execute('''
fresh(); ReboundLoadoutDB=nil
local api=ReboundLoadouts
local source='REBOUND_SET:1:70305\\nSPEC:261\\nNAME:4D2B\\nTALENT:1:2012\\nBINDINGS\\nREBOUND:1:70305\\n99=E'
local mythic=api:Decode(source); assert(mythic.name=='M+' and mythic.talents[1]==2012)
assert(not pcall(api.Decode,api,source:gsub('TALENT:1:2012','TALENT:1:2012\\nTALENT:1:2013')))
assert(not pcall(api.Decode,api,source:gsub('NAME:4D2B','NAME:ZZ')))
mythic.native=false; mythic.mouseover=false
api:Save('M+',mythic)
local raid=api:Decode('REBOUND:1:70305\\n10=E'); raid.name='Raid'; raid.native=false; raid.mouseover=false
api:Save('Raid',raid)
mythic=ReboundLoadoutDB.sets[261]['M+']; raid=ReboundLoadoutDB.sets[261].Raid
api:Apply(mythic); assert(selected[1]==2 and bindings.E=='SPELL Known')
api:Tick(.4); assert(bindings.E=='SPELL Old' and ReboundLoadoutDB.active['261:2'].name=='M+')
api:Apply(raid); api:Tick(.4)
assert(selected[1]==1 and bindings.E=='SPELL Known')
api:Restore(); api:Tick(.4); assert(selected[1]==2 and bindings.E=='SPELL Old')

-- Forbidden changes are blocked before talent calls or binding writes.
allowed=false; local before=learnedCalls
assert(not pcall(api.Apply,api,raid)); assert(learnedCalls==before and bindings.E=='SPELL Old')
allowed=true; combat=true; assert(not pcall(api.Apply,api,raid)); combat=false
testSpec=2; assert(not pcall(api.Apply,api,raid)); testSpec=1

-- No server confirmation: timeout, no binding application, previous set retained.
learnImmediately=false; api:Apply(raid); api:Tick(11)
assert(bindings.E=='SPELL Old' and ReboundLoadoutDB.backups['261:2'])
learnImmediately=true
api:Apply(raid); combat=true; api:Tick(.4); combat=false
assert(bindings.E=='SPELL Old' and api.message:find('stopped',1,true))

-- Malformed binding payload is rejected before talent mutation.
selected[1]=2; before=learnedCalls
local bad={name='Invalid',spec=261,talents={[1]=2011},payload='REBOUND:1:70305\\n10=INVALID'}
assert(not pcall(api.Apply,api,bad)); assert(learnedCalls==before and selected[1]==2)

-- Missing custom macro is reviewed, created but never executed, then bound.
local function hex(s) return (s:gsub('.',function(c) return string.format('%02X',string.byte(c)) end)) end
local macro={name='Macro set',spec=261,talents={},native=false,payload='REBOUND:5:70305'}
local lines={'REBOUND:5:70305'}
for _,m in ipairs({'MOVEFORWARD','MOVEBACKWARD','TURNLEFT','TURNRIGHT','STRAFELEFT','STRAFERIGHT'}) do lines[#lines+1]='MOVE:'..m..'=NONE' end
lines[#lines+1]='CUSTOM:'..hex('SetBurst')..':'..hex('/use 13')..'=E'
macro.payload=table.concat(lines,'\\n')
function SetBindingMacro(k,n) return SetBinding(k,'MACRO '..n) end
assert(api:Review(macro):find('/use 13',1,true)); assert(GetMacroIndexByName('SetBurst')==0)
api:Apply(macro); api:Tick(.4)
assert(GetMacroIndexByName('SetBurst')>0 and bindings.E=='MACRO SetBurst')

-- Native set includes placement and saved targeting preference in the same click.
fresh(); selected[1]=1
local nativeSet={name='Native raid',spec=261,talents={[1]=2011},native=true,mouseover=false,payload='REBOUND:1:70305\\n10=E'}
api:Apply(nativeSet); api:Tick(.4)
assert(ReboundGuide:IsActive() and slots[55].id==10)
-- Plain legacy exports capture current talents; wrapper metadata uses spell IDs.
local old=api:Decode('REBOUND:1:70305\\n10=E'); assert(old.talents[1]==2011)
''')
print('PASS: saved sets, envelopes, single-click talents/bindings, restrictions, timeout, macros and native placement')

# Click-only bar payload, native placement, switching and rollback.
lua.execute('''
fresh(); ReboundLoadoutDB=nil; ReboundSpecActions={[261]={10,20,99}}
function IsPlayerSpell(id) return id~=20 end
local api=ReboundLoadouts
local source='REBOUND_SET:2:70305\\nSPEC:261\\nNAME:436C69636B\\nSLOT:6:1:20\\nSLOT:6:2:99\\nBINDINGS\\nREBOUND:1:70305\\n10=E'
local set=api:Decode(source); set.native=true; set.mouseover=false
assert(set.utility[1]==20 and set.utility[2]==99)
assert(api:Review(set):find('CLICK ONLY',1,true))
assert(not pcall(api.Decode,api,source:gsub('SLOT:6:1:20','SLOT:6:13:20')))
assert(not pcall(api.Decode,api,source:gsub('SLOT:6:2:99','SLOT:6:1:99')))
set.native=false; assert(not pcall(api.Apply,api,set)); set.native=true
-- Manual utility content is never overwritten, including initial setup.
slots[13]={kind='spell',id=10}
assert(not pcall(api.Apply,api,set)); assert(slots[13].id==10 and not ReboundGuide.requestedUtility)
slots[13]=nil; bindings.J='ELVUIBAR6BUTTON1'
assert(not pcall(api.Apply,api,set)); bindings.J=nil
api:Apply(set); api:Tick(.4)
assert(ReboundGuide:IsActive() and slots[13].kind=='macro' and slots[14].id==99)
assert(macros[slots[13].id].body=='#showtooltip Future\\n/cast Future')
for k,v in pairs(bindings) do assert(not k:find('CLICK:',1,true)); assert(not v:find('ELVUIBAR6BUTTON',1,true)) end
assert(ReboundGuide:GetState().utilitySpells[1]==20)
ReboundGuide:Toggle(); assert(ElvUI_Bar6.shown)
local empty={name='Empty',spec=261,talents={},native=true,mouseover=false,utility={},payload='REBOUND:1:70305\\n10=E'}
api:Apply(empty); api:Tick(.4); assert(slots[13]==nil and slots[14]==nil)
api:Restore(); api:Tick(.4); assert(slots[13].kind=='macro' and slots[14].id==99)
-- Failed key assignment restores native slots AND metadata for retry.
failKey='E'; api:Apply(empty); api:Tick(.4)
assert(slots[13].kind=='macro' and ReboundGuide:GetState().utilitySpells[1]==20)
''')
print('PASS: click-only slots, v2 validation, manual/key conflicts, fallback macro, F8, set switching and failure recovery')

lua.execute('''
-- Utility-only set is valid even when every movement binding is cleared.
fresh(); ReboundLoadoutDB=nil
local lines={'REBOUND:2:70305'}
for _,a in ipairs({'MOVEFORWARD','MOVEBACKWARD','TURNLEFT','TURNRIGHT','STRAFELEFT','STRAFERIGHT'}) do lines[#lines+1]='MOVE:'..a..'=NONE' end
local only={name='Utility',spec=261,talents={},native=true,mouseover=false,utility={[3]=99},payload=table.concat(lines,'\\n')}
ReboundLoadouts:Apply(only); ReboundLoadouts:Tick(.4)
assert(slots[15].id==99 and ReboundGuide:GetState().utilitySpells[3]==99)
''')
print('PASS: click-only import without spell or movement bindings')

lua.execute('''
-- Locale-independent native travel menus use the learned spellbook flyout.
fresh(); ReboundLoadoutDB=nil
function GetSpecializationInfo() return 63 end
ReboundTravelDestinations={[3561]='TELEPORT',[10059]='PORTAL'}
function GetNumSpellTabs() return 1 end
function GetSpellTabInfo() return 'Mage',nil,0,2 end
function GetSpellBookItemInfo(slot,book) assert(book=='spell'); return 'FLYOUT',slot==1 and 101 or 102 end
function GetFlyoutInfo(id) return id==101 and 'Teleport menu' or 'Portal menu',nil,1,not noTravel end
function GetFlyoutSlotInfo(id,index) return id==101 and 3561 or 10059,nil,true end
function PickupSpellBookItem(slot,book) assert(book=='spell'); cursor={kind='flyout',id=slot==1 and 101 or 102} end
local api=ReboundLoadouts
local source='REBOUND_SET:3:70305\\nSPEC:63\\nNAME:54726176656C\\nSLOT:6:1:FLYOUT:TELEPORT\\nSLOT:6:2:FLYOUT:PORTAL\\nBINDINGS\\nREBOUND:1:70305\\n10=E'
local set=api:Decode(source);set.native=true;set.mouseover=false
assert(api:Review(set):find('native learned-destination flyout',1,true))
assert(not pcall(api.Decode,api,source:gsub('FLYOUT:PORTAL','FLYOUT:UNKNOWN')))
noTravel=true;assert(not pcall(api.Apply,api,set));assert(not slots[13]);noTravel=false
api:Apply(set);api:Tick(.4)
assert(slots[13].kind=='flyout' and slots[13].id==101 and slots[14].id==102)
local empty={name='Empty',spec=63,talents={},native=true,mouseover=false,utility={},payload='REBOUND:1:70305\\n10=E'}
api:Apply(empty);api:Tick(.4);assert(not slots[13] and not slots[14])
api:Restore();api:Tick(.4);assert(slots[13].id==101 and slots[14].id==102)
ReboundGuide:Restore();assert(not slots[13] and not slots[14])
''')
print('PASS: v3 travel menus, learned flyout discovery, placement, switching and restore')

lua.execute(r"""
local bad={name='Bad key',spec=63,talents={},native=true,utility={},payload='REBOUND:1:70305\n10=S1'}
local api=ReboundLoadouts
local ok,err=pcall(api.Review,api,bad)
assert(not ok and tostring(err):find('10=S1',1,true))
assert(not pcall(api.Save,api,'Bad key',bad))
bad.payload='REBOUND:1:70305\n10=E\n20=E'
assert(not pcall(api.Save,api,'Bad key',bad))
""")
print('PASS: invalid and duplicate keys rejected before review/save')

lua.execute(r"""
local extra={name='Racial',spec=63,talents={},native=true,utility={[1]=26297},payload='REBOUND:1:70305\n10=E'}
local oldInfo=GetSpellInfo
function GetSpellInfo(id) if id==26297 then return 'Berserking' end; return oldInfo(id) end
ReboundSpellbook={HasPlayerAction=function(self,id) return extraLearned and id==26297 end}
assert(not pcall(ReboundLoadouts.Review,ReboundLoadouts,extra))
extraLearned=true
assert(pcall(ReboundLoadouts.Review,ReboundLoadouts,extra))
extra.spec=267
assert(not pcall(ReboundLoadouts.Review,ReboundLoadouts,extra))
extra.spec=63; extraLearned=false
assert(not pcall(ReboundLoadouts.Save,ReboundLoadouts,'Racial',extra))
""")
print('PASS: additional click-only spells require active player book and matching spec; lost knowledge rejected')

lua.execute(r"""
local api=ReboundLoadouts
local source='REBOUND_SET:4:70305\nLAYOUT:FIXED\nSPEC:63\nNAME:4669786564\nBINDINGS\nREBOUND:1:70305\n10=ALT-E'
if ReboundGuide:IsActive() then ReboundGuide:Restore() end; bindings={}
local fixed=api:Decode(source); fixed.native=true; fixed.mouseover=false
assert(fixed.fixedPositions and api:Review(fixed):find('fixed coordinates',1,true))
assert(not pcall(api.Decode,api,source:gsub('LAYOUT:FIXED','LAYOUT:INVALID')))
assert(not pcall(api.Decode,api,source:gsub('LAYOUT:FIXED\n','')))
api:Apply(fixed);api:Tick(.4)
assert(profiles.Rebound.actionbar.bar4.buttons==12)
assert(profiles.Rebound.movers.ElvAB_4=='BOTTOM,ElvUIParent,BOTTOM,0,104')
assert(not profiles.Rebound.actionbar.bar2.enabled)
local compact=api:Decode(source:gsub('LAYOUT:FIXED','LAYOUT:COMPACT')); compact.native=true;compact.mouseover=false
api:Apply(compact);api:Tick(.4)
assert(profiles.Rebound.actionbar.bar4.buttons==7)
assert(profiles.Rebound.movers.ElvAB_4=='BOTTOM,ElvUIParent,BOTTOM,0,28')
api:Restore();api:Tick(.4)
assert(profiles.Rebound.actionbar.bar4.buttons==12)
assert(profiles.Rebound.movers.ElvAB_4=='BOTTOM,ElvUIParent,BOTTOM,0,104')
""")
print('PASS: V4 fixed coordinates, compact opt-out, empty-row gaps and restore')
