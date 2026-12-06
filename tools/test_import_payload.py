"""Saved imports must not depend on the visible EditBox (Lua API mocks)."""
import pathlib
import runpy

ROOT = pathlib.Path(__file__).resolve().parent.parent
lua = runpy.run_path(str(ROOT / 'tools/test_bridge.py'))['lua']
lua.execute('''
ReboundGuide=nil
function GetSpecialization() return 1 end
function GetSpecializationInfo() return 253 end
function GetSpellInfo(id) return 'Spell '..id end
function IsPlayerSpell() return true end
function GetItemInfo() return 'Healthstone' end
function GetItemCount() return 0 end
local payload=[[REBOUND:4:70305
MOVE:MOVEFORWARD=W
MOVE:MOVEBACKWARD=NONE
MOVE:TURNLEFT=NONE
MOVE:TURNRIGHT=NONE
MOVE:STRAFELEFT=A
MOVE:STRAFERIGHT=D
186265=2
109304=5
5384=G
186257=SHIFT-G
187650=SHIFT-Q
187698=SHIFT-R
34026=E
193455=Q
120679=R
2643=F
147362=3
781=SHIFT-F
5116=SHIFT-E
19574=SHIFT-1
193530=SHIFT-3
34477=S
207068=1
ITEM:5512=4]]
-- A missing/hidden/stale editor must not replace the supplied saved payload.
input:SetText('')
local setText=input.SetText
input.SetText=function() error('Saved imports must not write to the editor') end
local rows=ReboundImportAPI.Validate(payload)
assert(#rows==21 and input:GetText()=='')
ReboundImportAPI.Apply(payload)
assert(bindings.W=='MOVEFORWARD' and bindings.A=='STRAFELEFT')
assert(bindings.E=='SPELL Spell 34026')
local ok,err=pcall(ReboundImportAPI.Validate,payload:gsub('MOVE:TURNLEFT=NONE\\n',''))
assert(not ok and tostring(err):find('Missing: TURNLEFT',1,true))
input.SetText=setText
input:SetText(payload); click('1. Preview')
assert(not buttons['2. Apply changes'].disabled)
''')
print('PASS: complete Hunter payload, empty editor, API apply, missing movement diagnostic, manual preview (mock).')
