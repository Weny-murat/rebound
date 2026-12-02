-- Read-only, character-specific active actions. Never expands flyouts or off-spec tabs.
ReboundSpellbook={}
function ReboundSpellbook:Collect()
  local rows,seen={},{}
  local function scan(book,offset,count,source)
    for slot=offset+1,offset+count do
      local kind,id=GetSpellBookItemInfo(slot,book)
      local name=GetSpellBookItemName(slot,book)
      if (kind=='SPELL' or (book=='pet' and kind=='PETACTION')) and
          type(id)=='number' and id>0 and name and not IsPassiveSpell(slot,book) then
        local key=(book=='pet' and 'pet' or 'spell')..':'..id
        if not seen[key] then
          seen[key]=true
          rows[#rows+1]={id=id,name=name,kind=book=='pet' and 'pet' or 'spell',source=source}
        end
      end
    end
  end
  for tab=1,GetNumSpellTabs() do
    local name,_,offset,count,_,offSpec,hidden=GetSpellTabInfo(tab)
    if offset and count and (not offSpec or offSpec==0) and not hidden then scan('spell',offset,count,name) end
  end
  if GetProfessions and GetProfessionInfo then
    local professions={GetProfessions()}
    for index=1,6 do
      if professions[index] then
        local name,_,_,_,count,offset=GetProfessionInfo(professions[index])
        if offset and count then scan('professions',offset,count,name) end
      end
    end
  end
  local count=HasPetSpells and HasPetSpells()
  if type(count)=='number' then scan('pet',0,count,UnitCreatureFamily('pet') or 'Pet') end
  table.sort(rows,function(a,b) if a.kind==b.kind then return a.id<b.id end; return a.kind<b.kind end)
  return rows
end
function ReboundSpellbook:HasPlayerAction(id)
  for _,row in ipairs(self:Collect()) do if row.kind=='spell' and row.id==id then return true end end
  return false
end
function ReboundSpellbook:Export()
  local function hex(value)
    return (tostring(value or ''):gsub('.',function(c) return string.format('%02X',string.byte(c)) end))
  end
  local index=GetSpecialization()
  local spec=index and GetSpecializationInfo(index)
  if not spec then error('Select a specialization first.') end
  local lines={'REBOUND_BOOK:1:70305','SPEC:'..spec}
  for _,row in ipairs(self:Collect()) do
    lines[#lines+1]=row.kind..':'..row.id..':'..hex(row.name)..':'..hex(row.source)
  end
  return table.concat(lines,'\n')
end
