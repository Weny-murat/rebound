-- V5 transports UTF-8 name/body as hex. Text is never executed or installed.
ReboundCustomMacros = {}
local api = ReboundCustomMacros
function api:Decode(value, limit)
  if not value or #value==0 or #value%2~=0 or #value>limit*2 or value:find('[^%x]') then return nil end
  return (value:gsub('%x%x',function(pair) return string.char(tonumber(pair,16)) end))
end
function api:Normalize(body)
  -- Legion GetMacroInfo includes a terminal LF that macros-cache records omit.
  -- Ignore only terminal line breaks; preserve command text and all spaces.
  return body and body:gsub('\r\n','\n'):gsub('\r','\n'):gsub('\n+$','')
end
function api:Check(name, body)
  if not name or #name==0 or #name>64 or name:find('%c') or name:match('^%s') or name:match('%s$') or
     not body or #body==0 or #body>1024 or body:find('%z') or body:match('^%s*$') then
    return nil, 'Invalid custom macro name or text.'
  end
  local found
  -- Legion has separate account and character slots. Reject duplicate names:
  -- name binding must not silently select the other macro scope.
  for index=1,(MAX_ACCOUNT_MACROS or 120)+(MAX_CHARACTER_MACROS or 18) do
    local current,_,text=GetMacroInfo(index)
    if current==name then
      if found then return nil, 'Duplicate in-game macro name: '..name..'. Give it a unique name.' end
      found=index
      if self:Normalize(text)~=self:Normalize(body) then
        return nil, 'Macro text differs: '..name..'. Update the profile or in-game macro, then preview again.'
      end
    end
  end
  if not found then return nil, 'Missing macro: '..name..'. Use Create macros, then preview again.', 'missing' end
  return found
end

function api:CreationPlan(payload)
  if type(payload)~='string' or #payload>100000 or not payload:match('^REBOUND:5:70305[\r\n]') then
    return nil,'Load a V5 import string containing custom macros first.'
  end
  local missing,seen={},{}
  for line in payload:gmatch('[^\r\n]+') do
    if line:sub(1,7)=='CUSTOM:' then
      local a,b,key=line:match('^CUSTOM:(%x+):(%x+)=([A-Z0-9%-]+)$')
      local name,body=self:Decode(a,64),self:Decode(b,1024)
      if not name or not body or not key or seen[name] then return nil,'Invalid or duplicate macro data.' end
      seen[name]=true
      local index,err,reason=self:Check(name,body)
      if not index then
        if reason~='missing' then return nil,err end
        -- Conservative byte limits prevent any client truncation.
        if #name>16 or #body>255 then return nil,'New macros require names <=16 bytes and text <=255 bytes: '..name end
        missing[#missing+1]={name=name,body=body}
      end
    end
  end
  if #missing>32 then return nil,'Too many new macros.' end
  local _,used=GetNumMacros()
  if not used or used+#missing>(MAX_CHARACTER_MACROS or 18) then return nil,'Not enough free character macro slots.' end
  return missing
end

function api:CreateMissing(payload)
  if InCombatLockdown() then return nil,'Leave combat before creating macros.' end
  local plan,err=self:CreationPlan(payload)
  if not plan then return nil,err end
  local created=0
  for _,macro in ipairs(plan) do
    local ok,index=pcall(CreateMacro,macro.name,'INV_Misc_QuestionMark',macro.body,true)
    if not ok or not index or self:Check(macro.name,macro.body)~=index then
      return nil,'Creation stopped at '..macro.name..'. '..created..' earlier macros were created; bindings were not changed. Review /macro before retrying.'
    end
    created=created+1
  end
  return created
end

function api:ValidateDefinition(row)
 if type(row)~='table' or row.kind~='macro' or type(row.name)~='string' or type(row.body)~='string' or
  #row.name==0 or #row.name>16 or row.name:find('%c') or row.name:match('^%s') or row.name:match('%s$') or
  #row.body==0 or #row.body>255 or row.body:find('%z') or row.body:match('^%s*$') then
  error('Macro needs a unique name (1-16 bytes) and body (1-255 bytes).')
 end
 return row
end
function api:Hex(value)return(value:gsub('.',function(c)return string.format('%02X',string.byte(c))end))end
function api:UtilityIdentity(value)
 if type(value)=='table' then self:ValidateDefinition(value);return 'macro:'..value.name end
 return type(value)..':'..tostring(value)
end
