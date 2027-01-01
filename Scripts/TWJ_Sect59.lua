-- 0.9.60. Local read-only snapshots. No calls into build or ward action handlers.
local M=GameMain:NewMod("TWJ_Sect59")
local X=CS.XiaWorld
local function read(f,...)
 local ok,value=pcall(f,...)
 if ok and value~=nil then return value end
 return "？"
end
local function number(v)
 local n=v+0
 assert(type(n)=="number" and n>=0 and n<=2147483647 and n%1==0)
 return n
end
-- iPad may expose the enum as a name or a boxed value. Never infer the
-- starting season from DayCount, or assume an enum's numeric ordering.
local seasons={Spring="春",Summer="夏",Autumn="秋",Winter="冬"}
local function seasonName(v)
 if type(v)~="string" then return end
 local key=v:match("^g_emSeason%.(%a+)$") or v:match("^XiaWorld%.g_emSeason%.(%a+)$") or v
 if seasons[key] then return seasons[key] end
 for _,cn in pairs(seasons) do
  if v==cn or v==cn.."季" then return cn end
 end
end
local function enumNumber(v)
 local ok,n=pcall(number,v)
 if ok then return n end
 return tonumber(read(tostring,v))
end
local function season(world)
 local ok,s=pcall(function() return world:GetSeason() end)
 if not ok or s==nil then s=world.Season end
 if s==nil then return end
 local name=seasonName(read(tostring,s)) or seasonName(read(function() return s:ToString() end))
 if name then return name end
 local n=enumNumber(s)
 local match
 for k,cn in pairs(seasons) do
  local found,same=pcall(function()
   local value=X.g_emSeason[k]
   return value~=nil and (s==value or (n~=nil and n==enumNumber(value)))
  end)
  if found and same then
   if match then return end
   match=cn
  end
 end
 return match
end
local function funds(things)
 local yes=things:CheckItemCount("Item_LingStone",1000)
 if yes==true then return "足" elseif yes==false then return "不足" end
end
local function dayCount(w) return number(w.DayCount) end
local function stoneCount(w) return number(w.Warehouse:GetItemCount("Item_LingStone")) end
local function status(w,t)
 local day=read(dayCount,w)
 local count=read(function()return number(t:GetPlayerActiveNpcs().Count)end)
 local stone=read(stoneCount,w)
 return table.concat({
  "門派總覽 · 本圖",
  "DayCount "..day.."　季節 "..read(season,w),
  "活躍角色 "..count.."（非全門人數）",
  "倉庫靈石 "..stone,
  "本圖可用千靈石 "..read(funds,t)
 },"\n")
end

-- Relative coordinates match the original TWJ_Smart22 and TWJ_Ward11 plans.
-- Only grid anchor, building type and Working state are compared. No relocation search.
local function grid()
 local g=X.GridMgr.Inst
 local n=number(g.Size)
 assert(n>=123 and number(g.GridCount)==n*n)
 return {g=g,o=math.floor((n-121)/2)-1}
end
local function inspect(c,t,x,y,name)
 local k=number(c.g:P2Key(x+c.o,y+c.o))
 assert(c.g:KeyVaild(k))
 local ty=assert(X.g_emThingType.Building)
 local b=t:GetThingAtGrid(k,ty)
 if not b then return "未見" end
 if number(b.Key)~=k or assert(b.def.Name)~=name then return "不符" end
 if assert(b.BuildingState)~=assert(X.g_emBuildingState.Working) then return "未就緒" end
 return "就緒"
end
local seat="Building_MagicCushion"
local sites={
 {"五行共修殿法座抽查 · 固定原位",{"42 北",61,111,seat},{"42 西",55,105,seat},{"42 中",61,105,seat},{"42 東",67,105,seat}},
 {"法座與工坊抽查 · 固定原位",{"42 南",61,99,seat},{"14 結丹座",74,41,seat},{"17 手工桌",70,30,"HandWorkTable"},{"17 石匠台",73,30,"StoneMaker"}},
 {"生產設備抽查 · 固定原位",{"02 製藥",26,51,"MedicineTable"},{"06 西廚",15,29,"Kitchen"},{"19 煉器",88,40,"RefiningCushion"},{"20 丹爐",98,40,"DanStove"}}
}
local function buildings(t,countsOnly)
 local c=read(grid)
 if type(c)~="table" then return "無法核對五行八卦標準格位。" end
 local pages={}
 local ready,unknown=0,0
 for i,list in ipairs(sites) do
  local lines=not countsOnly and {list[1]}
  for j=2,#list do
   local a=list[j]
   local v=read(inspect,c,t,a[2],a[3],a[4])
   if v=="就緒" then ready=ready+1 elseif v=="？" then unknown=unknown+1 end
   if lines then lines[j]=a[1].." ("..(a[2]+c.o)..","..(a[3]+c.o)..") "..v end
  end
  if lines then pages[i+1]=table.concat(lines,"\n") end
 end
 if countsOnly then
  if unknown==0 then return ready end
  return nil
 end
 pages[1]="五行八卦 · 原位抽查 12 件\n狀態就緒 "..ready.."　未核 "..unknown.."\n只查種類、定位及工作狀態。\n改位或移院可能未見。\n未驗收屋頂、歸屬或產出。"
 return pages
end
local function numeric(f,...)
 local ok,n=pcall(f,...)
 if ok and type(n)=="number" then return n end
end
local function counts()
 if GameMain.IsLoading and GameMain:IsLoading() then return {} end
 local w=X.World.Instance
 local map=w.map
 local c={day=numeric(dayCount,w),stones=numeric(stoneCount,w),ready=numeric(buildings,map.Things,true)}
 if w==X.World.Instance and map==w.map then return c end
end
function M:Counts()
 local ok,c=pcall(counts)
 if ok and c then return c end
 return {}
end
local function enemies(t)
 local uncertain=false
 local function match(n)
  if not n then uncertain=true return false end
  if n.RaceDefName==nil then uncertain=true return false end
  if n.RaceDefName~="Boss_Long" or n.IsDeath==true or n.IsCorpse==true or n.IsPart==true
   or n.IsBoss==false or n.IsEnemyThing==false then return false end
  if n.IsBoss==true and n.IsPart==false and n.IsDeath==false and n.IsCorpse==false and n.IsEnemyThing==true then
   return true
  end
  uncertain=true
  return false
 end
 local a=t:GetNpcsLua(match)
 local size=number(a.Count)
 if size>256 then return end
 for i=0,size-1 do
  if match(a[i]) then return "發現" end
 end
 if not uncertain then return "未見" end
end
local function dragon(t)
 local c=read(grid)
 local tower=read(inspect,c,t,62,36,"Building_Tower")
 local ready,unknown=0,0
 for _,xy in ipairs({{59,33},{59,39},{64,33},{64,39}})do
  local flag=read(inspect,c,t,xy[1],xy[2],"Building_Flag1")
  if flag=="就緒" then ready=ready+1 elseif flag=="？" then unknown=unknown+1 end
 end
 return table.concat({
  "本圖敵方蛟龍本體 "..read(enemies,t),
  "原位鎮塔 "..tower,
  "原位龍旗就緒 "..ready.."/4　未核 "..unknown,
  "本圖可用千靈石 "..read(funds,t),
  "未查洞穴或冷卻，未開陣。"
 },"\n")
end
function M:Query(cmd)
 local w=X.World.Instance
 if not w or not w.map or not w.map.Things then return "本圖尚未就緒。" end
 local t=w.map.Things
 if cmd=="STATUS" then return status(w,t) end
 if cmd=="BUILDING_CHECK" then return buildings(t) end
 if cmd=="DRAGON_CHECK" then return dragon(t) end
 return "不支援此查詢。"
end
