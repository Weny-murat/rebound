"""Synthetic boundary/privacy checks, never live-client acceptance."""
from copy import deepcopy
from compare_destro_incinerate import select, mean_ci

hit = dict(spell=29722, critical=False, mitigated=False, overkill=False,
           buffs=[[214128, 1]], debuffs=[], t=3, amount=170000,
           empoweredLifeTap=False, stats=dict(firePower=36654))
record = dict(targetAuras=[], damageObservations=[hit],
              casts=[dict(spell=29722, outcome='success', start=1, duration=1.5)])
groups, rejected = select(record)
assert sum(map(len, groups.values())) == 1 and not rejected
for change, reason in [({'overkill': True}, 'mitigation/overkill'),
                       ({'buffs': [[999, 1]]}, 'unmodelled buff'),
                       ({'debuffs': None}, 'missing aura state')]:
    case = deepcopy(record)
    case['damageObservations'][0].update(change)
    groups, rejected = select(case)
    assert not groups and rejected[reason] == 1
case = deepcopy(record)
case['targetAuras'] = [dict(spell=196414, target='target1',
                           event='SPELL_AURA_REMOVED', t=2.8)]
assert select(case)[1]['Eradication transition boundary'] == 1
case = deepcopy(record)
case['targetAuras'] = [dict(spell=196414, target='target1',
                           event='SPELL_AURA_APPLIED', t=0)]
assert select(case)[1]['aura evidence disagreement'] == 1
case['damageObservations'][0]['debuffs'] = [[196414, 1]]
assert next(iter(select(case)[0]))[-1] is True
assert mean_ci([100, 100, 100]) == [100, 100]
assert mean_ci([100]) is None
print('PASS: coefficient filters reject overkill, unmodelled auras and snapshot boundaries (synthetic).')
