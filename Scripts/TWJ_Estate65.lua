-- Local renovation only. Never clear, bulldoze, replace an existing roof or reveal fog.
-- A single pending confirmation is bound to the live map. No persistent, remote or timer starts.
local M=GameMain:NewMod("TWJ_Estate65")
local X=CS.XiaWorld
local function mod(k)return GameMain:GetMod("TWJ_"..k,true) end
local session,permit,last,details
local function mapNow()
 if GameMain.IsLoading and GameMain:IsLoading() then return end
 return X.World.Instance.map
end
local function clock()
 local ok,v=pcall(function()return CS.UnityEngine.Time.realtimeSinceStartup end)
 if not ok or type(v)~="number" then v=os.time() end
 assert(type(v)=="number" and v>=0 and v<1e12)
 return v
end
local function between(x,a,b)return x>=a and x<=b end
local function key(s,x,y)
 local k=s.g:P2Key(x,y)
 assert(s.g:KeyVaild(k))
 local p=s.g:Key2P(k)
 assert(p[0]==x and p[1]==y)
 return k
end
local function at(s,k,t)return s.m.Things:GetThingAtGrid(k,s.t[t])end
local function working(b,k,name)
 return b and b.IsValid and b.IsPlayerThing~=false and b.Key==k and b.def.Name==name and b.BuildingState==X.g_emBuildingState.Working
end
local function virtual(s,k)
 local v=s.m.Things:GetVirtualBuildings(k)
 return v and v.Count>0
end
local function area(k,n)return X.AreaMgr.Instance:CheckArea(k,n)end
local function protected(k,inside)
 for _,v in ipairs({"Plant","DisciplePlant","LingPlant","Breeding","Storage","Lost","Trap","Trade"})do
  if area(k,v) then return true end
 end
 return not inside and area(k,"Room")
end
local function blocked(s,k,inside,allowBuilding)
 if virtual(s,k) or at(s,k,"Npc") or at(s,k,"Item") or at(s,k,"Plant") or protected(k,inside) then return true end
 local b=at(s,k,"Building")
 if b and (not allowBuilding or b.BuildingState~=X.g_emBuildingState.Working or b.IsPlayerThing==false) then return true end
 local a=s.m.Things:GetThingsAtGrid(k)
 if a and a.Count>(b and 1 or 0) then return true end
 if b and a and a.Count==1 and a[0].ID~=b.ID then return true end
end
local plain={Soil=true,Soil_Sand=true,FertileSoil=true,StoneLand=true,SandLand=true,Sand=true,StoneSnow=true}
local function terrain(s,k)
 local t=s.tr:GetTerrain(k)
 if s.tr.GetTerrainDataUnit then
  local u=s.tr:GetTerrainDataUnit(k)
  if u and u.Top and u.Top.IsFloor==1 then return u.Top,u.Stuff end
 end
 return t
end
local function soil(s,k,plant)
 local t=terrain(s,k)
 return t and plain[t.Name] and t.IsWater==false and t.IsFloor==0 and (not plant or (t.Fertility and t.Fertility>=0.6)) and s.m:CheckGridWalkAble(k,true)
end
local function count(s,reason,k)
 s.skip=s.skip+1
 s.reasons[reason]=(s.reasons[reason] or 0)+1
 if not s.samples[reason] then
  local pos=k and s.g:Key2P(k)
  s.samples[reason]=pos and (" ("..pos[0]..","..pos[1]..")") or ""
 end
end
local function budget(s,n)
 s.used=s.used+(n or 1)
 if s.used>=42 then s.used=0 coroutine.yield() end
end
local function trDef(s,name)
 if not s.terrainDefs[name] then
  local ok,def=pcall(function()return X.TerrainMgr.Instance:GetTerraniDef(name)end)
  if not ok or not def or def.Name~=name then return end
  s.terrainDefs[name]=def
 end
 return s.terrainDefs[name]
end
local function safeName(s,t,n)
 if not n then return true end
 local k=t..n
 if s.defs[k]==nil then
  local ok,v=pcall(function()return s.mgr:GetDef(s.t[t],n,false)end)
  s.defs[k]=ok and v and v.Name==n or false
 end
 return s.defs[k]
end
local function floorName(r,x,y)
 local dx,dy=x-95,y-88
 if r==30 then
  if dx*dx+dy*dy<=12 then
   local black=dx>0
   if dx*dx+(dy-1.5)^2<2.6 then black=true end
   if dx*dx+(dy+1.5)^2<2.6 then black=false end
   if dx==0 and math.abs(dy)==2 then black=not black end
   return black and "DarksteelRock" or "Marble"
  end
  if math.abs(dx)<=4 and between(dy,-3,4) then return "GrayRock" end
 end
 if r==14 and math.abs(x-108)+math.abs(y-75)==4 then return "Marble" end
 if r==42 then
  dx,dy=x-95,y-139
  for i,d in ipairs({{1,0},{1,1},{0,1},{-1,1},{-1,0},{-1,-1},{0,-1},{1,-1}})do
   local a,b=d[1],d[2]
   local scale=a*a+b*b
   local m=(dy*a-dx*b)/scale
   local q=(dx*a+dy*b)/scale-(scale==2 and 5 or 7)
   if (math.abs(dx)>5 or math.abs(dy)>5) and q%1==0 and between(q,0,2) and m%1==0 and math.abs(m)<=1 and
     not (m==0 and math.floor((i-1)/2^q)%2==1) then return "Jade" end
  end
 end
 if r==14 or r==42 then return "LingCrystal" end
 if r==37 then return "Marble" elseif r==38 then return "LingWood" elseif r==39 then return "BrownRock"
 elseif r==40 then return "LingCrystal" elseif r==41 then return "ParasolWood" end
 if r==18 or r==25 or r==26 or r==28 then return "GrayRock" end
 if r==24 then return "Wood" end
 if r==2 or r==4 or r==6 or r==17 or r==19 or r==20 then return "HardWood" end
 return "Jade"
end
local oldFloor={Item_GrayRockLeftover=true,Item_JadeLeftover=true,Item_WoodLeftover=true,Item_LingCrystalLeftover=true}
local function pave(s,k,inside,mat)
 local kind=inside and "Floor1" or "Floor2"
 local stuff="Item_"..mat.."Leftover"
 local t,orig=terrain(s,k)
 if t and t.Name==kind and orig==stuff then s.kept=s.kept+1 return end
 if not t or t.IsWater~=false or blocked(s,k,inside,inside) then return count(s,"鋪地受阻",k) end
 if t.IsFloor==1 then
  if t.Name~=kind or not oldFloor[orig] then return count(s,"保留原地板",k) end
 elseif not plain[t.Name] or t.IsFloor~=0 then return count(s,"特殊地面",k) end
 if not trDef(s,kind) or not safeName(s,"Item",stuff) or not s.tr.SetTerrain then return count(s,"地材未核",k) end
 if not inside and not s.m:CheckGridWalkAble(k,true) then return count(s,"路面不通",k) end
 s.tr:SetTerrain(k,kind,true,stuff,X.g_emThingDir.Down,-1,false)
 local tt,ss=terrain(s,k)
 if (tt and tt.Name==kind and tt.IsFloor==1 and ss==stuff) or
    (s.tr.CheckTerrain and s.tr:CheckTerrain(k,kind,stuff,X.g_emThingDir.Down)) then s.floor=s.floor+1
 else count(s,"鋪地待核",k) end
end
local function build(s,a,j)
 local k,name,stuff,dir=a[1],a[2],a[3],a[4]
 if not safeName(s,"Building",name) or not safeName(s,"Item",stuff) then return count(s,"建材未核",k) end
 if blocked(s,k,true,false) then return count(s,"位置已變",k) end
 s.trace=name
 local b=s.e:Place42(k,name,s.m,stuff,dir,s.lock)
 local gate=name=="Build_TheBigGate"
 local function matches(v)
  return v and v.IsValid and v.IsPlayerThing==true and v.def.Name==name and
   (v.Key==k or (gate and j.seen[v.Key])) and (not b or v.ID==b.ID)
 end
 if b and matches(b) and b.BuildingState~=X.g_emBuildingState.Working then b:BuildFinish(true,false) end
 local receipt
 for n=1,22 do
  local curr
  if gate then curr=s.e:Gate65(s.m,j,b,s.lock) else curr=at(s,k,"Building") end
  if matches(curr) and curr.BuildingState==X.g_emBuildingState.Working then
   receipt=true
   if s.e:Delivery65(curr,s.lock) then
    s.build=s.build+1
    return curr
   end
  end
  coroutine.yield()
 end
 count(s,receipt and "建造待料" or "新物待核",k)
 error("unverified placement")
end
local function roof(s,b,hall)
 if not b or not b.IsValid or b.IsPlayerThing==false or b.RoofDef and b.RoofDef~="" or b.RoofStuff and b.RoofStuff~="" then return end
 local style=hall and "StoneRoof" or "WoodRoof"
 local stuff=hall and "Item_JadeLeftover" or "Item_WoodLeftover"
 if not b.ShowRoof or not safeName(s,"Building",style) or not safeName(s,"Item",stuff) then return count(s,"屋頂未核",b.Key) end
 local d,v=b.RoofDef,b.RoofStuff
 if pcall(function()
  b.RoofStuff=stuff b.RoofDef=style b:ShowRoof()
  assert(b.RoofDef==style and b.RoofStuff==stuff)
 end) then s.roof=s.roof+1
 else
  pcall(function()b.RoofDef=d b.RoofStuff=v b:ShowRoof()end)
  count(s,"屋頂待核",b.Key)
 end
end
local function defOK(s,a)
 return safeName(s,"Building",a[2]) and safeName(s,"Item",a[3])
end
local function clearPlot(s,k,inside)
 if blocked(s,k,inside,false) then return false end
 local t=terrain(s,k)
 return t and t.IsWater==false and (t.IsFloor==1 or plain[t.Name]) and s.m:CheckGridWalkAble(k,true)
end
-- Nonzero Down collider offsets, including work cells. Check just before placing
-- each item because NPCs and loose stock can enter between coroutine steps.
local extra={
 Bed={{0,-1}},
 Building_BookShelf_CangJing={{0,-1}},
 Building_SacrificialTable={{-1,1},{0,1},{1,1},{-1,0},{1,0},{-1,-1},{0,-1},{1,-1},{-1,-2},{0,-2},{1,-2}},
 Building_Screen1={{1,0}},
 CageShelf={{-1,0},{-1,-1},{0,-1}},
 CalligraphyTable={{-1,0},{0,-1}},
 DanStove={{-1,1},{2,1},{1,0},{-1,-1},{0,-1},{1,-1},{2,-1}},
 FengShui={{-1,1},{0,1},{-1,0}},
 GoTable={{-1,0},{1,0}},
 GuzhengTable={{-1,0}},
 HandWorkTable={{1,0},{0,-1}},
 Kitchen={{0,1},{1,1},{1,0}},
 MedicineTable={{-1,0},{-1,-1}},
 RefiningCushion={{-1,1},{0,1},{1,1},{-1,0},{1,0},{-1,-1},{0,-1},{1,-1}},
 StoneMaker={{0,1},{1,1},{1,0}},
 Table={{0,1},{-1,0},{1,0},{0,-1}},
}
local function footprint(s,a,inside)
 if not clearPlot(s,a[1],inside) then return false end
 local offsets=extra[a[2]]
 if not offsets then return true end
 if a[4]~=X.g_emThingDir.Down then return false end
 local p=s.g:Key2P(a[1])
 for _,v in ipairs(offsets) do
  if not clearPlot(s,key(s,p[0]+v[1],p[1]+v[2]),inside) then return false end
 end
 return true
end
local function room(s,j,id)
 local todo,have,solid={},0,0
 s.phase="院落 "..id.."／49"
 for _,a in ipairs(j.parts) do
  budget(s)
  local b=at(s,a[1],"Building")
  if working(b,a[1],a[2]) then
   have=have+1
   if a[2]=="Wall" or a[2]=="Door" then solid=solid+1 end
  elseif not (id==18 and a[2]=="Building_SmallVase") then todo[#todo+1]=a end
 end
 local walls=2*(j.rw+j.rh)-4
 if have==0 then
  -- Only build a whole missing room on a vacant footprint (including its door approach).
  for _,a in ipairs(todo) do if not defOK(s,a) then return count(s,"整院缺定義",a[1]) end end
  for _,h in ipairs(j.cells) do
   budget(s)
   if not clearPlot(s,h.k,false) then return count(s,"整院留置",h.k) end
  end
  for _,a in ipairs(todo) do
   budget(s,8)
   if not footprint(s,a,true) or not build(s,a) then return count(s,"補建中斷",a[1]) end
  end
 elseif solid~=walls then
  return count(s,"院牆或門不符",j.cells[1].k)
 else
  for _,a in ipairs(todo)do
   budget(s,5)
   -- Only replace one-cell furnishings in an established room.
   if (a[2]=="Building_ItemShelf" or a[2]=="Building_SmallVase" or a[2]=="StreetLight") and clearPlot(s,a[1],true) then
    build(s,a)
   else count(s,"原陳設待核",a[1]) end
  end
 end
 for _,a in ipairs(j.parts)do
  if a[2]=="Wall" or a[2]=="Door" then
   budget(s)
   local b=at(s,a[1],"Building")
   if working(b,a[1],a[2]) then roof(s,b,j.hall) end
  end
 end
 s.rooms=s.rooms+1
 if id==37 then s.lotus=true end
 for x=j.rx+1,j.rx+j.rw-2 do for y=j.ry+1,j.ry+j.rh-2 do
  if not(id==37 and math.abs(x-51)<=1 and math.abs(y-109)<=1) then
   budget(s) pave(s,key(s,x,y),true,floorName(id,x,y))
  end
 end end
end
local function exterior(s,j)
 s.phase=j.label
 if j.unique then
  budget(s,42)
  local old=s.m.Things:FindBuildingForName(j.unique)
  if old and old.Count>0 then return end
  for _,h in ipairs(j.cells) do if not clearPlot(s,h.k,false) then return count(s,"山門或劍陣留置",h.k) end end
 end
 for _,a in ipairs(j.parts)do
  if not j.unique then budget(s,3) end
  if not working(at(s,a[1],"Building"),a[1],a[2]) then
   if footprint(s,a,false) then build(s,a,j) else count(s,"外牆庭院留置",a[1]) end
  end
 end
end
local function garden(s,k,typeCode,x,y)
 local species=({[4]="TreeGinkgo",[5]="TreePear",[6]="TreePine",[7]="Flower1"})[typeCode]
 if typeCode==8 then
  if working(at(s,k,"Building"),k,"StreetLight") then return end
  if clearPlot(s,k,false) then build(s,{k,"StreetLight","Item_JadeBlock",X.g_emThingDir.Down})
  else count(s,"宮燈留置",k) end
  return
 end
 local a=at(s,k,"Plant")
 if a and a.IsValid and a.def.Name==species then return end
 if not safeName(s,"Plant",species) or not s.mgr.AddPlantThing then return count(s,"花木未支援",k) end
 if blocked(s,k,false,false) or not soil(s,k,true) then return count(s,"花木留置",k) end
 local p=s.mgr:AddPlantThing(k,species,s.m)
 if p and p.IsValid and p.Key==k and p.def.Name==species and at(s,k,"Plant") and at(s,k,"Plant").ID==p.ID then s.green=s.green+1
 else count(s,"花木待核",k) end
end
local function farm(s,x,y,name)
 local zone
 if not safeName(s,"Plant",name) then return count(s,"作物未核",key(s,x,y)) end
 for i=x-4,x+4 do for j=y-3,y+3 do
  budget(s,3)
  local k=key(s,i,j)
  local old=area(k,"Plant")
  if old and old.PlantName==name then
   s.crops=s.crops+1
  elseif old or blocked(s,k,false,false) or not soil(s,k,true) then count(s,"田地留置",k)
  else
   if not zone then
    zone=X.AreaMgr.Instance:CreateArea("Plant",k,s.m)
    if not zone then return count(s,"未能建田",k) end
    if not zone:GridInArea(k) or area(k,"Plant")~=zone or
      zone.map~=s.m or not zone.m_lisGrids or zone.m_lisGrids.Count~=1 then return count(s,"新田待核",k) end
    zone.PlantName=name
   end
   if zone.map~=s.m or zone.PlantName~=name then return count(s,"作物待核",k) end
   if not zone:GridInArea(k) then zone:AddGrid(k) end
   local t=area(k,"Plant")
   if not t or t.PlantName~=name or not zone:GridInArea(k) then return count(s,"田格待核",k) end
   s.crops=s.crops+1
  end
 end end
end
local function pond(s,x,y,w,h,name)
 local def=trDef(s,name)
 if not def or not s.tr.FullTerrain or def.TerrainType~=X.g_emTerrainType.ShallowWater then return count(s,"水體未核",key(s,x,y)) end
 local todo={}
 for i=x,x+w-1 do for j=y,y+h-1 do
  local k=key(s,i,j)
  local t=terrain(s,k)
  if t and t.Name==name and t.IsWater==true then
   -- Already filled. Never remove a lotus or other occupant.
  elseif blocked(s,k,name=="LingWater",false) or not soil(s,k,false) then return count(s,"全池留置",k)
  else todo[#todo+1]=k end
 end end
 -- Single step so a newly arriving occupant can't be submerged between frames.
 for _,k in ipairs(todo)do
  if blocked(s,k,name=="LingWater",false) or not soil(s,k,false) then return count(s,"池位變動",k) end
  s.tr:FullTerrain(k,name,true)
  local v=s.tr:GetTerrain(k)
  assert(v and v.Name==name and v.IsWater==true)
  s.water=s.water+1
 end
end
local function run(s)
 for index,j in ipairs(s.fixed) do
  if j.group=="rooms" then room(s,j,index>42 and index+1 or index) else exterior(s,j) end
 end
 for _,r in ipairs(s.rows) do
  local code,y=r[1],r[2]
  s.phase=code<4 and "主路及運料線" or "庭園花木及宮燈"
  for x=r[3],r[4] do
   budget(s,code==8 and 6 or 2)
   assert(not (between(x,92,99) and between(y,66,74)))
   local k=key(s,x,y)
   if code<=3 then
    local mat=code==1 and "Jade" or code==2 and "GrayRock" or "BrownRock"
    if code==1 and ((between(x,47,143) and (y==99 or y==101 or y==117 or y==119) and x%11~=7) or
     (between(y,102,116) and (x==84 or x==106)) or (between(y,37,49) and (x==93 or x==98))) then mat="Marble" end
    pave(s,k,false,mat)
   else garden(s,k,code,x,y) end
  end
 end
 s.phase="金蓮池、雙湖及田園"
 if s.lotus then
  local ok=true
  for _,a in ipairs(s.fixed[37].parts)do
   if a[2]=="Building_ItemShelf" and not working(at(s,a[1],"Building"),a[1],a[2]) then ok=false end
  end
  if ok then pond(s,50,108,3,3,"LingWater") else count(s,"金蓮台未齊",key(s,51,109)) end
 end
 for _,x in ipairs({61,117})do
  coroutine.yield()
  pond(s,x,52,13,5,"ShallowWater")
 end
 for _,y in ipairs({50,40})do
  farm(s,81,y,"Wheat")
  farm(s,109,y,"Healroot")
 end
 s.phase="分倉及陳列"
 coroutine.yield()
 local st=s.st
 s.stock=st:Begin65()
 if s.stock~="開始分倉" then return count(s,"分倉未開") end
 for i=1,256 do
  local done,msg=st:Tick65()
  s.stock=msg or s.stock
  if done then return end
  coroutine.yield()
 end
 count(s,"分倉逾時")
end
local function free(e)
 return not(e.active or e.repair42 or e.plan42 or e.survey35 or e.jade26 or e.pending27)
end
local function active(s)
 local m=mapNow()
 return m and m==s.m and s.g==X.GridMgr.Inst and s.g.Size==192 and s.g.GridCount==36864 and m.NoFog==true
  and mod("Smart22")==s.e and free(s.e) and mod("Storage65")==s.st and m.Terrain==s.tr
end
local function summary(s,title)
 return (title or s.phase).."　核對 "..s.rooms.."/48 院\n新建 "..s.build.."　補頂 "..s.roof.."　鋪地 "..s.floor..
  "\n花木 "..s.green.."　田 "..s.crops.." 格　水 "..s.water.." 格\n"..(s.stock or "尚未分倉")..
  "\n留置或待核 "..s.skip.." 項，詳見⑤。"
end
local function blockedText(s)
 local v={}
 for k,n in pairs(s.reasons)do v[#v+1]=k.." "..n..s.samples[k] end
 table.sort(v)
 if #v==0 then return "未記錄施工阻礙。陳列派單仍須弟子執行。" end
 return table.concat(v,"\n",1,math.min(6,#v))
end
local function finish(s,msg)
 if s.e.remodel65==s.lock then s.e.remodel65=nil end
 pcall(function()s.st:Stop65()end)
 last=summary(s,msg)
 details=blockedText(s)
 session=nil
 return last
end
local function home(s)
 local a=s.m.Things:GetPlayerActiveNpcs()
 local f=mod("Founders")
 for i=0,a.Count-1 do if f:Identifies(a[i],76018202) then return true end end
end
local function danger(s)
 local a=s.m.Things.m_lisNpcs
 if not a then return true end
 for i=0,a.Count-1 do
  local n=a[i]
  if n and n.IsValid and (n.IsEnemyThing or n.IsBoss or n.IsEliteEnemy) and s.g:KeyVaild(n.Key) then
   local p=s.g:Key2P(n.Key)
   if between(p[0],29,161) and between(p[1],26,163) then return true end
  end
 end
 return false
end
local function preflight()
 local m=mapNow()
 local g=X.GridMgr.Inst
 if not m or g.Size~=192 or g.GridCount~=36864 then return nil,"限 192×192 五行八卦測試副本。" end
 local e=mod("Smart22")
 if not e or not free(e) or e.remodel65 then return nil,"請先結束原工程或預覽。" end
 if m.NoFog~=true then return nil,"請先確認測試圖已揭霧。未動工。" end
 local s={m=m,g=g,tr=m.Terrain,mgr=X.ThingMgr.Instance,t=X.g_emThingType,e=e,st=mod("Storage65"),lock={},
  created=clock(),used=0,kept=0,build=0,floor=0,green=0,crops=0,water=0,rooms=0,skip=0,roof=0,
  reasons={},samples={},terrainDefs={},defs={},phase="核對原院"}
 if not s.st or not home(s) then return nil,"無極未在本圖或分倉模組未就緒。" end
 if danger(s) then return nil,"施工區附近見敵情或未核，未開始。" end
 -- Never infer permission from the map size, day number or localized seed alone.
 local hits=0
 for _,v in ipairs({{95,139,"Building_MagicCushion"},{95,92,"Building_MagicCushion"},
  {108,75,"Building_MagicCushion"},{104,64,"HandWorkTable"},{122,74,"RefiningCushion"},
  {132,74,"DanStove"},{126,66,"Door"}})do
  local k=key(s,v[1],v[2])
  if working(at(s,k,"Building"),k,v[3]) then hits=hits+1 end
 end
 if hits<4 then return nil,"只核實 "..hits.."/7 個地標。請先讀取已建太和仙宮的五行八卦副本。" end
 s.hits=hits
 return s
end
local function button(op)
 if op=="status" then return session and summary(session) or last or "未開始改建。" end
 if op=="detail" then return session and blockedText(session) or details or "暫無留置資料。" end
 if op=="stop" then
  permit=nil
  return session and finish(session,"已停，既有改動及搬運單保留") or "已撤銷預覽，現無改建。"
 end
 if session then return "已在改建，未重複開工。\n"..summary(session) end
 if op=="preview" or op=="inspect" then
  permit=nil
  local s,msg=preflight()
  if not s then return msg end
  if op=="inspect" then
   return "原位地標 "..s.hits.."/7　地圖 192×192\n48 院原址，2390 格路，306 個庭園位置。\n"..s.st:Preview65().."\n兩湖及金蓮池改地形，已有佔用會留置。"
  end
  permit=s
  return true
 end
 if op=="confirm" then
  local s=permit
  permit=nil
  local t=clock()
  if not s or t<s.created or t-s.created>300 or not active(s) or s.e.remodel65 then return "預覽已失效。請重新預覽。" end
  local check,msg=preflight()
  if not check or check.hits~=s.hits then return msg or "地標有變，請重新預覽。" end
  s.fixed=s.e:Layout65(s.m)
  s.rows=mod("Grid65"):Rows65()
  assert(#s.fixed==56 and #s.rows==817)
  s.co=coroutine.create(function()run(s)end)
  s.e.work41=nil -- invalidate old workshop selection before layout changes
  s.e.remodel65=s.lock
  session=s
  return "已確認本圖改建。關窗後保持遊戲運行。\n④ 查進度，⑤ 查留置，⑥ 停止。\n改動會保留，完成後另存新檔。"
 end
 return "未發出施工指令。"
end
function M:Button(op)
 local ok,v=pcall(button,op)
 if ok then return v end
 permit=nil
 return "改建介面未核，請查④。勿重按。"
end
function M:OnStep(dt)
 local s=session
 if not s or s.busy or type(dt)~="number" or dt<=0 then return end
 s.busy=true
 local ok=pcall(function()
  if not active(s) or s.e.remodel65~=s.lock or not home(s) then return finish(s,"地圖或工程已變，停止") end
  if danger(s) then return finish(s,"敵情或安全未核，停止") end
  local pass,why=coroutine.resume(s.co)
  if not pass then
   s.failure=why
   return finish(s,s.phase.."異常，請讀備份")
  end
  if coroutine.status(s.co)=="dead" then return finish(s,"本輪結束") end
 end)
 s.busy=false
 if not ok and session==s then finish(s,"介面未核，停止並檢查備份") end
end
local function reset()
 if session then finish(session,"讀檔停止") end
 session,permit,last,details=nil,nil,nil,nil
end
function M:OnSave()return {incomplete=session~=nil}end
function M:OnLoad(v)
 reset()
 if v and v.incomplete then last="上次中途存檔，已停。請核對原圖或讀取施工前副本。" end
end
function M:OnAfterLoad() permit=nil if session then finish(session,"讀檔停止")end end
M.OnLeave=reset
