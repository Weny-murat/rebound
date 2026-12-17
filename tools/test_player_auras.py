"""Rebound profile uses the native Legion ElvUI Auras module (Lua 5.1 mocks)."""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'build/test_deps'))
from lupa.lua51 import LuaRuntime

lua = LuaRuntime()
lua.execute("""
SlashCmdList={}
function CreateFrame()
  local f={RegisterEvent=function()end,SetScript=function(self,k,v)self[k]=v end}
  handler=f
  return f
end
function GetSpecialization()return 3 end
function GetCurrentBindingSet()return 1 end
function InCombatLockdown()return combat end
profile='Original'
local options={enable=false,disableBlizzard=true}
E={initialized=true,private={auras=options},db={auras={}},Border=1,Spacing=1,
   data={GetCurrentProfile=function()return profile end,
         RegisterCallback=function(obj,name,fn)assert(name=='OnProfileChanged');changed=fn end}}
ElvUI={E}
A={};L={};starts=0;popups=0
function E:GetModule(name)assert(name=='Auras');return A end
function E:StaticPopup_Show(name)assert(name=='PRIVATE_RL');popups=popups+1 end
function E:CreateMover(parent,name)assert(not _G[name]);_G[name]=parent end
BuffFrame={Kill=function()end};TemporaryEnchantFrame=BuffFrame
function A:CreateAuraHeader(filter)
  assert(not combat and E.private.auras.enable)
  local name=filter=='HELPFUL' and 'ElvUIPlayerBuffs' or 'ElvUIPlayerDebuffs'
  assert(not _G[name])
  _G[name]={Point=function()end}
  starts=starts+1
  return _G[name]
end
""")
if len(sys.argv) > 1:
    src = (Path(sys.argv[1])/'Modules/Auras/auras.lua').read_text(encoding='utf-8-sig')
    lua.execute(src[src.index('function A:Initialize()'):src.index('local function InitializeCallback()')])
else:
    lua.execute("""
    function A:Initialize()
      E:CreateMover(self:CreateAuraHeader('HELPFUL'),'BuffsMover')
      E:CreateMover(self:CreateAuraHeader('HARMFUL'),'DebuffsMover')
    end
    """)
lua.execute((ROOT/'addon/ReboundBridge/LearningGuide.lua').read_text(encoding='utf8'))
lua.execute("""
local function sync() ReboundGuide:SyncElvAuras() end
local o=E.private.auras
sync();assert(not o.enable and starts==0 and changed)
combat=true;profile='Rebound';changed();handler:OnUpdate(.01)
assert(not o.enable and starts==0)
combat=false;handler:OnUpdate(.01);sync()
assert(o.enable and starts==2 and popups==0)
assert(ElvUIPlayerBuffs==BuffsMover and ElvUIPlayerDebuffs==DebuffsMover)
assert(ReboundGuideState.elvAuraBackup.enable==false)
profile='Personal';changed();handler:OnUpdate(.01);sync()
assert(not o.enable and o.disableBlizzard and popups==1 and not ReboundGuideState.elvAuraBackup)
profile='Rebound';sync();assert(starts==2 and o.enable)
profile='Personal';sync()
o.enable=true;o.disableBlizzard=false
profile='Rebound';sync();assert(o.enable and o.disableBlizzard and starts==2)
profile='Personal';sync();assert(o.enable and not o.disableBlizzard)
o.disableBlizzard=true;profile='Rebound';sync();assert(not ReboundGuideState.elvAuraBackup)
""")
print('PASS: native ElvUI aura startup, combat deferral, duplicate prevention and profile restore (mock frames).')
