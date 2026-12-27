local M=GameMain:NewMod("TWJ_Founders")
local X=CS.XiaWorld
local ids={{76018202,76018201,"無極","YGTiger"},{76018204,76018203,"無山","YGCattle"},{76018209,76018208,"無天","YGBear"},{76018207,76018205,"無渡","Human"},
 {200131,1043,"分米倉木",nil,200132},{200189,1071,"提拉米蘇",nil,200190},
 {200177,1065,"陸夫人",nil,200178},{200185,1069,"申申如也",nil,200186},{200197,1075,"飛羽仙狂",nil,200198}}
local function match(n)
 if not n or not n.PropertyMgr then return end
 local a=n.PropertyMgr.BackStory
 if not a then return end
 local b={}
 for i=0,a.Length-1 do if a[i] and a[i].ID then b[a[i].ID]=true end end
 for j,v in ipairs(ids) do
  if b[v[1]] and ((v[5] and b[v[5]]) or (v[4] and n.Race and n.Race.Name==v[4])) then return j end
 end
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
  if j and not n.IsDeath then team[j]=n end
 end
 return team
end
local function day()return tonumber(tostring(X.World.Instance.DayCount))end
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
local function reset()
 _G.TWJ99pick=nil
 M.seen={} M.off=false M.home=false M.tick=0 M.loaded=false M.nextJoin=2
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
  if type(d.seen)=="table" then self.seen=d.seen end
 end
end
function M:OnSave()return {seen=self.seen,off=self.off,home=self.home}end
function M:OnStep(dt)
 self.tick=self.tick+1
 if self.tick==1 or (self.tick%60==0 and self.tick<=600) then pcall(track) end
 if self.loaded or self.tick>600 or self.tick%10~=0 then return end
 pcall(function()
  local t=day()
  if not t or t<0 or t>1 or not census()[1] then return end
  if self.tick==10 or self.tick==120 or self.tick==600 then pcall(unlock) end
  if self.tick>=20 and self.nextJoin<=#ids then
   local j=self.nextJoin
   self.nextJoin=j+1
   self:action(j)
  end
 end)
end
function M:action(j,ctx)
 if j==-1 then self.off=true unfix() return "已停用耐久修正。現有建築不補血或扣血。" end
 if j==-2 then self.off=false fix() return "已請求修正。耐久倍率 "..tostring(X.RuntimeVar.Var.BuildHpScale) end
 track()
 local p=census()
 if j==0 then
  local names={}
  for i,v in ipairs(ids)do names[i]=v[3]..(p[i] and "✓" or "未在場")end
  return table.concat(names,"、").."。建築耐久倍率 "..tostring(X.RuntimeVar.Var.BuildHpScale)
 end
 if not p[1] then return "無極須在本門地圖上。" end
 if j==-3 then return unlock(ctx) end
 if not day() or day()<0 or day()>1 then return "僅開局首日可接應。" end
 if j==-4 then
  local failed={}
  for i=2,#ids do
   if not p[i] then
    local ok=pcall(self.action,self,i)
    if not ok then failed[#failed+1]=ids[i][3] end
   end
  end
  local note=#failed>0 and ("。接應結果不明："..table.concat(failed,"、").."。請查弟子欄，異常時讀回備份。") or ""
  return self:action(0)..note
 end
 local v=assert(ids[j])
 if p[j] or self.seen[tostring(j)] then return "已在場或曾加入，未重複生成。" end
 local all=X.ThingMgr.Instance.NpcList
 assert(all and all.Count>0)
 for i=0,all.Count-1 do
  if match(all[i])==j then return "已有該背景人物，未重複生成。" end
 end
 local map=X.World.Instance.map
 local k
 for r=3,14 do
  local q=map:GetWalkableAround(p[1].Key,r,true)
  if q and q>0 and map:CheckKeyVaild(q) and map:CheckGridWalkAble(q,true) and not map.Things:GetThingAtGrid(q,X.g_emThingType.Npc) then k=q break end
 end
 if not k then return "無極附近缺少空地，稍後再試。" end
 local n=X.NpcRandomMechine.MakeReincarnateNpc(v[2])
 assert(n and match(n)==j and not n.IsDeath)
 local joined=X.NpcMgr.Instance:AddNpc(n,k,map,X.Fight.g_emFightCamp.Player)
 local arrived=census()[j]
 if not arrived and not joined then return "尚未確認接應。查名冊後首日可再試。" end
 assert(arrived and (not joined or match(joined)==j))
 self.seen[tostring(j)]=true
 return v[3].."已到場。請確認弟子欄、特性、化形倒數，另存再重讀核對。"
end
