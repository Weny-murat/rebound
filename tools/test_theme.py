"""Template-art stripping must not strip Rebound backdrops on repeated styling."""
from pathlib import Path
import runpy
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/test_planner_ui.py'))['lua']
lua.execute('''
local function tex()
 local t=CreateFrame('Texture');function t:GetObjectType()return 'Texture'end;return t
end
local b=CreateFrame('Button');b.Left=tex();b.Middle=tex();b.Right=tex()
local old={b.Left,b.Middle,b.Right};local backdrop=tex()
local calls=0
function b:GetRegions()calls=calls+1;if calls==1 then return unpack(old)else return backdrop end end
function b:GetFontString()return rawget(self,'label')end
function b:SetFontString(value)self.label=value end
ReboundUI:Button(b)
assert(not b.Left:IsShown() and not b.Middle:IsShown() and not b.Right:IsShown())
assert(b.label)
ReboundUI:Button(b);assert(calls==1 and backdrop:IsShown())
local edit=CreateFrame('EditBox');local legacy=tex();local own=tex();local reads=0
function edit:GetRegions()reads=reads+1;return reads==1 and legacy or own end
ReboundUI:Input(edit);assert(not legacy:IsShown())
ReboundUI:Input(edit);assert(reads==1 and own:IsShown())
for _,label in ipairs({'Practice','Close','Cancel','Done','Save as','Save snapshot','Strafe Left','Talents','Previous spells','Next spells','Smart mount','Use draft','Belt','Recovery'}) do
 local b=CreateFrame('Button');ReboundUI:MenuIcon(b,label);assert(rawget(b,'reboundMenuIcon'),label)
 local icon=b.reboundMenuIcon;ReboundUI:MenuIcon(b,label);assert(b.reboundMenuIcon==icon)
end
''')
print('PASS: template segments removed, plain buttons receive labels, repeated styling preserves custom button/input surfaces (mock).')
