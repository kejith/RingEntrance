-- The parts of the game client the addon uses, just enough to run it without the game.
W, H = 1280, 720
function GetLocale() return LOCALE or "enUS" end
NOW = 0
unpack = unpack
local function region(kind)
  local o = { kind = kind, shown = true, alpha = 1, off = {}, scripts = {} }
  return setmetatable(o, { __index = function(t, k)
    if type(k) ~= "string" or not k:match("^%u") then return nil end
    return function() end end })
end
ALL = {}
local function tex(kind)
  local q = region(kind)
  function q:SetTexture(f) self.file = f end
  function q:SetVertexColor(r,g,b,a) self.color = {r,g,b,a or 1} end
  function q:SetColorTexture(r,g,b,a) self.color = {r,g,b,a or 1}; self.flat = true end
  function q:SetVertexOffset(i,x,y) assert(x==x and y==y,"nan"); self.off[i] = {x,y} end
  function q:SetThickness(t) self.th = t end
  function q:SetStartPoint(_,_,x,y) self.p = {x,y} end
  function q:SetEndPoint(_,_,x,y) self.q = {x,y} end
  function q:Show() self.shown = true end
  function q:Hide() self.shown = false end
  function q:SetShown(s) self.shown = s and true or false end
  function q:SetAlpha(a) assert(a==a and a>=0 and a<=1.0001,"alpha "..tostring(a)); self.alpha = a end
  function q:SetText(t) self.text = t end
  function q:SetTextColor(r,g,b) self.color={r,g,b,1} end
  function q:SetScale(s) assert(s>0); self.scale=s end
  ALL[#ALL+1] = q
  return q
end
ACTORS = {}
local function actor()
  local a = region("actor")
  function a:ClearModel() self.model=nil; self.anim=nil end
  function a:SetModelByCreatureDisplayID(id) assert(type(id)=="number"); self.model=id; self.loadAt=NOW+0.2; return LOADFAIL ~= true end
  function a:SetModelByUnit(u,...) self.model="unit"; self.args={...}; self.loadAt=NOW+0.2; return true end
  function a:IsLoaded() return self.model~=nil and NOW>=self.loadAt end
  function a:SetPosition(x,y,z) assert(x==x and y==y and z==z); self.pos={x,y,z} end
  function a:SetYaw(v) self.yaw=v end
  function a:SetPitch(v) self.pitch=v end
  function a:SetAnimationBlendOperation(op) self.op=op end
  function a:SetAnimation(id,var,speed,from) self.prev=self.anim; self.anim={id=id,speed=speed,from=from,t=NOW,cut=self.op==0}; PLAYED[#PLAYED+1]={self,self.anim} end
  ACTORS[#ACTORS+1]=a
  return a
end
PLAYED = {}
FRAMES = {}
function CreateFrame(kind, name, parent, template)
  local f = tex(kind)
  f.scripts = {}
  function f:SetScript(n, fn) self.scripts[n]=fn end
  function f:CreateTexture() return tex("texture") end
  function f:CreateLine() return tex("line") end
  function f:CreateFontString() return tex("font") end
  function f:GetSize() return W, H end
  function f:IsShown() return self.shown end
  function f:SetShown(s) if s then self:Show() else self:Hide() end end
  function f:Hide() local was=self.shown; self.shown=false; if was and self.scripts.OnHide then self.scripts.OnHide(self) end end
  function f:RegisterEvent(e) end
  if kind=="ModelScene" then
    SCENE=f
    function f:CreateActor() return actor() end
    function f:SetCameraFieldOfView(v) self.fov=v end
    function f:SetCameraPosition(x,y,z) self.cam={x,y,z} end
    function f:SetCameraOrientationByYawPitchRoll(y,p,r) self.cy,self.cp=y,p end
    function f:Project3DPointTo2D(x,y,z)
      if NOPROJECT then return end
      local cy,cp=self.cy,self.cp
      local f3={math.cos(cp)*math.cos(cy),math.cos(cp)*math.sin(cy),-math.sin(cp)}
      local r3={math.sin(cy),-math.cos(cy),0}
      local u3={r3[2]*f3[3]-r3[3]*f3[2], r3[3]*f3[1]-r3[1]*f3[3], r3[1]*f3[2]-r3[2]*f3[1]}
      local dx,dy,dz=x-self.cam[1],y-self.cam[2],z-self.cam[3]
      local d=dx*f3[1]+dy*f3[2]+dz*f3[3]
      if d<=0.01 then return end
      local s=(H/2)/math.tan(self.fov/2)/d
      -- other units and origin on purpose, the add-on has to calibrate them away
      local px=(W/2+(dx*r3[1]+dy*r3[2])*s)*1.5
      local py=(H/2-(dx*u3[1]+dy*u3[2]+dz*u3[3])*s)*1.5
      return px,py,d
    end
  end
  if name then _G[name]=f end
  FRAMES[#FRAMES+1]=f
  return f
end
UIParent=CreateFrame("Frame","UIParent")
STANDARD_TEXT_FONT="font"; UISpecialFrames={}; SlashCmdList={}
Enum={ModelBlendOperation={None=0,Anim=1}}
RACE,FACTION=2,"Horde"
function UnitRace() return "x","x",RACE end
function UnitFactionGroup() return FACTION,FACTION end
COMBAT=false
function InCombatLockdown() return COMBAT end
SOUNDS={}
function PlaySoundFile(f) if f:find("custom") then return false end SOUNDS[#SOUNDS+1]=f return true,1 end
function StopSound() end
print=function(t) LAST=t end
