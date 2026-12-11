"""Legion active-book export and exact known-action boundaries (Lua 5.1 mocks)."""
import pathlib
import sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'build/test_deps'))
from lupa.lua51 import LuaRuntime
lua = LuaRuntime()
lua.execute('''
function GetSpecialization() return 1 end
function GetSpecializationInfo() return 267 end
function GetNumSpellTabs() return 3 end
function GetSpellTabInfo(tab)
 if tab==1 then return 'General',nil,0,5,nil,0,false end
 if tab==2 then return 'Other spec',nil,5,1,nil,265,false end
 return 'Hidden',nil,6,1,nil,0,true
end
function GetSpellBookItemInfo(slot,book)
 if book=='pet' then return 'PETACTION',19647 end
 if book=='professions' then return 'SPELL',2259 end
 if slot==2 then return 'FUTURESPELL',200 end
 if slot==3 then return 'FLYOUT',10 end
 if slot==4 then return 'SPELL',400 end
 if slot==5 then return 'SPELL',26297 end
 return 'SPELL',26297
end
function GetSpellBookItemName(slot,book)
 if book=='pet' then return 'Spell Lock' end
 if book=='professions' then return 'Alchemy' end
 return 'Berserking'
end
function IsPassiveSpell(slot,book) return book=='spell' and slot==4 end
function GetProfessions() return nil,2,nil,nil,nil,nil end
function GetProfessionInfo() return 'Alchemy',nil,1,100,1,20 end
function HasPetSpells() return petAbsent and nil or 1 end
function UnitCreatureFamily() return 'Felhunter' end
''')
lua.execute((ROOT/'addon/ReboundBridge/Spellbook.lua').read_text(encoding='utf-8'))
lua.execute('''
local rows=ReboundSpellbook:Collect()
assert(#rows==3)
for _,row in ipairs(rows)do assert((row.id==2259)==(row.profession==true))end
assert(ReboundSpellbook:HasPlayerAction(26297))
assert(ReboundSpellbook:HasPlayerAction(2259))
assert(not ReboundSpellbook:HasPlayerAction(19647))
assert(not ReboundSpellbook:HasPlayerAction(200))
assert(not ReboundSpellbook:HasPlayerAction(400))
local output=ReboundSpellbook:Export()
assert(output:find('REBOUND_BOOK:1:70305\nSPEC:267',1,true))
assert(output:find('spell:26297:4265727365726B696E67:47656E6572616C',1,true))
assert(output:find('pet:19647:',1,true))
-- A profession discovered first in General must still acquire its profession marker.
local originalInfo=GetSpellBookItemInfo
function GetSpellBookItemInfo(slot,book)if book=='spell' and slot==5 then return 'SPELL',2259 end;return originalInfo(slot,book)end
local duplicated=ReboundSpellbook:Collect();local count=0
for _,row in ipairs(duplicated)do if row.id==2259 then count=count+1;assert(row.profession)end end
assert(count==1)
function HasPetSpells() return nil end
assert(#ReboundSpellbook:Collect()==2)
'''.replace('70305\nSPEC', '70305\\nSPEC'))
print('PASS: active player/profession/pet export, sparse professions, duplicates, passive/future/flyout/off-spec exclusion')

lua.execute("""
function GetFlyoutInfo(id)return 'Summon Demon',nil,5,true end
local rows=ReboundSpellbook:CollectFlyouts();assert(#rows==1 and rows[1].kind=='flyout' and rows[1].id==10)
function GetFlyoutInfo(id)return 'Unknown',nil,5,false end
assert(#ReboundSpellbook:CollectFlyouts()==0)
""")
print('PASS: learned native flyouts collected without expanding destinations or off-spec tabs')
