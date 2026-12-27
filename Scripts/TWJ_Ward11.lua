-- TaiheWuji 0.9.11, opt-in auto routing. All timers use game time.
local W=GameMain:NewMod("TWJ_Ward11")
local X=CS.XiaWorld
local sites={{62, 36, "Building_Tower", "Item_LingCrystalBlock", 4, 3, 2, 1}, {59, 33, "Building_Flag1", "Item_LingCrystalBlock", 1, 1, 0, 0}, {59, 39, "Building_Flag1", "Item_LingCrystalBlock", 1, 1, 0, 0}, {64, 33, "Building_Flag1", "Item_LingCrystalBlock", 1, 1, 0, 0}, {64, 39, "Building_Flag1", "Item_LingCrystalBlock", 1, 1, 0, 0}}
local price,span,cool=1000,60,120
local stone="Item_LingStone"
local order={"Boss_Zhulong","Boss_Feng","Boss_Long"}
local specs={
 Boss_Long={"玄武鎮海陣","蛟龍","Boss_Jiaolong_Shuiling"},
 Boss_Feng={"朱雀封焰陣","凶鳳","Boss_Xiongfeng_huoling"},
 Boss_Zhulong={"兩儀封天陣","燭龍"}
}
local function mid(k,p)return "TWJ_W11_"..k.."_"..p end
local function clock()return GameMain:GetNow()end
local function fresh()
 return {auto=false,ready=0,expiry=0,p=0,k="",id=0,spent=0,blocked=0,retained=0,layers=0,log="尚未啟動。"}
end
local S=fresh()
local poll=0
local hooks={}
local function detach()
 for name,h in pairs(hooks) do
  if h.def[h.method]==h.wrapper then
   h.def[h.method]=h.original
   hooks[name]=nil
  end
 end
end
local function txt(k)return specs[k][1]end
local function parts()
 local g,m=X.GridMgr.Inst,X.World.Instance.map
 local o=math.floor((g.Size-121)/2)-1
 if o<0 or g.GridCount~=g.Size*g.Size then return -1 end
 local flags=0
 for i,v in ipairs(sites) do
  local k=g:P2Key(o+v[1],o+v[2])
  assert(g:KeyVaild(k))
  local b=m.Things:GetThingAtGrid(k,X.g_emThingType.Building)
  if b and b.Key==k and b.BuildingState==X.g_emBuildingState.Working and b.def.Name==v[3] then
   if i>1 then flags=flags+1 end
  elseif i==1 then return -1 end
 end
 return flags
end
local function live(n)
 return n and n.IsBoss==true and n.IsPart==false and n.IsDeath==false and n.IsCorpse==false and specs[n.RaceDefName]~=nil
end
local function enemies()
 local ret={}
 local a=X.World.Instance.map.Things:GetNpcsLua(function(n)return live(n) and n.IsEnemyThing==true end)
 for i=0,a.Count-1 do
  local n=a[i]
  if live(n) and n.IsEnemyThing==true and type(n.ID)=="number" and n.ID>0 then
   local k=n.RaceDefName
   if not ret[k] or n.ID<ret[k].ID then ret[k]=n end
  end
 end
 return ret
end
local function getTarget()
 if S.id==0 then return nil end
 local n=X.ThingMgr.Instance:FindThingByID(S.id)
 if live(n) and n.RaceDefName==S.k and n.ID==S.id then return n end
end
local function has(n,key)
 local r=n.PropertyMgr:HasModifier(key)
 assert(type(r)=="boolean")
 return r
end
local function clear(n)
 for i=1,4 do
  local key=mid(n.RaceDefName,i)
  if has(n,key) then n:RemoveModifier(key) assert(not has(n,key))end
 end
end
local function forget()
 S.k="" S.p=0 S.id=0 S.expiry=0 S.base=nil
end
local function stop(reason)
 local n=getTarget()
 if n then clear(n)end
 if S.id~=0 then S.ready=clock()+cool end
 forget()
 S.log=reason
end
local function measures(n)
 local ok,v=pcall(function()return string.format("%.2f／%.2f",n:GetProperty("NpcFight_FabaoPowerAddP"),n:GetProperty("NpcFight_SpellPowerAddP")) end)
 return ok and v or "未讀到"
end
local function apply(n,p,d)
 local key=mid(n.RaceDefName,p)
 n:AddModifier(key,1,false,1,d)
 assert(has(n,key))
end
local function valid(n)
 return S.p>0 and n and n.ID==S.id and n.RaceDefName==S.k and live(n) and n.IsEnemyThing==true and clock()<S.expiry and has(n,mid(S.k,S.p))
end
local function layers(n)
 local k=specs[n.RaceDefName][3]
 if k then return math.max(0,n.LuaHelper:GetModifierStack(k))end
end
local function drain(n,base,p)
 if not base then return end
 local a=layers(n)
 local diff=math.max(0,a-base)
 local cut=math.floor(diff*p/8)
 if cut>0 then
  n:AddModifier(specs[S.k][3],1,false,-cut)
  local after=layers(n)
  S.layers=S.layers+math.max(0,a-after)
  assert(after>=base and after<a)
 end
 S.base=layers(n)
end
local function maintain()
 if S.id==0 then return end
 local n=getTarget()
 if clock()>=S.expiry then
  if n then clear(n)end
  forget() S.log="本輪結束。"
 elseif not valid(n) then stop("目標或壓制狀態消失。")
 else
  local p=math.min(parts(),S.p)
  if p<1 then stop("鎮塔或所有旗已失效。") return end
  if p<S.p then clear(n) apply(n,p,S.expiry-clock()) S.p=p end
  drain(n,S.base,p)
 end
end
local function fault()
 S.auto=false
 pcall(stop,"介面異常。")
 S.log="操作未核實，自動已停。請查靈石和陣況，必要時讀回測試備份。"
end
local function strength(n)
 if not valid(n) then return 0 end
 return math.max(0,math.min(S.p,parts()))
end
-- Only offset actual positive gains during one specific original skill.
local function capture(n)
 local p=strength(n)
 if p>0 then return {p,n.LingV,layers(n)} end
end
local function after(n,b)
 if not b or not valid(n) then return end
 local now=n.LingV
 local cut=math.max(0,now-b[2])*b[1]/8
 if cut>0 then
  n:AddLing(-cut)
  local delta=now-n.LingV
  S.retained=S.retained+math.max(0,delta)
  assert(delta>0 and delta<=cut+math.max(2,now*0.000001))
 end
 drain(n,b[3],b[1])
end
-- For each qualifying pair of judgements at full strength, cancel one secondary strike.
local function shield(skill,base)
 local n=skill.bind
 local p=strength(n)
 if p<1 then return end
 local id=skill.data.targetid
 if not id or id<=0 then return end
 local t=X.ThingMgr.Instance:FindThingByID(id)
 if not t or t.IsDeath or t.ThingType~=X.g_emThingType.Npc then return end
 local day=base=="Zhulong_guangzhishenpan"
 if day and t.PropertyMgr.Practice:GetPenalty()<=30 then return end
 if not day and t.Needs:GetNeedValue("MindState")>=50 then return end
 S.credit=(S.credit or 4)+p
 if S.credit<8 then return end
 S.credit=S.credit-8
 return id
end
local function install(name,method,base)
 local mod=GameMain:GetMod("_SkillAction",true)
 local def=mod and mod.tbSkills[name]
 if not def or type(def[method])~="function" then return false end
 if hooks[name] then
  local h=hooks[name]
  if h.def==def then return h.wrapper==def[method] end
  if h.def[h.method]==h.wrapper then h.def[h.method]=h.original end
 end
 local original=def[method]
 local function wrapper(skill,...)
  if S.id==0 or not skill.bind or skill.bind.ID~=S.id then return original(skill,...)end
  if not base then
   local ok,b=pcall(capture,skill.bind)
   local result=original(skill,...)
   if not ok or (b and not pcall(after,skill.bind,b)) then fault()end
   return result
  end
  local ok,id=pcall(shield,skill,base)
  if not ok then fault()end
  if not ok or not id then return original(skill,...)end
  -- Preserve original beam cleanup, then cast the base hit once.
  skill.data.targetid=nil
  local cleaned=pcall(original,skill,...)
  skill.data.targetid=id
  local cast=pcall(function()skill.bind:DoCastSkillLua(base,skill.bind.Key,id,{id})end)
  if cleaned and cast then S.blocked=S.blocked+1 else fault()end
 end
 hooks[name]={wrapper=wrapper,original=original,def=def,method=method}
 def[method]=wrapper
 return def[method]==wrapper
end
local function setup(k)
 if k=="Boss_Long" then return install("jiaolong_tianyaohuaxue","Cast") end
 if k=="Boss_Feng" then return install("xiongfeng_tunhuo","Enter") end
 return install("zhulong_guangzhishenpan","Leave","Zhulong_guangzhishenpan")
    and install("zhulong_shenanzhiyuan","Leave","Zhulong_shenanzhiyuan")
end
local function begin(k)
 local t=clock()
 if S.id~=0 or t<S.ready then return "已有陣法或冷卻未完。" end
 local p=parts()
 if p<=0 then return "需鎮塔及至少一面龍旗。" end
 local pool=enemies()
 if k=="auto" then
  for _,r in ipairs(order) do if pool[r] then k=r break end end
  if k=="auto" then return "待敵。" end
 end
 local n=pool[k]
 if not n then return "找不到指定敵方凶獸本體。" end
 if not setup(k) then S.auto=false return "技能介面未就緒，自動暫停。未扣費。" end
 local m=X.World.Instance.map
 if m.Things:CheckItemCount(stone,price)~=true then return "地圖可用靈石不足一千，未啟動。" end
 for i=1,4 do if has(n,mid(k,i)) then return "目標仍有殘留狀態，未扣費。" end end
 assert(X.ThingMgr.Instance:FindThingByID(n.ID).ID==n.ID)
 local b=layers(n)
 local m0=measures(n)
 local ok=pcall(apply,n,p,span)
 if not ok then S.auto=false clear(n) return "壓制未確認，未扣費，已停自動。" end
 local paid,result=pcall(function()return m:CostItemInMap(stone,price)end)
 if not paid or result~=true then
  S.auto=false
  clear(n)
  if not paid or result~=false then error("payment uncertain")end
  return "扣款遭拒，壓制已撤，已停自動。"
 end
 S.id=n.ID S.k=k S.p=p S.base=b S.spent=S.spent+price
 S.expiry=t+span S.ready=S.expiry+cool S.initial=m0
 return txt(k).."啟動，已扣一千靈石。"
end
local function status()
 local t=clock()
 local r=parts()
 local line=r<0 and "未見鎮塔" or ("龍旗 "..r.."/4")
 local n=getTarget()
 if n then line=line.."　"..txt(S.k).." "..S.p.."/4　餘 "..math.ceil(S.expiry-t).." 秒"
 else line=line.."　冷卻 "..math.max(0,math.ceil(S.ready-t)).." 秒" end
 if n then line=line.."\n法寶／術法 "..(S.initial or "?").." → "..measures(n) end
 local list=enemies()
 local who={}
 for _,k in ipairs(order)do if list[k]then who[#who+1]=specs[k][2]end end
 return "自動"..(S.auto and "開" or "關").."　"..line.."\n敵方 "..(#who>0 and table.concat(who,"、") or "未發現").."　累計耗石 "..S.spent.."\n抑制回靈 "..math.floor(S.retained).."　消減層數 "..S.layers.."　擋追加 "..S.blocked.."\n"..S.log
end
local function action(k)
 if k=="stop" then S.auto=false stop("已停自動及撤陣。")
 elseif k=="off" then S.auto=false S.log="已停自動，現有陣法持續至結束。"
 elseif k=="on" then S.auto=true poll=0 S.log="已開自動，每次一千靈石。"
 elseif k=="read" then return status()
 elseif specs[k]then S.log=begin(k)
 else error("unknown command")end
 return S.log
end
function W:Button(k)
 local ok,v=pcall(action,k)
 if not ok then fault()return S.log end
 return v
end
local function step()
 if GameMain.IsLoading and GameMain:IsLoading() then return end
 local t=clock()
 if t<poll then return end
 poll=t+1
 maintain()
 if S.auto and S.id==0 and t>=S.ready then S.log=begin("auto")end
end
function W:OnStep(dt)
 if not S.auto and S.id==0 then return end
 if not pcall(step)then fault()end
end
function W:OnSave()
 local d={}
 for k,v in pairs(S)do d[k]=v end
 return d
end
function W:OnLoad(d)
 S=fresh() poll=0
 detach()
 if type(d)=="table" then for k,v in pairs(d)do S[k]=v end end
end
function W:OnAfterLoad()
 poll=0
 if S.id~=0 then
  local ok,yes=pcall(setup,S.k)
  if not ok or not yes then fault()end
 end
end
function W:OnLeave() S=fresh() poll=0 detach() end
