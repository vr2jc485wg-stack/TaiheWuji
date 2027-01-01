-- 0.9.59. Public, read-only, latest-value channel. No downloaded code or parameters.
local M=GameMain:NewMod("TWJ_Agent59")
local endpoint="https://raw.githubusercontent.com/vr2jc485wg-stack/TaiheWuji/refs/heads/twj-commands/command.json"
local api="https://api.github.com/repos/vr2jc485wg-stack/TaiheWuji/contents/command.json?ref=twj-commands"
local routes={
 STATUS="TWJ_Sect59", BUILDING_CHECK="TWJ_Sect59", DRAGON_CHECK="TWJ_Sect59",
 DISCIPLES="TWJ_People59", BODY_CHECK="TWJ_People59", CULTIVATION_CHECK="TWJ_People59"
}
local function allowed(c) return c=="PING" or c=="STOP" or routes[c]~=nil end
local function validId(i)
 return type(i)=="number" and i>=5901 and i<=99999999 and i%1==0
end
-- Intentionally one narrow JSON profile. Reject extra and duplicate keys, escape
-- sequences, reordered fields, arguments, trailing text and noncanonical IDs.
local function parse(s)
 if type(s)~="string" or #s>192 then return nil,"D1 內容空缺或過長" end
 local id,cmd=s:match('^%s*{%s*"v"%s*:%s*1%s*,%s*"channel"%s*:%s*"twj59"%s*,%s*"id"%s*:%s*([1-9][0-9]*)%s*,%s*"cmd"%s*:%s*"([A-Z_]+)"%s*}%s*$')
 if not id or #id>8 or not validId(tonumber(id)) then return nil,"D2 格式、頻道或編號不符" end
 if not allowed(cmd) then return nil,"D3 指令不在清單" end
 return tonumber(id),cmd
end
local function numberTime(n)
 if type(n)=="number" and n>=0 and n<1e12 then return n end
end
local clocks={
 {read=function()return CS.UnityEngine.Time.realtimeSinceStartup end,interval=30,label="30 實秒"},
 {read=function()return os.time() end,interval=30,label="30 實秒"},
 {read=function()return GameMain:GetNow() end,interval=180,label="180 遊戲秒"}
}
local clock
local function now()
 if clock then
  local ok,t=pcall(clock.read)
  if ok then return numberTime(t) end
  return nil
 end
 for _,c in ipairs(clocks) do
  local ok,t=pcall(c.read)
  if ok and numberTime(t) then clock=c return t end
 end
end
local function liveMap()
 if GameMain.IsLoading and GameMain:IsLoading() then return nil end
 return CS.XiaWorld.World.Instance.map
end
local function title(id,c) return ("#%.0f "):format(id)..c end
local function query(c)
 if c=="PING" then return {"動態 PING 已識別，僅顯示。"} end
 local name=routes[c]
 if not name then return nil end
 local ok,v=pcall(function()return GameMain:GetMod(name,true):Query(c) end)
 if not ok then return nil end
 if type(v)=="string" then v={v} end
 if type(v)~="table" or #v<1 or #v>40 then return nil end
 for i=1,#v do
  if type(v[i])~="string" or #v[i]<1 or #v[i]>1300 then return nil end
 end
 return v
end
local seen,prev=0,""
local auto,failures,due=false,0,0
local active,home,displayMap
local result,localResult,page,localPage
local note="尚未接收。"
local function close(cancel)
 local a=active
 active=nil
 if a then
  if cancel then pcall(function() a.req:Abort() end) end
  pcall(function() a.req:Dispose() end)
 end
end
local function stop()
 auto=false
 due=0
 home=nil
 close(true)
end
local function reset()
 stop()
 failures=0
 clock=nil
 displayMap=nil result=nil localResult=nil page=1 localPage=1
end
local function show(report,i)
 if not report then return "" end
 local total=#report.pages
 return report.label..(total>1 and ("  "..i.."/"..total) or "").."\n"..report.pages[i]
end
local function later()
 if not auto then return end
 local t=now()
 if not t then stop() note=note.."；計時失效，已停" return end
 due=t+clock.interval*(2^math.min(failures,2))
end
local function fail(reason,hard)
 close(true)
 failures=failures+1
 note=reason
 if auto and (hard or failures>=3) then
  stop() note=note.."，已停自動"
 else later() end
end
local function process(s)
 local id,c=parse(s)
 if not id then fail(c,true) return end
 local desc=title(id,c)
 if id==seen and c~=prev then fail("D4 同編號不同指令，已拒絕",true) return end
 if id==seen and c=="STOP" then
  stop() failures=0 note="重複 "..desc.."，保持停止。" return
 end
 if id<=seen then
  note=(id==seen and "重複 " or "舊指令 ")..desc.."，已略過"
  failures=0 later() return
 end
 if c=="STOP" then
  stop() seen=id prev=c failures=0 result=nil
  note=desc.." 已停掌門接收。"
  return
 end
 local pages=query(c)
 if not pages then fail("Q1 "..desc.." 查詢未完成，可再收",false) return end
 seen=id prev=c
 result={label="HTTP 200 "..desc,pages=pages}
 page=1
 failures=0
 note="已接收"
 later()
end
local function poll()
 local a=active
 if not a then return end
 if liveMap()~=a.map then reset() note="M1 讀檔或換圖，已停接收。" return end
 if not a.req.isDone then
  if a.start then
   local t=now()
   if not t or t<a.start or t-a.start>=a.limit then fail("N3 接收逾時",false) end
  end
  return
 end
 local code=tonumber(a.req.responseCode) or 0
 if code~=200 then fail("HTTP "..tostring(code).."，未處理",false) return end
 -- Some mobile bridges omit both redirectLimit and the URL getter.
 -- If exposed, reject any final address outside this exact resource.
 local urlOK,url=pcall(function() return a.req.url end)
 if urlOK and type(url)=="string" and url~=a.url then
  fail("N4 回應網址變更，已拒絕",true) return
 end
 local s=a.req.downloadHandler.text
 close(false)
 process(s)
end
local function submit(map,alternate)
 if active then return "已有請求，請按④查結果。" end
 -- Manual backup has a separate cache. Never poll the rate-limited API.
 local url=alternate and api or endpoint
 local ok=pcall(function()
  local q=assert(CS.UnityEngine.Networking.UnityWebRequest.Get(url))
  local a={req=q,url=url,map=map}
  active=a
  if alternate then q:SetRequestHeader("Accept","application/vnd.github.raw+json") end
  a.start=now()
  a.limit=(clock and clock.interval==180) and 180 or 20
  pcall(function() q.timeout=12 end)
  pcall(function() q.redirectLimit=0 end)
  assert(q:SendWebRequest())
 end)
 if not ok then fail("N1 無法發出 GET",false) return note end
 note="已提交，稍後按④。"
 return note
end
local function control(op)
 if op=="stop" then
  stop() failures=0 note="已停止掌門接收，保留已處理編號。"
  return note
 end
 local map=liveMap()
 if not map then reset() note="讀檔中或無地圖，已停止接收。" return note end
 if displayMap and displayMap~=map then
  reset() note="M1 已換圖，已停止接收。" return note
 end
 displayMap=map
 if op=="once" or op=="auto" or op=="backup" then
  if active then return "已有請求，請按④查結果。" end
  if op=="auto" then
   if auto then return "自動接收已開，按④查結果或⑤停止。" end
   if not now() then return "無可用時鐘，請按①手動接收。" end
   home=map auto=true failures=0
   local m=submit(map)
   return (auto and ("自動接收開，每 "..clock.label.." 一次。\n") or "")..m
  end
  return submit(map,op=="backup")
 end
 if op=="state" then
  local s=seen>0 and title(seen,prev) or "無"
  return "自動"..(auto and ("開，每 "..clock.label) or "關").." / "..(active and "接收中" or "空閒")..
   "\n已處理至 "..s.."\n"..note.."\n只讀，結果留本機。⑤可停止。"
 end
 if op=="read" or op=="next" then
  local old=result
  poll()
  if active then return "接收中，請稍後再按④。逾 20 秒可按⑤停止。" end
  if op=="next" and result and old==result then page=page%#result.pages+1 end
  if not result then return note end
  local prefix=note=="已接收" and "" or (note.."\n上次 ")
  return prefix..show(result,page)
 end
 if routes[op] then
  local pages=query(op)
  if not pages then return "Q1 本機查詢未完成。" end
  localResult={label="本機 "..op,pages=pages} localPage=1
  return show(localResult,localPage)
 end
 if op=="localnext" then
  if not localResult then return "請先選一項本機查詢。" end
  localPage=localPage%#localResult.pages+1
  return show(localResult,localPage)
 end
 return "未知操作。"
end
local function fault()
 stop() note="N2 介面異常，已停止接收。"
end
function M:Button(op)
 local ok,msg=pcall(control,op)
 if not ok then fault() return note end
 return msg
end
local function step()
 if active then poll() return end
 if not auto then return end
 if not home or liveMap()~=home then reset() note="M1 讀檔或換圖，已停接收。" return end
 local t=now()
 if not t then fail("C1 時鐘不可用",true) return end
 if t>=due then submit(home) end
end
function M:OnStep(dt)
 if not active and not auto then return end
 if not dt or dt<=0 then return end
 if not pcall(step) then fault() end
end
function M:OnSave()
 return {v=1,last=seen,cmd=prev}
end
function M:OnLoad(d)
 reset() seen=0 prev=""
 note="讀檔後自動關閉。"
 if type(d)=="table" and d.v==1 and validId(d.last) and type(d.cmd)=="string" and allowed(d.cmd) then
  seen=d.last prev=d.cmd
  note="已恢復 "..title(seen,prev).."，自動關閉。"
 end
end
function M:OnAfterLoad() reset() end
function M:OnLeave() reset() seen=0 prev="" note="尚未接收。" end
