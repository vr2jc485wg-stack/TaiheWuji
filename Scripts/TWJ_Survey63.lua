-- Read-only, user-started construction survey. No fog reveal, no terrain changes.
-- A cell is counted once for each matching category. This is a scan over time,
-- not a census of distinct actors or a guarantee that a blueprint can be built.
local M=GameMain:NewMod("TWJ_Survey63")
local X=CS.XiaWorld
local s
local function reset(status)
 s={status=status,n=0,done=0,rows={},page=0}
end
reset(0)
local function uint(v)
 local n=v+0
 assert(type(n)=="number" and n>=0 and n<=2147483647 and n%1==0)
 return math.floor(n)
end
local function bool(v)
 assert(v==true or v==false)
 return v
end
local function row(id)
 return {id,0,0,0,0,0,0,0,0,0,0,0,0,0}
end
-- Slots: zone, visited, unknown, open candidate, water, building, blueprint,
-- grass, tree, ordinary rock, ore, ordinary fauna, hostile, boss/elite.
local grass={Grass=true,LongGrass=true,IceGrass=true}
local tree={TreePoplar=true,TreePine=true,TreePine_Big=true,TreePear=true,
 TreeGinkgo=true,TreeGinkgo_Big=true,TreeGinkgo_Dead=true}
local rock={RockBrown=true,RockGray=true,LittleRock=true}
local ore={RockJade=true,RockMarble=true,RockCinnabar=true,IronOre=true,
 CopperOre=true,SilverOre=true,RockLing=true,Darksteel=true,LingStone=true}
local animal={Rabbit=true,Wolf=true,Snake=true,Boar=true,Bear=true,Chicken=true,
 Turtle=true,Frog=true,Cat=true,Cattle=true,Tiger=true}
local ground={Soil=true,Soil_Sand=true,StoneLand=true,FertileSoil=true,
 SandLand=true,Sand=true,StoneSnow=true}
local areas={"Plant","DisciplePlant","LingPlant","Room","Breeding","Storage"}
local function classify(a,flags,T)
 assert(a.IsValid==true)
 local kind=assert(a.ThingType)
 if kind==T.Building then flags[6]=1
 elseif kind==T.Plant then
  local id=assert(a.def.Name)
  if grass[id] then flags[8]=1 elseif tree[id] then flags[9]=1
  elseif rock[id] then flags[10]=1 elseif ore[id] then flags[11]=1 end
 elseif kind==T.Npc then
  if a.IsDeath==true or a.IsCorpse==true or a.IsPart==true then return end
  if bool(a.IsEnemyThing) then flags[13]=1 end
  if bool(a.IsBoss) or bool(a.IsEliteEnemy) then flags[14]=1 return end
  local race=a.Race
  if race and animal[race.Name] and race.RaceType==assert(X.g_emNpcRaceType.Animal)
   and a.IsAlive==true and a.IsDisciple==false and a.IsPlayerThing==false
   and a.IsLingShou==false and a.IsSmartRace==false and a.ThinkableAnimal==false
   and a.IsGrowthLingShou==false and a.IsMiniFollower==false
   and a.IsVistor==false and a.IsWalkTrader==false and a.BrAnimalData==nil
   and not a.HumanFromAnimal and not a.IsPuppet then flags[12]=1 end
 end
end
local function inspect(c,x,y)
 local flags=c.flags
 for i=4,14 do flags[i]=0 end
 local k=uint(c.g:P2Key(x,y))
 assert(c.g:KeyVaild(k))
 local p=assert(c.g:Key2P(k))
 assert(uint(p[0])==x and uint(p[1])==y)
 local t=assert(c.terrain:GetTerrain(k))
 if bool(t.IsWater) then flags[5]=1 end
 local virtual=c.things:GetVirtualBuildings(k)
 if virtual and uint(virtual.Count)>0 then flags[7]=1 end
 local list=c.things:GetThingsAtGrid(k)
 local n=list and uint(list.Count) or 0
 assert(n<=32)
 local occupied=n>0
 for i=0,n-1 do classify(assert(list[i]),flags,c.types) end
 -- Empty tiles can have no list. Check each layer too, including footprints
 -- of multi-cell buildings. Repeated hits only set a flag for this cell.
 for i=1,4 do
  local a=c.things:GetThingAtGrid(k,c.layers[i])
  if a then
   assert(a.ThingType==c.layers[i])
   occupied=true
   classify(a,flags,c.types)
  end
 end
 if occupied or flags[5]==1 or flags[7]==1 then return end
 if uint(t.IsFloor)~=0 or not ground[assert(t.Name)] then return end
 if not bool(c.map:CheckGridWalkAble(k,true)) then return end
 local mgr=assert(X.AreaMgr.Instance)
 for i=1,#areas do if bool(mgr:CheckArea(k,areas[i])) then return end end
 flags[4]=1
end
local function current()
 if GameMain.IsLoading and GameMain:IsLoading() then return end
 return X.World.Instance.map
end
local function visible(map) return map.NoFog==true end
local function verify()
 if s.status~=1 and s.status~=2 then return false end
 if current()~=s.map or X.GridMgr.Inst~=s.g or s.map.Things~=s.things
  or s.map.Terrain~=s.terrain or uint(s.g.Size)~=s.n or uint(s.g.GridCount)~=s.n*s.n then
  reset(5) return false
 end
 local ok,v=pcall(visible,s.map)
 if not ok or not v then reset(4) return false end
 return true
end
local function begin()
 if verify() and s.status==1 then return end
 local map=assert(current())
 local ok,v=pcall(visible,map)
 if not ok or not v then reset(4) return end
 local g=assert(X.GridMgr.Inst)
 local n=uint(g.Size)
 assert(n>=4 and n<=512 and uint(g.GridCount)==n*n)
 local T=assert(X.g_emThingType)
 local layers={assert(T.Building),assert(T.Plant),assert(T.Npc),assert(T.Item)}
 reset(1)
 s.map,s.g,s.n,s.layers,s.types=map,g,n,layers,T
 s.terrain,s.things=assert(map.Terrain),assert(map.Things)
 s.flags,s.total={},row(0)
 for z=1,16 do s.rows[z]=row(z) end
end
local function clock() return CS.UnityEngine.Time.realtimeSinceStartup end
local function step()
 if not verify() or s.status~=1 then return end
 local ok,t0=pcall(clock)
 local timed=ok and type(t0)=="number"
 local n=s.n
 for i=1,64 do
  if current()~=s.map then reset(5) return end
  if not visible(s.map) then reset(4) return end
  local x,y=s.done%n,math.floor(s.done/n)
  local z=1+math.floor(x*4/n)+4*math.floor(y*4/n)
  local r,total=s.rows[z],s.total
  if pcall(inspect,s,x,y) then
   for j=4,14 do
    r[j]=r[j]+s.flags[j]
    total[j]=total[j]+s.flags[j]
   end
  else
   r[3],total[3]=r[3]+1,total[3]+1
  end
  r[2],total[2]=r[2]+1,total[2]+1
  s.done=s.done+1
  if s.done==n*n then
   if verify() then s.status=2 end
   return
  end
  if timed and i%4==0 then
   local good,t=pcall(clock)
   if good and type(t)=="number" and t-t0>=0.003 then return end
  end
 end
end
function M:OnStep()
 if s.status==1 and not pcall(step) then reset(5) end
end
function M:OnLoad() reset(0) end
function M:OnAfterLoad() reset(0) end
function M:OnLeave() reset(0) end
function M:Snapshot()
 if not pcall(verify) then reset(5) end
 local data={status=s.status,n=s.n,done=s.done,rows={}}
 if s.status==2 then
  for z=1,16 do
   local r={}
   for j=1,14 do r[j]=s.rows[z][j] end
   data.rows[z]=r
  end
 end
 return data
end
local notes={
 [0]="尚未掃描。只查已揭霧的本圖。",
 [3]="已停止並清除本次掃描。",
 [4]="未確認全圖已揭霧。未讀取地格，亦不會揭霧。",
 [5]="地圖已變或資料未核，未保留結果。"}
local function describe()
 if notes[s.status] then return notes[s.status] end
 if s.status==1 then
  return "分批掃描全圖 "..s.done.."/"..(s.n*s.n).." 格\n請關窗並保持遊戲運行，再查進度。"
 end
 local r=s.page==0 and s.total or s.rows[s.page]
 local name="全圖 "..s.n.."×"..s.n
 if s.page>0 then
  local x,y=(s.page-1)%4,math.floor((s.page-1)/4)
  local function edge(i) return math.ceil(i*s.n/4) end
  name="區"..s.page.." x"..edge(x).."-"..(edge(x+1)-1).." y"..edge(y).."-"..(edge(y+1)-1)
 end
 return table.concat({name.."　未核 "..r[3],
  "候選 "..r[4].."　水 "..r[5].."　建 "..r[6].."　圖 "..r[7],
  "草 "..r[8].."　樹 "..r[9].."　岩 "..r[10].."　礦 "..r[11],
  "野獸 "..r[12].."　敵 "..r[13].."　首領或精英 "..r[14],
  "按格統計可重疊，候選仍須預檢。"},"\n")
end
function M:Button(op)
 if op=="stop" then reset(3)
 elseif op=="start" then
  if not pcall(begin) then reset(5) end
 elseif op=="state" or op=="next" then
  if not pcall(verify) then reset(5) end
  if op=="state" then s.page=0
  elseif s.status==2 then s.page=(s.page+1)%17 end
 else return "不支援此查詢。" end
 return describe()
end
