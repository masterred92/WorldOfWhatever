local addon,N=...; local C,A=N.C,N.A; local W={}; N.W=W
local db,character,proposal
W.achievements={}; local function trophy(id,title,field,target) W.achievements[#W.achievements+1]={id=id,title=title,field=field,target=target} end
for i,n in ipairs({1,3,5,10,25,50,100,250,500,1000}) do trophy("total_"..n,({"First Step","Getting Lost","Wayfarer","Regular Adventurer","Road Warrior","World Wanderer","Pathfinder","Living Legend","Road Less Travelled","Whatever Forever"})[i],"total",n) end
for _,c in ipairs({"Questing","Professions","Exploration","Dungeons","Gold","Chaos"}) do for _,n in ipairs({1,5,10,25,50}) do trophy(c.."_"..n,c.." - "..n.." adventures",c,n) end end
for _,f in ipairs({"verified","honor","bonus","variety"}) do for _,n in ipairs(f=="variety" and {2,4,6} or {1,5,10,25,50}) do trophy(f.."_"..n,f.." milestones - "..n,f,n) end end
function W.init(saved,id)
  db=type(saved)=="table" and saved or {}; db.schema=1; db.characters=db.characters or {}; db.history=db.history or {}; db.trophies=db.trophies or {}; db.stats=db.stats or {}; db.categories=db.categories or {}; db.settings=db.settings or {category="Whatever",budget=60,bonus=true}; db.settings.category=db.settings.category or "Whatever"; db.settings.budget=db.settings.budget or 60
  id=id or "unavailable"; character=db.characters[id] or {}; db.characters[id]=character; W.db=db; W.character=character; proposal=nil; return db
end
function W.proposal() return proposal end
function W.active() return character and character.active end
function W.roll(ctx,random)
  if not character or character.active then return nil,"Finish or abandon the active adventure first." end
  proposal=A.roll(ctx or A.context(),db.settings.category,db.settings.budget,proposal and proposal.id,random); if proposal then return proposal end; return nil,"No eligible activities with those filters. Increase time or choose another category."
end
function W.accept(ctx)
  if not character or character.active or not proposal then return false,"Nothing available to accept." end
  ctx=ctx or A.context(); local a=proposal; local valid=false
  for _,v in ipairs(A.candidates(ctx,db.settings.category,db.settings.budget)) do if v.id==a.id then a=v; a.bonus=proposal.bonus; valid=true; break end end
  if not valid then proposal=nil; return false,"Eligibility changed. Roll again." end
  a.started=C.now(); a.progress=0; a.seen={}; a.eligible=a.eligible or {}; if a.metric=="money" then a.baseline=ctx.money elseif a.metric=="skill" then a.baseline=ctx.skills[a.skillID] and ctx.skills[a.skillID].rank end
  if not db.settings.bonus then a.bonus=nil end
  character.active=a; proposal=nil; return true
end
function W.update(ctx)
  local a=W.active(); if not a or a.metric=="manual" then return end; ctx=ctx or A.context()
  local n
  if a.metric=="quest" then local q=ctx.quests[a.questID]; if q and q.complete==true then n=1 end
  elseif a.metric=="quests" then for _,id in ipairs(a.eligible) do local q=ctx.quests[id]; if q and q.complete==true then a.seen[id]=true end end; n=0; for _ in pairs(a.seen) do n=n+1 end
  elseif a.metric=="skill" then local s=ctx.skills[a.skillID]; if s and a.baseline then n=math.max(0,s.rank-a.baseline) end
  elseif a.metric=="money" then if ctx.money and a.baseline then n=math.max(0,ctx.money-a.baseline) end
  elseif a.metric=="zone" then if ctx.zone==a.zone then n=1 end end
  if n~=nil then a.progress=math.max(a.progress or 0,n) end
end
function W.turnin(id)
  local a=W.active(); if not a then return end
  if a.metric=="quest" and a.questID==id then a.progress=1 elseif a.metric=="quests" then for _,q in ipairs(a.eligible) do if q==id then a.seen[id]=true end end; local n=0; for _ in pairs(a.seen) do n=n+1 end; a.progress=n end
end
local function unlock()
  local n=0; for _,a in ipairs(W.achievements) do if not db.trophies[a.id] and (db.stats[a.field] or 0)>=a.target then db.trophies[a.id]=C.now(); n=n+1 end end; return n
end
function W.finish(honor,bonus)
  local a=W.active(); if not a then return false,"No active adventure." end
  if a.metric=="manual" then if not honor then return false,"Confirm this honor-system adventure first." end elseif (a.progress or 0)<a.target then return false,"Tracked objective is not yet complete." end
  local kind=a.metric=="manual" and "honor" or "verified"; local count=db.stats; count.total=(count.total or 0)+1; count[kind]=(count[kind] or 0)+1; count[a.category]=(count[a.category] or 0)+1; db.categories[a.category]=true; local variety=0; for _ in pairs(db.categories) do variety=variety+1 end; count.variety=variety
  if bonus and a.bonus then count.bonus=(count.bonus or 0)+1 end
  local renown=(kind=="verified" and 100 or 50)+(bonus and a.bonus and 25 or 0); count.renown=(count.renown or 0)+renown
  db.history[#db.history+1]={title=a.title,desc=a.desc,category=a.category,kind=kind,started=a.started,finished=C.now(),renown=renown,bonus=bonus and a.bonus or nil}; C.limit(db.history,100); character.active=nil; return true,"Adventure complete. +"..renown.." Renown; "..unlock().." new achievements."
end
function W.abandon() if character then character.active=nil end; proposal=nil end
local function tell(ok,msg) if msg then C.say(msg) end; if N.U then N.U.refresh() end; return ok end
function W.refresh() W.update(); if N.U then N.U.refresh() end end
local f=CreateFrame("Frame"); C.register(f,{"ADDON_LOADED","PLAYER_LOGIN","PLAYER_ENTERING_WORLD","QUEST_LOG_UPDATE","QUEST_TURNED_IN","SKILL_LINES_CHANGED","PLAYER_MONEY","ZONE_CHANGED_NEW_AREA","PLAYER_LEVEL_UP"})
f:SetScript("OnEvent",function(_,e,a)
  if e=="ADDON_LOADED" and a==addon then return end
  if e=="PLAYER_LOGIN" then local id=C.player(); if not id then C.say("Character identity unavailable; reload after login."); return end; WorldOfWhateverDB=W.init(WorldOfWhateverDB,id); W.refresh()
  elseif db then if e=="QUEST_TURNED_IN" and C.num(a) then W.turnin(a) end; W.refresh() end
end)
SLASH_WORLDOFWHATEVER1="/whatever"; SLASH_WORLDOFWHATEVER2="/wowever"
SlashCmdList.WORLDOFWHATEVER=function(msg)
  if not db then return end; msg=(msg or ""):lower():match("^%s*(.-)%s*$")
  if msg=="roll" then local a,why=W.roll(); if why then C.say(why) end; if N.U then N.U.show("Roll") end
  elseif msg=="accept" then tell(W.accept()) elseif msg=="finish" then W.update(); tell(W.finish(false,false)) elseif msg=="confirm" then tell(W.finish(true,false)) elseif msg=="abandon" then W.abandon(); W.refresh()
  elseif msg=="help" then C.say("/whatever, /whatever roll, accept, finish, confirm (honor), abandon") elseif N.U then N.U.toggle() end
end
