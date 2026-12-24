"""Deterministic offline WA packages; --check detects stale generated output.

Uses reviewed mechanic selections plus local evidence, never fetches or executes
external code. The three original hand-authored packages keep their IDs.
"""
from pathlib import Path
import argparse
import hashlib
import json
import re
import sys
from aura_rules import MECHANICS, TALENT_ALIASES, STACKS, GROUP_AURAS, RESOURCES, POWER_NAMES, GAPS, MAINTENANCE_AURAS
from legion_rules import CLASSES, LEGACY_ACTIONS

ROOT=Path(__file__).resolve().parent.parent
MARKER='-- BEGIN GENERATED ALL-SPEC PACKAGES (tools/build_auras.py)'
ORIGINAL={267,269,251}

def read(name):
    return json.loads((ROOT/name).read_text(encoding='utf-8-sig'))

def lua(value):
    if value is None: return 'nil'
    if value is True: return 'true'
    if value is False: return 'false'
    if isinstance(value,str): return json.dumps(value,ensure_ascii=False)
    if isinstance(value,(int,float)): return str(value)
    if isinstance(value,list): return '{'+','.join(lua(x) for x in value)+'}'
    return '{'+','.join(k+'='+lua(v) for k,v in value.items())+'}'

def norm(text):
    return re.sub(r'[^a-z0-9]','',text.lower())

def render():
    catalog=read('assets/data/legion_catalog.json')
    legacy=read('assets/data/talents.json')
    metadata=read('assets/data/legion_spell_metadata.json')
    evidence=read('tools/data/legion_aura_evidence.json')
    # Execute only our hand-authored data declarations (no client or WA code).
    sys.path.insert(0,str(ROOT/'build/test_deps'))
    from lupa.lua51 import LuaRuntime
    runtime=LuaRuntime()
    runtime.execute((ROOT/'addon/ReboundBridge/AuraDefinitions.lua').read_text(encoding='utf-8').split(MARKER)[0])
    spec_info={}
    for key,(_,display) in CLASSES.items():
        token=key.replace('_','').upper()
        for spec in read(f'assets/data/{key}_source.json')['specs']:
            spec_info[int(spec['id'])]=(token,int(spec['order'])+1,display,spec['name'])
    packages=[]; audits=[]
    for label,record in catalog.items():
        sid=record['id']; token,index,cls,name=spec_info[sid]
        talents=[t for row in record.get('talents',legacy.get(label,[])) for t in row]
        assert len(talents)==21,(label,len(talents))
        if sid in ORIGINAL:
            defs=runtime.globals().ReboundAuraPackages[sid]
            trackers=[{k:d[k] for k in ('key','label','kind','castId','auraId','talent','talentId') if d[k] is not None} for _,d in defs.trackers.items()]
            audits.append(dict(specId=sid,label=label,handAuthored=True,trackerCount=len(trackers),talents=[dict(index=i+1,id=t['id'],name=t['name'],
                trackers=[d['key'] for d in trackers if d.get('talentId')==t['id']],
                status='tracked' if any(d.get('talentId')==t['id'] for d in trackers) else 'review-required') for i,t in enumerate(talents)]))
            continue
        assert sid in MECHANICS and sid in GAPS and sid in RESOURCES,label
        source={(r['spellId'],r['kind']):r for r in evidence['records'] if r['className']==token and r['specIndex']==index}
        # WA templates list only the cast. SimC 735-02, spell_query=spell.id=217200
        # effect 2 targets Active Pet, lasts 8 seconds and stacks 3 times.
        if sid==253:
            source[217200,'buff']=dict(name='Dire Frenzy',kind='buff',unit='pet',line=None)
        by_name={norm(t['name']):(i+1,t['id']) for i,t in enumerate(talents)}
        talent_actions={a['id']:(i+1,t['id']) for i,t in enumerate(talents) for a in t.get('grants',[])}
        trackers=[]; pending=[]
        def add(key,label,kind,spell=None,**extra):
            prefix={'resource':'P','rune':'R','cooldown':'C','buff':'B','debuff':'D','group_aura':'G'}[kind]
            number=spell if spell is not None else extra.get('powerType',extra.get('rune',0))
            t=dict(key=key,label=label,kind=kind,uid=f'{prefix}{sid:03d}{number:07d}',castId=spell,**extra)
            trackers.append(t)
            return t
        for n,power in enumerate(RESOURCES[sid]):
            add(f'power_{power}',POWER_NAMES[power],'resource',powerType=power,x=0,y=38-n*32)
        if sid in (250,252):
            for rune in range(1,7): add(f'rune_{rune}',f'Rune {rune}','rune',rune=rune,x=(rune-3.5)*42,y=-4)
        for spell in MECHANICS[sid]:
            candidates=[r for (id,kind),r in source.items() if id==spell and kind in ('buff','debuff')]
            if not candidates:
                raise ValueError(f'{label}: missing aura evidence {spell}')
            # Selected IDs are unique buff/debuff meanings in these packages.
            assert len(candidates)==1,(label,spell,candidates)
            r=candidates[0]
            gate_name=TALENT_ALIASES.get(spell,r['name'])
            gate=by_name.get(norm(gate_name)) if gate_name else None
            if spell in TALENT_ALIASES and gate_name and not gate:
                pending.append(dict(spellId=spell,name=r['name'],reason='Talent alias absent in current catalog: '+gate_name))
                continue
            kind='group_aura' if spell in GROUP_AURAS else r['kind']
            t=add(f'aura_{spell}',r['name'],kind,spell,auraId=spell,stacks=spell in STACKS,
                  evidenceLine=r['line'],unit=r.get('unit'))
            if gate:t.update(talent=gate[0],talentId=gate[1])
            if sid==253 and spell==217200:
                t.update(evidenceSource='SimC 735-02 build 25901, spell 217200 effect 2',maxStacks=3)
            if spell in MAINTENANCE_AURAS:
                t['missing']=True
                if kind!='buff' or t.get('unit','player')!='player':
                    t['combat']=True
        actions=record.get('abilities')
        if actions is None:
            snapshot=read('assets/data/'+next(k for k,v in CLASSES.items() if v[0]==record['classId'])+'_source.json')
            spell_names={int(a['id']):a['name'] for bucket in snapshot['spells'].values() for a in bucket} if 'spells' in snapshot else {}
            actions=[dict(id=i,name=metadata.get(str(i),source.get((i,'ability'),{'name':spell_names.get(i,f'Spell {i}')}))['name'],role='Artifact' if i==record['artifact'] else 'Legacy') for i in LEGACY_ACTIONS[sid]]
        for t in talents: actions=actions+t.get('grants',[])
        seen=set()
        for action in actions:
            spell=action['id']
            if spell in seen:continue
            seen.add(spell)
            # Cooldown displays do not turn instant rotational actions into
            # permanent icons. Read native CD/charges and suppress the GCD.
            if (spell,'ability') not in source and spell not in talent_actions and action.get('role')!='Artifact': continue
            if action.get('role') in ('Optional','Movement','Control','Dispel'):continue
            t=add(f'cd_{spell}',action['name']+' CD','cooldown',spell,cooldownOnly=True,combat=True)
            if spell in talent_actions:
                gate=talent_actions[spell];t.update(talent=gate[0],talentId=gate[1])
        # The importer assigns a stable slot to every display in the spec.
        assert len({t['uid'] for t in trackers})==len(trackers),label
        group=f'Rebound / {cls} / {name}'
        p=dict(templateVersion=16,specId=sid,specIndex=index,className=token,label=f'{cls} / {name}',
               group=dict(id=group,uid=f'RB{sid:03d}Group1',key=f'{token}.{sid}'),trackers=trackers,
               summary=f'{cls.upper()} / {name.upper()} - MECHANIC TRACKERS\n\nResources, selected procs/auras and talent-gated cooldowns. Native timers for effects and their cooldowns. Friendly group auras show your affected-unit count and earliest expiry. Effect icons switch to the remaining cooldown, even below 45s. Standalone spell cooldowns normally require 45s total.\n\nOpen mechanics: {GAPS[sid]}\n\nGear/set interactions and live-client acceptance remain pending.')
        if any(t.get('missing') and 'combat' not in t for t in trackers):
            p['summary']+='\n\nPersonal maintenance buffs show remaining time or Missing between pulls without a target.'
        if token=='MONK':
            p['summary']=p['summary'].replace('Native timers','Icon swipes without countdown text')
        # Keep the Hunter combat reference small. These spells are not long-CD alerts.
        anchors={253:{34026,120679,217200},254:{204147,214579},255:{190928,202800,200163,212436}}
        if sid in anchors:
            for t in trackers:
                if t['kind']!='cooldown':continue
                t.update(cooldownOnly=False,combatAnchor=t['castId'] in anchors[sid],
                         showCharges=t['castId'] in {120679,217200,214579,190928,200163,212436})
            extra=' Dire Frenzy pet stacks are separate from spell charges.' if sid==253 else ''
            p['summary']=f'{cls.upper()} / {name.upper()} - COMBAT TRACKERS\n\nFocus, core attacks, cooldowns and active effects. Tracked combat icons stay visible when ready. Grey means cooling down with no charge available. Remaining charges and next recharge are shown separately.{extra}\n\nPending: {GAPS[sid]}'
        for t in trackers:t['id']=group+' / '+t['label']+(' ('+t['kind']+')' if t['kind'] in ('buff','debuff','group_aura') else '')
        assert len({t['id'] for t in trackers})==len(trackers),label
        packages.append(p)
        audits.append(dict(specId=sid,label=label,handAuthored=False,trackers=trackers,pending=pending,gaps=GAPS[sid],
            talents=[dict(index=i+1,id=t['id'],name=t['name'],trackers=[d['key'] for d in trackers if d.get('talentId')==t['id']],
                          status='tracked' if any(d.get('talentId')==t['id'] for d in trackers) else 'review-required',
                          note='Native aura/CD implemented; full interactions and live acceptance pending.' if any(d.get('talentId')==t['id'] for d in trackers) else 'No dedicated tracker yet; passive/stat/interaction must be reviewed before calling coverage complete.') for i,t in enumerate(talents)]))
    # Audit every package with the same definitions. A cooldown is not full
    # mechanic coverage; unselected native candidates require review, not import.
    for audit in audits:
        sid=audit['specId']
        token,index,_,_=spec_info[sid]
        if sid in ORIGINAL:
            rows=[dict(d.items()) for d in runtime.globals().ReboundAuraPackages[sid].trackers.values()]
        else:
            rows=next(p['trackers'] for p in packages if p['specId']==sid)
        audit['gaps']=GAPS[sid]
        audit['liveAcceptance']='pending'
        audit['gearSetCoverage']='pending'
        audit['trackerCount']=len(rows)
        aura_ids={r.get('auraId') for r in rows}
        audit['unselectedAuraCandidates']=[dict(spellId=r['spellId'],name=r['name'],kind=r['kind'])
            for r in evidence['records'] if r['className']==token and r['specIndex']==index
            and r['kind'] in ('buff','debuff') and r['spellId'] not in aura_ids]
        for talent in audit['talents']:
            kinds={r['kind'] for r in rows if r.get('talentId')==talent['id']}
            cooldown=bool(kinds & {'cooldown','charges','service_cd'})
            mechanic=bool(kinds-{'cooldown','charges','service_cd'})
            talent['coverage']='mechanic-and-cooldown' if mechanic and cooldown else 'mechanic' if mechanic else 'cooldown-only' if cooldown else 'review-required'
    assert len(packages)==33 and len(audits)==36
    generated=[MARKER,'-- Facts from the checked-in Legion catalog/evidence; do not edit generated rows.']
    for p in packages:
        p['class']=p.pop('className')
        head={k:v for k,v in p.items() if k!='trackers'}
        generated.append(f'ReboundAuraPackages[{p["specId"]}] = '+lua(head)[:-1]+',\n  trackers={\n'+''.join('    '+lua(t)+',\n' for t in p['trackers'])+'  }\n}')
    generated.append('-- END GENERATED ALL-SPEC PACKAGES\n')
    addon=ROOT/'addon/ReboundBridge/AuraDefinitions.lua'
    content=addon.read_text(encoding='utf-8').split(MARKER)[0].rstrip()+'\n\n'+'\n'.join(generated)
    runtime.execute(content)
    runtime.execute((ROOT/'addon/ReboundBridge/AuraTemplates.lua').read_text(encoding='utf-8'))
    for audit in audits:
        package=runtime.globals().ReboundAuraPackages[audit['specId']]
        rows=list(package.trackers.values())
        audit['displayCount']=len(rows)
        audit['focus']=[t.label or t.key for t in rows if t.focus]
        audit['shortTimers']=[t.label for t in rows if t.shortTimer or t.combatAnchor]
        audit['pairedCasts']={str(t.auraId):t.pairedCast for t in rows if t.pairedCast}
    report=dict(schema=1,client='7.3.5.26972',evidenceSHA256=evidence['sha256'],packages=audits)
    toc=addon.with_name('ReboundBridge.toc').read_text(encoding='utf-8-sig')
    version=next(line.split(':',1)[1].strip() for line in toc.splitlines() if line.startswith('## Version:'))
    docs=['# WeakAuras — 36 spec kapsamı','',
          f'Bridge {version} · Legion 7.3.5 build 26972. Hiçbir spec popülerliğe göre atlanmadı.',
          'Bu dosya `python tools/build_auras.py` ile üretilir; test/mock sonucu canlı kabul değildir.','',
          '**36 paketin bulunması, bütün mekaniklerin eksiksiz olduğu anlamına gelmez.**',
          'Kaynaklar ve talent kapıları katalogla eşleştirilir. Native proc, buff, DoT, kaynak ve CD',
          'takipleri vardır; özel karar/snapshot/guardian/gear mekanikleri aşağıda açıkça bekler.',
          'İlk üç elle hazırlanmış paketin ayrıntıları [Destruction](WEAKAURAS_DESTRUCTION.tr.md)',
          've [WW/Frost](WEAKAURAS_SPEC_AUDIT.tr.md) denetimlerindedir.','',
          'Healer grup auraları yalnız oyuncunun uyguladıklarını sayar: etkilenen kişi sayısı ve',
          'ilk sona erecek eşleşme gösterilir. Bu, raid frame veya heal önerisi değildir.',
          'Hunter savaşta hazır ve bekleyen becerileri gösterir. Seçili kısa süreler ve birleşik ikonlar 45 sn filtresinden muaftır.',
          'Brewmaster Stagger, native WA Power99 ile UnitStagger / maksimum can değerini okur.',
          'Her göstergenin sabit yeri vardır. Hedef veya proc değişince diğer ikonlar kaymaz.','',
          'Aynı becerinin aktif etkisi ve bekleme süresi tek ikonda sırayla görünür.',
          'Tablodaki sayılar birleştirme sonrasındaki gösterge sayılarıdır. Öncelikli süreler son 3 saniyede renk değiştirir.',
          'Hunter paketlerinde kullanım hakları ve sonraki hak süresi ayrı gösterilir.',
          'Custom Lua görünür ikonları yerleştirir ve aktif etkiye öncelik verir.','',
          '## Paketler','', '| Spec | Gösterge | Öncelikli etkiler | Seçili bağımsız süreler | Açık mekanikler |','| --- | --- | --- | --- | --- |']
    for a in audits:
        docs.append(f'| {a["label"]} ({a["specId"]}) | {a["displayCount"]} | '+', '.join(a['focus'])+' | '+', '.join(a['shortTimers'])+' | '+a['gaps']+' |')
    docs+=['','## Talent denetimi','',
           'JSON coverage alanı mechanic / mechanic-and-cooldown / cooldown-only / review-required ayrımını yapar.',
           'unselectedAuraCandidates yerel kaynakta bulunan inceleme adaylarıdır; her biri eksik veya gerekli değildir.',
           'Bütün paketlerde canlı kabul ve gear/set katmanı ayrıca pending olarak tutulur.','',
           '36 × 21 = **756 talent** envanteri JSON raporundadır. `tracked`, yalnız bağlanan',
           'aura/CD var demektir; tüm etkiler tamamlandı demek değildir. `review-required`',
           'talent için ayrı takip gereksinimi henüz kapanmamıştır. Pasif diye otomatik olarak',
           'tamamlandı işaretlenmez. İlk üç paketin bağları ayrı testte gerçek manifestle denetlenir.',
           '[Makine okunur kapsam](aura-coverage.json).','',
           '## Kabul sırası','',
           'Her spec: doğru grup → import/iptal → reload → talent değişimi → kaynak/proc tüketimi →',
           'hedef değişimi/ölümü → başka oyuncunun aurasını ayırma → savunma/CD → spec geri dönüşü.',
           'Healer: solo, party ve raid kendi HoT/absorb sayımı. Tank: kaynak, aktif savunma,',
           'stack tüketimi ve Stagger. Özel mekanikler gerçek spell/aura olaylarıyla doğrulanmalı.',
           'Kişisel gruplar korunur; yeni paket eskisini sessizce değiştirmez.','']
    return {addon:content,ROOT/'docs/aura-coverage.json':json.dumps(report,ensure_ascii=False,indent=2)+'\n',
            ROOT/'docs/WEAKAURAS_ALL_SPECS.tr.md':'\n'.join(docs)}

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--check',action='store_true');args=parser.parse_args()
    stale=[]
    for path,content in render().items():
        if args.check:
            if not path.exists() or path.read_text(encoding='utf-8')!=content:stale.append(str(path.relative_to(ROOT)))
        else:path.write_text(content,encoding='utf-8',newline='\n')
    if stale:raise SystemExit('Stale generated files: '+', '.join(stale))
    print('PASS: 36 packages / 756 talent inventory; offline generation '+('matches' if args.check else 'written'))

if __name__=='__main__':main()
