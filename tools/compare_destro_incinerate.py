"""Narrow, reproducible live Incinerate comparison; not full-spec acceptance.

Consumes analyzer JSON and a stat/race/artifact-matched SimC JSON. Only pools
noncritical primary-target hits with known damage-invariant auras. Haste affects
cast frequency, not this direct-hit coefficient. Caller must verify matching
gear, race, talents and artifact ranks; this tool cannot establish that match.
"""
import argparse
import json
import random
import statistics
from collections import Counter, defaultdict
from pathlib import Path


def select(record):
    groups, excluded = defaultdict(list), Counter()
    auras = [e for e in record['targetAuras']
             if e['spell'] == 196414 and e['target'] == 'target1']
    for hit in record['damageObservations']:
        if hit['spell'] != 29722 or hit['critical']:
            continue
        if hit['mitigated'] or hit['overkill']:
            excluded['mitigation/overkill'] += 1
            continue
        buffs = hit['buffs']
        debuffs = hit['debuffs']
        if buffs is None or debuffs is None:
            excluded['missing aura state'] += 1
            continue
        if not {x[0] for x in buffs} <= {108366, 214128, 224147, 226802, 235156}:
            excluded['unmodelled buff'] += 1
            continue
        if not {x[0] for x in debuffs} <= {196414}:
            excluded['unmodelled debuff'] += 1
            continue
        casts = [c for c in record['casts'] if c['spell'] == 29722
                 and c['outcome'] == 'success'
                 and 0 <= hit['t'] - c['start'] - c['duration'] <= 2]
        if len(casts) != 1:
            excluded['ambiguous cast association'] += 1
            continue
        cast = casts[0]
        # Do not decide snapshot semantics from expiry-edge projectiles. Remove
        # the full cast/travel interval plus a 400ms event-order margin.
        if any(cast['start'] - .4 <= e['t'] <= hit['t'] + .4 for e in auras):
            excluded['Eradication transition boundary'] += 1
            continue
        eradication = next((e['event'] != 'SPELL_AURA_REMOVED'
                           for e in reversed(auras) if e['t'] < cast['start']), False)
        if eradication != (196414 in {x[0] for x in debuffs}):
            excluded['aura evidence disagreement'] += 1
            continue
        stats = hit['stats']
        # Retain all damage-relevant observed stat differences. Haste/rating
        # procs are intentionally excluded, not accidentally averaged away.
        stat_key = tuple(stats.get(k) for k in
                         ('firePower', 'shadowPower', 'mastery', 'fireCrit', 'shadowCrit'))
        vers = stats.get('ratings', {}).get('CR_VERSATILITY_DAMAGE_DONE', {}).get('raw')
        group = (stat_key, vers, bool(hit['empoweredLifeTap']), eradication)
        groups[group].append(hit['amount'])
    return groups, dict(excluded)


def mean_ci(values):
    if len(values) < 2:
        return None
    rng = random.Random(73526972)
    means = sorted(statistics.mean(rng.choices(values, k=len(values))) for _ in range(5000))
    return [means[124], means[4874]]


def compare(records, reference):
    pooled, excluded = defaultdict(list), {}
    for path in records:
        record = json.loads(path.read_text(encoding='utf-8'))
        if record['status'] != 'stopped' or record['issues']:
            raise ValueError(f'Not a clean stopped recording: {path.name}')
        groups, excluded[path.name] = select(record)
        for key, hits in groups.items():
            pooled[key].extend(hits)
    sim = json.loads(reference.read_text(encoding='utf-8'))
    actor = sim['sim']['players'][0]
    model = next(s for s in actor['stats'] if s['name'] == 'incinerate')['direct_results']['hit']['actual_amount']
    results = []
    for (stats, vers, elt, eradication), values in pooled.items():
        multiplier = (1.1 if elt else 1) * (1.15 if eradication else 1)
        expected = model['mean'] * multiplier
        ci = mean_ci(values)
        results.append({'stats': stats, 'versatilityRating': vers, 'empoweredLifeTap': elt,
                        'eradication': eradication, 'n': len(values),
                        'mean': statistics.mean(values), 'meanBootstrap95': ci,
                        'observedRange': [min(values), max(values)],
                        'referenceMean': expected,
                        'meanRelativeDifference': statistics.mean(values) / expected - 1,
                        'referenceSampleRange': [model['min'] * multiplier, model['max'] * multiplier]})
    return {'scope': 'Incinerate coefficient only; caller-verified model matching required',
            'limits': 'Bootstrap assumes independent hits. No equivalence/pass verdict. SimC build differs from client.',
            'reference': reference.name, 'excluded': excluded, 'groups': results}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('records', type=Path, nargs='+')
    parser.add_argument('--reference', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    args.output.write_text(json.dumps(compare(args.records, args.reference), indent=2), encoding='utf-8')
