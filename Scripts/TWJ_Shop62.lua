-- Read-only 62 workshop inspection. The local view is built separately from
-- the numeric transport, without changing the player's workshop selection.
local M=GameMain:NewMod("TWJ_Shop62")
local X=CS.XiaWorld
local kinds={
 {"HandWorkTable","手工桌"},{"StoneMaker","石匠台"},{"MedicineTable","製藥桌"},{"Kitchen","廚房"},
 {"WorkPlace","手工點"},{"MaterialWorkPlace","加工台"},{"Furnace","熔爐"},
 {"WeaponMaker","鍛造台"},{"TailorTable","裁縫台"},{"TextileTable","織布台"},{"MillStone","石磨"}
}
local states={"就緒","未運作","非本門或未核","尚建造","未讀生產組件","未讀配方或隊列","未核位置或介面"}
-- Fixed indices by item definition only. Unknown products stay x, including
-- renamed or modded items. Do not guess product identity from a display name.
local products={
 "RoughWoodBlock","HardWoodBlock","LingWoodBlock","ParasolWoodBlock","BrownRockBlock","GrayRockBlock",
 "MarbleBlock","JadeBlock","LingStoneBlock","LingCrystalBlock","SkyStoneBlock","IronBlock",
 "DarksteelBlock","StarEssenceBlock","CopperBlock","SilverBlock","CopperBlock1","SilverBlock1",
 "CottonCloth","WhiteCloth","BlackCloth","PurpleCloth","RedCloth","YellowCloth",
 "Flour","Cake","Jerky","HomeFood","DeliciousFood","DelicacyFood",
 "Hemostatics","Plaster","Anodyne","SmallCycle","StoneEssenceDrug","BasePracticeDrug",
 "SummerClothes","SilkClothes","PracticeClothes","FormalClothes","WinterClothes","SpellPaper",
 "SpellPaperLv2","SpellPaperLv3","Dan_Restore","Dan_CalmDown","Dan_DredgeQi","Dan_SanHuaHuangJing"
}
local code={}
for i,k in ipairs(products) do code["Item_"..k]=i end
local ops={WORKSHOP="工坊",RECIPES="配方",QUEUE="隊列"}
local function safe(f,...)
 local ok,v=pcall(f,...)
 if ok then return v end
 return nil
end
local function field(o,k) return o[k] end
local function get(o,k) return safe(field,o,k) end
local function int(x)
 local n=x+0
 if n>=0 and n<=2147483647 and n%1==0 then return math.floor(n) end
end
local function count(list) return safe(int,get(list,"Count")) end
local function current()
 if GameMain.IsLoading and GameMain:IsLoading() then return end
 return X.World.Instance.map
end
local function invalid() return {total=0,partial=1,rows={}} end
local function find(map,kind) return map.Things:FindBuildingForName(kinds[kind][1]) end
local function candidate(b,kind)
 if not b.IsValid or b.def.Name~=kinds[kind][1] then return end
 local id,key=int(b.ID),int(b.Key)
 if id and id>0 and key then return {id=id,key=key,kind=kind} end
end
local function stationList(map,out)
 local result,seen={},{}
 for kind=1,#kinds do
  local list=safe(find,map,kind)
  local n=count(list)
  if not n or n>48 then out.partial=1 end
  local batch={}
  for i=0,math.min(n or 0,48)-1 do
   local r=safe(candidate,get(list,i),kind)
   if r and not seen[r.id] then
    batch[#batch+1]=r
    seen[r.id]=r
   elseif not r or seen[r.id].key~=r.key or seen[r.id].kind~=r.kind then out.partial=1 end
  end
  table.sort(batch,function(a,b) return a.key<b.key end)
  for _,r in ipairs(batch) do
   if #result==24 then out.partial=1 return result end
   result[#result+1]=r
  end
 end
 return result
end
local function inspect(map,r)
 local b=map.Things:GetThingAtGrid(r.key,assert(X.g_emThingType.Building))
 if not b or not b.IsValid or int(b.ID)~=r.id or int(b.Key)~=r.key or b.def.Name~=kinds[r.kind][1] then return 7 end
 if b.IsPlayerThing~=true then return 3 end
 if b.BuildingState==nil then return 7 end
 if b.BuildingState~=assert(X.g_emBuildingState.Working) then return 2 end
 if get(b,"CheckCommandSingle") and b:CheckCommandSingle("Build",false) then return 4 end
 local pm=get(b,"ProduceMachine")
 if not pm then return 5 end
 r.menu=get(pm,"m_lisProduceMenu")
 r.queue=get(pm,"m_lisProduceList")
 r.n=count(r.menu)
 r.q=count(r.queue)
 if not r.n or not r.q then return 6 end
 return 1
end
local function validKey(rec)
 local name=get(rec,"name")
 if type(name)=="string" and #name>0 and #name<=192 then return name end
end
-- Resolve a queued recipe only when its key occurs exactly once in a fully
-- readable menu. The bounded lookup is shared across all rows in this scan.
local function buildIndex(r,budget)
 if not r.n or r.n>budget.remaining then return end
 budget.remaining=budget.remaining-r.n
 local dict={}
 for i=1,r.n do
  local key=validKey(get(r.menu,i-1))
  if not key then return end
  if dict[key]~=nil then dict[key]=false else dict[key]=i end
 end
 return dict
end
local function clean(s)
 if type(s)~="string" or #s==0 or #s>192 then return end
 s=s:gsub("[%c%[%]<>]","")
 if #s==0 then return end
 local n=0
 for start in s:gmatch("()[^\128-\191]") do
  n=n+1
  if n>10 then return s:sub(1,start-1).."…" end
 end
 return s
end
local function details(out,r,slot,mode,offset,limit,budget,lines)
 local queue=mode=="QUEUE"
 local n=r.n
 if queue then n=r.q end
 if not n then out.partial=1 return end
 local base=out.total
 if n+base>2048 then out.partial=1 end
 out.total=math.min(2048,n+base)
 local left=math.max(1,offset-base+1)
 local right=math.min(out.total,offset+limit)-base
 if left>right then return end
 local dict=queue and buildIndex(r,budget)
 for idx=left,right do
  local recipe,index
  if queue then
   local key=validKey(get(r.queue,idx-1))
   index=dict and key and dict[key]
   if index then
    recipe=get(r.menu,index-1)
    if validKey(recipe)~=key then recipe,index=nil,nil end
   end
  else
   recipe=get(r.menu,idx-1)
   if validKey(recipe) then index=idx end
  end
  local def=get(recipe,"thingDef")
  local product=index and code[get(def,"Name")]
  if not product or not index then out.partial=1 end
  out.rows[#out.rows+1]={slot,r.kind,idx,product or "x",index or "x"}
  if lines then
   local name=clean(get(def,"ThingName")) or clean(validKey(recipe)) or "未核"
   local mark=queue and ("單"..idx.." 方"..(index or "?")) or ("方"..idx)
   lines[#lines+1]=slot.." "..kinds[r.kind][2].." "..mark.." "..name
  end
 end
 if count(r.menu)~=r.n or (queue and count(r.queue)~=r.q) then error("changed") end
end
local function displayCount(v)
 if v and v<=2048 then return v end
 return "x"
end
local function scan(mode,offset,lines)
 if not ops[mode] or type(offset)~="number" or offset%64~=0 or offset<0 or offset>1984 or
    (mode=="WORKSHOP" and offset~=0) then return invalid() end
 local map=assert(current())
 local out={total=0,partial=0,rows={}}
 local stations=stationList(map,out)
 local budget={remaining=2048}
 for slot,r in ipairs(stations) do
  local status=safe(inspect,map,r) or 7
  local n,q=displayCount(r.n),displayCount(r.q)
  if status~=1 or n=="x" or q=="x" then out.partial=1 end
  if mode=="WORKSHOP" then
   out.total=slot
   out.rows[slot]={slot,r.kind,status,n,q}
   if lines then
    local counts=" 配方"..n.." 單"..q
    lines[slot]=slot.." "..kinds[r.kind][2].." "..states[status]..(status==1 and counts or status==6 and counts or "")
   end
  else
   details(out,r,slot,mode,offset,lines and 160 or 64,budget,lines)
  end
 end
 if map~=current() then error("changed") end
 return out
end
function M:Snapshot(mode,offset)
 return safe(scan,mode,offset or 0) or invalid()
end
local function view(mode,short)
 local lines={}
 local result=safe(scan,mode,0,lines)
 if not result or not ops[mode] then return "本圖未就緒，未取得工坊資料。" end
 if #lines==0 then return result.partial==1 and "工坊資料未能完整核實。" or ("本圖未見"..ops[mode].."。") end
 local total=math.min(short and 4 or 160,#lines)
 local label=ops[mode].." "..result.total..(result.partial==1 and "（部分未核）" or "")
 if result.total>total then label=label.." 僅列首"..total end
 local pages={}
 for i=1,total,4 do
  pages[#pages+1]=label.."\n"..table.concat(lines,"\n",i,math.min(i+3,total))
 end
 if short then return pages[1] end
 return pages
end
function M:Query(op) return view(op,false) end
function M:Summary() return view("WORKSHOP",true) end
