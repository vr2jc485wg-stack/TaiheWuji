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
 if type(x)=="number" and x==x and math.abs(x)<1e12 then return x end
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
local function identity(n,id,founders)
 if founders then
  for i=1,#ids do
   if read(function() return founders:Identifies(n,ids[i]) end)==true then return i,titles[i] end
  end
 end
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
 if countsOnly then return {id=id,role=role,n=n} end
 local rank,name=identity(n,id,founders)
 return {id=id,name=name,rank=rank,role=role,law=law,p=p,n=n}
end
local function energy(n)
 local need=read(function() return n.Needs end)
 local key=read(function() return X.g_emNeedType.Practice end)
 if not need or key==nil then return "?/?" end
 local value=number(read(function() return need:GetNeedValue(key) end))
 local entry=read(function() return need:GetNeed(key) end) or read(function() return need.m_mapNeeds[key] end)
 local cap=number(read(function() return entry.MaxValue end))
 if cap and cap<=0 then cap=nil end
 if value and (value<0 or (cap and value>cap)) then value=nil end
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
 local founders=not countsOnly and read(function() return GameMain:GetMod("TWJ_Founders",true) end)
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
local function query(cmd)
 if cmd~="DISCIPLES" and cmd~="BODY_CHECK" and cmd~="CULTIVATION_CHECK" then return "不支援此查詢。" end
 local rows,partial=collect(cmd,false)
 if not rows then return partial end
 table.sort(rows,function(a,b) if a.rank==b.rank then return a.id<b.id end return a.rank<b.rank end)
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
