-- Local-only 0.9.63 advisor. No network, gameplay actions or persistent state.
local M=GameMain:NewMod("TWJ_Advisor63")
local X=CS.XiaWorld

local function mapNow()
 if GameMain.IsLoading and GameMain:IsLoading() then return nil end
 return X.World.Instance.map
end
local function num(v)
 if type(v)=="number" and v>=0 and v<=2147483647 and v%1==0 then return v end
end
local function count(v)
 return num(v) and tostring(v) or "?"
end
-- Numeric snapshots round to hundredths, including the stage percentage.
local function fixed(v)
 if type(v)~="number" or not num(math.abs(v)) then return "?" end
 return (("%.2f"):format(v/100):gsub("0+$",""):gsub("%.$",""))
end
local function value(v)
 return num(v) and fixed(v) or "?"
end
local function gap(v,cap)
 if num(v) and num(cap) and cap>0 and v<=cap then return cap-v end
end
local founders={"無極","無山","無天","無渡"}
local function label(row,role)
 return role.." "..(founders[row[1]] or ("位 "..row[1]))
end
local function immortal(d)
 local progress=num(d[17])
 local pct=progress and progress<=10000 and (fixed(progress).."%") or "未核"
 local dual=d[3]==13
 local lines={
  label(d,"仙修").."　"..(dual and "兩儀" or "法 "..count(d[3])).."　階 "..count(d[4]),
  "進度 "..pct.."　心境 "..fixed(d[10]),
  "靈氣 "..value(d[11]).."/"..value(d[12])}
 local missing=gap(d[11],d[12])
 if dual then
  lines[4]="陰道行 "..value(d[13]).."　陽道行 "..value(d[14])
  if not num(d[13]) then lines[5]="欲走純陽，先核對陰道行。"
  elseif d[13]>0 then lines[5]="陰道行已非零，先核對純陽目標。"
  else lines[5]="欲保純陽，學前先查是否加陰。" end
 else
  if not missing then lines[4]="先核對靈氣及上限。"
  elseif missing>0 then lines[4]="距離上限尚差 "..fixed(missing).."。"
  else lines[4]="靈氣已達顯示上限。" end
  if not num(d[3]) or not num(d[4]) then lines[5]="先查功法及當前階段。"
  elseif progress==10000 then lines[5]="進度顯示已滿，另查突破條件。"
  else lines[5]="請按功法核對修煉環境。" end
 end
 return table.concat(lines,"\n")
end
local function body(d,b)
 local left=gap(d[15],d[16])
 local lines={label(d,"體修").."　法 "..count(d[3]),
  "精元 "..value(d[15]).."/"..value(d[16])}
 -- Do not show an inventory against a mismatched or stale roster row.
 if not b or b[2]~=d[15] or b[3]~=d[16] then
  lines[3]="個人秘體及精華未核，請重查。"
 else
  lines[3]="秘體 "..count(b[4]).."　已讀部位 "..count(b[9]).."/"..count(b[8])
  local stock={}
  for i=13,18 do
   local n=num(b[i])
   stock[#stock+1]=n and n>9999 and "≥萬" or count(n)
  end
  lines[4]="金木水火土太虛 "..table.concat(stock,"/")
  if not left then lines[5]="先核對個人精元及上限。"
  elseif left>0 then lines[5]="距精元上限尚差 "..fixed(left).."。"
  elseif b[4]==0 then lines[5]="先確認要開啟的秘體。"
  elseif not num(b[9]) or b[9]~=b[8] then lines[5]="部位未讀齊，先查淬體頁。"
  else lines[5]="淬體前先查目標部位及詞條。" end
 end
 return table.concat(lines,"\n")
end

local function training()
 local people=GameMain:GetMod("TWJ_People59",true)
 local rows=people:Deep()
 local counts=people:Counts()
 if #rows==0 then
  return {counts.disciples==0 and "本圖未見弟子。" or "本圖名冊未核，請稍後重查。"}
 end
 assert(#rows<=40)
 local bodies,seen={},{}
 if counts.body~=0 then
  local ok,list=pcall(people.BodyDeep,people)
  if ok and type(list)=="table" and #list<=40 then
   for _,b in ipairs(list) do
    assert(num(b[1]) and b[1]>=1 and b[1]<=44 and not bodies[b[1]])
    bodies[b[1]]=b
   end
  end
 end
 local pages,qi,bp={},0,0
 local yin,unknownYin,below,unknownEnergy=0,0,0,0
 for _,d in ipairs(rows) do
  local slot=d[1]
  assert(num(slot) and slot>=1 and slot<=44 and not seen[slot])
  seen[slot]=true
  if d[2]==1 then
   qi=qi+1
   if not num(d[3]) then unknownYin=unknownYin+1
   elseif d[3]==13 then
    if not num(d[13]) then unknownYin=unknownYin+1
    elseif d[13]>0 then yin=yin+1 end
   end
   pages[#pages+1]=immortal(d)
  elseif d[2]==2 then
   bp=bp+1
   local left=gap(d[15],d[16])
   if not left then unknownEnergy=unknownEnergy+1
   elseif left>0 then below=below+1 end
   pages[#pages+1]=body(d,bodies[slot])
  end
 end
 if #pages<40 then
  local note="只列本圖名冊前 40 位。"
  if counts.disciples==#rows then
   note=(counts.immortal==qi and counts.body==bp) and "只列本圖仙修及體修。" or "部分身分未核，請查名冊。"
  end
  table.insert(pages,1,table.concat({
   "修行檢查　仙修 "..qi.."　體修 "..bp,
   note,"兩儀陰道行大於零 "..yin.."　未核 "..unknownYin,
   "體修精元未滿 "..below.."　未核 "..unknownEnergy,
   "精華分人計。進度不代表突破率。"},"\n"))
 elseif counts.disciples~=#rows then
  pages[1]="僅列前 40 位　"..pages[1]
 end
 return pages
end

-- SW-origin room positions plus door offsets in TWJ_Smart22.rooms.
-- The plan skips courtyard 43. A moved room may have no door at this key.
local doors={
 {1,33,47},{2,28,50},{3,29,100},{4,86,29},{5,25,26},{6,12,29},
 {7,95,103},{8,43,47},{9,10,87},{10,21,87},{11,32,87},{12,61,87},
 {13,93,55},{14,74,34},{15,46,35},{16,36,26},{17,76,29},{18,92,32},
 {19,92,40},{20,103,40},{21,43,55},{22,29,55},{23,23,35},{24,35,35},
 {25,11,43},{26,111,43},{27,14,48},{28,108,62},{29,79,55},{30,61,50},
 {31,32,111},{32,43,111},{33,40,100},{34,82,100},{35,79,111},{36,90,111},
 {37,17,69},{38,39,69},{39,61,69},{40,83,69},{41,105,69},{42,61,95},
 {44,43,87},{45,76,87},{46,87,87},{47,98,87},{48,109,87},{49,102,26}
}
local function doorAt(map,g,x,y)
 local k=assert(num(g:P2Key(x,y)+0))
 assert(g:KeyVaild(k))
 local b=map.Things:GetThingAtGrid(k,assert(X.g_emThingType.Building))
 if b==nil then return "未見" end
 assert(b.IsValid==true and b.def.Name)
 if b.Key+0~=k or b.def.Name~="Door" then return "原位不符" end
 if b.IsPlayerThing==false then return "非本門" end
 assert(b.IsPlayerThing==true)
 if assert(b.BuildingState)~=assert(X.g_emBuildingState.Working) then return "未就緒" end
 return "就緒"
end
local function doorScan(map,issues)
 local g=assert(X.GridMgr.Inst)
 local size=assert(num(g.Size+0))
 assert(size>=123 and g.GridCount+0==size*size)
 local off=math.floor((size-121)/2)-1
 local ready,unknown=0,0
 for _,p in ipairs(doors) do
  local x,y=p[2]+off,p[3]+off
  local ok,v=pcall(doorAt,map,g,x,y)
  if not ok then v="未核" unknown=unknown+1 end
  if v=="就緒" then ready=ready+1
  else issues[#issues+1]="院"..p[1].." ("..x..","..y..") "..v end
 end
 assert(g==X.GridMgr.Inst and size==g.Size+0)
 return ready,unknown
end

local sites={"42 北座","42 西座","42 中座","42 東座","42 南座","14 結丹座",
 "17 手工桌","17 石匠台","02 製藥桌","06 西廚","19 煉器","20 丹爐"}
local function buildingScan(issues,roofs)
 local rows=GameMain:GetMod("TWJ_Sect59",true):BuildingsDeep()
 assert(#rows==#sites)
 local sampled={}
 local ready,unknown,wood=0,0,0
 for i,r in ipairs(rows) do
  assert(r[1]==i)
  local state=({[0]="未見",[2]="未就緒",[3]="原位不符"})[r[2]]
  if r[2]==1 then
   if r[3]==0 then state="非本門"
   elseif r[3]~=1 then state="歸屬未核"
   else
    ready=ready+1
    if r[4]==0 then state="非室內"
    elseif r[4]~=1 then state="房間未核" end
   end
  elseif not state then state="未核" end
  if state then
   if state:find("未核",1,true) then unknown=unknown+1 end
   issues[#issues+1]=sites[i].." "..state
  end
  local yard=sites[i]:sub(1,2)
  if not sampled[yard] then
   sampled[yard]=true
   if r[5]==1 then wood=wood+1
   else
    local msg=({[0]="無設定",[2]="其他設定"})[r[5]] or "未核"
    roofs[#roofs+1]="院"..yard.." "..msg
   end
  end
 end
 return ready,unknown,wood
end
local function append(pages,header,issues)
 for i=1,#issues,4 do
  pages[#pages+1]=header.."\n"..table.concat(issues,"\n",i,math.min(#issues,i+3))
 end
end
local function construction(map)
 local ok,smart=pcall(GameMain.GetMod,GameMain,"TWJ_Smart22",true)
 if ok and smart and (smart.active or smart.repair42) then
  return {"營造或修復正在處理。\n請在仙宮營造⑤查看進度。\n完成後再檢查，勿重複施工。"}
 end
 local d,f,r={},{},{}
 local doorsOK,nd,ud=pcall(doorScan,map,d)
 local sitesOK,nf,uf,nr=pcall(buildingScan,f,r)
 if not doorsOK then nd,ud,d="?","?",{} end
 if not sitesOK then nf,uf,nr,f,r="?","?","?",{},{} end
 local pages={table.concat({"五行八卦原位抽查 · 本門就緒",
  "院門 "..nd.."/48　未核 "..ud,
  "設施 "..nf.."/12　含房間未核 "..uf,
  "西南角牆木頂設定 "..nr.."/7",
  "僅查原位，未驗收整院或全頂。"},"\n")}
 append(pages,"設施及房間待查",f)
 append(pages,"院門待查 · 先核對是否已移院",d)
 append(pages,"角牆屋頂 · 其他設定可能自訂",r)
 local hint
 if not sitesOK or not doorsOK then hint="部分讀數缺失，請重查地圖。"
 elseif #f+#r+#d>0 then hint="先核對原位、歸屬及自訂配置。"
 else hint="原位抽查相符，無需重複速建。" end
 pages[#pages+1]=hint.."\n如需施工，先另存副本。\n仙宮營造③預覽，⑤看結果。\n本檢查未拆建或改位。"
 return pages
end
function M:Query(op)
 local ok,pages=pcall(function()
  local current=assert(mapNow())
  local result
  if op=="TRAIN63" then result=training()
  elseif op=="BUILD63" then result=construction(current)
  else return {"不支援此查詢。"} end
  assert(current==mapNow())
  return result
 end)
 if ok then return pages end
 return {"本圖資料未能核實，請稍後再查。"}
end
