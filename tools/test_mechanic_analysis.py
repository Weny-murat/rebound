"""Synthetic analysis regression checks; not live server acceptance."""
from pathlib import Path
from tempfile import TemporaryDirectory
from analyze_mechanic_recording import analyze, comparison_stats

assert comparison_stats({'haste': 20.64297485}) == comparison_stats({'haste': 20.64298248})
assert comparison_stats({'raw': 6854.125})['raw'] == 6854.125
assert comparison_stats({'haste': 20.6429}) != comparison_stats({'haste': 20.6459})

FIXTURE = '''
local function state(buff)
 return {t=0,stats={firePower=100},buffs={available=true,entries=buff and {{spell=235156,stacks=1}} or {}},
 debuffs={available=true,entries={}}}
end
local function hit(dst,critical,index)
 return {source='player',destination=dst,event='SPELL_DAMAGE',spell=29722,
 amount=100,critical=critical,state=index,t=1,overkill=-1}
end
ReboundTestDB={history={{schema=2,status='stopped',elapsed=5,player='player',issues={},
 metadata={target='target',gear={},talents={}},casts={},states={state(false),state(true)},
 events={hit('target',false,1),hit('target',true,1),hit('target',false,2),
 hit('player',false,2),hit('other',false,2)}}}}
'''

with TemporaryDirectory() as directory:
    path = Path(directory) / 'fixture.lua'
    path.write_text(FIXTURE, encoding='utf-8')
    result = analyze(path)
    assert result['damage']['29722']['hits'] == 3
    assert result['selfDamage']['29722']['hits'] == 1
    assert result['otherTargetDamage']['29722']['hits'] == 1
    assert len(result['targetDamage']) == 2 and result['targetDamage']['target1']['29722']['hits'] == 3
    groups = result['damageConditions']
    assert len(groups) == 3
    assert {(g['critical'], g['empoweredLifeTap']) for g in groups} == {
        (False, False), (True, False), (False, True)}
    assert all(g['standardDeviation'] is None for g in groups)
    assert len(result['lifeTapPairs']) == 1
    assert result['lifeTapPairs'][0]['observedMeanRatio'] == 1
    path.write_text(FIXTURE + '''
local s=ReboundTestDB.history[1]
s.events[6]={source='player',destination='target',event='SPELL_AURA_REFRESH',spell=157736,t=3,state=2}
s.events[7]={kind='power',t=3,raw=12,maximum=50,power=1}
''', encoding='utf-8')
    expanded = analyze(path)
    assert expanded['immolate'][0]['event'] == 'SPELL_AURA_REFRESH'
    assert expanded['targetAuras'][0]['target'] == 'target1'
    assert expanded['targetAuras'][0]['event'] == 'SPELL_AURA_REFRESH'
    assert expanded['resourceEvents'][0]['raw'] == 12
    path.write_text(FIXTURE + '''
local s=ReboundTestDB.history[1]
s.events[6]={kind='targetSnapshot',guid='target',t=2,health=800,maximum=1000,combat=true,debuffs={available=true,entries={{spell=157736}}}}
s.events[7]={kind='targetSnapshot',guid='target',t=3,health=800,maximum=1000,combat=false,debuffs={available=true,entries={}}}
s.events[8]={kind='targetSnapshot',guid='target',t=4,health=1000,maximum=1000,combat=false,debuffs={available=true,entries={}}}
''', encoding='utf-8')
    resets = analyze(path)['targetResetSignals']
    assert len(resets) == 2 and resets[0]['combatEnded']
    assert resets[0]['lostAuras'] == [157736] and resets[1]['healthRestoredToFull']
    path.write_text(FIXTURE + '''
local s=ReboundTestDB.history[1]
s.metadata.initialShards={raw=30,maximum=50}
s.events[6]={kind='power',t=3,raw=33,maximum=50,power=3}
s.events[7]={source='player',destination='player',event='SPELL_ENERGIZE',spell=196586,t=3,amount=0,powerType=7,energyLayout='amount/overEnergize/powerType'}
''', encoding='utf-8')
    comparisons = analyze(path)['resourceLogComparisons']
    assert len(comparisons) == 1 and comparisons[0]['rawFragmentIncrease'] == 3
    assert not comparisons[0]['sameValueInFullShards']
    path.write_text(FIXTURE + '''
local s=ReboundTestDB.history[1]
s.started=123456
s.events[6]={source='player',destination='Creature-0-0-0-0-12345-secret',event='SPELL_SUMMON',spell=226804,t=3}
s.events[7]={source='foreign',destination='Creature-0-0-0-0-12345-private',event='SPELL_SUMMON',spell=226804,t=3}
s.events[8]={source='player',destination='player',event='SPELL_AURA_REFRESH',spell=214128,t=4}
''', encoding='utf-8')
    proc_result = analyze(path)
    assert proc_result['startedAtEpochSeconds'] == 123456
    assert proc_result['summonEvents'] == [dict(t=3, spell=226804, npcId=12345, owner='player')]
    assert proc_result['playerAuraEvents'][0]['spell'] == 214128
    assert 'secret' not in str(proc_result) and 'private' not in str(proc_result)
    # Legacy captures have no states; never invent A/B condition evidence.
    path.write_text(FIXTURE + '\nReboundTestDB.history[1].states=nil', encoding='utf-8')
    assert analyze(path)['damageConditions'] == []
    for source in ['while true do end', "os.execute('invalid')"]:
        path.write_text(source, encoding='utf-8')
        try:
            analyze(path)
        except Exception:
            pass
        else:
            raise AssertionError('Unsafe SavedVariables did not fail closed')
print('PASS: damage ownership, crit/buff separation, missing state and bounded isolated Lua loading (synthetic).')
