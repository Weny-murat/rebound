"""Synthetic charge-timer checks; not a live proc acceptance test."""
from analyze_rift_charges import inspect


def sample(t, charges, start):
    return dict(t=t, spells={'196586': dict(charges=charges, maxCharges=3,
                rechargeStart=start, rechargeDuration=45)})


record = dict(clientClockAtStart=100, initialCooldowns={},
              cooldownEvents=[sample(0, 0, 100), sample(20, 1, 100),
                              sample(45, 2, 145), sample(90, 3, 190)],
              casts=[dict(spell=29722, outcome='success', start=t, duration=1)
                     for t in [5, 25, 100]])
result = inspect(record)
assert result['uncappedSuccessfulIncinerates'] == 2
assert result['capped'] == 1 and result['unknown'] == 0
assert [x['earlyGain'] for x in result['chargeGains']] == [True, False, False]
assert result['chargeGains'][0]['previousTimerDue'] == 45
record['clientClockAtStart'] = None
try:
    inspect(record)
except ValueError:
    pass
else:
    raise AssertionError('Missing timing origin must not produce a proc verdict')
print('PASS: early/natural recharge, capped cast exclusion and missing-clock rejection (synthetic).')
