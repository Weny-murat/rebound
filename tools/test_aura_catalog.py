"""All-spec source/manifest/transport tests; not live-client acceptance."""
from pathlib import Path
import json
import sys
import subprocess

ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'build/test_deps'))
from lupa.lua51 import LuaRuntime
from aura_rules import MECHANICS, RESOURCES, TALENT_ALIASES, MAINTENANCE_AURAS

subprocess.run([sys.executable,str(ROOT/'tools/build_auras.py'),'--check'],check=True)
catalog=json.loads((ROOT/'assets/data/legion_catalog.json').read_text(encoding='utf-8'))
legacy=json.loads((ROOT/'assets/data/talents.json').read_text(encoding='utf-8'))
audit=json.loads((ROOT/'docs/aura-coverage.json').read_text(encoding='utf-8'))
evidence=json.loads((ROOT/'tools/data/legion_aura_evidence.json').read_text(encoding='utf-8'))
runtime=LuaRuntime(unpack_returned_tuples=True)
runtime.execute('''
function GetSpellTexture(id) return 'texture'..id end
function GetSpecialization() return specIndex end
function GetSpecializationInfo() return specId end
function UnitClass() return className,className end
function InCombatLockdown() return false end
function GetBuildInfo() return '7.3.5','26972' end
function GetAddOnMetadata() return '2.16.3' end
WeakAuras={regionTypes={icon={},aurabar={},group={},dynamicgroup={}}}
function WeakAuras.InternalVersion() return 26 end
function WeakAuras.IsLoginFinished() return true end
function WeakAuras.GetData() end
function WeakAuras.GetDataByUID() end
function WeakAuras.LoadOptions() return true end
function WeakAuras.PreAdd() end
function WeakAuras.Import(payload) lastPayload=payload; return true end
''')
for name in ('AuraDefinitions.lua','AuraTemplates.lua','Auras.lua'):
    runtime.execute((ROOT/'addon/ReboundBridge'/name).read_text(encoding='utf-8'))
g=runtime.globals()
assert set(g.ReboundAuraPackages.keys())=={v['id'] for v in catalog.values()}
assert len(audit['packages'])==36 and sum(len(p['talents']) for p in audit['packages'])==756
seen_ids=set();seen_uids=set();group_count=0;tracker_count=0;merged_count=0
personal=set()
for label,record in catalog.items():
    sid=record['id'];defs=g.ReboundAuraPackages[sid]
    g.specId=sid;g.specIndex=defs.specIndex;g.className=defs['class']
    assert g.ReboundAuras.OpenImport(g.ReboundAuras)[0]
    payload=g.lastPayload
    assert payload.d.id==defs.group.id and len(payload.c)>0
    policy=g.ReboundAuraTemplates.priorities[sid]
    rows=list(defs.trackers.values())
    assert set(policy.focus.values())=={t.auraId for t in rows if t.focus},label
    assert set(policy.short.values() if policy.short else [])=={t.castId for t in rows if t.shortTimer},label
    assert any(t.focus for t in rows) and any(t.kind in ('resource','power') for t in rows)
    assert len(payload.d.controlledChildren)==0
    group_count+=1
    talents=[t for row in record.get('talents',legacy.get(label,[])) for t in row]
    assert len(talents)==21
    for d in [payload.d]+list(payload.c.values()):
        assert d.id not in seen_ids and d.uid not in seen_uids,(label,d.id,d.uid)
        seen_ids.add(d.id);seen_uids.add(d.uid)
        assert len(d.uid)==11 and d.parent is None
        assert d.load['class'].single==defs['class'] and d.load.spec.single==defs.specIndex
    for index,definition in defs.trackers.items():
        tracker_count+=1
        display=payload.c[index];trigger=display.triggers[1].trigger
        if definition.focus:
            assert trigger.type=='aura2'
            changes=[c for c in display.conditions.values() if c.check.checks and
                     any(k.variable=='expirationTime' and k.value==3 for k in c.check.checks.values())]
            assert len(changes)==1 and changes[0].changes[1].property=='color',(label,definition.key)
        if definition.shortTimer:
            assert trigger.event=='Cooldown Progress (Spell)' and not trigger.use_showgcd
            assert not any(display.triggers[j].trigger.type=='custom' for j in range(1,len(display.triggers)+1)),(label,definition.key)
        if definition.kind in ('resource','power'):
            assert any(c.check.variable=='percentpower' and c.changes[1].property=='barColor'
                       for c in display.conditions.values()),label
        if definition.pairedCast:
            assert definition.recharge.castId==definition.pairedCast
            assert trigger.auraspellids[1]==str(definition.auraId)
        if definition.auraId==30108:
            assert set(trigger.auraspellids.values())==set('30108 233490 233496 233497 233498 233499'.split())
            assert trigger.combineMode=='showLowest' and trigger.ownOnly and display.subRegions[1].text_text=='%matchCount'
        if display.regionType=='icon':
            assert all(sub.text_anchorPoint!='OUTER_BOTTOM' for sub in display.subRegions.values()),(label,definition.key)
        # Active-region geometry is exercised by test_aura_layout.py.
        assert display.xOffset==0 and display.yOffset==0
        anchor=definition.castId in {253:{34026,120679,217200},254:{204147,214579},255:{190928,202800,200163,212436}}.get(sid,set()) and definition.kind=='cooldown'
        hunter_cd=defs['class']=='HUNTER' and definition.kind=='cooldown'
        assert bool(definition.combatAnchor)==anchor
        if definition.recharge:
            merged_count+=1
            cd=definition.recharge
            anchor=bool(cd.combatAnchor)
            ts=display.triggers
            assert not any(d.key==cd.key for d in defs.trackers.values()),(label,cd.key)
            assert ts.activeTriggerMode==-10 and ts.disjunctive=='custom'
            assert ts[1].trigger.type=='aura2' and ts[2].trigger.spellName==cd.castId
            assert ts[2].trigger.event=='Cooldown Progress (Spell)' and not ts[2].trigger.use_showgcd
            alive=len(ts)-1 if defs['class']=='HUNTER' else len(ts)
            assert ts[alive].trigger.use_alive and display.load.use_combat is None
            visible=runtime.eval(ts.customTriggerLogic)
            for active,recharging,gate,wanted in [(True,True,True,True),(True,False,False,True),
                    (False,True,True,True),(False,False,True,False),(False,True,False,False)]:
                values=[active,recharging]+[True]*(alive-2)
                if alive<len(ts):values.append(gate)
                else:wanted=active or recharging
                assert bool(visible(runtime.table_from(values)))==wanted,(label,cd.key)
                values[alive-1]=False
                assert not visible(runtime.table_from(values))
        if hunter_cd:
            assert display.load.use_combat and trigger.genericShowOn=='showAlways'
            assert len(display.triggers)==2 and display.triggers[2].trigger.event=='Conditions'
            charge=definition.castId in (120679,217200,214579,190928,200163,212436)
            assert trigger.track==('charges' if charge else 'auto')
            assert display.conditions[1].check.variable==('charges' if charge else 'onCooldown')
            if charge:
                assert display.subRegions[1].text_text=='%charges/%maxCharges'
                assert display.subRegions[2].text_text=='%p'
            if definition.castId==120679:
                assert set(display.load.talent.multi.keys())=={4,6} and display.load.use_talent==False
        if definition.kind=='resource' and definition.powerType==2:
            assert len(display.triggers)==1 and trigger.event=='Power' and not display.load.use_combat
        if sid==581 and definition.castId in (178740,203981):
            anchor=True
            if definition.castId==203981:
                assert trigger.matchesShowOn=='showOnActive' and not display.cooldown
                assert display.subRegions[1].text_text=='%stacks/5'
                assert [(c.check.op,c.check.value) for c in display.conditions.values() if c.check.variable=="stacks"]==[('==',4),('>=',5)]
            else:
                assert definition.recharge and display.subRegions[1].text_text=='%p'
                assert display.triggers[2].trigger.genericShowOn=='showOnCooldown'
        anchor=anchor or definition.focus
        secondary=not anchor and definition.kind in ('cooldown','charges','item_cd','service_cd')
        assert display.reboundAura.lane==('cooldown' if secondary else 'core' if anchor else 'mechanic')
        if secondary:
            if definition.readyReminder:
                assert sid==267 and definition.castId==196447 and display.load.use_combat and trigger.genericShowOn=='showAlways' and trigger.use_remaining and trigger.remaining_operator=='<=' and trigger.remaining=='3'
                assert display.triggers[2].trigger.ownOnly and display.triggers[2].trigger.auraspellids[1]=='157736'
            assert display.width==24 and display.height==24 and display.load.use_combat==(True if hunter_cd or definition.readyReminder else None)
            assert trigger.genericShowOn==('showAlways' if definition.readyReminder or hunter_cd else 'showOnCooldown')
        if definition.missing and trigger.unit=='player':
            personal.add((sid,definition.auraId))
            assert defs.templateVersion==(23 if sid==267 else 16) and display.load.use_combat is None
            assert trigger.matchesShowOn=='showAlways' and trigger.ownOnly
            assert len(display.triggers)==2 and display.triggers[2].trigger.use_alive
            assert any(sub.text_text=='%p' for sub in display.subRegions.values())
            change=display.conditions[1].changes[3]
            if sid==267:
                assert change.property=='sub.1.text_visible' and change.value is False
            else:
                assert change.value=='Missing'
        elif definition.auraId in MAINTENANCE_AURAS and sid not in (267,269,251):
            assert trigger.unit=='target' and display.load.use_combat and trigger.matchesShowOn=='showAlways'
            assert trigger.ownOnly and display.conditions[1].check.variable=='buffed'
        if trigger.event=='Cooldown Progress (Spell)' and defs['class']=='DEATHKNIGHT':
            assert trigger.use_matchedRune,(label,definition.key,'Rune starvation must not become spell cooldown')
        if definition.talent:
            assert talents[definition.talent-1]['id']==definition.talentId,(label,definition.key)
            assert display.load.talent.single==definition.talent
        if definition.kind=='group_aura':
            assert trigger.unit=='group' and trigger.ownOnly and trigger.debuffType=='HELPFUL'
            assert not trigger.showClones and trigger.useGroup_count and trigger.group_count=='0'
            assert trigger.group_countOperator=='>' and trigger.combineMode=='showLowest'
            assert display.subRegions[1].text_text=='%unitCount'
        if sid not in (267,269,251):
            assert trigger.type!='custom'
            pet_frenzy=sid==253 and definition.auraId==217200
            if pet_frenzy:
                assert definition.evidenceSource=='SimC 735-02 build 25901, spell 217200 effect 2'
                assert trigger.unit=='pet' and not trigger.ownOnly and trigger.auraspellids[1]=='217200'
                assert display.subRegions[1].text_text=='%stacks/3' and display.load.talent.single==5
            if definition.auraId and not pet_frenzy:
                source=next(r for r in evidence['records'] if r['spellId']==definition.auraId
                    and r['className']==defs['class'] and r['specIndex']==defs.specIndex
                    and r['kind'] in ('buff','debuff'))
                expected='group' if definition.kind=='group_aura' else source['unit']
                assert trigger.unit==expected,(label,definition.key,expected,trigger.unit)
                assert trigger.ownOnly==(expected!='pet'),(label,definition.key,'wrong caster ownership')

            if definition.auraId and not pet_frenzy:
                assert any(r['spellId']==definition.auraId and r['className']==defs['class'] and r['specIndex']==defs.specIndex and r['kind'] in ('buff','debuff') for r in evidence['records'])
            if definition.kind=='cooldown':
                assert trigger.genericShowOn==('showAlways' if hunter_cd else 'showOnCooldown') and not trigger.use_showgcd and not trigger.use_ignoreSpellKnown
    if sid in RESOURCES:
        actual=[d.powerType for d in defs.trackers.values() if d.kind=='resource']
        assert actual==RESOURCES[sid],label
    # Fresh builder output must not share mutable imported data.
    original=defs.trackers[1].key
    payload.c[1].reboundAura.key='user-edit'
    assert defs.trackers[1].key==original
    assert g.ReboundAuraTemplates.Build(g.ReboundAuraTemplates,defs).c[1].reboundAura.key==original

# Class-specific regressions: one count per recipient, not all buff instances;
# Stagger is type99 (never Energy), and healer packages use Mana.
def bykey(sid,key):
    return next(d for d in g.ReboundAuraPackages[sid].trackers.values() if d.key==key)
assert bykey(268,'power_99').powerType==99
assert bykey(256,'aura_194384').kind=='group_aura'
assert bykey(105,'aura_33763').kind=='group_aura'
assert bykey(65,'aura_53563').kind=='group_aura'
assert bykey(250,'aura_195181').stacks
assert bykey(252,'aura_194310').stacks
assert bykey(258,'aura_194249').stacks
assert len([d for d in g.ReboundAuraPackages[260].trackers.values() if d.auraId in (193356,193357,193358,193359,199600,199603)])==6
for sid in (65,256,257,264,270,105):assert bykey(sid,'power_0').powerType==0
g.specId=251;g.specIndex=2;g.className='DEATHKNIGHT'
prior=g.lastPayload
allowed,message=g.ReboundAuras.OpenImport(g.ReboundAuras,267)
assert not allowed and 'Specialization changed' in message
# Rejected stale review never invokes WA.Import.
assert runtime.eval('function(a,b) return a==b end')(g.lastPayload,prior)
assert g.ReboundAuras.OpenImport(g.ReboundAuras,251)[0]
assert merged_count==178
assert sum(len(a['pairedCasts']) for a in audit['packages'])==25
assert sum(a['displayCount'] for a in audit['packages'])==tracker_count
assert personal=={(267,235156),(265,235156),(250,195181),(263,194084)}
print(f'PASS: {group_count} independent spec packages, {tracker_count} trackers, {merged_count} unified timers, 756 talent records, exact source/spec gates, unique IDs, isolated builds and healer/tank mechanic regressions (mocks).')

for p in audit['packages']:
    assert p['gaps'] and p['liveAcceptance']=='pending' and p['gearSetCoverage']=='pending'
    assert all(t['coverage'] in ('mechanic','mechanic-and-cooldown','cooldown-only','review-required') for t in p['talents'])
print('PASS: 36-spec visibility hierarchy, maintenance warning gates and honest talent coverage categories.')

assert bykey(253,'aura_118455').unit=='pet'
for sid,spell in [(66,204018),(264,207400),(105,208253),(256,152118),(105,102351)]:
    assert bykey(sid,'aura_'+str(spell)).kind=='group_aura'
for sid,spell in [(262,188389),(62,114923),(62,210134),(259,16511),(260,196937),(577,208614)]:
    assert bykey(sid,'aura_'+str(spell)).auraId==spell
print('PASS: source-backed aura units for every generated mechanic, pet caster ownership, group recipients and newly covered effects.')
