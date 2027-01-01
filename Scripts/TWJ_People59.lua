-- Local, current-map snapshots only. No writes to NPCs or network output.
local M=GameMain:NewMod("TWJ_People59")
local X=CS.XiaWorld
local ids={76018202,76018204,76018209,76018207}
local titles={"無極","無山","無天","無渡"}
local laws={
 Body_Gong_1="太古形意六合真體",Body_Gong_2="蠻極金身",Body_Gong_3="妖祖聖體",Body_Gong_5="敗滅邪體",
 Gong_1_Shui="太和十六洞天",Gong_2_Mu="己寅九沖多寶真解",Gong_3_Jin="七殺劍訣",
 Gong_4_None="玉清仙法",Gong_5_Tu="偷天訣",Gong_6_Huo="九轉金丹直指",
 Gong_7_Huo="太上忘情道",Gong_8_Jin="北斗洞心劫法",Gong_9_Mu="長生六道輪迴經",
 Gong_10_Huo="三陽三昧丙丁煉火訣",Gong_11_Tu="葵花煉神大法",
 Gong_12_None="太元五符雲籙",Gong_13_None="玄天真武兩儀妙道"
}
local function read(fn)
 local ok,v=pcall(fn)
 if ok then return v end
 return nil
end
local function number(v)
 if v==nil then return nil end
 local x=read(function() return v+0 end) or tonumber(tostring(v))
 if type(x)=="number" and x > -1e12 and x < 1e12 then return x end
 return nil
end
local function fmt(v)
 if not v then return "?" end
 if v~=0 and math.abs(v)<0.01 then return v>0 and "<0.01" or "-<0.01" end
 return (string.format("%.2f",v):gsub("0+$",""):gsub("%.$",""))
end
local function label(t)
 if type(t)~="string" then return nil end
 t=t:gsub("[%c<>%[%]]",""):gsub("^%s+",""):gsub("%s+$","")
 if t=="" then return nil end
 local k=0
 for first in t:gmatch("()[^\128-\191]") do
  k=k+1
  if k>8 then return t:sub(1,first-1).."…" end
 end
 return t
end
local function identity(n,id,founders,anonymous)
 if founders then
  for i=1,#ids do
   if read(function() return founders:Identifies(n,ids[i]) end)==true then
    if anonymous then return i end
    return i,titles[i]
   end
  end
 end
 if anonymous then return 5 end
 local name=label(read(function() return n:GetName() end)) or label(read(function() return n.Name end))
 return 5,name or ("#"..id)
end
local function classify(n,body)
 local p=read(function() return n.PropertyMgr.Practice end)
 local law=read(function() return p.Gong.Name end)
 local kind=read(function() return n.GongKind end)
 local isBody=body~=nil and kind==body
 local role="內門未分"
 if type(law)=="string" and law:match("^Body_Gong_") then
  if kind==nil or body==nil or isBody then role="體修" end
 elseif type(law)=="string" and law:match("^God_Gong_") then
  if not isBody then role="神修" end
 elseif type(law)=="string" and law:match("^Gong_") then
  if not isBody then role="仙修" end
 elseif isBody then role="體修" end
 return role,p,law
end
local function snapshot(n,player,body,founders,countsOnly)
 if not n or n.IsValid==nil or n.IsDeath==nil then return nil end
 if not n.IsValid or n.IsDeath then return nil,"skip" end
 if n.IsPlayerThing==nil or n.Camp==nil or n.IsVistor==nil then return nil end
 if n.IsPlayerThing~=true or n.Camp~=player or n.IsVistor~=false then return nil,"skip" end
 local id=number(n.ID)
 if not id or id<=0 or id%1~=0 then return nil end
 local role,p,law
 if n.IsDisciple==true then role,p,law=classify(n,body)
 elseif n.IsDisciple==false and n.IsWaiMen==true then role="外門"
 elseif n.IsDisciple==nil or n.IsWaiMen==nil then return nil
 else return nil,"skip" end
 if countsOnly==true then return {id=id,role=role,n=n} end
 local rank,name=identity(n,id,founders,countsOnly=="anonymous")
 return {id=id,name=name,rank=rank,role=role,law=law,p=p,n=n}
end
local function energyValues(n)
 local need=read(function() return n.Needs end)
 local key=read(function() return X.g_emNeedType.Practice end)
 if not need or key==nil then return nil,nil end
 local value=number(read(function() return need:GetNeedValue(key) end))
 local entry=read(function() return need:GetNeed(key) end) or read(function() return need.m_mapNeeds[key] end)
 local cap=number(read(function() return entry.MaxValue end))
 if cap and cap<=0 then cap=nil end
 if value and (value<0 or (cap and value>cap)) then value=nil end
 return value,cap
end
local function energy(n)
 local value,cap=energyValues(n)
 return fmt(value).."/"..fmt(cap)
end
-- Stage IDs are law-specific. Prefer the game's localized text, then
-- known mappings, then a literal stage number rather than guessing a realm.
local function stageLabel(p,law)
 local node=read(function() return p.CurStage end)
 local code=read(function() return node.Name end)
 local display=label(read(function() return node.DisplayName end))
 if display and display:find("[\228-\233][\128-\191][\128-\191]") then return display end
 if law=="Gong_13_None" then
  local known=({Stage2="太初",Stage3="太始"})[code]
  if known then return known end
 end
 local index=type(code)=="string" and code:match("^Stage(%d%d?%d?)$")
 return index and ("第"..index.."階段") or label(code) or "未核"
end
local function describe(r,cmd)
 if cmd=="DISCIPLES" then return r.name.."　"..r.role end
 local law=laws[r.law] or label(r.law) or "功法未讀"
 if cmd=="BODY_CHECK" then return r.name.."　"..law.."\n精元 "..energy(r.n) end
 local p=r.p
 local stage=stageLabel(p,r.law)
 if r.law=="Gong_13_None" then
  local yin=number(read(function() return p.YinDaoHang end))
  local yang=number(read(function() return p.YangDaoHang end))
  return r.name.." "..law.." "..stage.."\n陰道行 "..fmt(yin).."　陽道行 "..fmt(yang)
 end
 local v=number(read(function() return r.n.LingV end))
 local cap=number(read(function() return r.n.MaxLing end))
 return r.name.." "..law.." "..stage.."\n靈氣 "..fmt(v).."/"..fmt(cap)
end
local function collect(cmd,countsOnly)
 if GameMain.IsLoading and GameMain:IsLoading() then return nil,"讀檔中，名冊未確認。" end
 local map=assert(X.World.Instance.map)
 local a=assert(map.Things:GetPlayerActiveNpcs())
 local player=assert(X.Fight.g_emFightCamp.Player)
 local count=assert(number(a.Count))
 assert(count>=0 and count%1==0)
 local body=read(function() return X.g_emGongKind.Body end)
 local founders=countsOnly~=true and read(function() return GameMain:GetMod("TWJ_Founders",true) end)
 local rows,seen={},{}
 local partial=count>128
 for i=0,math.min(count,128)-1 do
  local ok,r,why=pcall(function()return snapshot(a[i],player,body,founders,countsOnly)end)
  if not ok or (not r and not why) then partial=true
  elseif r then
   if seen[r.id] then
    if seen[r.id]~=r.n then return nil,"本圖編號衝突，名冊未確認。" end
   else
    seen[r.id]=r.n
    if cmd=="DISCIPLES" or (cmd=="BODY_CHECK" and r.role=="體修")
     or (cmd=="CULTIVATION_CHECK" and r.role=="仙修") then
     rows[#rows+1]=r
    elseif r.role=="內門未分" then partial=true end
   end
  end
 end
 assert(map==X.World.Instance.map and count==number(a.Count))
 return rows,partial
end
local function counts()
 local rows,partial=collect("DISCIPLES",true)
 if not rows or partial then return {} end
 local c={disciples=#rows,body=0,immortal=0,outer=0}
 local unknown=false
 for _,r in ipairs(rows) do
  if r.role=="外門" then c.outer=c.outer+1
  elseif r.role=="體修" then c.body=c.body+1
  elseif r.role=="仙修" then c.immortal=c.immortal+1
  elseif r.role=="內門未分" then unknown=true end
 end
 if unknown then c.body=nil c.immortal=nil end
 return c
end
function M:Counts()
 return read(counts) or {}
end
-- Anonymous 61 snapshots. Only whitelisted numeric values and "x" leave here.
-- Slots 1..4 use the original founder checks. Other slots are relative to
-- this map's roster and can change if disciples join, leave or die.
local roles={["外門"]=0,["仙修"]=1,["體修"]=2,["神修"]=3,["內門未分"]=4}
local labels={[0]="外門","仙修","體修","神修","內門未分"}
local attributes={"Perception","Physique","Charisma","Intelligence","Luck"}
local essences={"Jin","Mu","Shui","Huo","Tu","TaiXu"}
local function ordered(a,b)
 if a.rank==b.rank then return a.id<b.id end
 return a.rank<b.rank
end
local function integer(v)
 local k=number(v)
 if k and k>=0 and k<=2147483647 and k%1==0 then return math.floor(k) end
 return "x"
end
local function fixed(v,signed)
 local k=number(v)
 if k and (signed or k>=0) then
  local a=math.floor(math.abs(k)*100+0.5)
  if a<=2147483647 then return k<0 and -a or a end
 end
 return "x"
end
local function field(obj,k)
 if obj then return read(function() return obj[k] end) end
end
local function size(obj)
 return integer(field(obj,"Count") or field(obj,"Length"))
end
local function fresh(slot)
 local row={slot}
 for i=2,18 do row[i]="x" end
 return row
end
-- Person: slot, role, known law and stage, five attributes, mind state,
-- qi and cap, yin and yang, essence and cap, stage fraction, mood entries.
-- Columns 5..16 use hundredths. The stage fraction uses ten-thousandths.
local function person(r,slot)
 local d=fresh(slot)
 local n,p=r.n,r.p
 d[2]=roles[r.role] or 4
 if d[2]~=4 and laws[r.law] then d[3]=integer(r.law:match("Gong_(%d+)")) end
 local stage=field(p,"CurStage")
 local code=field(stage,"Name")
 if type(code)=="string" then d[4]=integer(code:match("^Stage(%d%d?%d?)$")) end
 local base=field(n.PropertyMgr,"BaseData")
 local enums=field(X,"g_emNpcBasePropertyType")
 if base and enums then
  for i,key in ipairs(attributes) do
   local k=field(enums,key)
   if k~=nil then d[i+4]=fixed(read(function() return base:GetValue(k) end),true) end
  end
 end
 local needs=field(n,"Needs")
 if needs then
  local mind=field(field(X,"g_emNeedType"),"MindState") or "MindState"
  local v=read(function() return needs:GetNeedValue(mind) end)
  if v==nil and mind~="MindState" then v=read(function() return needs:GetNeedValue("MindState") end) end
  d[10]=fixed(v,true)
 end
 d[11]=fixed(field(n,"LingV"))
 d[12]=fixed(field(n,"MaxLing"))
 if d[12]==0 then d[12]="x" end
 if r.law=="Gong_13_None" and d[2]==1 then
  d[13]=fixed(field(p,"YinDaoHang"))
  d[14]=fixed(field(p,"YangDaoHang"))
 end
 if d[2]==2 then
  local v,cap=energyValues(n)
  d[15],d[16]=fixed(v),fixed(cap)
 end
 -- Stage completion, not an estimate of the chance of a breakthrough.
 local current,goal=number(field(p,"StageValue")),number(field(stage,"Value"))
 if current and goal and goal>0 and current>=0 and current<=goal then
  d[17]=math.floor(current/goal*10000+0.5)
 end
 -- Count mood entries only. Neither their text nor their keys are read.
 d[18]=size(field(field(n.PropertyMgr,"MoodData"),"m_mapId2Mood"))
 return d
end

-- Explore only parts belonging to this disciple's unlocked secret bodies.
-- The dictionaries and lists on the game side are C# collections. Reject an
-- incomplete enumeration instead of treating inaccessible entries as zero.
local function secretBodies(super,total)
 if total==0 then return {keys={}} end
 if total=="x" or total>32 then return nil end
 local keys,top={}
 for key,entry in pairs(super) do
  if key~="Count" and key~="Length" then
   if #keys>=total or type(key)~="string" or #key>128 then return nil end
   keys[#keys+1]=key
   local level=integer(field(entry,"Level"))
   if level=="x" then top="x"
   elseif top~="x" then top=math.max(top or 0,level) end
  end
 end
 if #keys==total then return {keys=keys,top=top} end
end
local function bodyParts(keys)
 local seen,parts,visited={},{},0
 if #keys==0 then return parts end
 local defs=X.PracticeMgr.Instance
 for _,key in ipairs(keys) do
  local list=defs:GetBPSuperPartDef(key).Parts
  local expected=size(list)
  if expected=="x" or expected==0 or visited+expected>256 then return nil end
  local n=0
  for idx,part in pairs(list) do
   if idx~="Count" and idx~="Length" then
    n=n+1
    local name=part.Name
    if n>expected or type(name)~="string" or #name==0 or #name>128 then return nil end
    if not seen[name] then
     if #parts>=96 then return nil end
     seen[name]=true
     parts[#parts+1]=name
    end
   end
  end
  if n~=expected then return nil end
  visited=visited+n
 end
 return parts
end
local function tempering(bp,parts)
 local found,labels,sum=0,0,0
 for _,name in ipairs(parts) do
  local q=bp:GetQuenchingData(name)
  if q~=nil then
   found=found+1
   local list=q.ls
   local count=size(list)
   if count=="x" or count+labels>512 then return nil end
   for i=0,count-1 do
    local level=integer(list[i].l)
    if level=="x" then return nil end
    sum=sum+level
   end
   labels=labels+count
  end
 end
 -- No readable quenching record is not proof of zero labels.
 if found==0 and #parts>0 then return {found,"x","x"} end
 return {found,labels,integer(sum)}
end
-- Body: slot, energy and cap (hundredths), secret body count and top level,
-- methods, attitudes, unique parts, parts read, labels, sum of label levels,
-- inventory record count, five elemental and TaiXu essence quantities.
local function bodyRow(r,slot)
 local d=fresh(slot)
 local v,cap=energyValues(r.n)
 d[2],d[3]=fixed(v),fixed(cap)
 local bp=field(r.p,"BodyPracticeData")
 if not bp then return d end
 local super=field(bp,"SuperParts")
 d[4]=size(super)
 d[6]=size(field(bp,"QuenchingMethod"))
 d[7]=size(field(bp,"Attitudes"))
 local data=read(function() return secretBodies(super,d[4]) end)
 if data then
  d[5]=data.top or "x"
  local parts=read(function() return bodyParts(data.keys) end)
  if parts then
   d[8]=#parts
   local t=read(function() return tempering(bp,parts) end)
   if t then d[9],d[10],d[11]=t[1],t[2],t[3] end
  end
 end
 d[12]=size(field(bp,"QuenchingMaterial"))
 for i,key in ipairs(essences) do
  d[12+i]=integer(read(function() return bp:GetQuenchingItemCount("Item_BodyPractice_"..key) end))
 end
 return d
end
local function deep(bodyOnly)
 local map=X.World.Instance.map
 local rows,partial=collect("DISCIPLES","anonymous")
 if not rows or partial then return nil end
 table.sort(rows,ordered)
 local out,prev,index={},0,4
 for i,r in ipairs(rows) do
  local slot=r.rank
  if slot<5 then
   if prev==slot then return nil end
   prev=slot
  else
   index=index+1
   slot=index
  end
  if i<=40 then
   if bodyOnly then
    if r.role=="體修" then out[#out+1]=bodyRow(r,slot) end
   else out[#out+1]=person(r,slot) end
  end
 end
 if map~=X.World.Instance.map or (GameMain.IsLoading and GameMain:IsLoading()) then return nil end
 return out,#rows>40
end
function M:Deep()
 return read(function() return deep(false) end) or {}
end
function M:BodyDeep()
 return read(function() return deep(true) end) or {}
end
local function unscale(k)
 if k=="x" then return k end
 return fmt(k/100)
end
local function report(bodyOnly)
 local data,cut=deep(bodyOnly)
 if not data then return "本圖名冊未核實，暫無讀數。" end
 local note=cut and "（只查首40人）" or ""
 if #data==0 then return (bodyOnly and "未見體修" or "未見弟子")..note end
 local pages={}
 for _,d in ipairs(data) do
  local lines
  if bodyOnly then
   lines={
    "位 "..d[1].." 精元 "..unscale(d[2]).."/"..unscale(d[3])..note,
    "秘體 "..d[4].." 最高級 "..d[5].." 淬法 "..d[6].." 姿態 "..d[7],
    "已讀部位 "..d[9].."/"..d[8].." 詞條 "..d[10].." 總級 "..d[11],
    "精華記錄 "..d[12].." 太虛 "..d[18],
    "金木水火土 "..table.concat(d," / ",13,17)}
  else
   lines={
    "位 "..d[1].." "..labels[d[2]].." 法 "..d[3].." 階 "..d[4].." "..(d[17]=="x" and "進度未核" or unscale(d[17]).."%")..note,
    "神根魅悟機 "..table.concat({unscale(d[5]),unscale(d[6]),unscale(d[7]),unscale(d[8]),unscale(d[9])}," / "),
    "心境 "..unscale(d[10]).." 心情記錄 "..d[18],
    "靈氣 "..unscale(d[11]).."/"..unscale(d[12])}
   if d[2]==2 then lines[5]="精元 "..unscale(d[15]).."/"..unscale(d[16])
   elseif d[2]==1 and d[3]==13 then lines[5]="陰陽道行 "..unscale(d[13]).." / "..unscale(d[14]) end
  end
  pages[#pages+1]=table.concat(lines,"\n")
 end
 return pages
end
local function query(cmd)
 if cmd=="DEEP_PEOPLE" or cmd=="DEEP_BODY" then return report(cmd=="DEEP_BODY") end
 if cmd~="DISCIPLES" and cmd~="BODY_CHECK" and cmd~="CULTIVATION_CHECK" then return "不支援此查詢。" end
 local rows,partial=collect(cmd,false)
 if not rows then return partial end
 table.sort(rows,ordered)
 local title=({DISCIPLES="弟子",BODY_CHECK="體修",CULTIVATION_CHECK="仙修"})[cmd]
 local header="本圖"..title.." "..#rows.." 人"..(partial and "（部分未核）" or "")
 if #rows==0 then return header.."\n只列已核實的在場弟子。" end
 local pages={}
 local per=cmd=="DISCIPLES" and 4 or 2
 local upto=math.min(#rows,40*per)
 if upto<#rows then header=header.."（列首 "..upto.."）" end
 for i=1,upto,per do
  local lines={header}
  for j=i,math.min(i+per-1,upto) do
   lines[#lines+1]=read(function() return describe(rows[j],cmd) end) or rows[j].name.." 未讀"
  end
  pages[#pages+1]=table.concat(lines,"\n")
 end
 return pages
end
function M:Query(cmd)
 local ok,result=pcall(query,cmd)
 if ok then return result end
 return "本圖名冊未核實，暫無讀數。"
end
