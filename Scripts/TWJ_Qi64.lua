-- Local session only. Change the game's practice preference and verify it.
-- Never force a job, teach a skill, break a bottleneck or grant resources.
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
 if p.TouchNeck~=false or n.IsBrokenNeck~=false then return "瓶頸或突破待核" end
 if r.law=="Gong_13_None" and p.YinDaoHang~=0 then return "兩儀陰道行非零或未核" end
end
local function admit(n,id)
 if not own(n) then return end
 local p=n.PropertyMgr.Practice
 local modes=X.g_emPracticeBehaviourKind
 local mode=p.PracticeMode
 if mode~=assert(modes.None) and mode~=assert(modes.Practice) and mode~=assert(modes.Quiet) then return end
 local law,stage=p.Gong.Name,p.CurStage.Name
 assert(type(law)=="string" and law:match("^Gong_%d+_") and type(stage)=="string" and stage:match("^Stage%d+$"))
 local r={n=n,id=id,p=p,law=law,stage=stage,realm=assert(p.GongStateLevel),before=mode,expected=mode,
  name=safe(title,n) or ("弟子 "..id),reason="待檢查"}
 local why=check(r)
 if why then retire(r,why) end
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
local function stepOne(s,r,members)
 if members[r.id]~=r.n then return retire(r,"離圖或身分有變") end
 local why=check(r)
 if why then return retire(r,why) end
 local busy=idle(r.n)
 if busy then r.reason=busy return end
 local target=r.expected
 if s.closing then
  target=r.before
 else
  local v=mind(r.n)
  r.mind=math.floor(v)
  local modes=X.g_emPracticeBehaviourKind
  if v>=90 then target=assert(modes.Practice)
  elseif v<=50 or target==modes.None then target=assert(modes.Quiet) end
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
 s.map=nil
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
 s.head=s.closing and "待安全還原" or "執行中"
 for _,r in ipairs(s.rows) do
  if session~=s then return end
  if not r.done and not pcall(stepOne,s,r,members) then retire(r,"讀取未核，已停") end
 end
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
local function reset() session=nil end
M.OnLoad,M.OnAfterLoad,M.OnLeave=reset,reset,reset
