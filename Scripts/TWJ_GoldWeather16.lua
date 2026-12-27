-- Taihe: weather only. Never set practice, world thunder, or breakthrough values.
local M=GameMain:NewMod("TWJ_GoldWeather16")
local X=CS.XiaWorld
local aura,storm,quiet,mist="ZuShiBiHu","LightningStormNoLong","TWJ_GoldCalm16","Miasma"
local stone,fee="Item_LingStone",1000
local names={safe="秋雷避雷",normal="秋雷原版",spring="春季毒瘴"}
local sky={safe=quiet,normal=storm,spring=mist}
local replace={SunnyDay=true,Overcast=true,LightRain=true,HeavyRain=true,LightSnow=true,HeavySnow=true,DenseFog=true}
local function fresh()
 return {mode="",phase="off",uid=0,paid=false,spent=0,a=0,b=0,miss=0,job=0,log="尚未預約。"}
end
local S=fresh()
local poll=0
local function check(ok,s) if not ok then error(s,0) end return ok end
local function reason(err)
 local r=tostring(err)
 if r:find("lua:",1,true) or #r>210 then return "此版本介面或資料未核實。" end
 return r
end
local function site()
 local g=X.GridMgr.Inst
 local o=math.floor((g.Size-121)/2)-1
 check(o>=0 and g.GridCount==g.Size*g.Size,"宮圖尺寸不符。")
 local k=g:P2Key(74+o,41+o)
 check(g:KeyVaild(k),"無法定位法座。")
 local w=X.World.Instance
 local b=w.map.Things:GetThingAtGrid(k,X.g_emThingType.Building)
 check(b and b.Key==k and b.def.Name=="Building_MagicCushion" and b.BuildingState==X.g_emBuildingState.Working,"請先完成 14 太極結丹殿中央法座 (74,41)。")
 return w.map,w.Weather,k
end
local function owner(m)
 local a=m.Things:GetPlayerActiveNpcs()
 local n
 for i=0,a.Count-1 do
  local u=a[i]
  if u and u.IsAlive and u.IsDeath==false and u.Race.Name=="YGTiger" then
   local ownerMatch=false
   local bs=u.PropertyMgr.BackStory
   if bs then
    for j=0,bs.Length-1 do if bs[j] and bs[j].ID==76018202 then ownerMatch=true end end
   end
   if not ownerMatch then
    local founders=GameMain:GetMod("TWJ_Founders",true)
    ownerMatch=founders and founders.Identifies and founders:Identifies(u,76018202)
   end
   if ownerMatch then
    check(not n or n.ID==u.ID,"無極身分重複。")
    n=u
   end
  end
 end
 check(n and n.ID>0,"本圖未見太和劍主無極。")
 return n,n.PropertyMgr.Practice
end
local function lawful(n,p)
 return p and p.Gong and p.Gong.Name=="Gong_13_None" and p.CurStage and p.CurStage.Name=="Stage3"
end
local function active(n,p,key)
 local neck=p.CurNeck
 if n.Key~=key or not n.IsBrokenNeck or not neck or neck.Kind~=X.g_emGongBottleNeckType.Gold then return false end
 return true
end
local function job(n)
 local ok,id=pcall(function()
  local j=n.JobEngine.CurJob
  if j and j.jobdef.Name=="JobBrokenNeck" then return j.ID end
 end)
 return ok and type(id)=="number" and id or 0
end
local function definition(k)
 local d=X.GameEventMgr.Instance:GeWeatherDef(k)
 check(d and d.Name==k,"未載入天氣 "..k.."。")
 return d
end
local function sameWeather()
 local a,b=definition(storm),definition(quiet)
 check(a.Thunder==1 and b.Thunder==0,"雷擊設定不符，拒用避雷。")
 check(a.Kind==b.Kind and a.Modifier==b.Modifier and a.DurationMin==b.DurationMin and a.DurationMax==b.DurationMax and a.SunColorTxt==b.SunColorTxt,"避雷天氣基礎設定有異。")
 local x,y=a.MapEffect,b.MapEffect
 check(x and y and x.Count==7 and x.Count==y.Count,"天氣效果數不足。")
 for i=0,x.Count-1 do
  check(x[i].Name==y[i].Name and x[i].Value==y[i].Value and x[i].SpeedPerDay==y[i].SpeedPerDay,"天氣參數有異，拒用避雷。")
 end
end
local function validate(mode,w)
 check(names[mode] and w and w.Weathers and w.BeginWeather,"天氣介面不可用。")
 local season=w:GetSeason()
 local want=mode=="spring" and X.g_emSeason.Spring or X.g_emSeason.Autumn
 check(season==want,mode=="spring" and "春季方案只可在春季使用。" or "秋雷方案只可在秋季使用。")
 check(definition(aura).Kind=="Type8" and definition(sky[mode]).Kind=="Type1","天氣分類異常。")
 if mode=="safe" then sameWeather() end
end
local function view(w,mode)
 local a,b,other,blocked,auraBusy=false,false,"",false,false
 local list=w.Weathers
 for i=0,list.Count-1 do
  local v=list[i]
  if v and not v.Stoped then
   if v.Name==aura then a=true
   elseif v.Name==sky[mode] then b=true
   else
    local kind=v.Kind
    if not kind or kind=="" then kind=definition(v.Name).Kind end
    if kind=="Type8" or kind=="Type1" then
     other=v.Name
     if kind=="Type8" then auraBusy=true end
     if kind=="Type8" or not replace[v.Name] or (v.Bind or 0)~=0 then blocked=true end
    end
   end
  end
 end
 return a,b,blocked,other,auraBusy
end
local function stop(s)
 S.phase="off" S.log=s
end
local function fail(err)
 local s=reason(err)
 if S.phase=="billing" then S.phase="uncertain" S.log="扣款未確認，暫停至讀回原檔。"
 else stop("已停續接。"..s) end
end
local function arm(mode)
 check(S.phase=="off","已有預約或正在運行，請先查陣況。")
 local m,w,key=site()
 local n,p=owner(m)
 check(lawful(n,p),"須無極修兩儀妙道，已達太始、混一完成前。")
 check(not n.PropertyMgr:HasModifier("TWJ_QiSeaBuffer12"),"請先完成開海及撤去護持。")
 validate(mode,w)
 local j=job(n)
 local reuse=S.paid and S.uid==n.ID and S.job>0 and j==S.job and active(n,p,key)
 check(reuse or m.Things:CheckItemCount(stone,fee)==true,"本圖可用靈石不足 1,000。")
 local cost=S.spent
 S=fresh() S.spent=cost S.mode=mode S.uid=n.ID S.phase="armed" S.paid=reuse and true or false
 S.log="已預約"..names[mode].."。請在中央法座突破混一。"
 if S.paid then S.job=j S.log="本次混一已繳費，恢復預約。" end
 poll=0
 return S.log
end
local function tick()
 if GameMain.IsLoading and GameMain:IsLoading() then return end
 local t=GameMain:GetNow()
 if t<poll then return end
 poll=t+1
 local m,w,key=site()
 local n,p=owner(m)
 if S.uid~=n.ID or not lawful(n,p) then stop("人選、功法或境界改變，已停續接。") return end
 if S.phase=="armed" then
  local want=S.mode=="spring" and X.g_emSeason.Spring or X.g_emSeason.Autumn
  if w:GetSeason()~=want then stop("已換季，取消預約。") return end
  if n.IsBrokenNeck and not active(n,p,key) then stop("本次突破並非中央法座混一，已取消預約。") return end
 end
 if not active(n,p,key) then
  if S.phase=="on" then stop("已離座、完成或中斷混一，停止續接。")
  else S.log="等候太始混一。尚未啟動。" end
  return
 end
 local j=job(n)
 if S.job>0 and j>0 and j~=S.job then stop("突破任務已變，停止續接。") return end
 if j>0 then S.job=j end
 check(not n.PropertyMgr:HasModifier("TWJ_QiSeaBuffer12"),"仍有開海護持。")
 S.phase="on"
 local mode=S.mode
 local a,b,blocked,other,auraBusy=view(w,mode)
 local season=w:GetSeason()
 if season~=(mode=="spring" and X.g_emSeason.Spring or X.g_emSeason.Autumn) then
  if not S.paid then stop("已換季，尚未啟動。") return end
  if not a and not auraBusy then
   check(w:BeginWeather(aura,false,0,true)==true,"仙界氣息未能續接。")
   check(view(w,mode),"仙界氣息待核實。")
   S.a=S.a+1
  end
  S.log="已換季，只續仙界氣息，原季天氣自然結束。"
  return
 end
 if a and b and S.paid then S.miss=0 S.log="兩種天氣均在。" return end
 if not S.paid then check(m.Things:CheckItemCount(stone,fee)==true,"啟動前靈石不足。") end
 if not a or not b then validate(mode,w) end
 -- Do not force-clear scripted or bound weather. Normal clouds/rain can be replaced.
 if not a and (not blocked or (S.paid and not auraBusy)) then
  local ok=w:BeginWeather(aura,false,0,true)
  a,b,blocked,other,auraBusy=view(w,mode)
  if a then S.a=S.a+1 elseif ok then S.log="等待仙界氣息生效。" end
 end
 if a and not b and not blocked then
  local ok=w:BeginWeather(sky[mode],other~="",0,true)
  a,b,blocked,other,auraBusy=view(w,mode)
  if b then S.b=S.b+1 elseif ok then S.log="等候季節天氣生效。" end
 end
 if blocked and not (a and b) then
  S.log="特殊天氣佔用，等候自然結束。"..other
  poll=t+3
  return
 end
 if not (a and b) then
  S.miss=S.miss+1 S.log="天氣尚未同時生效，稍後再核對。"
  poll=t+6
  if S.miss>=3 then stop("連續三次未核實雙天氣，已停續接。") end
  return
 end
 S.miss=0
 if not S.paid then
  S.phase="billing"
  local ok=m:CostItemInMap(stone,fee)
  if ok==false then stop("付款遭拒，停止續接。") return end
  check(ok==true,"扣款不明。")
  S.paid=true S.phase="on" S.spent=S.spent+fee
 end
 S.log="雙天氣已核實，本次混一已付 1,000 靈石。"
end
local function status()
 local a,b,other="？","？",""
 local ok,r,s,_,o=pcall(function()return view(X.World.Instance.Weather,S.mode)end)
 if ok then a=r and "有" or "無" b=s and "有" or "無" other=o end
 local phase=({off="已停",armed="預約",on="監測",uncertain="待查",billing="收費中"})[S.phase]
 return (names[S.mode] or "未選").."　"..phase.."　累計 "..S.spent.." 靈石\n仙界氣息 "..a.."／季節天氣 "..b.."　"..other.."\n本輪引入次數 "..S.a.."／"..S.b.."\n"..S.log
end
local function inspect()
 local m,w,key=site()
 local n,p=owner(m)
 local neck=p.CurNeck
 local txt="中央法座 "..(n.Key==key and "在座" or "未在座").."　混一 "..(active(n,p,key) and "進行中" or "未確認")
 txt=txt..string.format("\n陰／陽道行 %d／%d　雙丹 %.0f／%.0f",p.YinDaoHang,p.YangDaoHang,p.GoldLing,p.GoldLingYin)
 local ok,line=pcall(function()
  local e=X.g_emElementKind
  local vals={}
  for i,v in ipairs({e.Jin,e.Mu,e.Shui,e.Huo,e.Tu}) do vals[i]=string.format("%.4f",p:WeatherEffectGold(v)) end
  check(#vals==5,"無讀數。")
  return "\n天氣係數 金木水火土\n"..table.concat(vals,"／")
 end)
 return txt..(ok and line or "\n此版本未能讀取天氣係數。")
end
local function button(cmd)
 if cmd=="status" then return status() end
 if cmd=="inspect" then return inspect() end
 if cmd=="check" then
  local m,w,k=site()
  local n,p=owner(m)
  check(lawful(n,p),"無極未到太始或已完成混一。")
  sameWeather()
  check(definition(aura).Kind=="Type8" and definition(mist).Kind=="Type1","原版天氣未確認。")
  return "法座、無極、天氣定義已讀取。\n避雷版雷值 0，原版 1，七項環境參數相同。\n未施術。實際雷擊與成丹結果仍須實測。"
 end
 if cmd=="stop" then
  check(S.phase~="uncertain","扣款狀態不明，請讀回測試檔。")
  stop("停止續接。現有天氣自然結束。") return S.log
 end
 return arm(cmd)
end
function M:Button(cmd)
 local ok,v=pcall(button,cmd)
 return ok and v or reason(v)
end
function M:OnStep(dt)
 if S.phase~="armed" and S.phase~="on" then return end
 local ok,err=pcall(tick)
 if not ok then fail(err) end
end
function M:OnSave()
 local d={} for k,v in pairs(S)do d[k]=v end return d
end
function M:OnLoad(d)
 S=fresh() poll=0
 if type(d)=="table" then for k,v in pairs(d)do if S[k]~=nil and type(v)==type(S[k]) then S[k]=v end end end
 if S.phase=="billing" then S.phase="uncertain" end
 if not names[S.mode] and S.phase~="uncertain" then S.phase="off" end
end
function M:OnAfterLoad()poll=0 end
function M:OnLeave()S=fresh() poll=0 end
