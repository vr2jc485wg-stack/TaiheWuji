-- Read-only 63 workshop inspection. The local view is built separately from
-- the numeric transport, without changing the player's workshop selection.
local M=GameMain:NewMod("TWJ_Shop62")
local X=CS.XiaWorld
local kinds={
 {"HandWorkTable","手工桌"},{"StoneMaker","石匠台"},{"MedicineTable","製藥桌"},{"Kitchen","廚房"},
 {"WorkPlace","手工點"},{"MaterialWorkPlace","加工台"},{"Furnace","熔爐"},
 {"WeaponMaker","鍛造台"},{"TailorTable","裁縫台"},{"TextileTable","織布台"},{"MillStone","石磨"}
}
local states={"就緒","未運作","非本門或未核","尚建造","未讀生產組件","未讀配方或隊列","未核位置或介面"}
-- Version 63 compatibility catalogue. Keep codes 1..48 stable. No recipe
-- number, player text, object ID or unrecognised name becomes a product code.
local catalogue={
 {"Item_RoughWoodBlock","木料"}, -- 1
 {"Item_HardWoodBlock","金絲木料","金丝木料"}, -- 2
 {"Item_LingWoodBlock","靈木料","灵木料"}, -- 3
 {"Item_ParasolWoodBlock","梧桐木料"}, -- 4
 {"Item_BrownRockBlock","棕石磚","棕石砖"}, -- 5
 {"Item_GrayRockBlock","灰石磚","灰石砖"}, -- 6
 {"Item_MarbleBlock","大理石磚","大理石砖"}, -- 7
 {"Item_JadeBlock","玉石磚","玉石砖"}, -- 8
 {"Item_LingStoneBlock","靈石磚","灵石砖"}, -- 9
 {"Item_LingCrystalBlock","靈晶磚","灵晶砖"}, -- 10
 {"Item_SkyStoneBlock","天柱石磚","天柱石砖"}, -- 11
 {"Item_IronBlock","鐵錠","铁锭"}, -- 12
 {"Item_DarksteelBlock","玄鐵錠","玄铁锭"}, -- 13
 {"Item_StarEssenceBlock","星髓錠","星髓锭"}, -- 14
 {"Item_CopperBlock","火銅錠","火铜锭"}, -- 15
 {"Item_SilverBlock","寒晶錠","寒晶锭"}, -- 16
 {"Item_CopperBlock1","火精錠","火精锭"}, -- 17
 {"Item_SilverBlock1","寒精錠","寒精锭"}, -- 18
 {"Item_CottonCloth","花布"}, -- 19
 {"Item_WhiteCloth","白布"}, -- 20
 {"Item_BlackCloth","黑布"}, -- 21
 {"Item_PurpleCloth","紫布"}, -- 22
 {"Item_RedCloth","紅布","红布"}, -- 23
 {"Item_YellowCloth","黃布","黄布"}, -- 24
 {"Item_Flour","麵粉","面粉"}, -- 25
 {"Item_Cake","麵餅","面饼"}, -- 26
 {"Item_Jerky","肉乾","肉干"}, -- 27
 {"Item_HomeFood","家常菜"}, -- 28
 {"Item_DeliciousFood","佳餚","佳肴"}, -- 29
 {"Item_DelicacyFood","珍饈美食","珍馐美食"}, -- 30
 {"Item_Hemostatics","金瘡藥","金疮药"}, -- 31
 {"Item_Plaster","接骨膏"}, -- 32
 {"Item_Anodyne","止痛散"}, -- 33
 {"Item_SmallCycle","小還丹","小还丹"}, -- 34
 {"Item_StoneEssenceDrug","石髓散"}, -- 35
 {"Item_BasePracticeDrug","築基丹"}, -- 36
 {"Item_SummerClothes","薄衣衫"}, -- 37
 {"Item_SilkClothes","清涼衣衫","清凉衣衫"}, -- 38
 {"Item_PracticeClothes","修行衣衫"}, -- 39
 {"Item_FormalClothes","休閒衣衫","休闲衣衫"}, -- 40
 {"Item_WinterClothes","厚製衣衫","厚制衣衫"}, -- 41
 {"Item_SpellPaper","符紙"}, -- 42
 {"Item_SpellPaperLv2","靈血符"}, -- 43
 {"Item_SpellPaperLv3","神珀符"}, -- 44
 {"Item_Dan_Restore","歸源散"}, -- 45
 {"Item_Dan_CalmDown","清心丹"}, -- 46
 {"Item_Dan_DredgeQi","理氣丹"}, -- 47
 {"Item_Dan_SanHuaHuangJing","三花黃精丸","三花黄精丸"}, -- 48
 {"Item_WinterTrousers","厚製下裳","厚制下裳"}, -- 49
 {"Item_SummerTrousers","薄下裳"}, -- 50
 {"Item_SilkTrousers","清涼下裳","清凉下裳"}, -- 51
 {"Item_PracticeTrousers","修行下裳"}, -- 52
 {"Item_FormalTrousers","休閒下裳","休闲下裳"}, -- 53
 {"Item_Cape_Nomal1","火紋披風","火纹披风"}, -- 54
 {"Item_Cape_Nomal2","雲紋披風","云纹披风"}, -- 55
 {"Item_Cape_Nomal3","幽紋披風","幽纹披风"}, -- 56
 {"Item_Cape_Nomal4","明紋披風","明纹披风"}, -- 57
 {"Item_Cape_Sp2","天火燼滅","天火烬灭"}, -- 58
 {"Item_Cape_Sp3","寒雲蕩雪","寒云荡雪"}, -- 59
 {"Item_Cape_Sp8","幽蚩化影"}, -- 60
 {"Item_Cape_Sp9","明羽含光"}, -- 61
 {"Item_WeaponWoodBow","木弓"}, -- 62
 {"Item_Other_PuppetTest","傀儡"}, -- 63
 {"Item_Umbrella","傘","伞"}, -- 64
 {"Item_Dice","骰子"}, -- 65
 {"Item_SmallBell","鈴鐺","铃铛"}, -- 66
 {"Item_Bracelet","手鐲","手镯"}, -- 67
 {"Item_Handkerchief","手帕"}, -- 68
 {"Item_PerfumeBag","香囊"}, -- 69
 {"Item_SysAxe","伐木斧"}, -- 70
 {"Item_SysPickaxe","礦鎬","矿镐"}, -- 71
 {"Item_SysSickle","農具","农具"}, -- 72
 {"Item_SysAcupuncture","針灸","针灸"}, -- 73
 {"Item_WoodLeftover","木角料"}, -- 74
 {"Item_HardWoodLeftover","金絲木角料","金丝木角料"}, -- 75
 {"Item_ParasolWoodLeftover","梧桐木角料"}, -- 76
 {"Item_LingWoodLeftover","靈木角料","灵木角料"}, -- 77
 {"Item_BrownRockLeftover","棕石角料"}, -- 78
 {"Item_GrayRockLeftover","灰石角料"}, -- 79
 {"Item_MarbleLeftover","大理石角料"}, -- 80
 {"Item_JadeLeftover","玉石角料"}, -- 81
 {"Item_SkyStoneLeftover","天柱石角料"}, -- 82
 {"Item_LingStoneLeftover","靈石角料","灵石角料"}, -- 83
 {"Item_LingCrystalLeftover","靈晶角料","灵晶角料"}, -- 84
 {"Item_IronRockLeftover","鐵礦角料","铁矿角料"}, -- 85
 {"Item_CopperRockLeftover","火銅角料","火铜角料"}, -- 86
 {"Item_SilverRockLeftover","寒晶角料"}, -- 87
 {"Item_DarksteelRockLeftover","玄鐵角料","玄铁角料"}, -- 88
 {"Item_StarEssenceLeftover","星髓角料"}, -- 89
 {"Item_FishStick","魚竿","鱼竿"}, -- 90
 {"Item_BambooLeftover","竹角料"}, -- 91
 {"Item_PreservedFruit","李氏龍涎果脯","李氏龙涎果脯"}, -- 92
 {"Item_Sys_RanSeYu","染色玉"}, -- 93
 {"Item_SilverGrit","寒晶沙"}, -- 94
 {"Item_CopperGrit","火銅砂","火铜砂"}, -- 95
 {"Item_Laxative","通瀉散","通泻散"}, -- 96
 {"Item_WuDang_HuangJingFen","黃精粉","黄精粉"}, -- 97
 {"Item_DeepBlueCloth","靛藍布","靛蓝布"}, -- 98
 {"Item_BlueCloth","藍布","蓝布"}, -- 99
 {"SP_Bow1","捕獸弓","捕兽弓"}, -- 100
 {"Item_WeaponBow","弓"}, -- 101
 {"Item_WeaponKnife","刀"}, -- 102
 {"Item_WeaponLance","長槍","长枪"}, -- 103
 {"Item_WeaponSword","劍","剑"}, -- 104
 {"Item_WeaponHalbert","錘","锤"}, -- 105
 {"Item_WeaponAxeRing","環","环"}, -- 106
 {"Item_Wood","原木"}, -- 107
 {"Item_HardWood","金絲靈木","金丝灵木"}, -- 108
 {"Item_ParasolWood","梧桐神木"}, -- 109
 {"Item_LingWood","靈木","灵木"}, -- 110
 {"Item_BrownRock","棕石"}, -- 111
 {"Item_GrayRock","灰石"}, -- 112
 {"Item_Marble","大理石"}, -- 113
 {"Item_Jade","玉石"}, -- 114
 {"Item_SkyStone","天柱石"}, -- 115
 {"Item_LingStone","靈石","灵石"}, -- 116
 {"Item_LingCrystal","靈晶","灵晶"}, -- 117
 {"Item_IronRock","鐵礦石","铁矿石"}, -- 118
 {"Item_CopperRock","火銅礦石","火铜矿石"}, -- 119
 {"Item_SilverRock","寒晶礦石","寒晶矿石"}, -- 120
 {"Item_DarksteelRock","玄鐵礦石","玄铁矿石"}, -- 121
 {"Item_StarEssence","星髓"}, -- 122
 {"Item_Bamboo","竹竿"}, -- 123
 {"Item_Water","水"}, -- 124
 {"Item_Fruit","龍涎果","龙涎果"}, -- 125
 {"Item_Healroot","藥草","药草"}, -- 126
 {"Item_Ginkgo","銀杏果","银杏果"}, -- 127
 {"Item_StoneEssence","石髓"}, -- 128
 {"Item_WuDang_HuangJing","黃精","黄精"}, -- 129
 {"Item_Wheat","小麥","小麦"}, -- 130
 {"Item_Mint","清心草"}, -- 131
 {"Item_JadeEssence","玉髓"}, -- 132
 {"Item_MonsterBlood","妖靈血","妖灵血"}, -- 133
 {"Item_Cinnabar","朱砂"}, -- 134
 {"Item_BossFeng_TouYu","凶鳳的燼滅羽","凶凤的烬灭羽"}, -- 135
 {"Item_BossLong_NiLin","蛟龍的逆鱗","蛟龙的逆鳞"}, -- 136
 {"Item_BossZhuLong_HeiLin","漆黑的大鱗","漆黑的大鳞"}, -- 137
 {"Item_BossZhuLong_BaiLin","潔白的大鱗","洁白的大鳞"}, -- 138
 {"Item_BossZhuLong_LongYu","混沌的龍玉","混沌的龙玉"}, -- 139
 {"Item_Cotton","棉花"}, -- 140
 {"Item_BoarLeather","野豬皮","野猪皮"}, -- 141
 {"Item_RabbitLeather","兔皮"}, -- 142
 {"Item_BearLeather","熊皮"}, -- 143
 {"Item_WolfLeather","狼皮"}, -- 144
 {"Item_FeiLeather","蜚之皮"}, -- 145
 {"Item_LuShuLeather","鹿蜀之皮"}, -- 146
 {"Item_CattleLeather","牛皮"}, -- 147
 {"Item_TigerLeather","虎皮"}, -- 148
 {"Item_YaoLeather","妖化的獸皮","妖化的兽皮"}, -- 149
}
local categories={
 [9001]="布料",
 [9002]="皮革",
 [9003]="布料或皮革",
 [9004]="木料",
 [9005]="石磚",
 [9006]="金屬錠",
 [9007]="木料、石磚或金屬錠",
 [9008]="木石金屬或其加工料",
 [9009]="肉類",
 [9010]="食材",
 [9011]="肉類或食材",
 [9099]="待選主材",
}
local code,alias={},{}
for i,p in ipairs(catalogue) do
 code[p[1]]=i
 for j=2,#p do alias[p[j]]=i end
end
-- "弓" is used by two products. Display alone cannot distinguish them.
alias["弓"]=nil
for k,v in pairs({["厚衣"]=41,["厚制长裤"]=49,["薄衣"]=37,["薄裤"]=50,["丝绸衣衫"]=38,
 ["丝绸长裤"]=51,["礼制衣衫"]=40,["礼制下裳"]=53,["寒晶砂"]=94}) do alias[k]=v end
local ops={WORKSHOP="工坊",RECIPES="配方",QUEUE="隊列",SOURCES="識別來源",MATERIALS="每批用料"}
local function safe(f,...)
 local ok,v=pcall(f,...)
 if ok then return v end
 return nil
end
local function field(o,k) return o[k] end
local function get(o,k)
 if o==nil then return nil end
 return safe(field,o,k)
end
local function int(x)
 if x==nil or (type(x)=="string" and (#x>10 or not x:match("^%d+$"))) then return end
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
 local name=get(rec,"name") or get(rec,"Name")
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
local sources={[0]="表外","定義","鍵名","顯示名","衝突","無名"}
local function itemName(id)
 return categories[id] or (catalogue[id] and catalogue[id][2]) or "未核"
end
local function definition(rec) return get(rec,"thingDef") or get(rec,"ThingDef") end
local function identify(rec)
 local def=definition(rec)
 local key=validKey(rec)
 local name=type(def)=="string" and def or get(def,"Name")
 local label=get(def,"ThingName") or get(rec,"Display")
 local main=code[name]
 local fromKey=code[key]
 local fromLabel=alias[label] or alias[key]
 -- A modded definition must not impersonate an original just by sharing its
 -- label. A known, conflicting definition/key is not a usable match either.
 if name~=nil and name~="" and not main then return nil,0 end
 if (main and fromKey and main~=fromKey) or
    ((main or fromKey) and fromLabel and (main or fromKey)~=fromLabel) or
    (alias[label] and alias[key] and alias[label]~=alias[key]) then return nil,4 end
 if main then return main,1 end
 if fromKey then return fromKey,2 end
 if fromLabel then return fromLabel,3 end
 if not label and not key then return nil,5 end
 return nil,0
end
local function materialGroup(list)
 local n=count(list) or safe(int,get(list,"Length"))
 if not n or n>12 then return 9099 end
 local flags={}
 for i=0,n-1 do
  local v=get(list,i)
  local k=type(v)=="string" and v or get(v,"name") or get(v,"Name")
  if type(k)~="string" or #k>24 or not k:match("^[A-Za-z]+$") then return 9099 end
  flags[#flags+1]=k
 end
 table.sort(flags)
 return ({
  Cloth=9001,Leather=9002,["Cloth/Leather"]=9003,
  WoodBlock=9004,RockBlock=9005,MetalBlock=9006,
  ["MetalBlock/RockBlock/WoodBlock"]=9007,
  ["Metal/MetalBlock/Rock/RockBlock/Wood/WoodBlock"]=9008,
  Meat=9009,Ingredient=9010,["Ingredient/Meat"]=9011
 })[table.concat(flags,"/")] or 9099
end
local function stock(warehouse,id)
 return int(warehouse:GetItemCount(catalogue[id][1]))
end
local function positive(v)
 local n=safe(int,v)
 if n and n>0 then return n end
end
local function costs(rec,qty,warehouse)
 local make=get(get(definition(rec),"Item"),"BeMade")
 if not make then return {},2 end
 local rows,seen={},{}
 local partial,short=false,false
 local function add(id,n)
  if not n or not id or id>=9000 then partial=true end
  local r=seen[id]
  if r then
   if n and r[3]~="x" then r[3]=positive(r[3]+n) or "x" else r[3]="x" end
  elseif #rows<12 then
   r={#rows+1,id or "x",n or "x","x","x"}
   rows[#rows+1]=r
   if id then seen[id]=r end
  else partial=true end
 end
 -- A group denotes ONE cost with alternatives. Never add cloth and leather
 -- together, nor use aggregate stock to claim a usable material was chosen.
 local main=safe(int,get(make,"CostStuffCount"))
 if main and main>0 then add(materialGroup(get(make,"StuffCategories")),main)
 elseif main==nil then partial=true end
 local items=get(make,"CostItems")
 local n=count(items)
 if not n or n>12 then partial=true end
 for i=0,math.min(n or 0,12)-1 do
  local v=get(items,i)
  local id=code[get(v,"name") or get(v,"Name")]
  local amount=get(v,"rcount")
  if amount==nil then amount=get(v,"count") end
  -- Tagged or quality-filtered costs may not be fulfilled from raw stock.
  local tag=get(v,"tag")
  if (tag and tag~="" and tag~=0) or positive(get(v,"minlevel")) or positive(get(v,"maxlevel")) then
   partial=true
  end
  add(id,positive(amount))
 end
 if #rows==0 or count(items)~=n then partial=true end
 for _,r in ipairs(rows) do
  if r[3]~="x" then r[4]=positive(r[3]*qty) or "x" end
  if warehouse then
   if catalogue[r[2]] then r[5]=safe(stock,warehouse,r[2]) or "x" end
   if r[4]=="x" or r[5]=="x" then partial=true
   elseif r[4]>r[5] then short=true end
  end
 end
 return rows,partial and 2 or short and 1 or 0
end
local function materialLine(rows)
 if #rows==0 then return "用料未核" end
 local r=rows[1]
 return itemName(r[2]).."×"..r[3]..(#rows>1 and (" 另"..(#rows-1).."項") or "")
end
local reason={[0]="帳面足","倉庫不足","材料或識別待核","未讀到配方","範圍不符","工坊未就緒","資料已變"}
local function valid(n,max) return type(n)=="number" and n>=1 and n<=max and n%1==0 end
local function preview(slot,index,qty,status,kind,product,source,queue,rows)
 rows=rows or {}
 local h={slot,index,qty,status,kind or "x",product or "x",source or "x",queue or "x",#rows}
 local lines={"只預覽，未下單 · "..reason[status],
              "工坊"..slot.." 配方"..index.." "..itemName(product).." ×"..qty.."批",
              "隊列"..h[8].."　材料總需 / 倉庫"}
 for i=1,math.min(3,#rows) do
  local r=rows[i]
  lines[#lines+1]=itemName(r[2]).." "..r[4].." / "..r[5]
 end
 if #rows>3 then lines[#lines+1]="另有 "..(#rows-3).." 項" end
 return {head=h,rows=rows,text=table.concat(lines,"\n")}
end
local function plan(slot,index,qty)
 local map=assert(current())
 local r=stationList(map,{partial=0})[slot]
 if not r then return preview(slot,index,qty,3) end
 if safe(inspect,map,r)~=1 then return preview(slot,index,qty,5,r.kind) end
 if index>r.n or r.n>2048 or r.q>2048 then return preview(slot,index,qty,3,r.kind) end
 local rec=get(r.menu,index-1)
 if rec==nil then return preview(slot,index,qty,3,r.kind,nil,nil,r.q) end
 local key=validKey(rec)
 local product,source=identify(rec)
 local dict=buildIndex(r,{remaining=2048})
 local warehouse=get(get(X.World,"Instance"),"Warehouse")
 local rows,status=costs(rec,qty,warehouse)
 if not product or source==3 or not warehouse or not dict or dict[key]~=index then status=2 end
 local oldMenuCount,oldQueueCount=r.n,r.q
 if map~=current() or safe(inspect,map,r)~=1 or r.n~=oldMenuCount or r.q~=oldQueueCount then
  return preview(slot,index,qty,6)
 end
 local now=get(r.menu,index-1)
 local newId,newSource=identify(now)
 if key~=validKey(now) or product~=newId or source~=newSource or map~=current() then
  return preview(slot,index,qty,6)
 end
 -- Definitions can be replaced without changing the product or list length.
 -- Refresh only the requirements, not the warehouse snapshot.
 local after=costs(now,qty)
 if #after~=#rows then return preview(slot,index,qty,6) end
 for i,t in ipairs(after) do
  if rows[i][2]~=t[2] or rows[i][3]~=t[3] then return preview(slot,index,qty,6) end
 end
 return preview(slot,index,qty,status,r.kind,product,source,r.q,rows)
end
function M:Plan(slot,index,qty)
 if not valid(slot,24) or not valid(index,2048) or not valid(qty,20) then
  return preview(valid(slot,24) and slot or "x",valid(index,2048) and index or "x",
                 valid(qty,20) and qty or "x",4)
 end
 return safe(plan,slot,index,qty) or preview(slot,index,qty,3)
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
  local product,source=identify(recipe)
  local bySource=mode=="SOURCES"
  if not product or not index or source==3 then out.partial=1 end
  out.rows[#out.rows+1]={slot,r.kind,idx,(index or bySource) and product or "x",bySource and source or index or "x"}
  if lines then
   local name=clean(get(definition(recipe),"ThingName")) or clean(validKey(recipe)) or itemName(product)
   local mark=queue and ("單"..idx.." 方"..(index or "?")) or ("方"..idx)
   if mode=="MATERIALS" then
    local rows,status=costs(recipe,1)
    if status==2 then out.partial=1 end
    local label=product and itemName(product) or name
    lines[#lines+1]=slot.."-"..idx.." "..label.." "..materialLine(rows)
   elseif bySource then
    lines[#lines+1]=slot.."-"..idx.." "..name.." "..sources[source].." "..(product or "x")
   else
    lines[#lines+1]=slot.." "..kinds[r.kind][2].." "..mark.." "..name
   end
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
 if mode=="MATERIALS" then return invalid() end -- local-only view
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
