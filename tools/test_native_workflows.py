"""Capacity, real visibility and reviewed native setup regression tests."""
import pathlib
import runpy

ROOT = pathlib.Path(__file__).resolve().parent.parent
lua = runpy.run_path(str(ROOT / 'tools/test_recovery.py'))['lua']
lua.execute('''
fresh(); ReboundSettings.nativeExtraKeys={}
for i=1,12 do ReboundSettings.nativeExtraKeys['HISTORY'..i]=i end
bindings={Z='SPELL Known'}; ReboundGuide:Setup()
assert(bindings.Z=='ACTIONBUTTON1' and ReboundGuide:GetState().extraKeys.Z==1)
-- More than twelve distinct historical keys do not consume permanent capacity.
for _,key in ipairs({'X','C','V','B','W','A','D','UP','DOWN','LEFT','RIGHT','SHIFT-Z','ALT-X','CTRL-C'}) do
 bindings={[key]='SPELL Known'}; ReboundGuide:Setup()
 assert(bindings[key]=='ACTIONBUTTON1')
 local count=0; for _ in pairs(ReboundGuide:GetState().extraKeys) do count=count+1 end
 assert(count==1)
end
bindings.Z='SPELL Old'; ReboundGuide:Setup()
local kept=bindings.Z
bindings['CTRL-C']=nil; bindings['ALT-X']='SPELL Known'; ReboundGuide:Setup()
assert(bindings.Z==kept)
-- Occupied extra positions are skipped; obsolete unbound contents are backed up.
fresh(); slots[1]={kind='spell',id=99}; bindings={Z='SPELL Known'}
ReboundGuide:Setup(); assert(slots[1]==nil and bindings.Z=='ACTIONBUTTON2')
assert(ReboundGuide:GetState().nativeBackup.slots[1].id==99)

-- F8 uses the visibility driver, not alpha. Combat changes are queued.
fresh(); ReboundGuide:Setup(); ReboundGuide:Toggle()
assert(ElvUI_Bar2.visibility=='hide' and not ElvUI_Bar2.shown and ElvUI_Bar2.alpha==1)
combat=true; ReboundGuide:Toggle(); ReboundGuide:Refresh(); assert(not ElvUI_Bar2.shown)
combat=false; ReboundGuide:Refresh(); assert(ElvUI_Bar2.shown)
local utility=ElvUI_Bar6.visibility
ReboundGuide:Toggle(); assert(ElvUI_Bar6.visibility==utility)
ElvUI[1].data:SetProfile('Original')
local before=ElvUI_Bar2.visibility; ReboundGuide:Toggle(); assert(ElvUI_Bar2.visibility==before)

-- Preview exposes exact generated bodies/capacity without creating anything.
fresh(); bindings={E='SPELL Incinerate'}
local a,c=GetNumMacros(); local review=ReboundGuide:Preview()
assert(review.text:find('New macros:',1,true) and review.text:find('[@mouseover,harm,nodead]',1,true))
local a2,c2=GetNumMacros(); assert(a==a2 and c==c2 and slots[55]==nil and current=='Original')
ReboundSettings.nativeMouseover=false
assert(not pcall(ReboundGuide.Setup,ReboundGuide,nil,review))
review=ReboundGuide:Preview(); assert(not review.text:find('[@mouseover',1,true))
ReboundGuide:Setup(nil,review); assert(slots[55].kind=='spell' and slots[55].id==29722)
-- Changing preferences upgrades/downgrades only exact generated macros.
ReboundSettings.nativeMouseover=true; ReboundGuide:Setup(nil,ReboundGuide:Preview())
assert(slots[55].kind=='macro')
ReboundSettings.nativeMouseover=false; ReboundGuide:Setup(nil,ReboundGuide:Preview())
assert(slots[55].kind=='spell')

-- The real Learning UI button requires two clicks; stale previews cannot apply.
fresh(); bindings={E='SPELL Known'}
SlashCmdList.REBOUNDBRIDGE(' ui '); SlashCmdList.REBOUNDBRIDGE('UI')
assert(current=='Original' and slots[55]==nil)
assert(ReboundOutputText:GetText():find('Known',1,true))
ReboundGuide.OpenPreview(); ReboundGuide.OpenPreview()
assert(current=='Original' and slots[55]==nil)
-- Reset the command review before testing the button's two-step confirmation.
SlashCmdList.REBOUNDBRIDGE(); SlashCmdList.REBOUNDBRIDGE()
click('Learning UI'); assert(current=='Original' and slots[55]==nil)
bindings.E='SPELL Old'; click('Learning UI'); assert(current=='Original' and slots[55]==nil)
click('Learning UI'); click('Learning UI')
assert(current=='Rebound' and slots[55].id==99)
-- Native capacity failure blocks the bridge Preview before import mutates keys.
full=true
ReboundImportText:SetText('REBOUND:1:70305\\n116858=E'); click('1. Preview')
assert(buttons['2. Apply changes'].disabled and slots[55].id==99)
full=false

-- Full imported profiles clear removed managed bindings and reclaim their slots;
-- last-import restore brings both the old extra key and its action back.
fresh(); bindings={E='SPELL Known',Z='SPELL Old'}; ReboundGuide:Setup()
local oldZ=bindings.Z
local payload={'REBOUND:2:70305'}
for _,name in ipairs({'MOVEFORWARD','MOVEBACKWARD','TURNLEFT','TURNRIGHT','STRAFELEFT','STRAFERIGHT'}) do payload[#payload+1]='MOVE:'..name..'=NONE' end
payload[#payload+1]='10=E'
ReboundImportText:SetText(table.concat(payload,'\\n')); click('1. Preview'); click('2. Apply changes')
assert(bindings.Z==nil and slots[1]==nil and ReboundGuide:GetState().extraKeys.Z==nil)
click('Restore last import')
assert(bindings.Z==oldZ and slots[1].id==99 and ReboundGuide:GetState().extraKeys.Z==1)
''')
print('PASS: reclaimed capacity, stable positions, manual-slot safety, visibility queue and reviewed macro setup')

lua.execute('''
-- Legacy secondary key labels are cleared and restored with their slot backup.
fresh(); slots[1]={kind='spell',id=99}; bindings={Z='SPELL Known',['6']='ACTIONBUTTON2'}
local originalGetBindingKey=GetBindingKey
function GetBindingKey(command)
 local keys={}; for key,value in pairs(bindings) do if value==command then keys[#keys+1]=key end end
 return unpack(keys)
end
ReboundGuide:Setup()
assert(bindings.Z=='ACTIONBUTTON2' and bindings['6']==nil and slots[1]==nil)
ReboundGuide:Restore()
assert(bindings['6']=='ACTIONBUTTON2' and slots[1].id==99 and bindings.Z=='SPELL Known')
GetBindingKey=originalGetBindingKey
''')
print('PASS: obsolete extra-bar actions and secondary keys restore from backup')
