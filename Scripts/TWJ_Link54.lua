local M=GameMain:NewMod("TWJ_Link54")
local r,tag,mode
local notes=""
local seen=false
local function ping(body)
 if type(body)~="string" or #body>128 or not body:match('^%s*{%s*"id"%s*:%s*5801%s*,%s*"cmd"%s*:%s*"PING"%s*}%s*$') then
  return " 格式不符，未處理"
 end
 if seen then return " 重複 5801，已略過" end
 seen=true
 return " PING 5801 已識別（僅顯示）"
end
local function shape(body,key)
 local t=body:match('"'..key..'"%s*:%s*(%S)')
 if not t then return "-" end
 return ({['{']="物件",['[']="陣列",['"']="文字",n="null"})[t] or "其他"
end
local function diagnose(body,q)
 local sent="?"
 pcall(function()
  local n=tonumber(q.uploadedBytes)
  if n and n>=0 and n<1000000 then sent=tostring(n) end
 end)
 if type(body)~="string" then return " 回應非字串，未核實" end
 local details="\n上傳 "..sent.." B / 回應 "..#body.." B"
 local status="未見標記"
 local field=mode=="POST JSON" and "json" or "form"
 local obj='"'..field..'"%s*:%s*{%s*"probe"%s*:%s*"'..tag..'"%s*}'
 if mode=="POST TEXT" and body:find('"data"%s*:%s*"'..tag..'"') then
  status="回聲吻合 data"
 elseif mode~="POST TEXT" and body:find(obj) then
  status="回聲吻合 "..field
 elseif mode=="POST JSON" and body:find('"data"%s*:%s*{%s*"probe"%s*:%s*"'..tag..'"%s*}') then
  status="回聲吻合 data"
 elseif mode=="POST TEXT" and body:find('"data"%s*:%s*"data:[^"]-;base64,VFdKNTZQT1NU"') then
  status="回聲吻合 Base64"
 elseif body:find(tag,1,true) then status="有標記，欄位待核"
 elseif #body==0 then status="空回應"
 elseif body:find('"data"%s*:%s*""') then status="data 空白"
 elseif body:find('"data"%s*:%s*null') then status="data 為 null"
 elseif body:find('"data"%s*:') then status="有 data，未見標記"
 end
 local bytes=body:match('"content%-length"%s*:%s*"?(%d+)')
 local mime=body:match('"content%-type"%s*:%s*"([^"]*)"') or ""
 local kind=mime:find("application/json",1,true) and "JSON" or mime:find("text/plain",1,true) and "TEXT" or mime=="" and "?" or "其他"
 local raw=mode=="POST JSON" and '{"probe":"'..tag..'"}' or tag
 local b64=mode=="POST JSON" and "eyJwcm9iZSI6IlRXSjU3SlNPTiJ9" or "VFdKNTZQT1NU"
 local seq={}
 for i=1,#raw do seq[i]=tostring(raw:byte(i)) end
 local compact=body:gsub("%s","")
 local nums="["..table.concat(seq,",").."]"
 if mode~="POST FORM" then
  if compact:find('"data":'..nums,1,true) or compact:find('"data":{"type":"Buffer","data":'..nums..'}',1,true) then
   status="回聲吻合 位元組"
  elseif body:find('"data"%s*:%s*"data:[^"]-;base64,'..b64..'"') or body:find('"data"%s*:%s*"'..b64..'"') then
   status="回聲吻合 Base64"
  end
 end
 return " "..status..details.."\n回傳標頭 "..kind.." 長度 "..(bytes and #bytes<=6 and bytes or "?").." / 預期 "..#raw.."\ndata "..shape(body,"data").." / json "..shape(body,"json")
end
local function close()
 local q=r
 r=nil
 if q then
  pcall(function() if not q.isDone then q:Abort() end end)
  pcall(function() q:Dispose() end)
 end
end
function M:OnLeave() close() seen=false end
function M:OnLoad() close() seen=false end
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
    if mode=="PING" then result=result..ping(body)
    elseif mode~="GET" then result=result..diagnose(body,r) else
    result=result..(type(body)=="string" and body:find(tag,1,true) and " 回聲吻合" or " 回聲不符")
    end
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
  if op=="post" or op=="plain" or op=="form" then
   local url="https://postman-echo.com/post"
   if op=="post" then
    mode="POST JSON"
    tag="TWJ57JSON"
    stage="J1"
    r=assert(U.Post(url,'{"probe":"'..tag..'"}',"application/json"))
   elseif op=="form" then
    mode="POST FORM"
    tag="TWJ57FORM"
    stage="F1"
    local form=CS.UnityEngine.WWWForm()
    stage="F2"
    form:AddField("probe",tag)
    stage="F3"
    r=assert(U.Post(url,form))
   else
    mode="POST TEXT"
    tag="TWJ56POST"
    stage="P3"
    r=assert(U.Post(url,tag,"text/plain"))
   end
  elseif op=="ping" then
   mode="PING"
   stage="G1"
   r=assert(U.Get("https://raw.githubusercontent.com/vr2jc485wg-stack/TaiheWuji/0.9.58/TWJ58.json"))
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
