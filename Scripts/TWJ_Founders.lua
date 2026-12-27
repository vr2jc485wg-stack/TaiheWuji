local M=GameMain:NewMod("TWJ_Founders")
local X=CS.XiaWorld
local ids={{76018202,76018201,"無極","YGTiger"},{76018204,76018203,"無山","YGCattle"},{76018209,76018208,"無天","YGBear"},{76018207,76018205,"無渡","Human"},
 {200131,1043,"分米倉木",nil,200132},{200189,1071,"提拉米蘇",nil,200190},
 {200177,1065,"陸夫人",nil,200178},{200185,1069,"申申如也",nil,200186},{200197,1075,"飛羽仙狂",nil,200198}}
-- Exact mod IDs only. YaoGuai may substitute story 310001 for the adult slot.
local traits={
 {{"DeepPotential","慧根"},{"LunHui_17","劍癡"}},
 {{"TWJ_Mountain","不動如山"}},
 {{"TWJ_Sky","裂天爪"}}
}
local function rid(n)
 local ok,k=pcall(function()return n.Reaincarnate end)
 if ok then return tonumber(k) end
end
local function raceName(n)
 local ok,name=pcall(function()return n.Race and n.Race.Name end)
 if ok and name and name~="" then return name end
 local alt,code=pcall(function()return n.RaceDefName end)
 if alt then return code end
end
local function hasStory(n,id)
 local b=n.PropertyMgr.BackStory
 if b then
  local ok,size=pcall(function()return b.Length end)
  if not ok or size==nil then size=b.Count end
  for k=0,size-1 do if b[k] and b[k].ID==id then return true end end end
 return false
end
local function match(n)
 if not n or not n.PropertyMgr then return end
 local token=rid(n)
 for i,v in ipairs(ids) do
  if token==v[2] and v[4] then
   if raceName(n)==v[4] then return i end
   return
  end
 end
 for i,v in ipairs(ids) do
  if hasStory(n,v[1]) and ((v[5] and hasStory(n,v[5])) or (v[4] and raceName(n)==v[4])) then return i end
 end
end
function M:Identifies(n,story)
 local i=match(n)
 return i~=nil and ids[i][1]==story
end
local laws={
 {"Body_Gong_1","太古形意六合真体","YaoZuJueQi"},
 {"Body_Gong_2","蛮极金身","YaoZuJueQi"},
 {"Body_Gong_3","妖祖圣体","YaoZuJueQi"},
 {"Body_Gong_5","败灭邪体","YaoZuJueQi"},
 {"God_Gong_1","九天应元雷声普化玉书","HongChenZhongSheng"},
 {"God_Gong_2","诸天八部成就法","HongChenZhongSheng"},
 {"God_Gong_3","幽冥十方太乙救苦经","HongChenZhongSheng"},
 {"Gong_10_Huo","三阳三昧丙丁炼火诀",""},
 {"Gong_11_Tu","葵花炼神大法",""},
 {"Gong_12_None","太元五符云箓","MiFaXuanZhang"},
 {"Gong_13_None","玄天真武两仪妙道","WuDang"},
 {"Gong_1_Shui","太和十六洞天",""},
 {"Gong_2_Mu","己寅九冲多宝真解",""},
 {"Gong_3_Jin","七杀剑诀",""},
 {"Gong_4_None","玉清仙法",""},
 {"Gong_5_Tu","偷天诀",""},
 {"Gong_6_Huo","九转金丹直指",""},
 {"Gong_7_Huo","太上忘情道",""},
 {"Gong_8_Jin","北斗洞心劫法",""},
 {"Gong_9_Mu","长生六道轮回经",""}
}
local function unlock(ctx)
 local school=X.SchoolMgr.Instance
 local missing={}
 for _,v in ipairs(laws) do
  local ok,got=pcall(function()
   if school:IsGongUnLocked(v[1]) then return true end
   local def=X.PracticeMgr.Instance:GetGongDef(v[1])
   if not def or def.Name~=v[1] then return false end
   if v[3]~="" then
    local w=ctx or world or WorldLua or X.World.Instance
    if not w:IsDlcInstalled(v[3]) then return false end
   end
   school:UnLockGong(v[1],false)
   return school:IsGongUnLocked(v[1])
  end)
  if not ok or not got then missing[#missing+1]=v[2] end
 end
 return "門派已解鎖 "..(#laws-#missing).."/"..#laws..(#missing>0 and "。未確認或未安裝："..table.concat(missing,"、") or "。")
end
local function census()
 local list=X.World.Instance.map.Things:GetPlayerActiveNpcs()
 local team={}
 for i=0,list.Count-1 do
  local n=list[i]
  local j=match(n)
  if j and not n.IsDeath then
   if team[j] and j<=3 then error("duplicate Taihe founder") end
   team[j]=n
  end
 end
 return team
end
-- Keep the original DayCount gate. Do not assume a start offset or use the seasonal day.
local function validDay(d)
 return type(d)=="number" and d>=0 and d<=2147483647 and d%1==0
end
local function parseDay(raw)
 if type(raw)=="number" then
  if validDay(raw) then return raw,"數值" end
  return nil,"數值無效"
 end
 if type(raw)=="string" then
  local d=tonumber(raw)
  if validDay(d) then return d,"文字" end
  return nil,"文字無效"
 end
 if type(raw)~="userdata" and type(raw)~="table" then return nil,"欄位缺失或類型不符" end
 -- Same numeric coercion as the game's Lib.ToNumber. Never guess from embedded digits.
 local ok,d=pcall(function()
  if Lib and Lib.ToNumber then return Lib.ToNumber(raw) end
  return raw+0
 end)
 local oldOK,old=pcall(function()return tonumber(tostring(raw))end)
 if ok and type(d)=="number" then
  if not validDay(d) then return nil,"轉換數值無效" end
  if oldOK and old and old~=d then return nil,"兩種讀數不一致" end
  return d,"遊戲數值轉換"
 end
 if oldOK and validDay(old) then return old,"文字後備" end
 return nil,"無法轉換"
end
local function day()
 local ok,raw=pcall(function()return X.World.Instance.DayCount end)
 if not ok then return nil,"讀取失敗" end
 local d,source=parseDay(raw)
 return d,source,raw
end
function M:Date20()
 local d,source,raw=day()
 local oldOK,old=pcall(function()return tonumber(tostring(raw))end)
 local oldText=oldOK and type(old)=="number" and tostring(old) or "？"
 local why=not d and "D07A 日期未確認" or (d>1 and "D07B 超出首日範圍" or "符合首日範圍")
 return "DayCount = "..(d and tostring(d) or "？").."（"..source.."）\n舊版讀數 = "..oldText.."\n"..why.."。此頁只查詢，未執行補回。"
end
local function hasFeature(pm,key)
 local ok,yes=pcall(function()return pm:CheckFeature(key)end)
 if ok and yes==true then return true end
 local list=pm.FeatureList
 if list then
  for i=0,list.Count-1 do
   if list[i] and list[i].Name==key then return true end
  end
 end
 assert(ok and yes==false)
 return false
end
local function applyStory(n,j)
 local id=ids[j][1]
 if hasStory(n,id) or not hasStory(n,310001) or rid(n)~=ids[j][2] then return end
 local marker="s"..id
 if M.attempt[marker] then return end
 local def=X.NpcMgr.Instance:GetStory(id)
 if not def or def.ID~=id or def.Race~=ids[j][4] or not n.PropertyMgr.EffectStory then return end
 -- An effect can partially apply even on error. Never call twice in this save.
 M.attempt[marker]=true
 n.PropertyMgr:EffectStory(def,false)
end
local function restoreOne(n,j)
 local pm=n.PropertyMgr
 pcall(applyStory,n,j)
 for _,pair in ipairs(traits[j]) do
  pcall(function()
   local marker="f"..j..pair[1]
   if M.attempt[marker] or hasFeature(pm,pair[1]) or not pm.AddFeature then return end
   local f=X.NpcMgr.Instance.FeatureMgr:GetDef(pair[1])
   if not f or f.Name~=pair[1] then return end
   M.attempt[marker]=true
   pm:AddFeature(pair[1])
  end)
 end
end
local function report(team)
 local lines={}
 for j=1,3 do
  local n=team[j]
  if not n then lines[j]=ids[j][3].." 未識別"
  else
   local row={ids[j][3],hasStory(n,ids[j][1]) and "歷世✓" or "歷世未確認"}
   for _,f in ipairs(traits[j]) do
    local ok,yes=pcall(hasFeature,n.PropertyMgr,f[1])
    row[#row+1]=f[2]..(ok and (yes and "✓" or "缺") or "？")
   end
   lines[j]=table.concat(row," ")
  end
 end
 return table.concat(lines,"\n")
end
local function recoverCoffer(n)
 if M.attempt.coffer then return end
 local name="Item_TWJ_Coffer"
 local mgr=X.ThingMgr.Instance
 local map=X.World.Instance.map
 local all=mgr:GetThingList(X.g_emThingType.Item,name)
 if not all or type(all.Count)~="number" then return end
 if all.Count>0 or map.Things:CheckItemCount(name,1)==true then M.attempt.coffer=true return end
 if map.Things:CheckItemCount(name,1)~=false then return end
 local def=mgr:GetDef(X.g_emThingType.Item,name,false)
 if not def or def.Name~=name then return end
 local k=map:GetWalkableAround(n.Key,4,true)
 if not k or k<=0 or not map:CheckKeyVaild(k) or not map:CheckGridWalkAble(k,true) then return end
 M.attempt.coffer=true
 mgr:AddItemThing(k,name,map,1,false)
end
local function restorePresent(team,coffer)
 if not team[1] then return false end
 for j=1,3 do
  if team[j] then restoreOne(team[j],j) end
 end
 if coffer then pcall(recoverCoffer,team[1]) end
 return true
end
local function repair(team,coffer)
 local d=day()
 if not d or d>1 then return false end
 return restorePresent(team,coffer)
end
-- 0.9.19. No track(), durability calls or automatic joins on the check path.
-- Never apply a missing effect twice to discover whether the last call succeeded.
local function auditRoster()
 local ok,list=pcall(function() return X.World.Instance.map.Things:GetPlayerActiveNpcs() end)
 if not ok or not list then return nil,"Roster" end
 local team,near={},{}
 local seen=0
 local status="Read"
 local complete=pcall(function()
  for i=0,list.Count-1 do
   local n=list[i]
   if n and n.PropertyMgr and not n.IsDeath then
    seen=seen+1
    local j=match(n)
    if j and j<=3 then
     if team[j] then status="Duplicate" return end
     team[j]=n
    else
     local race=raceName(n)
     for k=1,3 do
      if rid(n)==ids[k][2] then near[k]="Race"
      elseif race==ids[k][4] and not near[k] then near[k]="Token" end
     end
    end
   end
  end
  status="OK"
 end)
 if not complete or status~="OK" then return nil,status end
 if seen==0 then return nil,"Empty" end
 return team,"OK",near
end
local function featureState(n,f,j)
 local ok,yes=pcall(hasFeature,n.PropertyMgr,f[1])
 if not ok then return "Read" end
 if yes then return "OK" end
 if M.attempt["f"..j..f[1]] then return "Tried" end
 local got,def=pcall(function() return X.NpcMgr.Instance.FeatureMgr:GetDef(f[1]) end)
 if not got or not def or def.Name~=f[1] then return "Definition" end
 return "Feature"
end
local function storyState(n,j)
 local id=ids[j][1]
 if hasStory(n,id) then return "OK" end
 if M.attempt["s"..id] then return "Tried" end
 if not hasStory(n,310001) then return "Other" end
 local ok,def=pcall(function()return X.NpcMgr.Instance:GetStory(id)end)
 if not ok or not def or def.ID~=id or def.Race~=ids[j][4] then return "Definition" end
 return "Story"
end
local function auditOne(team,near,j)
 local n=team[j]
 if not n then return near[j] or "Absent" end
 local state=storyState(n,j)
 for _,f in ipairs(traits[j]) do
  local fs=featureState(n,f,j)
  if fs=="Read" or fs=="Tried" or fs=="Definition" then return fs end
  if fs~="OK" and state=="OK" then state=fs end
 end
 return state
end
-- Manual recovery is reachable only through the separate confirmation menu.
-- Validate all targets and pending definitions before the first effect. Old attempt
-- markers remain authoritative even if the API wrote only part of an effect.
local function preflight20(team,near)
 for j=1,3 do
  local n=team[j]
  if near[j]=="Race" then return "Race",j end
  if not n then return near[j] or "Absent",j end
  if rid(n)~=ids[j][2] then return "Token",j end
  if raceName(n)~=ids[j][4] then return "Race",j end
  local pm=n.PropertyMgr
  if not hasStory(n,ids[j][1]) and not hasStory(n,310001) then return "Other",j end
  local st=storyState(n,j)
  if st=="Definition" or st=="Other" then return st,j end
  if st=="Story" and not pm.EffectStory then return "Read" end
  for _,f in ipairs(traits[j]) do
   local fs=featureState(n,f,j)
   if fs=="Definition" then return fs,j end
   if fs=="Read" or (fs=="Feature" and not pm.AddFeature) then return "Read" end
  end
 end
 return "OK"
end
function M:Check19(op)
 local team,status,near=auditRoster()
 if not team then return status end
 if op=="restore" or op=="manual20" then
  if op=="manual20" then
   local ok,why,index=pcall(preflight20,team,near)
   if not ok then return "Read" end
   if why~="OK" then return why,index end
  else
   local d=day()
   if not d then return "UnreadableDay" end
   if d>1 then return "Day" end
   if not team[1] then return near[1] or "Absent",1 end
   for j=1,3 do
    if team[j] and auditOne(team,near,j)=="Read" then return "Read" end
   end
  end
  restorePresent(team,false)
  -- Inspect the actual roster again. Never trust a void setter as proof.
  team,status,near=auditRoster()
  if not team then return status end
 end
 if type(op)=="number" then
  local s=auditOne(team,near,op)
  if s=="Read" then return s end
  return s,op
 end
 for j=1,3 do
  local s=auditOne(team,near,j)
  if s=="Read" then return s end
  if s~="OK" then return s,j end
 end
 return "OK"
end
function M:Details19()
 local team,status,near=auditRoster()
 if not team then return status end
 local lines={report(team)}
 for j=1,3 do
  local n=team[j]
  if n then
   local ok,values=pcall(function()
    local base=n.PropertyMgr.BaseData
    local enums=X.g_emNpcBasePropertyType
    local nums={}
    for i,key in ipairs({"Perception","Physique","Charisma","Intelligence","Luck"}) do
     nums[i]=string.format("%.2f",base:GetValue(enums[key]))
    end
    return table.concat(nums," / ")
   end)
   lines[#lines+1]=ids[j][3].." "..(ok and values or "五維未讀取")
  end
 end
 return table.concat(lines,"\n")
end

local patched
local function fix()
 local v=X.RuntimeVar.Var
 if not v then return end
 if math.abs(v.BuildHpScale-0.1)<0.00001 then
  if not M.home then
   local party=census()
   if not party[1] then return end
   M.home=true
  end
  if not M.off then
   patched=v
   v.BuildHpScale=1
  end
 end
end
local function unfix()
 if patched and patched.BuildHpScale==1 then patched.BuildHpScale=0.1 end
 patched=nil
end
local function track()
 local d=day()
 if d and d>=0 and d<=1 then
  local team=census()
  if team[1] then
   M.home=true
   for j in pairs(team)do M.seen[tostring(j)]=true end
  end
 end
 fix()
end
-- A single scheduler serves both new games and confirmed manual requests.
-- Only live player roster membership is evidence of arrival.
local function remember(p)
 local count=0
 for slot in pairs(p) do
  M.seen[tostring(slot)]=true
  M.pending21[tostring(slot)]=nil
  count=count+1
 end
 return count
end
local function progress(p)
 local count=0
 for i=1,#ids do if p[i] then count=count+1 end end
 local s=count.."/"..#ids
 if count==#ids then return s.." 已齊，無須再接應。" end
 local b=M.batch21
 if b then
  return s.." 接應中，"..(b.note or "請讓遊戲運行").."。不用重按。"
 end
 for j=2,#ids do
  if not p[j] and M.pending21[tostring(j)] then
   return s.." "..ids[j][3].."已送出，未確認到場。為免重複已暫停，請查弟子欄。"
  end
 end
 return s.." "..(M.result21 or "")
end
local function finishBatch(text)
 M.batch21=nil
 M.result21=text
end
local function startBatch(p)
 if M.batch21 then return progress(p) end
 M.autoChecked21=true
 if remember(p)==#ids then return progress(p) end
 M.batch21={cursor=2,delay=0,tries=0,skipped={}}
 M.result21=nil
 return progress(p).." 可在「查名冊及耐久」查看進度。"
end
local function joinKey(map,origin)
 local function free(k)
  return k and k>0 and k~=origin and map:CheckKeyVaild(k) and map:CheckGridWalkAble(k,true)
    and not map.Things:GetThingAtGrid(k,X.g_emThingType.Npc)
 end
 for r=3,14 do
  local k=map:GetWalkableAround(origin,r,true)
  if free(k) then return k end
 end
 -- Some bridges keep returning the same occupied cell. Test adjacent
 -- cardinal neighbours only, with no wrapping or arithmetic on map keys.
 local g=X.GridMgr.Inst
 local p=g:Key2P(origin)
 local size=g.Size
 for _,v in ipairs({{1,0},{0,1},{-1,0},{0,-1}}) do
  local x,y=p[0]+v[1],p[1]+v[2]
  if x>=0 and x<size and y>=0 and y<size then
   local k=g:P2Key(x,y)
   if free(k) then return k end
  end
 end
end
local function arrived21(n,j)
 local key=tostring(j)
 M.pending21[key]=nil
 M.seen[key]=true
 if j<=3 then pcall(restoreOne,n,j) end
end
local function tryJoin(p,j)
 local v=assert(ids[j])
 local key=tostring(j)
 if p[j] then return "在場" end
 if M.pending21[key] then return "待確認" end
 if M.seen[key] then return "曾加入" end
 local all=X.ThingMgr.Instance.NpcList
 assert(all and all.Count>0)
 for i=0,all.Count-1 do
  local other=all[i]
  if match(other)==j or (other and rid(other)==v[2]) then return "已有角色紀錄" end
 end
 local map=X.World.Instance.map
 local k=joinKey(map,p[1].Key)
 if not k then return "無空位" end
 local n=X.NpcRandomMechine.MakeReincarnateNpc(v[2])
 assert(n and match(n)==j and not n.IsDeath)
 -- Once submitted, never dispatch the same identity twice, even if the
 -- call fails after doing work or its return value is nil.
 M.pending21[key]=true
 X.NpcMgr.Instance:AddNpc(n,k,map,X.Fight.g_emFightCamp.Player)
 local arrived=census()[j]
 if not arrived then return "待確認" end
 arrived21(arrived,j)
 return "到場"
end
local function stepBatch()
 local b=M.batch21
 if not b then return end
 if GameMain.IsLoading and GameMain:IsLoading() then return end
 if b.delay>0 then b.delay=b.delay-1 return end
 b.delay=9
 local d=day()
 if not d or d>1 then
  return finishBatch(not d and "D07A 日期未確認，停止接應。" or "D07B 超出首日，停止接應。")
 end
 local p=census()
 if not p[1] then return finishBatch("無極不在場，停止接應。") end
 if b.waiting and p[b.waiting] then
  arrived21(p[b.waiting],b.waiting)
  b.waiting=nil
 end
 if remember(p)==#ids then return finishBatch("九人已齊。") end
 -- An earlier load may have interrupted a request after AddNpc.
 for i=2,#ids do
  if M.pending21[tostring(i)] then
   b.waiting=i
   b.note="等候"..ids[i][3].."到場"
   b.tries=b.tries+1
   if b.tries>=15 then finishBatch("到場未確認，已暫停。") end
   return
  end
 end
 while b.cursor<=#ids and p[b.cursor] do b.cursor=b.cursor+1 b.tries=0 end
 if b.cursor>#ids then
  return finishBatch(#b.skipped>0 and table.concat(b.skipped,"、") or "有同門已離場，請查弟子欄。")
 end
 local j=b.cursor
 local name=ids[j][3]
 local ok,state=pcall(tryJoin,p,j)
 if not ok and M.pending21[tostring(j)] then state="待確認"
 elseif not ok then state="接應結果不明" end
 if state=="無空位" then
  b.tries=b.tries+1
  b.note="為"..name.."尋找空地"
  if b.tries>=15 then finishBatch(name.."附近無空位，請讓無極移至空地再接應。") end
  return
 end
 if state=="待確認" then
  b.waiting=j
  b.note="等候"..name.."到場"
  b.tries=0
  return
 end
 if state~="到場" and state~="在場" then
  b.skipped[#b.skipped+1]=name.."："..state
 end
 b.note=name.."："..state
 b.cursor=j+1
 b.tries=0
end

local function reset()
 _G.TWJ99pick=nil
 M.attempt={} M.seen={} M.off=false M.home=false M.tick=0 M.loaded=false M.autoChecked21=false
 M.batch21=nil M.pending21={} M.result21=nil
end
reset()
function M:OnEnter()pcall(track)end
function M:OnAfterLoad()self.loaded=true pcall(track)end
function M:OnLeave()pcall(unfix) reset()end
function M:OnLoad(d)
 pcall(unfix)
 reset() self.loaded=true
 if type(d)=="table" then
  self.off=d.off==true self.home=d.home==true
  if type(d.attempt)=="table" then self.attempt=d.attempt end
  if type(d.pending21)=="table" then self.pending21=d.pending21 end
  if d.joining21==true then self.result21="讀檔已停止上次接應，先核對缺員。" end
  if type(d.seen)=="table" then self.seen=d.seen end
 end
end
function M:OnSave()return {attempt=self.attempt,seen=self.seen,pending21=self.pending21,joining21=self.batch21~=nil,off=self.off,home=self.home}end
function M:OnStep(dt)
 self.tick=self.tick+1
 if self.tick==1 or (self.tick%60==0 and self.tick<=600) then pcall(track) end
 if self.tick==10 or self.tick==120 or self.tick==600 then
  pcall(function()
   if GameMain.IsLoading and GameMain:IsLoading() then return end
   local d=day()
   if d and d>=0 and d<=1 then restorePresent(census(),self.tick>=120) end
  end)
 end
 if dt==0 then return end
 if not self.loaded and self.tick<=600 and self.tick%10==0 then
  pcall(function()
   if GameMain.IsLoading and GameMain:IsLoading() then return end
   local t=day()
   if not t or t>1 then return end
   local team=census()
   if not team[1] then return end
   if self.tick==10 or self.tick==120 or self.tick==600 then pcall(unlock) end
   if self.tick>=20 and not self.autoChecked21 then startBatch(team) end
  end)
 end
 if self.batch21 and not pcall(stepBatch) then finishBatch("接應中斷，請先查弟子欄。") end
end
function M:action(j,ctx)
 if j==-1 then self.off=true unfix() return "已停用耐久修正。現有建築不補血或扣血。" end
 if j==-2 then self.off=false fix() return "已請求修正。耐久倍率 "..tostring(X.RuntimeVar.Var.BuildHpScale) end
 if j==-5 then return report(census()) end
 local p=census()
 if j==-6 then
  if not repair(p,false) then return "限首日，須先識別本門無極。" end
  return report(p)
 end
 if j==0 then
  local names={}
  for i,v in ipairs(ids)do names[i]=v[3]..(p[i] and "✓" or "未在場")end
  local ok,hp=pcall(function()return X.RuntimeVar.Var.BuildHpScale end)
  return progress(p).."\n"..table.concat(names,"、").."。建築耐久倍率 "..(ok and hp and tostring(hp) or "未讀取")
 end
 if not p[1] then return "無極須在本門地圖上。" end
 if j==-3 then return unlock(ctx) end
 local d=day()
 if not d then return "D07A 日期未確認，未接應。" end
 if d>1 then return "D07B 僅開局首日可接應。" end
 if self.batch21 then return progress(p) end
 if j==-4 then return startBatch(p) end
 remember(p)
 for i=2,#ids do
  if self.pending21[tostring(i)] then return progress(p) end
 end
 local state=tryJoin(p,j)
 if state=="到場" then return ids[j][3].."已到場。請確認弟子欄、特性、化形倒數，另存再重讀核對。" end
 if state=="無空位" then return "無極附近缺少空地，稍後再試。" end
 if state=="待確認" then return progress(p) end
 return ids[j][3].."："..state.."，未重複生成。"
end
