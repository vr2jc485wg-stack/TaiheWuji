-- Local session only. Change the game's practice preference and verify it.
-- No forced jobs, learned skills or forced breakthroughs. Only an explicit
-- local "sea" confirmation delegates to the existing full course.
local M=GameMain:NewMod("TWJ_Qi64")
local X=CS.XiaWorld
local session
local function safe(f,...)
 local ok,v=pcall(f,...)
 if ok then return v end
end
local function current()
 if GameMain.IsLoading and GameMain:IsLoading() then return nil end
 return X.World.Instance.map
end
local function unity() return CS.UnityEngine.Time.realtimeSinceStartup end
local function wall() return os.time() end
local function now(clock)
 local v=safe(clock)
 if type(v)=="number" and v>=0 and v<1e12 then return v end
end
local function clearUI()
 local root=CS.FairyGUI.GRoot.inst
 if CS.UnityEngine.Application.isFocused~=true or CS.FairyGUI.Stage.inst.touchCount~=0
  or root.modalWaiting~=false or root.hasAnyPopup~=false then return false end
 local w=root:GetTopWindow()
 return w==nil or w==CS.Wnd_GameMain.Instance
end
local function title(n)
 local a=n:GetName()
 if type(a)~="string" then return end
 a=a:gsub("[%c%[%]<>]","")
 local count=0
 for i in a:gmatch("()[^\128-\191]") do
  count=count+1
  if count>8 then return a:sub(1,i-1).."…" end
 end
 if count>0 then return a end
end
-- Reject incomplete or ambiguous rosters. A new object reusing an ID never
-- inherits authorization, even if the same name, law and stage are present.
local function roster(map)
 local list=map.Things:GetPlayerActiveNpcs()
 local count=list.Count+0
 assert(count>=0 and count<=128 and count%1==0)
 local members={}
 for i=0,count-1 do
  local n=list[i]
  local id=n.ID+0
  assert(id>0 and id%1==0 and (not members[id] or members[id]==n))
  members[id]=n
 end
 assert(count==list.Count+0 and map==current())
 return members
end
local function own(n)
 return n.IsValid==true and n.IsDeath==false and n.IsPlayerThing==true and
  n.IsVistor==false and n.IsRent==false and n.IsInRemote==false and n.IsDisciple==true
  and n.Camp==assert(X.Fight.g_emFightCamp.Player) and n.GongKind==assert(X.g_emGongKind.Dao)
end
local function retire(r,why)
 r.done,r.reason=true,why
end
local function check(r)
 local n,p=r.n,r.p
 if not own(n) or n.ID+0~=r.id or n.PropertyMgr.Practice~=p then return "身分有變" end
 if p.Gong.Name~=r.law or p.CurStage.Name~=r.stage or p.GongStateLevel~=r.realm then return "功法或階段有變" end
 if r.realm==assert(X.g_emGongStageLevel.God2) then return "境界不適用" end
 if p.PracticeMode~=r.expected then return "模式已被更改" end
 if (p.TouchNeck~=false and not (r.role and p.TouchNeck==true)) or n.IsBrokenNeck~=false then return "瓶頸或突破待核" end
 if r.law=="Gong_13_None" and p.YinDaoHang~=0 then return "兩儀陰道行非零或未核" end
end
local function admit(n,id,role)
 if not own(n) then return end
 local p=n.PropertyMgr.Practice
 local modes=X.g_emPracticeBehaviourKind
 local mode=p.PracticeMode
 if mode~=assert(modes.None) and mode~=assert(modes.Practice) and mode~=assert(modes.Quiet) then return end
 local law,stage=p.Gong.Name,p.CurStage.Name
 assert(type(law)=="string" and law:match("^Gong_%d+_") and type(stage)=="string" and stage:match("^Stage%d+$"))
 local r={n=n,id=id,role=role,p=p,law=law,stage=stage,realm=assert(p.GongStateLevel),before=mode,expected=mode,
  name=safe(title,n) or ("弟子 "..id),reason="待檢查"}
 local why=check(r)
 if why and not (role and n.IsBrokenNeck==true) then retire(r,why) end
 return r
end
local function begin(single,target)
 local map=assert(current())
 local clock=now(unity) and unity or wall
 local t=assert(now(clock))
 local s={map=map,clock=clock,last=t,due=t,expires=t+14400,rows={},pos=0,head="等候關窗"}
 local members=roster(map)
 for id,n in pairs(members) do
  if not single or n==target then
   local ok,r=pcall(admit,n,id)
   if ok and r then s.rows[#s.rows+1]=r
   elseif not ok and safe(own,n) then
    s.rows[#s.rows+1]={id=id,name=safe(title,n) or ("弟子 "..id),done=true,reason="修行資料未核"}
   end
  end
 end
 table.sort(s.rows,function(a,b) return a.id<b.id end)
 assert(map==current())
 return s
end
local function idle(n)
 if n.FightBody.IsFighting~=false or n.InZhen~=false then return "戰鬥或陣法待核" end
 if n.HealthState~=assert(X.g_emNpcHealthState.Normal) or n.IsSleeping~=false
  or n.IsAbsorbLing~=false or n.CanDoAction~=true or n.CanDoDiscipleWork~=true then return "健康或行動待核" end
end
local function mind(n)
 local k=X.g_emNeedType.MindState
 local v=k~=nil and safe(function() return n.Needs:GetNeedValue(k) end) or nil
 if v==nil then v=n.Needs:GetNeedValue("MindState") end
 assert(type(v)=="number" and v>-1e6 and v<1e6)
 return v
end
-- 65: two individual goals. Match the mod's backstories first (supports
-- renamed founders); a fallback needs the exact familiar name AND law.
local targets={
 {name="提拉米蘇",alias="提拉米苏",story=200189,law="Gong_2_Mu"},
 {name="無極",alias="无极",story=76018202,law="Gong_13_None"}
}
local function identify(n)
 if not own(n) then return end
 local f=safe(function()return GameMain:GetMod("TWJ_Founders",true) end)
 for i,t in ipairs(targets) do
  if f and safe(function()return f:Identifies(n,t.story)end)==true then return i end
 end
 local name=safe(function()return n:GetName() end)
 for i,t in ipairs(targets) do
  if name==t.name or name==t.alias then return i end
 end
end
local function findRoles(members)
 local found={}
 for _,n in pairs(members) do
  local i=identify(n)
  if i then
   if found[i]~=nil then found[i]=false else found[i]=n end
  end
 end
 return found
end
local function begin65()
 local map=assert(current())
 local clock=now(unity) and unity or wall
 local t=assert(now(clock))
 local s={map=map,clock=clock,last=t,due=t,expires=t+14400,rows={},pos=0,auto=true,head="待關窗"}
 local found=findRoles(roster(map))
 for i,goal in ipairs(targets) do
  local n=found[i]
  local r=n and safe(admit,n,n.ID+0,i)
  if r and r.law==goal.law then
   r.name=goal.name
  else
   local why=n==false and "重名未接管" or n and "功法或模式不符" or "不在本圖"
   r={name=goal.name,reason=why,done=true}
  end
  s.rows[i]=r
 end
 assert(map==current())
 return s
end
local function validValue(v)
 return type(v)=="number" and v>=0 and v<1e12
end
local function energy(n,r)
 local k=assert(X.g_emNeedType.Practice)
 local v=n.Needs:GetNeedValue(k)
 local cap=safe(function()return n.Needs:GetNeed(k).MaxValue end)
     or safe(function()return n.Needs.m_mapNeeds[k].MaxValue end)
 if not validValue(v) then return nil end
 if cap~=nil and (not validValue(cap) or cap<=0 or v>cap+0.01) then return nil end
 -- Allow food to replenish the reserve before returning to practice.
 r.refill=(cap and v<=cap*(r.refill and 0.15 or 0.05)) or v<=0
 return not r.refill
end
local function neckLabel(p)
 local b=p.CurNeck
 local a=assert(X.g_emGongBottleNeckType)
 if not b or b.Kind==nil then return "瓶頸待核" end
 if b.Kind==a.Gold then return "結丹待選" end
 if b.Kind==a.Explore then return "待歷練" end
 if b.Kind==a.Work then return "待外門參悟" end
 if b.Kind==a.Chance then
  if b.ResourceCost and b.ResourceCost.Count>0 then return "突破有消耗" end
  if b.Damages and b.Damages.Count>0 then return "突破有傷險" end
  return "待選址突破"
 end
 return "突破待核"
end
local function prepare65(s,r)
 local n,p=r.n,r.p
 if s.found[r.role]~=n then return retire(r,"身分未核") end
 if not own(n) or n.ID+0~=r.id or p~=n.PropertyMgr.Practice or p.Gong.Name~=r.law then return retire(r,"身分或功法有變") end
 local stage,realm=p.CurStage.Name,p.GongStateLevel
 local rank=tonumber(stage:match("^Stage(%d+)$"))
 local prev=tonumber(r.stage:match("^Stage(%d+)$"))
 if not rank or rank<1 or rank>5 or rank<prev or rank>prev+1 or realm==nil then return retire(r,"境界有變") end
 local levels=X.g_emGongStageLevel
 if realm==assert(levels.God2) then return retire(r,"已在世仙人") end
 if r.role==2 and (rank>3 or realm==levels.Dan2 or realm==levels.God) then return retire(r,"已過結丹") end
 if n.IsBrokenNeck~=false then r.reason="突破中或未核" return end
 -- Re-enter after a player-completed bottleneck if still on the identical
 -- object, same law and unmodified mode. Never bypass the original ceremony.
 r.stage,r.realm=stage,realm
 local why=check(r)
 if why then return retire(r,why) end
 if r.role==1 then
  if realm==assert(levels.God) then s.reached=true end
  local current=safe(function()return p.StageValue end)
  local limit=safe(function()return p.CurStage.Value end)
  if validValue(current) and validValue(limit) and limit>0 and current<=limit then
   r.progress="第"..rank.."階 "..math.floor(100*current/limit).."%"
  else r.progress=nil end
 end
 if idle(n) then r.reason="等候空閒" return end
 if s.closing then return r.before end
 local modes=X.g_emPracticeBehaviourKind
 local quiet,practice=assert(modes.Quiet),assert(modes.Practice)
 if r.role==1 and s.reached then return quiet,"元神已達",true end
 local atNeck=p.TouchNeck
 local neck=atNeck and (safe(neckLabel,p) or "瓶頸待核")
 local v=mind(n)
 r.mind=math.floor(v)
 local ok=energy(n,r)
 if r.role==2 then
  local cur,cap=p.AccumulativeLing,p:GetMaxAccumulativeLing()
  if not validValue(cur) or not validValue(cap) or cap<=0 then r.reason="鼎爐未核" return end
  r.furnace=math.floor(cur).."/"..math.floor(cap)
  if cur~=r.lastLing or r.expected~=practice or v<=50 or not ok then
   r.lastLing,r.lastChange=cur,s.last
  end
  if cur>=cap and (not s.reached or atNeck) then
   return quiet,atNeck and neck or "爐滿候元神"
  end
  r.fill=cur<cap
 elseif atNeck then
  return quiet,neck
 end
 if ok==nil then r.reason="精元未核" return end
 if not ok then return quiet,"回精" end
 if v<=50 or (v<90 and r.expected~=practice) then return quiet,"調心" end
 if r.role==2 and r.fill then
  local action=(s.last-r.lastChange>=120) and "爐未升" or "練爐"
  return practice,neck and (action.."·"..neck) or action
 end
 return practice,"修煉"
end
local function autoText(s)
 local lines={}
 for i,r in ipairs(s.rows) do
  local label=r.done and r.reason or s.closing and "待還原" or s.head~="執行中" and s.head or r.reason
  local value=r.furnace or r.progress
  lines[i]=r.name.." "..label..(value and " "..value or "")
 end
 return table.concat(lines,"\n")
end
local function stepOne(s,r,members)
 if r.role and not s.closing and safe(function()return r.n.IsInRemote end)==true then r.reason="等候回門" return end
 local target,label,finish
 if r.role then
  if members[r.id]~=r.n then return retire(r,"離圖或身分有變") end
  target,label,finish=prepare65(s,r)
  if target==nil then return end
 else
  if members[r.id]~=r.n then return retire(r,"離圖或身分有變") end
  local why=check(r)
  if why then return retire(r,why) end
  local busy=idle(r.n)
  if busy then r.reason=busy return end
  target=r.expected
  if s.closing then
   target=r.before
  else
   local v=mind(r.n)
   r.mind=math.floor(v)
   local modes=X.g_emPracticeBehaviourKind
   if v>=90 then target=assert(modes.Practice)
   elseif v<=50 or target==modes.None then target=assert(modes.Quiet) end
  end
 end
 if target~=r.expected then
  -- Repeat authorization immediately before the sole write. A partial or
  -- unverified call must not be retried or undone against uncertain state.
  if session~=s or s.map~=current() or not clearUI() then return end
  local t=now(s.clock)
  if not t or t<s.last or t>=(s.restoreUntil or s.expires) then return end
  if check(r) or idle(r.n) then return end
  local ok,ret=pcall(function() return r.p:ChangeMode(target) end)
  if not ok or ret==false or r.p.PracticeMode~=target then return retire(r,"切換未核，已停") end
  r.expected=target
 end
 if s.closing then return retire(r,"已還原") end
 if finish then return retire(r,label) end
 if label then r.reason=label return end
 r.reason=target==X.g_emPracticeBehaviourKind.Practice and "修煉" or "調心"
end
local function activeCount(s)
 local count=0
 for _,r in ipairs(s.rows) do if not r.done then count=count+1 end end
 return count
end
local function close(s,why,t)
 if s.closing or activeCount(s)==0 then return end
 s.closing,s.restoreUntil,s.due,s.head=why,t+60,t,"待安全還原"
 for _,r in ipairs(s.rows) do
  if not r.done and r.before==r.expected then retire(r,"原模式未改") end
 end
end
local function release(s)
 for _,r in ipairs(s.rows) do r.n,r.p=nil,nil end
 s.map,s.found=nil,nil
end
local function update(s)
 if activeCount(s)==0 then release(s) return end
 if current()~=s.map then session=nil return end
 local t=now(s.clock)
 if not t or t<s.last then
  for _,r in ipairs(s.rows) do if not r.done then retire(r,"計時異常，請核對模式") end end
  release(s)
  return
 end
 s.last=t
 if t>=s.expires then close(s,"到時已停",t) end
 if s.closing and t>=s.restoreUntil then
  for _,r in ipairs(s.rows) do if not r.done then retire(r,"未還原，請核對模式") end end
  release(s)
  return
 end
 if t<s.due then return end
 s.due=t+1
 if safe(clearUI)~=true then s.head="等候關窗或介面未核" return end
 local members=roster(s.map)
 if s.auto then s.found=findRoles(members) end
 s.head=s.closing and "待安全還原" or "執行中"
 for _,r in ipairs(s.rows) do
  if session~=s then return end
  if not r.done and not pcall(stepOne,s,r,members) then retire(r,"讀取未核，已停") end
 end
 s.found=nil
 if activeCount(s)==0 then release(s) end
end
function M:OnStep(dt)
 local s=session
 if not s or not s.map or s.busy or type(dt)~="number" or not (dt>0 and dt<1e9) then return end
 s.busy=true
 if not pcall(update,s) then
  for _,r in ipairs(s.rows) do if not r.done then retire(r,"名冊未核，已停") end end
  release(s)
 end
 s.busy=false
end
local function summary(s)
 if s.auto then return autoText(s) end
 local count=activeCount(s)
 local state=count==0 and (s.closing or "已停") or (s.closing and "已停，待還原" or s.head)
 local practice,quiet,detail=0,0,nil
 for _,r in ipairs(s.rows) do
  if not r.done and r.reason=="修煉" then practice=practice+1
  elseif not r.done and r.reason=="調心" then quiet=quiet+1
  elseif r.reason~="待檢查" and r.reason~="原模式未改" and r.reason~="已還原" then
   detail=detail or (r.name.." "..r.reason)
  end
 end
 local n=s.closing and 0 or count
 return table.concat({"仙修 "..state.."　"..n.."/"..#s.rows.." 人",
  "修煉 "..(s.closing and 0 or practice).."　調心 "..(s.closing and 0 or quiet),
  detail or "心境≤50調心，≥90修煉。",
  s.closing and "請關窗繼續，核對個人模式。" or "最長四小時，不突破、不學法。"},"\n")
end
local function button(op,target)
 local s=session
 if op=="qiOn" or op=="qiOne" then
  if s and activeCount(s)>0 then return "已有計劃，未更換對象。\n"..summary(s) end
  if op=="qiOne" and target==nil then return "請先選定一名本門仙修。" end
  s=begin(op=="qiOne",target)
  if #s.rows==0 then session=nil return "本圖未見合資格仙修。\n練功或身分未核者不接管。" end
  session=s
 end
 if not s then return "仙修託管關閉。" end
 if op=="qiOff" and activeCount(s)>0 then
  local t=now(s.clock)
  if not t or t<s.last or current()~=s.map then session=nil return "已停。請自行核對原模式。" end
  close(s,"已關閉",t)
 elseif op=="qiNext" then
  s.pos=s.pos%#s.rows+1
  local r=s.rows[s.pos]
  return "仙修 "..s.pos.."/"..#s.rows.."　"..r.name..
   "\n"..(r.done and "停止" or (s.closing and "待還原" or "託管")).."　"..r.reason..
   "\n上次心境 "..(r.mind or "未核").."　"..(r.stage or "階段未核")
 end
 return summary(s)
end
function M:Button(op,target)
 local ok,v=pcall(button,op,target)
 if ok then return v end
 session=nil
 return "修行資料未核，已停。請核對模式。"
end
local function auto65(op)
 local s=session
 if op=="sea" then
  -- Called ONLY by the local 43-dose confirmation; never on a timer.
  local m=assert(current())
  local n=findRoles(roster(m))[2]
  if not n or n.PropertyMgr.Practice.Gong.Name~=targets[2].law
    or n.PropertyMgr.Practice.YinDaoHang~=0 or idle(n) or n.IsBrokenNeck~=false
    or current()~=m or (s and s.busy) then return "無極、純陽或健康未核，未開海。" end
  local sea=assert(GameMain:GetMod("TWJ_QiSea12",true))
  return sea:Confirmed65(n)
 end
 if op~="start" and op~="stop" and op~="status" then return "仙修指令未核。" end
 if s and s.map and current()~=s.map then session=nil s=nil end
 if s and not s.auto and activeCount(s)>0 then return "已有個人仙修計劃，未替換。" end
 if op=="start" and (not s or activeCount(s)==0) then
  s=begin65()
  session=s
 end
 if not s or not s.auto then return "仙修自動關閉。" end
 if op=="stop" then
  button("qiOff")
  if session~=s then return "已停，請核對模式。" end
 end
 return autoText(s)
end
function M:Auto65(op)
 local ok,v=pcall(auto65,op)
 if ok then return v end
 if op=="stop" then session=nil return "仙修已停，請核對模式。" end
 if op=="sea" then return "開海未核，勿重按，請核對紀錄。" end
 return "仙修名冊未核。"
end
local function reset() session=nil end
M.OnLoad,M.OnAfterLoad,M.OnLeave=reset,reset,reset
