"""Compact profile, action mirror and cooldown checks with mock Legion APIs."""
from pathlib import Path
import runpy
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/test_native_workspace.py'))['lua']
lua.execute("""
fresh()
UIParent={GetHeight=function()return 900 end}
local g=ReboundGuide
local original=ElvUI[1].data.profile
original.actionbar.bar1.visibility='[petbattle] hide; show'
original.general={minimap={size=213}}
local oldWidth=original.unitframe.units.player.width
combat=true;assert(not pcall(g.SelectCompact,g,false));combat=false
profiles['Rebound Compact']={personal=true}
assert(not pcall(g.SelectCompact,g,false) and current=='Original')
profiles['Rebound Compact']=nil
slots[1]={kind='spell',id=29722};bindings.Q='ACTIONBUTTON1'
g:SelectCompact(false)
local db=ElvUI[1].data.profile
assert(current=='Rebound Compact' and db.reboundCompact==1)
assert(db.auras.buffs.size==24 and db.auras.debuffs.size==24)
local old={reboundCompact=1,auras={buffs={size=25},debuffs={size=25}}}
assert(g:RepairCompactAuras(old) and old.auras.buffs.size==24 and old.auras.debuffs.size==24)
old.auras.buffs.size=26
assert(not g:RepairCompactAuras(old) and old.auras.buffs.size==26)
local personal={auras={buffs={size=25}}}
assert(not g:RepairCompactAuras(personal) and personal.auras.buffs.size==25)
assert(original.unitframe.units.player.width==oldWidth and original.general.minimap.size==213)
assert(db.unitframe.units.player.width==170 and db.unitframe.units.target.height==34)
assert(db.unitframe.units.player.health.text_format=='[health:current] - [health:percent-nostatus]')
assert(db.unitframe.units.target.health.text_format==db.unitframe.units.player.health.text_format)
assert(db.unitframe.units.target.name.position=='TOPLEFT' and db.unitframe.units.target.health.position=='BOTTOMRIGHT')
assert(db.unitframe.units.pet.health.text_format=='[health:percent]')
assert(db.movers.ElvUF_PlayerMover:find(',-235,',1,true))
assert(db.movers.ElvUF_TargetMover:find(',235,',1,true))
local u=db.unitframe.units
assert(db.reboundPve and u.player.portrait.style=='2D' and not u.target.portrait.enable and not u.player.portrait.enable)
assert(u.player.portrait.width==32 and u.target.portrait.width==32)
assert(u.pet.width==42 and u.targettarget.width==42 and u.pet.name.text_format=='')
assert(db.movers.ElvUF_PartyMover:match(',208,405$'))
assert(u.player.orientation=='LEFT' and u.target.orientation=='RIGHT')
assert(u.player.name.text_format=='' and u.player.power.height==6)
assert(u.player.castbar.width==220 and u.target.castbar.iconAttached and not u.target.castbar.insideInfoPanel)
assert(db.movers.ElvUF_PlayerCastbarMover:match(',149$'))
assert(db.movers.ElvUF_TargetCastbarMover:find('ElvUF_Target,BOTTOMLEFT,0,-4',1,true))
assert(u.target.debuffs.anchorPoint=='TOPLEFT' and u.target.buffs.yOffset>=u.target.castbar.height+8)
assert(u.focus.buffs.yOffset>=u.focus.castbar.height+7 and not u.player.buffs.enable)
assert(db.actionbar.bar2.buttons==12 and db.actionbar.bar2.buttonsize==30)
assert(db.movers.ElvAB_1:match(',71$') and db.movers.ElvAB_2:match(',37$'))
assert(db.movers.ElvAB_3:match(',3$') and db.movers.PetAB:match(',109$'))
assert(db.movers.ShiftAB~=db.movers.PetAB and db.reboundHudTop-72>135)
assert(slots[1].id==29722 and bindings.Q=='ACTIONBUTTON1')
g:SelectCompact(false);g:SelectCompact(true)
assert(current=='Original' and original.movers.sentinel=='KEEP')
g:SelectCompact(false)
db.actionbar.bar1.visibility='[vehicleui][possessbar][overridebar] show; hide'
WeakAuras={};g:CompactGeometry(db,768)
assert(db.reboundHudBars[1]==2 and db.reboundHudBars[3]==4 and db.reboundHudTop==246)
assert(db.movers.ElvAB_2:match(',71$') and db.movers.ElvAB_3:match(',37$'))
assert(db.movers.ElvAB_4:match(',3$') and db.movers.ElvAB_1:match(',109$'))
for _,height in ipairs({768,800,840,900,960,1080}) do
 g:CompactGeometry(db,height)
 local y=tonumber(db.movers.ElvUF_PlayerCastbarMover:match(',(%d+)$'))
 assert(y>140 and y+22<db.reboundHudTop-78)
 assert(db.actionbar.bar6.visibility=='[petbattle][combat] hide; show')
end
assert(g:HudOption('reboundIcons') and u.player.portrait.enable)
local fade={a=1,GetAlpha=function(s)return s.a end,SetAlpha=function(s,v)s.a=v end,IsMouseOver=function(s)return s.over end}
ElvUI_Bar2=fade
g:UpdateHudBars(db);assert(fade.a==.8)
combat=true;g:UpdateHudBars(db);assert(fade.a==.3)
fade.over=true;g:UpdateHudBars(db);assert(fade.a==1)
combat=false;fade.over=false;g:HudOption('reboundLearning');g:UpdateHudBars(db);assert(fade.a==1)
g:UpdateHudBars(nil);ElvUI_Bar2=nil
-- Test live mirror, charge recovery, GCD, paging and vehicle suppression.
function GetActionTexture(slot)return slot+100 end
function GetActionCooldown(slot)return 10,1.5,1 end
function GetActionCharges(slot) if slot==49 then return 1,2,9,12 end end
function IsUsableAction()return true,false end
function GetActionCount()return 0 end
function UnitHasVehicleUI()return vehicle end
function GetTime()return 10 end
slots={};for i=49,70 do slots[i]={kind='spell',id=i} end
slots[50].id=49
ElvUI_Bar2Button6=nil
local methods={}
function methods:SetScript(event,fn) if event=='OnUpdate' then tick=fn end end
function methods:SetText(v)self.value=v end
function methods:GetFrameLevel()return 1 end
function methods:SetCooldown(a,b)self.length=b end
function methods:Hide()self.visible=false end
function methods:SetShown(v)self.visible=v end
function methods:Show()self.visible=true end
function methods:IsShown()return self.visible end
function methods:CreateTexture()return CreateFrame()end
function methods:CreateFontString()return CreateFrame()end
setmetatable(methods,{__index=function()return function()end end})
function CreateFrame(kind,name)local obj=setmetatable({},{__index=methods});if name then _G[name]=obj end;return obj end
""")
lua.execute((ROOT/'addon/ReboundBridge/NativeWorkspace.lua').read_text(encoding='utf-8'))
lua.execute("""
tick(nil,.15)
assert(not ReboundCombatHUD)
ElvUI[1].data.profile.reboundPve=nil
tick(nil,.15)
local hud=ReboundCombatHUD
assert(hud.visible and hud.cells[1].slot==49 and hud.cells[2].slot==51 and hud.cells[14].slot==63)
assert(hud.cells[1].cooldown.length==12 and hud.cells[1].count.value=='1' and hud.cells[1].time.value=='11')
assert(hud.cells[2].cooldown.length==1.5 and hud.cells[2].time.value=='')
vehicle=true;tick(nil,.2);assert(not hud.visible)
vehicle=false;slots={};tick(nil,.2);assert(not hud.visible)
""")
print('PASS: PvE frames, casts, mirror suppression, compact profile isolation, undo, geometry, real slot deduplication, charges, GCD and vehicle suppression (mock).')
