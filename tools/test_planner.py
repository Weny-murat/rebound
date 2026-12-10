"""Web priority parity plus addon assignment coverage and movement safety."""
from pathlib import Path
import json,sys
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'build/test_deps'))
from lupa.lua51 import LuaRuntime
lua=LuaRuntime(unpack_returned_tuples=True)
for name in ['PlannerData.lua','Planner.lua']:
 lua.execute((ROOT/'addon/ReboundBridge'/name).read_text(encoding='utf-8'))
def table(v):
 if isinstance(v,dict):return lua.table_from({k:table(x) for k,x in v.items()})
 if isinstance(v,list):return lua.table_from([table(x) for x in v])
 return v
for c in json.loads((ROOT/'tools/data/planner_cases.json').read_text(encoding='utf-8')):
 d=table(dict(spec=c['spec'],mouse=c['mouse'],movement=c['movement'],pet=c['pet'],mode=c['mode'],talents=c['talents'],bindings={},locks={},excluded={},included={}))
 actions=[]
 for a in c['actions']:
  row=lua.globals().ReboundPlannerData[c['spec']].actions[a['id']]
  assert row is not None,(c['spec'],a)
  priority=lua.globals().ReboundPlanner.Priority(lua.globals().ReboundPlanner,d,row)
  assert priority==a['priority'],(c['spec'],a,priority)
  actions.append(row)
 actual=lua.globals().ReboundPlanner.Generate(lua.globals().ReboundPlanner,d,lua.table_from(actions))
 assigned=dict(actual.items())
 assert len(set(assigned.values()))==len(assigned),(c['spec'],'duplicate keys')
 for key in assigned.values(): assert key.split('-')[-1] not in c['movement'].values(),(c['spec'],'movement conflict',key)
 expected={int(k) for k in c['expected']}
 assert expected.issubset(assigned),(c['spec'],'lost recommended actions',expected-set(assigned))
 again=lua.globals().ReboundPlanner.Generate(lua.globals().ReboundPlanner,d,lua.table_from(actions))
 assert dict(again.items())==assigned,(c['spec'],'non-deterministic')
print('PASS: web priority parity, recommendation coverage, unique/movement-safe and deterministic addon assignments; exact key parity intentionally differs for mispress safety.')
