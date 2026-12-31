local M=GameMain:NewMod("TWJ_Link54")
local r,tag,mode
local notes=""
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
 if op~="read" and not r then notes="" end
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
  tag="TWJ56GET"
  if op=="post" then
   mode="POST"
   tag="TWJ56POST"
   local url="https://postman-echo.com/post"
   local h
   local okRaw=pcall(function()
    stage="P1"
    r=assert(U.Get(url))
    stage="P2a"
    r.method="POST"
    stage="P2b"
    local data=assert(CS.System.Text.Encoding.UTF8:GetBytes(tag))
    stage="P2c"
    h=assert(N.UploadHandlerRaw(data))
    stage="P2d"
    r.uploadHandler=h
    h=nil
    stage="P2e"
    r:SetRequestHeader("Content-Type","text/plain")
   end)
   if not okRaw then
    notes="\n原路徑停於 "..stage
    close()
    if h then pcall(function() h:Dispose() end) end
    -- Only constructors are retried. No retries after sending.
    stage="P3"
    local a=pcall(function() r=assert(U.Post(url,tag,"text/plain")) end)
    if not a then
     stage="P4"
     local b=pcall(function()
      local form=CS.UnityEngine.WWWForm()
      form:AddField("probe",tag)
      r=assert(U.Post(url,form))
     end)
     if not b then
      stage="P5"
      r=assert(U.Post(url,tag))
     end
    end
    notes=notes.."，改用 "..stage
   end
  elseif op=="local" or op=="get" then
   r=assert(U.Get("https://postman-echo.com/get?probe="..tag))
   if op=="local" then close() return "A2 已建立請求，未發送。請再測 GET。" end
  else return "未知操作" end
  stage="T1a"
  local a=pcall(function() r.timeout=12 end)
  stage="T1b"
  local b=pcall(function() r.redirectLimit=0 end)
  notes=notes.."\n"..(a and "T1a 逾時已設" or "T1a 逾時用預設").." / "..(b and "T1b 禁轉址已設" or "T1b 轉址用預設")
  stage="S1"
  assert(r:SendWebRequest())
  return mode.." 已提交。請稍後按查結果。"
 end)
 if ok then return msg..notes end
 close()
 return stage.." 介面調用未完成，請記錄代碼。"..notes
end
