local M=GameMain:NewMod("TWJ_Link54")
local r,tag,mode
local function close()
 local q=r
 r=nil
 if q then
  pcall(function() if not q.isDone then q:Abort() end end)
  pcall(function() q:Dispose() end)
 end
end
function M:OnLeave() close() end
function M:OnLoad() close() end
function M:Button(op)
 if op=="stop" then close() return "已清除本次測試。" end
 local stage="A0"
 local ok,msg=pcall(function()
  if op=="read" then
   if not r then return "沒有待查請求。" end
   stage="R1"
   if not r.isDone then return "等待中，稍後再查。超過 20 秒請按停止。" end
   stage="R2"
   local code=tonumber(r.responseCode) or 0
   local result=mode.." HTTP "..tostring(code)
   if code==200 then
    stage="R3"
    local body=r.downloadHandler.text
    result=result..(type(body)=="string" and body:find(tag,1,true) and " 回聲吻合" or " 回聲不符")
   end
   close()
   return result
  end
  if r then return "請先查結果或停止。" end
  local N=CS.UnityEngine.Networking
  local U=assert(N.UnityWebRequest)
  stage="A1"
  mode="GET"
  tag="TWJ54GET"
  if op=="post" then
   mode="POST"
   tag="TWJ54POST"
   stage="P1"
   r=assert(U.Get("https://postman-echo.com/post"))
   stage="P2"
   r.method="POST"
   local h=N.UploadHandlerRaw(CS.System.Text.Encoding.UTF8:GetBytes(tag))
   r.uploadHandler=h
   r:SetRequestHeader("Content-Type","text/plain")
  elseif op=="local" or op=="get" then
   r=assert(U.Get("https://postman-echo.com/get?probe="..tag))
   if op=="local" then close() return "A2 已建立請求，未發送。請再測 GET。" end
  else return "未知操作" end
  stage="T1"
  r.timeout=12
  r.redirectLimit=0
  stage="S1"
  assert(r:SendWebRequest())
  return mode.." 已提交。請稍後按查結果。"
 end)
 if ok then return msg end
 close()
 return stage.." 介面調用未完成，請記錄代碼。"
end
