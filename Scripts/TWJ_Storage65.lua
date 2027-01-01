-- Local, one-pass logistics for the 192-cell palace. No save hooks, command
-- strings or item creation. The remodel controller owns confirmation and ticks.
local M=GameMain:NewMod("TWJ_Storage65")
local X=CS.XiaWorld
local groups={
 {"WoodBlock","木料",124,61,{"RoughWoodBlock","HardWoodBlock","LingWoodBlock","ParasolWoodBlock"}},
 {"RockBlock","石磚",128,61,{"BrownRockBlock","GrayRockBlock","MarbleBlock","JadeBlock"}},
 {"Cloth","布料",126,63,{"PurpleCloth","WhiteCloth","CottonCloth","BlackCloth","RedCloth","YellowCloth"}},
 {"MetalBlock","金屬錠",126,61,{"IronBlock","DarksteelBlock","StarEssenceBlock"}}
}
local display={
 {"Hemostatics","Anodyne","Plaster","SmallCycle","StoneEssenceDrug","BasePracticeDrug"},
 {"SpellPaper","SpellPaperLv2"},
 {"Jade","LingCrystal","LingCrystalBlock","LingStoneBlock","JadeEssence","StoneEssence"},
 {"WeaponSword","WeaponKnife","WeaponLance","WeaponBow","WeaponWoodBow","WeaponHalbert"}
}
local labels="BambooBlock Bone Cape Cloth Clothes Dan Drug Esoterica FightFabao Food Garbage Hat Horse Influence Ingredient Leather LeftoverMaterial LingStone Meat Metal MetalBlock Other Plant PlantProduct Rock RockBlock SPStuffCategories SoulCrystal Spell SpellPaper Tool Treasure TreasureFabao Trousers Weapon Wood WoodBlock"
local function number(n)
 n=n+0
 assert(type(n)=="number" and n%1==0 and n>=-2147483648 and n<=2147483647)
 return n
end
local function count(a)
 local n=number(a.Count)
 assert(n>=0 and n<1000000)
 return n
end
local function same(a,id) return a and a.IsValid and number(a.ID)==id end
local function world()
 if GameMain.IsLoading and GameMain:IsLoading() then return end
 local g=X.GridMgr.Inst
 if number(g.Size)==192 and number(g.GridCount)==36864 then return X.World.Instance.map end
end
local function key(x,y)
 local g=X.GridMgr.Inst
 local k=g:P2Key(x,y)
 assert(g:KeyVaild(k))
 local p=g:Key2P(k)
 assert(number(p[0])==x and number(p[1])==y)
 return number(k)
end
local function here(a,s,k)
 return a and a.IsValid==true and a.AtG==true and a.map==s.m and number(a.Key)==k and number(a.ID)>0
end
local function unlocked(t)
 return t.LockSelf==false and not (t.Lock and t.Lock.IsLocked) and not (t.CMDLock and t.CMDLock.IsLocked)
end
local function at(s,k,ty) return s.m.Things:GetThingAtGrid(k,X.g_emThingType[ty]) end
local function item(s,k) return s.m.Things:GetItemAtGrid(k) end
local function proper(s,k,n)
 local b=at(s,k,"Building")
 if here(b,s,k) and b.def.Name==n and b.IsPlayerThing==true and b.Camp==X.Fight.g_emFightCamp.Player
  and b.BuildingState==X.g_emBuildingState.Working and not b.IsVirtualBuilding then return b end
end
local function plain(s,k)
 local v=s.m.Things:GetVirtualBuildings(k)
 if (v and count(v)>0) or at(s,k,"Plant") or at(s,k,"Npc") then return false end
 local d=s.m.Terrain:GetTerrain(k)
 if not d or d.IsWater~=false then return false end
 for _,kind in ipairs({"Plant","DisciplePlant","LingPlant","Breeding","Trap","Trade","Lost"}) do
  if s.a:CheckArea(k,kind) then return false end
 end
 return true
end
local function floor(s,k)
 return plain(s,k) and not at(s,k,"Building") and s.m:CheckGridWalkAble(k,true)==true
end
local function chamber(s)
 local d=proper(s,key(126,66),"Door")
 local left=proper(s,key(124,65),"Building_ItemShelf")
 local right=proper(s,key(128,65),"Building_ItemShelf")
 if not (d and left and right and left.AtRoom and right.AtRoom==left.AtRoom) then return end
 for x=124,128 do for y=61,65 do
  if not left.AtRoom:GridInArea(key(x,y)) then return end
 end end
 return left.AtRoom
end
local function roomContains(room,id)
 local list=room.m_lisThingsInRoom
 for i=0,count(list)-1 do if same(list[i],id) then return true end end
 return false
end
local function vase(s,x,y)
 local k,d=key(x,y),key(x==124 and 122 or 130,y)
 local b=proper(s,k,"Building_SmallVase")
 if not b then return end
 if not (plain(s,k) and unlocked(b) and b.AtRoom==s.room and b.StuffDef and b.StuffDef.Name=="Item_LingCrystalBlock"
  and not b.IsWorking and not b.IsRent and not b.IsArt and not b.Bag and number(b.WorkerCount)==0
  and (not b.Owners or count(b.Owners)==0) and not item(s,k) and not s.a:CheckArea(k,"Storage")
  and not s.a:CheckArea(d,"Storage") and not s.a:CheckArea(d,"Room") and floor(s,d) and not item(s,d)) then return end
 local id=number(b.ID)
 if not roomContains(s.room,id) or not b.SetPostion then return end
 -- Full native move only. SetPostionOnly does not maintain spatial indices.
 s.pending={vase=true,id=id,n=1,old=k,key=d,name=b.def.Name,wait=0}
 b:SetPostion(d,false,true,false,true)
end
-- Loose objects can be deliberately placed around cultivation formations.
-- Leave those, the stockroom, gate and tribulation tower reserve untouched.
local function protected(k)
 local p=X.GridMgr.Inst:Key2P(k)
 local x,y=number(p[0]),number(p[1])
 return (x>=123 and x<=129 and y>=60 and y<=66)
  or (x>=101 and x<=115 and y>=68 and y<=82)
  or (x>=85 and x<=105 and y>=129 and y<=149)
  or (x>=91 and x<=100 and y>=50 and y<=74)
  or (x>=45 and x<=145 and y>=103 and y<=115 and (x-45)%22<=12)
end
local function available(s,a,name)
 if not a or not a.IsValid or a.map~=s.m or a.AtG~=true or a.def.Name~=name then return false end
 local k=number(a.Key)
 if not here(a,s,k) or a.Actable~=true or a.InDark~=false or not unlocked(a) or a.IsPlayerThing~=true
  or a.IsFaBao or a.IsMiBao or a.IsGodFabao or a.IsFabaoEmbryo or a.IsEsoterica or a.IsArt or a.IsRent
  or a.FengshuiActive or a.FengshuiItem or a.IsHelianitem or a.IsInRemote or a.IsRPGObject
  or a.IsSelected or (a.TaskFlag and number(a.TaskFlag)>0)
  or number(a.EquipByWho)>0 or number(a.Bind2Npc)>0 or number(a.InWhoseBag)>0 or number(a.InWhoseHand)>0
  or number(a.IsLockInBag)>0 or number(a.Count)<1 or number(a.FreeCount)~=number(a.Count)
  or protected(k) or s.used[number(a.ID)] or not same(item(s,k),number(a.ID)) then return false end
 return not at(s,k,"Building") and plain(s,k)
end
local function source(s,names,ix,forDisplay)
 for j=0,#names-1 do
  local name="Item_"..names[(ix+j-1)%#names+1]
  local list=X.ThingMgr.Instance:GetThingList(X.g_emThingType.Item,name)
  if list then for i=0,math.min(count(list),128)-1 do
   local a=list[i]
   if available(s,a,name) and (not forDisplay or number(a.Count)>1 or a.IsNormalWeapon==true) then
    local old=s.a:CheckArea(number(a.Key),"Storage")
    if (not old and not a.SpaceThing) or (old and a.SpaceThing and a.SpaceThing.ParentArea==old
      and unlocked(a.SpaceThing) and same(a.SpaceThing.CurThing,number(a.ID))) then return a end
   end
  end end
 end
end
local function cargo(s,group,ix)
 local k=key(group[3],group[4]+ix-1)
 local old=item(s,k)
 if old then
  for _,id in ipairs(group[5]) do
   if here(old,s,k) and old.def.Name=="Item_"..id then s.stock=s.stock+1 return end
  end
  return
 end
 if not floor(s,k) or s.a:CheckArea(k,"Storage") then return end
 local a=source(s,group[5],ix,false)
 if not a or not a.SetPostion then return end
 local id=number(a.ID)
 s.pending={id=id,n=number(a.Count),old=number(a.Key),space=a.SpaceThing,key=k,name=a.def.Name,wait=0}
 s.used[id]=true
 a:SetPostion(k,false,true,false,true)
end
local function verify(s)
 local p=s.pending
 if not p then return true end
 p.wait=p.wait+1
 local a=X.ThingMgr.Instance:FindThingByID(p.id)
 local b,old
 if p.vase then b=proper(s,p.key,p.name) old=at(s,p.old,"Building")
 else b=item(s,p.key) old=item(s,p.old) end
 if here(a,s,p.key) and same(a,p.id) and same(b,p.id) and not same(old,p.id)
  and a.def.Name==p.name and number(a.Count)==p.n and (not p.vase or (not a.AtRoom and not roomContains(s.room,p.id)))
  and (not p.space or (not same(p.space.CurThing,p.id) and a.SpaceThing~=p.space)) then
  if p.vase then s.vases=s.vases+1 else s.stock=s.stock+1 end
  s.pending=nil
  return true
 end
 assert(p.wait<6)
 return false
end
local function cells(g) return g[3]==126 and 2 or 4 end
local function area(s,g)
 -- Never modify an existing user filter. Register a new category only around
 -- sorted stock, and require positive and negative native filter readbacks.
 local keys,good,bad={}
 for _,other in ipairs(groups) do
  for j=1,cells(other) do
   local k=key(other[3],other[4]+j-1)
   local a=item(s,k)
   local known=false
   if a and here(a,s,k) then
    for _,id in ipairs(other[5]) do if a.def.Name=="Item_"..id then known=true break end end
   end
   if g==other then
    if s.a:CheckArea(k,"Storage") or not floor(s,k) or (a and not known) then return end
    keys[#keys+1]=k
    if known then good=a end
   elseif known then bad=a end
  end
 end
 if not (good and bad and s.a.CreateArea and s.a.RemoveArea and X.g_emItemLable) then return end
 local enums={}
 for label in labels:gmatch("%S+") do
  if label~=g[1] then
   local ok,v=pcall(function()return X.g_emItemLable[label]end)
   if not ok or v==nil then return end
   enums[#enums+1]=v
  end
 end
 local zone=s.a:CreateArea("Storage",keys[1],s.m)
 if not zone then return end
 -- A merged area is never ours to edit or undo.
 if zone.map~=s.m or count(zone.m_lisGrids)~=1 or not zone:GridInArea(keys[1]) or
  s.a:CheckArea(keys[1],"Storage")~=zone then error("area identity") end
 local ok=pcall(function()
  local list=zone.ExcludeItemLables
  assert(list and count(list)==0)
  for _,v in ipairs(enums) do list:Add(v) end
  zone:UpdateStorageCharValue()
  assert(zone:CheckItemVaild(good)==true and zone:CheckItemVaild(bad)==false)
  zone:ChangeName("太和·"..g[2])
  for i=2,#keys do
   assert(not s.a:CheckArea(keys[i],"Storage"))
   zone:AddGrid(keys[i])
   assert(s.a:CheckArea(keys[i],"Storage")==zone and zone:GridInArea(keys[i]))
  end
  assert(count(zone.m_lisGrids)==#keys)
 end)
 if ok then s.zones=s.zones+1
 else
  s.a:RemoveArea(zone)
  assert(not s.a:CheckArea(keys[1],"Storage"))
 end
end
local function shelf(s,x,y,items,ix)
 local k=key(x,y)
 local b=proper(s,k,"Building_ItemShelf")
 if not b or not unlocked(b) or b:CanWork()~=true then return end
 local bag=b.Bag
 if not bag or count(bag.m_lisItems)~=0 or count(bag.m_lisGetingList)~=0 then return end
 local a=source(s,items,ix,true)
 if not a then return end
 local id=number(a.ID)
 s.used[id]=true
 s.dispatch=true
 bag:AddBegItem(a,1,"PutCarry")
 assert(count(bag.m_lisItems)>0 or count(bag.m_lisGetingList)>0)
 s.dispatch=nil
 s.sent=s.sent+1
end
local function build()
 local s={m=assert(world()),a=assert(X.AreaMgr.Instance),used={},steps={},i=0,stock=0,vases=0,sent=0,zones=0,missing=0}
 local function add(fn,...)
  local params={...}
  s.steps[#s.steps+1]=function() return fn(s,(table.unpack or unpack)(params)) end
 end
 s.room=chamber(s)
 if s.room then
  for _,x in ipairs({124,128}) do for y=61,62 do add(vase,x,y) end end
  for _,g in ipairs(groups) do for ix=1,cells(g) do add(cargo,g,ix) end end
  for _,g in ipairs(groups) do add(area,g) end
  s.storageEnd=#s.steps
 end
 for y=1,4 do for x=1,6 do add(shelf,135+2*x,97-3*y,display[y],x) end end
 for _,x in ipairs({42,142}) do
  for i=1,8 do add(shelf,x+2*((i-1)%4),i<=4 and 74 or 71,x==42 and {"SilverBlock","SilverRock"} or {"CopperBlock","CopperRock"},i) end
 end
 return s
end
local function report(s)
 return (s.room and ("貨格"..s.stock.."/12 移瓶"..s.vases.." 新分區"..s.zones) or "18庫未核")
  .." 上台派單"..s.sent..(s.missing>0 and (" 未核"..s.missing) or "")
end
local session
function M:Stop65() session=nil return "分倉已停，已派搬運仍有效。" end
function M:Preview65()
 return "18庫四瓶移牆外，木磚布錠12格，空白分區試設分類。寒暑及萬寶空台按餘貨派搬運。"
end
function M:Begin65()
 if session then return "分倉中" end
 local ok,s=pcall(build)
 if not ok then return "分倉介面或地圖未核" end
 session=s
 return "開始分倉"
end
function M:Tick65()
 local s=session
 if not s then return true,"分倉未啟動" end
 local ok,done=pcall(function()
  assert(world()==s.m and X.AreaMgr.Instance==s.a)
  if not verify(s) then return false end
  s.i=s.i+1
  local step=s.steps[s.i]
  if not step then return true end
  if s.storageEnd and s.i<=s.storageEnd then assert(chamber(s)==s.room) end
  local pass=pcall(step)
  if not pass then
   if s.pending or s.dispatch or (s.storageEnd and s.i>16 and s.i<=s.storageEnd) then error("unverified") end
   s.missing=s.missing+1
  end
  return false
 end)
 if not ok then session=nil return true,report(s).."，狀態未核，已停。請核對，勿重按。" end
 if done then session=nil end
 return done,report(s)
end
