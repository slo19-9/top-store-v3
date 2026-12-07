--===================================================================
--  TOP STORE V3 · VENICE  |  NEON + SILENT AIM PRO
--  Place: ARABSPIN (88333682244532)  ·  Base: https://top-store-1.ai.studio
--===================================================================
local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local HttpService  = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local Lighting     = game:GetService("Lighting")
local VIM          = game:GetService("VirtualInputManager")
local TS           = game:GetService("TeleportService")

local LP   = Players.LocalPlayer
local HOST = (gethui and gethui()) or game:GetService("CoreGui")
for _,n in ipairs({"TopStoreV3","TopStoreV3Menu","TopStoreV3ESP"}) do
	local o = HOST:FindFirstChild(n)
	if o then o:Destroy() end
end

local PLACE_ID = 88333682244532

if game.PlaceId ~= PLACE_ID then
	local g = Instance.new("ScreenGui")
	g.Name = "TopStoreWrongPlace"
	g.IgnoreGuiInset = true
	g.Parent = HOST
	local f = Instance.new("Frame")
	f.Size = UDim2.fromOffset(370,156)
	f.Position = UDim2.new(0.5,0,0.5,0)
	f.AnchorPoint = Vector2.new(0.5,0.5)
	f.BackgroundColor3 = Color3.fromRGB(7,6,12)
	f.BorderSizePixel = 0
	f.Parent = g
	local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0,14); cr.Parent = f
	local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(168,85,247); st.Thickness = 1.5; st.Parent = f
	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1,-30,0,64)
	t.Position = UDim2.fromOffset(15,16)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold
	t.TextSize = 14
	t.TextWrapped = true
	t.TextColor3 = Color3.fromRGB(240,236,250)
	t.Text = "TOP STORE V3 يعمل فقط داخل ARABSPIN\nأنت الآن في لعبة أخرى."
	t.Parent = f
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1,-30,0,40)
	b.Position = UDim2.fromOffset(15,96)
	b.BackgroundColor3 = Color3.fromRGB(168,85,247)
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBlack
	b.TextSize = 13
	b.TextColor3 = Color3.new(1,1,1)
	b.Text = "JOIN ARABSPIN"
	b.Parent = f
	local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0,10); bc.Parent = b
	b.MouseButton1Click:Connect(function() TS:Teleport(PLACE_ID) end)
	return
end

local ADMIN_KEY = "admintopstore987"

local LICENSE = {
	Base    = "https://top-store-1.ai.studio",
	Verify  = "/api/licenses/verify",
	Admin   = "/api/licenses/admin",
	Beat    = "/api/licenses/heartbeat",
	Product = "top-store-v3",
	Version = "3.6.0",
	Grace   = 12 * 60 * 60,
	StorePage = "https://top-store-1.ai.studio/licenses",
}

local C = {
	bg=Color3.fromRGB(7,6,12), panel=Color3.fromRGB(14,10,22), card=Color3.fromRGB(24,17,36),
	card2=Color3.fromRGB(34,24,50), line=Color3.fromRGB(58,42,86),
	accent=Color3.fromRGB(168,85,247), accent2=Color3.fromRGB(34,211,238), hot=Color3.fromRGB(236,72,153),
	text=Color3.fromRGB(243,239,252), sub=Color3.fromRGB(158,142,192),
	off=Color3.fromRGB(52,38,74), ok=Color3.fromRGB(52,211,153), bad=Color3.fromRGB(251,113,133),
	warn=Color3.fromRGB(253,224,71), gold=Color3.fromRGB(251,191,36),
}

local Config = {
	MenuKey={t="Key",v=Enum.KeyCode.F1}, AimKey={t="Key",v=Enum.KeyCode.E},
	Aim=false, Mode="Hold", Method="Auto", FOV=150, Speed=20, Sens=1,
	Part="Head", TeamCheck=true, WallCheck=false, NPCAim=true, Pred=0.10,
	Circle=true, MaxDist=900, ForceLock=true, Gain=0.55,
	Silent=false, SilentKey={t="Key",v=Enum.KeyCode.Q}, SilentMode="Always",
	SilentFOV=180, SilentPart="Head", SilentPred=0.12, SilentVis=false,
	SilentMouse=true, SilentMousePos=true, SilentNPC=true, SilentCircle=true,
	SilentOnFire=true, SilentAuto=false, SilentToolOnly=true, SilentAutoDelay=0.14,
	ESPPlayers=false, ESPNPCs=false, Box=true, Name=true, HP=true, Dist=true, Glow=true,
	Speed=16, SpeedOn=false, JumpPower=50, InfJump=false, Fly=false, NoClip=false, AntiAFK=true,
}

local function inst(c,p,par) local o=Instance.new(c); if p then for k,v in pairs(p) do o[k]=v end end; if par then o.Parent=par end; return o end
local function getChar() return LP.Character end
local function getHRP() local c=getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c=getChar(); return c and c:FindFirstChildOfClass("Humanoid") end
local function bindName(b) if b.t=="Mouse" then return ({[Enum.UserInputType.MouseButton1]="LMB",[Enum.UserInputType.MouseButton2]="RMB",[Enum.UserInputType.MouseButton3]="MMB"})[b.v] or "MB" end return b.v.Name end
local function matches(i,b) if b.t=="Key" then return i.KeyCode==b.v end return i.UserInputType==b.v end

local running, licensed, isAdmin, aimHeld = true, false, false, false
local silentHeld, mouseDown = false, false
local startFly, stopFly, unload

--===================== ملفات ========================================
local DIR = "TopStoreV3"
local hasFS = pcall(function() if not isfolder(DIR) then makefolder(DIR) end end)
local function readF(n)
	if not hasFS then return nil end
	local ok,v = pcall(readfile, DIR.."/"..n)
	if ok and type(v)=="string" and #v>0 then return v end
	return nil
end
local function writeF(n,v)
	if not hasFS then return false end
	if not pcall(writefile, DIR.."/"..n, v) then return false end
	return readF(n) == v
end
local function hex(n) local s="" for _=1,n do s=s..string.format("%x",math.random(0,15)) end return s end

local storageOk = false
if hasFS then storageOk = writeF("probe.tmp","ok") end
local INSTALL_ID = storageOk and readF("install.id") or nil
if not INSTALL_ID or #INSTALL_ID < 16 then
	local fresh = hex(32)
	if storageOk and not writeF("install.id", fresh) then storageOk = false end
	INSTALL_ID = fresh
end
local HWID = ""
pcall(function() if gethwid then HWID = gethwid() end end)
local HTTP = request or (syn and syn.request) or http_request or (fluxus and fluxus.request)

--===================== مخزن أكواد محلي ==============================
local localKeys = {}
local function loadLocalKeys()
	local raw = readF("local_keys.json")
	if not raw then return end
	local ok,t = pcall(HttpService.JSONDecode, HttpService, raw)
	if ok and type(t)=="table" then localKeys = t end
end
local function saveLocalKeys()
	writeF("local_keys.json", HttpService:JSONEncode(localKeys))
end
local function genCode() return "TS-"..string.upper(hex(4)).."-"..string.upper(hex(4)).."-"..string.upper(hex(4)) end
loadLocalKeys()

--===================== محرّك الترخيص ================================
local Lic = { key=nil, status="none", expires=nil, lastOk=0, busy=false }

local function saveState()
	writeF("license.json", HttpService:JSONEncode({key=Lic.key,status=Lic.status,expires=Lic.expires,lastOk=Lic.lastOk}))
end
local function loadState()
	local raw = readF("license.json")
	if not raw then return end
	local ok,t = pcall(HttpService.JSONDecode, HttpService, raw)
	if ok and type(t)=="table" and t.key then
		Lic.key, Lic.status, Lic.expires, Lic.lastOk = t.key, t.status or "none", t.expires, tonumber(t.lastOk) or 0
	end
end
local function pick(t, keys)
	if type(t) ~= "table" then return nil end
	for _,k in ipairs(keys) do if t[k] ~= nil then return t[k] end end
	return nil
end

local STATUS_ALIAS = {
	valid="valid", ok="valid", success="valid", active="valid", licensed="valid", activated="valid",
	used="used", ["in-use"]="used", in_use="used", bound="used", already_used="used", conflict="used",
	expired="expired", expiry="expired",
	cancelled="cancelled", canceled="cancelled", revoked="cancelled", disabled="cancelled",
	invalid="invalid", not_found="invalid", unknown="invalid",
}
local function normState(s)
	s = string.lower(tostring(s or ""))
	s = s:gsub("^%s+",""):gsub("%s+$","")
	return (s:gsub("[%s%-]+","_"))
end

local function classify(code, j, msg)
	j = type(j)=="table" and j or {}
	local explicit
	for _,f in ipairs({"status","state","result","reason_code","error_code","code"}) do
		local v=j[f]
		if v~=nil and type(v)~="table" then
			local s=STATUS_ALIAS[normState(v)]
			if s then explicit=s; break end
		end
	end
	if explicit then
		if explicit=="valid" then return (j.valid==false) and "invalid" or "valid" end
		return explicit
	end
	if j.valid == true then return "valid" end
	local m=normState(msg)
	if m:find("another") or m:find("device") or m:find("already") or m:find("in_use") then return "used" end
	if m:find("expire") then return "expired" end
	if m:find("cancel") or m:find("revok") or m:find("disable") then return "cancelled" end
	if code==409 or code==423 then return "used" end
	if code==410 then return "expired" end
	if code==403 then return "cancelled" end
	if code==401 or code==404 or code==422 then return "invalid" end
	if code>=500 then return "network" end
	return "invalid"
end

local function post(path, tbl)
	local res
	pcall(function()
		res = HTTP({Url=LICENSE.Base..path,Method="POST",
			Headers={["Content-Type"]="application/json",["Accept"]="application/json"},
			Body=HttpService:JSONEncode(tbl)})
	end)
	if not res then return nil end
	local j
	pcall(function() j = HttpService:JSONDecode(res.Body or "") end)
	return { code = tonumber(res.StatusCode) or 0, body = type(j)=="table" and j or {}, raw = res.Body }
end

local function findLocal(key)
	for i,e in ipairs(localKeys) do
		if e.code == key then return i,e end
	end
end

local function evalLocal(entry)
	if entry.status == "cancelled" then return "cancelled" end
	if entry.expires and entry.expires > 0 and entry.expires < os.time() then return "expired" end
	if entry.installs then
		for _,v in ipairs(entry.installs) do if v == INSTALL_ID then return "valid" end end
		if #entry.installs >= (entry.max or 1) then return "used" end
	end
	return "valid"
end

local function verify(key, silent)
	if Lic.busy then return end
	Lic.busy = true

	local idx, entry = findLocal(key)
	if entry then
		local state = evalLocal(entry)
		if state == "valid" then
			entry.installs = entry.installs or {}
			local has = false
			for _,v in ipairs(entry.installs) do if v == INSTALL_ID then has = true end end
			if not has then table.insert(entry.installs, INSTALL_ID); saveLocalKeys() end
			Lic.key, Lic.status, Lic.lastOk = key, "valid", os.time()
			Lic.busy = false
			saveState()
			return true, "تم التفعيل بنجاح."
		end
		Lic.busy = false
		local map = {
			used = "هذا الكود مربوط بجهاز آخر.",
			expired = "انتهت صلاحية الكود.",
			cancelled = "الكود ملغي.",
		}
		return false, map[state] or "الكود غير صالح."
	end

	local r = post(LICENSE.Verify, {key=key,deviceId=INSTALL_ID,installId=INSTALL_ID,hwid=HWID,product=LICENSE.Product,version=LICENSE.Version})
	Lic.busy = false

	if not r then
		if silent and Lic.lastOk > 0 and (os.time()-Lic.lastOk) < LICENSE.Grace then
			return true, "وضع عدم الاتصال — سماح مؤقت"
		end
		return false, "تعذر الاتصال بالسيرفر."
	end

	local msg = pick(r.body,{"message","reason","error","detail"})
	local exp = pick(r.body,{"expiresAt","expires_at","expires"})
	local state = classify(r.code, r.body, msg)

	if state == "valid" then
		Lic.key, Lic.status, Lic.lastOk, Lic.expires = key, "valid", os.time(), exp
		saveState()
		return true, "تم التفعيل بنجاح."
	end
	Lic.status = state
	saveState()
	local map = {
		invalid="المفتاح غير صحيح.", used="هذا المفتاح مربوط بجهاز آخر.",
		expired="انتهت صلاحية المفتاح.", cancelled="الترخيص ملغي.",
		network="خطأ في السيرفر.",
	}
	return false, map[state] or ("فشل التفعيل: "..tostring(msg or r.code))
end

loadState()

--===================== أنيميشن ======================================
local function wave(g)
	task.spawn(function()
		while g.Parent do
			local t1 = TweenService:Create(g, TweenInfo.new(2.4, Enum.EasingStyle.Linear), {Offset = Vector2.new(1,0)})
			t1:Play(); t1.Completed:Wait()
			if not g.Parent then break end
			local t2 = TweenService:Create(g, TweenInfo.new(2.4, Enum.EasingStyle.Linear), {Offset = Vector2.new(-1,0)})
			t2:Play(); t2.Completed:Wait()
		end
	end)
end
local function neonGrad(g)
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.accent),
		ColorSequenceKeypoint.new(0.35, C.accent2),
		ColorSequenceKeypoint.new(0.7, C.hot),
		ColorSequenceKeypoint.new(1, C.accent),
	})
	wave(g)
end
local function hover(b, idle, hot)
	b.MouseEnter:Connect(function() TweenService:Create(b, TweenInfo.new(0.12), {BackgroundColor3 = hot}):Play() end)
	b.MouseLeave:Connect(function() TweenService:Create(b, TweenInfo.new(0.12), {BackgroundColor3 = idle}):Play() end)
end

--===================== واجهة الترخيص ================================
local lgui = inst("ScreenGui",{Name="TopStoreV3",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=999,Parent=HOST})

local lwin = inst("Frame",{Size=UDim2.fromOffset(450,330),Position=UDim2.new(0.5,0,0.5,0),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=C.bg,BorderSizePixel=0,Parent=lgui})
inst("UICorner",{CornerRadius=UDim.new(0,18)},lwin)
local lstroke = inst("UIStroke",{Color=C.accent,Thickness=1.6,Transparency=0.3},lwin)
task.spawn(function()
	while lstroke.Parent do
		TweenService:Create(lstroke, TweenInfo.new(1.4), {Transparency=0.75}):Play()
		task.wait(1.4)
		TweenService:Create(lstroke, TweenInfo.new(1.4), {Transparency=0.3}):Play()
		task.wait(1.4)
	end
end)

local lhead = inst("Frame",{Size=UDim2.new(1,0,0,70),BackgroundColor3=C.panel,BorderSizePixel=0,Parent=lwin})
inst("UICorner",{CornerRadius=UDim.new(0,18)},lhead)
inst("Frame",{Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,1,-14),BackgroundColor3=C.panel,BorderSizePixel=0,Parent=lhead})
local lbar = inst("Frame",{Size=UDim2.new(1,0,0,3),Position=UDim2.new(0,0,1,-3),BorderSizePixel=0,Parent=lhead})
neonGrad(inst("UIGradient",{},lbar))

local llogo = inst("Frame",{Size=UDim2.fromOffset(38,38),Position=UDim2.new(1,-54,0,16),BackgroundColor3=C.accent,BorderSizePixel=0,Parent=lhead})
inst("UICorner",{CornerRadius=UDim.new(0,11)},llogo)
neonGrad(inst("UIGradient",{},llogo))
inst("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=20,TextColor3=Color3.new(1,1,1),Text="V",Parent=llogo})

local ltitle = inst("TextLabel",{Size=UDim2.new(1,-76,0,24),Position=UDim2.fromOffset(22,14),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=21,TextColor3=Color3.new(1,1,1),TextXAlignment=Enum.TextXAlignment.Right,Text="TOP STORE",Parent=lhead})
neonGrad(inst("UIGradient",{},ltitle))
inst("TextLabel",{Size=UDim2.new(1,-76,0,14),Position=UDim2.fromOffset(22,40),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=10,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Right,Text="N E O N   A C T I V A T I O N",Parent=lhead})

inst("TextLabel",{Size=UDim2.new(1,-44,0,16),Position=UDim2.fromOffset(22,82),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=11,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Left,Text="ENTER LICENSE KEY",Parent=lwin})

local keyBox = inst("TextBox",{Size=UDim2.new(1,-44,0,44),Position=UDim2.fromOffset(22,104),BackgroundColor3=C.card,BorderSizePixel=0,Font=Enum.Font.Code,TextSize=16,TextColor3=C.text,PlaceholderText="XXXX-XXXX-XXXX-XXXX",TextXAlignment=Enum.TextXAlignment.Center,ClearTextOnFocus=false,Parent=lwin})
inst("UICorner",{CornerRadius=UDim.new(0,10)},keyBox)
inst("UIStroke",{Color=C.line,Thickness=1},keyBox)

local lstatus = inst("TextLabel",{Size=UDim2.new(1,-44,0,44),Position=UDim2.fromOffset(22,152),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=12,TextColor3=C.sub,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Text="",Parent=lwin})

local activateBtn = inst("TextButton",{Size=UDim2.new(1,-44,0,42),Position=UDim2.fromOffset(22,200),BackgroundColor3=C.accent,BorderSizePixel=0,Font=Enum.Font.GothamBlack,TextSize=14,TextColor3=Color3.new(1,1,1),Text="A C T I V A T E",Parent=lwin})
inst("UICorner",{CornerRadius=UDim.new(0,10)},activateBtn)
neonGrad(inst("UIGradient",{},activateBtn))

local copyBtn = inst("TextButton",{Size=UDim2.new(1,-44,0,30),Position=UDim2.fromOffset(22,250),BackgroundColor3=C.card,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=11,TextColor3=C.sub,Text="GET KEY  ·  COPY STORE LINK",Parent=lwin})
inst("UICorner",{CornerRadius=UDim.new(0,10)},copyBtn)
hover(copyBtn, C.card, C.card2)
copyBtn.MouseButton1Click:Connect(function()
	if setclipboard then setclipboard(LICENSE.StorePage) end
	lstatus.TextColor3 = C.accent2
	lstatus.Text = "Link copied: " .. LICENSE.StorePage
end)

local lclose = inst("TextButton",{Size=UDim2.fromOffset(26,26),Position=UDim2.new(1,-36,0,10),BackgroundColor3=C.card2,BorderSizePixel=0,Font=Enum.Font.GothamBlack,TextSize=14,TextColor3=C.sub,Text="×",Parent=lhead})
inst("UICorner",{CornerRadius=UDim.new(0,8)},lclose)
hover(lclose, C.card2, C.bad)
lclose.MouseButton1Click:Connect(function() lwin.Visible=false end)

--===================== الواجهة الرئيسية =============================
local gui = inst("ScreenGui",{Name="TopStoreV3Menu",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=998,Parent=HOST})
local espGui = inst("ScreenGui",{Name="TopStoreV3ESP",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=996,Parent=HOST})
local W,H = 780,545

local shadow = inst("Frame",{Size=UDim2.fromOffset(W,H),Position=UDim2.new(0.5,9,0.5,11),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=C.accent,BorderSizePixel=0,BackgroundTransparency=0.68,Visible=false,Parent=gui})
inst("UICorner",{CornerRadius=UDim.new(0,20)},shadow)

local win = inst("Frame",{Size=UDim2.fromOffset(W,H),Position=UDim2.new(0.5,0,0.5,0),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=C.bg,BorderSizePixel=0,Visible=false,Parent=gui})
inst("UICorner",{CornerRadius=UDim.new(0,18)},win)
inst("UIStroke",{Color=C.line,Thickness=1},win)
local wscale = inst("UIScale",{Scale=0.94},win)

local top = inst("Frame",{Size=UDim2.new(1,0,0,66),BackgroundColor3=C.panel,BorderSizePixel=0,Parent=win})
inst("UICorner",{CornerRadius=UDim.new(0,18)},top)
inst("Frame",{Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,1,-14),BackgroundColor3=C.panel,BorderSizePixel=0,Parent=top})
local hbar = inst("Frame",{Size=UDim2.new(1,0,0,3),Position=UDim2.new(0,0,1,-3),BorderSizePixel=0,Parent=win})
neonGrad(inst("UIGradient",{},hbar))

local logo = inst("Frame",{Size=UDim2.fromOffset(38,38),Position=UDim2.new(1,-54,0,14),BackgroundColor3=C.accent,BorderSizePixel=0,Parent=top})
inst("UICorner",{CornerRadius=UDim.new(0,11)},logo)
neonGrad(inst("UIGradient",{},logo))
inst("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=20,TextColor3=Color3.new(1,1,1),Text="V",Parent=logo})

local title = inst("TextLabel",{Size=UDim2.new(0,200,0,26),Position=UDim2.new(1,-262,0,10),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=22,TextColor3=Color3.new(1,1,1),TextXAlignment=Enum.TextXAlignment.Right,Text="TOP STORE",Parent=top})
neonGrad(inst("UIGradient",{},title))
local v3 = inst("TextLabel",{Size=UDim2.fromOffset(34,18),Position=UDim2.new(1,-94,0,16),BackgroundColor3=C.accent2,BorderSizePixel=0,Font=Enum.Font.GothamBlack,TextSize=10,TextColor3=C.bg,Text="V3",Parent=top})
inst("UICorner",{CornerRadius=UDim.new(0,5)},v3)
inst("TextLabel",{Size=UDim2.new(0,200,0,14),Position=UDim2.new(1,-262,0,38),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=9,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Right,Text="N E O N   ·   A R A B S P I N",Parent=top})

local plabel = inst("TextLabel",{Size=UDim2.fromOffset(260,20),Position=UDim2.fromOffset(22,14),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=12,TextColor3=C.accent2,TextXAlignment=Enum.TextXAlignment.Left,Text=LP.Name,Parent=top})
local licChip = inst("TextLabel",{Size=UDim2.fromOffset(220,16),Position=UDim2.fromOffset(22,38),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=10,TextColor3=C.ok,TextXAlignment=Enum.TextXAlignment.Left,Text="● licensed",Parent=top})

local closeB = inst("TextButton",{Size=UDim2.fromOffset(28,28),Position=UDim2.new(1,-40,0,19),BackgroundColor3=C.card2,BorderSizePixel=0,Font=Enum.Font.GothamBlack,TextSize=15,TextColor3=C.sub,Text="×",Parent=top})
inst("UICorner",{CornerRadius=UDim.new(0,9)},closeB)
hover(closeB, C.card2, C.bad)
closeB.MouseButton1Click:Connect(function() win.Visible=false; shadow.Visible=false end)

do
	local d,s0,p0
	top.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d,s0,p0=true,i.Position,win.Position end end)
	UIS.InputChanged:Connect(function(i) if d and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local m=i.Position-s0; win.Position=UDim2.new(p0.X.Scale,p0.X.Offset+m.X,p0.Y.Scale,p0.Y.Offset+m.Y); shadow.Position=win.Position+UDim2.fromOffset(9,11) end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d=false end end)
end

local tabBar = inst("Frame",{Size=UDim2.new(0,164,1,-152),Position=UDim2.new(1,-176,0,74),BackgroundColor3=C.panel,BorderSizePixel=0,Parent=win})
inst("UICorner",{CornerRadius=UDim.new(0,13)},tabBar)
inst("UIListLayout",{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder},tabBar)
inst("UIPadding",{PaddingTop=UDim.new(0,8)},tabBar)

local content = inst("Frame",{Size=UDim2.new(1,-196,1,-152),Position=UDim2.fromOffset(16,74),BackgroundTransparency=1,Parent=win})
local pages,current,tabs = {},nil,{}

local function makePage(n)
	local p=inst("ScrollingFrame",{Name=n,Size=UDim2.new(1,-10,1,0),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=C.accent,CanvasSize=UDim2.new(),Visible=false,Parent=content})
	inst("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},p)
	p:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
		p.CanvasSize=UDim2.fromOffset(0,p.UIListLayout.AbsoluteContentSize.Y+20)
	end)
	pages[n]=p
	return p
end

local function switch(n)
	if current then current.Visible=false end
	current=pages[n]
	if current then current.Visible=true; current.CanvasPosition=Vector2.new() end
	for name,b in pairs(tabs) do
		b.BackgroundColor3 = (name==n) and C.accent or C.card
		b.TextColor3 = (name==n) and Color3.new(1,1,1) or C.sub
	end
end

local function addTab(n,icon,label,hidden)
	local b=inst("TextButton",{Name=n,Size=UDim2.new(1,-14,0,31),Position=UDim2.fromOffset(7,0),BackgroundColor3=C.card,BorderSizePixel=0,Font=Enum.Font.GothamBlack,TextSize=12,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Right,Text=label.."   ",AutoButtonColor=false,Visible=not hidden,Parent=tabBar})
	inst("UICorner",{CornerRadius=UDim.new(0,8)},b)
	inst("TextLabel",{Size=UDim2.fromOffset(22,31),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=13,TextColor3=C.accent2,Text=icon,Parent=b})
	b.MouseButton1Click:Connect(function() switch(n) end)
	tabs[n]=b
	makePage(n)
	return b
end

local footer = inst("Frame",{Size=UDim2.new(1,0,0,26),Position=UDim2.new(0,0,1,-26),BackgroundColor3=C.panel,BorderSizePixel=0,Parent=win})
inst("UICorner",{CornerRadius=UDim.new(0,18)},footer)
inst("Frame",{Size=UDim2.new(1,0,0,14),BackgroundColor3=C.panel,BorderSizePixel=0,Parent=footer})
local fstatus = inst("TextLabel",{Size=UDim2.new(1,-30,0,26),Position=UDim2.fromOffset(16,0),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=11,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Left,Text="● idle",Parent=footer})

--===================== WIDGETS ======================================
local function section(p,t)
	inst("Frame",{Size=UDim2.new(1,0,0,1),BackgroundColor3=C.line,BorderSizePixel=0,Parent=p})
	inst("TextLabel",{Size=UDim2.new(1,0,0,20),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=10,TextColor3=C.accent2,TextXAlignment=Enum.TextXAlignment.Left,Text=string.upper(t),Parent=p})
end
local function card(p,h)
	local r=inst("Frame",{Size=UDim2.new(1,0,0,h or 34),BackgroundColor3=C.card,BorderSizePixel=0,Parent=p})
	inst("UICorner",{CornerRadius=UDim.new(0,9)},r)
	inst("UIStroke",{Color=C.line,Thickness=1},r)
	return r
end

local function toggle(p,label,def,cb)
	local r=card(p,34)
	hover(r, C.card, C.card2)
	inst("TextLabel",{Size=UDim2.new(1,-60,1,0),Position=UDim2.fromOffset(12,0),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=13,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text=label,Parent=r})
	local sw=inst("Frame",{Size=UDim2.fromOffset(42,22),Position=UDim2.new(1,-54,0.5,-11),BackgroundColor3=C.off,BorderSizePixel=0,Parent=r})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},sw)
	local dot=inst("Frame",{Size=UDim2.fromOffset(18,18),Position=UDim2.fromOffset(2,2),BackgroundColor3=C.text,BorderSizePixel=0,Parent=sw})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},dot)
	local st=def
	local function render()
		TweenService:Create(dot, TweenInfo.new(0.13, Enum.EasingStyle.Back), {Position = st and UDim2.fromOffset(22,2) or UDim2.fromOffset(2,2)}):Play()
		TweenService:Create(sw, TweenInfo.new(0.13), {BackgroundColor3 = st and C.ok or C.off}):Play()
	end
	inst("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="",Parent=r}).MouseButton1Click:Connect(function() st=not st; render(); cb(st) end)
	render()
end

local function slider(p,label,mn,mx,def,dec,cb)
	local r=card(p,46)
	inst("TextLabel",{Size=UDim2.new(1,-70,0,20),Position=UDim2.fromOffset(12,2),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=13,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text=label,Parent=r})
	local vl=inst("TextLabel",{Size=UDim2.fromOffset(56,20),Position=UDim2.new(1,-62,0,2),BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=13,TextColor3=C.accent2,TextXAlignment=Enum.TextXAlignment.Right,Text=string.format("%."..dec.."f",def),Parent=r})
	local tk=inst("Frame",{Size=UDim2.new(1,-24,0,6),Position=UDim2.new(0,12,0,32),BackgroundColor3=C.off,BorderSizePixel=0,Parent=r})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},tk)
	local fl=inst("Frame",{Size=UDim2.new((def-mn)/(mx-mn),0,1,0),BackgroundColor3=C.accent,BorderSizePixel=0,Parent=tk})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},fl)
	neonGrad(inst("UIGradient",{},fl))
	local v=def
	local function set(n) v=math.clamp(n,mn,mx); fl.Size=UDim2.new((v-mn)/(mx-mn),0,1,0); vl.Text=string.format("%."..dec.."f",v); cb(v) end
	local dr=false
	local function mv(i) set(mn+(mx-mn)*math.clamp((i.Position.X-tk.AbsolutePosition.X)/tk.AbsoluteSize.X,0,1)) end
	tk.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dr=true; mv(i) end end)
	UIS.InputChanged:Connect(function(i) if dr and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then mv(i) end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dr=false end end)
	set(def)
end

local function dropdown(p,label,opts,def,cb)
	local r=card(p,34)
	local hd=inst("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=13,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text="  "..label..":  "..def,Parent=r})
	local hl=inst("Frame",{Size=UDim2.new(1,0,0,0),BackgroundColor3=C.panel,BorderSizePixel=0,ClipsDescendants=true,Parent=p})
	inst("UICorner",{CornerRadius=UDim.new(0,9)},hl)
	inst("UIListLayout",{Padding=UDim.new(0,2)},hl)
	local op=false
	hd.MouseButton1Click:Connect(function()
		op=not op; hl:ClearAllChildren(); inst("UIListLayout",{Padding=UDim.new(0,2)},hl)
		if not op then hl.Size=UDim2.new(); return end
		for _,o in ipairs(opts) do
			local ob=inst("TextButton",{Size=UDim2.new(1,-10,0,26),BackgroundColor3=C.card,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=13,TextColor3=C.sub,Text=o,Parent=hl})
			inst("UICorner",{CornerRadius=UDim.new(0,6)},ob)
			hover(ob, C.card, C.card2)
			ob.MouseButton1Click:Connect(function()
				hd.Text="  "..label..":  "..o; op=false; hl:ClearAllChildren(); inst("UIListLayout",{Padding=UDim.new(0,2)},hl); hl.Size=UDim2.new(); cb(o)
			end)
		end
		hl.Size=UDim2.new(1,0,0,#opts*28)
	end)
end

local function keybind(p,label,def,cb)
	local r=card(p,34)
	inst("TextLabel",{Size=UDim2.new(1,-92,1,0),Position=UDim2.fromOffset(12,0),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=13,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text=label,Parent=r})
	local b=inst("TextButton",{Size=UDim2.fromOffset(72,24),Position=UDim2.new(1,-82,0.5,-12),BackgroundColor3=C.accent,BorderSizePixel=0,Font=Enum.Font.GothamBlack,TextSize=12,TextColor3=Color3.new(1,1,1),Text=bindName(def),Parent=r})
	inst("UICorner",{CornerRadius=UDim.new(0,7)},b)
	local armed=false
	b.MouseButton1Click:Connect(function() b.Text="..."; task.delay(0.2,function() armed=true end) end)
	UIS.InputBegan:Connect(function(i)
		if not armed then return end
		local bd
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.MouseButton2 or i.UserInputType==Enum.UserInputType.MouseButton3 then bd={t="Mouse",v=i.UserInputType}
		elseif i.KeyCode~=Enum.KeyCode.Unknown then bd={t="Key",v=i.KeyCode} end
		if not bd then return end
		armed=false; b.Text=bindName(bd); cb(bd)
	end)
end

local function button(p,label,cb,acc)
	local b=inst("TextButton",{Size=UDim2.new(1,0,0,32),BackgroundColor3=acc and C.accent or C.card,BorderSizePixel=0,Font=Enum.Font.GothamBlack,TextSize=13,TextColor3=acc and Color3.new(1,1,1) or C.text,Text=label,Parent=p})
	inst("UICorner",{CornerRadius=UDim.new(0,9)},b)
	inst("UIStroke",{Color=C.line,Thickness=1},b)
	if acc then neonGrad(inst("UIGradient",{},b)) else hover(b, C.card, C.card2) end
	b.MouseButton1Click:Connect(cb)
	return b
end

local function textbox(p,ph,cb)
	local r=card(p,34)
	local tb=inst("TextBox",{Size=UDim2.new(1,-24,1,-8),Position=UDim2.fromOffset(12,4),BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=13,TextColor3=C.text,PlaceholderText=ph,Text="",TextXAlignment=Enum.TextXAlignment.Left,ClearTextOnFocus=true,Parent=r})
	tb.FocusLost:Connect(function(enter) if enter then cb(tb.Text) end end)
	return tb
end

--===================== التابات ======================================
addTab("Aim","◎","AIM")
addTab("Silent","⌖","SILENT")
addTab("ESP","◈","ESP")
addTab("Player","✦","PLAYER")
addTab("TP","➤","TELEPORT")
addTab("World","☀","WORLD")
addTab("Console","⌘","CONSOLE")
addTab("Settings","⚙","SETTINGS")
local adminTab = addTab("Admin","♛","ADMIN", true)
local P=pages

section(P.Aim,"Aimbot")
toggle(P.Aim,"Enable Aimbot",false,function(v) Config.Aim=v end)
keybind(P.Aim,"Aim Key",Config.AimKey,function(b) Config.AimKey=b end)
dropdown(P.Aim,"Activation",{"Hold","Toggle","Always"},"Hold",function(v) Config.Mode=v end)
dropdown(P.Aim,"Method",{"Auto","Camera","Mouse"},"Auto",function(v) Config.Method=v end)
dropdown(P.Aim,"Target Part",{"Head","HumanoidRootPart","UpperTorso"},"Head",function(v) Config.Part=v end)
section(P.Aim,"Tracking")
toggle(P.Aim,"Force Mouse Lock",true,function(v) Config.ForceLock=v end)
slider(P.Aim,"Track Gain",0.1,1.5,0.55,2,function(v) Config.Gain=v end)
slider(P.Aim,"Prediction",0,0.4,0.10,2,function(v) Config.Pred=v end)
slider(P.Aim,"Follow Speed",2,60,20,0,function(v) Config.Speed=v end)
slider(P.Aim,"FOV Radius",20,500,150,0,function(v) Config.FOV=v end)
slider(P.Aim,"Mouse Sens",0.2,3,1,2,function(v) Config.Sens=v end)
slider(P.Aim,"Max Distance",50,2500,900,0,function(v) Config.MaxDist=v end)
section(P.Aim,"Filters")
toggle(P.Aim,"FOV Circle",true,function(v) Config.Circle=v end)
toggle(P.Aim,"Team Check",true,function(v) Config.TeamCheck=v end)
toggle(P.Aim,"Wall Check",false,function(v) Config.WallCheck=v end)
toggle(P.Aim,"Aim at NPCs",true,function(v) Config.NPCAim=v end)
section(P.Aim,"Status")
local status=inst("TextLabel",{Size=UDim2.new(1,0,0,30),BackgroundColor3=C.panel,BorderSizePixel=0,Font=Enum.Font.Code,TextSize=12,TextColor3=C.sub,Text="Target: —",Parent=P.Aim})
inst("UICorner",{CornerRadius=UDim.new(0,9)},status)

section(P.Silent,"Silent Aim")
inst("TextLabel",{Size=UDim2.new(1,0,0,32),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=11,TextColor3=C.sub,TextWrapped=true,Text="الطلقة تروح للهدف بدون تحريك الكاميرا ولا النيشان.",Parent=P.Silent})
toggle(P.Silent,"Enable Silent Aim",false,function(v) Config.Silent=v end)
dropdown(P.Silent,"Activation",{"Always","Hold","Toggle"},"Always",function(v) Config.SilentMode=v end)
toggle(P.Silent,"Silent On Shoot (LMB)",true,function(v) Config.SilentOnFire=v end)
keybind(P.Silent,"Silent Key",Config.SilentKey,function(b) Config.SilentKey=b end)
dropdown(P.Silent,"Target Part",{"Head","HumanoidRootPart","UpperTorso"},"Head",function(v) Config.SilentPart=v end)
section(P.Silent,"Tuning")
slider(P.Silent,"FOV Radius",20,900,180,0,function(v) Config.SilentFOV=v end)
slider(P.Silent,"Prediction",0,0.4,0.12,2,function(v) Config.SilentPred=v end)
section(P.Silent,"Spoof")
toggle(P.Silent,"Spoof Mouse.Hit / Target / UnitRay",true,function(v) Config.SilentMouse=v end)
toggle(P.Silent,"Spoof GetMouseLocation",true,function(v) Config.SilentMousePos=v end)
toggle(P.Silent,"Silent FOV Circle",true,function(v) Config.SilentCircle=v end)
toggle(P.Silent,"Only With Tool Equipped",true,function(v) Config.SilentToolOnly=v end)
toggle(P.Silent,"Visibility Check",false,function(v) Config.SilentVis=v end)
toggle(P.Silent,"Target NPCs",true,function(v) Config.SilentNPC=v end)
section(P.Silent,"Auto")
toggle(P.Silent,"Auto Shoot",false,function(v) Config.SilentAuto=v end)
slider(P.Silent,"Auto Shoot Delay",0.05,0.6,0.14,2,function(v) Config.SilentAutoDelay=v end)
section(P.Silent,"Status")
local sstatus=inst("TextLabel",{Size=UDim2.new(1,0,0,30),BackgroundColor3=C.panel,BorderSizePixel=0,Font=Enum.Font.Code,TextSize=12,TextColor3=C.sub,Text="Silent: —",Parent=P.Silent})
inst("UICorner",{CornerRadius=UDim.new(0,9)},sstatus)

section(P.ESP,"ESP")
toggle(P.ESP,"Players",false,function(v) Config.ESPPlayers=v; refreshAllESP() end)
toggle(P.ESP,"NPCs",false,function(v) Config.ESPNPCs=v; refreshAllESP() end)
section(P.ESP,"Elements")
toggle(P.ESP,"Box",true,function(v) Config.Box=v end)
toggle(P.ESP,"Name",true,function(v) Config.Name=v end)
toggle(P.ESP,"Health",true,function(v) Config.HP=v end)
toggle(P.ESP,"Distance",true,function(v) Config.Dist=v end)
toggle(P.ESP,"Glow",true,function(v) Config.Glow=v; refreshAllESP() end)

section(P.Player,"Movement")
toggle(P.Player,"Custom Speed",false,function(v) Config.SpeedOn=v; local h=getHum(); if h then h.WalkSpeed=v and Config.Speed or 16 end end)
slider(P.Player,"Speed Value",16,300,16,0,function(v) Config.Speed=v; local h=getHum(); if h and Config.SpeedOn then h.WalkSpeed=v end end)
toggle(P.Player,"Infinite Jump",false,function(v) Config.InfJump=v end)
slider(P.Player,"Jump Power",50,250,50,0,function(v) Config.JumpPower=v; local h=getHum(); if h then h.UseJumpPower=true; h.JumpPower=v end end)
toggle(P.Player,"Fly (WASD/Space/Ctrl)",false,function(v) Config.Fly=v; if v then startFly() else stopFly() end end)
toggle(P.Player,"No Clip",false,function(v) Config.NoClip=v end)
button(P.Player,"Respawn",function() local h=getHum(); if h then h.Health=0 end end)

section(P.TP,"Utility")
button(P.TP,"Back to Spawn",function() local hrp,sp=getHRP(),workspace:FindFirstChildOfClass("SpawnLocation"); if hrp and sp then hrp.CFrame=sp.CFrame+Vector3.new(0,4,0) end end)
button(P.TP,"Teleport to Mouse",function()
	local hrp=getHRP(); local cam=workspace.CurrentCamera; local m=UIS:GetMouseLocation()
	local ray=cam:ViewportPointToRay(m.X,m.Y); local rp=RaycastParams.new(); rp.FilterDescendantsInstances={getChar()}
	local hit=workspace:Raycast(ray.Origin,ray.Direction*3000,rp)
	if hrp and hit then hrp.CFrame=CFrame.new(hit.Position+Vector3.new(0,4,0)) end
end)
button(P.TP,"Rejoin ARABSPIN",function() TS:Teleport(PLACE_ID) end)

section(P.World,"Lighting")
toggle(P.World,"Fullbright",false,function(v)
	if v then Lighting.Brightness=3; Lighting.ClockTime=14; Lighting.Ambient=Color3.fromRGB(165,165,165); Lighting.OutdoorAmbient=Color3.fromRGB(165,165,165); Lighting.FogEnd=1e5
	else Lighting.Brightness=2; Lighting.ClockTime=15; Lighting.Ambient=Color3.fromRGB(70,70,70); Lighting.OutdoorAmbient=Color3.fromRGB(70,70,70); Lighting.FogEnd=3000 end
end)
slider(P.World,"Time of Day",0,24,14,0,function(v) Lighting.ClockTime=v end)
button(P.World,"Remove Fog",function() Lighting.FogEnd=1e5; Lighting.FogStart=0 end)

section(P.Console,"Commands")
inst("TextLabel",{Size=UDim2.new(1,0,0,34),BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=11,TextColor3=C.sub,TextWrapped=true,Text="speed 60 · jump 120 · fly · noclip · esp on · aim on · silent on · tp spawn · tp mouse · bright · respawn · rejoin · unload",Parent=P.Console})
local cmdBox = textbox(P.Console,"type a command…",function(txt) runCommand(txt) end)
local logLabel = inst("TextLabel",{Size=UDim2.new(1,0,0,120),BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=11,TextColor3=C.accent2,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Text="",Parent=P.Console})

section(P.Settings,"License")
inst("TextLabel",{Size=UDim2.new(1,0,0,30),BackgroundColor3=C.panel,BorderSizePixel=0,Font=Enum.Font.Code,TextSize=11,TextColor3=C.sub,Text="key: —",TextXAlignment=Enum.TextXAlignment.Left,Name="LicInfo",Parent=P.Settings})
inst("UICorner",{CornerRadius=UDim.new(0,9)},P.Settings.LicInfo)
button(P.Settings,"Re-verify",function() task.spawn(function() local ok,msg = verify(Lic.key,true); fstatus.Text="● "..tostring(msg) end) end)
button(P.Settings,"Change key",function() lwin.Visible=true end)
button(P.Settings,"Rejoin ARABSPIN",function() TS:Teleport(PLACE_ID) end)
section(P.Settings,"Menu")
keybind(P.Settings,"Menu Key",Config.MenuKey,function(b) Config.MenuKey=b end)
slider(P.Settings,"Transparency",0,0.6,0,2,function(v) win.BackgroundTransparency=v end)
button(P.Settings,"Unload",function() unload() end,true)

--===================== ADMIN ========================================
local DURATIONS = {
	{"ثانية",1},{"دقيقة",60},{"ساعة",3600},{"يوم",86400},
	{"أسبوع",604800},{"شهر",2592000},{"سنة",31536000},{"لايف تايم",0},
}

section(P.Admin,"إحصائيات")
local statsBox=inst("Frame",{Size=UDim2.new(1,0,0,76),BackgroundColor3=C.card,BorderSizePixel=0,Parent=P.Admin})
inst("UICorner",{CornerRadius=UDim.new(0,10)},statsBox)
inst("UIStroke",{Color=C.accent,Thickness=1,Transparency=0.45},statsBox)
local statsLabel=inst("TextLabel",{Size=UDim2.new(1,-16,1,-12),Position=UDim2.fromOffset(8,6),BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=12,TextColor3=C.accent2,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Text="…",Parent=statsBox})
local statsTimer=inst("TextLabel",{Size=UDim2.new(1,0,0,14),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=10,TextColor3=C.sub,Text="آخر تحديث: —",Parent=P.Admin})

section(P.Admin,"إنشاء كود")
local createMode="مدة جاهزة"
dropdown(P.Admin,"النوع",{"مدة جاهزة","مدة مخصصة"},"مدة جاهزة",function(v) createMode=v end)

local presetWrap=inst("Frame",{Size=UDim2.new(1,0,0,32),BackgroundTransparency=1,Parent=P.Admin})
inst("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4)},presetWrap)
local chosenPreset=86400
local presetBtns={}
for _,d in ipairs(DURATIONS) do
	local b=inst("TextButton",{Size=UDim2.new(0.25,-3,1,0),BackgroundColor3=C.card2,BorderSizePixel=0,Font=Enum.Font.GothamBlack,TextSize=11,TextColor3=C.sub,Text=d[1],Parent=presetWrap})
	inst("UICorner",{CornerRadius=UDim.new(0,7)},b)
	presetBtns[d[1]]=b
	b.MouseButton1Click:Connect(function()
		chosenPreset=d[2]
		for k,v in pairs(presetBtns) do v.BackgroundColor3=(k==d[1]) and C.accent or C.card2; v.TextColor3=(k==d[1]) and Color3.new(1,1,1) or C.sub end
	end)
end

local customRow=inst("Frame",{Size=UDim2.new(1,0,0,34),BackgroundTransparency=1,Parent=P.Admin})
inst("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4)},customRow)
local unitIdx=3
local amountBox=inst("TextBox",{Size=UDim2.new(0.32,0,1,0),BackgroundColor3=C.card,BorderSizePixel=0,Font=Enum.Font.Code,TextSize=13,TextColor3=C.text,PlaceholderText="الكمية",Text="1",TextXAlignment=Enum.TextXAlignment.Center,Parent=customRow})
inst("UICorner",{CornerRadius=UDim.new(0,8)},amountBox)
local unitBtn=inst("TextButton",{Size=UDim2.new(0.64,0,1,0),BackgroundColor3=C.card,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=C.accent2,Text="الوحدة: ساعة (تغيير)",Parent=customRow})
inst("UICorner",{CornerRadius=UDim.new(0,8)},unitBtn)
hover(unitBtn, C.card, C.card2)
unitBtn.MouseButton1Click:Connect(function()
	unitIdx = unitIdx % #DURATIONS + 1
	unitBtn.Text = "الوحدة: "..DURATIONS[unitIdx][1].." (تغيير)"
end)

local createMsg=inst("TextLabel",{Size=UDim2.new(1,0,0,18),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=11,TextColor3=C.sub,Text="",Parent=P.Admin})

local function resolveSeconds()
	if createMode=="مدة مخصصة" then
		return math.floor((tonumber(amountBox.Text) or 1) * DURATIONS[unitIdx][2])
	end
	return chosenPreset
end

local function makeLocalKey(secs)
	local code = genCode()
	table.insert(localKeys, {
		code = code,
		created = os.time(),
		expires = (secs > 0) and (os.time() + secs) or 0,
		status = "active",
		installs = {},
		max = 1,
		by = "local",
	})
	saveLocalKeys()
	return code
end

button(P.Admin,"إنشاء كود",function()
	if not isAdmin then return end
	local secs = resolveSeconds()
	local code = makeLocalKey(secs)
	if setclipboard then setclipboard(code) end
	createMsg.TextColor3 = C.ok
	createMsg.Text = "تم إنشاء الكود ونسخه ✓"
	loadList(); loadStats()
	task.spawn(function()
		local r = post(LICENSE.Admin.."/create", {adminKey=ADMIN_KEY, product=LICENSE.Product, durationSeconds=secs, code=code})
		if r and r.code == 200 then
			createMsg.Text = "تم الإنشاء ومُزامن مع السيرفر ✓"
		elseif r then
			createMsg.TextColor3 = C.warn
			createMsg.Text = "أُنشئ محلياً · السيرفر: HTTP "..r.code
		end
	end)
end,true)

section(P.Admin,"الأكواد")
local listBox=inst("Frame",{Size=UDim2.new(1,0,0,240),BackgroundTransparency=1,Parent=P.Admin})
inst("UIListLayout",{Padding=UDim.new(0,4)},listBox)

local function row(code, line2, color)
	local r=inst("Frame",{Size=UDim2.new(1,0,0,42),BackgroundColor3=C.card,BorderSizePixel=0,Parent=listBox})
	inst("UICorner",{CornerRadius=UDim.new(0,8)},r)
	inst("UIStroke",{Color=C.line,Thickness=1},r)
	inst("TextLabel",{Size=UDim2.new(1,-92,0,15),Position=UDim2.fromOffset(9,5),BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=11,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text=code,Parent=r})
	inst("TextLabel",{Size=UDim2.new(1,-92,0,14),Position=UDim2.fromOffset(9,21),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=10,TextColor3=color or C.sub,TextXAlignment=Enum.TextXAlignment.Left,Text=line2,Parent=r})
	local cp=inst("TextButton",{Size=UDim2.fromOffset(38,26),Position=UDim2.new(1,-84,0,8),BackgroundColor3=C.card2,BorderSizePixel=0,Font=Enum.Font.GothamBlack,TextSize=10,TextColor3=C.accent2,Text="CP",Parent=r})
	inst("UICorner",{CornerRadius=UDim.new(0,6)},cp)
	cp.MouseButton1Click:Connect(function() if setclipboard then setclipboard(code) end; cp.Text="✓" end)
	local rv=inst("TextButton",{Size=UDim2.fromOffset(38,26),Position=UDim2.new(1,-42,0,8),BackgroundColor3=C.card2,BorderSizePixel=0,Font=Enum.Font.GothamBlack,TextSize=10,TextColor3=C.bad,Text="DEL",Parent=r})
	inst("UICorner",{CornerRadius=UDim.new(0,6)},rv)
	rv.MouseButton1Click:Connect(function()
		for i,e in ipairs(localKeys) do
			if e.code == code then table.remove(localKeys, i); break end
		end
		saveLocalKeys(); loadList(); loadStats()
	end)
end

function loadList()
	listBox:ClearAllChildren()
	inst("UIListLayout",{Padding=UDim.new(0,4)},listBox)
	if #localKeys == 0 then row("—","لا توجد أكواد",C.sub); return end
	for i = #localKeys, 1, -1 do
		local e = localKeys[i]
		local st = e.status
		if st ~= "cancelled" and e.expires > 0 and e.expires < os.time() then st = "expired" end
		local left = (e.expires > 0) and ("باقي "..math.max(0, math.floor((e.expires-os.time())/60)).." دقيقة") or "لايف تايم"
		local col = (st=="active") and C.ok or ((st=="expired") and C.warn or C.bad)
		row(e.code, ("%s · %s · مستخدم على %d"):format(st, left, #(e.installs or {})), col)
	end
end

function loadStats()
	local active, used, expired, unused = 0, 0, 0, 0
	for _,e in ipairs(localKeys) do
		local st = e.status
		if st ~= "cancelled" and e.expires > 0 and e.expires < os.time() then st = "expired" end
		if st == "expired" then expired += 1
		elseif st == "cancelled" then
		elseif #(e.installs or {}) > 0 then used += 1; active += 1
		else unused += 1; active += 1 end
	end
	statsLabel.Text = ("متصلون الآن: %d\nنشط: %d   غير مفعّل: %d   مستخدم: %d   منتهي: %d"):format(#Players:GetPlayers(), active, unused, used, expired)
	statsTimer.Text = "آخر تحديث: "..os.date("%H:%M:%S")
end

button(P.Admin,"تحديث الإحصائيات",function() loadStats(); loadList() end)

task.spawn(function()
	while running do
		task.wait(5)
		if isAdmin and pages.Admin.Visible then pcall(loadStats) end
	end
end)

switch("Aim")

--===================== دوائر ========================================
local circle, sCircle
pcall(function()
	circle=Drawing.new("Circle")
	circle.Thickness=1.6; circle.NumSides=90; circle.Filled=false
	circle.Color=C.accent; circle.Transparency=0.85; circle.Visible=false

	sCircle=Drawing.new("Circle")
	sCircle.Thickness=1.4; sCircle.NumSides=90; sCircle.Filled=false
	sCircle.Color=C.accent2; sCircle.Transparency=0.85; sCircle.Visible=false
end)

--===================== كاش الموديلات ================================
local npcCache = {}
local function rebuildNPCs()
	local list = {}
	for _,m in ipairs(workspace:GetDescendants()) do
		if m:IsA("Model") then
			local h = m:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 and not Players:GetPlayerFromCharacter(m) then
				table.insert(list, m)
			end
		end
	end
	npcCache = list
end
task.spawn(function()
	while running do
		task.wait(0.5)
		pcall(rebuildNPCs)
	end
end)

local function candidates(includeNPC)
	local l={}
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=LP and p.Character then
			local h=p.Character:FindFirstChildOfClass("Humanoid")
			if h and h.Health>0 and (not Config.TeamCheck or p.Team~=LP.Team) then table.insert(l,p.Character) end
		end
	end
	if includeNPC then
		for _,m in ipairs(npcCache) do
			local h=m:FindFirstChildOfClass("Humanoid")
			if h and h.Health>0 and m.Parent then table.insert(l,m) end
		end
	end
	return l
end

--===================== ESP ==========================================
local bills={}
local function removeESP(ch)
	local d=bills[ch]
	if d and d.frame then pcall(function() d.frame:Destroy() end) end
	bills[ch]=nil
	local hl=ch and ch:FindFirstChild("VESP")
	if hl then hl:Destroy() end
end
local function clearESP() for ch in pairs(bills) do removeESP(ch) end end

local function createESP(ch,isPlayer)
	if bills[ch] then return end
	local col = isPlayer and C.accent2 or C.bad
	local f=inst("Frame",{Size=UDim2.new(0,0,0,0),BackgroundTransparency=1,Visible=false,Parent=espGui})
	local box=inst("Frame",{Name="Box",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Parent=f})
	local function line(nm,x,y,w,h,ws,hs)
		inst("Frame",{Name=nm,Size=UDim2.new(ws,w,hs,h),Position=UDim2.new(x,y),BackgroundColor3=col,BorderSizePixel=0,Parent=box})
	end
	line("T",0,0,0,1.5,1,0); line("B",0,1,0,-1.5,1,0)
	line("L",0,0,1.5,0,0,1); line("R",1,0,-1.5,0,0,1)
	local hpBack=inst("Frame",{Name="HPBack",Size=UDim2.new(0,3,1,0),Position=UDim2.new(0,-5),BackgroundColor3=Color3.fromRGB(28,22,40),BorderSizePixel=0,Parent=f})
	local hp=inst("Frame",{Name="HP",Size=UDim2.new(0,3,1,0),Position=UDim2.new(0,-5),BackgroundColor3=C.ok,BorderSizePixel=0,Parent=f})
	local nm=inst("TextLabel",{Name="Name",Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,0,-15),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=12,TextColor3=col,TextStrokeTransparency=0.3,TextScaled=true,Text=ch.Name,Parent=f})
	local ds=inst("TextLabel",{Name="Dist",Size=UDim2.new(1,0,0,12),Position=UDim2.new(0,0,1,1),BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=11,TextColor3=col,TextStrokeTransparency=0.3,TextScaled=true,Text="",Parent=f})
	if Config.Glow then
		local hl=inst("Highlight",{Name="VESP",FillColor=col,FillTransparency=0.8,OutlineColor=col,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop},ch)
		hl.Adornee=ch
	end
	bills[ch]={frame=f,box=box,hp=hp,hpBack=hpBack,nm=nm,ds=ds}
end

function refreshAllESP()
	clearESP()
	if not (Config.ESPPlayers or Config.ESPNPCs) then return end
	if Config.ESPPlayers then
		for _,p in ipairs(Players:GetPlayers()) do
			if p~=LP and p.Character then createESP(p.Character,true) end
		end
	end
	if Config.ESPNPCs then
		for _,m in ipairs(npcCache) do
			local h=m:FindFirstChildOfClass("Humanoid")
			if h and h.Health>0 then createESP(m,false) end
		end
	end
end

local espBind="V3ESP"..tostring(math.random(1,999999))
RunService:BindToRenderStep(espBind, Enum.RenderPriority.Camera.Value + 2, function()
	if not running or not licensed then return end
	if not (Config.ESPPlayers or Config.ESPNPCs) then
		if next(bills) then clearESP() end
		return
	end
	local cam=workspace.CurrentCamera; if not cam then return end
	local vp=cam.ViewportSize

	if Config.ESPPlayers then
		for _,p in ipairs(Players:GetPlayers()) do
			if p~=LP and p.Character and not bills[p.Character] then createESP(p.Character,true) end
		end
	end
	if Config.ESPNPCs then
		for _,m in ipairs(npcCache) do
			if not bills[m] then
				local h=m:FindFirstChildOfClass("Humanoid")
				if h and h.Health>0 then createESP(m,false) end
			end
		end
	end

	local my=getHRP()
	local myPos = my and my.Position or Vector3.zero

	for ch,d in pairs(bills) do
		local head=ch:FindFirstChild("Head") or ch.PrimaryPart
		local root=ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart
		local hum=ch:FindFirstChildOfClass("Humanoid")
		if not (ch.Parent and head and root and hum and hum.Health > 0) then
			removeESP(ch)
		else
			local dist = (root.Position - myPos).Magnitude
			if dist > 400 then
				d.frame.Visible = false
			else
				local hs,onH=cam:WorldToViewportPoint(head.Position+Vector3.new(0,0.6,0))
				local fs,onF=cam:WorldToViewportPoint(root.Position-Vector3.new(0,2.7,0))
				if onH and onF and hs.Z>0 and fs.Z>0
					and hs.X > -80 and hs.X < vp.X + 80 and hs.Y > -80 and hs.Y < vp.Y + 80 then
					local hgt=math.max(fs.Y-hs.Y,8)
					local wid=hgt*0.44
					d.frame.Visible=true
					d.frame.Position=UDim2.fromOffset(hs.X-wid/2, hs.Y)
					d.frame.Size=UDim2.fromOffset(wid,hgt)
					d.box.Visible=Config.Box
					d.nm.Visible=Config.Name
					d.hpBack.Visible=Config.HP
					local pct=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
					d.hp.Visible=Config.HP
					d.hp.Size=UDim.new(0,3,pct,0)
					d.hp.Position=UDim.new(0,-5,1-pct,0)
					d.hp.BackgroundColor3=Color3.fromRGB(255*(1-pct),220*pct,70)
					d.ds.Visible=Config.Dist
					d.ds.Text=string.format("%d m",dist)
					local hl=ch:FindFirstChild("VESP")
					if hl then hl.Enabled=Config.Glow end
				else
					d.frame.Visible=false
				end
			end
		end
	end
end)

for _,p in ipairs(Players:GetPlayers()) do
	p.CharacterAdded:Connect(function(c) task.wait(0.8); if Config.ESPPlayers then createESP(c,true) end end)
end
Players.PlayerAdded:Connect(function(p)
	p.CharacterAdded:Connect(function(c) task.wait(0.8); if Config.ESPPlayers then createESP(c,true) end end)
end)

--===================== TARGETING ====================================
local locked, lockUntil = nil, 0
local lockHeld = false
local function partOf(m, key) return m:FindFirstChild(key or Config.Part) or m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart end

local function ensureLock()
	if not Config.ForceLock then return end
	pcall(function()
		if UIS.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
			UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
			lockHeld = true
		end
	end)
end
local function releaseLock()
	if lockHeld then
		lockHeld = false
		pcall(function() UIS.MouseBehavior = Enum.MouseBehavior.Default end)
	end
end

local function screenOf(part, cam, ctr)
	local sp,on=cam:WorldToViewportPoint(part.Position)
	if not on or sp.Z<=0 then return nil end
	return (Vector2.new(sp.X,sp.Y)-ctr).Magnitude
end

local function visible(part, model)
	local cam=workspace.CurrentCamera
	local rp=RaycastParams.new()
	rp.FilterDescendantsInstances={getChar(), model}
	rp.FilterType=Enum.RaycastFilterType.Exclude
	return workspace:Raycast(cam.CFrame.Position, part.Position-cam.CFrame.Position, rp)==nil
end

local function bestTarget(fov, partKey, includeNPC, visCheck, maxDist)
	local cam=workspace.CurrentCamera; if not cam then return end
	local ctr=Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
	local my=getHRP() and getHRP().Position or cam.CFrame.Position
	local best,bd,bm
	for _,m in ipairs(candidates(includeNPC)) do
		local part=partOf(m, partKey)
		if part then
			local dist=(part.Position-my).Magnitude
			if dist<maxDist then
				local d=screenOf(part,cam,ctr)
				if d and d<=fov and (not bd or d<bd) then
					if (not visCheck) or visible(part,m) then best,bd,bm=part,d,m end
				end
			end
		end
	end
	return best, bm
end

local function bestAimTarget()
	local cam=workspace.CurrentCamera; if not cam then return end
	local ctr=Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
	local my=getHRP() and getHRP().Position or cam.CFrame.Position
	if locked and locked.Parent and lockUntil>os.clock() then
		local h=locked:FindFirstChildOfClass("Humanoid")
		local part=partOf(locked)
		if h and h.Health>0 and part and (part.Position-my).Magnitude<Config.MaxDist then
			local d=screenOf(part,cam,ctr)
			if d and d<=Config.FOV*1.6 then return part end
		end
		locked=nil
	end
	local part, m = bestTarget(Config.FOV, Config.Part, Config.NPCAim, Config.WallCheck, Config.MaxDist)
	if m then locked, lockUntil = m, os.clock()+3 end
	return part
end

--===================== SILENT CORE ==================================
local silentTargetPart, silentTargetModel = nil, nil
local oldIndex, hooked, inSilent = nil, false, false
local mouse = LP:GetMouse()
local realGetMouseLocation = UIS.GetMouseLocation

local function silentActive()
	if not (running and licensed and Config.Silent) then return false end
	if Config.SilentToolOnly and not (getChar() and getChar():FindFirstChildOfClass("Tool")) then return false end
	if Config.SilentMode == "Always" then return true end
	if Config.SilentMode == "Toggle" then return silentHeld end
	return silentHeld or (Config.SilentOnFire and mouseDown)
end

local function silentCFrame()
	if not silentTargetPart then return nil end
	local cam=workspace.CurrentCamera
	if not cam then return nil end
	inSilent = true
	local pos = silentTargetPart.Position
	if Config.SilentPred > 0 then
		pos = pos + silentTargetPart.AssemblyLinearVelocity * Config.SilentPred
	end
	local origin = cam.CFrame.Position
	inSilent = false
	return CFrame.lookAt(origin, pos)
end

local function fakeMouseLocation(self)
	if silentActive() and silentTargetPart then
		local cam=workspace.CurrentCamera
		if cam then
			inSilent = true
			local sp = cam:WorldToViewportPoint(silentTargetPart.Position)
			inSilent = false
			return Vector2.new(sp.X, sp.Y)
		end
	end
	return realGetMouseLocation(self or UIS)
end

local function installHook()
	if hooked or not hookmetamethod then return end
	local ok, old = pcall(hookmetamethod, game, "__index", function(self, key)
		if not inSilent and silentActive() and silentTargetPart then
			if self == workspace.CurrentCamera and key == "CFrame" then
				local cf = silentCFrame()
				if cf then return cf end
			elseif Config.SilentMouse and self == mouse then
				if key == "Hit" then
					local cf = silentCFrame()
					if cf then
						local cam=workspace.CurrentCamera
						return cf * CFrame.new(0, 0, -(cam.CFrame.Position - silentTargetPart.Position).Magnitude)
					end
				elseif key == "Target" then
					return silentTargetModel
				elseif key == "UnitRay" then
					local cam=workspace.CurrentCamera
					local cf = silentCFrame()
					if cf then return Ray.new(cam.CFrame.Position, cf.LookVector * 2000) end
				end
			elseif Config.SilentMousePos and self == UIS and key == "GetMouseLocation" then
				return fakeMouseLocation
			end
		end
		return oldIndex(self, key)
	end)
	if ok then
		oldIndex = old
		hooked = true
	end
end

local function removeHook()
	if hooked and oldIndex and hookmetamethod then
		pcall(function() hookmetamethod(game, "__index", oldIndex) end)
		hooked = false
	end
end

installHook()

--===================== MAIN BIND ====================================
local aimBind="V3Aim"..tostring(math.random(1,999999))
local lastShot = 0

RunService:BindToRenderStep(aimBind, Enum.RenderPriority.Last.Value, function(dt)
	if not running or not licensed then return end
	local cam=workspace.CurrentCamera; if not cam then return end
	local vp=cam.ViewportSize

	if circle then
		circle.Visible=Config.Aim and Config.Circle
		circle.Position=Vector2.new(vp.X/2,vp.Y/2)
		circle.Radius=Config.FOV
		circle.Color=C.accent
	end
	if sCircle then
		sCircle.Visible=Config.Silent and Config.SilentCircle
		sCircle.Position=Vector2.new(vp.X/2,vp.Y/2)
		sCircle.Radius=Config.SilentFOV
		sCircle.Color=C.accent2
	end

	-- ===== Silent =====
	if silentActive() then
		local part, model = bestTarget(Config.SilentFOV, Config.SilentPart, Config.SilentNPC, Config.SilentVis, Config.MaxDist)
		silentTargetPart, silentTargetModel = part, model
		if part then
			if sCircle then sCircle.Color=C.ok end
			sstatus.Text = "Silent: "..(model and model.Name or "—")
			sstatus.TextColor3 = C.ok
			if Config.SilentAuto then
				local tool = getChar() and getChar():FindFirstChildOfClass("Tool")
				if tool and (os.clock() - lastShot) >= Config.SilentAutoDelay then
					lastShot = os.clock()
					pcall(function() tool:Activate() end)
				end
			end
		else
			sstatus.Text = "Silent: —"
			sstatus.TextColor3 = C.sub
		end
	else
		silentTargetPart, silentTargetModel = nil, nil
		sstatus.Text = "Silent: off"
		sstatus.TextColor3 = C.sub
	end

	-- ===== Aimbot =====
	if Config.Aim and (Config.Mode=="Always" or aimHeld) then
		local part = bestAimTarget()
		if part then
			ensureLock()
			if circle then circle.Color=C.bad end
			status.Text = "Target: "..(part.Parent and part.Parent.Name or "—")
			status.TextColor3 = C.ok
			fstatus.Text = "● tracking · "..(part.Parent and part.Parent.Name or "")

			local pos = part.Position
			if Config.Pred > 0 then pos = pos + part.AssemblyLinearVelocity * Config.Pred end

			local sp = cam:WorldToViewportPoint(pos)
			if mousemoverel and sp.Z > 0 then
				local dx = math.clamp(sp.X - vp.X/2, -260, 260)
				local dy = math.clamp(sp.Y - vp.Y/2, -260, 260)
				local tool = getChar() and getChar():FindFirstChildOfClass("Tool")
				local k = Config.Gain * Config.Sens * (tool and 1.15 or 1)
				mousemoverel(dx * k, dy * k)
			end
			if Config.Method ~= "Mouse" then
				local goal = CFrame.lookAt(cam.CFrame.Position, pos)
				cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(1 - math.exp(-Config.Speed*dt), 0, 1))
			end
		else
			status.Text="Target: —"; status.TextColor3=C.sub
			fstatus.Text="● aim · no target"
		end
	else
		if not silentActive() then releaseLock() end
	end
end)

--===================== FLY ==========================================
local bv,bg
function stopFly()
	local hrp,h=getHRP(),getHum()
	if h then h.PlatformStand=false end
	if hrp then for _,n in ipairs({"VeniceBV","VeniceBG"}) do local o=hrp:FindFirstChild(n); if o then o:Destroy() end end end
	bv,bg=nil,nil
end
function startFly()
	local hrp,h=getHRP(),getHum(); if not hrp then return end
	if h then h.PlatformStand=true end
	bv=inst("BodyVelocity",{Name="VeniceBV",MaxForce=Vector3.new(1e5,1e5,1e5),Velocity=Vector3.zero},hrp)
	bg=inst("BodyGyro",{Name="VeniceBG",MaxTorque=Vector3.new(1e5,1e5,1e5),P=1e4,CFrame=hrp.CFrame},hrp)
end

RunService.Stepped:Connect(function()
	if not running then return end
	if Config.NoClip then
		local c=getChar()
		if c then for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end end
	end
	if Config.Fly and bv and bg then
		local cam=workspace.CurrentCamera; if not cam then return end
		local dir=Vector3.zero
		if UIS:IsKeyDown(Enum.KeyCode.W) then dir+=cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) then dir-=cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) then dir-=cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) then dir+=cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then dir+=Vector3.yAxis end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir-=Vector3.yAxis end
		bv.Velocity=dir.Magnitude>0 and dir.Unit*80 or Vector3.zero
		bg.CFrame=cam.CFrame
	end
end)

--===================== COMMANDS =====================================
function runCommand(raw)
	local txt=string.lower(string.gsub(raw or "","^%s+",""))
	local cmd,arg=txt:match("^(%S+)%s*(.*)$")
	if not cmd then return end
	local function say(s) logLabel.Text="» "..s end
	if cmd=="speed" then local n=tonumber(arg); if n then Config.Speed=n; Config.SpeedOn=true; local h=getHum(); if h then h.WalkSpeed=n end; say("speed "..n) end
	elseif cmd=="jump" then local n=tonumber(arg); if n then Config.JumpPower=n; local h=getHum(); if h then h.UseJumpPower=true; h.JumpPower=n end; say("jump "..n) end
	elseif cmd=="fly" then Config.Fly=not Config.Fly; if Config.Fly then startFly() else stopFly() end; say("fly "..tostring(Config.Fly))
	elseif cmd=="noclip" then Config.NoClip=not Config.NoClip; say("noclip "..tostring(Config.NoClip))
	elseif cmd=="esp" then Config.ESPPlayers=(arg=="on"); Config.ESPNPCs=(arg=="on"); refreshAllESP(); say("esp "..arg)
	elseif cmd=="aim" then Config.Aim=(arg=="on"); say("aim "..arg)
	elseif cmd=="silent" then Config.Silent=(arg=="on"); say("silent "..arg)
	elseif cmd=="bright" then Lighting.Brightness=3; Lighting.ClockTime=14; Lighting.FogEnd=1e5; say("bright")
	elseif cmd=="respawn" then local h=getHum(); if h then h.Health=0 end; say("respawn")
	elseif cmd=="rejoin" then TS:Teleport(PLACE_ID)
	elseif cmd=="unload" then unload()
	else say("unknown "..cmd) end
end

--===================== ANTI AFK =====================================
task.spawn(function()
	while running do
		task.wait(58)
		if Config.AntiAFK then
			pcall(function()
				VIM:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
				VIM:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
			end)
		end
	end
end)

task.spawn(function()
	while running do
		task.wait(60)
		if licensed and Lic.key and not isAdmin then
			pcall(function() post(LICENSE.Beat,{key=Lic.key,deviceId=INSTALL_ID}) end)
		end
	end
end)

--===================== INPUT ========================================
local function openMenu()
	win.Visible=true; shadow.Visible=true
	wscale.Scale=0.94
	TweenService:Create(wscale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale=1}):Play()
end

UIS.InputBegan:Connect(function(i,gp)
	if gp then return end
	if matches(i,Config.MenuKey) then
		if not licensed then lwin.Visible = not lwin.Visible
		else
			if win.Visible then win.Visible=false; shadow.Visible=false
			else openMenu() end
		end
	end
	if licensed and matches(i,Config.AimKey) then
		if Config.Mode=="Toggle" then aimHeld=not aimHeld else aimHeld=true end
	end
	if licensed and matches(i,Config.SilentKey) then
		if Config.SilentMode=="Toggle" then silentHeld=not silentHeld else silentHeld=true end
	end
	if i.UserInputType==Enum.UserInputType.MouseButton1 then mouseDown=true end
end)
UIS.InputEnded:Connect(function(i)
	if matches(i,Config.AimKey) and Config.Mode=="Hold" then aimHeld=false end
	if matches(i,Config.SilentKey) and Config.SilentMode=="Hold" then silentHeld=false end
	if i.UserInputType==Enum.UserInputType.MouseButton1 then mouseDown=false end
end)
UIS.JumpRequest:Connect(function()
	if Config.InfJump then local h=getHum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end
end)
LP.CharacterAdded:Connect(function()
	task.wait(0.7)
	local h=getHum()
	if h then h.WalkSpeed=Config.SpeedOn and Config.Speed or 16; h.UseJumpPower=true; h.JumpPower=Config.JumpPower end
	if Config.Fly then startFly() end
end)

--===================== ACTIVATION ===================================
local function onLicensed(msg)
	licensed=true
	lwin.Visible=false
	openMenu()
	licChip.Text = isAdmin and "● ADMIN ACCESS" or ("● licensed · "..(Lic.key and string.sub(Lic.key,1,8).."…" or ""))
	licChip.TextColor3 = isAdmin and C.gold or C.ok
	if P.Settings.LicInfo then P.Settings.LicInfo.Text = "key: "..(Lic.key or "—") end
	if isAdmin then
		adminTab.Visible=true
		pcall(loadStats); pcall(loadList)
	end
	fstatus.Text = "● "..(msg or "ready")
end

local function tryActivate()
	local key=keyBox.Text
	if not key or #key<6 then
		lstatus.TextColor3=C.bad; lstatus.Text="Enter a valid key first."; return
	end
	if key==ADMIN_KEY then
		Lic.key=key; Lic.status="valid"; Lic.lastOk=os.time(); isAdmin=true; saveState()
		lstatus.TextColor3=C.gold; lstatus.Text="Admin access granted."
		onLicensed("admin")
		return
	end
	lstatus.TextColor3=C.sub; lstatus.Text="Verifying…"; activateBtn.Text="…"
	local ok,msg=verify(key,false)
	activateBtn.Text="A C T I V A T E"
	if ok then lstatus.TextColor3=C.ok; lstatus.Text=msg; onLicensed(msg)
	else lstatus.TextColor3=C.bad; lstatus.Text=msg end
end

activateBtn.MouseButton1Click:Connect(function() task.spawn(tryActivate) end)
keyBox.FocusLost:Connect(function(enter) if enter then task.spawn(tryActivate) end end)

task.spawn(function()
	if Lic.key==ADMIN_KEY then isAdmin=true; onLicensed("admin"); return end
	if Lic.key then
		local ok,msg=verify(Lic.key,true)
		if ok then onLicensed("restored") else
			win.Visible=false; lwin.Visible=true
			lstatus.TextColor3=C.bad; lstatus.Text=msg; keyBox.Text=Lic.key
		end
	else
		win.Visible=false; lwin.Visible=true
		lstatus.Text="Enter your license key to start."
	end
end)

--===================== UNLOAD =======================================
function unload()
	running=false
	pcall(function() RunService:UnbindFromRenderStep(aimBind) end)
	pcall(function() RunService:UnbindFromRenderStep(espBind) end)
	removeHook()
	if circle then pcall(function() circle:Remove() end) end
	if sCircle then pcall(function() sCircle:Remove() end) end
	clearESP()
	releaseLock()
	pcall(function() gui:Destroy() end)
	pcall(function() lgui:Destroy() end)
	pcall(function() espGui:Destroy() end)
end

print("[TOP STORE V3] loaded · install="..INSTALL_ID)
