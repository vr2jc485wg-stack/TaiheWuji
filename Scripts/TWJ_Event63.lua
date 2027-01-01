-- Session-only, main-thread UI heartbeat. Never change game speed or bypass a choice.
-- All optional XLua bindings must be probed; desktop support does not imply iPad support.
local M=GameMain:NewMod("TWJ_Event63")
local active
local function safe(fn,...)
 local ok,v=pcall(fn,...)
 if ok then return v end
end
local function read(o,k) return o[k] end
local function get(o,k)
 if o~=nil then return safe(read,o,k) end
end
local function current()
 if GameMain.IsLoading and GameMain:IsLoading() then return nil end
 return CS.XiaWorld.World.Instance.map
end
local function unity() return CS.UnityEngine.Time.realtimeSinceStartup end
local function wall() return os.time() end
local function now(fn)
 local t=safe(fn)
 if type(t)=="number" and t>=0 and t<1e12 then return t end
end
local function trim(v)
 if type(v)=="string" and #v<=256 then return v:match("^%s*(.-)%s*$") end
end
local function visitor(pane)
 local title=trim(pane.m_frame.title)
 local body=trim(pane.m_desc.text)
 return (title=="仙友来访" and body=="一名仙友来拜访你的门派，他大概是想住几天。") or
        (title=="仙友來訪" and body=="一名仙友來拜訪你的門派，他大概是想住幾天。")
end
-- Some story buttons use a named text child instead of GButton.title.
-- Check the actual visible caption; a selectable index of 1 is never enough.
local function knownLabel(item)
 local found=false
 local function check(s)
  if s==nil then return true end
  s=trim(s)
  if s=="知道了" then found=true return true end
  return s=="" or s=="1"
 end
 if not check(get(item,"title")) or not check(get(item,"text")) then return false end
 local n=item.numChildren
 if type(n)~="number" or n<0 or n>24 or n%1~=0 then return false end
 local visible=false
 for i=0,n-1 do
  local child=item:GetChildAt(i)
  if child.visible==true then
   local text=child.text
   if trim(text)=="知道了" then visible=true end
   if not check(text) then return false end
  end
 end
 return found and visible
end
local function isStory(win)
 local cls=get(CS,"Wnd_StorySelect")
 if cls and typeof then
  local typ=safe(typeof,cls)
  if typ then return win:GetType()==typ end
 end
 return win:GetType().Name=="Wnd_StorySelect"
end
local function ready(o)
 return o.visible==true and o.touchable==true and o.onStage==true and o.grayed==false
end
local function inspect()
 local root=CS.FairyGUI.GRoot.inst
 local win=root:GetTopWindow()
 if not win or not isStory(win) then return 2 end
 if win.isShowing~=true or not ready(win) or win.modalWaiting~=false or root.modalWaiting~=false or
    root.hasAnyPopup~=false or CS.FairyGUI.Stage.inst.touchCount~=0 or
    CS.UnityEngine.Application.isFocused~=true then return 7,win end
 local pane=win.contentPane
 if not ready(pane) then return 7,win end
 if not visitor(pane) then return 4,win end
 local list=pane.m_selection
 if list.numItems~=1 or list.numChildren~=1 then return 5,win end
 local item=list:GetChildAt(0)
 if not ready(list) or not ready(item) then return 7,win end
 if not knownLabel(item) then return 6,win end
 local link=list.onClickItem
 if not link or not link.Call or link.isEmpty~=false or link.isDispatching~=false then return 8,win end
 if root:GetTopWindow()~=win or list:GetChildAt(0)~=item then return 7,win end
 return 9,win,item,link
end
local function check(s,t)
 local ok,code,win,item,link=pcall(inspect)
 if not ok then code=3 end
 s.state=code
 if code~=9 then
  s.candidate,s.item,s.first=nil,nil,nil
  if code==2 then
   s.block=nil
   if s.tried then
    -- Do not re-arm a reused window during the close animation.
    s.away=s.away or t
    if t-s.away>=1.5 then
     s.tried,s.away=nil,nil
     if not s.failed then s.gone=true end
    end
   end
   if s.gone then s.state=14 end
  else
   s.away=nil
   if win and s.block~=win and s.tried~=win then
    s.block=win
    s.skipped=math.min(9999,s.skipped+1)
   end
  end
  return
 end
 s.away,s.gone=nil,nil
 if s.tried==win then s.state=s.failed and 11 or 12 return end
 if s.candidate~=win or s.item~=item or not s.first or t-s.first>3 then
  s.candidate,s.item,s.first=win,item,t
  return
 end
 if t-s.first<0.8 then return end
 if active~=s or not s.enabled or safe(current)~=s.map then return end
 -- Latch before dispatch, including any ambiguous error or re-entrant callback.
 s.tried,s.first=win,nil
 s.calls=math.min(9999,s.calls+1)
 local called=pcall(function() link:Call(item) end)
 s.failed=not called
 s.state=called and 10 or 11
end
local function valid(s,t)
 return t and t>=s.last and t<s.limit and safe(current)==s.map
end
function M:Pulse()
 local s=active
 if not s or not s.enabled or s.scanning then return end
 local t=now(s.clock)
 if not valid(s,t) then s.enabled,s.state=false,13 return end
 s.last=t
 if t<s.nextScan then return end
 s.nextScan=t+0.35
 s.scanning=true
 if not pcall(check,s,t) then s.state=3 end
 s.scanning=false
end
local function tick(ticket)
 local s=active
 if not s or ticket~=s.ticket or s.busy then return end
 local t=now(s.clock)
 if t and t>=s.last and t<s.due then return end
 s.busy=true
 s.beat=t
 if t then s.due=t+0.4 end
 -- Let the session handle expiry, map changes, and in-flight requests first.
 local ok=pcall(s.pump)
 if active==s then
  if not ok or not valid(s,t) then M:Stop() else M:Pulse() end
 end
 s.busy=false
end
local function register(s,kind)
 local token={}
 local function fire() pcall(tick,token) end
 local device,delegate
 local function remove()
  if kind==2 then device:Remove(delegate) else device:afterUpdate("-",delegate) end
 end
 local ok=pcall(function()
  local gui=CS.FairyGUI
  if kind==2 then
   device=assert(gui.Timers.inst)
   assert(device.Remove)
   delegate=safe(function() return gui.TimerCallback(fire) end) or fire
   assert(device:Add(0.4,0,delegate)~=false)
  else
   device=assert(gui.Stage.inst)
   delegate=safe(function() return CS.System.Action(fire) end) or fire
   assert(device:afterUpdate("+",delegate)~=false)
  end
 end)
 if not ok then
  if device and delegate then pcall(remove) end
  return false
 end
 s.ticket,s.remove,s.source=token,remove,kind
 return true
end
function M:Stop()
 local old=active
 active=nil
 if old and old.remove then pcall(old.remove) end
end
function M:Start(callback)
 self:Stop()
 local map=safe(current)
 local clock=now(unity) and unity or wall
 local t=now(clock)
 if not map or not t or type(callback)~="function" then return false end
 local s={clock=clock,map=map,last=t,limit=t+14400,due=t,nextScan=t,pump=callback,
          enabled=false,source=1,state=0,calls=0,skipped=0}
 active=s
 if not register(s,2) then register(s,3) end
 return true
end
function M:Counts()
 local s=active
 if not s then return {0,0,0,0,0,0} end
 local t=now(s.clock)
 local running=t and s.beat and t>=s.beat and t-s.beat<=3
 return {s.enabled and 1 or 0,s.source==1 and 1 or (running and 3 or 2),s.state,s.calls,s.skipped,s.source}
end
local states={[0]="已關閉","等候通知","未見故事窗","未能檢查介面","其他事件留待決定",
 "選項數不符","選項文字未核","視窗遮擋或操作中","選項事件未就緒","核對中",
 "已呼叫，待核","呼叫異常，不重試","同窗不重按","場景或計時已變","已不見該視窗"}
function M:Button(op)
 local s=active
 if not s then return "請先開啟一鍵自動收發。" end
 if op=="on" and not s.enabled then
  if not valid(s,now(s.clock)) then return "配對已失效，未啟用。" end
  s.enabled,s.state=true,1
 elseif op=="off" then
  s.enabled,s.state,s.candidate,s.item,s.first=false,0,nil,nil,nil
 end
 local info=self:Counts()
 local heart=({"僅遊戲更新","待介面計時","介面計時正常"})[info[2]] or "無"
 return "仙友來訪自動確認"..(s.enabled and "開" or "關").."　"..heart..
  "\n"..states[s.state].."　呼叫 "..s.calls.."　保留 "..s.skipped..
  "\n僅本次連線，僅限指定通知及單一「知道了」。"
end
function M:OnLoad() self:Stop() end
function M:OnAfterLoad() self:Stop() end
function M:OnLeave() self:Stop() end
