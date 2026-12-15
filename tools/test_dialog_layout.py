"""Dialog navigation and geometry with event-aware frame mocks; not live WoW."""
from pathlib import Path
import runpy
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/test_mount_utility.py'))['lua']
lua.execute(r"""
local m=getmetatable(CreateFrame('Frame')).__index
function m:SetSize(w,h)self.width=w;self.height=h end
function m:SetWidth(w)self.width=w end
function m:SetHeight(h)self.height=h end
function m:GetWidth()return self.width end
function m:GetHeight()return self.height end
function m:SetPoint(anchor,x,y,dx,dy)
 if type(x)=='number' then self.anchor=anchor;self.x=x;self.y=-y
 elseif type(x)=='table' then self.relative=x;self.anchor=anchor;self.x=dx or 0;self.y=-(dy or 0) end
end
function m:ClearAllPoints()self.x=nil;self.y=nil;self.relative=nil end
function m:Show()local old=self.shown;self.shown=true;if not old and rawget(self,'OnShow')then self.OnShow(self)end end
function m:Hide()local old=self.shown;self.shown=false;if old and rawget(self,'OnHide')then self.OnHide(self)end end
function m:CreateFontString()return CreateFrame('Font',nil,self)end
function GetScreenWidth()return 1280 end
function GetScreenHeight()return 720 end
function m:SetScale(v)self.scale=v end
layoutSnapshots={}
function snapshot(name,panel)
 local rows={}
 for _,o in ipairs(plannerObjects)do
  if o.plannerParent==panel and o:IsShown() and rawget(o,'anchor') and not rawget(o,'relative') then
   local x,y=o.x,o.y
   if o.anchor=='BOTTOMRIGHT' then x=panel.width+x-o.width;y=panel.height+y-o.height
   elseif o.anchor=='TOPRIGHT' then x=panel.width+x-o.width
   elseif o.anchor~='TOPLEFT' then x=nil end
   if x then
   rows[#rows+1]={kind=o.kind,text=rawget(o,'text') or '',x=x,y=y,w=rawget(o,'width'),h=rawget(o,'height')}
   if o.kind=='Button' or o.kind=='EditBox' then
    assert(x>=0 and y>=0 and x+o.width<=panel.width and y+o.height<=panel.height,name..' bounds: '..tostring(rawget(o,'text')))
   end
  end
 end end
 for i,a in ipairs(rows)do for j,b in ipairs(rows)do
  if i<j and a.kind=='Button' and b.kind=='Button' then
   assert(a.x+a.w<=b.x or b.x+b.w<=a.x or a.y+a.h<=b.y or b.y+b.h<=a.y,name..' overlap: '..a.text..' / '..b.text)
  end
 end end
 layoutSnapshots[name]={w=panel.width,h=panel.height,rows=rows}
end
""")
lua.execute((ROOT/'addon/ReboundBridge/PlannerUI.lua').read_text(encoding='utf-8'))
lua.execute(r"""
local p=ReboundPlanner
p:Show()
local d=p:Draft()
for i=1,12 do d.utility[i]={kind='macro',name='Utility '..i,body='/use 13'}end
p:ShowCompact();snapshot('compact-12-utility',ReboundCompactPlanner)
buttons.Utility.OnClick();local utility=buttons.Mounts.plannerParent
assert(utility:IsShown() and not ReboundCompactPlanner:IsShown() and not ReboundPlannerFrame:IsShown())
snapshot('utility',utility)
buttons.Mounts.OnClick();local mounts=buttons['Smart mount'].plannerParent
assert(mounts:IsShown() and not utility:IsShown() and not ReboundCompactPlanner:IsShown())
snapshot('mounts',mounts)
buttons['Mount 42'].OnClick(buttons['Mount 42'],'RightButton')
local roles=buttons['Use as flying mount'].plannerParent
assert(roles:IsShown() and not mounts:IsShown() and not utility:IsShown())
snapshot('mount-role',roles)
buttons.Cancel.OnClick();assert(mounts:IsShown() and not utility:IsShown())
buttons.Close.OnClick();assert(utility:IsShown() and not mounts:IsShown())
buttons['Macro draft'].OnClick();local macro=buttons['Use draft'].plannerParent
assert(macro:IsShown() and not utility:IsShown());snapshot('macro',macro)
buttons.Cancel.OnClick();assert(utility:IsShown())
buttons.Done.OnClick();assert(ReboundCompactPlanner:IsShown() and not utility:IsShown())
buttons.Save.OnClick();local save=buttons['Save current set'].plannerParent
assert(save:IsShown() and not ReboundCompactPlanner:IsShown());snapshot('save',save)
buttons.Close.OnClick();assert(ReboundCompactPlanner:IsShown())
""")
lua.execute((ROOT/'addon/ReboundBridge/ActionSlots.lua').read_text(encoding='utf-8'))
lua.execute((ROOT/'addon/ReboundBridge/NativeWorkspace.lua').read_text(encoding='utf-8'))
lua.execute(r"""
fresh();slots={};bindings={};macros={};ReboundPlannerDB=nil
-- The draft fixture forbids macro creation. Live mode permits only that
-- write in addition to action placement, leaving binding/talent guards on.
function CreateMacro(name,icon,body)
 local i=#macros+1;macros[i]={name=name,icon=icon,body=body};return i
end
function GetActionTexture() return 'icon' end
function GetNumBindings()return 0 end
function GetBinding()end
local db=ElvUI[1].data.profile
db.actionbar.bar6={enabled=true,buttons=12}
local p=ReboundPlanner
local closed=false
p:ShowEditor();p:ShowUtility(function()closed=true end)
local panel=buttons.Mounts.plannerParent
local function click(text,mouse)
 for _,o in ipairs(plannerObjects) do
  if o.plannerParent==panel and rawget(o,'text')==text then o.OnClick(o,mouse or 'LeftButton');return end
 end
 error('Missing Utility button '..text)
end
click('7\nEmpty')
buttons.Mounts.OnClick()
buttons['Mount 42'].OnClick(buttons['Mount 42'],'RightButton')
buttons['Use as flying mount'].OnClick()
assert(slots[19] and GetMacroInfo(slots[19].id)=='RBM_4200' and not closed and panel:IsShown())
click('7\nMount 42');click('9\nEmpty')
assert(not slots[19] and slots[21] and not closed)
click('9\nMount 42','RightButton');assert(not slots[21])
buttons['Macro draft'].OnClick();buttons['Trinket 1'].OnClick();buttons['Use draft'].OnClick()
assert(not slots[13]);click('12\nEmpty')
assert(slots[24] and GetMacroInfo(slots[24].id)=='RB_Use13' and not closed)
click('Done');assert(closed and slots[24])
""")
print('PASS: live Utility slot-first and action-first selection, move, clear and Done (Lua mocks).')
# Render the actual recorded Lua frame coordinates for local visual inspection.
import json
out=ROOT/'build/ui-previews';out.mkdir(parents=True,exist_ok=True)
for name,data in lua.globals().layoutSnapshots.items():
 rows=[dict(row.items()) for _,row in data['rows'].items()]
 (out/(name+'.json')).write_text(json.dumps({'w':data['w'],'h':data['h'],'rows':rows},ensure_ascii=False),encoding='utf-8')
print('PASS: nested screens isolate/restore, 12 Utility slots fit, buttons stay in bounds with no overlap. Layout geometry exported for mock rendering.')
