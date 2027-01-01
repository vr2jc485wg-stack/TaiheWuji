-- Local authorization for Smart22's four fixed scopes. No saved or remote approvals.
local M=GameMain:NewMod("TWJ_Works63")
local kinds={REVEAL=1,CLEAR=2,BUILD=3,PATCH=4}
local labels={[0]="營造", "只揭霧","保箱清場","全宮施工","保留舊頂補建"}
local states={[0]="尚無提案","預覽中","待查閱","已查閱","執行中","已結束","中斷或待核",
 "已取消","失效","未能核實","請先揭霧","其他工程或預覽中","無需操作"}
local current,last,reviewed
local function safe(fn,...)
 local ok,r=pcall(fn,...)
 if ok then return r end
end
local function number(v)
 if type(v)~="number" or not (v>=0) then return 0 end
 return math.min(9999,math.floor(v))
end
local function unity() return CS.UnityEngine.Time.realtimeSinceStartup end
local function wall() return os.time() end
local function now(fn)
 local n=safe(fn)
 if type(n)=="number" and n>=0 and n<1e12 then return n end
end
local function context()
 if GameMain.IsLoading and GameMain:IsLoading() then return end
 local x=CS.XiaWorld
 local e=GameMain:GetMod("TWJ_Smart22",true)
 local map=x.World.Instance.map
 local g=x.GridMgr.Inst
 local n=g.Size+0
 if not e or not map or n<123 or n%1~=0 or g.GridCount+0~=n*n or type(map.NoFog)~="boolean" then return end
 return {map=map,n=n,g=g,e=e,fog=map.NoFog}
end
local function home(map)
 local f=GameMain:GetMod("TWJ_Founders",true)
 local a=map.Things:GetPlayerActiveNpcs()
 for i=0,a.Count-1 do if f:Identifies(a[i],76018202) then return true end end
 return false
end
local function same(s)
 local w=safe(context)
 return w and w.map==s.map and w.n==s.n and w.g==s.g and w.e==s.e
end
local function free(e)
 return not(e.remodel65 or e.active or e.repair42 or e.plan42 or e.survey35 or e.pending27 or e.details29 or e.jade26 or e.work41)
end
-- Smart22 does not consume invalid markers. Its old stop/preview/confirm paths
-- clear at least one; loss of either revokes the private authorization here.
local function reserve(s)
 local e=s.e
 e.pending27=s.marker
 e.survey35=s.marker
end
local function release(s)
 local e=s.e
 if e.pending27==s.marker then e.pending27=nil end
 if e.survey35==s.marker then e.survey35=nil end
end
local function held(s)
 local e=s.e
 return e.pending27==s.marker and e.survey35==s.marker and not
   (e.active or e.repair42 or e.plan42 or e.details29 or e.jade26 or e.work41)
end
local function stats(s)
 local c=s.job or s.preview
 if s.kind==1 then return {s.map.NoFog==true and 1 or 0,0,0,0,0} end
 if not c or (not s.job and not c.scanned) then return {0,0,0,0,0} end
 if s.kind==2 then
  local q=s.job and c.actual or c.planned
  return {q.flora,q.rock,q.ore,s.job and c.moved or #c.animals,c.planned.box}
 end
 local v=s.job and c.built37 or c.by
 return {v.rooms,v.outer,v.wonders,c.pieces,s.job and c.filled35 or c.wet35}
end
local function snapshot(s)
 local v=safe(stats,s) or {}
 local t=s.state<=3 and now(s.clock)
 return {s.kind,s.state,s.remote and 1 or 0,t and number(math.ceil(s.deadline-t)) or 0,
  number(v[1]),number(v[2]),number(v[3]),number(v[4]),number(v[5])}
end
local function done(s,state,msg)
 release(s)
 s.state=state
 last={data=snapshot(s),msg=msg}
 current,reviewed=nil,nil
 return msg
end
local function reject(k,b,code,msg)
 last={data={k,code,b and 1 or 0,0,0,0,0,0,0},msg=msg}
 return msg
end
local function expire(s)
 return done(s,8,"提案已過期、換圖或被其他選單中斷。請重新預覽。")
end
local function finishJob(s)
 local c=s.job
 local ok=c.now=="施工結束，已驗收。" or c.now=="建築已核對，另有保留屋頂。" or
  (c.now=="清場結束，未建造。" and c.skipped==0)
 local msg=s.e.last
 if type(msg)~="string" or not msg:find(c.now,1,true) then msg=c.now end
 return done(s,ok and 5 or 6,msg)
end
local function refresh()
 local s=current
 if not s then return end
 local t=now(s.clock)
 if s.state==4 then
  if not same(s) then return done(s,6,"地圖已變。請在原圖查核結果。") end
  if s.kind==1 then
   if s.map.NoFog then return done(s,5,"已確認揭霧，沒有清場或建造。") end
   if not t or t<s.last or t>=s.deadline then return done(s,6,"未確認揭霧。請查看地圖，勿連按。") end
  elseif s.e.active~=s.job then
   if s.e.active or s.e.repair42 then return done(s,6,"工程已換，請查原工程。") end
   return finishJob(s)
  end
  return
 end
 if not t or t<s.last or t>=s.deadline or not same(s) or not held(s) or s.map.NoFog~=s.fog then return expire(s) end
 s.last=t
end
local function matches(s,c)
 if not c or c.map~=s.map or c.g~=s.g or c.n~=s.n or c.build or c.fogWait~=nil then return false end
 if s.kind==2 then
  return c.wild27 and c.deep29 and c.keepPreview34 and not c.fast32 and c.scope=="grounds"
 end
 return c.transplant and c.rock and c.scope=="all" and not c.clear and not c.patch40 and not c.align41
end
local function approved(s)
 if s.kind==1 then return not s.fog end
 local c,v=s.preview,s.permit
 if not matches(s,c) or not c.scanned or not v or v.map~=s.map or v.n~=s.n then return false end
 if s.kind==2 then
  if v~=c or not c.complete or c.planned.flora+c.planned.ore+c.planned.rock~=#c.flora then return false end
  for _,r in ipairs(c.flora) do
   if c.zone[r.h.k]~=r.h or not (r.kind=="ore" or r.kind=="rock" or r.kind=="flora") then return false end
  end
  return not c.fast32 and #c.animals+#c.flora>0
 end
 return v.alt41==c.alt41 and v.snap41==c.snap41 and v.brush==c.yard38.by and
  v.water==c.water35 and v.enemies==c.approve36 and v.sites==c.sites37 and
  v.alt==c.altWater37 and v.cuts==c.altCut37
end
local function propose(k,remote)
 refresh()
 if current then
  if current.kind==k then return labels[k].." "..states[current.state].."，沒有重複啟動。" end
  return "已保留「"..labels[current.kind].."」。請先查看原案或取消。"
 end
 local s=safe(context)
 local clock=now(unity) and unity or wall
 local t=now(clock)
 if not k or not s or not t or not safe(home,s.map) then
  return reject(k or 0,remote,9,"請核對本圖、無極及時間。未啟動。")
 end
 if not free(s.e) then return reject(k,remote,11,"已有工程或其他選單的預覽。請先處理原案。") end
 if not s.fog and k~=1 then return reject(k,remote,10,"未揭霧，沒有啟動預覽。請先在本機確認揭霧。") end
 if s.fog and k==1 then
  last={data={1,12,remote and 1 or 0,0,1,0,0,0,0},msg="已揭霧，毋須操作。"}
  return last.msg
 end
 s.kind,s.remote,s.last,s.clock,s.deadline=k,remote,t,clock,t+300
 s.marker={map=false,n=-1,complete=false}
 current,reviewed,last=s,nil,nil
 if k==1 then
  s.state=2
  reserve(s)
  return "只揭霧提案已備妥。先查閱，再於本機確認。"
 end
 -- Capture Smart22's real read-only coroutine. Never leave it or its resulting
 -- permit reachable as an actionable legacy menu preview between frames.
 local e=s.e
 if not same(s) or s.map.NoFog~=true then return expire(s) end
 local ok,msg=pcall(e.Smart22,e,k==2 and "wild27" or "survey23",k==2 and "keepPreview34" or "all")
 local c=e.active
 -- Detach immediately, including an unexpectedly fogged preview. No OnStep can
 -- reach Smart22's original fog-reveal fallback from a remote request.
 if c and not c.build then e.active=nil end
 if not ok or not matches(s,c) or not c.co or not same(s) or s.map.NoFog~=true then
  return done(s,9,"預覽未能啟動。請核對地圖及揭霧。")
 end
 s.state,s.preview=1,c
 reserve(s)
 return labels[k].."已排程預覽。關窗並解除暫停，稍後查閱。"
end
local function runScan(s,dt)
 local e,c=s.e,s.preview
 if not matches(s,c) or not c.co or s.map.NoFog~=true or not held(s) then return expire(s) end
 local before,debug=e.last,e.debug22
 release(s)
 e.active=c
 local ok=pcall(e.OnStep,e,dt)
 local active,pending,survey=e.active,e.pending27,e.survey35
 if active==c then e.active=nil end
 if pending==c then e.pending27=nil end
 if survey and survey.water==c.water35 and c.water35 then e.survey35=nil end
 e.last,e.debug22=before,debug
 if not ok or not free(e) or not same(s) or s.map.NoFog~=true then return expire(s) end
 reserve(s)
 if active==c and c.co and not c.scanned then return end
 if s.kind==2 and pending==c and c.complete and #c.animals+#c.flora==0 then
  return done(s,12,"沒有可清項目，未更動地圖。")
 end
 s.permit=s.kind==2 and pending or survey
 if active or not approved(s) then return done(s,9,"預覽中斷或無法核實，尚未施工。") end
 s.state=2
end
local function status(view)
 refresh()
 local s=current
 if not s then return last and last.msg or "尚無提案。" end
 if s.state==4 then
  if s.kind==1 then return "已呼叫揭霧，等候核對。" end
  return s.e:Smart22("status")
 end
 local title=(s.remote and "遠端" or "本機").." · "..labels[s.kind]
 if s.state==1 then return title.." 預覽中，未動工。\n"..s.preview.now.."\n請關窗並恢復遊戲。" end
 if not approved(s) then return expire(s) end
 local q=snapshot(s)
 local c=s.preview
 local lines={title}
 if s.kind==1 then
  lines[2]="顯示全圖，無法用停止復原。"
  lines[3]="不清場，不建立工程。"
 elseif s.kind==2 then
  lines[2]="48院8組 移獸"..q[8].." 留箱"..q[9]
  lines[3]="永久清植物"..q[5].." 岩"..q[6].." 礦"..q[7]
  lines[4]="含巨樹及玉岩，不掉物。未核"..c.unknown
 else
  lines[2]="全宮預檢可建 "..q[5].."院 "..q[6].."組 "..q[7].."奇觀"
  lines[3]="草木"..(#c.yard38.list-c.yard38.waste).." 岩"..c.est.rock.." 填水"..c.wet35.." 移獸"..c.wild35
  lines[4]=s.kind==3 and "宮內121×121永久清障、鋪地及施工。" or "只補缺院及屋頂，保留舊頂。清障按缺院複核。"
 end
 if view and not s.viewed then
  s.viewed=true
  s.state=3
  s.deadline=math.min(s.deadline,s.last+60)
  reviewed=s
 end
 lines[#lines+1]=s.viewed and ("請先備份。"..snapshot(s)[4].."秒內本機確認。") or "請先查閱本案及備份。"
 return table.concat(lines,"\n")
end
local function confirm()
 refresh()
 local s=current
 if not s or s~=reviewed or s.state~=3 or not s.viewed then return "請先查閱本次提案。尚未執行。" end
 reviewed=nil
 if not approved(s) or not safe(home,s.map) or not same(s) or not held(s) or s.fog~=s.map.NoFog then return expire(s) end
 local e=s.e
 release(s)
 s.state=4
 if s.kind==1 then
  s.deadline=s.last+15
  local ok=pcall(function() s.map:SetNoFog() end)
  if not ok then return done(s,6,"揭霧呼叫未核實。勿連按。") end
  return refresh() or "已呼叫揭霧，等候遊戲核對。"
 end
 local clear=s.kind==2
 if clear then e.pending27=s.permit else e.survey35=s.permit end
 local ok,msg=pcall(e.Smart22,e,clear and "wild27" or "build23",
    clear and "keep30" or (s.kind==4 and "patch40" or "all"))
 if e.pending27==s.permit then e.pending27=nil end
 if e.survey35==s.permit then e.survey35=nil end
 local c=e.active
 if not ok or not c or c.map~=s.map or not c.build or
    (clear and (c~=s.preview or not c.noBoxes30 or c.fast32)) or
    (not clear and (c.scope~="all" or not c.transplant or c.align41 or
      (c.patch40==true)~=(s.kind==4) or c.permit35~=s.permit.water)) then
  return done(s,6,ok and msg or "工程啟動未核，請查原營造頁。勿連按。")
 end
 s.job=c
 s.preview,s.permit=nil,nil
 return msg
end
local function handle(op)
 if kinds[op] then return propose(kinds[op],false) end
 if op=="confirm" then return confirm() end
 if op=="view" or op=="status" then return status(op=="view") end
 refresh()
 local s=current
 if not s then return "本次沒有可操作的提案或工程。" end
 if op=="cancel" and s.state<=3 then return done(s,7,"已取消預覽，沒有動工。") end
 if op=="unview" and s.state==3 then s.viewed,reviewed,s.state=nil,nil,2 return "請重新查閱本案。" end
 if op=="stop" and s.state==4 and s.job and s.e.active==s.job and not s.e.repair42 and same(s) then
  local msg=s.e:Smart22("stop")
  return done(s,6,msg)
 end
 return "未操作。取消只適用於提案，停止只適用於本次施工，不能復原已完成部分。"
end
local function failed()
 if current and current.state~=4 then return done(current,9,"無法核實預覽。請重新檢查。") end
 return "未能核實，請在仙宮營造查結果。勿重複操作。"
end
function M:Propose(kind,remote)
 local ok,msg=pcall(propose,kinds[kind],remote==true)
 if not ok then return failed() end
 return msg
end
function M:Button(op)
 local ok,msg=pcall(handle,op)
 if not ok then return failed() end
 return msg
end
function M:Counts()
 local ok=pcall(refresh)
 if not ok then failed() end
 if current then return snapshot(current) end
 if last then return last.data end
 return {0,0,0,0,0,0,0,0,0}
end
function M:EndRemote()
 if current and current.remote and current.state<=3 then done(current,7,"已斷線，已撤銷遠端提案。") end
end
function M:OnStep(dt)
 if not current then return end
 local ok=pcall(function()
  refresh()
  if current and current.state==1 and dt and dt>0 then runScan(current,dt) end
 end)
 if not ok then failed() end
end
local function reset()
 if current then release(current) end
 current,reviewed,last=nil,nil,nil
end
M.OnLoad=reset M.OnAfterLoad=reset M.OnLeave=reset
