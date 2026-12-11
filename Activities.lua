local _,N=...; local C=N.C; local A={}; N.A=A
A.categories={"Whatever","Questing","Professions","Exploration","Dungeons","Gold","Chaos"}
A.times={15,30,60,120}
A.skills={ [164]="Blacksmithing",[165]="Leatherworking",[171]="Alchemy",[182]="Herbalism",[185]="Cooking",[186]="Mining",[197]="Tailoring",[202]="Engineering",[333]="Enchanting",[356]="Fishing",[393]="Skinning",[129]="First Aid",[755]="Jewelcrafting",[773]="Inscription" }
-- Classic zone suggestions are estimates, not quest availability or travel guarantees.
A.zones={
 {"Elwynn Forest",1,10,"Alliance"},{"Dun Morogh",1,10,"Alliance"},{"Teldrassil",1,10,"Alliance"},{"Durotar",1,10,"Horde"},{"Mulgore",1,10,"Horde"},{"Tirisfal Glades",1,10,"Horde"},
 {"Westfall",10,20,"Alliance"},{"Loch Modan",10,20,"Alliance"},{"Darkshore",10,20,"Alliance"},{"Silverpine Forest",10,20,"Horde"},{"The Barrens",10,25,"Horde"},
 {"Redridge Mountains",15,25,"Alliance"},{"Stonetalon Mountains",15,27},{"Ashenvale",18,30},{"Duskwood",20,30,"Alliance"},{"Wetlands",20,30,"Alliance"},{"Hillsbrad Foothills",20,30},{"Thousand Needles",25,35},{"Desolace",30,40},{"Arathi Highlands",30,40},{"Stranglethorn Vale",30,45},{"Alterac Mountains",30,40},{"Badlands",35,45},{"Swamp of Sorrows",35,45},{"Dustwallow Marsh",35,45},{"Feralas",40,50},{"Tanaris",40,50},{"The Hinterlands",40,50},{"Searing Gorge",45,50},{"Azshara",45,55},{"Blasted Lands",45,55},{"Felwood",48,55},{"Un'Goro Crater",48,55},{"Burning Steppes",50,58},{"Western Plaguelands",51,58},{"Winterspring",55,60},{"Eastern Plaguelands",55,60},{"Silithus",55,60}}
function A.context()
  local ctx={level=C.num(C.call(UnitLevel,"player")),faction=C.str(C.call(UnitFactionGroup,"player")),zone=C.str(C.call(GetRealZoneText)),skills={},quests=C.quests(),dungeons={},group=C.call(IsInGroup)==true,money=C.num(C.call(GetMoney))}
  local _,class=C.call(UnitClass,"player"); ctx.class=C.str(class)
  if C_SkillInfo then
    local n=C.num(C.call(C_SkillInfo.GetNumSkillLines)) or 0
    for i=1,math.min(n,500) do
      local s=C.tab(C.call(C_SkillInfo.GetSkillLineInfo,i)); local id=s and C.num(s.skillID)
      if id and A.skills[id] and C.num(s.rank) and s.rank>0 then ctx.skills[id]={rank=s.rank,name=C.str(s.name) or A.skills[id],max=C.num(s.maxRank)} end
    end
    for id,name in pairs(A.skills) do
      if not ctx.skills[id] then local s=C.tab(C.call(C_SkillInfo.GetSkillLineInfoByID,id)); if s and C.num(s.rank) and s.rank>0 then ctx.skills[id]={rank=s.rank,name=C.str(s.name) or name,max=C.num(s.maxRank)} end end
    end
  end
  if ctx.level and C_LFGInfo then
    local ids=C.tab(C.call(C_LFGInfo.GetLevelUpInstances,ctx.level,false)) or {}
    local locks=C.tab(C.call(C_LFGInfo.GetLFDLockStates)); local blocked={}
    if locks then for _,v in pairs(locks) do v=C.tab(v); if v and C.num(v.lfgID) and ((C.num(v.reason) and v.reason>0) or C.safe(v.hideEntry)==true) then blocked[v.lfgID]=true end end end
    for _,id in ipairs(ids) do
      id=C.num(id); if id and not blocked[id] then local d=C.tab(C.call(C_LFGInfo.GetDungeonInfo,id)); if d and C.str(d.name) then ctx.dungeons[#ctx.dungeons+1]={id=id,name=d.name} end end
    end
  end
  return ctx
end
local function push(out,cat,id,title,desc,minutes,metric,target,extra)
  local a={category=cat,id=id,title=title,desc=desc,minutes=minutes,metric=metric,target=target,verification=metric=="manual" and "Honor" or "Tracked"}
  for k,v in pairs(extra or {}) do a[k]=v end; out[#out+1]=a
end
function A.candidates(ctx,category,budget)
  local out={}; local q={}
  for id,v in pairs(ctx.quests) do if v.complete==false and ctx.level and v.level and v.level<=ctx.level+3 and (not v.group or v.group<=1 or ctx.group) then q[#q+1]=id end end
  table.sort(q)
  for _,id in ipairs(q) do local v=ctx.quests[id]; push(out,"Questing","quest_"..id,"A Quest Too Far","Finish the objectives for: "..v.title,30,"quest",1,{questID=id}) end
  for _,n in ipairs({1,3,5}) do if #q>=n then push(out,"Questing","quests_"..n,n==1 and "One More Thing" or "Local Hero","Finish "..n.." currently eligible quest(s).",n*15,"quests",n,{eligible=q}) end end
  for id,s in pairs(ctx.skills) do
    if s.max and s.rank<s.max then for _,n in ipairs({1,5,10}) do if s.rank+n<=s.max then push(out,"Professions","skill_"..id.."_"..n,"Practice Makes Perfect","Gain "..n.." points in "..s.name..".",n==1 and 15 or n==5 and 30 or 60,"skill",n,{skillID=id}) end end end
    push(out,"Professions","craft_"..id,"Trade Secrets","Spend a short session using "..s.name..". Complete a useful gather, craft or service you choose.",15,"manual",1)
  end
  for _,z in ipairs(A.zones) do
    if ctx.level and ctx.level>=z[2] and ctx.level<=z[3] and (not z[4] or z[4]==ctx.faction) and ctx.zone~=z[1] then
      push(out,"Exploration","visit_"..z[1],"The Road Less Travelled","Travel to "..z[1]..". Suggested level "..z[2].."-"..z[3].."; check your route.",30,"zone",1,{zone=z[1]})
      push(out,"Questing","zonequest_"..z[1],"Off the Beaten Path","Visit "..z[1].." and complete a quest there if available.",60,"manual",1,{zone=z[1]})
    end
  end
  if ctx.zone then push(out,"Exploration","explore_here","Not All Who Wander","Explore your current zone: "..ctx.zone..". Find a point of interest you haven't visited.",15,"manual",1) end
  for _,d in ipairs(ctx.dungeons) do
    push(out,"Dungeons","dungeon_"..d.id,"Into the Unknown","Complete "..d.name.." with a suitable party. Check current access and travel.",60,"manual",1,{dungeon=d.name})
    push(out,"Dungeons","challenge_"..d.id,"Dungeon Wildcard","Complete "..d.name.." with an optional challenge agreed with your group.",60,"manual",1,{dungeon=d.name,challenge=true})
  end
  if ctx.money then for _,n in ipairs({1000,5000,10000}) do if ctx.level and (n<=1000 or ctx.level>=20) then push(out,"Gold","gold_"..n,"Copper Capitalist","Increase your carried money by "..(n/100).." silver, without transfers from your alts.",n==1000 and 15 or n==5000 and 30 or 60,"money",n) end end end
  push(out,"Chaos","photo","Postcard from Azeroth","Find a scenic location and take a screenshot.",15,"manual",1)
  push(out,"Chaos","road","A Long Way Home","Travel to a nearby destination without using a hearthstone or flight path.",30,"manual",1)
  push(out,"Chaos","kindness","A Little Kindness","Help another consenting player with a task, without expecting payment.",15,"manual",1)
  push(out,"Chaos","merchant","The Unlikely Merchant","Visit a vendor you rarely use and discover something interesting.",15,"manual",1)
  push(out,"Chaos","tour","Tourist Mode","Explore a landmark, read a sign or book, and return safely.",15,"manual",1)
  local final={}; for _,v in ipairs(out) do if (category=="Whatever" or v.category==category) and v.minutes<=budget then final[#final+1]=v end end
  table.sort(final,function(a,b)return a.id<b.id end); return final
end
function A.bonus(ctx,a,random)
  local b={"Take a screenshot at the destination.","Help a willing player along the way.","Find a named landmark during the adventure."}
  if a.category=="Dungeons" then b={"With group consent, try one boss without a health potion (abandon if unsafe).","With group consent, try an optional boss.","Finish the adventure without a player death."}; if ctx.class=="HUNTER" then b[#b+1]="With group consent, defeat a designated boss without your pet attacking; cancel if it endangers the group." elseif ctx.class=="WARLOCK" then b[#b+1]="With group consent, attempt a designated boss without demon attacks; cancel if unsafe." end end
  return b[(random or math.random)(#b)]
end
function A.roll(ctx,cat,budget,previous,random)
  local list=A.candidates(ctx,cat,budget); if #list==0 then return nil end
  local filtered={}; for _,a in ipairs(list) do if a.id~=previous then filtered[#filtered+1]=a end end; if #filtered>0 then list=filtered end
  local a=list[(random or math.random)(#list)]; a.bonus=A.bonus(ctx,a,random); return a
end
