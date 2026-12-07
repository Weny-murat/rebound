"""Daily import review/apply and advanced-menu regression, using mocked game APIs."""
import runpy
from pathlib import Path
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/test_loadouts.py'))['lua']
lua.execute("""
fresh(); ReboundLoadoutDB=nil; ReboundSettings.importNativeBars=false
local api=ReboundLoadouts
local source='REBOUND:1:70305\\n10=E'
ReboundPanel:SetAdvanced(false)
assert(not buttons['Client report']:IsShown())
assert(not buttons['Restore last import']:IsShown())
assert(buttons['Settings & recovery']:IsShown())
buttons['Settings & recovery'].OnClick()
assert(buttons['Client report']:IsShown() and not buttons['1. Preview']:IsShown())
buttons['Import text'].OnClick()
assert(not buttons['Client report']:IsShown() and buttons['1. Preview']:IsShown())
ReboundImportText:SetText(source)
buttons['1. Preview'].OnClick()
assert(not buttons['Apply'].disabled)
assert(ReboundSettings.importNativeBars==false)
assert(not api:IsBusy()) -- preview does not mutate talents/bindings
ReboundSetName:SetText('Simple')
buttons['Apply'].OnClick()
assert(api:IsBusy() and ReboundLoadoutDB.sets[GetSpecializationInfo(GetSpecialization())].Simple)
api:Tick(.4)
assert(not api:IsBusy())
assert(ReboundSettings.importNativeBars==false)
assert(buttons['Apply'].disabled)
api:Open('bad payload')
assert(buttons['Apply'].disabled)
-- Existing geometry survives routine native import; explicit Setup remains reset.
fresh(); ReboundGuide:Setup()
profiles.Rebound.movers.ElvUF_PlayerMover='custom-player'
profiles.Rebound.movers.PetAB='custom-pet'
ReboundGuide:Setup(function() end)
assert(profiles.Rebound.movers.ElvUF_PlayerMover=='custom-player')
assert(profiles.Rebound.movers.PetAB=='custom-pet')
ReboundGuide:Setup()
assert(profiles.Rebound.movers.ElvUF_PlayerMover~='custom-player')
""")
print('PASS: daily preview -> single Apply, remembered preference, invalid import, advanced visibility and custom frame preservation (mocks).')


lua.execute("""
fresh()
local before=bindings.E
ReboundPanel:OpenLearning()
assert(bindings.E==before)
assert(buttons['Apply Learning UI']:IsShown() and not buttons['Apply Learning UI'].disabled)
assert(not buttons['Client report']:IsShown() and not buttons['1. Preview']:IsShown())
assert(buttons['Refresh preview']:IsShown())
buttons['Apply Learning UI'].OnClick()
assert(ReboundGuide:IsActive() and buttons['Apply Learning UI'].disabled)
buttons['Refresh preview'].OnClick()
assert(not buttons['Apply Learning UI'].disabled)
""")
print('PASS: dedicated Learning UI review is read-only, unrelated controls hidden, explicit Apply and re-preview (mock).')
