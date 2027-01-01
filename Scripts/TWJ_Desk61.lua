-- Paired, on-demand queries. No persisted sessions, game text or remote Lua.
local M=GameMain:NewMod("TWJ_Desk61")
local base="https://taihe-wuji-relay-60.curvedheron17.chatgpt.site/v63/"
local people,sect="TWJ_People59","TWJ_Sect59"
local localOps={MATERIALS="TWJ_Shop62",SOURCES="TWJ_Shop62",TRAIN63="TWJ_Advisor63",BUILD63="TWJ_Advisor63",DIAG=true,WORKSHOP="TWJ_Shop62",RECIPES="TWJ_Shop62",QUEUE="TWJ_Shop62",DEEP_PEOPLE=people,DEEP_BODY=people,DEEP_BUILDING=sect,DEEP_RESOURCES=sect,DEEP_DRAGON=sect}
local specs={
 {"BUILDING","F",sect,"BuildingsDeep",8,12},{"RESOURCES","R",sect,"ResourcesDeep",16,1},
 {"DRAGON","D",sect,"DragonDeep",8,1},{"BODY","B",people,"BodyDeep",18,40},
 {"PEOPLE","P",people,"Deep",18,40}
}
local works={REVEAL=true,CLEAR=true,BUILD=true,PATCH=true,WORKS=true}
local allowed={SURVEY=true,MAP=true,EVENTS=true,DIAG=true,BUTTON=true,PREVIEW=true,ALL=true,STATUS=true,STOP=true,PANEL=true}
for _,s in ipairs(specs) do allowed[s[1]]=true end
local session,req,pages,page,localMap
local note,last="自動收發關閉。","尚無回執。"
local function live()
 if GameMain.IsLoading and GameMain:IsLoading() then return nil end
 return CS.XiaWorld.World.Instance.map
end
local function clock(i)
 for k=i or 1,i or 2 do
  local ok,t=pcall(function()
   if k==1 then return CS.UnityEngine.Time.realtimeSinceStartup end
   return os.time()
  end)
  if ok and type(t)=="number" and t>=0 and t<1e12 then return t,k end
 end
end
local function dispose(abort)
 local r=req
 req=nil
 if not r then return end
 if abort then pcall(function() r.q:Abort() end) end
 pcall(function() r.q:Dispose() end)
end
local function events(method,arg)
 local ok,v=pcall(function()
  local m=GameMain:GetMod("TWJ_Event63",true)
  return m[method](m,arg)
 end)
 if ok then return v end
end
local function stop(msg)
 events("Stop")
 pcall(function() GameMain:GetMod("TWJ_Works63",true):EndRemote() end)
 dispose(true)
 session=nil
 note=msg or "已停止收發，配對已清除。"
 return note
end
-- Probe each link separately. Do not serialize a native value or raw exception.
-- Access codes 0 missing/false, 1 available/true, 2 access failed, 3 untested.
-- Invocation codes 0 skipped, 1 called, 2 returned false, 3 threw, 4 missing,
-- 5 not visibly enabled. A successful Lua call never proves screen visibility.
local shop="TWJ_Shop62"
local function field(obj,k,flag)
 if obj==nil then return nil,3 end
 local ok,v=pcall(function() return obj[k] end)
 if not ok then return nil,2 end
 if flag then
  if v==true then return true,1 elseif v==false then return false,0 end
  return nil,3
 end
 if v==nil or v==false then return nil,0 end
 if type(v)=="table" and type(rawget)=="function" and rawget(v,".fqn") then return nil,0 end
 return v,1
end
local function fault(e)
 if type(e)~="string" then return 5 end
 local v=e:sub(1,384):lower()
 if v:find("nullreference",1,true) or v:find("object reference",1,true) then return 1 end
 if v:find("missingmethod",1,true) or v:find("nil value",1,true) or v:find("not found",1,true) then return 2 end
 if v:find("argument",1,true) or v:find("overload",1,true) or v:find("parameter",1,true) then return 3 end
 if v:find("denied",1,true) or v:find("not allowed",1,true) then return 4 end
 return 5
end
local function invoke(f)
 local ok,v=pcall(f)
 if not ok then return 3,fault(v) end
 if v==false then return 2,0 end
 return 1,0
end
local function diagnostic(cmd)
 local d={}
 local win,inst,native,ui,button,visible,touch,click,call,message
 win,d[1]=field(CS,"Wnd_GameMain")
 inst,d[2]=field(win,"Instance")
 native,d[3]=field(inst,"ProducePanelOpen")
 ui,d[4]=field(inst,"UIInfo")
 button,d[5]=field(ui,"m_producebnt")
 visible,d[6]=field(button,"visible",true)
 touch,d[7]=field(button,"touchable",true)
 click,d[8]=field(button,"onClick")
 call,d[9]=field(click,"Call")
 local ctx=WorldLua or world
 message,d[10]=field(ctx,"ShowMsgBox")
 for i=11,15 do d[i]=0 end
 -- A button is only safe to invoke on stage with a real, idle listener.
 d[16]=0
 if not call then d[16]=1
 elseif not visible or not touch then d[16]=2
 elseif field(button,"onStage",true)~=true then d[16]=3
 elseif field(button,"grayed",true)~=false then d[16]=4
 elseif field(click,"isEmpty",true)~=false then d[16]=5
 elseif field(click,"isDispatching",true)~=false then d[16]=6 end
 if cmd=="PANEL" then
  if native then
   d[11],d[14]=invoke(function() return inst:ProducePanelOpen() end)
  else d[11]=4 end
 elseif cmd=="BUTTON" then
  -- Separate explicit command. Never click again after an ambiguous native call.
  if not call then d[12]=4
  elseif d[16]~=0 then d[12]=5
  else
   -- FairyGUI returns whether default was prevented, not whether dispatch ran.
   d[12],d[14]=invoke(function() click:Call() end)
  end
 end
 if cmd=="PREVIEW" or (cmd=="PANEL" and d[11]~=1) or (cmd=="BUTTON" and d[12]~=1) then
  if not message then d[13]=4
  else
   local ok,v=pcall(function()return GameMain:GetMod(shop,true):Summary() end)
   if not ok or type(v)~="string" or #v==0 then v="暫時讀不到工坊資料，請查掌門⑧。" end
   d[13],d[15]=invoke(function()return ctx:ShowMsgBox(v,"工坊概覽 65 · 只讀") end)
  end
 end
 return d
end
local function diagText(d)
 local flag={[0]="無","有","異常","未核"}
 local function f(i)return flag[d[i]] or "？" end
 return "主窗 "..f(1).."　實例 "..f(2).."　開啟方法 "..f(3)..
  "\n介面 "..f(4).."　生產鈕 "..f(5)..
  "\n可見 "..f(6).."　可按 "..f(7)..
  "\n點擊事件 "..f(8).."　呼叫 "..f(9).."　檢查 "..d[16]..
  "\n備用視窗 "..f(10).."　尚未操作"
end
local function actionText(d)
 local labels={[0]="略過","已呼叫","回覆否","呼叫異常","無介面","不可按"}
 return "原生 "..labels[d[11]].."　按鈕 "..labels[d[12]]..
  "\n備用 "..labels[d[13]].."　代碼 "..d[14].."/"..d[15].."/"..d[16].."\n畫面須實機確認。"
end
local function detail(cmd)
 if cmd=="WORKSHOP" or cmd=="RECIPES" or cmd=="QUEUE" or cmd=="SOURCES" then return cmd,0 end
 local mode,j=cmd:match("^([A-Z]+)([1-9]%d?)$")
 if (mode=="RECIPES" or mode=="QUEUE" or mode=="SOURCES") and tonumber(j)>=2 and tonumber(j)<=32 then
  return mode,(tonumber(j)-1)*64
 end
end

local function localView(op)
 local map=live()
 if not map or map~=localMap then pages=nil end
 if not map then return "請等讀檔完成。" end
 if op~="next" then
  local ok,v=pcall(function()
   if op=="DIAG" then return diagText(diagnostic(op)) end
   return GameMain:GetMod(localOps[op],true):Query(op)
  end)
  if type(v)=="string" then v={v} end
  pages=nil
  if ok and type(v)=="table" and #v>=1 and #v<=40 then pages,page,localMap=v,1,map end
 elseif pages then page=page%#pages+1 end
 if not pages or type(pages[page])~="string" then return "未有讀數，請選本機查詢。" end
 return "本機 "..page.."/"..#pages.."    x 未知\n"..pages[page]
end
local function read(mod,method)
 local ok,v=pcall(function()
  local m=GameMain:GetMod(mod,true)
  return m[method](m)
 end)
 if ok and type(v)=="table" then return v end
 return {}
end
-- Never concatenate an engine string, even if a mod changes a field type.
local function number(x)
 if type(x)=="number" and x>=-2147483647 and x<=2147483647 and x%1==0 then
  if x==0 then return "0" end
  return ("%.0f"):format(x)
 end
 return "x"
end
local function row(tag,values,n)
 local buf={tag}
 for j=1,n do buf[j+1]=number(values[j]) end
 return table.concat(buf,".")
end
-- H = total, partial, offset. W/K/Q use numeric slots and catalogue codes.
local function shopWire(mode,offset)
 local ok,data=pcall(function()return GameMain:GetMod(shop,true):Snapshot(mode,offset) end)
 if not ok or type(data)~="table" or type(data.rows)~="table" then
  return row("H",{0,1,offset},3)
 end
 local tag=({WORKSHOP="W",RECIPES="K",QUEUE="Q",SOURCES="U"})[mode]
 local list={row("H",{data.total,data.partial,offset},3)}
 for i=1,math.min(#data.rows,mode=="WORKSHOP" and 24 or 64) do
  list[#list+1]=row(tag,data.rows[i],5)
 end
 return table.concat(list,";")
end
-- PLAN + two-digit workshop + four-digit menu position + two-digit order count.
-- The only entry point is a read-only simulation, never a game production action.
local function planArgs(cmd)
 local a,b,c=cmd:match("^PLAN(%d%d)(%d%d%d%d)(%d%d)$")
 if not a then return end
 a,b,c=tonumber(a),tonumber(b),tonumber(c)
 if a>=1 and a<=24 and b>=1 and b<=2048 and c>=1 and c<=20 then return a,b,c end
end
local function preview(a,b,c)
 local ok,v=pcall(function()return GameMain:GetMod(shop,true):Plan(a,b,c) end)
 if not ok or type(v)~="table" or type(v.head)~="table" or type(v.rows)~="table" or #v.rows>12 then
  return row("J",{a,b,c,3,"x","x",0,"x",0},9),"未讀到配方，沒有下單。"
 end
 local list={row("J",v.head,9)}
 for i,r in ipairs(v.rows) do list[i+1]=row("M",r,5) end
 return table.concat(list,";"),type(v.text)=="string" and v.text or "只作預覽，沒有下單。"
end
local function eventWire()
 local e=events("Counts")
 return row("E",type(e)=="table" and e or {0,1,3,0,0,0},6)
end
local function surveyWire(start)
 local ok,r=pcall(function()
  local service=GameMain:GetMod("TWJ_Survey63",true)
  if start then service:Button("start") end
  return service:Snapshot()
 end)
 if not ok or type(r)~="table" or type(r.rows)~="table" then return "G.5.0.0" end
 local lines={row("G",{r.status,r.n or 0,r.done or 0},3)}
 if r.status==2 then
  if #r.rows~=16 then return "G.5.0.0" end
  for j=1,16 do lines[j+1]=row("Z",r.rows[j],14) end
 end
 return table.concat(lines,";")
end
local function worksWire(cmd)
 local ok,info=pcall(function()
  local manager=GameMain:GetMod("TWJ_Works63",true)
  if cmd~="WORKS" then manager:Propose(cmd,true) end
  return manager:Counts()
 end)
 if not ok or type(info)~="table" then return "Y.0.9.0.0.0.0.0.0.0" end
 return row("Y",info,9)
end
local function capture(cmd)
 if works[cmd] then return worksWire(cmd) end
 if cmd=="SURVEY" or cmd=="MAP" then return surveyWire(cmd=="SURVEY") end
 if cmd=="EVENTS" then return eventWire() end
 local a,b,c=planArgs(cmd)
 if a then return preview(a,b,c) end
 if cmd=="STOP" then return "A.1" end
 if cmd=="PANEL" or cmd=="BUTTON" or cmd=="PREVIEW" or cmd=="DIAG" then
  local d=diagnostic(cmd)
  return row("I",d,16),cmd=="DIAG" and diagText(d) or actionText(d)
 end
 local mode,offset=detail(cmd)
 if mode then return shopWire(mode,offset) end
 local p,s=read(people,"Counts"),read(sect,"Counts")
 local text=row("S",{s.day,p.disciples,p.body,p.immortal,p.outer,s.stones,s.ready},7)
 if cmd=="ALL" then
  text=text..";"..eventWire()..";"..row("I",diagnostic("DIAG"),16)..";"..shopWire("WORKSHOP",0)
 end
 local omitted={P=0,B=0}
 for _,spec in ipairs(specs) do
  if cmd=="ALL" or cmd==spec[1] then
   local tag=spec[2]
   local list=read(spec[3],spec[4])
   for j=1,math.min(#list,spec[6]) do
    if type(list[j])=="table" then
     local item=row(tag,list[j],spec[5])
     if #text+1+#item<=5980 then text=text..";"..item
     elseif omitted[tag] then omitted[tag]=omitted[tag]+1 end
    end
   end
   if tag=="P" or tag=="B" then
    local count=p.disciples
    if tag=="B" then count=p.body end
    if type(p.disciples)~="number" or p.disciples>40 or #list~=count then omitted[tag]="x" end
   end
  end
 end
 return text..";T."..omitted.P.."."..omitted.B
end
local function retry(t,msg)
 dispose(true)
 local s=session
 s.errors=s.errors+1
 if s.errors>=4 then return stop(msg.."，連續失敗，已停收發。") end
 local delay=({12,24,48})[s.errors]
 s.due=t+delay
 note=msg.."，約 "..delay.." 秒後重試。"
end
local function post(op,t)
 local s=session
 local url=base..op
 local phase="C1"
 local ok=pcall(function()
  local q=assert(CS.UnityEngine.Networking.UnityWebRequest.Post(url,"TWJ63","text/plain"))
  req={op=op,q=q,url=url,start=t}
  pcall(function()q.timeout=12 end)
  pcall(function()q.redirectLimit=0 end)
  phase="C2"
  if op=="open" then
   q:SetRequestHeader("X-Twj-Probe","TWJ63")
  else
   q:SetRequestHeader("Authorization","Bearer "..s.token)
   if op=="report" then
    q:SetRequestHeader("X-Twj-Data",s.key)
    for i=0,9 do
     local chunk=s.wire:sub(i*600+1,i*600+600)
     if #chunk>0 then q:SetRequestHeader("X-Twj-"..i,chunk) end
    end
   end
  end
  phase="C3"
  assert(q:SendWebRequest())
 end)
 if not ok then return retry(t,phase.." 連線未完成") end
 if op=="poll" then s.due=t+12 end
 if op=="open" then note="申請中，稍後看②配對編號。\n保持遊戲在前台運行。"
 elseif op=="report" then note="正在回傳 #"..s.key end
end
local function accept(s,v,t)
 if v=="WAIT."..s.ref and s.id==0 then note="請在 10 分鐘內將編號告訴站主。" return end
 if v=="IDLE."..s.ref or v=="LATE."..s.ref then
  s.paired=true
  note=v:sub(1,4)=="LATE" and "上次要求已過期，等候新指令。" or "等候新要求。"
  return
 end
 local ref,id,cmd=v:match("^GO%.([A-F0-9]+)%.([1-9]%d*)%.([A-Z][A-Z0-9]*)$")
 if ref~=s.ref or not id or #id>8 or tonumber(id)<6301 or not (allowed[cmd] or works[cmd] or detail(cmd) or planArgs(cmd)) then
  return stop("C6 指令不符，已停止。")
 end
 local key=id.."."..cmd
 if tonumber(id)<=s.id then
  if key==s.key then note="重複要求，已略過。" return end
  return stop("C7 指令過舊或衝突，已停止。")
 end
 if not s.paired and cmd~="ALL" and cmd~="STOP" then return stop("C6 首次查詢不符。") end
 s.paired=true
 s.id,s.key,s.cmd=tonumber(id),key,cmd
 s.wire,s.explain=capture(cmd)
 if planArgs(cmd) then s.plan=s.explain end
 if live()~=s.map then return stop("讀檔或換圖，已停止。") end
 post("report",t)
end
local function step(manual)
 local s=session
 if not s then return end
 if live()~=s.map then return stop("讀檔或換圖，已停止。") end
 local t=clock(s.clock)
 if not t or t<s.time or t>=s.limit then return stop("計時異常或已到期，請重新開啟。") end
 s.time=t
 local r=req
 if not r then
  if not manual and t>=s.due then post(s.wire and "report" or s.token and "poll" or "open",t) end
  return
 end
 -- A reply left waiting while paused is not a fresh command. Re-poll.
 if r.op=="poll" and t-r.start>=25 then
  dispose(true) s.due=t note="回應已舊，重新查詢。" return
 end
 local q=r.q
 if not q.isDone then
  if t-r.start>=18 then retry(t,"C4 等候逾時") end
  return
 end
 local ok,url=pcall(function()return q.url end)
 if ok and type(url)=="string" and url~=r.url then return stop("C5 網址已改，停止傳訊。") end
 local code=tonumber(q.responseCode) or 0
 if code~=200 then
  if code==409 and r.op=="report" and s.cmd~="STOP" then
   dispose(false) s.wire=nil s.explain=nil s.due=t+1 note="回執過期，查核新要求。"
   return
  end
  if code==0 or code==408 or code==429 or code>=500 then return retry(t,"HTTP "..code) end
  return stop("HTTP "..code.."，已停收發。請查配對或資料。")
 end
 local v=q.downloadHandler.text
 dispose(false)
 if type(v)~="string" or #v>128 then return stop("C6 回應不符，已停止。") end
 s.errors=0
 if r.op=="open" then
  local ref,token=v:match("^PAIR%.([0-9A-F]+)%.([0-9a-f]+)$")
  if not ref or #ref~=12 or #token~=64 then return stop("C6 配對回應不符。") end
  s.ref,s.token,s.due=ref,token,t+12
  note="請在 10 分鐘內將編號告訴站主。"
  if not manual then pcall(function()
   (WorldLua or world):ShowMsgBox("配對編號 "..ref.."\n"..note.."\n毋須輸入密碼，之後自動收發。","代理掌門 65")
  end) end
 elseif r.op=="poll" then
  return accept(s,v,t)
 else
  if v~="ACK."..s.key then return stop("C8 回執不符，已停止。") end
  last="#"..s.id.." "..s.cmd.."　已收到回執。\n"..#s.wire.." B　"..math.ceil(t-r.start).." 秒（回傳）"
  if s.explain then last="#"..s.id.." "..s.cmd.."　已回傳\n"..s.explain end
  s.wire=nil
  note="收發正常。"
  if s.cmd=="STOP" then return stop("站主已停止本次收發。") end
 end
end
-- One session, one request, even when the UI and simulation both tick.
local stepping=false
local function advance()
 if stepping or not session then return end
 stepping=true
 local ok=pcall(step,false)
 stepping=false
 if not ok then stop("C9 介面異常，已停止。") end
end
local function control(op)
 -- These actions exist in the local menu only. Remote input never calls control().
 local work=({workReveal="REVEAL",workClear="CLEAR",workBuild="BUILD",workPatch="PATCH",workView="view",
              workStatus="status",workConfirm="confirm",workCancel="cancel",workStop="stop"})[op]
 if work then return GameMain:GetMod("TWJ_Works63",true):Button(work) end
 local survey=({mapStart="start",mapState="state",mapNext="next",mapStop="stop"})[op]
 if survey then return GameMain:GetMod("TWJ_Survey63",true):Button(survey) end
 local auto=op=="startAuto"
 if auto then op="start" end
 if op=="stop" then return stop() end
 if localOps[op] or op=="next" then return localView(op) end
 if session then
  local t=clock(session.clock)
  if live()~=session.map or not t or t<session.time or t>=session.limit then
   stop("計時或地圖已改，請重新開啟。")
  end
 end
 if op=="plan" then return session and session.plan or "本次尚無預覽。請在對話告知工坊、配方及份數（1 至 20）。" end
 if op=="eventOn" or op=="eventOff" or op=="eventState" or (auto and session) then
  if not session then return "請先開啟①自動收發。僅本次有效。" end
  return events("Button",auto and "on" or ({eventOn="on",eventOff="off",eventState="state"})[op]) or "未能讀取事件服務。"
 end
 if op=="last" and session and session.explain and not session.wire and session.errors==0 then return last end
 if op=="last" then return last.."\n"..note end
 if op=="start" and not session then
  local map=live()
  if not map then return "請在讀檔完成後開啟。" end
  local t,i=clock()
  if not t then return "C0 未有實時計時，未連線。" end
  pcall(function() GameMain:GetMod("TWJ_Agent59",true):Button("stop") end)
  pcall(function() GameMain:GetMod("TWJ_Return60",true):Button("stop") end)
  session={clock=i,time=t,map=map,due=t,limit=t+14400,errors=0,id=0}
  last="本次尚無回執。"
  local current=session
  post("open",t)
  if current==session then
   events("Start",function() if session==current then advance() end end)
   if auto then
    local msg=events("Button","on")
    return note.."\n"..(msg or "未能啟用通知確認。")
   end
  end
  return note
 end
 if op=="state" or op=="start" then
  if req and req.op=="open" then step(true) end
  local s=session
  if not s then return note end
  if not s.ref then return note end
  return (s.paired and "已配對 " or "待配對 ")..s.ref.."\n自動收發開　每 12 實秒\n"..note.."\n⑤可停止。"
 end
 return "未支援此操作。"
end
function M:Button(op)
 local ok,v=pcall(control,op)
 if ok then return v end
 return stop("C9 介面異常，已停止。")
end
function M:Active() return session~=nil end
function M:OnStep(dt)
 if not session then return end
 -- The request scheduler uses real time. A paused step can still process replies.
 advance()
 if session then events("Pulse") end
end
local function reset()
 stop() pages,localMap,last=nil,nil,"尚無回執。"
end
function M:OnLoad() reset() end
function M:OnAfterLoad() reset() end
function M:OnLeave() reset() end
