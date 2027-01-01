-- Local only. Use the real, foreground remold result cards, never roll a
-- replacement list, grant a label or remove an entry from DidQueching.
local M=GameMain:NewMod("TWJ_Pick64")
local session={}
local function read(o,k) return o[k] end
local function get(o,k)
 if o~=nil then
  local ok,v=pcall(read,o,k)
  if ok then return v end
 end
 return nil
end
local function int(n,min,max)
 return type(n)=="number" and n>=min and n<=max and n%1==0
end
local function ready(w)
 return w.visible==true and w.onStage==true and w.touchable==true and w.grayed==false
end
local function partName(p,n)
 if type(p)=="string" then return p end
 if p and get(p,"Owner")~=nil and p.Owner~=n then return false end
 return get(get(p,"def"),"Name")
end
-- Verify both bindings on the result window where available. On clients
-- exposing only the parent, its NPC and selected body-tree row must match.
local function owned(w,n,key)
 local bound=get(w,"npc")
 if bound~=nil and bound~=n then return false end
 local matched=false
 for _,field in ipairs({"part","partName","partname"}) do
  local part=get(w,field)
  if part~=nil then
   if partName(part,n)~=key then return false end
   matched=true
  end
 end
 if bound==n and matched then return true end
 local b=get(get(CS,"Wnd_BodyPractice"),"Instance")
 if not b or b.isShowing~=true or b.npc~=n or b.onStage~=true or b.visible~=true then return false end
 local tree=b.contentPane.m_n166
 local i=tree.selectedIndex
 if not int(i,0,tree.numChildren-1) then return false end
 local cell=tree:GetChildAt(i)
 local body=get(cell,"data")
 if body==nil and get(tree,"GetSelectedNode") then body=get(tree:GetSelectedNode(),"data") end
 return partName(body,n)==key
end
local function labelId(id)
 return type(id)=="string" and #id<=128 and id:match("^QuenchingLabel_[%w_]+$")~=nil
end
local function catalog(pm,kind)
 local defs=pm.s_mapBodyQuenchingLabelDefs
 local count=defs.Count
 if not int(count,1,1024) then return nil end
 local names,seen={},0
 for id,d in pairs(defs) do
  if id~="Count" then
   seen=seen+1
   if seen>count then return nil end
   local name=d.DisplayName
   if type(name)=="string" and name~="" then
    -- The three ancestor definitions share the same display name.
    -- Auto mode has already verified this exact part against native body data.
    -- Only filter its two impossible variants; other collisions remain ambiguous.
    local code=type(id)=="string" and id:match("^QuenchingLabel_Lv4_([BFO])01_All$")
    if not code or not kind or code==kind:sub(1,1) then
     if names[name]~=nil or not labelId(id) then names[name]=false else names[name]=id end
    end
   end
  end
 end
 if seen==count then return names end
end
local function parse(s)
 if type(s)~="string" or #s>180 then return nil end
 s=s:match("^%s*(.-)%s*$")
 if s=="" then return nil end
 local name,level=s:match("^(.-)%s*×%s*(%d+)$")
 if not name then name,level=s:match("^(.-)%s*[xX+]%s*(%d+)$") end
 return name or s,tonumber(level)
end
local function identify(card,scan)
 local inner=card.m_n78
 local title=inner.m_n80
 if inner.visible~=true or title.visible~=true then return nil end
 local name,amount=parse(title.text)
 if not name then return nil end
 local data=get(card,"data")
 if data==nil or type(data)=="number" then data=get(inner,"data") end
 local id,lv
 if type(data)=="string" then id=data
 elseif data~=nil and type(data)~="number" then
  id=get(data,"Label") or get(data,"n")
  lv=get(data,"Lv") or get(data,"l")
  if not id or not lv then return nil end
 end
 local pm=CS.XiaWorld.PracticeMgr
 if id==nil then
  if not scan.names then scan.names=catalog(pm,scan.kind) end
  id=scan.names and scan.names[name]
 end
 if not labelId(id) or (amount and lv and amount~=lv) then return nil end
 local def=pm.Instance:GetBodyQuenchingLabelDef(id)
 if not def or name~=def.DisplayName or (get(def,"Name")~=nil and def.Name~=id) then return nil end
 lv=lv or amount or 1
 if not int(lv,1,999) then return nil end
 return {id=id,lv=lv}
end
local function focused(root)
 return CS.UnityEngine.Application.isFocused==true and CS.FairyGUI.Stage.inst.touchCount==0
  and root.modalWaiting==false and root.hasAnyPopup==false
  and not (GameMain.IsLoading and GameMain:IsLoading())
end
local function inspect(n,key,reveal,kind)
 local r=CS.FairyGUI.GRoot.inst
 if not focused(r) then return "wait","等候介面空閒" end
 local w=r:GetTopWindow()
 if not w or w:GetType().Name~="Wnd_BodyRollLabel" then return "wait","請開啟目標部位的淬體結果" end
 if not ready(w) or w.isShowing~=true or w.modalWaiting~=false then return "wait","等候詞條視窗" end
 if not owned(w,n,key) then return "hold","詞條所屬弟子或部位未核" end
 local pane=w.contentPane
 local list=pane.m_n71
 local count=list.numItems
 if not ready(pane) or not ready(list) or count==0 then return "wait","等候詞條載入" end
 if not int(count,1,24) or count~=list.numChildren then return "hold","詞條列表未核" end
 local s={kind=kind,win=w,n=n,key=key,list=list,cards={},offers={},stamp=CS.UnityEngine.Time.realtimeSinceStartup,
          frame=get(CS.UnityEngine.Time,"frameCount")}
 local hidden=false
 for i=1,count do
  local c=list:GetChildAt(i-1)
  if not ready(c) then return "wait","等候詞條可選" end
  local state=c.m_Show.selectedIndex
  if state==0 then hidden=true
  elseif state~=1 then return "hold","詞條顯示狀態未核" end
  s.cards[i]=c
 end
 if hidden then
  if reveal then
   for i,c in ipairs(s.cards) do
    if not focused(r) or r:GetTopWindow()~=w or not owned(w,n,key)
     or list:GetChildAt(i-1)~=c then return "hold","詞條視窗已變" end
    if c.m_Show.selectedIndex==0 then c.m_Show.selectedIndex=1 end
   end
  end
  return "wait","等候詞條翻開"
 end
 for i,c in ipairs(s.cards) do
  local offer=identify(c,s)
  if not offer then return "hold","詞條名稱、編號或數量未核" end
  s.offers[i]=offer
 end
 s.names=nil
 if not focused(r) or r:GetTopWindow()~=w or not owned(w,n,key) then return "hold","詞條視窗已變" end
 return s
end
local function same(a,b)
 if not a or a.win~=b.win or a.n~=b.n or a.key~=b.key or a.list~=b.list or #a.offers~=#b.offers then return false end
 for i,o in ipairs(b.offers) do
  if a.cards[i]~=b.cards[i] or a.offers[i].id~=o.id or a.offers[i].lv~=o.lv then return false end
 end
 return true
end
local function try(t,n,key,choose,kind)
 local a=t.last
 t.last=nil
 if not n or type(key)~="string" or key=="" then return "hold","目標未核" end
 local b,msg=inspect(n,key,true,kind)
 if type(b)~="table" then return b,msg end
 if not same(a,b) or b.stamp-a.stamp>2 or b.stamp<a.stamp then
  t.last=b
  return "wait","核對詞條中"
 end
 if (b.frame and b.frame==a.frame) or b.stamp-a.stamp<0.15 then
  t.last=a
  return "wait","核對詞條中"
 end
 local i=choose(b.offers)
 if not int(i,1,#a.offers) then return "hold","沒有符合設定的詞條" end
 local c=inspect(n,key,false,kind)
 if type(c)~="table" or not same(a,c) or session~=t then return "hold","詞條已變，請手選" end
 local link=c.cards[i].onClick
 if not link or not link.Call or link.isEmpty~=false or link.isDispatching~=false then return "hold","詞條按鍵未核" end
 -- Set the latch first. Event callbacks can be synchronous or throw after
 -- the game has already consumed the choice. Never try a second route.
 t.fired=true
 local ok=pcall(function()link:Call() end)
 return "clicked",ok and "已按詞條，待核實" or "詞條確認異常，不重試",a.offers[i].id
end
function M:IsTarget(n,part)
 local w=CS.FairyGUI.GRoot.inst:GetTopWindow()
 return w~=nil and w:GetType().Name=="Wnd_BodyRollLabel" and owned(w,n,part)
end
function M:Try(n,part,choose,kind)
 local t=session
 if t.fired or t.busy then return "hold","已處理或正在確認，勿重試" end
 t.busy=true
 local ok,status,msg,id=pcall(try,t,n,part,choose,kind)
 t.busy=false
 if not ok then t.last=nil return "hold","無法核實詞條介面，請手選" end
 return status,msg,id
end
function M:Reset() session={} end
M.OnLeave=M.Reset
M.OnAfterLoad=M.Reset
M.OnLoad=M.Reset
