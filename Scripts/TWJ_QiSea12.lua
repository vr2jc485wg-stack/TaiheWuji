-- Only the standard EatItem path may write the medicinal effects.
local M=GameMain:NewMod("TWJ_QiSea12")
local X=CS.XiaWorld
local pill,drug,shield="Item_Dan_Ling2","Dan_Ling2","TWJ_QiSeaBuffer12"
local stone,fee="Item_LingStone",1000
local plans={[8]="八極開海",[12]="十二重開海",[16]="極限開氣海"}
local logbook,token={},nil
local function check(x,s) if not x then error(s,0) end return x end
local function num(v)return type(v)=="number" and v==v and math.abs(v)<1e12 end
local function near(a,b,t)return num(a) and num(b) and math.abs(a-b)<=t end
local function owner(map)
 local a=map.Things:GetPlayerActiveNpcs()
 local n
 for i=0,a.Count-1 do
  local u=a[i]
  if u and u.IsDeath==false and u.Race.Name=="YGTiger" then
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
    check(not n or n.ID==u.ID,"找到兩位劍主，請先查名冊。")
    n=u
   end
  end
 end
 return check(n,"未在本圖找到太和劍主無極。")
end
local function snapshot(n)
 local p=n.PropertyMgr.Practice
 check(p and p.Gong and p.Gong.Name=="Gong_13_None","無極須修玄天真武兩儀妙道。")
 local s=p.CurStage
 check(s and (s.Name=="Stage2" or s.Name=="Stage3"),"只限太初或太始，混一結丹前。")
 check(n.IsAlive==true and n.HealthState==X.g_emNpcHealthState.Normal and n.IsBrokenNeck==false and not n.IsSleeping and not (n.FightBody and n.FightBody.IsFighting),"須健康清醒、未在突破、未交戰。")
 local z={s.Name,p.YinDaoHang,p.YangDaoHang,p.GoldLing,p.GoldLingYin,p.GoldLevel,p.GoldLevelYin,p.DaoHang,p.NeckIndex}
 for j=2,9 do check(num(z[j]),"陰陽讀數不全。") end
 check(z[4]<=0 and z[5]<=0,"已記錄金丹靈氣，停止。")
 return z
end
local function same(n,z)
 local a=snapshot(n)
 for i=1,9 do check(a[i]==z[i],"境界、陰陽道行或雙丹讀數有變。")end
end
local function has(n,k)
 local y=n.PropertyMgr:HasModifier(k)
 check(type(y)=="boolean","未能查藥效。")
 return y
end
local function resistance(n,i)
 local d=n.ElixirFesistance
 if i==0 then
  check(not has(n,drug),"已有紫陽丹藥效，不可重開。")
  if not d then return end
  check(not d:ContainsKey(pill) and not d:ContainsKey(drug),"已有紫陽丹用藥紀錄，不可重開。")
  return
 end
 check(d,"未讀到耐藥紀錄。")
 local key=d:ContainsKey(pill) and pill or (d:ContainsKey(drug) and drug)
 check(key,"未找到紫陽丹耐藥欄。")
 local ok,v=pcall(function()return d[key]end)
 if not ok or not num(v) then v=d:get_Item(key) end
 local q=0.75^i
 if near(v,q,0.00001) then return 1-v,"remain" end
 check(near(v,1-q,0.00001),"耐藥性與預期曲線不符。")
 return v,"resist"
end
local function tile(map)
 local g=X.GridMgr.Inst
 local o=math.floor((g.Size-121)/2)-1
 check(o>=0 and g.GridCount==g.Size*g.Size,"地圖不合宮圖。")
 local k=g:P2Key(92+o,102+o)
 check(g:KeyVaild(k) and not map.Things:GetThingAtGrid(k,X.g_emThingType.Building),"請清空煉符殿 (92,102) 上的建築。")
 return k
end
local function validate(u)
 check(u.def.Name==pill and u.Rate==12,"請只放十二階紫陽丹。")
 local e=u.def.Item.Elixir
 check(e and e.Modifier==drug and e.Ling==200000 and near(e.Fesistance,0.75,0.000001),"紫陽丹設定與原版不符。")
end
local function gather(map,key,count)
 local a=map.Things:GetThingsAtGrid(key)
 local rows,total={},0
 if a then for i=0,a.Count-1 do
  local u=a[i]
  if u.ThingType==X.g_emThingType.Item then
   validate(u)
   check(u.IsValid and u.Key==key and u.Count>0 and u.FreeCount==u.Count and not u.LockSelf,"丹藥已鎖或已被預約。")
   rows[#rows+1]={u=u,id=u.ID,count=u.Count}
   total=total+u.Count
  end
 end end
 check(total==count,"請把剛好 "..count.." 粒十二階紫陽丹放在宮圖 (92,102)，現有 "..total.." 粒。")
 table.sort(rows,function(a,b)return a.id<b.id end)
 return rows
end
local function base(n)
 local ok,v=pcall(function()return n:GetProperty("_SPECIAL_NOADD_NpcLingMaxValue")end)
 if ok and num(v) and v>0 then return v end
end
local function summary()
 if logbook.phase=="done" then return logbook.note end
 if logbook.phase then return "上次操作未完整核實，為免重複用藥已鎖。請讀回操作前的測試檔。" end
 return "未開闢。選全套由寶庫備藥，或自備紫陽丹。每檔僅可選一次。"
end
local function inspect()
 local n=owner(X.World.Instance.map)
 local p=n.PropertyMgr.Practice
 check(p and p.Gong and p.Gong.Name=="Gong_13_None","未修兩儀妙道。")
 check(not logbook.uid or n.ID==logbook.uid,"無極身分與開海紀錄不符。")
 local txt=string.format("無極　陰／陽道行 %d／%d　%s\nGoldLing／GoldLingYin　%.1f／%.1f\nGoldLevel／GoldLevelYin　%d／%d",
  p.YinDaoHang,p.YangDaoHang,has(n,shield) and "仍有護持，勿結丹" or "無護持",p.GoldLing,p.GoldLingYin,p.GoldLevel,p.GoldLevelYin)
 if logbook.before then txt=txt.."\n開海前　"..logbook.before end
 return txt
end
-- The first 26 doses can change the base or five attributes. Track the
-- purple-pill series separately, then apply the injury-producing dose last.
local recipe={
 {"五極靈丹","Item_Dan_IncreaseLife3","Dan_IncreaseLife3",1,0.2},
 {"五毒五炁元神丹","Item_Dan_FiveBaseFromLife","Dan_FiveBaseFromLife",1,0.5},
 {"地母靈液","Item_EarthEssence","Modifier_Item_EarthEssence",2,0.1},
 {"三花黃精丸","Item_Dan_SanHuaHuangJing","Modifier_Item_SanHuaHuangJing",2,0.1},
 {"赤參","Item_RedGinseng","Modifier_Item_RedGinseng",10,0.65},
 {"紫芝","Item_PurpleGanodermaLucidum","Dan_IncreaseLife8",10,0.65},
 {"紫陽丹",pill,drug,16,0.75},
 {"紫色煉毀丹","Item_Dan_Fail4","Dan_Fail4",1,0}
}
local function definition(def,a)
 check(def and def.Name==a[2],"找不到"..a[1])
 local e=def.Item.Elixir
 check(e and e.Modifier==a[3] and near(e.Fesistance,a[5],0.000001),a[1].."設定不符。")
 if a[2]==pill then check(e.Ling==200000,"紫陽丹回靈設定不符。") end
end
local function readDrug(n,a,i)
 local d=n.ElixirFesistance
 local key=d and (d:ContainsKey(a[2]) and a[2] or (d:ContainsKey(a[3]) and a[3]))
 if i==0 then
  check(not key and not has(n,a[3]),a[1].."已有用藥紀錄，整套未啟動。")
  return
 end
 check(key and (has(n,a[3]) or (a[2]=="Item_RedGinseng" and has(n,"Modifier_Item_RedGinseng1"))),a[1].."藥效或耐藥紀錄缺失。")
 local ok,v=pcall(function()return d[key]end)
 if not ok or not num(v) then v=d:get_Item(key) end
 local r=a[5]^i
 if near(v,r,0.00001) then return 1-v,"remain",key,v end
 check(near(v,1-r,0.00001),a[1].."耐藥讀數有異。")
 return v,"resist",key,v
end
local function reviewSet(n)
 local rates={}
 for j,a in ipairs(recipe) do
  local r=readDrug(n,a,a[4])
  rates[j]=string.format("%s %.2f%%",a[1],100*r)
 end
 return table.concat(rates,"　",1,2).."\n"..table.concat(rates,"　",3,4).."\n"..table.concat(rates,"　",5,6).."\n"..table.concat(rates,"　",7,8)
end
local function finishItem(row)
 local u=row.u
 if u.IsValid then
  check(u.ID==row.id and u.Count==1 and u.def.Name==row.name,"臨時物品有變。")
  u:Destroy()
  check(not u.IsValid or u.Count==0,"臨時物品未移除。")
 end
 row.closed=true
end
-- One synchronous interval spans only the last EatItem call. No global
-- treatment, timers or persistent hooks. Never edit a modifier or resistance.
local organs={"Heart","Liver","Spleen","Lung","Kidney"}
local fire="Huo_VisceralBurn"
local meds={Modifier_Item_RedGinseng1=true}
for _,a in ipairs(recipe) do meds[a[3]]=true end

local function survey(n)
 local body=check(n.PropertyMgr.BodyData,"無法讀取無極五臟。")
 check(body.GetPart and body.GetDamage and body.RemoveDamage,"缺少逐傷治療介面。")
 local burns,rest={},{}
 for _,name in ipairs(organs) do
  local p=body:GetPart(name)
  check(p and p.def and p.def.Name==name,"五臟資料不全。")
  local list=p.Damages
  if list then
   for i=0,list.Count-1 do
    local d=list[i]
    if d and d.IsVaild then
     check(d.def and d.def.Name and num(d.ID),"傷勢資料異常。")
     if d.def.Name==fire then
      check(not burns[name],"同一臟器有多處內焚，無法區分。")
      burns[name]=d.ID
     else
      rest[d.ID]={name,d.def.Name,d.Progress}
     end
    end
   end
  end
 end
 return burns,rest
end
local function beforeLast(n)
 local burns,rest=survey(n)
 check(not next(burns),"已有五臟內焚，請先治療舊傷。")
 check(n.PropertyMgr.m_lisModifiers,"缺少藥效核對介面。")
 return rest
end
local function checkOthers(old,now)
 for id,a in pairs(old) do
  local b=now[id]
  check(b and b[1]==a[1] and b[2]==a[2] and b[3]==a[3],"其他傷勢有變。")
 end
 for id in pairs(now) do check(old[id],"出現其他傷勢。") end
end
local function drugState(n)
 local values,seen,source={},{},nil
 local list=n.PropertyMgr.m_lisModifiers
 for i=0,list.Count-1 do
  local m=list[i]
  local key=m and m.def and m.def.Name
  if meds[key] and m.IsVaild then
   seen[key]=true
   if key=="Dan_Fail4" then
    check(not source,"煉毀丹來源不唯一。")
    source=m
   end
   check(num(m.ID) and num(m.Scale) and num(m.Stack) and num(m.Value) and num(m.Duration),"藥效資料不全。")
   values[#values+1]=string.format("%s/%d/%.17g/%d/%.17g/%.17g",key,m.ID,m.Scale,m.Stack,m.Value,m.Duration)
  end
 end
 for _,a in ipairs(recipe) do
  check(seen[a[3]] or (a[2]=="Item_RedGinseng" and seen.Modifier_Item_RedGinseng1),"查不到"..a[1].."藥效。")
  local _,_,key,v=readDrug(n,a,a[4])
  values[#values+1]=string.format("%s=%.17g",key,v)
 end
 table.sort(values)
 return table.concat(values,"|"),source
end
local function restore(n,z,others)
 check(n.IsAlive and not n.IsDeath and not has(n,shield),"無極狀態異常。")
 local body=n.PropertyMgr.BodyData
 local burns,rest=survey(n)
 checkOthers(others,rest)
 local state,src=drugState(n)
 local links=src.lisDamages
 local linked={}
 if links then for i=0,links.Count-1 do linked[links[i]]=true end end
 local targets,ids={},{}
 local function verify(id,name)
  local d=body:GetDamage(id)
  check(d and d.IsVaild and d.ID==id and d.def.Name==fire and d.Part and d.Part.def.Name==name,"傷勢位置或編號不符。")
  return d
 end
 for _,name in ipairs(organs) do
  local id=burns[name]
  if id~=nil then
   check(not ids[id] and (not next(linked) or linked[id]),"內焚與煉毀丹來源不符。")
   verify(id,name)
   ids[id]=true
   targets[#targets+1]={id,name}
  end
 end
 -- Some builds do not keep lisDamages. In that case require the exact
 -- five-organ pattern from Dan_Fail4 within this one EatItem call.
 if next(linked) then
  for id in pairs(linked) do check(ids[id],"煉毀丹傷勢名單不符。") end
 else
  check(#targets==5,"未完整辨識五臟新傷。")
 end
 check(#targets>0,"未捕捉到本次內焚。")
 for _,t in ipairs(targets) do
  local d=verify(t[1],t[2])
  body:RemoveDamage(d)
 end
 local left,now=survey(n)
 check(not next(left),"仍有五臟內焚。")
 checkOthers(others,now)
 check(drugState(n)==state,"治療前後的藥效或耐藥紀錄不同。")
 same(n,z)
 check(not has(n,shield),"護持未解除。")
 return #targets
end
local function healingReport()
 if not logbook.healed then return "本檔沒有已核實的重塑紀錄。此頁僅供查閱。" end
 local n=owner(X.World.Instance.map)
 check(n.ID==logbook.uid,"開海人選不同。")
 local burns=survey(n)
 return string.format("逆天重塑經脈　當時已清除 %d 處新傷\n當時八味藥效及耐藥、陰陽與雙丹讀數相符。\n%s",logbook.healed,
  next(burns) and "目前有五臟內焚，請查傷勢。不會再次治療。" or "目前五臟未見內焚。")
end

local function full(cmd,expected)
 token=nil
 if cmd=="chart" then
  if not logbook.bundle or logbook.phase~="done" then return summary() end
  local ok,v=pcall(function()
   local n=owner(X.World.Instance.map)
   check(n.ID==logbook.uid and not has(n,shield),"護持或身分異常。")
   return reviewSet(n)
  end)
  return ok and "全套現查相符，無護持。\n"..v or "開海時讀數如下，現況未能核實。赤參短效可能已消退。\n"..logbook.chart
 end
 if logbook.phase then return summary() end
 local map=X.World.Instance.map
 local n=owner(map)
 local z=snapshot(n)
 if expected then check(n==expected and z[2]==0,"無極身分或純陽有變，未開海。") end
 beforeLast(n)
 local b0=check(base(n),"未讀到根本靈氣。")
 local m0=n.MaxLing
 check(num(m0) and m0>0 and num(n.LingV) and n.LingV<=m0+1 and not has(n,shield),"請查靈氣與護持。")
 check(map.Things:CheckItemCount(stone,fee)==true,"需本圖可用靈石 1,000。")
 local mgr=X.ThingMgr.Instance
 for _,a in ipairs(recipe) do
  definition(mgr:GetDef(X.g_emThingType.Item,a[2],false),a)
  readDrug(n,a,0)
 end
 check(not has(n,"Modifier_Item_RedGinseng1"),"已有赤參長效，整套未啟動。")
 if cmd=="preview" then
  return string.format("無極　根本 %.1f　上限 %.0f\n陰／陽道行 %d／%d　配方初查通過\n未用藥或收費。服後自動重塑，仍有爆體及火傷風險。",b0,m0,z[2],z[3])
 end
 check(cmd=="bundle","請選擇全套。")
 local batch,gains={},{}
 local pos,cap,where=0,m0,"備藥"
 local protected=false
 local function unguard()
  if has(n,shield) then
   if n.LingV>cap then n:AddLing(cap-n.LingV) end
   n:RemoveModifier(shield)
  end
  check(not has(n,shield),"太和護脈未撤去。")
  protected=false
 end
 local function run()
  -- Use detached, single-item instances. Never touch items on the user's map.
  for j,a in ipairs(recipe) do
   for i=1,a[4] do
    where="備藥 "..a[1]
    local u=check(mgr:AddItemThing(0,a[2],nil,1,false),"無法備藥。")
    local row={u=u,id=u.ID,name=u.def.Name,a=a,j=j,i=i}
    batch[#batch+1]=row
    check(u.IsValid and u.Count==1,"臨時物品無效。")
    definition(u.def,a)
    u.Rate=12
    check(u.Rate==12,"無法設定十二階。")
   end
  end
  check(#batch==43,"數量有誤。")
  -- Check that the shield interface works before the first irreversible dose.
  where="護持預檢"
  protected=true
  n:AddModifier(shield,1,false,1,2)
  check(has(n,shield) and n.MaxLing>=m0+7000000 and n.MaxLing<90000000
   and n.LingV<=m0+1 and near(base(n),b0,0.01),"護持容量或根本有異。")
  unguard()
  same(n,z)
  check(near(n.MaxLing,m0,1) and near(base(n),b0,0.01),"護持預檢後讀數有異。")
  local stageRoot,stageMax,start,others,healed
  local forms={}
  for k,row in ipairs(batch) do
   local a,i,u=row.a,row.i,row.u
   where=a[1].." 第"..i.."件"
   same(n,z)
   check(u.IsValid and u.Count==1 and u.ID==row.id and u.Rate==12,"藥品有變。")
   definition(u.def,a)
   if row.j==7 then
    if i==1 then
     stageRoot=check(base(n),"缺少根本讀數。")
     stageMax=n.MaxLing
     check(stageRoot>b0 and stageMax>m0,"地母等增益未核實。")
     cap=stageMax
     protected=true
     n:AddModifier(shield,1,false,1,2)
     start=n.MaxLing
     check(start>=stageMax+7000000 and start<90000000 and n.LingV<=stageMax+1,"未能核實護持容量。")
     same(n,z)
    end
    check(has(n,shield) and n.MaxLing-n.LingV>1000000 and near(base(n),stageRoot,0.01),"護持或根本有異。")
   else
    check(not has(n,shield),"護持尚未解除。")
   end
   if k==43 then others=beforeLast(n) end
   local pre=n.MaxLing
   logbook.phase="busy"
   check(n:EatItem(u,nil,false)==true,"服用未確認。")
   pos=k
   finishItem(row)
   if k==43 then
    where="逆天重塑經脈"
    healed=restore(n,z,others)
   end
   same(n,z)
   local r,f=readDrug(n,a,i)
   check(not forms[row.j] or forms[row.j]==f,"耐藥格式有變。")
   forms[row.j]=f
   if row.j==7 then
    local delta=n.MaxLing-pre
    gains[i]=delta
    check(has(n,shield) and near(base(n),stageRoot,0.01),"護持期間根本異常。")
    check(delta>0 and near(delta,gains[1]*0.75^(i-1),math.max(3,pre*0.00000024,delta*0.003)),"紫陽丹上限曲線異常。")
    local gain=n.MaxLing-start
    cap=stageMax+gain
    if n.LingV>cap then n:AddLing(cap-n.LingV) end
    check(num(n.LingV) and n.LingV>=0 and n.LingV<=cap+2,"回靈未核實。")
    if i==16 then
     check(near(gain,gains[1]*4*(1-0.75^16),math.max(8,start*0.0000006,gain*0.0005)),"紫陽丹總增益有異。")
     unguard()
     check(near(n.MaxLing,cap,math.max(5,gain*0.0001)) and near(base(n),stageRoot,0.01),"撤去護持後增益未核實。")
     same(n,z)
    end
   end
  end
  where="全套核對"
  local b1=base(n)
  check(pos==43 and b1 and b1>stageRoot and n.MaxLing>m0 and n.LingV<=n.MaxLing+2 and not has(n,shield),"全套增益未核實。")
  same(n,z)
  local chart=reviewSet(n)
  local trace,lines={},{}
  for i=1,16 do trace[i]=string.format("%d +%.0f",i,gains[i]) end
  for i=1,16,4 do lines[#lines+1]=table.concat(trace,"　",i,i+3) end
  local note=string.format("無極　十二階 43 件，已扣 1,000 靈石\n根本 %.1f → %.1f　上限 %.0f → %.0f\n陰陽及雙丹讀數不變。重塑已清除 %d 處內焚。",b0,b1,m0,n.MaxLing,healed)
  local before=string.format("陰／陽 %d／%d　雙丹 %.1f／%.1f　等級 %d／%d",z[2],z[3],z[4],z[5],z[6],z[7])
  where="扣款"
  check(map:CostItemInMap(stone,fee)==true,"收費結果不明。")
  logbook={phase="done",uid=n.ID,count=16,bundle=true,healed=healed,chart=chart,before=before,note=note,trace="紫陽丹逐粒增益（煉毀丹前）\n"..table.concat(lines,"\n")}
 end
 local ok,err=pcall(run)
 local clean=true
 if protected then
  clean=pcall(unguard)
  if not clean then pcall(function()n:RemoveModifier(shield)end) end
 end
 for _,row in ipairs(batch) do
  if not row.closed and not pcall(finishItem,row) then clean=false end
 end
 if not clean then logbook.phase="uncertain" return "清理未核實，請讀回操作前的測試檔。" end
 if ok then return summary() end
 local reason=tostring(err)
 if reason:find("lua:",1,true) then reason="介面未支援或讀數異常。" end
 if not logbook.phase then return where.."失敗，未服藥、未收費。"..reason end
 return where.."中止，已回報 "..pos.."/43。"..reason.."\n已鎖定，請讀回操作前的測試檔。"
end

local function go(cmd,count)
 if cmd=="healing" then return healingReport() end
 if cmd=="preview" or cmd=="bundle" or cmd=="chart" then return full(cmd) end
 if cmd=="inspect" then return inspect() end
 if cmd=="details" and logbook.phase=="done" then
  local count=logbook.count or 8
  local ok,match=pcall(function()
   local n=owner(X.World.Instance.map)
   return n.ID==logbook.uid and not has(n,shield) and has(n,drug) and near(resistance(n,count),1-0.75^count,0.00001)
  end)
  return logbook.trace.."\n"..(ok and match and "現查藥效仍在、"..count.." 粒耐藥相符、無護持。" or "現況與 "..count.." 粒紀錄未能對上，請核對後續用藥及角色。")
 end
 if cmd=="read" or cmd=="details" or logbook.phase then return summary() end
 local old=token token=nil
 check(plans[count],"請選定開海方案。")
 local map=X.World.Instance.map
 local n=owner(map)
 local z=snapshot(n)
 resistance(n,0)
 check(not has(n,shield),"仍有暫時護持，請等待消失後檢查。")
 local key=tile(map)
 local rows=gather(map,key,count)
 local fingerprint=count.."/"..n.ID.."@"..key.."/"..table.concat(z,",")
 for _,row in ipairs(rows) do fingerprint=fingerprint.."/"..row.id.."x"..row.count end
 check(map.Things:CheckItemCount(stone,fee)==true,"本圖可用靈石不足 1,000。")
 local initial=n.MaxLing
 check(num(initial) and initial>0 and num(n.LingV) and n.LingV<=initial+1,"請先核對靈氣讀數。")
 local origin=check(base(n),"無法讀取根本靈氣，停止。")
 fingerprint=fingerprint.."/"..origin.."/"..initial
 if cmd=="scan" then
  token=fingerprint
  return "無極　"..plans[count].."　十二階紫陽丹 "..count.." 粒　靈石 1,000\n靈氣上限 "..math.floor(initial).."　陰／陽道行 "..z[2].."／"..z[3].."\n未扣費。只在可棄置測試檔確認。"
 end
 check(cmd=="cast" and old==fingerprint,"請重新檢查同一方案，勿換丹或移位。")
 local done,rate,format=0,0,nil
 local last=0
 local gains={}
 local function perform()
  n:AddModifier(shield,1,false,1,2)
  check(has(n,shield) and n.MaxLing>=initial+7000000 and n.MaxLing<90000000,"未能核實臨時容量。")
  same(n,z)
  check(near(base(n),origin,0.01),"護持影響根本靈氣。")
  local start=n.MaxLing
  check(n.LingV<=initial+1,"護持改變現有靈氣。")
  logbook.phase="busy"
  for _,row in ipairs(rows) do
   local pile=row.u
   for remaining=row.count,1,-1 do
    check(pile.IsValid and pile.ID==row.id and pile.Key==key and pile.Count==remaining and pile.FreeCount==remaining and not pile.LockSelf,"原丹堆有變。")
    check(has(n,shield) and n.MaxLing-n.LingV>1000000,"護持餘量不足。")
    local unit=pile
    if remaining>1 then
     unit=pile:Split(1,false)
     check(unit and unit.ID~=pile.ID and pile.Count==remaining-1,"分丹未核實。")
    end
    validate(unit)
    check(unit.Count==1,"分丹數量有誤。")
    local id=unit.ID
    local pre=n.MaxLing
    local result=n:EatItem(unit,nil,false)
    done=done+1
    same(n,z)
    local r,f=resistance(n,done)
    check(not format or format==f,"耐藥讀數格式改變。")
    rate,format=r,f
    check(result==true and has(n,drug) and has(n,shield),"原版服丹回報異常。")
    local delta=n.MaxLing-pre
    check(delta>0,"未讀到上限增益。")
    gains[done]=delta
    -- MaxLing is a float. Allow rounding of both readings, not a missing dose.
    local tolerance=math.max(3,pre*0.00000024,delta*0.003)
    check(near(delta,gains[1]*0.75^(done-1),tolerance),"上限增益曲線不符。")
    check(near(base(n),origin,0.01),"根本靈氣有變。")
    -- Some engines consume the item inside EatItem, others leave it for the caller.
    if unit.IsValid and unit.ID==id and unit.Count==1 then unit:Destroy() end
    check(not unit.IsValid or unit.Count==0,"丹藥消耗未核實。")
    -- Release only current qi above the estimated permanent cap between doses.
    last=n.MaxLing-start
    local cap=initial+last
    if n.LingV>cap then n:AddLing(cap-n.LingV) end
    check(num(n.LingV) and n.LingV>=0 and n.LingV<=cap+2,"回靈超出預期。")
    same(n,z)
   end
  end
  check(done==count and near(rate,1-0.75^count,0.00001),"逐粒用藥紀錄有誤。")
  last=n.MaxLing-start
  check(last>0 and near(last,gains[1]*4*(1-0.75^count),math.max(8,start*0.0000006,last*0.0005)),"上限總增益不符。")
 end
 local ok,err=pcall(perform)
 local clean=pcall(function()
  if has(n,shield) then
   -- Before dropping the temporary cap, release only surplus current qi.
   local cap=initial+last
   if n.LingV>cap then n:AddLing(cap-n.LingV) end
   n:RemoveModifier(shield)
  end
  check(not has(n,shield),"護持未解除。")
 end)
 if not clean then
  pcall(function()n:RemoveModifier(shield)end)
  logbook.phase="uncertain"
  return "護持解除未核實，請讀回測試檔。"
 end
 if not ok then
  if not logbook.phase then return "護持檢查失敗，未動丹藥或收費。" end
  return "第 "..done.." 粒附近中止，可能已消耗部分丹藥。未收靈石，勿重按。請讀回測試檔。"..tostring(err):sub(1,120)
 end
 same(n,z)
 local final=n.MaxLing
 check(near(final-initial,last,math.max(5,last*0.0001)) and n.LingV<=final+2,"撤去護持後上限有異。")
 local root=base(n)
 check(near(origin,root,0.01),"根本靈氣改變。")
 local measured=resistance(n,count)
 check(has(n,drug) and not has(n,shield),"撤去護持後藥效異常。")
 check(map:CostItemInMap(stone,fee)==true,"扣款未確認。")
 local trace={}
 for i=1,count do trace[i]=string.format("%d +%.0f",i,gains[i]) end
 local lines={}
 for i=1,count,4 do lines[#lines+1]=table.concat(trace,"　",i,i+3) end
 logbook.trace=table.concat(lines,"\n")..string.format("\n根本 %.1f　合計約 %.3f 倍根本",origin,(final-initial)/origin)
 logbook.uid=n.ID
 logbook.count=count
 logbook.before=string.format("陰／陽 %d／%d　雙丹 %.1f／%.1f　等級 %d／%d",z[2],z[3],z[4],z[5],z[6],z[7])
 logbook.note=string.format("無極　%s %d 粒，已扣 1,000 靈石\n上限 %.0f → %.0f，增加 %.0f\n耐藥 %.4f%%　陰陽道行及雙丹讀數不變",plans[count],count,initial,final,final-initial,measured*100)
 logbook.phase="done"
 return logbook.note
end
function M:Button(cmd,count)
 local ok,v=pcall(go,cmd,count)
 if ok then return v end
 if cmd=="healing" then return "無法核對重塑紀錄，請確認無極在本圖並查看健康面板。" end
 if cmd=="inspect" then return "未能讀取雙丹資料，請核對無極及功法。" end
 if logbook.phase then return "驗收或扣款未核實，可能已用藥，勿重按。請讀回操作前的測試檔。" end
 if tostring(v):find("lua:",1,true) then return "服丹介面不支援，停止操作。"end
 return tostring(v)
end
-- One explicit local confirmation only. Pin the exact founder; all native
-- dosage, one-use, inventory, health and postcondition checks still apply.
function M:Confirmed65(n)
 if not n then return "無極未核，未開海。" end
 local ok,v=pcall(full,"bundle",n)
 if ok then return v end
 if logbook.phase then return "可能已用藥，請讀回測試副本，勿重按。" end
 if tostring(v):find("lua:",1,true) then return "開海介面未核。" end
 return tostring(v)
end
function M:OnSave()return {phase=logbook.phase,note=logbook.note,trace=logbook.trace,uid=logbook.uid,count=logbook.count,before=logbook.before,bundle=logbook.bundle,chart=logbook.chart,healed=logbook.healed}end
function M:OnLoad(d)logbook=d or {} token=nil end
function M:OnLeave()logbook={} token=nil end
