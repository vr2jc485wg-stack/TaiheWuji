-- Paired, on-demand queries. No persisted sessions, game text or remote Lua.
local M=GameMain:NewMod("TWJ_Desk61")
local base="https://taihe-wuji-relay-60.curvedheron17.chatgpt.site/v61/"
local people,sect="TWJ_People59","TWJ_Sect59"
local localOps={DEEP_PEOPLE=people,DEEP_BODY=people,DEEP_BUILDING=sect,DEEP_RESOURCES=sect,DEEP_DRAGON=sect}
local specs={
 {"BUILDING","F",sect,"BuildingsDeep",8,12},{"RESOURCES","R",sect,"ResourcesDeep",16,1},
 {"DRAGON","D",sect,"DragonDeep",8,1},{"BODY","B",people,"BodyDeep",18,40},
 {"PEOPLE","P",people,"Deep",18,40}
}
local allowed={ALL=true,STATUS=true,STOP=true,PANEL=true}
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
local function stop(msg)
 dispose(true)
 session=nil
 note=msg or "已停止收發，配對已清除。"
 return note
end
local function localView(op)
 local map=live()
 if not map or map~=localMap then pages=nil end
 if not map then return "請等讀檔完成。" end
 if op~="next" then
  local ok,v=pcall(function()return GameMain:GetMod(localOps[op],true):Query(op) end)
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
local function capture(cmd)
 if cmd=="STOP" then return "A.1" end
 if cmd=="PANEL" then
  local ok,v=pcall(function() return CS.Wnd_GameMain.Instance:ProducePanelOpen() end)
  return ok and v~=false and "A.1" or "A.0"
 end
 local p,s=read(people,"Counts"),read(sect,"Counts")
 local text=row("S",{s.day,p.disciples,p.body,p.immortal,p.outer,s.stones,s.ready},7)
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
  local q=assert(CS.UnityEngine.Networking.UnityWebRequest.Post(url,"TWJ61","text/plain"))
  req={op=op,q=q,url=url,start=t}
  pcall(function()q.timeout=12 end)
  pcall(function()q.redirectLimit=0 end)
  phase="C2"
  if op=="open" then
   q:SetRequestHeader("X-Twj-Probe","TWJ61")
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
 local ref,id,cmd=v:match("^GO%.([A-F0-9]+)%.([1-9]%d*)%.([A-Z]+)$")
 if ref~=s.ref or not id or #id>8 or tonumber(id)<6101 or not allowed[cmd] then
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
 s.wire=capture(cmd)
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
   dispose(false) s.wire=nil s.due=t+1 note="回執過期，查核新要求。"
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
   (WorldLua or world):ShowMsgBox("配對編號 "..ref.."\n"..note.."\n毋須輸入密碼，之後自動收發。","代理掌門 61")
  end) end
 elseif r.op=="poll" then
  return accept(s,v,t)
 else
  if v~="ACK."..s.key then return stop("C8 回執不符，已停止。") end
  last="#"..s.id.." "..s.cmd.."　已收到回執。\n"..#s.wire.." B　"..math.ceil(t-r.start).." 秒（回傳）"
  if s.cmd=="PANEL" then last=last..(s.wire=="A.1" and "\n已呼叫生產面板。" or "\n未能開啟面板。") end
  s.wire=nil
  note="收發正常。"
  if s.cmd=="STOP" then return stop("站主已停止本次收發。") end
 end
end
local function control(op)
 if op=="stop" then return stop() end
 if localOps[op] or op=="next" then return localView(op) end
 if session then
  local t=clock(session.clock)
  if live()~=session.map or not t or t<session.time or t>=session.limit then
   stop("計時或地圖已改，請重新開啟。")
  end
 end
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
  post("open",t)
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
 if not session or not dt or dt<=0 then return end
 if not pcall(step,false) then stop("C9 介面異常，已停止。") end
end
local function reset()
 stop() pages,localMap,last=nil,nil,"尚無回執。"
end
function M:OnLoad() reset() end
function M:OnAfterLoad() reset() end
function M:OnLeave() reset() end
