"""One complete draft review for planner and legacy Learning UI entry points (mocks)."""
from pathlib import Path
import runpy
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/test_planner_sets.py'))['lua']
lua.execute(r"""
local p=ReboundPlanner
local d=p:Draft();d.native=false;d.utility={};d.talents={};d.plannedTalents=true
local mount={kind='macro',name='RBM_Test',body='#showtooltip\n/cast [nomounted,nocombat] Horse'}
local macro={kind='macro',name='RB_Use13',body='#showtooltip 13\n/use 13'}
d.utility[1]=mount;d.utility[2]=macro
local applied
ReboundLoadouts.Apply=function(_,set)applied=set end
ReboundPanel:OpenLearning()
assert(not buttons['Apply'].disabled and not buttons['Apply Learning UI'])
-- Changes after preview require a new Preview, rather than silently changing Apply.
d.utility[2]=nil
buttons['Apply'].OnClick()
assert(applied.native and applied.utility[1].body==mount.body and applied.utility[2].body==macro.body)
assert(buttons['Apply'].disabled)
p:PreviewPlan()
buttons['Apply'].OnClick()
assert(applied.utility[1] and not applied.utility[2])
assert(not buttons['Learning UI / ElvUI'])
""")
print('PASS: unified review includes latest draft mount/macros, snapshot isolation, one Apply, no separate Learning UI apply (mock).')
