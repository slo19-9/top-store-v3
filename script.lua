--===================================================================
--  TOP STORE V3 · VENICE      |  Licensed build
--  API: POST /api/licenses/verify
--  Base: https://top-store-1.ai.studio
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
if HOST:FindFirstChild("TopStoreV3") then HOST.TopStoreV3:Destroy() end

--===================== إعدادات الترخيص ==============================
local LICENSE = {
	Base    = "https://top-store-1.ai.studio",
	Verify  = "/api/licenses/verify",
	Product = "top-store-v3",
	Version = "3.0.0",
	Grace   = 12 * 60 * 60,               -- ثواني سماح لو السيرفر وقع
	StorePage = "https://top-store-1.ai.studio/licenses",
}

local C = {
	bg=Color3.fromRGB(10,13,19), bar=Color3.fromRGB(17,22,32), card=Color3.fromRGB(26,32,45),
	card2=Color3.fromRGB(34,41,57), line=Color3.fromRGB(46,56,76),
	accent=Color3.fromRGB(70,130,255), accent2=Color3.fromRGB(150,190,255),
	text=Color3.fromRGB(237,241,248), sub=Color3.fromRGB(140,153,175),
	off=Color3.fromRGB(54,63,83), ok=Color3.fromRGB(46,200,130), bad=Color3.fromRGB(235,90,90),
	warn=Color3.fromRGB(255,196,84),
}

local Config = {
	MenuKey={t="Key",v=Enum.KeyCode.F1}, AimKey={t="Key",v=Enum.KeyCode.E},
	Aim=false, Mode="Hold", Method="Camera", FOV=150, Speed=18, Sens=1,
	Part="Head", TeamCheck=true, WallCheck=false, NPCAim=true, Pred=0.08,
	Circle=true, MaxDist=900,
	ESPPlayers=false, ESPNPCs=false, Box=true, Name=true, HP=true, Dist=true, Glow=true,
	Speed=16, SpeedOn=false, JumpPower=50, InfJump=false, Fly=false, NoClip=false, AntiAFK=true,
}

local function inst(c,p,par) local o=Instance.new(c); if p then for k,v in pairs(p) do o[k]=v end end; if par then o.Parent=par end; return o end
local function getChar() return LP.Character end
local function getHRP() local c=getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c=getChar(); return c and c:FindFirstChildOfClass("Humanoid") end
local function bindName(b) if b.t=="Mouse" then return ({[Enum.UserInputType.MouseButton1]="LMB",[Enum.UserInputType.MouseButton2]="RMB",[Enum.UserInputType.MouseButton3]="MMB"})[b.v] or "MB" end return b.v.Name end
local function matches(i,b) if b.t=="Key" then return i.KeyCode==b.v end return i.UserInputType==b.v end

local running, licensed, aimHeld = true, false, false
local startFly, stopFly, unload

--===================== ملفات + معرّف التثبيت ========================
local DIR = "TopStoreV3"
local hasFS = pcall(function() if not isfolder(DIR) then makefolder(DIR) end end)

local function readF(n)
	if not hasFS then return nil end
	local ok,v = pcall(readfile, DIR.."/"..n)
	if ok and type(v) == "string" and #v > 0 then return v end
	return nil
end

-- يرجّع true فقط إذا نجح الحفظ وتأكدنا منه بالقراءة العكسية
local function writeF(n,v)
	if not hasFS then return false end
	if not pcall(writefile, DIR.."/"..n, v) then return false end
	return readF(n) == v
end

local function hex(n)
	local s = ""
	for _=1,n do s = s .. string.format("%x", math.random(0,15)) end
	return s
end

-- فحص فعلي: هل بيئة الإكزكيوتور تحفظ الملفات؟
local storageOk = false
if hasFS then
	storageOk = writeF("probe.tmp", "ok")
end

local INSTALL_ID = storageOk and readF("install.id") or nil
local INSTALL_ID_FRESH = false

if not INSTALL_ID or #INSTALL_ID < 16 then
	local fresh = hex(32)
	if storageOk then
		if not writeF("install.id", fresh) then
			storageOk = false          -- فشل الحفظ: لا نعتبر التعريف ثابتاً
		end
	end
	INSTALL_ID = fresh
	INSTALL_ID_FRESH = true
end

local HWID = ""
pcall(function() if gethwid then HWID = gethwid() end end)

local HTTP = request or (syn and syn.request) or http_request or (fluxus and fluxus.request)

--===================== محرّك الترخيص ================================
local Lic = { key=nil, status="none", reason="", expires=nil, lastOk=0, busy=false, volatile=(not storageOk) }

local function saveState()
	writeF("license.json", HttpService:JSONEncode({
		key=Lic.key, status=Lic.status, expires=Lic.expires, lastOk=Lic.lastOk, install=INSTALL_ID,
	}))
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
	for _,k in ipairs(keys) do
		if t[k] ~= nil then return t[k] end
	end
	return nil
end

local STATUS_ALIAS = {
	-- نجاح
	valid="valid", ok="valid", success="valid", active="valid", licensed="valid", activated="valid",
	-- مستخدم على جهاز آخر
	used="used", ["in-use"]="used", in_use="used", inuse="used", bound="used", already_used="used",
	device_mismatch="used", wrong_device="used", max_activations="used", limit_reached="used", conflict="used",
	-- منتهي
	expired="expired", expiry="expired", out_of_date="expired",
	-- ملغي
	cancelled="cancelled", canceled="cancelled", revoked="cancelled", disabled="cancelled",
	suspended="cancelled", banned="cancelled", inactive="cancelled", terminated="cancelled",
	-- غير صحيح
	invalid="invalid", not_found="invalid", unknown="invalid", missing="invalid", bad_key="invalid",
}

local function normState(s)
	s = string.lower(tostring(s or ""))
	s = s:gsub("^%s+",""):gsub("%s+$","")
	s = s:gsub("[%s%-]+","_")
	return s
end

local function classify(code, j, msg)
	j = type(j) == "table" and j or {}

	-- 1) حقل حالة صريح (له الأولوية على valid)
	local explicit
	for _, f in ipairs({"status","state","result","reason_code","error_code","code"}) do
		local v = j[f]
		if v ~= nil and type(v) ~= "table" then
			local s = STATUS_ALIAS[normState(v)]
			if s then explicit = s; break end
		end
	end

	if explicit then
		-- الحالة الصريحة تفوز، لكن "نجاح صريح" مع valid=false يُعتبر غير صحيح
		if explicit == "valid" then
			return (j.valid == false) and "invalid" or "valid"
		end
		return explicit
	end

	-- 2) valid=true بدون حقل حالة = نجاح
	if j.valid == true then return "valid" end

	-- 3) نص الرسالة (قبل رمز HTTP، حتى لا يخدعنا 200)
	local m = normState(msg)
	if m:find("another") or m:find("device") or m:find("hwid") or m:find("already") or m:find("in_use") then return "used" end
	if m:find("expire") then return "expired" end
	if m:find("cancel") or m:find("revok") or m:find("disable") or m:find("suspend") then return "cancelled" end

	-- 4) رموز HTTP كتأكيد للحالات السلبية (200 لا يعني نجاح)
	if code == 409 or code == 423 then return "used" end
	if code == 410 then return "expired" end
	if code == 403 then return "cancelled" end
	if code == 401 or code == 404 or code == 422 then return "invalid" end
	if code >= 500 then return "network" end

	-- 5) الافتراضي: غير صحيح
	return "invalid"
end

local function verify(key, silent)
	if Lic.busy then return end
	Lic.busy = true
	local payload = HttpService:JSONEncode({
		key = key,
		deviceId = INSTALL_ID,
		product = LICENSE.Product,
		installId = INSTALL_ID,   -- حقل إضافي متوافق
		hwid = HWID,
		version = LICENSE.Version,
	})
	local res
	pcall(function()
		res = HTTP({
			Url = LICENSE.Base .. LICENSE.Verify,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json", ["Accept"] = "application/json" },
			Body = payload,
		})
	end)
	Lic.busy = false

	if not res then
		if silent and Lic.lastOk > 0 and (os.time() - Lic.lastOk) < LICENSE.Grace then
			Lic.status = "valid"
			return true, "وضع عدم الاتصال — سماح مؤقت"
		end
		Lic.status = "network"
		return false, "تعذر الاتصال بالسيرفر. تأكد من الإنترنت وحاول مرة ثانية."
	end

	local code = tonumber(res.StatusCode) or 0
	local body = res.Body or ""
	local j
	pcall(function() j = HttpService:JSONDecode(body) end)
	if type(j) ~= "table" then j = {} end

	local msg = pick(j, {"message","reason","error","detail","error_description","title"})
	local exp = pick(j, {"expiresAt","expires_at","expiry","expires","validUntil"})
	local state = classify(code, j, msg)

	if state == "valid" then
		Lic.key, Lic.status, Lic.reason, Lic.lastOk = key, "valid", "", os.time()
		Lic.expires = exp
		saveState()
		return true, "تم التفعيل بنجاح."
	end

	Lic.status = state
	Lic.reason = tostring(msg or ("HTTP " .. code))
	saveState()

	local map = {
		invalid   = "المفتاح غير صحيح أو غير موجود.",
		used      = "هذا المفتاح مرتبط بجهاز آخر. اطلب نقل التثبيت من الموقع.",
		expired   = "انتهت صلاحية الترخيص." .. (exp and (" (انتهى: " .. tostring(exp) .. ")") or ""),
		cancelled = "الترخيص ملغي." .. (msg and (" السبب: " .. tostring(msg)) or ""),
		network   = "خطأ في السيرفر، حاول لاحقاً.",
	}
	return false, map[state] or ("فشل التفعيل: " .. tostring(msg or code))
end

loadState()
pcall(function() HttpService.HttpEnabled = true end)

--===================== واجهة الترخيص ================================
local lgui = inst("ScreenGui",{Name="TopStoreV3",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=999,Parent=HOST})

local lwin = inst("Frame",{Size=UDim2.fromOffset(430,300),Position=UDim2.new(0.5,-215,0.5,-150),BackgroundColor3=C.bg,BorderSizePixel=0,Parent=lgui})
inst("UICorner",{CornerRadius=UDim.new(0,14)},lwin)
inst("UIStroke",{Color=C.line,Thickness=1},lwin)

local lhead = inst("Frame",{Size=UDim2.new(1,0,0,64),BackgroundColor3=C.bar,BorderSizePixel=0,Parent=lwin})
inst("UICorner",{CornerRadius=UDim.new(0,14)},lhead)
inst("Frame",{Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,1,-14),BackgroundColor3=C.bar,BorderSizePixel=0,Parent=lhead})
local llogo = inst("Frame",{Size=UDim2.fromOffset(34,34),Position=UDim2.new(1,-50,0,15),BackgroundColor3=C.accent,BorderSizePixel=0,Parent=lhead})
inst("UICorner",{CornerRadius=UDim.new(0,8)},llogo)
inst("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=18,TextColor3=Color3.new(1,1,1),Text="V",Parent=llogo})
inst("TextLabel",{Size=UDim2.new(1,-70,0,22),Position=UDim2.fromOffset(18,14),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=17,TextColor3=Color3.new(1,1,1),TextXAlignment=Enum.TextXAlignment.Right,Text="TOP STORE",Parent=lhead})
inst("TextLabel",{Size=UDim2.new(1,-70,0,16),Position=UDim2.fromOffset(18,36),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=11,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Right,Text="تفعيل الترخيص",Parent=lhead})

inst("TextLabel",{Size=UDim2.new(1,-40,0,18),Position=UDim2.fromOffset(20,78),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=12,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Left,Text="أدخل مفتاح التفعيل الخاص بك:",Parent=lwin})

local keyBox = inst("TextBox",{Size=UDim2.new(1,-40,0,38),Position=UDim2.fromOffset(20,100),BackgroundColor3=C.card,BorderSizePixel=0,Font=Enum.Font.Code,TextSize=14,TextColor3=C.text,PlaceholderText="XXXX-XXXX-XXXX-XXXX",TextXAlignment=Enum.TextXAlignment.Center,ClearTextOnFocus=false,Parent=lwin})
inst("UICorner",{CornerRadius=UDim.new(0,8)},keyBox)
inst("UIStroke",{Color=C.line,Thickness=1},keyBox)

local lstatus = inst("TextLabel",{Size=UDim2.new(1,-40,0,40),Position=UDim2.fromOffset(20,144),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=12,TextColor3=C.sub,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Text="",Parent=lwin})

local activateBtn = inst("TextButton",{Size=UDim2.new(1,-40,0,38),Position=UDim2.fromOffset(20,190),BackgroundColor3=C.accent,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=14,TextColor3=Color3.new(1,1,1),Text="تفعيل",Parent=lwin})
inst("UICorner",{CornerRadius=UDim.new(0,8)},activateBtn)

local copyBtn = inst("TextButton",{Size=UDim2.new(1,-40,0,28),Position=UDim2.fromOffset(20,236),BackgroundColor3=C.card,BorderSizePixel=0,Font=Enum.Font.Gotham,TextSize=12,TextColor3=C.sub,Text="احصل على مفتاح · نسخ رابط المتجر",Parent=lwin})
inst("UICorner",{CornerRadius=UDim.new(0,8)},copyBtn)
copyBtn.MouseButton1Click:Connect(function()
	if setclipboard then setclipboard(LICENSE.StorePage) end
	lstatus.TextColor3 = C.accent2
	lstatus.Text = "تم نسخ الرابط: " .. LICENSE.StorePage
end)

local lclose = inst("TextButton",{Size=UDim2.fromOffset(26,26),Position=UDim2.new(1,-36,0,8),BackgroundColor3=C.card2,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=14,TextColor3=C.sub,Text="×",Parent=lhead})
inst("UICorner",{CornerRadius=UDim.new(0,7)},lclose)
lclose.MouseButton1Click:Connect(function() lwin.Visible=false end)

--===================== الواجهة الرئيسية =============================
local gui = inst("ScreenGui",{Name="TopStoreV3Menu",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=998,Parent=HOST})
local W,H = 720,510

local shadow = inst("Frame",{Size=UDim2.fromOffset(W,H),Position=UDim2.new(0.5,-W/2+8,0.5,-H/2+10),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.45,BorderSizePixel=0,Parent=gui})
inst("UICorner",{CornerRadius=UDim.new(0,16)},shadow)

local win = inst("Frame",{Size=UDim2.fromOffset(W,H),Position=UDim2.new(0.5,-W/2,0.5,-H/2),BackgroundColor3=C.bg,BorderSizePixel=0,Visible=false,Parent=gui})
inst("UICorner",{CornerRadius=UDim.new(0,14)},win)
inst("UIStroke",{Color=C.line,Thickness=1},win)

local top = inst("Frame",{Size=UDim2.new(1,0,0,58),BackgroundColor3=C.bar,BorderSizePixel=0,Parent=win})
inst("UICorner",{CornerRadius=UDim.new(0,14)},top)
inst("Frame",{Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,1,-14),BackgroundColor3=C.bar,BorderSizePixel=0,Parent=top})

local logo = inst("Frame",{Size=UDim2.fromOffset(34,34),Position=UDim2.new(1,-50,0,12),BackgroundColor3=C.accent,BorderSizePixel=0,Parent=top})
inst("UICorner",{CornerRadius=UDim.new(0,8)},logo)
inst("TextLabel",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=18,TextColor3=Color3.new(1,1,1),Text="V",Parent=logo})

inst("TextLabel",{Size=UDim2.fromOffset(170,22),Position=UDim2.new(1,-230,0,10),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=18,TextColor3=Color3.new(1,1,1),TextXAlignment=Enum.TextXAlignment.Right,Text="TOP STORE",Parent=top})
local v3 = inst("TextLabel",{Size=UDim2.fromOffset(30,17),Position=UDim2.new(1,-90,0,14),BackgroundColor3=C.accent,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=10,TextColor3=Color3.new(1,1,1),Text="V3",Parent=top})
inst("UICorner",{CornerRadius=UDim.new(0,4)},v3)
inst("TextLabel",{Size=UDim2.fromOffset(190,14),Position=UDim2.new(1,-230,0,34),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=10,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Right,Text="VENICE EDITION · ARABSPIN",Parent=top})

local plabel = inst("TextLabel",{Size=UDim2.fromOffset(220,20),Position=UDim2.fromOffset(18,12),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=C.accent2,TextXAlignment=Enum.TextXAlignment.Left,Text=LP.Name,Parent=top})
local licChip = inst("TextLabel",{Size=UDim2.fromOffset(150,16),Position=UDim2.fromOffset(18,34),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=10,TextColor3=C.ok,TextXAlignment=Enum.TextXAlignment.Left,Text="licensed",Parent=top})

local closeB = inst("TextButton",{Size=UDim2.fromOffset(28,28),Position=UDim2.new(1,-40,0,15),BackgroundColor3=C.card2,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=14,TextColor3=C.sub,Text="×",Parent=top})
inst("UICorner",{CornerRadius=UDim.new(0,8)},closeB)
closeB.MouseButton1Click:Connect(function() win.Visible=false; shadow.Visible=false end)

do
	local d,s0,p0
	top.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d,s0,p0=true,i.Position,win.Position end end)
	UIS.InputChanged:Connect(function(i) if d and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local m=i.Position-s0; win.Position=UDim2.new(p0.X.Scale,p0.X.Offset+m.X,p0.Y.Scale,p0.Y.Offset+m.Y); shadow.Position=win.Position+UDim2.fromOffset(8,10) end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d=false end end)
end

local tabBar = inst("Frame",{Size=UDim2.new(0,152,1,-136),Position=UDim2.new(1,-164,0,66),BackgroundColor3=C.bar,BorderSizePixel=0,Parent=win})
inst("UICorner",{CornerRadius=UDim.new(0,10)},tabBar)
inst("UIListLayout",{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder},tabBar)
inst("UIPadding",{PaddingTop=UDim.new(0,6)},tabBar)

local content = inst("Frame",{Size=UDim2.new(1,-180,1,-136),Position=UDim2.fromOffset(12,66),BackgroundTransparency=1,Parent=win})
local pages,current = {},nil

local function makePage(n)
	local p=inst("ScrollingFrame",{Name=n,Size=UDim2.new(1,-10,1,0),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=C.accent,CanvasSize=UDim2.new(),Visible=false,Parent=content})
	inst("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},p)
	p:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
		p.CanvasSize=UDim2.fromOffset(0,p.UIListLayout.AbsoluteContentSize.Y+16)
	end)
	pages[n]=p
	return p
end

local function switch(n)
	if current then current.Visible=false end
	current=pages[n]
	if current then current.Visible=true; current.CanvasPosition=Vector2.new() end
	for _,b in ipairs(tabBar:GetChildren()) do
		if b:IsA("TextButton") then
			b.BackgroundColor3 = b.Name==n and C.accent or C.card
			b.TextColor3 = b.Name==n and Color3.new(1,1,1) or C.sub
		end
	end
end

local function addTab(n,label)
	local b=inst("TextButton",{Name=n,Size=UDim2.new(1,-12,0,30),Position=UDim2.fromOffset(6,0),BackgroundColor3=C.card,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Right,Text=label.."   ",AutoButtonColor=false,Parent=tabBar})
	inst("UICorner",{CornerRadius=UDim.new(0,7)},b)
	b.MouseButton1Click:Connect(function() switch(n) end)
	makePage(n)
end

local footer = inst("Frame",{Size=UDim2.new(1,0,0,26),Position=UDim2.new(0,0,1,-26),BackgroundColor3=C.bar,BorderSizePixel=0,Parent=win})
inst("UICorner",{CornerRadius=UDim.new(0,14)},footer)
inst("Frame",{Size=UDim2.new(1,0,0,14),BackgroundColor3=C.bar,BorderSizePixel=0,Parent=footer})
local fstatus = inst("TextLabel",{Size=UDim2.new(1,-30,0,26),Position=UDim2.fromOffset(14,0),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=11,TextColor3=C.sub,TextXAlignment=Enum.TextXAlignment.Left,Text="idle",Parent=footer})

--===================== WIDGETS ======================================
local function section(p,t)
	inst("Frame",{Size=UDim2.new(1,0,0,1),BackgroundColor3=C.line,BorderSizePixel=0,Parent=p})
	inst("TextLabel",{Size=UDim2.new(1,0,0,20),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=11,TextColor3=C.accent2,TextXAlignment=Enum.TextXAlignment.Left,Text=string.upper(t),Parent=p})
end
local function card(p,h) local r=inst("Frame",{Size=UDim2.new(1,0,0,h or 34),BackgroundColor3=C.card,BorderSizePixel=0,Parent=p}); inst("UICorner",{CornerRadius=UDim.new(0,8)},r); inst("UIStroke",{Color=C.line,Thickness=1},r); return r end

local function toggle(p,label,def,cb)
	local r=card(p,34)
	inst("TextLabel",{Size=UDim2.new(1,-60,1,0),Position=UDim2.fromOffset(12,0),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=13,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text=label,Parent=r})
	local sw=inst("Frame",{Size=UDim2.fromOffset(42,22),Position=UDim2.new(1,-54,0.5,-11),BackgroundColor3=C.off,BorderSizePixel=0,Parent=r})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},sw)
	local dot=inst("Frame",{Size=UDim2.fromOffset(18,18),Position=UDim2.fromOffset(2,2),BackgroundColor3=Color3.fromRGB(228,234,244),BorderSizePixel=0,Parent=sw})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},dot)
	local st=def
	local function render()
		TweenService:Create(dot,TweenInfo.new(0.1),{Position=st and UDim2.fromOffset(22,2) or UDim2.fromOffset(2,2)}):Play()
		TweenService:Create(sw,TweenInfo.new(0.1),{BackgroundColor3=st and C.ok or C.off}):Play()
	end
	inst("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="",Parent=r}).MouseButton1Click:Connect(function() st=not st; render(); cb(st) end)
	render()
end

local function slider(p,label,mn,mx,def,dec,cb)
	local r=card(p,46)
	inst("TextLabel",{Size=UDim2.new(1,-70,0,20),Position=UDim2.fromOffset(12,2),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=13,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text=label,Parent=r})
	local vl=inst("TextLabel",{Size=UDim2.fromOffset(56,20),Position=UDim2.new(1,-62,0,2),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=13,TextColor3=C.accent2,TextXAlignment=Enum.TextXAlignment.Right,Text=string.format("%."..dec.."f",def),Parent=r})
	local tk=inst("Frame",{Size=UDim2.new(1,-24,0,6),Position=UDim2.new(0,12,0,32),BackgroundColor3=C.off,BorderSizePixel=0,Parent=r})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},tk)
	local fl=inst("Frame",{Size=UDim2.new((def-mn)/(mx-mn),0,1,0),BackgroundColor3=C.accent,BorderSizePixel=0,Parent=tk})
	inst("UICorner",{CornerRadius=UDim.new(1,0)},fl)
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
	local hd=inst("TextButton",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=13,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text="  "..label..":  "..def,Parent=r})
	local hl=inst("Frame",{Size=UDim2.new(1,0,0,0),BackgroundColor3=C.bar,BorderSizePixel=0,ClipsDescendants=true,Parent=p})
	inst("UICorner",{CornerRadius=UDim.new(0,8)},hl)
	inst("UIListLayout",{Padding=UDim.new(0,2)},hl)
	local op=false
	hd.MouseButton1Click:Connect(function()
		op=not op; hl:ClearAllChildren(); inst("UIListLayout",{Padding=UDim.new(0,2)},hl)
		if not op then hl.Size=UDim2.new(); return end
		for _,o in ipairs(opts) do
			local ob=inst("TextButton",{Size=UDim2.new(1,-10,0,26),BackgroundColor3=C.card,BorderSizePixel=0,Font=Enum.Font.Gotham,TextSize=13,TextColor3=C.sub,Text=o,Parent=hl})
			inst("UICorner",{CornerRadius=UDim.new(0,5)},ob)
			ob.MouseButton1Click:Connect(function()
				hd.Text="  "..label..":  "..o; op=false; hl:ClearAllChildren(); inst("UIListLayout",{Padding=UDim.new(0,2)},hl); hl.Size=UDim2.new(); cb(o)
			end)
		end
		hl.Size=UDim2.new(1,0,0,#opts*28)
	end)
end

local function keybind(p,label,def,cb)
	local r=card(p,34)
	inst("TextLabel",{Size=UDim2.new(1,-92,1,0),Position=UDim2.fromOffset(12,0),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=13,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,Text=label,Parent=r})
	local b=inst("TextButton",{Size=UDim2.fromOffset(72,24),Position=UDim2.new(1,-82,0.5,-12),BackgroundColor3=C.accent,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=12,TextColor3=Color3.new(1,1,1),Text=bindName(def),Parent=r})
	inst("UICorner",{CornerRadius=UDim.new(0,6)},b)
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
	local b=inst("TextButton",{Size=UDim2.new(1,0,0,32),BackgroundColor3=acc and C.accent or C.card,BorderSizePixel=0,Font=Enum.Font.GothamBold,TextSize=13,TextColor3=acc and Color3.new(1,1,1) or C.text,Text=label,Parent=p})
	inst("UICorner",{CornerRadius=UDim.new(0,8)},b)
	inst("UIStroke",{Color=C.line,Thickness=1},b)
	b.MouseButton1Click:Connect(cb)
end

local function textbox(p,ph,cb)
	local r=card(p,34)
	local tb=inst("TextBox",{Size=UDim2.new(1,-24,1,-8),Position=UDim2.fromOffset(12,4),BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=13,TextColor3=C.text,PlaceholderText=ph,Text="",TextXAlignment=Enum.TextXAlignment.Left,ClearTextOnFocus=true,Parent=r})
	tb.FocusLost:Connect(function(enter) if enter then cb(tb.Text) end end)
	return tb
end

--===================== التابات ======================================
addTab("Aim","AIM")
addTab("ESP","ESP")
addTab("Player","PLAYER")
addTab("TP","TELEPORT")
addTab("World","WORLD")
addTab("Console","CONSOLE")
addTab("Settings","SETTINGS")
local P=pages

section(P.Aim,"Aimbot")
toggle(P.Aim,"Enable Aimbot",false,function(v) Config.Aim=v end)
keybind(P.Aim,"Aim Key",Config.AimKey,function(b) Config.AimKey=b end)
dropdown(P.Aim,"Activation",{"Hold","Toggle","Always"},"Hold",function(v) Config.Mode=v end)
dropdown(P.Aim,"Method",{"Camera","Mouse"},"Camera",function(v) Config.Method=v end)
dropdown(P.Aim,"Target Part",{"Head","HumanoidRootPart","UpperTorso"},"Head",function(v) Config.Part=v end)
section(P.Aim,"Tuning")
slider(P.Aim,"FOV Radius",20,500,150,0,function(v) Config.FOV=v end)
slider(P.Aim,"Follow Speed",2,40,18,0,function(v) Config.Speed=v end)
slider(P.Aim,"Prediction",0,0.3,0.08,2,function(v) Config.Pred=v end)
slider(P.Aim,"Mouse Sens",0.2,3,1,2,function(v) Config.Sens=v end)
slider(P.Aim,"Max Distance",50,2500,900,0,function(v) Config.MaxDist=v end)
section(P.Aim,"Filters")
toggle(P.Aim,"FOV Circle",true,function(v) Config.Circle=v end)
toggle(P.Aim,"Team Check",true,function(v) Config.TeamCheck=v end)
toggle(P.Aim,"Wall Check",false,function(v) Config.WallCheck=v end)
toggle(P.Aim,"Aim at NPCs",true,function(v) Config.NPCAim=v end)
section(P.Aim,"Status")
local status=inst("TextLabel",{Size=UDim2.new(1,0,0,30),BackgroundColor3=C.bar,BorderSizePixel=0,Font=Enum.Font.Gotham,TextSize=12,TextColor3=C.sub,Text="Target: —",Parent=P.Aim})
inst("UICorner",{CornerRadius=UDim.new(0,8)},status)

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

section(P.World,"Lighting")
toggle(P.World,"Fullbright",false,function(v)
	if v then Lighting.Brightness=3; Lighting.ClockTime=14; Lighting.Ambient=Color3.fromRGB(165,165,165); Lighting.OutdoorAmbient=Color3.fromRGB(165,165,165); Lighting.FogEnd=1e5
	else Lighting.Brightness=2; Lighting.ClockTime=15; Lighting.Ambient=Color3.fromRGB(70,70,70); Lighting.OutdoorAmbient=Color3.fromRGB(70,70,70); Lighting.FogEnd=3000 end
end)
slider(P.World,"Time of Day",0,24,14,0,function(v) Lighting.ClockTime=v end)
button(P.World,"Remove Fog",function() Lighting.FogEnd=1e5; Lighting.FogStart=0 end)

section(P.Console,"Commands")
inst("TextLabel",{Size=UDim2.new(1,0,0,34),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=11,TextColor3=C.sub,TextWrapped=true,Text="speed 60 · jump 120 · fly · noclip · esp on · aim on · tp spawn · tp mouse · bright · respawn · unload",Parent=P.Console})
local cmdBox = textbox(P.Console,"اكتب أمر هنا…",function(txt) runCommand(txt) end)
local logLabel = inst("TextLabel",{Size=UDim2.new(1,0,0,120),BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=11,TextColor3=C.accent2,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Text="",Parent=P.Console})

section(P.Settings,"License")
inst("TextLabel",{Size=UDim2.new(1,0,0,30),BackgroundColor3=C.bar,BorderSizePixel=0,Font=Enum.Font.Code,TextSize=11,TextColor3=C.sub,Text="key: —",TextXAlignment=Enum.TextXAlignment.Left,Name="LicInfo",Parent=P.Settings})
inst("UICorner",{CornerRadius=UDim.new(0,8)},P.Settings.LicInfo)
button(P.Settings,"إعادة التحقق",function() task.spawn(function() local ok,msg = verify(Lic.key,true); fstatus.Text=msg end) end)
button(P.Settings,"تغيير المفتاح",function() lwin.Visible=true end)
section(P.Settings,"Menu")
keybind(P.Settings,"Menu Key",Config.MenuKey,function(b) Config.MenuKey=b end)
slider(P.Settings,"Transparency",0,0.6,0,2,function(v) win.BackgroundTransparency=v end)
button(P.Settings,"Unload",function() unload() end,true)

switch("Aim")

--===================== FOV ==========================================
local circle
pcall(function()
	circle=Drawing.new("Circle")
	circle.Thickness=1.5; circle.NumSides=90; circle.Filled=false
	circle.Color=C.accent; circle.Transparency=0.85; circle.Visible=false
end)

--===================== ESP (ستادات = ملتصق بالجسم) ==================
local bills={}
local function removeESP(ch)
	local d=bills[ch]
	if d then
		if d.boxB then pcall(function() d.boxB:Destroy() end) end
		if d.txtB then pcall(function() d.txtB:Destroy() end) end
		bills[ch]=nil
	end
	local hl=ch and ch:FindFirstChild("VESP")
	if hl then hl:Destroy() end
end
local function clearESP() for ch in pairs(bills) do removeESP(ch) end end

local function createESP(ch,isPlayer)
	if bills[ch] then return end
	local head=ch:FindFirstChild("Head") or ch.PrimaryPart
	if not head then return end
	local col = isPlayer and Color3.fromRGB(90,190,255) or Color3.fromRGB(255,95,95)

	local boxB=inst("BillboardGui",{Name="VESP_BOX",Size=UDim2.fromScale(3.1,5.2),StudsOffset=Vector3.new(0,0.35,0),AlwaysOnTop=true,MaxDistance=4000,Adornee=head,Parent=head})
	local box=inst("Frame",{Name="Box",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Parent=boxB})
	local function line(nm,x,y,w,h,ws,hs)
		inst("Frame",{Name=nm,Size=UDim2.new(ws,w,hs,h),Position=UDim2.new(x,y),BackgroundColor3=col,BorderSizePixel=0,Parent=box})
	end
	line("T",0,0,0,2,1,0)
	line("B",0,1,0,-2,1,0)
	line("L",0,0,2,0,0,1)
	line("R",1,0,-2,0,0,1)

	local hpBack=inst("Frame",{Name="HPBack",Size=UDim2.new(0,4,1,0),Position=UDim2.new(0,-7),BackgroundColor3=Color3.fromRGB(32,32,38),BorderSizePixel=0,Parent=box})
	local hp=inst("Frame",{Name="HP",Size=UDim2.new(0,4,1,0),Position=UDim2.new(0,-7),BackgroundColor3=Color3.fromRGB(70,220,110),BorderSizePixel=0,Parent=box})

	local txtB=inst("BillboardGui",{Name="VESP_TXT",Size=UDim2.fromOffset(130,34),StudsOffset=Vector3.new(0,3.1,0),AlwaysOnTop=true,MaxDistance=4000,Adornee=head,Parent=head})
	local nm=inst("TextLabel",{Name="Name",Size=UDim2.fromOffset(130,18),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=13,TextColor3=col,TextStrokeTransparency=0.25,TextScaled=true,Text=ch.Name,Parent=txtB})
	local ds=inst("TextLabel",{Name="Dist",Size=UDim2.fromOffset(130,14),Position=UDim2.fromOffset(0,19),BackgroundTransparency=1,Font=Enum.Font.Gotham,TextSize=12,TextColor3=col,TextStrokeTransparency=0.25,TextScaled=true,Text="",Parent=txtB})

	if Config.Glow then
		local hl=inst("Highlight",{Name="VESP",FillColor=col,FillTransparency=0.78,OutlineColor=col,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop},ch)
		hl.Adornee=ch
	end
	bills[ch]={boxB=boxB,txtB=txtB,box=box,hp=hp,hpBack=hpBack,nm=nm,ds=ds}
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
		for _,m in ipairs(workspace:GetDescendants()) do
			if m:IsA("Model") then
				local h=m:FindFirstChildOfClass("Humanoid")
				if h and h.Health>0 and not Players:GetPlayerFromCharacter(m) then createESP(m,false) end
			end
		end
	end
end

task.spawn(function()
	while running do
		task.wait(0.4)
		if Config.ESPPlayers or Config.ESPNPCs then
			if Config.ESPPlayers then
				for _,p in ipairs(Players:GetPlayers()) do
					if p~=LP and p.Character and not bills[p.Character] then createESP(p.Character,true) end
				end
			end
			if Config.ESPNPCs then
				for _,m in ipairs(workspace:GetDescendants()) do
					if m:IsA("Model") then
						local h=m:FindFirstChildOfClass("Humanoid")
						if h and h.Health>0 and not Players:GetPlayerFromCharacter(m) and not bills[m] then createESP(m,false) end
					end
				end
			end
			for ch,d in pairs(bills) do
				if not ch.Parent then removeESP(ch) else
					local hum=ch:FindFirstChildOfClass("Humanoid")
					local root=ch:FindFirstChild("HumanoidRootPart")
					if d.box then d.box.Visible=Config.Box end
					if d.hpBack then d.hpBack.Visible=Config.HP end
					if d.hp and hum then
						d.hp.Visible=Config.HP
						local pct=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
						d.hp.Size=UDim2.new(0,4,pct,0)
						d.hp.Position=UDim2.new(0,-7,1-pct,0)
						d.hp.BackgroundColor3=Color3.fromRGB(255*(1-pct),220*pct,70)
					end
					if d.nm then d.nm.Visible=Config.Name end
					if d.ds and root then
						d.ds.Visible=Config.Dist
						local my=getHRP()
						if my then d.ds.Text=string.format("%d m",(root.Position-my.Position).Magnitude) end
					end
					local hl=ch:FindFirstChild("VESP")
					if hl then hl.Enabled=Config.Glow end
				end
			end
		elseif next(bills) then clearESP() end
	end
end)

for _,p in ipairs(Players:GetPlayers()) do
	p.CharacterAdded:Connect(function(c) task.wait(0.8); if Config.ESPPlayers then createESP(c,true) end end)
end
Players.PlayerAdded:Connect(function(p)
	p.CharacterAdded:Connect(function(c) task.wait(0.8); if Config.ESPPlayers then createESP(c,true) end end)
end)

--===================== AIM (يلحق الهدف) =============================
local locked, lockUntil = nil, 0
local function partOf(m) return m:FindFirstChild(Config.Part) or m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart end

local function candidates()
	local l={}
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=LP and p.Character then
			local h=p.Character:FindFirstChildOfClass("Humanoid")
			if h and h.Health>0 and (not Config.TeamCheck or p.Team~=LP.Team) then table.insert(l,p.Character) end
		end
	end
	if Config.NPCAim then
		for _,m in ipairs(workspace:GetDescendants()) do
			if m:IsA("Model") then
				local h=m:FindFirstChildOfClass("Humanoid")
				if h and h.Health>0 and not Players:GetPlayerFromCharacter(m) then table.insert(l,m) end
			end
		end
	end
	return l
end

local function screenOf(part, cam, ctr)
	local sp,on=cam:WorldToViewportPoint(part.Position)
	if not on or sp.Z<=0 then return nil end
	return (Vector2.new(sp.X,sp.Y)-ctr).Magnitude
end

local function bestTarget()
	local cam=workspace.CurrentCamera; if not cam then return end
	local ctr=Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
	local my=getHRP() and getHRP().Position or cam.CFrame.Position

	-- قفل: يظل على نفس الشخص ويلحقه
	if locked and locked.Parent and lockUntil>os.clock() then
		local h=locked:FindFirstChildOfClass("Humanoid")
		local part=partOf(locked)
		if h and h.Health>0 and part and (part.Position-my).Magnitude<Config.MaxDist then
			local d=screenOf(part,cam,ctr)
			if d and d<=Config.FOV*1.35 then return part end
		end
		locked=nil
	end

	local best,bd,bm
	for _,m in ipairs(candidates()) do
		local part=partOf(m)
		if part and (part.Position-my).Magnitude<Config.MaxDist then
			local d=screenOf(part,cam,ctr)
			if d and d<=Config.FOV and (not bd or d<bd) then
				local ok=true
				if Config.WallCheck then
					local rp=RaycastParams.new()
					rp.FilterDescendantsInstances={getChar(),m}
					rp.FilterType=Enum.RaycastFilterType.Exclude
					ok=workspace:Raycast(cam.CFrame.Position,part.Position-cam.CFrame.Position,rp)==nil
				end
				if ok then best,bd,bm=part,d,m end
			end
		end
	end
	if bm then locked, lockUntil = bm, os.clock()+2 end
	return best
end

local aimBind="V3Aim"..tostring(math.random(1,999999))
RunService:BindToRenderStep(aimBind, Enum.RenderPriority.Camera.Value + 1000, function(dt)
	if not running or not licensed then return end
	local cam=workspace.CurrentCamera; if not cam then return end
	if circle then
		circle.Visible=Config.Aim and Config.Circle
		circle.Position=Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
		circle.Radius=Config.FOV
		circle.Color=C.accent
	end
	if not (Config.Aim and (Config.Mode=="Always" or aimHeld)) then return end
	local part=bestTarget()
	if not part then
		if status then status.Text="Target: —"; status.TextColor3=C.sub end
		fstatus.Text="aim · no target"
		return
	end
	if circle then circle.Color=Color3.fromRGB(255,85,85) end
	if status then status.Text="Target: "..(part.Parent and part.Parent.Name or "—"); status.TextColor3=C.ok end
	fstatus.Text="locked · "..(part.Parent and part.Parent.Name or "")
	if Config.Method=="Mouse" then
		local sp=cam:WorldToViewportPoint(part.Position)
		if mousemoverel then
			mousemoverel((sp.X-cam.ViewportSize.X/2)*Config.Sens*0.5,(sp.Y-cam.ViewportSize.Y/2)*Config.Sens*0.5)
		end
	else
		local pos=part.Position
		if Config.Pred>0 then pos=pos+part.AssemblyLinearVelocity*Config.Pred end
		local goal=CFrame.lookAt(cam.CFrame.Position,pos)
		cam.CFrame=cam.CFrame:Lerp(goal,math.clamp(1-math.exp(-Config.Speed*dt),0,1))
	end
end)

--===================== FLY / NO CLIP ================================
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

--===================== أوامر ========================================
function runCommand(raw)
	local txt = string.lower(string.gsub(raw or "", "^%s+", ""))
	local cmd, arg = txt:match("^(%S+)%s*(.*)$")
	if not cmd then return end
	local function say(s) logLabel.Text = "» "..s end
	if cmd=="speed" then
		local n=tonumber(arg)
		if n then Config.Speed=n; Config.SpeedOn=true; local h=getHum(); if h then h.WalkSpeed=n end; say("speed = "..n) end
	elseif cmd=="jump" then
		local n=tonumber(arg)
		if n then Config.JumpPower=n; local h=getHum(); if h then h.UseJumpPower=true; h.JumpPower=n end; say("jump = "..n) end
	elseif cmd=="fly" then Config.Fly=not Config.Fly; if Config.Fly then startFly() else stopFly() end; say("fly "..tostring(Config.Fly))
	elseif cmd=="noclip" then Config.NoClip=not Config.NoClip; say("noclip "..tostring(Config.NoClip))
	elseif cmd=="esp" then
		local on = arg=="on"
		Config.ESPPlayers=on; Config.ESPNPCs=on; refreshAllESP(); say("esp "..arg)
	elseif cmd=="aim" then Config.Aim = arg=="on"; say("aim "..arg)
	elseif cmd=="bright" then
		Lighting.Brightness=3; Lighting.ClockTime=14; Lighting.FogEnd=1e5; say("bright on")
	elseif cmd=="respawn" then local h=getHum(); if h then h.Health=0 end; say("respawn")
	elseif cmd=="unload" then unload()
	else say("أمر غير معروف: "..cmd) end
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

--===================== INPUT ========================================
UIS.InputBegan:Connect(function(i,gp)
	if gp then return end
	if matches(i,Config.MenuKey) then
		if not licensed then
			lwin.Visible = not lwin.Visible
		else
			win.Visible = not win.Visible
			shadow.Visible = win.Visible
		end
	end
	if licensed and matches(i,Config.AimKey) then
		if Config.Mode=="Toggle" then aimHeld=not aimHeld else aimHeld=true end
	end
end)
UIS.InputEnded:Connect(function(i)
	if matches(i,Config.AimKey) and Config.Mode=="Hold" then aimHeld=false end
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

--===================== التفعيل ======================================
local function onLicensed(msg)
	licensed = true
	lwin.Visible = false
	win.Visible = true
	shadow.Visible = true
	licChip.Text = "licensed · "..(Lic.key and string.sub(Lic.key,1,8).."…" or "")
	licChip.TextColor3 = C.ok
	if P.Settings.LicInfo then P.Settings.LicInfo.Text = "key: "..(Lic.key or "—") end
	fstatus.Text = msg or "ready"
end

local function tryActivate()
	local key = keyBox.Text
	if not key or #key < 6 then
		lstatus.TextColor3 = C.bad
		lstatus.Text = "أدخل مفتاحاً صالحاً أولاً."
		return
	end
	lstatus.TextColor3 = C.sub
	lstatus.Text = "جارٍ التحقق…"
	activateBtn.Text = "…"
	local ok,msg = verify(key, false)
	activateBtn.Text = "تفعيل"
	if ok then
		lstatus.TextColor3 = C.ok
		lstatus.Text = msg
		onLicensed(msg)
	else
		lstatus.TextColor3 = C.bad
		lstatus.Text = msg
	end
end

activateBtn.MouseButton1Click:Connect(function() task.spawn(tryActivate) end)
keyBox.FocusLost:Connect(function(enter) if enter then task.spawn(tryActivate) end end)

-- تحقق صامت عند التشغيل
task.spawn(function()
	local warn = ""
	if not storageOk then
		warn = "⚠ الإكزكيوتور لا يحفظ الملفات — معرّف التثبيت يتغيّر كل تشغيل وقد يُرفض المفتاح كـ used.\n"
	end
	if Lic.key then
		local ok,msg = verify(Lic.key, true)
		if ok then onLicensed("restored") else
			win.Visible=false
			lwin.Visible=true
			lstatus.TextColor3 = C.bad
			lstatus.Text = warn .. msg
			keyBox.Text = Lic.key
		end
	else
		win.Visible=false
		lwin.Visible=true
		lstatus.TextColor3 = (not storageOk) and C.warn or C.sub
		lstatus.Text = warn .. "البرنامج يحتاج تفعيل. ضع المفتاح ثم اضغط تفعيل."
	end
end)

--===================== UNLOAD =======================================
function unload()
	running=false
	pcall(function() RunService:UnbindFromRenderStep(aimBind) end)
	if circle then pcall(function() circle:Remove() end) end
	clearESP()
	pcall(function() gui:Destroy() end)
	pcall(function() lgui:Destroy() end)
end

print("[TOP STORE V3] loaded · install="..INSTALL_ID)
