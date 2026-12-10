"""Empty native columns collapse together without rebinding (mock)."""
from pathlib import Path
import runpy
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/test_action_slots.py'))['native']
lua.execute(r"""
fresh();ElvUI[1].data:SetProfile('Rebound');ElvUI[1].data.profile.actionbar={}
local s=ReboundGuide:GetState();s.native=true;s.roleLayout=true;s.nativeBars={[2]=12,[3]=12,[4]=12}
slots={[49]={kind='spell',id=29722},[60]={kind='spell',id=29722},[63]={kind='spell',id=29722}}
bindings={['ALT-E']='MULTIACTIONBAR4BUTTON7'}
local columns,cells=ReboundGuide:KeyColumns()
assert(#columns==4 and columns[1]==1 and columns[2]==3 and columns[3]==7 and columns[4]==12)
assert(cells[4][7] and not cells[2][7])
for bar=2,4 do
 ElvUI[1].data.profile.actionbar['bar'..bar]={buttonsize=32,buttonspacing=3}
 _G['ElvUI_Bar'..bar]={SetWidth=function(self,w)self.width=w end}
 for i=1,12 do _G['ElvUI_Bar'..bar..'Button'..i]={alpha=1,mouse=true,
 GetAlpha=function(self)return self.alpha end,IsMouseEnabled=function(self)return self.mouse end,
 SetAlpha=function(self,v)self.alpha=v end,EnableMouse=function(self,v)self.mouse=v end,
 ClearAllPoints=function()end,SetPoint=function(self,_,parent,__,x,y)self.x=x end}end
end
ElvUI_Bar4Button7.HotKey={SetText=function(self,t)self.text=t end,Show=function(self)self.shown=true end,Hide=function(self)self.shown=false end}
ReboundGuide:RefreshEmptyHotkeys();assert(ElvUI_Bar4Button7.HotKey.text=='A-E' and ElvUI_Bar4Button7.HotKey.shown)
SetBinding=function()error('Presentation must not rebind keys')end
ReboundGuide:CompactKeyColumns()
assert(ElvUI_Bar2.width==137 and ElvUI_Bar3.width==137 and ElvUI_Bar4.width==137)
assert(ElvUI_Bar2Button12.x==105 and ElvUI_Bar4Button7.x==70)
assert(ElvUI_Bar2Button2.alpha==0 and not ElvUI_Bar2Button2.mouse)
assert(ElvUI_Bar4Button7.alpha==1 and ElvUI_Bar4Button7.mouse)
assert(GetBindingAction('ALT-E')=='MULTIACTIONBAR4BUTTON7')
-- Adding an action into a previously empty column brings that column back.
slots[50]={kind='spell',id=29722};ReboundGuide:CompactKeyColumns()
assert(ElvUI_Bar2.width==172 and ElvUI_Bar2Button2.alpha==1)
combat=true;slots[51]={kind='spell',id=29722};ReboundGuide:CompactKeyColumns();assert(ElvUI_Bar2.width==172);combat=false
ReboundGuide:ClearKeyColumns();assert(ElvUI_Bar2Button2.alpha==1 and ElvUI_Bar2Button2.mouse)
assert(not next(ReboundGuide.columnButtons))
""")
print('PASS: dead-column removal, cross-layer alignment, empty bound-key visibility, live slot refresh, no rebind and combat deferral (mock).')
