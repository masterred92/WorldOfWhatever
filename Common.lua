local _, N = ...
local C = {}; N.C = C
function C.safe(v)
  if issecretvalue and issecretvalue(v) then return nil end
  return v
end
function C.call(f,...)
  if type(f) ~= "function" then return nil end
  local ok,a,b,c,d,e,g,h,i,j,k = pcall(f,...)
  if not ok then return nil end
  return C.safe(a),C.safe(b),C.safe(c),C.safe(d),C.safe(e),C.safe(g),C.safe(h),C.safe(i),C.safe(j),C.safe(k)
end
function C.num(v)
  v=C.safe(v); if type(v)=="number" and v==v and v>=0 and v<math.huge then return v end
end
function C.str(v) v=C.safe(v); if type(v)=="string" and v~="" then return v end end
function C.tab(v) v=C.safe(v); if type(v)=="table" then return v end end
function C.now() return C.num(C.call(time)) or 0 end
function C.combat() return C.call(InCombatLockdown)==true end
function C.short(v)
  if not C.num(v) then return "Unknown" end
  if v>=1000000 then return ("%.2fm"):format(v/1000000) end
  if v>=1000 then return ("%.1fk"):format(v/1000) end
  return ("%.0f"):format(v)
end
function C.say(s) print("|cffe2bd76"..N.title.."|r: "..s) end
function C.limit(t,n) while #t>n do table.remove(t,1) end end
function C.register(frame,events) for _,e in ipairs(events) do pcall(frame.RegisterEvent,frame,e) end end
function C.player() return C.str(C.call(UnitGUID,"player")) end
function C.party()
  local out={}; local n=C.num(C.call(GetNumSubgroupMembers)) or 0
  for i=0,math.min(n,4) do
    local u=i==0 and "player" or "party"..i
    local id=C.str(C.call(UnitGUID,u)); local name,realm=C.call(UnitFullName,u)
    if not name then name=C.call(UnitName,u) end
    local _,class=C.call(UnitClass,u)
    if id and C.str(name) then out[id]={name=name..(C.str(realm) and "-"..realm or ""),class=C.str(class),me=i==0} end
  end
  return out
end
function C.instance()
  local name,kind,difficulty,_,_,_,_,map=C.call(GetInstanceInfo)
  if kind=="party" and C.str(name) and C.num(map) then return name,map,difficulty end
end
function C.quests()
  local result={}; if not C_QuestLog then return result end
  local n=C.num(C.call(C_QuestLog.GetNumQuestLogEntries)) or 0
  for i=1,math.min(n,500) do
    local q=C.tab(C.call(C_QuestLog.GetInfo,i))
    if q and C.safe(q.isHeader)==false and C.safe(q.isHidden)~=true and C.num(q.questID) and C.str(q.title) then
      local id=q.questID; local complete=C.call(C_QuestLog.IsComplete,id)
      result[id]={id=id,title=q.title,level=C.num(q.level),group=C.num(q.suggestedGroup),complete=complete}
    end
  end
  return result
end
