"""Compare observed Rift charge gains with the existing natural recharge timer.

Do not count casts at cap as proc opportunities; absence of a combat-log proc
event is insufficient. API charge transitions provide the additional evidence.
"""
import argparse
import json
from pathlib import Path


def inspect(record):
    clock = record.get('clientClockAtStart')
    if clock is None:
        raise ValueError('Reanalyze with clientClockAtStart before checking charges')
    previous = record.get('initialCooldowns', {}).get('196586')
    transitions = []
    samples = [(0, previous)] if previous else []
    for event in record['cooldownEvents']:
        current = event['spells'].get('196586')
        if not current or current.get('charges') is None:
            continue
        samples.append((event['t'], current))
        if previous and previous.get('charges') is not None and current['charges'] > previous['charges']:
            start, duration = previous.get('rechargeStart'), previous.get('rechargeDuration')
            due = start + duration - clock if start is not None and duration else None
            transitions.append({'t': event['t'], 'from': previous['charges'], 'to': current['charges'],
                'previousTimerDue': due, 'earlyGain': due is not None and event['t'] < due - .5,
                'note': 'Early API gain is a proc candidate, not server-internal proof.'})
        previous = current
    eligible, capped, unknown = 0, 0, 0
    for cast in record['casts']:
        if cast['spell'] != 29722 or cast['outcome'] != 'success':
            continue
        end = cast['start'] + cast['duration']
        before = next((s for t, s in reversed(samples) if t < end - .001), None)
        if not before or before.get('charges') is None or before.get('maxCharges') is None:
            unknown += 1
        elif before['charges'] < before['maxCharges']:
            eligible += 1
        else:
            capped += 1
    return {'uncappedSuccessfulIncinerates': eligible, 'capped': capped, 'unknown': unknown,
            'chargeGains': transitions,
            'limits': 'Counterfactual eligibility uses latest pre-completion charge API; .5s timer margin.'}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('recording', type=Path)
    args = parser.parse_args()
    print(json.dumps(inspect(json.loads(args.recording.read_text(encoding='utf-8'))), indent=2))
