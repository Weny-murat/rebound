import 'dart:convert';
import 'dart:io';
import 'package:rebound/model.dart';
import 'package:rebound/legion_catalog.dart';
import 'package:rebound/recommendation_rules.dart';
String lua(dynamic v) {
 if (v==null) return 'nil';
 if (v is String) return jsonEncode(v);
 if (v is bool || v is num) return '$v';
 if (v is List) return '{${v.map(lua).join(',')}}';
 return '{${(v as Map).entries.map((e)=>'[${lua(e.key)}]=${lua(e.value)}').join(',')}}';
}
void main() {
 final data=<int,dynamic>{}; final cases=<dynamic>[];
 for(final spec in catalogs.keys){
  final p=Profile(spec); final id=legionSpecs[spec]!['id'] as int;
  final all={for(final a in [...p.abilities,...p.talentRows.expand((r)=>r).expand((t)=>t.grants)]) a.id:a};
  data[id]={'name':spec,'talents':[for(final row in p.talentRows) [for(final t in row) {'id':t.id,'name':t.name,'grants':t.grants.map((a)=>a.id).toList(),'replaces':t.replaces}]],'actions':{for(final a in all.values) if(!a.isMacro && a.flyout==null) a.id:{
   'id':a.id,'name':a.name,'role':a.role,'stationary':stationaryCastSpells.contains(a.id),
   'raid':recommendAbility(a.id,spec,{},'none').priority,
   'dungeon':recommendAbility(a.id,spec,{},'none',pveMode:'dungeon').priority,
   'shared':(Profile(spec)..sideButtons=false).sharedRoleKey(a),
   'mouse':a.role=='Defensive'?'BUTTON5':a.role=='Interrupt'||a.id==47528?'BUTTON4':null,
  }}};
  for(final variant in [null,...p.talentRows.expand((r)=>r)]) for(final mouse in (variant==null?[false,true]:[false])) for(final free in (variant==null?[false,true]:[true])) {
   final q=Profile(spec)..sideButtons=mouse;
   if(free){q.movement..clear()..addAll({'MOVEFORWARD':'W','STRAFELEFT':'A','STRAFERIGHT':'D'});}
   if(variant!=null){final row=q.talentRows.indexWhere((r)=>r.any((t)=>t.id==variant.id));q.selectTalent(row,variant.id);}
   q.suggest();
   cases.add({'spec':id,'mouse':mouse,'movement':q.movement,'pet':q.activePet,'mode':q.pveMode,
    'talents':q.selectedTalents.values.toList(),'actions':[for(final a in q.active) {'id':a.id,'priority':q.recommendation(a.id).priority}],
    'expected':{for(final e in q.bindings.entries)'${e.key}':e.value}});
  }
 }
 File('addon/ReboundBridge/PlannerData.lua').writeAsStringSync('-- Generated from the web model by tools/build_planner_data.dart.\nReboundPlannerData=${lua(data)}\n');
 File('tools/data/planner_cases.json').writeAsStringSync(jsonEncode(cases)+'\n');
 stdout.writeln('Generated ${data.length} specs and ${cases.length} web parity cases.');
}
