-- 0.9.61. Local read-only snapshots. No calls into build or ward action handlers.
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
 if assert(b.BuildingState)~=assert(X.g_emBuildingState.Working) then return "未就緒",b,k end
 return "就緒",b,k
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
local function enemies(t,bounded)
 local uncertain=false
 local function match(n)
  if not n then uncertain=true return false end
  if bounded and n.IsValid==false then return false end
  if n.RaceDefName==nil then uncertain=true return false end
  if n.RaceDefName~="Boss_Long" or n.IsDeath==true or n.IsCorpse==true or n.IsPart==true
   or n.IsBoss==false or n.IsEnemyThing==false then return false end
  if n.IsBoss==true and n.IsPart==false and n.IsDeath==false and n.IsCorpse==false and n.IsEnemyThing==true then
   return true
  end
  uncertain=true
  return false
 end
 -- Deep reports use the count-checked live list, never a whole-map callback.
 local a
 if bounded then a=t.m_lisNpcs else a=t:GetNpcsLua(match) end
 local size=number(a.Count)
 if size>256 then return end
 for i=0,size-1 do
  if match(a[i]) then return "發現" end
 end
 if not uncertain then return "未見" end
end
local flags={{59,33},{59,39},{64,33},{64,39}}
local function dragon(t)
 local c=read(grid)
 local tower=read(inspect,c,t,62,36,"Building_Tower")
 local ready,unknown=0,0
 for _,xy in ipairs(flags)do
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

-- Deep report v61. Never put native objects, names, raw enum values, keys or
-- exception text into rows. Each optional reading fails independently.
local function snapshot(fn)
 local ok,rows=pcall(function()
  if GameMain.IsLoading and GameMain:IsLoading() then return end
  local w=assert(X.World.Instance)
  local m=assert(w.map)
  local t=assert(m.Things)
  local r=fn(w,m,t)
  if GameMain.IsLoading and GameMain:IsLoading() then return end
  if w==X.World.Instance and m==w.map and t==m.Things then return r end
 end)
 return ok and rows or {}
end
local function cell(fn,...)
 local ok,v=pcall(fn,...)
 if ok and type(v)=="number" and v>=-2147483647 and v<=2147483647 and v%1==0 then return v end
 return "x"
end
local function bit(v)
 if v==true then return 1 elseif v==false then return 0 end
end
local function tenth(v)
 local n=v+0
 if type(n)~="number" or not (math.abs(n)<=214748364.7) then return end
 if n<0 then return math.ceil(n*10-0.5) end
 return math.floor(n*10+0.5)
end
local states={["未見"]=0,["就緒"]=1,["未就緒"]=2,["不符"]=3}
local stateLabel={[0]="未見","就緒","未就緒","不符",x="？"}
local function probe(c,t,x,y,name)
 local ok,v,b,k=pcall(inspect,c,t,x,y,name)
 if ok and (not b or read(function() return b.IsValid end)~=false) then return states[v] or "x",b,k end
 return "x"
end
-- One southwest wall sample per original courtyard, shared by the seats
-- in 42 and the two benches in 17. A roof style on a wall says nothing
-- about complete roof coverage, the current room boundary or relocation.
local walls={[42]={51,95},[14]={67,34},[17]={68,26},[2]={24,47},[6]={12,26},[19]={84,35},[20]={95,35}}
local function roof(c,t,room)
 local xy=walls[room]
 local state,b=probe(c,t,xy[1],xy[2],"Wall")
 if state~=1 then return end
 local d,s=b.RoofDef,b.RoofStuff
 if type(d)~="string" or type(s)~="string" then return end
 if d=="" and s=="" then return 0 end
 if d=="WoodRoof" and s=="Item_WoodLeftover" then return 1 end
 return 2
end
local ranks={Worst=-3,VeryBad=-2,Bad=-1,None=0,Good=1,VeryGood=2,Best=3}
local function rank(room)
 local value=room.FengShui
 if value==nil then return end
 local name=tostring(value)
 local k=name:match("^XiaWorld%.g_emFengshuiRank%.(%a+)$") or name:match("^g_emFengshuiRank%.(%a+)$") or name
 if ranks[k] then return ranks[k] end
 local enum=X.g_emFengshuiRank
 local found
 for key,code in pairs(ranks) do
  if value==enum[key] then
   if found then return end
   found=code
  end
 end
 return found
end
local function player(b) return bit(b.IsPlayerThing) end
local function inRoom(b)
 local r=b.AtRoom
 if r==false then return 0 end
 if type(r)=="table" or type(r)=="userdata" then return 1 end
 -- A missing binding and a null room can both appear as nil on iPad.
end
local function climate(m,k) return tenth(m:GetTemperature(k)) end
local function ling(m,k) return tenth(m:GetLing(k)) end
local function feng(b) return rank(b.AtRoom) end
local function buildingRows(w,m,t)
 local c=read(grid)
 local rows,roofs={},{}
 for _,group in ipairs(sites) do
  for j=2,#group do
   local a=group[j]
   local idx=#rows+1
   local room=tonumber(a[1]:match("^%d+"))
   if not roofs[room] then roofs[room]=cell(roof,c,t,room) end
   local state,b,k=probe(c,t,a[2],a[3],a[4])
   local row={idx,state,"x","x",roofs[room],"x","x","x"}
   if b and k then
    row[3],row[4]=cell(player,b),cell(inRoom,b)
    row[6],row[7],row[8]=cell(climate,m,k),cell(ling,m,k),cell(feng,b)
   end
   rows[idx]=row
  end
 end
 return rows
end
-- Fixed item names also used by TWJ_Order. Warehouse amounts are not
-- identical to map-wide consumable amounts, which the ward tests separately.
local inventory={
 {"LingStone","靈石"},{"Wood","原木"},{"JadeBlock","玉石磚"},{"LingCrystalBlock","靈晶磚"},
 {"DarksteelBlock","玄鐵錠"},{"MarbleBlock","大理石磚"},{"BrownRockBlock","棕石磚"},{"LingWoodBlock","靈木料"},
 {"Healroot","藥草"},{"Ginseng","人參"},{"GanodermaLucidum","芝草"},{"RedGinseng","赤參"},
 {"PurpleGanodermaLucidum","紫芝"},{"Dan_SanHuaHuangJing","三花黃精丸"},{"Dan_Restore","歸源散"},{"Dan_CalmDown","清心丹"}
}
local function amount(w,id) return number(w.Warehouse:GetItemCount("Item_"..id)) end
local function resourceRows(w)
 local row={}
 for i,p in ipairs(inventory) do row[i]=cell(amount,w,p[1]) end
 return {row}
end
local function dragonRows(w,m,t)
 local c=read(grid)
 local enemy=({["發現"]=1,["未見"]=0})[read(enemies,t,true)] or "x"
 local tower=probe(c,t,62,36,"Building_Tower")
 local row={enemy,tower}
 local any=0
 for i,xy in ipairs(flags) do
  local v=probe(c,t,xy[1],xy[2],"Building_Flag1")
  row[i+2]=v
  if v==1 then any=1 elseif v=="x" and any==0 then any="x" end
 end
 row[7]=({["足"]=1,["不足"]=0})[read(funds,t)] or "x"
 -- Ward11 needs a tower and at least one flag. This is a partial check,
 -- never authority to activate. A definite failure dominates unknowns.
 row[8]=1
 for _,v in ipairs({enemy,tower,any,row[7]}) do
  if v=="x" then row[8]="x" elseif v~=1 then row[8]=0 break end
 end
 return {row}
end
function M:BuildingsDeep() return snapshot(buildingRows) end
function M:ResourcesDeep() return snapshot(resourceRows) end
function M:DragonDeep() return snapshot(dragonRows) end
local yes={[0]="否","是",x="？"}
local rankLabel={[-3]="大凶",[-2]="凶",[-1]="小凶",[0]="無","小吉","吉","大吉",x="？"}
local roofLabel={[0]="空","木頂相符","異樣",x="？"}
local function dec(v) return v=="x" and "？" or string.format("%.1f",v/10) end
local function buildingPages(rows)
 if not rows[1] then return "本圖尚未就緒。" end
 local pages={"原位抽查 12 件，？為未核。\n每院只查西南角牆的屋頂設定。\n溫度及靈氣讀設備格，風水讀房間。\n未檢查全屋覆蓋、移位或產量。"}
 for i,r in ipairs(rows) do
  local site=sites[math.ceil(i/4)][(i-1)%4+2]
  pages[#pages+1]=table.concat({
   site[1].."　"..stateLabel[r[2]],
   "本門 "..yes[r[3]].."　室內 "..yes[r[4]],
   "角牆 "..roofLabel[r[5]].."　房風水 "..rankLabel[r[8]],
   "格溫 "..dec(r[6]).."　靈氣 "..dec(r[7])
  },"\n")
 end
 return pages
end
local function resourcePages(rows)
 if not rows[1] then return "倉庫尚未就緒。" end
 local pages={}
 for i=1,#inventory,4 do
  local lines={"倉庫數量 · ？為未核"}
  for j=i,i+3 do
   local n=rows[1][j]
   lines[#lines+1]=inventory[j][2].." "..(n=="x" and "？" or n)
  end
  pages[#pages+1]=table.concat(lines,"\n")
 end
 return pages
end
local function dragonPages(rows)
 local r=rows[1]
 if not r then return "本圖尚未就緒。" end
 return {
  "敵方蛟龍本體 "..yes[r[1]].."　鎮塔 "..stateLabel[r[2]].."\n原位龍旗　西南 "..stateLabel[r[3]].."　西北 "..stateLabel[r[4]].."\n原位龍旗　東南 "..stateLabel[r[5]].."　東北 "..stateLabel[r[6]].."\n本圖千靈石足夠 "..yes[r[7]],
  "四項條件齊備 "..yes[r[8]].."\n敵龍、鎮塔、至少一旗及千靈石。\n未查冷卻、技能及殘留狀態。\n只讀，未開陣或扣費。"
 }
end
function M:Query(cmd)
 if cmd=="DEEP_BUILDING" then return buildingPages(self:BuildingsDeep()) end
 if cmd=="DEEP_RESOURCES" then return resourcePages(self:ResourcesDeep()) end
 if cmd=="DEEP_DRAGON" then return dragonPages(self:DragonDeep()) end
 local w=X.World.Instance
 if not w or not w.map or not w.map.Things then return "本圖尚未就緒。" end
 local t=w.map.Things
 if cmd=="STATUS" then return status(w,t) end
 if cmd=="BUILDING_CHECK" then return buildings(t) end
 if cmd=="DRAGON_CHECK" then return dragon(t) end
 return "不支援此查詢。"
end
