"""Read-only cooldown gate and reversible Plater profile regression tests."""
from pathlib import Path
import sys
ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT/'build/test_deps'))
from lupa.lua51 import LuaRuntime
lua = LuaRuntime()
lua.execute((ROOT/'addon/ReboundBridge/AuraDefinitions.lua').read_text(encoding='utf-8'))
lua.execute((ROOT/'addon/ReboundBridge/AuraTemplates.lua').read_text(encoding='utf-8'))
lua.execute('''
base=0; duration=0; recharge=0
function GetSpellBaseCooldown() return base end
function GetSpellCooldown() return 100,duration end
function GetSpellCharges() return 1,2,100,recharge end
local gate=assert(loadstring('return '..ReboundAuraTemplates.longCooldownGate..' return long(35395) end'))()
for _,short in ipairs({0,1.5,3,5,12,30,44.9}) do
 base=short*1000;duration=short;recharge=short;assert(not gate())
end
base=45000;duration=45;recharge=0;assert(gate())
-- Last five seconds still have a long total duration; no remaining-time filter.
base=120000;duration=120;assert(gate())
base=0;duration=0;recharge=90;assert(gate())
base=nil;duration=nil;recharge=nil;assert(not gate())
GetSpellBaseCooldown=nil;duration=90;assert(gate())
''')
lua.execute('''
function InCombatLockdown() return combat end
function UnitName() return 'Tester' end
function GetRealmName() return 'Realm' end
cvars={nameplateMotion='0',nameplateOverlapV='0.7',nameplateShowEnemies='0',nameplateShowAll='0',nameplateShowSelf='0',nameplateShowFriends='1'}
function GetCVar(k) return cvars[k] end
function SetCVar(k,v) cvars[k]=v end
function copy(t) if type(t)~='table' then return t end local r={} for k,v in pairs(t) do r[k]=copy(v) end return r end
original={plate_config={enemynpc={health={92,2}},enemyplayer={},friendlyplayer={sentinel=42}},scripts={personal=true}}
local db={current='Personal',profiles={Personal=original},profile=original}
function db:GetCurrentProfile() return self.current end
function db:GetProfiles() local t={} for k in pairs(self.profiles) do t[#t+1]=k end return t end
function db:SetProfile(name) self.current=name;self.profiles[name]=self.profiles[name] or {};self.profile=self.profiles[name] end
function db:CopyProfile(name) self.profiles[self.current]=copy(self.profiles[name]);self.profile=self.profiles[self.current] end
Plater={db=db,RefreshConfig=function() if fail then error('refresh failure') end end}
''')
source=(ROOT/'addon/ReboundBridge/LearningGuide.lua').read_text(encoding='utf-8')
lua.execute(source.split("BINDING_NAME_REBOUND_TOGGLE_GUIDE=")[0])
lua.execute('''
assert(ReboundPlater:Run(nil));assert(Plater.db.current=='Personal' and not ReboundSettings)
combat=true;assert(not ReboundPlater:Run('apply'));combat=false
Plater.db.profiles.Rebound={};assert(not ReboundPlater:Run('apply'));Plater.db.profiles.Rebound=nil
assert(ReboundPlater:Run('apply'))
assert(Plater.db.current=='Rebound' and Plater.db.profile.plate_config.enemynpc.health[1]==120)
local plate=Plater.db.profile.plate_config.enemynpc
assert(plate.plate_order==3 and plate.actorname_text_anchor.side==8 and plate.actorname_text_anchor.y==3)
assert(plate.spellname_text_anchor.side==10 and plate.spellpercent_text_anchor.side==11)
assert(plate.buff_frame_y_offset>=plate.actorname_text_size+6)
assert(original.plate_config.enemynpc.health[1]==92 and not original.reboundProfileVersion)
assert(Plater.db.profile.scripts.personal and Plater.db.profile.plate_config.friendlyplayer.sentinel==42)
assert(cvars.nameplateMotion=='1')
assert(cvars.nameplateShowEnemies=='1' and cvars.nameplateShowAll=='1')
assert(Plater.db.profile.range_check_alpha==.85 and Plater.db.profile.not_affecting_combat_alpha==.8)
function UnitExists() return true end
function UnitCanAttack() return true end
C_NamePlate={GetNamePlateForUnit=function() return targetPlate end}
assert(select(2,ReboundPlater:Run(nil)):find('target=absent'))
targetPlate={UnitFrame={IsVisible=function() return true end,GetEffectiveAlpha=function() return .85 end}}
assert(select(2,ReboundPlater:Run(nil)):find('target=visible (85%)',1,true))
local old=ReboundSettings.platerBackups['Tester - Realm']
old.visibilityVersion=nil;old.cvars.nameplateShowEnemies=nil;old.cvars.nameplateShowAll=nil
cvars.nameplateShowEnemies='0';cvars.nameplateShowAll='0'
Plater.db.profile.reboundProfileVersion=2
Plater.db.profile.range_check_alpha=.4
combat=true;ReboundPlater:UpgradeVisibility();combat=false
assert(cvars.nameplateShowEnemies=='0' and not old.visibilityVersion)
fail=true;ReboundPlater:UpgradeVisibility();fail=false
assert(cvars.nameplateShowEnemies=='0' and not old.visibilityVersion and Plater.db.profile.range_check_alpha==.4)
ReboundPlater:UpgradeVisibility()
assert(old.visibilityVersion==3 and cvars.nameplateShowEnemies=='1' and cvars.nameplateShowAll=='1')
assert(cvars.nameplateShowSelf=='0' and cvars.nameplateShowFriends=='1')
cvars.nameplateShowEnemies='0';ReboundPlater:UpgradeVisibility()
assert(cvars.nameplateShowEnemies=='0')
assert(ReboundPlater:Run('apply'))
assert(ReboundSettings.platerBackups['Tester - Realm'].profile=='Personal')
assert(ReboundPlater:Run('restore'))
assert(Plater.db.current=='Personal' and cvars.nameplateMotion=='0' and cvars.nameplateOverlapV=='0.7')
assert(cvars.nameplateShowEnemies=='0' and cvars.nameplateShowAll=='0' and not original.range_check_alpha)
fail=true;assert(not ReboundPlater:Run('apply'));fail=false
assert(Plater.db.current=='Personal' and cvars.nameplateMotion=='0')
assert(ReboundPlater:Run('restore'))
assert(not ReboundPlater:Run('restore'))
''')
print('PASS: short/GCD/unknown cooldown suppression, long cooldown and charge duration; Plater copy/reapply/restore/conflict/combat/failure preservation (mocks).')
