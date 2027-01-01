-- 0.9.60. A separate, opt-in, write-only relay session. No report, PIN or
-- bearer in save data. No text returned by GitHub is used as a URL or body.
local M=GameMain:NewMod("TWJ_Return60")
local base="https://taihe-wuji-relay-60.curvedheron17.chatgpt.site/v60/"
local session,req,home
local pin,auto,serial="",false,0
local notice="未配對。①只送固定測試字串。"
local function live()
 if GameMain.IsLoading and GameMain:IsLoading() then return nil end
 return CS.XiaWorld.World.Instance.map
end
local function now()
 for i=1,2 do
  local ok,t=pcall(function()
   if i==1 then return CS.UnityEngine.Time.realtimeSinceStartup end
   return os.time()
  end)
  if ok and type(t)=="number" and t>=0 and t<1e12 then return t,i end
 end
end
local function close(abort)
 local r=req
 req=nil
 if not r then return end
 if abort then pcall(function() r.q:Abort() end) end
 pcall(function() r.q:Dispose() end)
end
local function reset(msg)
 close(true)
 home,session=nil,nil
 pin,auto,serial="",false,0
 notice=msg or "未配對，回傳關閉。"
 return notice
end
local function fail(msg)
 auto=false
 close(true)
 notice=msg
 return msg
end
local function counts(name)
 local ok,t=pcall(function()return GameMain:GetMod(name,true):Counts() end)
 if ok and type(t)=="table" then return t end
 return {}
end
local function num(x,max)
 if type(x)=="number" and x>=0 and x<=max and x%1==0 then return ("%.0f"):format(x) end
 return "x"
end
local function summary()
 local p,s=counts("TWJ_People59"),counts("TWJ_Sect59")
 local v={num(s.day,2147483647),num(p.disciples,128),num(p.body,128),num(p.immortal,128),num(p.outer,128),num(s.stones,2147483647),num(s.ready,12)}
 local short="原始日數 "..v[1].."  弟子 "..v[2].."\n體 "..v[3].."  仙 "..v[4].."  外門 "..v[5].."\n倉庫靈石 "..v[6].."  原位就緒 "..v[7].."/12"
 return table.concat(v,"."),short
end
local function post(op,data,expect)
 if req then return "請先按②查傳訊結果。" end
 local t,i=now()
 if not t then return fail("R0 無實時計時，未發送。") end
 local url=base..op
 local stage="R1"
 local ok=pcall(function()
  local body=data
  if op~="pair" and session.mode=="H" then body="TWJ60" end
  local U=CS.UnityEngine.Networking.UnityWebRequest
  local q=assert(U.Post(url,body,"text/plain"))
  req={q=q,start=t,clock=i,url=url,op=op,expect=expect}
  pcall(function()q.timeout=12 end)
  pcall(function()q.redirectLimit=0 end)
  stage="R2"
  if op=="pair" then
   q:SetRequestHeader("X-Twj-Probe","TWJ60")
  else
   q:SetRequestHeader("Authorization","Bearer "..session.token)
   if session.mode=="H" then q:SetRequestHeader("X-Twj-Data",data) end
  end
  stage="R3"
  assert(q:SendWebRequest())
 end)
 if not ok then return fail(stage.." POST 介面失敗，未核實。") end
 notice=({pair="配對申請",confirm="配對碼",report="數字摘要"})[op].."已提交，稍後按②。"
 return notice
end
local function poll()
 if not home then return end
 if live()~=home then return reset("已換圖或讀檔，解除配對。") end
 local t,i=now()
 if session and (not t or i~=session.clock or t<session.start or t>=session.untilTime) then
  return reset("配對已到期或計時改變，請重配。")
 end
 local a=req
 if not a then return end
 if not t or i~=a.clock or t<a.start then return reset("R0 計時改變，請重配。") end
 local q=a.q
 if not q.isDone then
  if t-a.start>=20 then return fail("R4 等候逾時，送達未核實。") end
  return
 end
 local ok,url=pcall(function()return q.url end)
 if ok and type(url)=="string" and url~=a.url then return reset("R5 回應網址變更，停止回傳。") end
 local code=tonumber(q.responseCode) or 0
 if code~=200 then
  local why="HTTP "..tostring(code)
  if code==429 then return fail(why.." 請稍後再試。") end
  if code==403 and a.op=="confirm" then
   session.fails=session.fails+1
   if session.fails<3 then return fail(why.." 配對未核，請核對八位碼。") end
  end
  if code==401 or code==403 then return reset(why.." 請重新配對。") end
  return fail(why.." 未核實，已關自動回傳。")
 end
 local s=q.downloadHandler.text
 close(false)
 if type(s)~="string" or #s>192 then return reset("R6 回應格式不符，請重配。") end
 if a.op=="pair" then
  local ref,token,mode=s:match("^PAIR%.([0-9A-F]+)%.([0-9a-f]+)%.([BH])$")
  if not ref or #ref~=8 or #token~=64 then return reset("R6 未收到配對回執。") end
  session={ref=ref,token=token,mode=mode,clock=i,start=a.start,untilTime=a.start+600,fails=0}
  notice="配對編號 "..ref.."  通道 "..mode.."\n10 分鐘內告訴站主查碼。\n按③輸入八位碼，尚未傳摘要。"
 elseif s~=a.expect then
  return reset("R7 回執不符，停止回傳。")
 elseif a.op=="confirm" then
  session.paired=true
  session.start=a.start
  session.untilTime=a.start+7200
  notice="已配對 "..session.ref.."  通道 "..session.mode.."\n④預覽，⑤傳一次。自動回傳關閉。"
 else
  notice="HTTP 200 回執吻合 "..session.ref.."\n第 "..serial.." 次　指令 #"..a.expect:match("^ACK%.R60%.%d+%.(%d+)").."（0 為手動）"
 end
end
local function send(id)
 if not session or not session.paired then return "請先完成配對。" end
 if req then return "傳訊中，請先按②。" end
 local fields=summary()
 if fields=="x.x.x.x.x.x.x" then return fail("R8 未取得讀數，不回傳。") end
 if live()~=home or serial>=99999 then return reset("請重新配對。") end
 serial=serial+1
 local data="R60."..serial.."."..num(id,99999999).."."..fields
 return post("report",data,"ACK."..data)
end
local function control(op)
 if op=="pair" or op=="auto" or op=="send" then
  local ok,busy=pcall(function()return GameMain:GetMod("TWJ_Desk61",true):Active() end)
  if ok and busy then return "63 收發中，請先回掌門 63 按⑤停止。" end
 end
 if op=="stop" then return reset("已停回傳並清除本機配對。") end
 poll()
 if op=="state" then
  local state=session and (session.paired and "已配對" or ("待配對 "..session.ref)) or "未配對"
  return state.." / 自動回傳"..(auto and "開" or "關").."\n"..notice
 end
 local map=live()
 if not map then return reset("讀檔中，已停回傳。") end
 if op=="preview" then
  local _,s=summary()
  return "本機預覽，未發送。x 代表未知。\n"..s.."\n另含序號及指令編號，送出時重讀。"
 end
 if req then return "傳訊中，請按②。" end
 if op=="pair" then
  if session then return "配對仍有效，請按②查看或⑦清除。" end
  home=map
  return post("pair","TWJ60")
 end
 if not session then return "請先按①申請配對，再按②查結果。" end
 if not session.paired then
  if op=="clear" then pin="" return "MORE" end
  if op:match("^[1-6]$") then
   pin=pin..op
   if #pin<8 then return "MORE" end
   local s=pin
   pin=""
   return post("confirm",s,"OK."..session.ref)
  end
  return "請先按③完成配對。"
 end
 if op=="send" then return send(0) end
 if op=="auto" then
  auto=true
  return "已開自動回傳，僅限本次配對。\n新遠端查詢成功後傳摘要。\n需另開掌門②自動接收。"
 end
 return "配對已完成。"
end
function M:Button(op)
 local ok,s=pcall(control,op)
 if ok then return s end
 return reset("R9 回傳介面異常，已停止。")
end
function M:Accepted(id)
 if not auto then return end
 local ok=pcall(function()
  poll()
  if not auto or not session or not session.paired then return end
  if req then return fail("R10 傳訊忙碌，請手動核對。") end
  if num(id,99999999)~="x" and id>=5901 then send(id) end
 end)
 if not ok then reset("R9 回傳介面異常，已停止。") end
end
function M:OnStep(dt)
 if not home or not dt or dt<=0 then return end
 if not pcall(poll) then reset("R9 回傳介面異常，已停止。") end
end
function M:OnLeave() reset() end
function M:OnLoad() reset() end
function M:OnAfterLoad() reset() end
