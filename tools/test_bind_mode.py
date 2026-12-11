"""Single-owner binding mode, text focus and atomic replacement; mocked client."""
from pathlib import Path
import runpy
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/test_planner_ui.py'))['lua']
lua.execute(r"""
function GetSpecializationInfo()return 267 end
function GetCurrentKeyBoardFocus()return nil end
function IsShiftKeyDown()return false end
function IsControlKeyDown()return false end
function IsAltKeyDown()return false end
GameTooltip=GameTooltip or CreateFrame('Frame')
local p=ReboundPlanner;p:ShowEditor();local d=p:Draft()
d.bindings={[29722]='S',[17962]='E'};d.manual={};d.locks={};d.excluded={};d.movement={MOVEFORWARD='W'};d.utility={[1]=116858}
p:ShowEditor()
local s=buttons.S;local e=buttons.E
p:SetBindMode(true,ReboundPlannerFrame)
s.OnEnter(s)
ReboundPlannerFrame.OnKeyDown(ReboundPlannerFrame,'E')
assert(d.bindings[29722]=='E' and not d.bindings[17962] and d.utility[1]==116858)
assert(d.manual[29722]=='E' and not ReboundPlannerFrame.propagate)
-- Target stays the same through repaint; modifiers do not assign alone.
ReboundPlannerFrame.OnKeyDown(ReboundPlannerFrame,'SHIFT');assert(d.bindings[29722]=='E')
function IsShiftKeyDown()return true end
ReboundPlannerFrame.OnKeyDown(ReboundPlannerFrame,'R');assert(d.bindings[29722]=='SHIFT-R')
function IsShiftKeyDown()return false end
-- No stale hover after leaving, typing cannot bind Backspace.
s.OnLeave(s);ReboundPlannerFrame.OnKeyDown(ReboundPlannerFrame,'T');assert(d.bindings[29722]=='SHIFT-R')
s.OnEnter(s)
function GetCurrentKeyBoardFocus()return {}end
ReboundPlannerFrame.OnKeyDown(ReboundPlannerFrame,'BACKSPACE');assert(d.bindings[29722]=='SHIFT-R' and ReboundPlannerFrame.propagate)
function GetCurrentKeyBoardFocus()return nil end
-- Explicit spell-list hover binds unassigned actions; mouse buttons and wheel work.
local spell
for _,b in ipairs(plannerObjects)do local a=rawget(b,'action');if type(a)=='table' and a.id==17962 then spell=b end end
assert(spell);p:SetBindMode(true,ReboundPlannerFrame);spell.OnEnter(spell)
spell.OnMouseUp(spell,'Button4');assert(d.bindings[17962]=='BUTTON4')
spell.OnMouseWheel(spell,1);assert(d.bindings[17962]=='MOUSEWHEELUP')
ReboundPlannerFrame.OnKeyDown(ReboundPlannerFrame,'DELETE');assert(not d.bindings[17962])
-- Movement is hovered explicitly, not inherited from an old key selection.
buttons['Strafe Left'].OnEnter(buttons['Strafe Left'])
ReboundPlannerFrame.OnKeyDown(ReboundPlannerFrame,'A');assert(d.movement.STRAFELEFT=='A')
ReboundPlannerFrame.OnKeyDown(ReboundPlannerFrame,'ESCAPE')
ReboundPlannerFrame.OnKeyDown(ReboundPlannerFrame,'D');assert(d.movement.STRAFELEFT=='A' and ReboundPlannerFrame.propagate)
-- Locked target, blocked key and movement errors are atomic.
d.bindings[17962]='F';d.locks[17962]=true
assert(not pcall(p.Rebind,p,d,29722,'F') and d.bindings[29722]=='SHIFT-R' and d.bindings[17962]=='F')
assert(not pcall(p.Rebind,p,d,29722,'W') and d.bindings[29722]=='SHIFT-R')
-- Compact has the same handler, empty positions and a separate Utility section.
p:ShowCompact();local icon
for _,b in ipairs(plannerObjects)do if rawget(b,'plannerParent')==ReboundCompactPlanner and type(rawget(b,'description'))=='string' and b.description:match('^F /') then icon=b end end
assert(icon);d.locks[17962]=nil;p:SetBindMode(true,ReboundCompactPlanner);icon.OnEnter(icon)
ReboundCompactPlanner.OnKeyDown(ReboundCompactPlanner,'G');assert(d.bindings[17962]=='G' and d.utility[1]==116858)
ReboundCompactPlanner:Hide();ReboundCompactPlanner.OnKeyDown(ReboundCompactPlanner,'H');assert(d.bindings[17962]=='G')
""")
print('PASS: one bind owner, key/list/movement hover, modifiers, mouse/wheel, Delete/Escape, focus isolation, atomic conflicts, compact and Utility separation (mock).')
