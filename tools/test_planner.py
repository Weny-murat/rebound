"""Exact assignment parity with web fixtures plus lock/exclusion guards."""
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
 assert {str(k):v for k,v in actual.items()}==c['expected'],(c['spec'],c['mouse'],c['movement'],dict(actual.items()),c['expected'])
print('PASS: exact web assignment/priority parity for all generated scenarios.')
