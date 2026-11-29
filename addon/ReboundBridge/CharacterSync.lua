-- Read-only character snapshot. WoW persists this on /reload or logout.
local function hex(text)
  return (tostring(text or ''):gsub('.',function(c) return string.format('%02X',string.byte(c)) end))
end
local function capture()
  local index=GetSpecialization and GetSpecialization()
  local spec=index and GetSpecializationInfo(index)
  if not spec then return end
  local version=GetBuildInfo()
  if version~='7.3.5' then return end
  local _,class=UnitClass('player')
  local lines={'REBOUND_CHARACTER:1', 'NAME:'..hex(UnitName('player')), 'REALM:'..hex(GetRealmName()),
    'CLASS:'..hex(class), 'SPEC:'..spec, 'TIME:'..time()}
  for slot=1,19 do
    local item=GetInventoryItemLink('player',slot)
    if item then lines[#lines+1]='EQUIP:'..slot..':'..hex(item) end
  end
  local group=GetActiveSpecGroup and GetActiveSpecGroup() or 1
  for row=1,7 do
    for column=1,3 do
      local _,_,_,selected,_,spellId=GetTalentInfo(row,column,group)
      if selected and spellId then lines[#lines+1]='TALENT:'..row..':'..spellId end
    end
  end
  for _,id in ipairs(ReboundSpecSpells[spec] or {}) do
    if IsPlayerSpell(id) then lines[#lines+1]='KNOWN:'..id end
  end
  for slot=1,(MAX_ACCOUNT_MACROS or 120)+(MAX_CHARACTER_MACROS or 18) do
    local name,_,body=GetMacroInfo(slot)
    if name and body then lines[#lines+1]='MACRO:'..slot..':'..hex(name)..':'..hex(body) end
  end
  ReboundCharacterSnapshot=hex(table.concat(lines,'\n'))
end
local frame=CreateFrame('Frame')
frame:RegisterEvent('PLAYER_LOGIN')
frame:RegisterEvent('PLAYER_LOGOUT')
frame:SetScript('OnEvent',capture)
ReboundCaptureCharacter=capture
