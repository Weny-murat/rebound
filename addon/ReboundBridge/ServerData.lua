-- NPC IDs from Method Dungeon Tools Legion, b49fde222f325f6c421c585c39985b920383ef68.
-- Roster only. No stun or interrupt assumptions.
ReboundServer={trash={}}
local R=ReboundServer
for _,npc in ipairs({
 90997,90998,91000,91001,91006,91008,91332,91782,91783,91785,91786,91787,
 91790,91792,91793,91794,91796,92387,92610,95674,95766,95769,95771,95772,
 95779,95832,95834,95842,95843,95861,95920,95939,95947,96247,96480,96574,
 96584,96587,96608,96609,96611,96640,96657,96664,96677,96934,97043,97068,
 97081,97083,97084,97087,97097,97119,97163,97170,97171,97172,97173,97182,
 97185,97197,97200,97202,97219,97365,97677,97678,98173,98177,98243,98275,
 98280,98362,98366,98368,98370,98406,98425,98521,98533,98538,98677,98681,
 98691,98706,98728,98732,98733,98756,98759,98770,98792,98810,98813,98900,
 98919,98926,98954,98963,98973,99033,99188,99307,99358,99359,99360,99365,
 99366,99630,99649,99804,99956,100216,100248,100249,100250,100364,100526,100527,
 100529,100531,100539,101414,101437,101438,101549,101637,101639,101679,101839,101991,
 102094,102095,102104,102232,102253,102351,102375,102404,102430,102566,102583,102584,
 102788,103459,104247,104251,104270,104273,104274,104275,104277,104278,104295,104300,
 105617,105629,105636,105651,105682,105699,105703,105704,105705,105706,105715,105876,
 105915,105921,105952,106059,106787,108151,111563,111637,113537,113699,114334,114338,
 114364,114526,114541,114542,114544,114584,114624,114625,114626,114627,114628,114629,
 114632,114633,114634,114636,114637,114712,114714,114715,114716,114783,114792,114794,
 114796,114801,114802,114803,114804,115019,115020,115115,115388,115417,115418,115419,
 115484,115486,115488,115757,115765,115831,116549,116550,118700,118703,118704,118705,
 118706,118712,118713,118716,118717,118719,118723,118724,119923,119930,119952,119977,
 119978,120366,120550,120770,120778,120779,121553,121569,122322,122398,122401,122403,
 122404,122405,122407,122408,122412,122413,122421,122423,122478,122560,122571,124171,
 124947,125857,125860,
}) do R.trash[npc]=true end

function R:Scope(zone,difficulty)
 local key=table.concat({GetRealmName() or '?',zone or 0,difficulty or 0},'/')
 ReboundObservations=ReboundObservations or {}
 local db=ReboundObservations[key]
 if not db then
  db={control={},timers={}}
  ReboundObservations[key]=db
 end
 return db
end

function R:Record(source,spell,result,detail)
 ReboundObservations=ReboundObservations or {}
 local rows=ReboundObservations.recent or {}
 ReboundObservations.recent=rows
 if source and not (ReboundTimerDB and ReboundTimerDB.logging==false) then
  rows[#rows+1]={when=time(),source=source,spell=spell,result=result,detail=detail}
  if #rows>250 then table.remove(rows,1) end
 end
 return rows
end

-- Never generalize a miss to every stun or permanently blacklist a creature.
function R:Result(db,npc,ability,success,guid)
 if ReboundTimerDB and ReboundTimerDB.logging==false then return end
 local key=npc..'/'..ability
 local row=db.control[key]
 if not row or time()-row.at>7*86400 then row={hits=0,misses=0};db.control[key]=row end
 row.at=time()
 if success then
  row.hits=row.hits+1;row.misses=0;row.last=nil
 elseif row.last~=guid then
  row.last=guid;row.misses=row.misses+1
 end
end
function R:Confidence(db,npc,ability)
 local row=db.control[npc..'/'..ability]
 if not row or time()-row.at>7*86400 then return 0 end
 if row.misses>=2 then return -1 end
 return row.misses==0 and row.hits>0 and 1 or 0
end

-- Use a rolling median only after three consistent samples. A changed server
-- schedule falls back to live events while the old measurements age out.
function R:Interval(db,key,seconds)
 local row=db.timers[key]
 if row and time()-row.at>7*86400 then row=nil;db.timers[key]=nil end
 if seconds and seconds>=2 and seconds<=900 and not (ReboundTimerDB and ReboundTimerDB.logging==false) then
  if not row then row={};db.timers[key]=row end
  row.at=time()
  row[#row+1]=seconds
  if #row>5 then table.remove(row,1) end
 end
 if not row or #row<3 then return end
 local sorted={unpack(row)}
 table.sort(sorted)
 local median=sorted[math.ceil(#sorted/2)]
 if sorted[#sorted]-sorted[1]<=math.max(1,median*.05) then return math.floor(median*10+.5)/10 end
end
