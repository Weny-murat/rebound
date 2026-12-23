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
assert(db.unitframe.units.player.width==208 and db.unitframe.units.target.height==44)
assert(db.unitframe.units.player.health.text_format=='[health:current] - [health:percent-nostatus]')
assert(db.unitframe.units.target.health.text_format==db.unitframe.units.player.health.text_format)
assert(db.unitframe.units.target.name.position=='TOPLEFT' and db.unitframe.units.target.health.position=='BOTTOMRIGHT')
assert(db.unitframe.units.pet.health.text_format=='[health:percent]')
assert(db.movers.ElvUF_PlayerMover:find(',-254,',1,true))
assert(db.movers.ElvUF_TargetMover:find(',254,',1,true))
local u=db.unitframe.units
assert(db.reboundPve and u.player.portrait.style=='2D' and not u.target.portrait.enable and not u.player.portrait.enable)
assert(u.player.portrait.width==42 and u.target.portrait.width==42)
assert(u.target.castbar.width==208 and db.movers.ElvUF_PetMover:find(',-384,',1,true))
local prior={reboundHudRevision=2,reboundPve=true,reboundHudTop=268,
 movers={ElvUF_PlayerMover='BOTTOM,ElvUIParent,BOTTOM,-235,234',ElvUF_PetMover='BOTTOM,ElvUIParent,BOTTOM,-346,234',ElvUF_TargetMover='custom'},
 unitframe={units={player={width=170,height=34},target={width=170,height=34}}}}
assert(g:RepairPveFrames(prior) and not g:RepairPveFrames(prior))
assert(prior.unitframe.units.player.width==208 and prior.movers.ElvUF_PetMover:find(',-384,',1,true))
assert(g:AlignPveFrames(prior,960) and not g:AlignPveFrames(prior,960))
assert(prior.movers.ElvUF_PlayerMover:match(',-254,346$') and prior.movers.ElvUF_PetMover:match(',-384,351$'))
prior.movers.ElvUF_PlayerMover='manual'
g:AlignPveFrames(prior,1080)
assert(prior.movers.ElvUF_PlayerMover=='manual')
assert(prior.unitframe.units.target.width==170 and prior.movers.ElvUF_TargetMover=='custom')
assert(u.pet.width==42 and u.targettarget.width==42 and u.pet.name.text_format=='')
assert(db.movers.ElvUF_PartyMover:match(',208,405$'))
assert(u.player.orientation=='LEFT' and u.target.orientation=='RIGHT')
assert(u.player.name.text_format=='' and u.player.power.height==6)
assert(u.player.castbar.width==220 and u.target.castbar.iconAttached and not u.target.castbar.insideInfoPanel)
assert(db.movers.ElvUF_PlayerCastbarMover:match(',149$'))
assert(db.movers.ElvUF_TargetCastbarMover:find('ElvUF_Target,BOTTOMLEFT,0,-4',1,true))
assert(u.target.debuffs.anchorPoint=='TOPLEFT' and u.target.buffs.yOffset>=u.target.castbar.height+8)
assert(u.focus.buffs.yOffset>=u.focus.castbar.height+7 and not u.player.buffs.enable)
local function grid(first)
 assert(#db.reboundHudBars==2 and db.reboundHudBars[1]==first and db.reboundHudBars[2]==first+1)
 for n=first,first+1 do
  local b=db.actionbar['bar'..n]
  assert(b.buttons==12 and b.buttonsize==34 and b.buttonspacing==2 and b.buttonsPerRow==4 and b.point=='TOPLEFT')
  assert(db.movers['ElvAB_'..n]=='BOTTOM,ElvUIParent,BOTTOM,'..(n==first and '-72' or '72')..',3')
 end
 assert(db.actionbar['bar'..(first+2)].visibility=='hide' and db.movers.PetAB:match(',116$'))
end
grid(1)
db.reboundGridVersion=nil;db.reboundHudBars={1,2,3}
db.movers.ElvAB_5='custom';db.actionbar.bar5.buttonsize=26
combat=true;assert(not g:CompactGrid(db));combat=false
assert(g:CompactGrid(db) and not g:CompactGrid(db))
assert(db.movers.ElvAB_5=='custom' and db.actionbar.bar5.buttonsize==26)
slots[61]={kind='spell',id=123}
assert(g:HudOption('reboundShowSpare') and db.actionbar.bar3.visibility~='hide')
assert(not g:HudOption('reboundShowSpare') and slots[61].id==123)
grid(1)
assert(db.movers.ShiftAB~=db.movers.PetAB and db.reboundHudTop-72>135)
assert(slots[1].id==29722 and bindings.Q=='ACTIONBUTTON1')
g:SelectCompact(false);g:SelectCompact(true)
assert(current=='Original' and original.movers.sentinel=='KEEP')
g:SelectCompact(false)
db.actionbar.bar1.visibility='[vehicleui][possessbar][overridebar] show; hide'
WeakAuras={};g:CompactGeometry(db,768)
grid(2)
assert(db.reboundHudTop==246 and db.movers.ElvAB_1:match(',116$'))
for _,height in ipairs({768,800,840,900,960,1080}) do
 g:CompactGeometry(db,height)
 local center=math.max(db.reboundHudTop+36,math.floor(height/2)-112)
 for _,name in ipairs({'Player','Target','Pet','TargetTarget'}) do
  local bottom=tonumber(db.movers['ElvUF_'..name..'Mover']:match(',(%d+)$'))
  assert(bottom+db.unitframe.units[name:lower()].height/2==center,name)
 end
 assert(tonumber(db.movers.ElvUF_FocusMover:match(',(%d+)$'))==center+118)
 local y=tonumber(db.movers.ElvUF_PlayerCastbarMover:match(',(%d+)$'))
 assert(y>140 and y+22<db.reboundHudTop-78)
 assert(db.actionbar.bar6.visibility=='[petbattle] hide; show')
end
local utility=db.actionbar.bar6
local old5='[combat][petbattle][vehicleui][overridebar] hide; show'
db.actionbar.bar5.visibility=old5
utility.visibility='[petbattle][combat] hide; show'
assert(g:CombatUtility(db,true) and not g:CombatUtility(db,true))
assert(utility.enabled and utility.alpha==1 and not utility.mouseover and not utility.inheritGlobalFade)
assert(utility.visibility=='[petbattle] hide; show' and db.actionbar.bar5.visibility==old5)
local saved=g:GetState()
saved.native=true;saved.workspace=true;saved.visible=false;saved.nativeBars={[6]=12}
saved.preparationButtons={[1]=true}
ElvUI_Bar6={SetAlpha=function(self,n) self.alpha=n end}
ElvUI_Bar6Button1=setmetatable({},{__index=ElvUI_Bar2Button6})
g:Refresh()
assert(not g.preparationDrivers[1] and not ElvUI_Bar6Button1.visibility)
assert(ElvUI_Bar6.visibility=='[petbattle] hide; show' and ElvUI_Bar6.alpha==1)
utility.visibility='[petbattle][combat] hide; show'
g:WorkspacePresentation({bars={[6]=12},utilityOnly=true})
assert(utility.visibility=='[petbattle] hide; show' and db.actionbar.bar5.visibility==old5)
ElvUI_Bar6=nil;ElvUI_Bar6Button1=nil;saved.visible=true
assert(g:HudOption('reboundIcons') and u.player.portrait.enable)
RAID_CLASS_COLORS={WARLOCK={r=.5,g=.4,b=.8},DEMONHUNTER={r=.6,g=.1,b=.8},MAGE={r=.2,g=.7,b=.9}}
local old={.2,.4,.6}
local colors={MAGE=old}
ElvUF_Player={colors={class=colors}}
g:HudPalette();g:HudPalette()
assert(colors.WARLOCK[3]==1 and colors.WARLOCK[2]>.55 and colors.DEMONHUNTER[1]>.85)
assert(colors.MAGE[2]>.65 and RAID_CLASS_COLORS.WARLOCK.b==.8)
db.reboundPve=false;g:HudPalette();assert(old==colors.MAGE);db.reboundPve=true
ElvUF_Player=nil
local fade={a=1,GetAlpha=function(s)return s.a end,SetAlpha=function(s,v)s.a=v end,IsMouseOver=function(s)return s.over end}
ElvUI_Bar2=fade
g:UpdateHudBars(db);assert(fade.a==.90)
combat=true;g:UpdateHudBars(db);assert(fade.a==.72)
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
