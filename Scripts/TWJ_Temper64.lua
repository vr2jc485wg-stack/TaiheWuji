-- Manual appointment or three locally authorised founders, memory-only plans. The game owns inventory, rolls and rewards.
local M=GameMain:NewMod("TWJ_Temper64")
local X=CS.XiaWorld
local method="BPQuenchingMethods_1"
local prefix="QuenchingLabel_"
local names={FengShuiSha="風水煞力",ShengMingLv1="生機精華",ShengMingLv2="生命本源",FengShuiLing="風水靈機",
 DaYaoYuanJing="大妖元精",JieMie="劫滅精華",TaiXu="太虛精華"}
local rules={base="百煉",ancestor="原祖化",mirror="先天返照",rage="狂氣化生",ruin="破滅之力",needed="秘體所需",hand="手選"}
local specific={mirror=prefix.."Lv3_O02_All",rage=prefix.."Lv2_O02_DaYaoYuanJing",ruin=prefix.."Lv4_A01_JieMieJingHua"}
local permits={}
for w in ("LeftEye RightEye LeftEar RightEar Nose Mouth Throat Brain Heart Liver Spleen Lung Kidney Stomach Intestines Spine "..
 "LeftShoulder LeftPostbrachium LeftForearm LeftHand RightShoulder RightPostbrachium RightForearm RightHand "..
 "LeftHumerus RightHumerus LeftRadiusAndUlna RightRadiusAndUlna LeftScapula RightScapula Skull Pelvis "..
 "LeftThighbone RightThighbone LeftTibia RightTibia LeftThigh RightThigh LeftCrus RightCrus "..
 "LeftFClawBone RightFClawBone LeftFClawFlesh RightFClawFlesh LeftBClawBone RightBClawBone LeftBClawFlesh RightBClawFlesh "..
 "LeftFHoof RightFHoof LeftBHoof RightBHoof LeftHorn RightHorn Chest Dorsum"):gmatch("%S+") do permits[w]=true end
local draft,session,timer,serial
local function safe(f,...)
 local ok,v=pcall(f,...)
 if ok then return v end
end
local function need(ok,why)
 if not ok then error({why},0) end
 return ok
end
local function reason(e)
 return type(e)=="table" and type(e[1])=="string" and e[1] or "遊戲介面未核，請查原版面板"
end
local function amount(x)
 return need(type(x)=="number" and x>=0 and x<1e10,"數值未核") and x
end
local function count(x)
 need(amount(x)%1==0,"數量未核")
 return x
end
local function title(v)
 need(type(v)=="string" and #v>0 and #v<=90 and not v:find("[%c<>%[%]]"),"顯示名未核")
 return v
end
local function world()
 if GameMain.IsLoading and GameMain:IsLoading() then return end
 return X.World.Instance.map
end
local function now() return amount(CS.UnityEngine.Time.realtimeSinceStartup) end
local function picker() return assert(GameMain:GetMod("TWJ_Pick64",true)) end
local function safeMode(n)
 return n.HealthState==assert(X.g_emNpcHealthState.Normal) and n.FightBody.IsFighting==false
  and n.InZhen==false and n.IsBrokenNeck==false and n.IsSleeping==false
end
local function idle()
 local g=CS.FairyGUI
 local root=g.GRoot.inst
 if CS.UnityEngine.Application.isFocused~=true or root.modalWaiting~=false or
    root.hasAnyPopup~=false or g.Stage.inst.touchCount~=0 then return false end
 local w=root:GetTopWindow()
 return w==nil or w==CS.Wnd_GameMain.Instance
end
local function members(map)
 local a=map.Things:GetPlayerActiveNpcs()
 local n=count(a.Count+0)
 need(n<=128,"名冊過長")
 local byid={}
 for i=0,n-1 do
  local m=a[i]
  local id=count(m.ID+0)
  need(id>0 and (not byid[id] or byid[id]==m),"名冊有重複編號")
  byid[id]=m
 end
 need(map==world() and n==a.Count+0,"名冊有變")
 return byid
end
local function owner(r,list)
 local n=r.n
 need(n and list[r.id]==n and n.ID+0==r.id and n.map==r.map and n.IsValid==true and n.IsDeath==false
  and n.IsPlayerThing==true and n.Camp==assert(X.Fight.g_emFightCamp.Player)
  and n.IsVistor==false and n.IsRent==false and n.IsInRemote==false and n.IsDisciple==true and n.GongKind==assert(X.g_emGongKind.Body),
  "請指定在本圖的本門體修")
 local p=n.PropertyMgr.Practice
 need(p==r.p and p.BodyPracticeData==r.bp and p.Gong.Name==r.law and p.CurStage.Name==r.stage and
  r.law:match("^Body_Gong_[1235]$"),"身分、功法或階段有變")
 if r.auto65 then
  need(GameMain:GetMod("TWJ_Founders",true):Identifies(n,r.story)==true,"創派弟子身分有變")
 end
end
local function own(r,list)
 owner(r,list)
 local n=r.n
 local bd=n.PropertyMgr.BodyData
 local a=bd:GetPart(r.part)
 need(a and a.Owner==n and a.def.Name==r.part and a.def.CantPractice==0 and amount(a.Integrity)>0 and
  bd:PartIsBroken(r.part)==false and count(a.Damages.Count+0)==0,"部位未能淬煉或有傷")
 local k=X.g_emBodyPartKind
 local v=a.def.Kind
 local kind=v==assert(k.Flesh) and "Flesh" or v==assert(k.Bone) and "Bone" or v==assert(k.Organ) and "Organ"
 local stage=tonumber(r.stage:match("^Stage([1-4])$"))
 need(kind and stage and stage>=({Flesh=1,Bone=2,Organ=3})[kind],"血肉需淬體、骨需洗髓、器官需脫胎")
 local cache=a.def.BPQLabelBaseCache
 local base=prefix.."Lv0_Base_"..kind
 if cache and cache~="" and cache~="BaseCache" then
  local key=need(cache:match("^BaseCache_(%a+)$"),"部位標籤池未核")
  base=prefix.."Lv0_"..key
 end
 need(not r.obj or (r.obj==a and r.kind==kind and r.base==base),"部位資料有變")
 r.obj,r.kind,r.base=a,kind,base
end
local function def(id)
 local d=X.PracticeMgr.Instance:GetBodyQuenchingLabelDef(id)
 need(d and d.Name==id and count(d.MaxLevel)>0,"詞條定義未核")
 return d
end
local function labels(r)
 local q=r.bp:GetQuenchingData(r.part)
 local slots=count(r.bp:GetPartMaxLabelCount(r.part))
 need(slots>0 and slots<=128,"部位欄位未核")
 local out,groups={},{}
 local used=q and count(q.ls.Count+0) or 0
 need(used<=slots,"部位欄位超額")
 for i=0,used-1 do
  local entry=q.ls[i]
  local id=entry.n
  local d=def(id)
  need(not out[id] and count(entry.l)>0 and entry.l<=d.MaxLevel,"舊詞條未核")
  out[id]=entry.l
  if d.Group and d.Group~="" then groups[d.Group]=id end
 end
 return out,groups,slots-used
end
local function canAdd(id,old,groups,free)
 local d=def(id)
 return (old[id] or 0)<d.MaxLevel and (old[id] or free>0)
  and (not d.Group or d.Group=="" or not groups[d.Group] or groups[d.Group]==id)
end
local function same(a,b)
 for k,v in pairs(a) do if b[k]~=v then return false end end
 for k,v in pairs(b) do if a[k]~=v then return false end end
 return true
end
local function target(r)
 if r.rule=="ancestor" then return prefix.."Lv4_"..r.kind:sub(1,1).."01_All" end
 if r.rule=="base" then return r.base end
 return specific[r.rule]
end
local function preflight(r)
 local bp=r.bp
 need(bp.DoQuenchingMap.Count==0 and bp:GetDoQuenchingData(r.part)==nil and bp:HasDidData()==false and
  bp:PartHasDidData(r.part)==false,"已有淬體或待選結果，先處理")
 local md=X.PracticeMgr.Instance:GetBodyQuenchingMethodDef(method)
 need(md and md.Name==method and md.RollCount==1 and md.CostScaleAddtion==0 and (not md.SpecialFlag or md.SpecialFlag=="")
  and bp:CheckQuenchingMethod(method)==true,"無極煉體未核")
 local old,groups,free=labels(r)
 local id=target(r)
 if r.rule=="needed" and free<=(old[r.base] and 0 or 1) then
  local possible=false
  for key in pairs(old) do
   if key~=r.base and canAdd(key,old,groups,free) and bp:CheckLabelNeed(r.part,key)==true then possible=true end
  end
  need(possible,"秘體詞條沒有可用欄位")
 end
 if id then
  need(canAdd(id,old,groups,free),"目標已滿、互斥或無空欄")
  need(id==r.base or old[id] or old[r.base] or free>=2,"不足兩欄容納百煉與新詞條")
 end
 need(old[r.base] or free>0,"未有百煉空欄")
 local itemcost=math.max(1,math.ceil(amount(bp:GetItemCost(r.part))))
 local cost=math.ceil(amount(bp:GetPracticeNeedCost(r.part)))
 local stock=count(bp:GetQuenchingItemCount(r.item))
 need(stock>=itemcost,"個人精華不足")
 local needs=r.n.Needs
 local k=assert(X.g_emNeedType.Practice)
 local energy=amount(needs:GetNeedValue(k))
 local entry=safe(function()return needs:GetNeed(k)end) or needs.m_mapNeeds[k]
 local max=amount(entry.MaxValue)
 need(max>0 and cost>0 and energy<=max and energy-cost>=max*0.2,"精元不足或將低於兩成")
 return {levels=old,stock=stock,itemcost=itemcost,cost=cost,energy=math.floor(energy),count=count(bp:GetPartQuenchingCount(r.part))}
end
-- Only actual native cards are ranked. No generated labels, rerolls, deletes, or replacements.
-- Keep a slot for the native base, ancestor and the part's signature skill.
-- Never re-roll. Decline a trade-off involving an unknown rare or blocked rare.
local function rank65(r,offers,old,groups,free)
 local k=r.kind:sub(1,1)
 local ancestor=prefix.."Lv4_"..k.."01_All"
 local purple=prefix.."Lv3_"..k.."01_All"
 local best,top,level,tie
 for i,v in ipairs(offers) do
  local id,lvl=v.id,count(v.lv)
  if lvl==0 or type(id)~="string" then return end
  local d=def(id)
  local family=id:match("^QuenchingLabel_Lv%d_([BFO])%d%d_")
  if (family and family~=k) or (id:find("^QuenchingLabel_Lv0_") and id~=r.base) then return end
  local needed=r.bp:CheckLabelNeed(r.part,id)==true
  local rare=count(d.Rate)>=9
  local value
  if id==ancestor then value=100
  elseif id==purple then value=90
  elseif rare then return
  elseif id==r.signature then value=80
  elseif needed and id~=r.base then value=70
  elseif old[id] and id~=r.base then value=65
  elseif id==prefix.."Lv2_"..k.."01_All" then value=55
  elseif k=="F" and id==prefix.."Lv1_F01_All" then value=54
  elseif k=="F" and id==prefix.."Lv2_F02_All" then value=52
  elseif k=="B" and (id==prefix.."Lv1_B01_All" or id==prefix.."Lv1_B02_All") then value=51
  elseif id==r.base then value=10 end
  local keep=0
  for _,targetId in ipairs({r.base,ancestor,r.signature}) do
   if id~=targetId and not old[targetId] then keep=keep+1 end
  end
  local valid=value and canAdd(id,old,groups,free) and (old[id] or free>keep)
   and (old[id] or 0)+lvl<=d.MaxLevel
  if not valid and rare and (old[id] or 0)<d.MaxLevel then return end
  if valid then
   if not best or value>top or (value==top and lvl>level) then
    best,top,level,tie=i,value,lvl,false
   elseif value==top and lvl==level and offers[best].id~=id then tie=true end
  end
 end
 if not tie then return best end
end
local function rank(r,offers)
 local old,groups,free=labels(r)
 if not same(old,r.before.levels) or #offers==0 or #offers>24 then return end
 if r.auto65 then return rank65(r,offers,old,groups,free) end
 local best,score,amountBest,tied
 for i,v in ipairs(offers) do
  local id,lvl=v.id,count(v.lv)
  if lvl<1 or type(id)~="string" then return end
  local wanted=id==target(r)
  if r.rule=="needed" then wanted=id~=r.base and r.bp:CheckLabelNeed(r.part,id)==true end
  if (wanted or id==r.base) and canAdd(id,old,groups,free) then
   local d=def(id)
   local bonus=(id~=r.base and not old[r.base]) and 1 or 0
   if (old[id] or free>bonus) and lvl+(old[id] or 0)<=d.MaxLevel then
    local priority=wanted and 2 or 1
    if not best or priority>score or (priority==score and lvl>amountBest) then
     best,score,amountBest,tied=i,priority,lvl,false
    elseif priority==score and amountBest==lvl and offers[best].id~=id then tied=true end
   end
  end
 end
 -- A named target must not silently lose an offer to the fallback, even at cap.
 if tied then return end
 if best and offers[best].id==r.base then
  for _,v in ipairs(offers) do
   if v.id~=r.base and (v.id==target(r) or r.bp:CheckLabelNeed(r.part,v.id)==true or def(v.id).Rate>=10) then return end
  end
 end
 return best
end
local function finish(r,msg)
 r.done,r.msg=true,msg
 if r==serial then serial=nil safe(function() picker():Reset() end) end
end
local function result(r)
 local old=r.before.levels
 local cur=labels(r)
 local countAfter=count(r.bp:GetPartQuenchingCount(r.part))
 local used=r.before.stock-count(r.bp:GetQuenchingItemCount(r.item))
 -- Some versions charge at start, others on completion. Never resubmit on mixed evidence.
 need(countAfter==r.before.count+1 and used>0 and used<=r.before.itemcost,"耗材或淬次未核，勿重按")
 local changed=false
 for key,v in pairs(old) do need(cur[key] and cur[key]>=v,"舊詞條變更") end
 for key,v in pairs(cur) do
  if v>(old[key] or 0) then
   changed=true
   need(key==r.base or (r.clicked and key==r.clicked),"另有詞條變動，交回手動")
  end
 end
 need(changed and (not r.clicked or (cur[r.clicked] or 0)>(old[r.clicked] or 0)),"未見選詞生效")
 r.doneCount=r.doneCount+1
 r.used=r.used+used
 local fallback=not r.clicked or r.clicked==r.base
 r.last=r.clicked and title(def(r.clicked).DisplayName) or "原版百煉"
 if r==serial then serial=nil picker():Reset() end
 r.clicked,r.pending,r.queue,r.before,r.gone=nil,nil,nil,nil,nil
 r.previous=cur
 if r.auto65 then
  r.history[r.part]=cur
  r.visits[r.part]=(r.visits[r.part] or 0)+1
  r.msg="已核"..r.last.."，再選部位"
  r.again=now()+1
  return
 end
 if r.doneCount>=r.max then return finish(r,"本次輪數已完成") end
 if target(r) and (cur[target(r)] or 0)>=def(target(r)).MaxLevel then return finish(r,"目標已滿") end
 if fallback and (r.material=="JieMie" or r.material=="TaiXu") then
  return finish(r,"稀有精華本輪只得百煉，已停")
 end
 r.msg="結果已核，等候下一輪"
end

local function matching(r,entry)
 return entry and entry.part==r.part and entry.item==r.item and entry.method==method and entry.loop==false
end
local function canStart(n)
 return safeMode(n) and n.CanDoAction==true and n.CanDoDiscipleWork==true and n.IsAbsorbLing==false
end
local function currentPlan(s,r)
 return session==s and not r.done and s.map==world() and s.plans[r.id]==r and now()<r.expiry
end
local function launch(s,r)
 if not canStart(r.n) then r.msg="等候健康、清醒及脫戰" return end
 if not safe(idle) then r.msg="等候主畫面" return end
 local cost=preflight(r)
 need(same(r.previous,cost.levels),"部位詞條已變")
 need(cost.itemcost<=r.unit and cost.cost<=r.energyCap,"每輪費用已升，請再確認")
 need(cost.itemcost+r.used<=r.budget,"超出精華預算")
 own(r,members(r.map))
 need(currentPlan(s,r) and canStart(r.n) and idle(),"環境已變")
 -- Mark the attempt before calling into the game. No automatic retry after an exception.
 r.before=cost
 r.msg="淬體指令待核實"
 local ok,answer=pcall(function()return r.bp:BeginBodyQuenching(r.obj,r.item,method,false,"")end)
 need(ok and answer~=false,"下達未核，勿重按")
 local entry=r.bp:GetDoQuenchingData(r.part)
 need(matching(r,entry) and r.bp.DoQuenchingMap.Count==1,"新隊列未核，勿重按")
 r.queue=entry
 r.msg="已排一輪，等待原版淬體"
end
local function pending(r)
 local bp=r.bp
 if bp:HasDidData()==false then
  need(bp:PartHasDidData(r.part)==false,"待選結果不一致")
  return nil
 end
 need(bp:PartHasDidData(r.part)==true,"其他部位有待選結果")
 local all=bp.DidQueching
 local list=all[r.part]
 need(all.Count==1 and list and list.Count==1,"待選結果超出一筆")
 local row=list[0]
 need(row.i==r.item and row.m==method and type(row.s)=="number" and row.s%1==0 and
  (not r.pending or (r.pending==row and row.s==r.observed)),"待選結果不符")
 return row
end
local function observe(s,r,t)
 local bp=r.bp
 local entry=bp:GetDoQuenchingData(r.part)
 if entry then
  need(entry==r.queue and matching(r,entry) and bp.DoQuenchingMap.Count==1 and
   not r.pending and not r.clicked and not r.gone,"隊列已變，不再續排")
  return
 end
 need(bp.DoQuenchingMap.Count==0,"已有其他排程")
 local row=pending(r)
 if row then
  need(not r.gone,"結果已改變")
  r.pending,r.observed=row,row.s
  if r.rule=="hand" then return finish(r,"本輪待手選，請開淬體結果") end
  if r.clicked then
   if t-r.clickTime>8 then return finish(r,"選詞未核，請手選，勿重按") end
   return
  end
  if not safeMode(r.n) then r.msg="待選，等候脫戰及清醒" return end
  -- Only the plan owning the foreground result may use the shared click latch.
  local pm=picker()
  if safe(pm.IsTarget,pm,r.n,r.part)~=true then
   r.msg="待選，請開該部位淬體結果"
   return
  end
  if serial~=r then
   if serial and serial.clicked then r.msg="等候前一筆結果" return end
   pm:Reset()
   serial=r
  end
  local status,msg,id=pm:Try(r.n,r.part,function(offers)
   if not currentPlan(s,r) or not safeMode(r.n) or pending(r)~=row or bp.DoQuenchingMap.Count~=0 then return end
   own(r,members(r.map))
   return rank(r,offers)
  end,r.auto65 and r.kind or nil)
  r.msg=msg
  if status=="clicked" then r.clicked=assert(id) r.clickTime=t
  elseif status=="hold" then finish(r,msg.."，請手選") end
  return
 end
 if r.pending and not r.clicked then return finish(r,"待選結果已由其他操作處理") end
 if not r.gone then r.gone=t return end
 if t-r.gone>=0.7 then result(r) end
end
local function stopTimer()
 local old=timer
 timer=nil
 if old then safe(function()old.device:Remove(old.callback) end) end
end
local function reset()
 draft,session,serial=nil,nil,nil
 stopTimer()
 safe(function()picker():Reset()end)
end
-- v65. Each founder owns one independent trajectory. A stage change,
-- an outside order or a foreign card never transfers a pending receipt.
local team65={{76018204,"無山"},{76018209,"無天"},{76018207,"無渡"}}
local limbs65={"LeftHumerus","LeftRadiusAndUlna","LeftThighbone","LeftTibia",
 "RightThighbone","RightTibia","LeftPostbrachium","LeftForearm",
 "LeftThigh","LeftCrus","RightThigh","RightCrus",
 "RightHumerus","RightRadiusAndUlna","RightPostbrachium","RightForearm"}
local function candidate65(r,key,list,index)
 local z={auto65=true,story=r.story,n=r.n,id=r.id,map=r.map,law=r.law,stage=r.stage,
  bp=r.bp,p=r.p,part=key,rule="auto"}
 own(z,list)
 local old,groups,free=labels(z)
 local isLeg=key:find("Thigh") or key:find("Tibia") or key:find("Crus")
 z.signature=prefix..(z.kind=="Bone" and (isLeg and "Lv1_B02_All" or "Lv1_B01_All")
    or (isLeg and "Lv1_F01_All" or "Lv2_F01_All"))
 local anc=prefix.."Lv4_"..z.kind:sub(1,1).."01_All"
 local needed=(old[z.base] and 0 or 1)+(old[anc] and 0 or 1)+(old[z.signature] and 0 or 1)
 if free<needed or not canAdd(z.base,old,groups,free) then return end
 -- Native caches link Sha to both bone skills and arm blood growth,
 -- Ling to leg flesh and purple traits. Consume only own common supplies.
 local preferSha=(z.kind=="Bone" or not isLeg) and (old[z.signature] or 0)<9
 local stock=preferSha and {"FengShuiSha","FengShuiLing","ShengMingLv1"}
    or {"FengShuiLing","ShengMingLv1","FengShuiSha"}
 local cost=math.max(1,math.ceil(amount(z.bp:GetItemCost(key))))
 for _,v in ipairs(stock) do
  local item="Item_BodyPractice_"..v
  local available=safe(function()return count(z.bp:GetQuenchingItemCount(item))end)
  if available and available>=cost then z.material,z.item=v,item break end
 end
 if not z.item then return false end
 z.where=title(z.obj.def.DisplayName)
 z.previous=old
 -- Unworked limbs with a missing ancestor first, then the next weakest
 -- native arm / shield component. Rotate after every verified receipt.
 z.priority=(old[anc] and 10000 or 0)+(r.visits[key] or 0)*128+
  math.min(4,old[z.signature] or 0)*20+index
 return z
end
local function select65(r,list)
 local best,short
 for i,k in ipairs(limbs65) do
  local ok,q=pcall(candidate65,r,k,list,i)
  if ok and q and (not best or q.priority<best.priority) then best=q
  elseif ok and q==false then short=true end
 end
 if not best then
  r.msg=short and "等候本人常用精華" or "無可核部位或空欄"
  return false
 end
 if r.history[best.part] then need(same(r.history[best.part],best.previous),"詞條已被改動") end
 for k,v in pairs(best) do r[k]=v end
 return true
end
local function empty65(a) return a==nil or count(a.Count+0)==0 end
local function cross65(s,r,t)
 local p=r.p
 if r.tried then
  if t-r.tried>180 then return finish(r,"突破待核，不重試") end
  r.msg="已請原版突破，等候境界"
  return
 end
 local a,b=p.CurStage,p.NextStage
 local neck=p.CurNeck
 local location=count(r.n.Key)
 local from=r.stage=="Stage1" and 1 or 2
 need(location>0 and a.Name=="Stage"..from and a.Level==from*3 and b and b.Name=="Stage"..(from+1) and
  b.Level==from*3+3 and neck and neck.Kind==assert(X.g_emGongBottleNeckType.Chance)
  and neck.AddModifier=="Gong_Body_"..from and tonumber(neck.SuccessChange)==1
  and neck.Location==1 and neck.ThunderValue==0 and empty65(neck.ItemCost)
  and empty65(neck.ResourceCost) and empty65(neck.Damages)
  and (not neck.Story or neck.Story=="") and (not neck.FailModifier or neck.FailModifier==""),
  "境界或突破條件未核")
 -- Require the native default estimate and the one-attempt estimate at
 -- the disciple's actual location to agree. Never round a displayed %.
 if p:CheckNeckCondition()~=true or p:HaveCloud()~=false or
    p:GetBrokenRate(0,0)~=1 or p:GetBrokenRate(1,0)~=1 or p:GetBrokenRate(1,location)~=1 then
  r.msg="等候無劫、成功率全滿"
  return
 end
 owner(r,members(r.map))
 need(currentPlan(s,r) and canStart(r.n) and idle() and p.TouchNeck==true and
  r.n.Key==location and p.CurNeck==neck and p.NextStage==b and r.bp:HasDidData()==false and
  r.bp.DoQuenchingMap.Count==0,"突破前狀態有變")
 r.tried=t
 need(p:TryBrokenNeck(1)==true,"原版突破未核，不重試")
 r.msg="已請原版突破，等候境界"
end
local function cycle65(s,r,list,t,allow)
 local stage=r.p.CurStage.Name
 if stage~=r.stage then
  if stage=="Stage3" or stage=="Stage4" then return finish(r,"已達脫胎，停管") end
  need(not r.before and r.stage=="Stage1" and stage=="Stage2" and r.tried,"境界改變，停管")
  r.stage,r.tried=stage,nil
 end
 owner(r,list)
 if r.before then
  own(r,list)
  return observe(s,r,t)
 end
 if not allow or t<r.again then return end
 if not canStart(r.n) then r.msg="等候清醒、脫戰或突破完成" return end
 if not safe(idle) then r.msg="等候主畫面" return end
 r.again=t+3
 if r.bp:HasDidData()~=false or r.bp.DoQuenchingMap.Count~=0 then
  r.msg="等候原有隊列或待選卡"
  return
 end
 if r.tried or r.p.TouchNeck==true then return cross65(s,r,t) end
 need(r.p.TouchNeck==false,"瓶頸未核")
 if not select65(r,list) then return end
 local ok,e=pcall(preflight,r)
 if not ok then r.msg=reason(e) return end
 r.unit,r.energyCap,r.budget=e.itemcost,e.cost,r.used+e.itemcost
 need(r.p.TouchNeck==false,"已碰瓶頸")
 launch(s,r)
end
local function run(s,allowStart)
 local t=now()
 if s.map~=world() or t<s.last then return reset() end
 s.last=t
 if t<s.due then return end
 s.due=t+0.4
 local list=members(s.map)
 local running=false
 for _,key in ipairs(s.order65 or {}) do
  -- The array fixes priority without serialising work across disciples.
  local r=s.plans[key]
  if not r.done then
   local ok,e=pcall(function()
    if t>=r.expiry then return finish(r,"時間已到，請查原版隊列") end
    cycle65(s,r,list,t,allowStart)
   end)
   if not ok then finish(r,reason(e)) end
   if session~=s then return end
   if not r.done then running=true end
  end
 end
 for _,r in pairs(s.plans) do
  if not r.auto65 and not r.done then
   local ok,e=pcall(function()
    if t>=r.expiry then return finish(r,"時間已到，請查原版隊列") end
    own(r,list)
    if r.before then observe(s,r,t)
    elseif allowStart then launch(s,r) end
   end)
   if not ok then finish(r,reason(e)) end
   if session~=s then return end
   if not r.done then running=true end
  end
 end
 if not running then s.finished=true stopTimer() end
end
local function pump(s,allowStart)
 if s.busy or s~=session then return end
 s.busy=true
 local ok=pcall(run,s,allowStart)
 if not ok then
  for _,r in pairs(s.plans) do if not r.done then finish(r,"計時或名冊未核") end end
  s.finished=true
  stopTimer()
 end
 s.busy=false
end
local function watch(s)
 if timer then return end
 local gui=CS.FairyGUI
 local token={device=assert(gui.Timers.inst)}
 local function fire()
  -- A UI-only tick can handle a matching result during an event pause.
  -- Only a positive simulation step may enqueue a new order.
  if timer~=token or s~=session or s.busy then return end
  if safe(function()return CS.FairyGUI.GRoot.inst:GetTopWindow():GetType().Name end)~="Wnd_BodyRollLabel" then return end
  pump(s,false)
 end
 token.callback=safe(function()return gui.TimerCallback(fire)end) or fire
 timer=token
 local ok,v=pcall(function()return token.device:Add(0.45,0,token.callback)end)
 if not ok or v==false then stopTimer() end
end
function M:OnStep(dt)
 local s=session
 if not s then return end
 if s.map~=safe(world) then return reset() end
 if type(dt)=="number" and dt>=0 and dt<1e9 and not s.finished then pump(s,dt>0) end
end

local function plan(n,part,map,t)
 need(n and permits[part],"請從寶庫「修行託管」指定體修")
 local p=n.PropertyMgr.Practice
 local r={map=map,n=n,id=count(n.ID+0),p=p,stage=p.CurStage.Name,law=p.Gong.Name,bp=p.BodyPracticeData,
  part=part,created=t,name=title(n:GetName()),doneCount=0,used=0}
 own(r,members(map))
 r.where=title(r.obj.def.DisplayName)
 return r
end
local function detail(r)
 if r.auto65 then
  return table.concat({r.name.."　"..(r.done and "已停" or "自動至脫胎"),r.where or "自選部位",
   (names[r.material] or "本人精華").."　合共 "..r.used.." 份",
   "已核 "..r.doneCount.." 輪　"..(r.last or ""),r.msg},"\n")
 end
 local note=r.done and "已停" or "託管中"
 return table.concat({r.name.."　"..r.where.."　"..note,
  names[r.material].."　"..rules[r.rule].."　已核 "..r.doneCount.."/"..r.max,
  "已核消耗 "..r.used.."/"..r.budget.."　"..(r.last or "尚無詞條回執"),
  r.msg or "待核", "中止不會取消已交原版的單輪。"},"\n")
end
local function control(op,n)
 local map=need(world(),"請先完成讀檔")
 local t=now()
 if session and (session.map~=map or t<session.last) then reset() end
 local s=session
 if op=="stopAll" then
  draft=nil
  if s then
   for _,r in pairs(s.plans) do if not r.done then finish(r,"已停止續排及選詞") end end
   stopTimer()
   s.finished=true
  end
  return "體修託管已停。已交原版的單輪及未選結果請自行核對。"
 end
 if op=="report" or op=="next" then
  if not s then return "尚無體修託管。" end
  local ids={}
  for id in pairs(s.plans) do ids[#ids+1]=id end
  table.sort(ids)
  if op=="next" then s.index=s.index%#ids+1 end
  return detail(s.plans[ids[s.index]])
 end
 need(n,"請指定本門弟子")
 local id=count(n.ID+0)
 local old=s and s.plans[id]
 if op=="status" or op=="stop" then
  if op=="stop" and draft and draft.n==n then draft=nil end
  if not old or n~=old.n then return "這名弟子沒有體修計劃。" end
  if op=="stop" and not old.done then finish(old,"已停止續排及選詞") end
  return detail(old)
 end
 if s and s.order65 then
  need(s.finished,"三人託管中，請先停管")
  session=nil s=nil
 end
 need(not old or old.done,"已有計劃，請先查進度")
 local part=op:match("^part:(%w+)$")
 if part then
  draft=nil
  draft=plan(n,part,map,t)
  return true
 end
 local d=draft
 need(d and d.n==n and d.map==map and d.id==id and t>=d.created and t-d.created<300,"請重新選擇弟子及部位")
 own(d,members(map))
 local material=op:match("^item:(%w+)$")
 if material then
  need(names[material] and material~="FengShuiSha","精華未核")
  d.reviewed,d.estimate=nil,nil
  d.material,d.item,d.rule=material,"Item_BodyPractice_"..material,nil
  return true
 end
 need(d.material,"請先選個人精華")
 local rule=op:match("^rule:(%w+)$")
 if rule then
  d.rule,d.estimate,d.reviewed=nil,nil,nil
  need(rules[rule],"詞條策略未核")
  need((rule~="mirror" and rule~="rage") or d.kind=="Organ","此詞條只適用器官")
  need(rule~="ruin" or d.material=="JieMie","破滅之力請選劫滅精華")
  d.rule=rule
  local ok,e=pcall(preflight,d)
  if not ok then d.rule=nil error(e,0) end
  d.estimate=e
  return true
 end
 need(d.rule and d.estimate,"請先選詞條策略")
 local e=preflight(d)
 need(same(e.levels,d.estimate.levels) and e.itemcost<=d.estimate.itemcost and e.cost<=d.estimate.cost,
  "預算或詞條已有變化，請重新設定")
 if op=="resume" then
  need(d.reviewed,"未有已預覽計劃，請先選擇部位")
  return true
 end
 if op=="preview" then
  d.reviewed=true
  return table.concat({d.name.."　"..d.where.."　無極煉體",
   names[d.material].." "..e.stock.."　每輪估 "..e.itemcost,
   "精元 "..e.energy.."　每輪估 "..e.cost,"選詞 "..rules[d.rule].."　未執行",
   "五分鐘內從同一弟子續開。"},"\n")
 end
 local max=({one=1,five=5,twenty=20})[op]
 need(max and (max==1 or d.rule~="hand"),"手選只可單輪")
 local pm=picker()
 need(pm.Try and pm.Reset and pm.IsTarget,"選詞模組未載入")
 if not s then s={map=map,last=t,due=t,index=1,plans={}} end
 local active=0
 for _,r in pairs(s.plans) do if not r.done then active=active+1 end end
 need(active<8,"最多同時託管八名體修")
 d.max,d.expiry,d.unit,d.energyCap=max,t+14400,e.itemcost,e.cost
 d.previous,d.budget=e.levels,math.min(e.stock,max*e.itemcost)
 d.msg="已啟用，關窗後讓時間運行"
 draft=nil
 s.plans[id],s.finished,session=d,false,s
 safe(watch,s)
 return detail(d)
end
function M:Button(op,n)
 local ok,msg=pcall(control,op,n)
 if ok then return msg end
 return reason(msg).."。未開新計劃。"
end
local function auto65(op)
 local map=need(world(),"請先完成讀檔")
 local t=now()
 if session and (session.map~=map or t<session.last) then reset() end
 local s=session
 if op=="stop" then
  if s and s.order65 then return control("stopAll") end
  return "沒有三人體修託管"
 end
 if op=="start" then
  if s and not s.finished then
   if not s.order65 then return "體修已有指定計劃，請先停管" end
  else
   local f=need(GameMain:GetMod("TWJ_Founders",true),"創派資料未載入")
   local byid=members(map)
   s={map=map,last=t,due=t,index=1,plans={},order65={},team65={}}
   for i,w in ipairs(team65) do
    local who
    for _,n in pairs(byid) do
     if f:Identifies(n,w[1]) then
      need(not who,"創派弟子重複")
      who=n
     end
    end
    local row={name=w[2],done=true,msg="未在場或不符"}
    s.team65[i]=row
    if who then
     local ok=pcall(function()
      local p=who.PropertyMgr.Practice
      row.auto65,row.id,row.story,row.p,row.n,row.map=true,count(who.ID+0),w[1],p,who,map
      row.bp,row.law,row.stage=p.BodyPracticeData,p.Gong.Name,p.CurStage.Name
      owner(row,byid)
      if row.stage=="Stage3" or row.stage=="Stage4" then row.msg="已達脫胎" return end
      need((row.stage=="Stage1" or row.stage=="Stage2") and row.bp,"境界待核")
      row.doneCount,row.used,row.expiry,row.again,row.history,row.visits=0,0,t+14400,t,{},{}
      row.done,row.msg=false,"關窗後運行"
     end)
     if ok and not row.done then
      need(not s.plans[row.id],"同一弟子重複")
      s.plans[row.id]=row s.order65[#s.order65+1]=row.id
     end
    end
   end
   if #s.order65>0 then
    need(map==world() and picker().Try,"託管介面待核")
    draft=nil session=s safe(watch,s)
   end
  end
 else need(op=="status","未知指令") end
 if not s or not s.team65 then return "未開三人體修託管" end
 local rows={}
 for i,r in ipairs(s.team65) do
  local place=r.where and (r.where.." ") or ""
  rows[i]=r.name.." "..(r.done and "停 " or "")..place..(r.doneCount and r.doneCount.."輪 " or "")..r.msg
 end
 return table.concat(rows,"\n")
end
function M:Auto65(op)
 local ok,msg=pcall(auto65,op)
 if ok then return msg end
 return "體修："..reason(msg)
end
M.OnLoad,M.OnAfterLoad,M.OnLeave=reset,reset,reset
