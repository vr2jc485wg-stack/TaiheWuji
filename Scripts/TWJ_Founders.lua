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
 if M.ResetStone48 then M:ResetStone48() end
 _G.TWJ99pick=nil
 M.summoned43={} M.attempt={} M.seen={} M.off=false M.home=false M.tick=0 M.loaded=false M.autoChecked21=false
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
  if type(d.summoned43)=="table" then self.summoned43=d.summoned43 end
  if type(d.seen)=="table" then self.seen=d.seen end
 end
end
function M:OnSave()return {summoned43=self.summoned43,attempt=self.attempt,seen=self.seen,pending21=self.pending21,joining21=self.batch21~=nil,off=self.off,home=self.home}end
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

-- Target a named founder in the active home roster, never the coffer's operator.
do
local prefixes={"TWJ_LZ_","TWJ_OX_","TWJ_BR_"}
local function valid(f,p,i)
 if not f or not f.aggregates or f.aggregates.Count~=3 then return false end
 local seen={}
 for j=0,2 do seen[f.aggregates[j].frag]=true end
 return seen[p.."E"..i] and seen[p.."T"..i] and seen[p.."S"..i]
end
local function inspect(i)
 local list=X.World.Instance.map.Things:GetPlayerActiveNpcs()
 local target
 for k=0,list.Count-1 do
  local n=list[k]
  if n and not n.IsDeath and match(n)==i then
   if target then return nil,"身份重複，未改動。" end
   target=n
  end
 end
 if not target then return nil,"不在場或身份未核實。" end
 if not target.HumanFromAnimal then return nil,"未確認妖族化形資料。" end
 local a=target.AnimalHumanFrom
 if not a or not a.thinkFinals then return nil,"未讀到靈智紀錄。" end
 local nodes=a.thinkFinals
 local p=prefixes[i]
 if nodes.Count>10 then return nil,"原有靈智超過十枚，保留原狀。" end
 local old,known={},false
 local full=nodes.Count==10
 for k=0,nodes.Count-1 do
  local f=nodes[k]
  old[k+1]=assert(f)
  if not valid(f,p,k+1) then full=false end
  for j=0,f.aggregates.Count-1 do
   local frag=f.aggregates[j].frag
   for _,prefix in ipairs(prefixes) do
    if string.sub(frag,1,#prefix)==prefix then known=true end
   end
  end
 end
 if full then return nil,"專屬十智 10/10，已齊，保留原狀。" end
 if known then return nil,"已有部分或不同的太和靈智，保留原狀。" end
 if a.state~=0 then return nil,"不符合化形劫前條件，未改動。" end
 return {n=target,a=a,list=nodes,old=old,p=p},"可傳承，會替換原有 "..#old.." 枚。"
end
function M:Wisdom42a(i)
 if i==0 then
  local rows={"三妖十智（只查詢）"}
  for j=1,3 do
   local ok,_,status=pcall(inspect,j)
   rows[#rows+1]=ids[j][3].."："..(ok and status or "未能核對。")
  end
  return table.concat(rows,"\n")
 end
 if not prefixes[i] then return "未指定太和妖族，未改動。" end
 local label=ids[i][3].."："
 local ctx,status=inspect(i)
 if not ctx then return label..status end
 local n,a,list,old,p=ctx.n,ctx.a,ctx.list,ctx.old,ctx.p
 local mgr=X.HumanoidEvolutionMgr.Instance
 local new={}
 for j=1,10 do
  new[j]=mgr:Frag2FinalNode(p.."E"..j,p.."T"..j,p.."S"..j)
  if not valid(new[j],p,j) then return label.."靈智定義不完整，未替換。" end
 end
 local function write(t)
  list:Clear()
  for k=1,#t do list:Add(t[k]) end
  a:BuildNoEffectFrag()
  assert(list.Count==#t)
 end
 local removed,applied=false,false
 local ok=pcall(function()
  if #old>0 then mgr:ModifyNpcPropertyByThinkFinals(n,list,true) end
  removed=true
  write(new)
  for j=1,10 do assert(valid(list[j-1],p,j)) end
  mgr:ModifyNpcPropertyByThinkFinals(n,list,false)
  applied=true
  local live=n.AnimalHumanFrom.thinkFinals
  assert(live.Count==10)
  for j=1,10 do assert(valid(live[j-1],p,j)) end
 end)
 if not ok then
  pcall(function()
   if applied then mgr:ModifyNpcPropertyByThinkFinals(n,list,true) end
   if removed then write(old) end
   if removed and #old>0 then mgr:ModifyNpcPropertyByThinkFinals(n,list,false) end
  end)
  return label.."套用中斷，請勿存檔，重讀操作前副本。"
 end
 return label.."已寫入並核對專屬十智 10/10。請查看思緒屬性與化形天劫倒數。"
end
end

-- Name and identity checked against the live reincarnator catalogue.
do
local function number43(v)
 if type(v)=="number" then return v end
 return v+0
end
local function clean43(s)
 return (s or ""):gsub("[<>%c]","")
end
local function key43(id) return string.format("%.0f",id) end
local original={}
for _,entry in ipairs(ids) do original[entry[2]]=true end
local function entry43(id)
 if not id or id<=0 or original[id] then return end
 local mgr=X.NpcMgr.Instance
 local def=mgr:GetReincarnateDataByID(id)
 if not def or number43(def.ID)~=id or number43(def.IsHide or 0)>=2 then return end
 local name=(def.LastName or "")..(def.FristName or "")
 if name=="" or clean43(name)~=name then return end
 local race=def.Race
 if not race or race=="" then race="Human" end
 local k=key43(id)
 return {id=id,k=k,name=name,race=race,title=name.." #"..k}
end
local roster={
 {1005,"盖斯特","蓋斯特","築工"},
 {1047,"狮子头","獅子頭","膳夫"},
 {1056,"寅子","寅子","獵戶"},
 {1074,"小楼","小樓","郎中"},
 {1032,"狗叔","狗叔","巧匠"},
 {1007,"艾米丽","艾米麗","農人"},
}
local function present43(id)
 local all=X.ThingMgr.Instance.NpcList
 assert(all and all.Count>0)
 for j=0,all.Count-1 do
  local n=all[j]
  if n and rid(n)==id then return true end
 end
 local players=X.World.Instance.map.Things:GetPlayerActiveNpcs()
 for j=0,players.Count-1 do if rid(players[j])==id then return true end end
 return false
end

-- Observe the role, job settings and actual task independently. The game UI
-- may filter further, so no successful read here is a claim that the UI lists it.
local function read43a(fn)
 local ok,v=pcall(fn)
 if ok then return v end
end
local function isrank43a(n,key)
 local expected=read43a(function() return X.g_emNpcRank[key] end)
 return expected~=nil and n.Rank==expected
end
local function inspect43a(n)
 local count=read43a(function()return number43(n.JobEngine.BehaviouSetting.Count)end)
 local busy=read43a(function()return n.JobEngine.CurJob~=nil end)
 local worker=isrank43a(n,"Worker")
 local role=worker and "工" or isrank43a(n,"Disciple") and "內" or isrank43a(n,"Joiner") and "待" or isrank43a(n,"Normal") and "普" or "?"
 local outer=read43a(function() return n.IsWaiMen end)
 local function yn(v) if v==true then return "+" elseif v==false then return "-" else return "?" end end
 local visitor=read43a(function()return n.IsVistor end)
 local inner=read43a(function()return n.IsDisciple end)
 local label=role.." 外"..yn(outer).." 設"..tostring(count or "?").." 任"..yn(busy)
 if visitor then label=label.." 客" end
 if inner and not isrank43a(n,"Disciple") then label=label.." 修" end
 if not n.IsPlayerThing or n.Camp~=X.Fight.g_emFightCamp.Player then label=label.." 異營" end
 return {text=label,worker=worker,outer=outer,inner=inner,visitor=visitor,busy=busy,count=count,
  ready=worker and outer==true and visitor==false and n.IsPlayerThing and n.Camp==X.Fight.g_emFightCamp.Player and count and count>0}
end
local function locate43a(map,id)
 local active=map.Things:GetPlayerActiveNpcs()
 local target
 for j=0,active.Count-1 do
  local n=active[j]
  if n and rid(n)==id then
   if target then return nil,"身份重複" end
   target=n
  end
 end
 if not target then return nil,"未在本圖名冊" end
 local all=X.ThingMgr.Instance.NpcList
 local found=0
 for j=0,all.Count-1 do
  local n=all[j]
  if n and rid(n)==id then
   if n.ID~=target.ID then return nil,"世界有同身份" end
   found=found+1
  end
 end
 if found~=1 then return nil,"名冊不一致" end
 return target
end
local function report43a(map)
 local lines={"職別／外門／設定數／有任務"}
 local p=read43a(census)
 local normal=p and (p[2] or p[4])
 if normal then lines[#lines+1]=(p[2] and "無山 " or "無渡 ")..inspect43a(normal).text end
 for _,row in ipairs(roster) do
  local n,why=locate43a(map,row[1])
  local mark=M.summoned43[key43(row[1])]
  local suffix=mark=="pending" and " 待核" or not mark and n and " 無記" or ""
  lines[#lines+1]=row[3].." "..(n and inspect43a(n).text or why)..suffix
 end
 return table.concat(lines,"\n")
end
local function outcome43a(label,n)
 local s=inspect43a(n)
 if s.ready then
  return label.." 工作資料已讀到："..s.text.."。請關窗跑到工作時段，再查外門工作表。"
 end
 return label.." "..s.text.."。工作資料未核實。勿重召或覆蓋原檔，請查外門狀態。"
end
-- Work bans are independent of the roster, rank, current task and preferences.
local jobs45={"Cooking","Hunting","Build","Plant","Mine","Cutoff","Smithing","Sew","Handwork","Carry","Clean"}
local function bans45(n)
 local p=n.PropertyMgr
 local mood=read43a(function()return p:HasModifier("NegativeTime")end)
 local b={}
 for i,k in ipairs(jobs45) do
  b[i]=read43a(function()
   local kind=X.g_emBehaviourWorkKind[k]
   if kind~=nil then return p:IsJobBan(kind) end
  end)
 end
 -- Carry and Clean share the labour column. Count only fully known columns.
 local count,unknown=0,0
 for i=1,10 do
  local v=b[i]
  if i==10 and v~=b[11] then v=nil end
  if v==true then count=count+1 elseif v~=false then unknown=unknown+1 end
 end
 local label=mood==true and "怠+" or mood==false and "怠-" or "怠?"
 local summary=label.." 禁"..count.."/10"..(unknown>0 and " 未定"..unknown or "")
 return mood,summary,count,unknown
end
function M:Work45(i)
 local map=X.World.Instance.map
 if not map or (GameMain.IsLoading and GameMain:IsLoading()) then return "請先完成讀檔。" end
 if i==0 then
  local rows={"怠工／受禁欄數（膳夫至苦力）"}
  for _,r in ipairs(roster) do
   local n,why=locate43a(map,r[1])
   local msg=why
   if n then
    local _,summary=bans45(n)
    msg=(inspect43a(n).ready and "工 " or "查職別 ")..summary
   end
   rows[#rows+1]=r[3].." "..msg
  end
  rows[#rows+1]="只處理工 怠+。? 為未讀。"
  return table.concat(rows,"\n")
 end
 local r=roster[i]
 if not r or self.batch21 or not X.SchoolMgr.Instance.Created then return "未符合條件，未改動。" end
 local row=entry43(r[1])
 if not row or (row.name~=r[2] and row.name~=r[3]) or row.race~="Human" then return "身份不符，未改動。" end
 local tag=self.summoned43[row.k]
 if tag~="outer" and tag~="checked43a" and tag~="pending" and tag~="attempt43a" then return "缺少接應紀錄，未改動。" end
 local n,why=locate43a(map,row.id)
 if not n then return why.."，未改動。" end
 local status=inspect43a(n)
 if not status.ready or status.inner~=false or status.visitor~=false or not n.IsValid or n.IsDeath
  or not n.AtG or n.map~=map or raceName(n)~="Human" or not n.PropertyMgr or not n.PropertyMgr.Practice
  or n.PropertyMgr.Practice.Gong~=nil then return "未核實本門外門身份，未改動。"..status.text end
 local mood,summary=bans45(n)
 if mood~=true then return r[3].." "..summary.."，未確認有怠工，未改動。請查看人物狀態及特性。" end
 local oid=n.ID
 local ok,result=pcall(function()
  n:RemoveModifier("NegativeTime")
  local same=locate43a(map,row.id)
  assert(same and same.ID==oid and same.IsValid and same.AtG and same.map==map and inspect43a(same).ready)
  local after,desc,count,unknown=bans45(same)
  assert(after==false)
  local hint=count>0 and "尚有工作受限，請查其他狀態與特性。" or unknown>0 and "部分欄位未核實，請重開工作表。" or "請重開工作表核對。"
  return r[3].." 已解除本次怠工。"..desc.."。"..hint.."情緒低時可能再發。"
 end)
 if not ok then return r[3].." 解除結果未核實，勿重按或存檔，請重讀副本。" end
 return result
end

-- Stable keys in existing saves: 1/2 for the first pair, 3..8 for later
-- recruits. Append the other founders without shifting anyone's lock.
do
local slots={[1]=6,[2]=9,[9]=8,[10]=5}
local groups={[0]={1,2,9,10},[4]={1,2,9,10},[10]={1,2,9,10,3,4,5,6,7,8},
 [2]={1,2},[8]={1,2,3,4,5,6,7,8}}
local function resolve49(map,idx)
 if not slots[idx] then
  local r=roster[idx-2]
  local row=entry43(r[1])
  if not row or (row.name~=r[2] and row.name~=r[3]) or row.race~="Human" then return nil,"身份不符" end
  local mark=M.summoned43[row.k]
  if mark~="outer" and mark~="pending" and mark~="checked43a" and mark~="attempt43a" then return nil,"無接應紀錄" end
  local n,why=locate43a(map,row.id)
  return n,why,mark,row.k
 end
 local slot=slots[idx]
 local v=ids[slot]
 if M.pending21[tostring(slot)] then return nil,"接應待核" end
 local function one(list,missing)
  local target
  for k=0,list.Count-1 do
   local n=list[k]
   if n and (rid(n)==v[2] or (n.PropertyMgr and hasStory(n,v[1]) and hasStory(n,v[5]))) then
    if target then return nil,"身份重複" end
    target=n
   end
  end
  return target,missing
 end
 local n,why=one(map.Things:GetPlayerActiveNpcs(),"未在本圖名冊")
 if not n then return nil,why end
 local other,reason=one(X.ThingMgr.Instance.NpcList,"未在世界名冊")
 if not other then return nil,reason end
 if not n.ID or n.ID~=other.ID then return nil,"兩份名冊編號不符" end
 if match(n)~=slot or match(other)~=slot then return nil,"出身資料不符" end
 for _,a in ipairs({n,other}) do
  local token=rid(a)
  if token~=v[2] and not ((token==nil or token==0) and M.seen[tostring(slot)]==true) then
   return nil,"編號不符 "..tostring(token or "?").."/"..v[2]
  end
 end
 return n
end
local function examine49(map,idx)
 local n,why,mark,key=resolve49(map,idx)
 if not n then return nil,why end
 if X.World.Instance.map~=map or not n.ID or not n.IsValid or n.IsDeath~=false or not n.AtG or n.map~=map then return nil,"未核實在場" end
 if not n.IsPlayerThing or n.Camp~=X.Fight.g_emFightCamp.Player then return nil,"未核實本門陣營" end
 if raceName(n)~="Human" then return nil,"種族未核實" end
 local s=inspect43a(n)
 if s.inner or isrank43a(n,"Disciple") then return nil,"已入內門" end
 if s.visitor then return nil,"訪客" end
 if s.inner~=false or s.visitor~=false or not n.PropertyMgr or not n.PropertyMgr.Practice then return nil,"身份未明" end
 if n.PropertyMgr.Practice.Gong~=nil then return nil,"已有功法" end
 if not (s.worker or isrank43a(n,"Normal") or isrank43a(n,"Joiner")) or s.outer==nil or s.count==nil or s.count<0 or s.busy==nil then
  return nil,"資料未明 "..s.text
 end
 local mood,desc=bans45(n)
 local row={n=n,s=s,mood=mood,desc=desc,key=key,id=n.ID}
 row.lock="work49_"..idx.."_"..tostring(n.ID)
 if M.attempt[row.lock]=="pending" then row.stop="上次待核，請重讀"
 elseif s.busy then
  local job=read43a(function()return n.JobEngine.CurJob.jobdef.Name end)
  row.stop="已有任務"
  if type(job)=="string" and job:match("^[%w_]+$") then row.stop=row.stop.." "..job:sub(1,24) end
 elseif not s.ready then
  -- A verified 0.9.49 registration can revert on reload. Only retry a
  -- confirmed Normal with the two-setting signature once, never a pending
  -- write or an existing Worker. Keep previous marks intact.
  local retry=row.lock.."_recheck50"
  if (idx==1 or idx==2) and M.attempt[row.lock]==true and not M.attempt[retry]
    and M.seen[tostring(slots[idx])]==true and rid(n)==ids[slots[idx]][2]
    and s.outer==true and s.count==2 and isrank43a(n,"Normal") then
   row.lock=retry
   row.plan="職別回退，可補登"
  elseif M.attempt[row.lock] or (key and mark~="outer" and mark~="pending") then row.stop="已嘗試補登"
  elseif s.worker and s.count>0 then row.stop="保留已有設定"
  else row.plan="可補登外門" end
 elseif mood==true then row.plan="可解除怠工"
 elseif mood==false then row.stop="已登記，無怠工"
 else row.stop="已登記，怠工未明" end
 return row
end
local function write49(map,idx,row)
 local lock=row.lock
 local previous=M.attempt[lock]
 local register=not row.s.ready
 local function verify()
  local a=assert(examine49(map,idx))
  assert(a.id==row.id and a.s.ready and a.key==row.key)
  return a
 end
 M.attempt[lock]="pending"
 if register then
  if row.key then M.summoned43[row.key]="attempt43a" end
  row.n:ChangeRank(X.g_emNpcRank.Worker,true,false,not row.s.worker)
  row=verify()
  if row.key then M.summoned43[row.key]="checked43a" end
 end
 local result=register and "已補登" or ""
 if row.mood==true and row.s.busy==false then
  row.n:RemoveModifier("NegativeTime")
  row=verify()
  assert(row.mood==false)
  result=result..(register and "、" or "").."已解除怠工"
 elseif row.mood==true then result=result.."，有任務，保留怠工"
 elseif row.mood==nil then result=result.."，怠工未明" end
 M.attempt[lock]=register and true or previous
 return result,row.s.text
end
function M:BatchWork49(mode)
 local map=X.World.Instance.map
 if not map or (GameMain.IsLoading and GameMain:IsLoading()) then return "請先完成讀檔。" end
 if not groups[mode] then return "範圍未確認，未改動。" end
 if self.batch21 or not X.SchoolMgr.Instance.Created then return "請先建立門派並等接應結束。" end
 if mode~=0 then
  for k,v in pairs(self.attempt) do
   if type(k)=="string" and k:match("^work49_") and v=="pending" then
    return "上次待核，已停止。勿存檔，請重讀操作前副本。"
   end
  end
 end
 local lines={}
 for _,idx in ipairs(groups[mode]) do
  local label=slots[idx] and ids[slots[idx]][3] or roster[idx-2][3]
  local detail=mode==4 or (mode==10 and slots[idx])
  local ok,row,why=pcall(examine49,map,idx)
  local msg
  if not ok then msg="資料不可讀，跳過"
  elseif not row then msg=why.."，跳過"
  elseif mode==0 then msg=row.s.text.."\n"..row.desc.." "..(row.stop or row.plan)
  elseif row.stop then msg=row.stop..(detail and " "..row.s.text or "")
  else
   local done,result,status=pcall(write49,map,idx,row)
   if not done then
    return label.." 修改未核實，已停止。\n勿重按或存檔，請重讀操作前副本。\n"..table.concat(lines,"\n")
   end
   msg=result..(detail and " "..status or "")
  end
  lines[#lines+1]=label.." "..msg
 end
 lines[#lines+1]=mode==0 and "只讀。任-表示當下沒有任務。" or "請在工作時段重開外門工作表核對。"
 return table.concat(lines,"\n")
end
end

function M:Worker43a(i)
 local map=X.World.Instance.map
 if not map or (GameMain.IsLoading and GameMain:IsLoading()) then return "請先完成讀檔。" end
 if i==0 then return report43a(map) end
 local choice=roster[i]
 if not choice or self.batch21 or not X.SchoolMgr.Instance.Created then return "未符合修復條件。" end
 local row=entry43(choice[1])
 if not row or (row.name~=choice[2] and row.name~=choice[3]) or row.race~="Human" then return "身份不符，未改動。" end
 local mark=self.summoned43[row.k]
 if mark~="outer" and mark~="pending" then return "沒有可用的接應紀錄，未改動。" end
 local n,why=locate43a(map,row.id)
 if not n then return why.."，未改動。" end
 if not n.IsValid or n.IsDeath or not n.AtG or n.map~=map or not n.IsPlayerThing or raceName(n)~="Human"
  or n.Camp~=X.Fight.g_emFightCamp.Player then return "非本門在場角色，未改動。" end
 local s=inspect43a(n)
 if s.ready then return choice[3].." 已有工作資料，未改動。"..s.text.."。若工作表缺名，請回報狀態頁。" end
 if not (s.worker or isrank43a(n,"Normal") or isrank43a(n,"Joiner")) or s.inner~=false or s.visitor~=false
   or not n.PropertyMgr or not n.PropertyMgr.Practice or n.PropertyMgr.Practice.Gong~=nil then
  return "內門、訪客、有功法或身份不明，未改動。"..s.text
 end
 if s.busy~=false or s.count==nil then return "有任務或工作資料不可讀，未改動。"..s.text end
 local oid=n.ID
 -- Last parameter disables the native same-rank shortcut only for a
 -- confirmed, idle Worker with an incomplete outer role or zero settings.
 self.summoned43[row.k]="attempt43a"
 local ok,result=pcall(function()
  n:ChangeRank(X.g_emNpcRank.Worker,true,false,not s.worker)
  local after=locate43a(map,row.id)
  assert(after and after.ID==oid and after.AtG and after.IsPlayerThing and after.map==map and after.IsValid and not after.IsDeath)
  local status=inspect43a(after)
  if status.ready then self.summoned43[row.k]="checked43a" end
  return outcome43a(choice[3],after)
 end)
 if not ok then return "重設中斷，勿重按或存檔，請重讀副本。" end
 return result
end

function M:Invite43(i)
 local choice=roster[i]
 if not choice then return "名單以外，未接應。" end
 local map=X.World.Instance.map
 if not map or (GameMain.IsLoading and GameMain:IsLoading()) then return "請先完成讀檔。" end
 if self.batch21 then return "請等首日接應結束。" end
 local leader=census()[1]
 if not leader or not leader.AtG or leader.map~=map or not leader.IsValid then return "請讓無極回到本門地圖。" end
 if not X.SchoolMgr.Instance.Created then return "請先建立門派。" end
 local row=entry43(choice[1])
 if not row or (row.name~=choice[2] and row.name~=choice[3]) or row.race~="Human" then
  return choice[3].." 的編號、姓名或種族未能核對，未接應。"
 end
 if self.summoned43[row.k] or present43(row.id) then return choice[3].." 已有角色或曾接應，不會重複召喚。" end
 local spot=joinKey(map,leader.Key)
 if not spot then return "無極附近沒有可用位置，未接應。" end
 local phase="建立角色"
 local sent=false
 local ok,result=pcall(function()
  local n=X.NpcRandomMechine.MakeReincarnateNpc(row.id)
  phase="核對輪迴者"
  assert(n and not n.IsDeath and rid(n)==row.id and raceName(n)==row.race and not n.AtG)
  assert(X.World.Instance.map==map and leader.AtG and not self.summoned43[row.k])
  phase="加入門派"
  self.summoned43[row.k]="pending"
  sent=true
  X.NpcMgr.Instance:AddNpc(n,spot,map,X.Fight.g_emFightCamp.Player)
  -- The active list may only be populated after ChangeRank. Use the
  -- exact freshly created object and verify the roster after registration.
  local placed=n
  assert(rid(placed)==row.id and placed.IsValid and not placed.IsDeath and placed.AtG and placed.map==map)
  phase="登記外門工人"
  assert(placed.Camp==X.Fight.g_emFightCamp.Player and not isrank43a(placed,"Disciple") and placed.IsDisciple~=true)
  placed:ChangeRank(X.g_emNpcRank.Worker,true,false,false)
  phase="核對工作資料"
  local after=locate43a(map,row.id)
  assert(after and after.ID==n.ID and after.AtG and after.map==map and after.IsPlayerThing and after.IsValid and not after.IsDeath)
  if inspect43a(after).ready then self.summoned43[row.k]="outer" end
  return outcome43a(choice[3],after)
 end)
 if not ok then
  return row.title.."「"..phase.."」未核實。"..(sent and "可能已到場，勿再召喚。" or "").."請勿存檔，重讀召喚前副本。"
 end
 return result
end
end

-- Reserve distinct cells before requesting any new talismans.
do
local catalog52={
 {"Spell_MoveSpeed1","轻身符"},
 {"Spell_TempLow1","避寒符"},
 {"Spell_TempHigh1","避暑符"},
 {"Spell_ReadNovel","异闻符"},
 {"Spell_MoveSpeed2","神行符"},
 {"Spell_RecoveryPower","药师祛病符"},
 {"Spell_VisionRadius","千里神视符"},
 {"Spell_Fatigue","周公涤神符"},
 {"Spell_Nutrition","饮气符"},
 {"Spell_Nutrition1","辟谷符"},
 {"Spell_Hide","匿踪符"},
 {"Spell_Happy","长乐符"},
 {"Spell_LunHui_ShenShen","申申符"},
 {"Spell_TempLow2","太阳符"},
 {"Spell_TempHigh2","太阴符"},
 {"Spell_Intelligence","文昌符"},
 {"Spell_Fight","武昌符"},
 {"Spell_GlobalEfficiency","神勤符"},
 {"Spell_MadeQualityAddValue","天工符"},
 {"Spell_Yield","丰饶符"},
 {"Spell_Treatment","药王符"},
 {"Spell_MindState1","宁心符"},
 {"Spell_DeepPracticeSpeedSpecialCoefficient1","天心符"},
 {"Spell_MindState2","洞神符"},
 {"Spell_SpeedOfMindStateCoefficientByMoods","洞真符"},
 {"Spell_DeepPracticeSpeedSpecialCoefficient2","洞玄符"},
 {"Spell_WorldMapFlySpeed","分影遁空符"},
 {"Spell_FabaoMake_SuccessRateAddV","太上通宝符"},
 {"Spell_FabaoMake_LingInheritRateAddV","五方灵宝符"},
 {"Spell_DanMake_SuccessRateAddV","兜率神符"},
 {"Spell_DanMake_YieldAddP","万化承丹符"},
 {"Spell_Fu","万福图"},
 {"Spell_Lu","万禄图"},
 {"Spell_Shou","万寿图"},
 {"Spell_Shield1","玄甲符"},
 {"Spell_Shield2","天甲符","Barrier"},
 {"Spell_Shield_Jin","金甲符"},
 {"Spell_Shield_Mu","木甲符"},
 {"Spell_Shield_Shui","水甲符"},
 {"Spell_Shield_Huo","火甲符"},
 {"Spell_Shield_Tu","土甲符"},
 {"Spell_FaBao1","利剑符"},
 {"Spell_FaBao2","神剑符","Fabao"},
 {"Spell_FaBao3","灵剑符"},
 {"Spell_FaBao4","圣剑符"},
 {"Spell_FightSkill1","厉咒符"},
 {"Spell_FightSkill2","神咒符","FightSkill"},
 {"Spell_FightSkill3","灵咒符"},
 {"Spell_FightSkill4","圣咒符"},
 {"Spell_TongTian1","通天符","five"},
 {"Spell_TongTian2","遮天符"},
 {"Spell_TongTian3","真潜符"},
 {"Spell_JieTian1","借天符"},
 {"Spell_GodPractice1","神居符"},
 {"Spell_GodPractice2","神感符"},
 {"Spell_GodPractice3","神威符"},
 {"Spell_GodPractice4","神隐符"}
}
local function cells43(map,origin,need)
 local g=X.GridMgr.Inst
 local p=g:Key2P(origin)
 local cells,seen={},{}
 local function clear(k)
  if X.World.Instance.map~=map or not k or k<=0 or not g:KeyVaild(k) or map:IsInDark(k,true) then return false end
  local all=map.Things:GetThingsAtGrid(k)
  return (not all or all.Count==0) and not map.Things:GetItemAtGrid(k)
    and map:CheckGridWalkAble(k,true) and map:GirdCanDrop(k,1,nil,false,nil)
 end
 for r=1,10 do
  for dx=-r,r do for dy=-r,r do
   if math.max(math.abs(dx),math.abs(dy))==r then
    local x,y=p[0]+dx,p[1]+dy
    if x>=1 and y>=1 and x<g.Size-1 and y<g.Size-1 then
     local k=g:P2Key(x,y)
     if not seen[k] and clear(k) then
      seen[k]=true
      cells[#cells+1]={k=k,xy="("..x..","..y..")"}
      if #cells==need then return cells,clear end
     end
    end
   end
  end end
 end
 return cells,clear
end
-- 0.9.51: stamina is the Practice need, not cultivation progress or a quenching item.
do
local function read(f)
 local ok,x=pcall(f)
 if ok then return x end
end
local function number(x)
 local v=read(function()return x+0 end) or tonumber(tostring(x))
 if type(v)=="number" and v==v and math.abs(v)<1e12 then return v end
end
local function eligible(n)
 local camp=X.Fight.g_emFightCamp.Player
 local kind=X.g_emGongKind.Body
 return camp~=nil and kind~=nil and n and n.IsValid and n.ID and n.ID>0 and n.IsDeath==false
   and n.IsPlayerThing==true and n.Camp==camp and n.IsVistor==false and n.IsDisciple==true and n.GongKind==kind
end
local function identify(n)
 local i=read(function()return match(n)end)
 if i and i<=4 then return ids[i][3],i end
 local name=read(function()return n:GetName()end) or read(function()return n.Name end)
 if type(name)~="string" or name=="" then name="#"..tostring(n.ID) end
 return name
end
local function snapshot(n)
 local needs=n.Needs
 local key=X.g_emNeedType.Practice
 assert(key~=nil and needs,"need")
 local value=number(needs:GetNeedValue(key))
 local entry=read(function()return needs:GetNeed(key)end)
 if not entry then entry=read(function()return needs.m_mapNeeds[key]end) end
 if not entry then
  entry=read(function()
   for _,v in pairs(needs.m_mapNeeds) do if v.NeedType==key then return v end end
  end)
 end
 local maximum=entry and number(entry.MaxValue)
 if not maximum or maximum<=0 or not value or value<0 or value>maximum then return nil end
 return value,maximum,needs,key
end
local function fmt(x)
 return (string.format("%.2f",x):gsub("0+$",""):gsub("%.$",""))
end
local function restore(scope,chosen,amount)
 if not (scope=="all" or scope=="mountain" or scope=="one") then return "未指定範圍。" end
 if amount~=0 and amount~="full" and not (scope=="one" and (amount==150 or amount==500)) then return "無效數量。" end
 if scope=="one" and not eligible(chosen) then return "請從體修領取指定本門體修，未改動。" end
 local map=assert(X.World.Instance.map)
 local rows,byid={},{}
 local function scan(list)
  local count=assert(number(list.Count))
  assert(count>=0 and count%1==0)
  for j=0,count-1 do
   local n=list[j]
   if eligible(n) and (scope~="one" or n.ID==chosen.ID) then
    local label,founder=identify(n)
    if scope~="mountain" or founder==2 then
     local prev=byid[n.ID]
     if not prev then
      local row={id=n.ID,n=n,name=label}
      byid[n.ID]=row
      rows[#rows+1]=row
     elseif prev.n~=n then
      return false
     end
    end
   end
  end
  return true
 end
 if not scan(map.Things:GetPlayerActiveNpcs()) then return "門派名冊有衝突，未改動。" end
 if scope=="all" then
  local world=read(function()return X.ThingMgr.Instance.NpcList end)
  if not world or not scan(world) then return "世界名冊未核實，未改動。" end
 end
 if #rows==0 then return scope=="mountain" and "未找到在場的本門體修無山，未改動。" or "找不到符合條件的本門體修，未改動。" end
 if scope~="all" and (#rows~=1 or (scope=="one" and chosen~=rows[1].n)) then return "身份未核實，未改動。" end
 -- Read every cap before starting a batch. Never assume a common max or
 -- retry a native call after it might already have taken effect.
 local writing=amount~=0
 for _,r in ipairs(rows) do
  local ok,v,cap=pcall(snapshot,r.n)
  if ok and v then r.v,r.cap=v,cap
  elseif writing then return r.name.." 的精元或上限未讀到，整批未改動。可改領一階補給。" end
 end
 local changed,full,unknown,lines=0,0,0,{}
 for _,r in ipairs(rows) do
  local before,cap=r.v,r.cap
  local line
  if not before then
   unknown=unknown+1
   line="未讀到"
  else
   local target=amount=="full" and cap or math.min(cap,before+amount)
   line=fmt(before)
   if writing and target>before then
    local sent=false
    local ok=pcall(function()
     local n=r.n
     assert(X.World.Instance.map==map and n.ID==r.id and eligible(n))
     local v,c,m,k=snapshot(n)
     assert(v==before and c==cap)
     sent=true
     m:AddNeedValue(k,target-v)
     local after,ceiling=snapshot(n)
     assert(after and ceiling==cap and after<=cap and after>before and math.abs(after-target)<0.01)
     line=line.." → "..fmt(after)
    end)
    if not ok then
     return r.name..(sent and " 補元結果未核實" or " 狀態改變").."，已停。此前已補 "..changed.." 人。勿重按或存檔，請重讀副本。"
    end
    changed=changed+1
   elseif before==cap then full=full+1 end
   line=line.."/"..fmt(cap)
  end
  if #lines<6 then lines[#lines+1]=r.name.." "..line end
 end
 local title=writing and ("已補 "..changed.." 人，原已滿 "..full.." 人") or ("體修 "..#rows.." 人，未讀 "..unknown.." 人（只讀）")
 return title..(#rows>6 and "，列首六人" or "").."\n"..table.concat(lines,"\n")
end
function M:Energy51(scope,n,amount)
 if GameMain.IsLoading and GameMain:IsLoading() then return "請等讀檔完成。" end
 local ok,res=pcall(restore,scope,n,amount)
 if ok then return res end
 return "精元介面未能核對。請先查精元，勿重按或存檔。"
end

local goods={dew={"Item_LingWater","靈初露",10},meat={"Item_Yao_BoarMeat","豬妖精肉",100}}
local function supply(kind,qty)
 local item=goods[kind]
 if not item or type(qty)~="number" or qty%1~=0 or qty<1 or qty>99 then return "種類或件數無效，未發放。" end
 local map=X.World.Instance.map
 local tm=X.ThingMgr.Instance
 local id,label=item[1],item[2]
 local def=tm:GetDef(X.g_emThingType.Item,id,false)
 if not def or def.Name~=id then return "未找到"..label.."，未發放。" end
 local hero=census()[1]
 if not hero or not hero.IsValid or not hero.AtG or hero.map~=map then return "請先讓無極回到門派地圖。" end
 local limit=math.min(item[3],number(def.MaxStack) or item[3])
 if limit<1 or limit%1~=0 then return "堆疊上限無效，未發放。" end
 local count=math.ceil(qty/limit)
 local cells,clear=cells43(map,hero.Key,count)
 if #cells<count then return "無極附近需要 "..count.." 格空地，未發放。" end
 local old=assert(tm:GetThingList(X.g_emThingType.Item,id))
 local taken={}
 for i=0,assert(number(old.Count))-1 do taken[assert(old[i].ID)]=true end
 local confirmed,stage=0,""
 local ok=pcall(function()
  for i,c in ipairs(cells) do
   local size=math.min(limit,qty-confirmed)
   stage="空位"
   assert(clear(c.k))
   stage="新物品"
   local u=assert(tm:AddItemThing(0,id,nil,size,false))
   assert(u.ID and u.ID>0 and not taken[u.ID] and u.AtG==false and u.def.Name==id and (not u.map or u.map==map))
   taken[u.ID]=true
   stage="一階"
   if number(u.Rate)~=1 then u.Rate=1 end
   assert(number(u.Rate)==1)
   stage="落點"
   assert(clear(c.k))
   u:SetPostion(c.k,false,true,true,true)
   local a=map.Things:GetItemAtGrid(c.k)
   assert(a and a.IsValid and a.AtG and a.Key==c.k and a.map==map and a.ID==u.ID and a.def.Name==id)
   assert(number(a.Rate)==1)
   stage="堆疊數量"
   local value=number(read(function()return a.Count end))
   if not value then value=number(a.FreeCount) end
   assert(value==size)
   confirmed=confirmed+size
  end
  assert(confirmed==qty)
 end)
 if not ok then return label.."「"..stage.."」未核實，已核對 "..confirmed.."/"..qty.."，可能有殘留。勿重按或存檔，請重讀副本。" end
 return "已核對一階"..label.." ×"..confirmed.."，放在無極附近 "..cells[1].xy.."。請指定體修吞噬。"
end
function M:Supply51(kind,qty)
 if GameMain.IsLoading and GameMain:IsLoading() then return "請等讀檔完成。" end
 local ok,res=pcall(supply,kind,qty)
 return ok and res or "物品或地圖資料未讀到，未發放。"
end
end

local function issue52(index,qty)
 if GameMain.IsLoading and GameMain:IsLoading() then return "請先完成讀檔。" end
 local full=index==0
 local audit=full and qty==0
 local spec=catalog52[index]
 if (full and not audit and qty~=#catalog52) or (not full and (not spec or type(qty)~="number" or qty%1~=0 or qty<1 or qty>99)) then
  return "符種或張數無效，未發放。"
 end
 local label=full and "十二階神珀符全套" or "十二階"..spec[2].."（神珀符）"
 local paper,product="Item_SpellPaperLv3","Item_SpellLv3"
 local factory=X.PracticeMgr.Instance
 local mgr=X.ThingMgr.Instance
 local function itemDef(name)
  local d=mgr:GetDef(X.g_emThingType.Item,name,false)
  return d and d.Name==name and d
 end
 local shell=itemDef(product)
 if not shell or not itemDef(paper) then return "缺少神珀符紙或成品定義，未發放。" end
 local function optional(obj,key)
  local ok,v=pcall(function()return obj[key]end)
  if ok then return v end
 end
 local batch,used,prior={},{},{}
 local stage="F00 核對原有符咒"
 local uncertain=false
 local current=0
 -- Native numeric wrappers may compare unequal to Lua numbers.
 -- No rounding, guessed counts or writes to stack data.
 local function number46(v)
  local k=type(v)
  if k=="number" then return v end
  if k=="userdata" or k=="table" or k=="cdata" then
   local ok,n=pcall(function()return v+0 end)
   if ok and type(n)=="number" then return n end
   local readable,value=pcall(tostring,v)
   if not readable then return nil end
   v=value
  elseif k~="string" then return nil end
  if v:match("^%s*[%+%-]?%d+%.?%d*%s*$") then return tonumber(v) end
 end
 local function read46(obj,key)
  local ok,raw=pcall(function()return obj[key]end)
  if not ok then return nil,"讀取失敗" end
  if raw==nil then return nil,"空" end
  local value=number46(raw)
  local kind=type(raw)
  local tag=kind=="number" and "" or kind=="string" and "字" or "物"
  if value==nil then return nil,"非數值" end
  return value,tag..tostring(value):sub(1,12)
 end
 local function single46(u)
  local cap=read46(u.def,"MaxStack")
  if cap==nil then cap=read46(shell,"MaxStack") end
  return cap==1
 end
 local function confirmed46(u,n)
  if n~=nil then return n==1 end
  -- Only when Count is unavailable: one free unit in a single-slot item.
  return single46(u) and read46(u,"FreeCount")==1
 end
 -- The native item exposes GetQuality(). A missing method can fall
 -- back to the older field, but never override a concrete low reading.
 local function quality47(u)
  local ok,raw=pcall(function() return u:GetQuality() end)
  if ok and raw~=nil then
   local q=number46(raw)
   if not q then return nil,"方法非數值" end
   return q,"方法"..tostring(q):sub(1,12)
  end
  local q,desc=read46(u,"Quality")
  return q,(ok and "方法空" or "方法未讀").." 欄"..desc
 end
 -- XLua exposes some collections as lists and others as arrays.
 local function each47(list,visit)
  local n=read46(list,"Count")
  if n==nil then n=read46(list,"Length") end
  if n~=nil then
   assert(n>=0 and n%1==0)
   for i=0,n-1 do visit(list[i]) end
  else
   for _,e in pairs(list) do visit(e) end
  end
 end
 local function listNames(list)
  local names={}
  if list then each47(list,function(e)
   local name=optional(e,"Name") or optional(e,"name")
   assert(type(name)=="string" and #name>0)
   names[#names+1]=name
  end) end
  return names
 end
 local function planFor(s)
  local id=s[1]
  local d=assert(factory:GetSpellDef(id))
  assert(d.Name==id)
  local names=listNames(optional(d,"Effects"))
  if s[3]=="five" then
   local values=assert(optional(d,"BaseFive"))
   local count=0
   each47(values,function(v)assert(number46(v)==1) count=count+1 end)
   assert(count==5)
  elseif s[3] then
   local skills=listNames(optional(d,"SkillEffects"))
   assert(#skills==1 and skills[1]==s[3])
  else
   assert(#names>0)
  end
  return {id=id,names=names}
 end
 local plan={}
 for i=1,(full and #catalog52 or 1) do
  local s=full and catalog52[i] or spec
  local ok,p=pcall(planFor,s)
  if not ok then return "未找到完整的"..s[2].."定義，未發放。" end
  plan[i]=p
 end
 local map=X.World.Instance.map
 -- Read a snapshot, not a live collection that will change as we grant items.
 local function snapshot53()
  local function collect(items,dest)
   local ids,n={},0
   local function record(obj)
    local id=number46(obj) or read46(obj,"ID")
    if not id then
     local value=optional(obj,"Value")
     if value then id=number46(value) or read46(value,"ID") end
    end
    assert(id and id>0 and id%1==0 and not ids[id])
    ids[id]=true
    n=n+1
   end
   local count=read46(items,"Count") or read46(items,"Length")
   if count then
    assert(count>=0 and count%1==0 and count<10000000)
    if count>0 then
     local first=optional(items,0)
     if first~=nil then
      record(first)
      for j=1,count-1 do record(items[j]) end
     else
      for key,obj in pairs(items) do if key~="Count" and key~="Length" then record(obj) end end
     end
     assert(n==count)
    end
   elseif type(items)=="table" and getmetatable(items)==nil and items.Count==nil and items.Length==nil then
    for key,obj in pairs(items) do if key~="Count" and key~="Length" then record(obj) end end
   else
    error("unreadable collection")
   end
   for id in pairs(ids) do dest[id]=true end
   return n
  end
  local function query(name)
   return mgr:GetThingList(X.g_emThingType.Item,name)
  end
  local ok,items=pcall(query,product)
  if ok and items~=nil then
   local good,n=pcall(collect,items,prior)
   if good then return "成符名冊 "..n end
  end
  local cause=not ok and "F00a 查詢異常" or (items==nil and "F00b 未回傳名冊" or "F00c 名冊格式或編號")
  -- Only use a complete nonempty fallback list that contains the coffer.
  local all=optional(mgr,"ItemList")
  if all then
   local good,ids=pcall(function()
    local ids,known={},{}
    assert(collect(all,ids)>0)
    assert(collect(query("Item_TWJ_Coffer"),known)>0)
    for id in pairs(known) do assert(ids[id]) end
    return ids
   end)
   if good then prior=ids return "全物品名冊核對" end
  end
  -- A missing product bucket is different from an exception. Validate the
  -- same API against the coffer, then cross-check the map before proceeding.
  if ok and items==nil then
   local confirmed=pcall(function()
    local known={}
    assert(collect(query("Item_TWJ_Coffer"),known)>0)
    assert(map.Things:CheckItemCount(product,1)==false)
    assert(query(product)==nil and X.World.Instance.map==map)
   end)
   if confirmed then return "未建名冊，地圖查無成符",true end
  end
  return nil,false,cause
 end
 local info,limited,why=snapshot53()
 if not info then return label.."「"..why.."」未能確認原有神珀符，未發放。" end
 if audit then return "57 種定義已核對。"..info.."。只讀，未發放。" end
 local hero=census()[1]
 if not hero or not hero.IsValid or not hero.AtG or hero.map~=map then return "請先讓無極回到本門地圖。" end
 local cells,clear=cells43(map,hero.Key,qty)
 if #cells<qty then return "無極附近只得 "..#cells.." 格空地，需 "..qty.." 格，未發放。" end
 local function verify(row)
  local id=row.plan.id
  stage="F08 核對落點"
  local u=map.Things:GetItemAtGrid(row.key)
  assert(u and u.ID==row.id and u.IsValid and u.AtG and u.Key==row.key and u.map==map)
  assert(u.def.Name==product)
  local n,note=read46(u,"Count")
  local _,free=read46(u,"FreeCount")
  stage="F08b 數量 前"..row.before.." 後"..note.." 可用"..free
  assert(confirmed46(u,n))
  stage="F09 核對符種"
  assert(u.m_spell==id)
  local rate,rtext=read46(u,"Rate")
  stage="F10 品階 "..rtext
  assert(rate==12)
  stage="F11 讀品質"
  local quality,qtext=quality47(u)
  stage="F11 品質 "..qtext
  assert(quality==1)
  if #row.plan.names>0 then
   stage="F12a 符效資料"
   local found={}
   each47(assert(u.EquptData),function(e)
    local name=optional(e,"name") or optional(e,"Name")
    if name then found[name]=true end
   end)
   for _,name in ipairs(row.plan.names) do
    stage="F12d 缺少 "..name
    assert(found[name])
   end
  end
 end
 local ok=pcall(function()
  assert(X.World.Instance.map==map)
  for i,cell in ipairs(cells) do
   current=i
   stage="F01 預留空地"
   assert(clear(cell.k))
   stage="F02 生成呼叫"
   uncertain=true
   local entry=plan[full and i or 1]
   local id=entry.id
   local t=factory:RandomSpellItem(paper,id,1.0,-1,-1,false,12)
   stage="F03 未回傳物品"
   assert(t)
   stage="F04 新物品編號"
   local uid=t.ID
   assert(type(uid)=="number" and uid>0 and not prior[uid] and not used[uid])
   stage="F05a 符咒物品類型"
   assert(t.def.Name==product)
   stage="F05c 物品已在地圖或未讀"
   assert(t.AtG==false)
   stage="F05d 地圖不符"
   local bound=t.map
   assert(not bound or bound==map)
   if limited then
    stage="F05e 物品歸屬"
    assert(t.IsValid and t.m_spell==id and (read46(t,"InWhoseBag") or 1)<=0 and (read46(t,"InWhoseHand") or 1)<=0)
    assert(not t.LockSelf and not (t.Lock and t.Lock.IsLocked))
   end
   local row={id=uid,t=t,key=cell.k,plan=entry}
   batch[i]=row
   used[uid]=true
   uncertain=false
   local n,note=read46(t,"Count")
   row.before=note
   stage="F05b 落地前數量 "..note
   -- Allow native initialization to finish on placement. A read of
   -- zero is never accepted as proof of a delivered item.
   assert(n==1 or n==nil or n==0)
   stage="F06 設定品階"
   if read46(t,"Rate")~=12 then t.Rate=12 end
   stage="F07 放置成符"
   assert(clear(cell.k))
   t:SetPostion(cell.k,false,true,true,true)
   verify(row)
  end
  for i,row in ipairs(batch) do current=i verify(row) end
 end)
 if ok then return "已核對"..label.." ×"..#batch.."，品質100%。首張落點 "..cells[1].xy.."，請在無極附近拾取。" end
 if current==0 then return label.."「"..stage.."」失敗，未發放。" end
 stage="第"..current.."張 "..stage
 -- Never clear a cell, an existing ID, or an unverified return value.
 local removed,problem=0,nil
 for i=#batch,1,-1 do
  local row=batch[i]
  local id=row.plan.id
  local step="R1 名冊"
  local gone=pcall(function()
   -- A map count cannot prove global ownership. Never delete without an ID snapshot.
   if limited then step="無完整舊名冊，保留物品" error("no ledger") end
   assert(X.World.Instance.map==map and not prior[row.id] and used[row.id])
   local fresh=mgr:FindThingByID(row.id)
   assert(fresh and fresh.ID==row.id and fresh.IsValid)
   step="R2 身份"
   assert(row.t.ID==row.id and row.t.IsValid and row.t.def.Name==product)
   assert((not fresh.map or fresh.map==map) and fresh.def.Name==product)
   step="R3 數量"
   local n=read46(fresh,"Count")
   assert(n==1 or ((n==0 or n==nil) and single46(fresh)))
   step="R4 落點"
   if fresh.AtG then
    local at=map.Things:GetItemAtGrid(row.key)
    assert(at and at.ID==row.id and at.Key==row.key and at.map==map and at.AtG)
    assert(fresh.Key==row.key and fresh.map==map and row.t.AtG and row.t.map==map and row.t.Key==row.key)
    -- Distinct wrappers must still resolve to the newly created ID, cell
    -- and spell on all three views. Never remove a replacement at this cell.
    if fresh~=row.t or at~=fresh then
     assert(at.def.Name==product and at.IsValid and at.m_spell==id and row.t.m_spell==id and fresh.m_spell==id)
     assert(confirmed46(at,read46(at,"Count")) and confirmed46(row.t,read46(row.t,"Count")))
    end
   else
    assert(fresh.AtG==false and fresh==row.t)
   end
   step="R5 移除"
   mgr:RemoveThing(fresh,true,false)
   step="R6 編號仍在或未讀"
   assert(not mgr:FindThingByID(row.id))
   step="R7 落點仍在或未讀"
   local at=map.Things:GetItemAtGrid(row.key)
   assert(not at or at.ID~=row.id)
  end)
  if gone then removed=removed+1
  elseif not problem then problem="第"..i.."張 "..step end
 end
 if removed==#batch and not uncertain then return label.."「"..stage.."」未通過，已撤回 "..removed.." 張，本次領取 0 張。" end
 return label.."「"..stage.."」未核實。只確認撤回 "..removed.." 張（"..(problem or "新物品未登記").."），可能有殘留。勿重按或存檔，請重讀副本。"
end
local function grant(index,qty)
 local ok,result=pcall(issue52,index,qty)
 if ok then return result end
 return "神珀符資料或地圖未核實，請勿重按或存檔，請重讀副本。"
end
function M:Talismans43(kind,qty)
 return grant(({swift=5,work=18})[kind],qty)
end
function M:Claim52(ctx,index,qty)
 local msg=grant(index,qty)
 if not pcall(function()ctx:ShowMsgBox(msg,"十二階神珀符")end) then ctx:TriggerStory("TWJ19_NoResult") end
end
end

-- One real stone, one empty player-owned display, one native carry order.
do
local label="神石上台"
local names={ [300]="初凝",[3000]="匯流",[15000]="凝丹",[60000]="極境" }
local function value(x)
 local ok,v=pcall(function() return x+0 end)
 if ok and type(v)=="number" then return v end
 return tonumber(tostring(x))
end
local function count(list)
 local v=list and value(list.Count)
 assert(v and v>=0 and v%1==0)
 return v
end
local function pos(k)
 local p=X.GridMgr.Inst:Key2P(k)
 return "("..value(p[0])..","..value(p[1])..")"
end
local function stoneName(tier) return "Item_TWJ_Stone"..tier end
local function here(a,map)
 return a and a.IsValid and a.map==map and a.AtG and a.ID and a.ID>0
end
local function source(map,tier)
 local key=stoneName(tier)
 local ok,selected=pcall(function()return X.UILogicMode_Select.Instance.CurSelectThing end)
 if ok and selected and selected.def and selected.def.Name==key then
  if here(selected,map) then return selected end
  return nil,"所選神石已不在地面，未派工。"
 end
 local all=X.ThingMgr.Instance:GetThingList(X.g_emThingType.Item,key)
 local one
 if all then for i=0,count(all)-1 do
  local a=all[i]
  if here(a,map) and a.def.Name==key then
   if one then return nil,"地面有多粒同款，無法確認指定一粒。請直接選神石再試。" end
   one=a
  end
 end end
 return one,"本圖地面未找到此款神石，請先查上台狀態。"
end
local function available(a,map,tier)
 if not here(a,map) or a.def.Name~=stoneName(tier) then return "神石已移動或不在地面。" end
 if a.Actable==false or a.InDark then return "神石不可操作，請查禁用狀態。" end
 if a.LockSelf or (a.Lock and a.Lock.IsLocked) or value(a.FreeCount)~=1 then return "神石已鎖定、被預約或可用數量未核實。" end
 if (value(a.InWhoseBag) or 1)>0 or (value(a.InWhoseHand) or 1)>0 then return "神石在容器、搬運中或位置未讀。" end
 local n=value(a.Count)
 if n~=1 and not (n==nil and value(a.def.MaxStack)==1) then return "神石數量未核實。" end
 local ground=map.Things:GetItemAtGrid(a.Key)
 if not ground or ground.ID~=a.ID then return "請先將神石單獨放在地面。" end
end
local function shelf(map,b)
 if not here(b,map) or b.def.Name~="Building_ItemShelf" then return "位置失配" end
 local at=map.Things:GetThingAtGrid(b.Key,X.g_emThingType.Building)
 if not at or at.ID~=b.ID then return "位置失配" end
 if b.IsPlayerThing~=true or b.Camp~=X.Fight.g_emFightCamp.Player then return "非本門" end
 if b.BuildingState~=X.g_emBuildingState.Working then return "未運作" end
 if not b.Bag or not b.Bag.m_lisItems or not b.Bag.m_lisGetingList then return "未讀" end
 if count(b.Bag.m_lisItems)>0 then return "已佔用" end
 if count(b.Bag.m_lisGetingList)>0 then return "有任務" end
 if b:CanWork()~=true then return "未運作" end
end
local function check(map,b)
 local ok,why=pcall(shelf,map,b)
 if not ok then return "未讀" end
 return why
end
local function displays(map)
 local list=map.Things:FindBuildingForName("Building_ItemShelf")
 local ready,counts={},{}
 if list then for i=0,count(list)-1 do
  local b=list[i]
  local why=check(map,b)
  if not why then ready[#ready+1]=b else counts[why]=(counts[why] or 0)+1 end
 end end
 local text="空台"..#ready
 for _,k in ipairs({"非本門","已佔用","有任務","未運作","未讀","位置失配"}) do
  if counts[k] then text=text.." "..k..counts[k] end
 end
 if counts["非本門"] then text=text.."。中立台請先查速建歸屬" end
 return ready,text
end
local function present(b,id)
 local items=b.Bag.m_lisItems
 for j=0,count(items)-1 do if items[j].ID==id then return true end end
 return false
end
local ticket=0
local pick,last
local function clear()
 local previous=pick
 pick=nil
 if previous then for _,entry in pairs(previous.targets) do
  pcall(function()entry.b:RemoveBtnData(label)end)
 end end
end
function M:ResetStone48()
 clear()
 last=nil
end
local function report(map)
 local _,text=displays(map)
 local lines={text}
 if pick and pick.map==map then lines[#lines+1]="待確認："..names[pick.tier]..pos(pick.k) end
 if last and last.map==map then
  local b=map.Things:GetThingAtGrid(last.key,X.g_emThingType.Building)
  local state="結果未核實，請查看置物台"
  if b and b.ID==last.bid and b.Bag then
   if present(b,last.id) then state="已上台"
   elseif count(b.Bag.m_lisGetingList)>0 then state="台有搬運單，未確認上台" end
  end
  lines[#lines+1]="上次："..names[last.tier]..pos(last.key).." "..state
 end
 local list=map.Things:FindBuildingForName("Building_ItemShelf")
 local total=0
 if list then for i=0,count(list)-1 do
  local b=list[i]
  if here(b,map) and b.IsPlayerThing and b.Bag and b.Bag.m_lisItems then
   local items=b.Bag.m_lisItems
   for j=0,count(items)-1 do
    local a=items[j]
    for tier,name in pairs(names) do
     if a and a.def.Name==stoneName(tier) then
      total=total+1
      if total<=4 then lines[#lines+1]=name.." 已上台 "..pos(b.Key) end
     end
    end
   end
  end
 end end
 lines[#lines+1]="共讀到 "..total.." 粒已上台。"
 return table.concat(lines,"\n")
end
local function confirm(map,tier,b,serial,near)
 local plan=pick
 if not plan or plan.map~=map or plan.tier~=tier or plan.serial~=serial or plan.near~=near then return "選擇已失效，未派工。" end
 local row=b and plan.targets[b.ID]
 if not row or b.Key~=row.key or not here(row.b,map) or row.b.ID~=b.ID then return "請重新選擇空台，未派工。" end
 local err=check(map,b)
 if err then return "置物台"..err.."，未派工。" end
 local a=map.Things:GetItemAtGrid(plan.k)
 if not a or a.ID~=plan.id then return "原神石已移動，未派工。" end
 err=available(a,map,tier)
 if err then return err.."未派工。" end
 local where=names[tier].." → "..pos(b.Key)
 local bag=b.Bag
 clear()
 last={map=map,tier=tier,id=a.ID,bid=b.ID,key=b.Key}
 local ok,result=pcall(function()
  local accepted=bag:AddBegItem(a,1,"PutCarry")
  if present(b,last.id) then return where.." 已上台。" end
  if accepted~=false and count(bag.m_lisGetingList)>0 then
   return where.." 已派搬運。請讓時間運行，再查是否上台。"
  end
 end)
 if ok and result then return result end
 return where.." 搬運結果未核實。勿重按，請查神石放置狀態。"
end
function M:StoneTap48(b,serial,ctx)
 local ok,result=pcall(function()
  if not pick or pick.near or (GameMain.IsLoading and GameMain:IsLoading()) then return "請先選定神石。" end
  return confirm(X.World.Instance.map,pick.tier,b,serial,false)
 end)
 if not ok then result="未能核對，請勿重按，先查放置狀態。" end
 pcall(function() (ctx or WorldLua or world):ShowMsgBox(result,"神石上台") end)
 return result
end
local function operate(tier,mode)
 if mode=="cancel" then clear() return "已取消選台。已派出的搬運單不變。" end
 local map=X.World.Instance.map
 if not map or (GameMain.IsLoading and GameMain:IsLoading()) then return "請先完成讀檔。" end
 if mode=="status" then return report(map) end
 if not names[tier] then return "神石種類未核實。" end
 if mode=="confirm" then
  if not pick or not pick.near or pick.tier~=tier or pick.map~=map then return "請先預覽無極旁空台。" end
  return confirm(map,tier,pick.b,pick.serial,true)
 end
 if mode~="choose" and mode~="near" then return "操作無效。" end
 clear()
 local a,why=source(map,tier)
 if not a then return why end
 why=available(a,map,tier)
 if why then return why end
 if last and last.map==map and last.id==a.ID then
  local old=map.Things:GetThingAtGrid(last.key,X.g_emThingType.Building)
  if old and old.ID==last.bid and old.Bag and count(old.Bag.m_lisGetingList)>0 then return "上次搬運仍在排隊，請勿重派。" end
 end
 local ready,stats=displays(map)
 if #ready==0 then return stats.."。沒有可用空台，未派工。" end
 ticket=ticket+1
 local plan={map=map,tier=tier,id=a.ID,k=a.Key,serial=ticket,near=mode=="near",targets={}}
 local info=names[tier]..pos(a.Key)
 if plan.near then
  local hero=census()[1]
  if not here(hero,map) then return "請讓無極回到本圖。" end
  local g=X.GridMgr.Inst
  local h=g:Key2P(hero.Key)
  for _,b in ipairs(ready) do
   local p=g:Key2P(b.Key)
   if math.max(math.abs(p[0]-h[0]),math.abs(p[1]-h[1]))==1 then
    if plan.b then return "無極身邊不只一座空台，請移到只鄰接目標台的位置。" end
    plan.b=b
   end
  end
  if not plan.b then return "請讓無極站在目標空台旁一格。"..stats end
  plan.targets[plan.b.ID]={b=plan.b,key=plan.b.Key}
  pick=plan
  return info.." → 空台"..pos(plan.b.Key).."。尚未派工。核對後重開本頁按③確認。"
 end
 pick=plan
 local n=0
 for _,b in ipairs(ready) do
  local ok=pcall(function()
   b:RemoveBtnData(label)
   local code="GameMain:GetMod('TWJ_Founders',true):StoneTap48(bind,"..ticket..",world)"
   local added=b:AddBtnData(label,"res/Sprs/ui/icon_fangzhiwupin01",code,"把"..info.."搬到此台。",nil)
   assert(added~=false)
  end)
  if ok then plan.targets[b.ID]={b=b,key=b.Key} n=n+1 end
 end
 if n==0 then clear() return stats.."。置物台按鈕未能加入，請用②預覽。" end
 return info.." 已選定，尚未派工。點目標空台 → 神石上台。看不到按鈕可用②預覽。"
end
function M:Stone48(tier,mode)
 local ok,msg=pcall(operate,tier,mode)
 if ok then return msg end
 return "介面未讀到，請查神石放置狀態。若已確認，勿重按。"
end
end

do
local function inner(n)
 local player=X.Fight.g_emFightCamp.Player
 return player~=nil and n and n.IsValid and n.ID and n.ID>0 and n.IsDeath==false
  and n.IsPlayerThing==true and n.Camp==player and n.IsVistor==false and n.IsDisciple==true
end
local function points(p)
 local v=p.TreeExp
 local ok,num=pcall(function()return v+0 end)
 if not ok then num=tonumber(tostring(v)) end
 assert(type(num)=="number" and num>=0 and num<=2147483647)
 return num
end
function M:Insight52(ctx,add)
 if GameMain.IsLoading and GameMain:IsLoading() then return "請先完成讀檔。" end
 local sent=false
 local ok,msg=pcall(function()
  local n=ctx.npcObj
  if not inner(n) then return "請指定本門內門弟子，未改動。" end
  local list=X.World.Instance.map.Things:GetPlayerActiveNpcs()
  local found=false
  for i=0,list.Count-1 do
   if list[i].ID==n.ID then assert(list[i]==n) found=true end
  end
  if not found then return "請指定在場的內門弟子，未改動。" end
  local p=n.PropertyMgr.Practice
  local before=points(p)
  local good,name=pcall(function()return n:GetName()end)
  local line=(good and name or ("弟子 #"..n.ID)).." 參悟 "..string.format("%.0f",before)
  if add~=true then return line.."（只查詢）" end
  local amount=20000000
  if before+amount>2147483520 then return line.."，接近上限，未改動。" end
  local available,method=pcall(function()return p.AddTreeExp end)
  local obj=available and method and p or ctx
  assert(obj.AddTreeExp and inner(n) and ctx.npcObj==n and points(p)==before)
  sent=true
  obj:AddTreeExp(amount,true)
  local after=points(p)
  local diff=after-before
  line=line.." → "..string.format("%.0f",after)
  if diff==amount then return line.."（增加 2,000 萬）" end
  if math.abs(diff-amount)<=math.max(2,after/16777216) then return line.."，實際增加 "..string.format("%.0f",diff).."（數值取整）" end
  return line.."，增量不符。勿重按或存檔，請重讀副本。"
 end)
 if ok then return msg end
 return sent and "參悟結果未核實，勿重按或存檔，請重讀副本。" or "未能讀取弟子或參悟資料，未改動。"
end
end
