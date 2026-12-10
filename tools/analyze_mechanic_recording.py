"""Summarize local Legion evidence without exporting player/account identity.

SavedVariables are loaded in an empty Lua environment with an instruction cap.
This reports observations, never statistical equivalence or a server bug verdict.
"""
import argparse
import json
import re
import sys
import statistics
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'build/test_deps'))
from lupa.lua51 import LuaRuntime


def plain(value):
    if hasattr(value, 'items'):
        return {str(k): plain(v) for k, v in value.items()}
    return value


def comparison_stats(value, field=None):
    """Suppress API float noise; raw stats remain in statGroups/recordings.

    Percent values use 0.001 percentage-point resolution. Integer stats and
    rating values stay exact, so distinct gear ratings cannot be pooled.
    """
    if isinstance(value, dict):
        return {k: comparison_stats(v, k) for k, v in value.items()}
    percent_fields = {'haste', 'mastery', 'fireCrit', 'shadowCrit', 'bonus'}
    return round(value, 3) if field in percent_fields and isinstance(value, float) else value


def analyze(path):
    source = path.read_text(encoding='utf-8-sig')
    if len(source) > 50_000_000:
        raise ValueError('Recording exceeds local inspection size limit')
    lua = LuaRuntime(unpack_returned_tuples=True, register_eval=False, register_builtins=False)
    load = lua.eval('''function(src)
      local f=assert(loadstring(src));local env={};setfenv(f,env)
      debug.sethook(function()error('instruction limit')end,'',1000000)
      local ok,err=pcall(f);debug.sethook();if not ok then error(err) end
      return env.ReboundTestDB
    end''')
    db = load(source)
    s = db['history'][1]
    events = [v for _, v in s['events'].items()]
    states = s['states']
    out = {'schema': s['schema'], 'status': s['status'], 'seconds': s['elapsed'],
           'startedAtEpochSeconds': s['started'],
           'clientClockAtStart': s['clock'],
           'testTalentBackupPending': db['talentBackup'] is not None,
           'petPresentAtStart': bool(s['metadata']['pet']),
           'eventCount': len(events), 'issues': plain(s['issues']),
           'limitations': ['Client observations, not server-internal state.',
                           'Aura/stat event order can differ; temporal association is not proof of causality.',
                           'No matched simulation or statistical damage-equivalence verdict.'],
           'talents': plain(s['metadata']['talents']), 'gearItemIds': {},
           'itemStats': plain(s['metadata']['itemStats']), 'race': s['metadata']['race'],
           'initialShards': plain(s['metadata']['initialShards']),
           'initialMana': plain(s['metadata']['initialMana']), 'manaEvents': [],
           'cooldownEvents': [], 'initialCooldowns': plain(s['metadata']['initialCooldowns']),
           'initialHealth': plain(s['metadata']['initialHealth']), 'healthEvents': [],
           'spellAvailability': plain(s['metadata']['spellAvailability']),
           'spellDescriptions': plain(s['metadata']['spellDescriptions']),
           'artifact': plain(s['metadata']['artifactTraits']),
           'artifactSnapshotAge': s['metadata']['artifactSnapshotAge'],
           'combatCounts': {}, 'guardianDamage': {}, 'summonEvents': [], 'failures': [], 'auraDurations': {}, 'playerAuraEvents': [], 'energizeEvents': [], 'healingEvents': [],
           'damage': {}, 'selfDamage': {}, 'otherTargetDamage': {}, 'targetDamage': {}, 'targetTypes': {}, 'casts': [], 'statGroups': [], 'backdraft': [],
           'immolate': [], 'immolateDurations': [], 'resourceEvents': [], 'targetAuras': [], 'targetSnapshots': [], 'damageObservations': []}
    for slot, link in s['metadata']['gear'].items():
        match = re.search(r'item:(\d+)', link)
        if match:
            out['gearItemIds'][str(slot)] = int(match[1])
    groups = {}
    if states:
        for index, state in states.items():
            for label in ['buffs', 'debuffs']:
                observed = state[label]
                if observed and observed['available']:
                    for _, aura in observed['entries'].items():
                        if aura['spell'] and aura['duration'] is not None:
                            key = label + ':' + str(aura['spell'])
                            durations = out['auraDurations'].setdefault(key, [])
                            if aura['duration'] not in durations:
                                durations.append(aura['duration'])
            debuffs = state['debuffs']
            if debuffs and debuffs['available']:
                for _, debuff in debuffs['entries'].items():
                    if debuff['spell'] == 157736 and debuff['source'] == s['player']:
                        row = {'t': state['t'], 'duration': debuff['duration']}
                        if not out['immolateDurations'] or out['immolateDurations'][-1]['duration'] != row['duration']:
                            out['immolateDurations'].append(row)
            buffs = state['buffs']['entries']
            ids = sorted({a['spell'] for _, a in buffs.items() if a['spell']})
            st = plain(state['stats'])
            key = json.dumps([ids, st], sort_keys=True)
            group = groups.setdefault(key, {'buffIds': ids, 'stats': st, 'observations': 0,
                                            'first': state['t'], 'last': state['t']})
            group['observations'] += 1
            group['last'] = state['t']
        out['stateCount'] = len(states)
    out['statGroups'] = list(groups.values())
    for _, cast in s['casts'].items():
        out['casts'].append({k: plain(cast[k]) for k in ['spell', 'outcome', 'start',
           'duration', 'haste', 'hasteEnd', 'before', 'planned', 'delayed', 'channel', 'stateBefore', 'stateAfter']})
    damage_groups = {}
    target_ids = {s['metadata']['target']: 'target1'}
    for e in events:
        if e['kind'] == 'power':
            out['resourceEvents'].append({k: e[k] for k in ['t', 'power', 'raw', 'maximum']})
        if e['kind'] == 'mana':
            out['manaEvents'].append({k: e[k] for k in ['t', 'value', 'maximum']})
        if e['kind'] == 'health':
            out['healthEvents'].append({k: e[k] for k in ['t', 'value', 'maximum', 'absorbs']})
        if e['kind'] == 'cooldowns':
            out['cooldownEvents'].append({'t': e['t'], 'spells': plain(e['spells'])})
        summons = s['summons']
        owned_guardian = e['source'] and (e['source'] == s['metadata']['pet'] or (summons and summons[e['source']]))
        if e['event'] == 'SPELL_SUMMON' and (e['source'] == s['player'] or owned_guardian):
            parts = (e['destination'] or '').split('-')
            out['summonEvents'].append({'t': e['t'], 'spell': e['spell'],
                'npcId': int(parts[5]) if len(parts) >= 7 and parts[5].isdigit() else None,
                'owner': 'player' if e['source'] == s['player'] else 'owned guardian'})
        if owned_guardian and e['event'] in ('SPELL_DAMAGE', 'SPELL_PERIODIC_DAMAGE', 'SWING_DAMAGE'):
            if e['destination'] == s['metadata']['target']:
                guardian = out['guardianDamage'].setdefault(str(e['spell']), {'hits': 0, 'total': 0, 'samples': []})
                guardian['hits'] += 1
                guardian['total'] += e['amount'] or 0
                guardian['samples'].append({k: e[k] for k in ['t', 'amount', 'critical', 'overkill', 'absorbed', 'resisted']})
        if e['source'] != s['player']:
            continue
        if (e['destination'] == s['player'] and e['event']
                and e['event'].startswith('SPELL_AURA_')):
            out['playerAuraEvents'].append({k: e[k] for k in ['t', 'spell', 'event', 'stacks']})
        if e['event'] and e['spell']:
            count_key = str(e['spell']) + ':' + e['event']
            out['combatCounts'][count_key] = out['combatCounts'].get(count_key, 0) + 1
        if e['event'] in ('SPELL_CAST_FAILED', 'SPELL_MISSED'):
            out['failures'].append({k: e[k] for k in ['t', 'spell', 'event', 'failureReason', 'missType']})
        if e['event'] in ('SPELL_ENERGIZE', 'SPELL_PERIODIC_ENERGIZE') and e['destination'] == s['player']:
            entry = {k: e[k] for k in ['t', 'spell', 'amount', 'overEnergize', 'energyLayout']}
            entry['powerType'] = e['powerType'] if e['energyLayout'] else None
            entry['energySuffix'] = plain(e['energySuffix'])
            out['energizeEvents'].append(entry)
        if e['event'] in ('SPELL_HEAL', 'SPELL_PERIODIC_HEAL') and e['destination'] == s['player']:
            out['healingEvents'].append({k: e[k] for k in ['t', 'spell', 'amount', 'overhealing', 'absorbed', 'critical']})
        if e['spell'] in (348, 157736) and e['destination'] == s['metadata']['target']:
            out['immolate'].append({k: e[k] for k in ['t', 'event', 'spell', 'state', 'amount', 'critical']})
        if e['event'] in ('SPELL_DAMAGE', 'SPELL_PERIODIC_DAMAGE'):
            key = str(e['spell'])
            bucket = 'damage' if e['destination'] == s['metadata']['target'] else (
                'selfDamage' if e['destination'] == s['player'] else 'otherTargetDamage')
            d = out[bucket].setdefault(key, {'hits': 0, 'crits': 0, 'total': 0, 'samples': []})
            d['hits'] += 1
            d['crits'] += int(bool(e['critical']))
            d['total'] += e['amount'] or 0
            d['samples'].append({k: e[k] for k in ['t', 'amount', 'critical', 'state', 'absorbed', 'resisted', 'overkill']})
            if bucket != 'selfDamage' and e['destination']:
                alias = target_ids.setdefault(e['destination'], 'target' + str(len(target_ids) + 1))
                guid_parts = e['destination'].split('-')
                out['targetTypes'][alias] = {'type': guid_parts[0]}
                if guid_parts[0] in ('Creature', 'Vehicle') and len(guid_parts) >= 7 and guid_parts[5].isdigit():
                    out['targetTypes'][alias]['npcId'] = int(guid_parts[5])
                target = out['targetDamage'].setdefault(alias, {})
                spell = target.setdefault(key, {'hits': 0, 'total': 0, 'samples': []})
                spell['hits'] += 1
                spell['total'] += e['amount'] or 0
                spell['samples'].append({k: e[k] for k in ['t', 'amount', 'critical']})
            state = states[e['state']] if states and e['state'] else None
            if bucket == 'damage' and state:
                # Keep all observed aura IDs/stacks and stats in the comparison
                # key: do not silently pool crits, procs or target debuffs.
                def aura_key(auras):
                    if not auras or not auras['available']:
                        return None
                    return sorted([(a['spell'], a['stacks'] or 0)
                                   for _, a in auras['entries'].items() if a['spell']])
                buffs = aura_key(state['buffs'])
                observed_target = state['target'] if state['targetObserved'] else (
                    s['metadata']['target'] if not (s['issues']['targetChanged'] or s['issues']['targetTransition']) else None)
                context = {'spell': e['spell'], 'event': e['event'],
                           'critical': bool(e['critical']), 'stats': comparison_stats(plain(state['stats'])),
                           'buffs': buffs, 'debuffs': aura_key(state['debuffs']) if observed_target == e['destination'] else None,
                           'empoweredLifeTap': any(a[0] == 235156 for a in buffs) if buffs is not None else None,
                           'mitigated': any((e[k] or 0) > 0 for k in ['absorbed', 'resisted', 'blocked']),
                           'overkill': (e['overkill'] or 0) > 0}
                group_key = json.dumps(context, sort_keys=True)
                out['damageObservations'].append({**context,'t':e['t'],'amount':e['amount'],
                    'stateObservedAt':state['t'],'evidence':'latest associated API state; not necessarily the damage snapshot'})
                group = damage_groups.setdefault(group_key, {**context, 'amounts': []})
                if isinstance(e['amount'], (int, float)):
                    group['amounts'].append(e['amount'])
        if e['spell'] == 117828 and e['destination'] == s['player']:
            out['backdraft'].append({k: e[k] for k in ['t', 'event', 'stacks']})
    # Reuse damage aliases so cross-target application/removal can be inspected
    # without leaking GUIDs or mistaking early dummy resets for normal expiry.
    for e in events:
        if e['kind'] == 'targetSnapshot' and e['guid']:
            alias = target_ids.setdefault(e['guid'], 'target' + str(len(target_ids) + 1))
            debuffs = e['debuffs']
            out['targetSnapshots'].append({
                **{k: e[k] for k in ['t', 'role', 'health', 'maximum', 'combat', 'dead']},
                'target': alias,
                'auras': [a['spell'] for _, a in debuffs['entries'].items()]
                if debuffs and debuffs['available'] else None})
        if (e['source'] == s['player'] and e['destination'] in target_ids
                and e['event'] and e['event'].startswith('SPELL_AURA_')):
            out['targetAuras'].append({
                **{k: e[k] for k in ['t', 'spell', 'event', 'stacks']},
                'target': target_ids[e['destination']]})
    out['targetResetSignals'] = []
    previous_targets = {}
    for sample in out['targetSnapshots']:
        previous = previous_targets.get(sample['target'])
        if previous and sample.get('role') != 'pet':
            combat_ended = previous['combat'] is True and sample['combat'] is False
            healed_full = (sample['maximum'] and sample['health'] == sample['maximum']
                           and previous['health'] is not None
                           and previous['health'] < sample['health'])
            if combat_ended or healed_full:
                out['targetResetSignals'].append({
                    't': sample['t'], 'target': sample['target'],
                    'combatEnded': combat_ended, 'healthRestoredToFull': bool(healed_full),
                    'lostAuras': sorted(set(previous['auras'] or []) - set(sample['auras'] or [])),
                    'note': 'Observed reset-like transitions; not server-internal cause.'})
        previous_targets[sample['target']] = sample
    out['damageConditions'] = []
    for group in damage_groups.values():
        values = group.pop('amounts')
        if not values:
            continue
        group.update(samples=len(values), mean=statistics.mean(values),
                     minimum=min(values), maximum=max(values),
                     standardDeviation=statistics.stdev(values) if len(values) > 1 else None)
        out['damageConditions'].append(group)
    # Compare only conditions identical apart from ELT. These descriptive ratios
    # do not establish equivalence, especially with mastery RNG/small samples.
    pairs = {}
    for group in out['damageConditions']:
        if group['empoweredLifeTap'] is None or group['debuffs'] is None or group['mitigated'] or group['overkill']:
            continue
        condition = {k: group[k] for k in ['spell', 'event', 'critical', 'stats', 'debuffs']}
        condition['buffs'] = [a for a in group['buffs'] if a[0] != 235156]
        key = json.dumps(condition, sort_keys=True)
        pair = pairs.setdefault(key, {'condition': condition})
        pair['withLifeTap' if group['empoweredLifeTap'] else 'withoutLifeTap'] = {
            k: group[k] for k in ['samples', 'mean', 'standardDeviation']}
    out['lifeTapPairs'] = []
    for pair in pairs.values():
        before, after = pair.get('withoutLifeTap'), pair.get('withLifeTap')
        if before and after and before['mean'] > 0:
            pair['observedMeanRatio'] = after['mean'] / before['mean']
            pair['verdict'] = 'Descriptive only; no damage equivalence certified'
            out['lifeTapPairs'].append(pair)
    # A log amount is not a substitute for UnitPower. Match only one-to-one
    # nearby updates and expose observations, without inferring server causality.
    out['resourceLogComparisons'] = []
    initial = out['initialShards'] or {}
    previous = initial.get('raw')
    deltas = []
    for event in out['resourceEvents']:
        current = event['raw']
        if previous is not None and current is not None and current > previous and event['maximum'] == 50:
            deltas.append({'t': event['t'], 'delta': current - previous})
        previous = current
    gains = [e for e in out['energizeEvents'] if e['powerType'] == 7 and e['amount'] is not None]
    for gain in gains:
        nearby = [d for d in deltas if abs(d['t'] - gain['t']) <= .05]
        if len(nearby) != 1:
            continue
        delta = nearby[0]
        if sum(abs(g['t'] - delta['t']) <= .05 for g in gains) != 1:
            continue
        out['resourceLogComparisons'].append({
            't': gain['t'], 'spell': gain['spell'], 'loggedAmount': gain['amount'],
            'rawFragmentIncrease': delta['delta'],
            'sameValueInFullShards': abs(gain['amount'] * 10 - delta['delta']) < .000001,
            'note': 'Temporal match only; mismatched log amounts are not proof of failed resource generation.'})
    return out


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('recording', type=Path)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    result = analyze(args.recording)
    args.output.write_text(json.dumps(result, indent=2), encoding='utf-8')
    print(json.dumps({k: result.get(k) for k in ['schema', 'status', 'seconds', 'eventCount', 'stateCount', 'issues']}))
