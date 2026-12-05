--// KAB HUB v1.0 · Blox Fruits · archivo único
if type(getgenv().KAB_Unload) == "function" then pcall(getgenv().KAB_Unload) end
getgenv().KAB_Unload = nil

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local WS = workspace
local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local CONFIG = { FlyMin = 60, AtaqueCada = 0.1, Habilidad = 0.6,
	RangoSpawn = 150, Altura = 45, Grupo = 45, RadioAtaque = 26 }

local ALTURA_MOB = 5
local RAID_ALTURA_NUCLEO = 26
local RAID_ALTURA_BOSS = 16

local COL = {
	bg = Color3.fromRGB(12, 16, 26), card = Color3.fromRGB(22, 29, 45),
	stroke = Color3.fromRGB(70, 95, 140), accent = Color3.fromRGB(0, 225, 255),
	gold = Color3.fromRGB(250, 195, 70), green = Color3.fromRGB(60, 220, 130),
	red = Color3.fromRGB(235, 70, 80), text = Color3.fromRGB(240, 245, 255),
	dim = Color3.fromRGB(150, 168, 195),
}

local State = { mode = nil, esp = false, espIslas = false, skills = false, autoMin = false,
	margenJefe = 0, alturaCombate = ALTURA_MOB, weapon = nil, travelPos = nil, speed = 170,
	altura = CONFIG.Altura, seguro = false }
local Scan = { enemies = {}, spawns = {}, fruits = {}, islands = {} }
local nombresJefe, nivelesJefe = {}, {}
local IslasMalas = {}
local running, lastError, latido = true, "", 0

local gui, main, mainW, mainH, clampPanel, statusLabel, minBtn, tabsBar, content
local diagLabel, weaponDrop, islandDrop, travelToggle
local minimized = false

local status = function(t)
	if statusLabel and statusLabel.Parent then statusLabel.Text = tostring(t) end
end

local setMinimized = function(v)
	if not tabsBar or not main or not content or not statusLabel or not minBtn then return end
	minimized = v and true or false
	tabsBar.Visible = not minimized
	content.Visible = not minimized
	statusLabel.Visible = not minimized
	main.Size = minimized and UDim2.fromOffset(mainW, 42) or UDim2.fromOffset(mainW, mainH)
	minBtn.Text = minimized and "+" or "-"
	if clampPanel then clampPanel(mainW, minimized and 42 or mainH) end
end

--// ---------- pantalla de carga ----------
local loadGui, loadFill, loadTxt

local function crearCarga()
	loadGui = Instance.new("ScreenGui")
	loadGui.Name = "KAB_Load"
	loadGui.ResetOnSpawn = false
	loadGui.IgnoreGuiInset = true
	loadGui.DisplayOrder = 1000000
	loadGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	loadGui.Parent = PG

	local ANCHO, ALTO = 380, 172

	local halo = Instance.new("Frame")
	halo.Size = UDim2.fromOffset(ANCHO + 20, ALTO + 20)
	halo.AnchorPoint = Vector2.new(0.5, 0.5)
	halo.Position = UDim2.fromScale(0.5, 0.5)
	halo.BackgroundColor3 = Color3.fromRGB(0, 225, 255)
	halo.BackgroundTransparency = 0.3
	halo.BorderSizePixel = 0
	halo.ZIndex = 1
	halo.Parent = loadGui

	local hc = Instance.new("UICorner")
	hc.CornerRadius = UDim.new(0, 22)
	hc.Parent = halo

	local hg = Instance.new("UIGradient")
	hg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 225, 255)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(120, 90, 255)),
		ColorSequenceKeypoint.new(0.7, Color3.fromRGB(0, 255, 190)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 225, 255)),
	})
	hg.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(0.5, 0.75),
		NumberSequenceKeypoint.new(1, 0.15),
	})
	hg.Parent = halo

	task.spawn(function()
		local rot = 0
		while loadGui and loadGui.Parent and halo.Parent do
			rot = (rot + 5) % 360
			hg.Rotation = rot
			task.wait(0.035)
		end
	end)

	local marco = Instance.new("Frame")
	marco.Size = UDim2.fromOffset(ANCHO, ALTO)
	marco.AnchorPoint = Vector2.new(0.5, 0.5)
	marco.Position = UDim2.fromScale(0.5, 0.5)
	marco.BackgroundColor3 = Color3.fromRGB(9, 12, 20)
	marco.BorderSizePixel = 0
	marco.ZIndex = 3
	marco.Parent = loadGui

	local c1 = Instance.new("UICorner")
	c1.CornerRadius = UDim.new(0, 16)
	c1.Parent = marco

	local borde = Instance.new("UIStroke")
	borde.Color = COL.accent
	borde.Thickness = 2
	borde.Transparency = 0.1
	borde.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	borde.Parent = marco

	TweenService:Create(borde,
		TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Transparency = 0.7 }):Play()

	local titulo = Instance.new("TextLabel")
	titulo.Size = UDim2.new(1, -40, 0, 44)
	titulo.Position = UDim2.fromOffset(20, 16)
	titulo.BackgroundTransparency = 1
	titulo.Text = "KAB HUB DOMINA"
	titulo.TextColor3 = Color3.fromRGB(245, 250, 255)
	titulo.Font = Enum.Font.GothamBlack
	titulo.TextSize = 26
	titulo.TextXAlignment = Enum.TextXAlignment.Center
	titulo.ZIndex = 4
	titulo.Parent = marco

	local tg = Instance.new("UIStroke")
	tg.Color = COL.accent
	tg.Thickness = 1.6
	tg.Transparency = 0.25
	tg.Parent = titulo

	TweenService:Create(tg,
		TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Transparency = 0.75 }):Play()

	local tcol = Instance.new("UIGradient")
	tcol.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 225, 255)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 225, 255)),
	})
	tcol.Parent = titulo

	task.spawn(function()
		while loadGui and loadGui.Parent and titulo.Parent do
			tcol.Offset = Vector2.new(-1.2, 0)
			TweenService:Create(tcol, TweenInfo.new(1.2, Enum.EasingStyle.Linear),
				{ Offset = Vector2.new(1.2, 0) }):Play()
			task.wait(1.35)
		end
	end)

	loadTxt = Instance.new("TextLabel")
	loadTxt.Size = UDim2.new(1, -40, 0, 18)
	loadTxt.Position = UDim2.fromOffset(20, 62)
	loadTxt.BackgroundTransparency = 1
	loadTxt.Text = "Preparando el script..."
	loadTxt.TextColor3 = COL.dim
	loadTxt.Font = Enum.Font.Gotham
	loadTxt.TextSize = 12
	loadTxt.TextXAlignment = Enum.TextXAlignment.Center
	loadTxt.ZIndex = 4
	loadTxt.Parent = marco

	local fondo = Instance.new("Frame")
	fondo.Size = UDim2.new(1, -60, 0, 14)
	fondo.Position = UDim2.fromOffset(30, 96)
	fondo.BackgroundColor3 = Color3.fromRGB(18, 24, 36)
	fondo.BorderSizePixel = 0
	fondo.ClipsDescendants = true
	fondo.ZIndex = 4
	fondo.Parent = marco

	local c2 = Instance.new("UICorner")
	c2.CornerRadius = UDim.new(1, 0)
	c2.Parent = fondo

	local bordeFondo = Instance.new("UIStroke")
	bordeFondo.Color = Color3.fromRGB(55, 75, 105)
	bordeFondo.Thickness = 1
	bordeFondo.Transparency = 0.35
	bordeFondo.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	bordeFondo.Parent = fondo

	loadFill = Instance.new("Frame")
	loadFill.Size = UDim2.new(0, 0, 1, 0)
	loadFill.BackgroundColor3 = COL.accent
	loadFill.BorderSizePixel = 0
	loadFill.ClipsDescendants = true
	loadFill.ZIndex = 5
	loadFill.Parent = fondo

	local c3 = Instance.new("UICorner")
	c3.CornerRadius = UDim.new(1, 0)
	c3.Parent = loadFill

	local fg = Instance.new("UIGradient")
	fg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 170, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(160, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 225, 255)),
	})
	fg.Parent = loadFill

	local brillo = Instance.new("Frame")
	brillo.Size = UDim2.new(0, 46, 1, 0)
	brillo.Position = UDim2.new(0, -46, 0, 0)
	brillo.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	brillo.BackgroundTransparency = 0.5
	brillo.BorderSizePixel = 0
	brillo.ZIndex = 6
	brillo.Parent = loadFill

	local cb = Instance.new("UICorner")
	cb.CornerRadius = UDim.new(1, 0)
	cb.Parent = brillo

	task.spawn(function()
		while loadGui and loadGui.Parent and brillo.Parent do
			brillo.Position = UDim2.new(0, -46, 0, 0)
			TweenService:Create(brillo, TweenInfo.new(0.7, Enum.EasingStyle.Linear),
				{ Position = UDim2.new(1, 8, 0, 0) }):Play()
			task.wait(0.85)
		end
	end)

	local filaLed = Instance.new("Frame")
	filaLed.Size = UDim2.new(1, -60, 0, 8)
	filaLed.Position = UDim2.fromOffset(30, 132)
	filaLed.BackgroundTransparency = 1
	filaLed.ZIndex = 4
	filaLed.Parent = marco

	local lay = Instance.new("UIListLayout")
	lay.FillDirection = Enum.FillDirection.Horizontal
	lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lay.Padding = UDim.new(0, 7)
	lay.Parent = filaLed

	local leds = {}
	for i = 1, 12 do
		local d = Instance.new("Frame")
		d.Size = UDim2.fromOffset(7, 7)
		d.BackgroundColor3 = COL.accent
		d.BackgroundTransparency = 0.8
		d.BorderSizePixel = 0
		d.ZIndex = 5
		d.Parent = filaLed

		local dc = Instance.new("UICorner")
		dc.CornerRadius = UDim.new(1, 0)
		dc.Parent = d

		leds[i] = d
	end

	task.spawn(function()
		local idx = 1
		while loadGui and loadGui.Parent do
			for i, d in ipairs(leds) do
				if d.Parent then
					d.BackgroundTransparency = (i == idx) and 0 or 0.82
				end
			end
			idx = idx % #leds + 1
			task.wait(0.07)
		end
	end)
end

local function correrCarga()
	if not loadGui or not loadGui.Parent then return end
	task.wait(0.15)
	local pasos = 26
	for i = 1, pasos do
		if not loadGui or not loadGui.Parent then return end
		loadFill.Size = UDim2.new(i / pasos, 0, 1, 0)
		if loadTxt then
			loadTxt.Text = string.format("Cargando... %d%%", math.floor(i / pasos * 100))
		end
		task.wait(0.055)
	end
	if loadTxt then loadTxt.Text = "Listo" end
	task.wait(0.18)
	if loadGui and loadGui.Parent then loadGui:Destroy() end
	loadGui = nil
end

pcall(crearCarga)

--// ---------- utilidades ----------
local function getChar()
	local c = LP.Character
	if not c then return nil end
	local hrp = c:FindFirstChild("HumanoidRootPart")
	local hum = c:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return nil end
	return c, hrp, hum
end

local function normalizar(s)
	return (tostring(s or ""):lower():gsub("[^%a]", ""))
end

--// ---------- traductor ES -> EN (parche misiones) ----------
local Traduccion = { mapa = nil, at = 0 }

local function raizPalabra(w)
	local n = tostring(w or ""):lower():gsub("[^%a]", "")
	if #n > 5 and n:sub(-2) == "es" then return n:sub(1, -3) end
	if #n > 4 and n:sub(-1) == "s" then return n:sub(1, -2) end
	return n
end

local function raizFrase(s)
	local partes = {}
	for w in string.gmatch(tostring(s or ""), "[^%s]+") do
		local n = raizPalabra(w)
		if n ~= "" then partes[#partes+1] = n end
	end
	return table.concat(partes)
end

local function cargarTraduccion()
	local mapa = {}
	local loc = RS:FindFirstChild("Localization")
	local data = loc and loc:FindFirstChild("Data")
	local es = data and data:FindFirstChild("es")
	if not es then return mapa end
	for _, carpeta in ipairs(es:GetChildren()) do
		if carpeta:IsA("Folder") then
			for _, mod in ipairs(carpeta:GetChildren()) do
				if mod:IsA("ModuleScript") then
					local okM, t = pcall(require, mod)
					if okM and type(t) == "table" then
						for k, v in pairs(t) do
							if type(k) == "string" and type(v) == "string" then
								local enMob = string.match(k, "{number1}%s+(.+)$")
								local esMob = string.match(v, "{number1}%s+(.+)$")
								if enMob and esMob then
									mapa[raizFrase(esMob)] = enMob
								end
								if not string.find(k, "{", 1, true) and not string.find(v, "{", 1, true) then
									mapa[raizFrase(v)] = k
								end
							end
						end
					end
				end
			end
		end
	end
	return mapa
end

local function traducirMob(nombre)
	if not nombre or nombre == "" then return nil end
	if not Traduccion.mapa or os.clock() - Traduccion.at > 300 then
		Traduccion.mapa = cargarTraduccion()
		Traduccion.at = os.clock()
	end
	local r = raizFrase(nombre)
	local en = Traduccion.mapa[r]
	if en then return en end
	for k, v in pairs(Traduccion.mapa) do
		if #k > 5 and (string.find(k, r, 1, true) or string.find(r, k, 1, true)) then
			return v
		end
	end
	return nil
end

local function puntajeMob(n, m)
	if m == nil or m == "" or n == "" then return 0 end
	if n == m then return 4 end
	if string.sub(n, 1, #m) == m then return 3 end
	if string.sub(m, 1, #n) == n then return 3 end
	if string.find(n, m, 1, true) or string.find(m, n, 1, true) then return 2 end
	return 0
end

local function filtroOk(nameN, filtro)
	if filtro == nil or filtro == "" then return true end
	local a = raizFrase(nameN)
	local b = raizFrase(filtro)
	if a == b then return true end
	if #a > #b and string.sub(a, 1, #b) == b and (#a - #b) <= 3 then return true end
	if #b > #a and string.sub(b, 1, #a) == a and (#b - #a) <= 3 then return true end
	return false
end

local function islaMala(key)
	if not key then return false end
	local t = IslasMalas[key]
	if not t then return false end
	if os.clock() - t > 300 then
		IslasMalas[key] = nil
		return false
	end
	return true
end

local function groundAt(pos)
	if not pos then return nil end
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	p.IgnoreWater = true
	if LP.Character then p.FilterDescendantsInstances = { LP.Character } end
	local hit = WS:Raycast(pos + Vector3.new(0, 1200, 0), Vector3.new(0, -2400, 0), p)
	if not hit then return nil end
	return hit.Position, hit.Instance
end

local nivelCache, nivelTime = 1, 0
local function playerLevel()
	if os.clock() - nivelTime < 2 then return nivelCache end
	nivelTime = os.clock()
	local d = LP:FindFirstChild("Data")
	if d then
		local v = d:FindFirstChild("Level")
		if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then
			nivelCache = v.Value
			return nivelCache
		end
	end
	local a = LP:GetAttribute("Level")
	if typeof(a) == "number" then nivelCache = a end
	return nivelCache
end

local function nivelDeMob(m)
	local v = m:FindFirstChild("Level")
	if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then return v.Value end
	local a = m:GetAttribute("Level")
	if typeof(a) == "number" then return a end
	local lv = tonumber(string.match(m.Name, "[LlNn][vV]%.?%s*(%d+)"))
	if lv then return lv end
	for _, d in ipairs(m:GetChildren()) do
		if d:IsA("BillboardGui") then
			for _, t in ipairs(d:GetDescendants()) do
				if t:IsA("TextLabel") then
					local x = tonumber(string.match(t.Text, "[LlNn][vV]%.?%s*(%d+)"))
					if x then return x end
				end
			end
		end
	end
	return nil
end

--// ---------- vuelo ----------
local Fly = { on = false, pos = Vector3.zero, vel = Vector3.zero, target = nil,
	dir = Vector3.new(0, 0, -1), saved = 16, bv = nil }
local Atasco = { pos = Vector3.zero, t = 0, n = 0 }
local noclipAt = 0

local function aplicarNoclip()
	local c = LP.Character
	if not c then return end
	for _, p in ipairs(c:GetDescendants()) do
		if p:IsA("BasePart") then p.CanCollide = false end
	end
end

local function crearHover(hrp)
	if Fly.bv then pcall(function() Fly.bv:Destroy() end) end
	local bv = Instance.new("BodyVelocity")
	bv.Name = "KAB_Hover"
	bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bv.P = 1000
	bv.Velocity = Vector3.zero
	bv.Parent = hrp
	Fly.bv = bv
	return bv
end

local function startFly()
	if Fly.on then return end
	local c, hrp, hum = getChar()
	if not c then return end
	Fly.on = true
	Fly.pos = hrp.Position
	Fly.vel = Vector3.zero
	Fly.target = hrp.Position + Vector3.new(0, 10, 0)
	Fly.dir = hrp.CFrame.LookVector
	Fly.saved = hum.WalkSpeed > 0 and hum.WalkSpeed or 16
	Atasco.pos = hrp.Position
	Atasco.t = 0
	Atasco.n = 0
	hum.WalkSpeed = 0
	hum.AutoRotate = false
	aplicarNoclip()
	hrp.Anchored = false
	hrp.CanCollide = false
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	crearHover(hrp)
	noclipAt = os.clock()
end

local function landHere()
	local c, hrp = getChar()
	if not hrp then return end
	local pos = hrp.Position
	local g = groundAt(pos)
	if g and g.Y > 2 and (pos.Y - g.Y) <= 20 and (pos.Y - g.Y) >= -5 then
		hrp.CFrame = CFrame.new(g + Vector3.new(0, 4, 0))
	end
end

local function stopFly()
	if not Fly.on then return end
	Fly.on = false
	Fly.target = nil
	Fly.vel = Vector3.zero
	if Fly.bv then
		pcall(function() Fly.bv:Destroy() end)
		Fly.bv = nil
	end
	local c, hrp, hum = getChar()
	if hrp then
		hrp.Anchored = false
		landHere()
	end
	if c then
		for _, p in ipairs(c:GetDescendants()) do
			if p:IsA("BasePart") then p.CanCollide = true end
		end
	end
	if hrp then
		hrp.Anchored = false
		hrp.CanCollide = false
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
	end
	if hum then
		hum.PlatformStand = false
		hum.AutoRotate = true
		hum.WalkSpeed = Fly.saved
		pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
	end
end

local function goTo(pos, crudo)
	if not pos then return end
	if not Fly.on then startFly() end
	if not crudo and pos.Y < 10 then pos = Vector3.new(pos.X, 10, pos.Z) end
	Fly.target = pos
end

local function goToGround(pos)
	if not pos then return end
	local g = groundAt(pos)
	local baseY = pos.Y
	if g and g.Y > 2 and math.abs(g.Y - pos.Y) < 120 then baseY = g.Y end
	goTo(Vector3.new(pos.X, baseY + State.altura, pos.Z))
end

RunService.RenderStepped:Connect(function(dt)
	if not Fly.on then return end
	local c, hrp, hum = getChar()
	if not hrp then return end

	if os.clock() >= noclipAt then
		noclipAt = os.clock() + 0.15
		aplicarNoclip()
	end

	local t = Fly.target
	if not t then return end
	local modoVuelo = (State.mode == "chests" or State.mode == "frutas")

	if modoVuelo then
		if hrp.Position.Y < -5 then
			hrp.CFrame = CFrame.new(Vector3.new(hrp.Position.X, 60, hrp.Position.Z))
			Fly.pos = hrp.Position
			Fly.vel = Vector3.zero
		end
		if hum and not hum.PlatformStand then hum.PlatformStand = true end
		if not Fly.bv or not Fly.bv.Parent then crearHover(hrp) end
		local delta = t - hrp.Position
		local dist = delta.Magnitude
		local vel = Vector3.zero
		if dist > 0.8 then
			local speed = math.clamp(dist * 3, 8, State.speed)
			vel = delta.Unit * math.min(speed, dist / math.max(dt, 0.008))
		end
		Fly.bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		Fly.bv.Velocity = vel
		Fly.pos = hrp.Position
		Fly.vel = vel
		local flat = Vector3.new(delta.X, 0, delta.Z)
		if flat.Magnitude > 2 then
			Fly.dir = Fly.dir:Lerp(flat.Unit, math.clamp(dt * 8, 0, 1))
			if Fly.dir.Magnitude > 0.01 then Fly.dir = Fly.dir.Unit end
		end
		hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + Fly.dir)
		hrp.AssemblyAngularVelocity = Vector3.zero
		return
	end

	if hum and hum.PlatformStand then hum.PlatformStand = false end
	if not Fly.bv or not Fly.bv.Parent then crearHover(hrp) end
	Fly.bv.Velocity = Vector3.zero

	local delta = t - Fly.pos
	local dist = delta.Magnitude
	if dist < 0.6 then
		Fly.pos = t
		Fly.vel = Vector3.zero
	else
		local speed = math.clamp(dist * 1.6, CONFIG.FlyMin, State.speed)
		Fly.vel = Fly.vel:Lerp(delta.Unit * speed, math.clamp(dt * 4, 0, 1))
		Fly.pos = Fly.pos + Fly.vel * dt
	end
	if (hrp.Position - Fly.pos).Magnitude > 60 then
		Fly.pos = hrp.Position
		Fly.vel = Vector3.zero
	end
	local flat = Vector3.new(delta.X, 0, delta.Z)
	if flat.Magnitude > 6 then
		local want = flat.Unit
		if Fly.dir:Dot(want) < 0.985 then
			Fly.dir = Fly.dir:Lerp(want, math.clamp(dt * 1.2, 0, 1))
			if Fly.dir.Magnitude > 0.01 then Fly.dir = Fly.dir.Unit end
		end
	end
	hrp.CFrame = CFrame.lookAt(Fly.pos, Fly.pos + Fly.dir)
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero

	if dist > 30 then
		if (hrp.Position - Atasco.pos).Magnitude > 4 then
			Atasco.pos = hrp.Position
			Atasco.t = 0
			Atasco.n = 0
		else
			Atasco.t = Atasco.t + dt
			if Atasco.t > 0.8 then
				Atasco.t = 0
				Atasco.n = Atasco.n + 1
				if Atasco.n <= 2 then
					Fly.pos = Fly.pos + Vector3.new(0, 55, 0)
				else
					Atasco.n = 0
					Fly.pos = t + Vector3.new(0, 40, 0)
				end
				Fly.vel = Vector3.zero
				hrp.CFrame = CFrame.lookAt(Fly.pos, Fly.pos + Fly.dir)
			end
		end
	else
		Atasco.pos = hrp.Position
		Atasco.t = 0
		Atasco.n = 0
	end
end)

--// ---------- escaneo ----------
local CARPETAS_NPC = { "NPCs", "Npcs", "NPC", "Npc" }

local function esCarpetaNPC(nombre)
	for _, n in ipairs(CARPETAS_NPC) do
		if nombre == n then return true end
	end
	return false
end

local function esJefe(m)
	if nombresJefe[m.Name] then return true end
	if m:GetAttribute("IsBoss") or m:GetAttribute("RaidBoss") then return true end
	return string.find(string.lower(m.Name), "boss", 1, true) ~= nil
end

local function refreshEnemies()
	local out, roots = {}, {}
	for _, n in ipairs({ "Enemies", "Enemigos", "enemies" }) do
		local f = WS:FindFirstChild(n)
		if f then table.insert(roots, f) end
	end
	if #roots == 0 then
		for _, o in ipairs(WS:GetChildren()) do
			if o:IsA("Folder") and not esCarpetaNPC(o.Name) then
				for _, ch in ipairs(o:GetChildren()) do
					if ch:IsA("Model") and ch:FindFirstChildOfClass("Humanoid") then
						table.insert(roots, o)
						break
					end
				end
			end
		end
	end
	local excluir = { "quest", "giver", "shop", "vendor", "merchant", "alchemist",
		"blacksmith", "npc", "dialogue", "talk", "mision", "dador" }
	local function valido(m)
		local n = string.lower(m.Name)
		for _, w in ipairs(excluir) do
			if string.find(n, w, 1, true) then return false end
		end
		for _, o in ipairs(CARPETAS_NPC) do
			local carpeta = WS:FindFirstChild(o)
			if carpeta and m:IsDescendantOf(carpeta) then return false end
		end
		return true
	end
	for _, root in ipairs(roots) do
		for _, m in ipairs(root:GetChildren()) do
			if m:IsA("Model") and not Players:GetPlayerFromCharacter(m) and valido(m) then
				local hum = m:FindFirstChildOfClass("Humanoid")
				local hrp = hum and hum.RootPart
				if hum and hrp and hum.Health > 0 then
					table.insert(out, { model = m, hum = hum, hrp = hrp, name = m.Name,
						nameN = normalizar(m.Name), level = nivelDeMob(m), boss = esJefe(m) })
				end
			end
		end
	end
	Scan.enemies = out
end

local function parseSpawn(nombre)
	local n = tostring(nombre)
	local lvl = tonumber(string.match(n, "[LlNn][vV]%.?%s*(%d+)"))
	if not lvl then lvl = tonumber(string.match(n, "(%d+)")) end
	local name = n:gsub("%[.-%]", ""):gsub("[LlNn][vV]%.?%s*%d+", ""):gsub("%s+", " ")
	name = name:gsub("^%s+", ""):gsub("%s+$", "")
	if name == "" then name = n end
	return name, lvl
end

local function refreshSpawns()
	local out = {}
	local wo = WS:FindFirstChild("_WorldOrigin")
	local folder = wo and wo:FindFirstChild("EnemySpawns")
	if not folder then folder = WS:FindFirstChild("EnemySpawns") end
	if folder then
		for _, o in ipairs(folder:GetChildren()) do
			local name, lvl = parseSpawn(o.Name)
			local part = o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart", true)
			if lvl and part then
				local esBoss = string.find(string.lower(o.Name), "boss", 1, true) ~= nil
				if esBoss then
					nombresJefe[name] = true
					nivelesJefe[name] = lvl
				end
				table.insert(out, {
					name = name, nameN = normalizar(name), level = lvl,
					pos = part.Position, boss = esBoss,
					key = string.format("%s|%d|%d,%d,%d", name, lvl,
						math.floor(part.Position.X), math.floor(part.Position.Y), math.floor(part.Position.Z)),
				})
			end
		end
	end
	Scan.spawns = out
end

local function zonaDeNivel(nivel)
	local grupos = {}
	for _, e in ipairs(Scan.enemies) do
		if not e.boss and e.level and e.level >= 1 and e.level <= nivel then
			local g = grupos[e.nameN]
			if not g then
				g = { name = e.name, nameN = e.nameN, level = e.level, pos = Vector3.zero, n = 0 }
				grupos[e.nameN] = g
			end
			g.pos = g.pos + e.hrp.Position
			g.n = g.n + 1
			if e.level > g.level then g.level = e.level end
		end
	end
	local mejor = nil
	for _, g in pairs(grupos) do
		g.pos = g.pos / math.max(1, g.n)
		if not mejor or g.level > mejor.level then mejor = g end
	end
	return mejor
end

local function mejorSpawnNivel(nivel)
	local mejor = nil
	for _, s in ipairs(Scan.spawns) do
		if not s.boss and s.level and s.level <= nivel and not islaMala(s.key) then
			if not mejor or s.level > mejor.level then mejor = s end
		end
	end
	return mejor
end

--// spawn del mob de la mision (por nombre, aunque no este cargado)
local function spawnDeMob(filtro)
	if filtro == nil or filtro == "" then return nil end
	local mejor = nil
	for _, s in ipairs(Scan.spawns) do
		if not s.boss and filtroOk(s.nameN, filtro) then
			if not mejor or (s.level or 0) > (mejor.level or 0) then
				mejor = s
			end
		end
	end
	return mejor
end

local function spawnCercaDeNPC(npcPos, nivel)
	if not npcPos then return nil end
	local mejor, mejorD = nil, math.huge
	for _, s in ipairs(Scan.spawns) do
		if not s.boss and s.level and s.level <= (nivel or 99999) then
			local d = (s.pos - npcPos).Magnitude
			if d < 900 and d < mejorD then
				mejor, mejorD = s, d
			end
		end
	end
	return mejor
end

local function posDeMob(filtro)
	local suma, n = Vector3.zero, 0
	for _, e in ipairs(Scan.enemies) do
		if e.hrp.Parent and e.hum.Health > 0 and filtroOk(e.nameN, filtro) then
			suma = suma + e.hrp.Position
			n = n + 1
		end
	end
	if n == 0 then return nil end
	return suma / n
end

--// ---------- cofres: registro ----------
local hecho = setmetatable({}, { __mode = "k" })
local hechoPos = {}
local HECHO_TTL = 600
local CHEST_WORDS = { "chest", "cofre" }
local NO_COFRE = { "crate", "barrel", "box", "debris", "plank", "spawn", "point", "marker", "trigger" }
local Cofres = { modelos = {}, ultimoCarpetas = 0, ultimoProfundo = 0, profundoActivo = false }

local function clavePos(pos)
	return string.format("%d,%d,%d", math.floor(pos.X / 3), math.floor(pos.Y / 3), math.floor(pos.Z / 3))
end

local function esNombreCofre(n)
	n = string.lower(tostring(n))
	for _, w in ipairs(NO_COFRE) do
		if string.find(n, w, 1, true) then return false end
	end
	for _, w in ipairs(CHEST_WORDS) do
		if string.find(n, w, 1, true) then return true end
	end
	return false
end

local function registrarCofre(o)
	if not o or not o.Parent or Cofres.modelos[o] then return end
	if o:IsA("Folder") or not (o:IsA("Model") or o:IsA("BasePart")) then return end
	if o:IsDescendantOf(LP) or not esNombreCofre(o.Name) then return end
	local part = o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart", true)
	if not part then return end
	Cofres.modelos[o] = {
		model = o, part = part, pos = part.Position,
		prompt = o:FindFirstChildWhichIsA("ProximityPrompt", true),
		click = o:FindFirstChildWhichIsA("ClickDetector", true),
	}
end

local function escanearCarpetasCofre()
	for _, nombre in ipairs({ "ChestModels", "Chests", "Cofres" }) do
		local f = WS:FindFirstChild(nombre)
		if f then
			for _, o in ipairs(f:GetChildren()) do registrarCofre(o) end
		end
	end
end

local function escanearCofresProfundo()
	local cola, cuenta = { WS }, 0
	while #cola > 0 do
		local nodo = table.remove(cola)
		for _, o in ipairs(nodo:GetChildren()) do
			cuenta = cuenta + 1
			if cuenta % 2000 == 0 then
				task.wait()
				if not running then return end
			end
			if (o:IsA("Model") or o:IsA("BasePart")) and esNombreCofre(o.Name) then
				registrarCofre(o)
			end
			if o:IsA("Folder") or o:IsA("Model") then table.insert(cola, o) end
		end
	end
end

local function marcarHecho(e)
	if not e then return end
	local ahora = os.clock()
	if e.model then hecho[e.model] = ahora end
	if e.part then hechoPos[clavePos(e.part.Position)] = ahora end
end

local function cofreHecho(e)
	if not e then return false end
	local ahora = os.clock()
	if e.model and hecho[e.model] and ahora - hecho[e.model] < HECHO_TTL then return true end
	if e.part then
		local t = hechoPos[clavePos(e.part.Position)]
		if t and ahora - t < HECHO_TTL then return true end
	end
	return false
end

--// ---------- frutas: registro ----------
local Frutas = { modelos = {}, ultimoCarpetas = 0, ultimoProfundo = 0, profundoActivo = false }
local frutaHecha = setmetatable({}, { __mode = "k" })
local FRUTA_TTL = 90
local FRUTA_BASURA = { "skin", "blox_fruits", "mesh", "model", "icon", "texture", "decal", "effect", "vfx", "gui" }

local function esNombreFruta(n)
	n = string.lower(tostring(n))
	for _, w in ipairs(FRUTA_BASURA) do
		if string.find(n, w, 1, true) then return false end
	end
	return string.find(n, "fruit", 1, true) ~= nil or string.find(n, "fruta", 1, true) ~= nil
end

local function terminaEnFruta(n)
	n = string.lower(tostring(n)):gsub("%s+$", "")
	return n:sub(-5) == "fruit" or n:sub(-5) == "fruta"
end

local function frutaParte(o)
	local h = o:FindFirstChild("Handle")
	if h and h:IsA("BasePart") then return h end
	if o:IsA("BasePart") then return o end
	return o:FindFirstChildWhichIsA("BasePart", true)
end

local function registrarFruta(o)
	if not o or not o.Parent or Frutas.modelos[o] then return end
	if not esNombreFruta(o.Name) then return end
	if o:IsA("Tool") then
	elseif o:IsA("Model") and o.Parent == WS and terminaEnFruta(o.Name) then
	else
		return
	end
	if o:FindFirstChildOfClass("Humanoid") or o:IsDescendantOf(LP) then return end
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl ~= LP and o:IsDescendantOf(pl) then return end
	end
	local part = frutaParte(o)
	if not part then return end
	Frutas.modelos[o] = { model = o, part = part, nombre = o.Name }
end

local function escanearFrutasCarpetas()
	for _, o in ipairs(WS:GetChildren()) do registrarFruta(o) end
	for _, n in ipairs({ "Fruits", "Frutas", "FruitModels", "DroppedFruits" }) do
		local f = WS:FindFirstChild(n)
		if f then
			for _, o in ipairs(f:GetChildren()) do registrarFruta(o) end
		end
	end
end

local function escanearFrutasProfundo()
	local cola, cuenta = { WS }, 0
	while #cola > 0 do
		local nodo = table.remove(cola)
		for _, o in ipairs(nodo:GetChildren()) do
			cuenta = cuenta + 1
			if cuenta % 2000 == 0 then
				task.wait()
				if not running then return end
			end
			if (o:IsA("Tool") or o:IsA("Model")) and esNombreFruta(o.Name) then
				registrarFruta(o)
			end
			if o:IsA("Folder") or o:IsA("Model") then table.insert(cola, o) end
		end
	end
end

local function frutaValida(e)
	if not e or not e.model or not e.model.Parent then return false end
	if not e.part or not e.part.Parent then return false end
	local t = frutaHecha[e.model]
	if t and os.clock() - t < FRUTA_TTL then return false end
	return true
end

local function refrescarListaFrutas()
	local out = {}
	for m, e in pairs(Frutas.modelos) do
		if m.Parent and e.part.Parent then
			table.insert(out, { model = m, part = e.part, pos = e.part.Position, name = e.nombre })
		else
			Frutas.modelos[m] = nil
		end
	end
	Scan.fruits = out
end

local function actualizarFrutas()
	local ahora = os.clock()
	if ahora - Frutas.ultimoCarpetas > 1 then
		Frutas.ultimoCarpetas = ahora
		pcall(escanearFrutasCarpetas)
	end
	if ahora - Frutas.ultimoProfundo > 20 and not Frutas.profundoActivo then
		Frutas.ultimoProfundo = ahora
		Frutas.profundoActivo = true
		task.spawn(function()
			pcall(escanearFrutasProfundo)
			Frutas.profundoActivo = false
		end)
	end
	refrescarListaFrutas()
end

local function refreshIslands()
	local out = {}
	local map = WS:FindFirstChild("Map")
	if map then
		for _, o in ipairs(map:GetChildren()) do
			local pos
			if o:IsA("BasePart") then
				pos = o.Position
			else
				local p = o:FindFirstChildWhichIsA("BasePart", true)
				if p then
					pos = p.Position
				else
					local ok, piv = pcall(function() return o:GetPivot().Position end)
					if ok then pos = piv end
				end
			end
			if pos then table.insert(out, { name = o.Name, pos = pos }) end
		end
	end
	Scan.islands = out
end

--// ---------- combate ----------
local Combat = { lastAtk = 0, lastSkill = 0, idx = 0, enRango = false, equipAt = 0, lastGolpe = 0 }
local regAtk, regHit, comboN = nil, nil, 0
do
	local Modules = RS:FindFirstChild("Modules")
	local Net = Modules and Modules:FindFirstChild("Net")
	regAtk = Net and Net:FindFirstChild("RE/RegisterAttack")
	regHit = Net and Net:FindFirstChild("RE/RegisterHit")
end

local function ensureWeapon()
	local c, _, hum = getChar()
	if not c or not hum then return end
	local cur = c:FindFirstChildOfClass("Tool")
	if cur then
		if not State.weapon then State.weapon = cur.Name end
		if cur.Name == State.weapon then return end
	end
	local bp = LP:FindFirstChild("Backpack")
	if not bp then return end
	local tool = State.weapon and bp:FindFirstChild(State.weapon)
	if not tool then
		for _, t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") then
				tool = t
				break
			end
		end
	end
	if tool then
		pcall(function() hum:EquipTool(tool) end)
		State.weapon = tool.Name
		Combat.equipAt = os.clock()
	end
end

local function golpe(parte)
	if not parte or not regAtk or not regHit then return false end
	if State.seguro then
		if os.clock() - Combat.lastGolpe < 0.34 then return false end
		Combat.lastGolpe = os.clock()
	end
	comboN = comboN % 4 + 1
	pcall(function() regAtk:FireServer((comboN == 4) and 0.9 or 0.4, comboN) end)
	pcall(function() regHit:FireServer(parte, {}, nil, "") end)
	return true
end

local function atacarZona(pos, radio, filtro)
	if not pos then return 0 end
	local n = 0
	for _, e in ipairs(Scan.enemies) do
		if e.hrp.Parent and e.hum.Health > 0 and filtroOk(e.nameN, filtro) then
			if (e.hrp.Position - pos).Magnitude <= radio then
				if golpe(e.model:FindFirstChild("Head") or e.hrp) then
					n = n + 1
					if n >= 8 then break end
				end
			end
		end
	end
	return n
end

local function buscarEnemigo(pos, radio, filtro)
	local mejor, mejorD = nil, radio or math.huge
	for _, e in ipairs(Scan.enemies) do
		if e.hrp.Parent and e.hum.Health > 0 and filtroOk(e.nameN, filtro) then
			local d = (e.hrp.Position - pos).Magnitude
			if d < mejorD then
				mejor, mejorD = e, d
			end
		end
	end
	return mejor
end

local function engage(e)
	local c, hrp, hum = getChar()
	if not hrp or not hum or not e or not e.hrp.Parent then return end
	ensureWeapon()

	local cabeza = e.model:FindFirstChild("Head")
	local base = (cabeza and cabeza:IsA("BasePart")) and cabeza.Position or e.hrp.Position
	local punto = base + Vector3.new(0, 3, 0)
	local plano = Vector3.new(base.X - hrp.Position.X, 0, base.Z - hrp.Position.Z)
	local distPlano = plano.Magnitude

	if distPlano > 80 then
		Combat.enRango = false
		goTo(Vector3.new(base.X, base.Y + 8, base.Z), true)
		return
	end

	goTo(punto, true)

	local d3 = (punto - hrp.Position).Magnitude
	Combat.enRango = d3 <= 16

	local dir = plano
	if dir.Magnitude > 0.1 then Fly.dir = dir.Unit end
end

--// ---------- bajas ----------
local Bajas = { n = 0, vistos = {} }

local function reiniciarBajas()
	Bajas.n = 0
	Bajas.vistos = {}
end

local function contarBajas(hrp, filtro)
	for _, e in ipairs(Scan.enemies) do
		if e.hrp.Parent and e.hum.Health > 0 and filtroOk(e.nameN, filtro) then
			if (e.hrp.Position - hrp.Position).Magnitude <= CONFIG.RadioAtaque + 14 then
				Bajas.vistos[e.model] = true
			end
		end
	end
	for model in pairs(Bajas.vistos) do
		local hum = model.Parent and model:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then
			Bajas.n = Bajas.n + 1
			Bajas.vistos[model] = nil
		end
	end
end

local QF = { fase = "elegir", spawn = nil, npc = nil, npcPos = nil, meta = 8, aceptada = false,
	t = 0, intentos = 0, sinAvance = 0, prevX = 0, mobFiltro = "", sinTracker = 0 }

--// ---------- farmeo ----------
local Farm = { spawn = nil, enemy = nil, arrived = nil, filtro = "", contar = false }

local function farmTick()
	local _, hrp = getChar()
	if not hrp then return end
	ensureWeapon()

	if Farm.contar then contarBajas(hrp, Farm.filtro) end

	if Farm.enemy and (not Farm.enemy.model.Parent or Farm.enemy.hum.Health <= 0) then
		Farm.enemy = nil
		Combat.enRango = false
	end

	local spawn = Farm.spawn
	if not spawn then
		status("Sin zona asignada")
		return
	end

	if not Farm.enemy then
		Farm.enemy = buscarEnemigo(hrp.Position, 600, Farm.filtro)
		if not Farm.enemy then
			Farm.enemy = buscarEnemigo(spawn.pos, 900, Farm.filtro)
		end
		if not Farm.enemy then
			Farm.enemy = buscarEnemigo(spawn.pos, 6000, Farm.filtro)
		end
	end

	if Farm.enemy then
		Farm.arrived = nil
		engage(Farm.enemy)
		status(string.format("%s · HP %d · %d/%d", Farm.enemy.name,
			math.floor(Farm.enemy.hum.Health), Bajas.n, QF.meta))
		return
	end

	Combat.enRango = false
	local dSpawn = (spawn.pos - hrp.Position).Magnitude
	if dSpawn < 140 then
		if not Farm.arrived then Farm.arrived = os.clock() end
		if os.clock() - Farm.arrived > 12 then
			Farm.arrived = nil
			status("Esperando " .. (QF.mobFiltro ~= "" and QF.mobFiltro or spawn.name))
			return
		end
		local g = groundAt(spawn.pos)
		local gy = (g and g.Y > 2) and g.Y or spawn.pos.Y
		goTo(Vector3.new(spawn.pos.X, gy + 6, spawn.pos.Z), true)
		status(string.format("Esperando %s · %d m", spawn.name, math.floor(dSpawn)))
	else
		Farm.arrived = nil
		local g = groundAt(spawn.pos)
		local gy = (g and g.Y > 2) and g.Y or spawn.pos.Y
		goTo(Vector3.new(spawn.pos.X, gy + 8, spawn.pos.Z), true)
		status(string.format("Yendo a %s · %d m", spawn.name, math.floor(dSpawn)))
	end
end

--// ---------- NPC ----------
local NPCs = { lista = {}, at = 0 }

local function puntajeNombreNPC(nombre)
	local n = string.lower(nombre)
	local pt = 0
	if string.find(n, "dador", 1, true) then pt = pt + 100 end
	if string.find(n, "quest giver", 1, true) then pt = pt + 100 end
	if string.find(n, "mision", 1, true) then pt = pt + 60 end
	if string.find(n, "quest", 1, true) then pt = pt + 60 end
	return pt
end

local function refrescarNPCs()
	local carpeta = WS:FindFirstChild("NPCs")
	if not carpeta then return end
	local out = {}
	local cola, pasos = { { carpeta, 0 } }, 0
	while #cola > 0 and pasos < 4000 do
		local nodo = table.remove(cola)
		local obj, prof = nodo[1], nodo[2]
		for _, o in ipairs(obj:GetChildren()) do
			pasos = pasos + 1
			local hum = o:FindFirstChildOfClass("Humanoid")
			if hum then
				local p = o:FindFirstChild("HumanoidRootPart") or hum.RootPart
				if p then
					local pts = puntajeNombreNPC(o.Name)
					if pts <= 0 then
						local tiene = o:FindFirstChildWhichIsA("ProximityPrompt", true)
							or o:FindFirstChildWhichIsA("ClickDetector", true)
						if tiene then pts = 25 end
					end
					if pts > 0 then
						out[#out + 1] = { model = o, pos = p.Position, pts = pts }
					end
				end
			end
			if prof < 4 and not o:IsA("BasePart") then
				table.insert(cola, { o, prof + 1 })
			end
		end
	end
	NPCs.lista = out
	NPCs.at = os.clock()
end

local function npcCerca(pos, radio)
	if os.clock() - NPCs.at > 5 then refrescarNPCs() end
	local mejor, mejorD, mejorPts = nil, math.huge, -1
	local r = radio or 800
	for _, q in ipairs(NPCs.lista) do
		if q.model.Parent then
			local d = (q.pos - pos).Magnitude
			if d <= r then
				if q.pts > mejorPts or (q.pts == mejorPts and d < mejorD) then
					mejor, mejorD, mejorPts = q, d, q.pts
				end
			end
		end
	end
	return mejor, mejorD
end

local function tocarNPC(q)
	local c, hrp = getChar()
	if not hrp or not q or not q.model or not q.model.Parent then return 0 end
	local n = 0
	for _, d in ipairs(q.model:GetDescendants()) do
		if d:IsA("BasePart") then
			if type(firetouchinterest) == "function" then
				pcall(function() firetouchinterest(hrp, d, 0) end)
				pcall(function() firetouchinterest(hrp, d, 1) end)
			end
			n = n + 1
		elseif d:IsA("ProximityPrompt") then
			pcall(function() fireproximityprompt(d) end)
		elseif d:IsA("ClickDetector") then
			if type(fireclickdetector) == "function" then
				pcall(function() fireclickdetector(d) end)
			end
		end
		if n > 40 then break end
	end
	return n
end

local function puntoJuntoANPC(npcPos, hrp)
	local plano = Vector3.new(hrp.Position.X - npcPos.X, 0, hrp.Position.Z - npcPos.Z)
	if plano.Magnitude < 1 then
		plano = Vector3.new(0, 0, 1)
	end
	local dir = plano.Unit
	return npcPos + dir * 6 + Vector3.new(0, 2, 0)
end

local function distanciaAlNPC(npcPos, hrp)
	local plano = Vector3.new(hrp.Position.X - npcPos.X, 0, hrp.Position.Z - npcPos.Z)
	return plano.Magnitude
end

--// ---------- tracker ----------
local PanelQ = { at = 0, x = 0, y = 0, vis = false, texto = "", mob = "" }

local function nombreMobTexto(texto)
	if not texto or texto == "" then return "" end
	local nombre = string.match(texto, "%d+%s+([^%(%)]+)%s*%(")
	if not nombre then return "" end
	nombre = nombre:gsub("^%s+", ""):gsub("%s+$", "")
	nombre = nombre:gsub("^a%s+", ""):gsub("^los%s+", ""):gsub("^las%s+", "")
		:gsub("^el%s+", ""):gsub("^la%s+", "")
	if #nombre >= 3 then return nombre end
	return ""
end

local function mobDelTracker(texto)
	local n = nombreMobTexto(texto)
	if n == "" then return "" end
	return normalizar(n)
end

local function mobEN(texto)
	local n = nombreMobTexto(texto)
	if n == "" then return nil end
	return traducirMob(n)
end

local function leerTracker(forzar)
	if not forzar and os.clock() - PanelQ.at < 0.3 then
		return PanelQ.x, PanelQ.y, PanelQ.vis, PanelQ.texto, PanelQ.mob
	end
	PanelQ.at = os.clock()

	local mejor, mejorPuntaje = nil, 0
	for _, d in ipairs(PG:GetDescendants()) do
		if d:IsA("TextLabel") and d.Visible and d.Text ~= "" then
			local x, y = string.match(d.Text, "%((%d+)%s*/%s*(%d+)%)")
			if x then
				local xi, yi = tonumber(x), tonumber(y)
				if yi and yi >= 1 and yi <= 60 then
					local bajo = string.lower(d.Text)
					local pt = 0
					if string.find(bajo, "derrota", 1, true) or string.find(bajo, "defeat", 1, true)
						or string.find(bajo, "mata", 1, true) or string.find(bajo, "elimina", 1, true) then
						pt = 10
					end
					if d.Name == "title_1" then pt = pt + 5 end
					if pt > mejorPuntaje then
						mejorPuntaje = pt
						mejor = { x = xi, y = yi, texto = d.Text }
					end
				end
			end
		end
	end

	if mejor then
		PanelQ.x, PanelQ.y, PanelQ.vis = mejor.x, mejor.y, true
		PanelQ.texto = mejor.texto
		PanelQ.mob = mobDelTracker(mejor.texto)
		return PanelQ.x, PanelQ.y, true, PanelQ.texto, PanelQ.mob
	end

	PanelQ.x, PanelQ.y, PanelQ.vis, PanelQ.texto, PanelQ.mob = 0, 0, false, "", ""
	return 0, 0, false, "", ""
end

local function esNuestroBoton(g)
	local p = g
	while p do
		if p.Name == "KAB_v88" then return true end
		p = p.Parent
	end
	return false
end

local function clicBoton(g)
	if not g then return false end
	local p = g.AbsolutePosition + g.AbsoluteSize * 0.5
	local ok = pcall(function()
		local VU = game:GetService("VirtualUser")
		VU:CaptureController()
		VU:ClickButton1(Vector2.new(p.X, p.Y))
	end)
	return ok
end

local function clicEnPantalla(mundo)
	local cam = WS.CurrentCamera
	if not cam or not mundo then return false end
	local sp, visible = cam:WorldToScreenPoint(mundo)
	if not visible then return false end
	local p = Vector2.new(sp.X, sp.Y)
	pcall(function()
		local VU = game:GetService("VirtualUser")
		VU:CaptureController()
		VU:ClickButton1(p)
	end)
	pcall(function()
		local VIM = game:GetService("VirtualInputManager")
		VIM:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 1)
		task.wait(0.05)
		VIM:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 1)
	end)
	return true
end

local function aceptarDialogo()
	for _, g in ipairs(PG:GetDescendants()) do
		if (g:IsA("TextButton") or g:IsA("ImageButton")) and g.Visible
			and g.AbsoluteSize.X > 4 and not esNuestroBoton(g) then
			local t = string.lower(tostring(g.Text or "") .. " " .. tostring(g.Name or ""))
			if string.find(t, "aceptar", 1, true) or string.find(t, "accept", 1, true)
				or string.find(t, "comenzar", 1, true) or string.find(t, "start", 1, true) then
				clicBoton(g)
				return true
			end
		end
	end
	return false
end

--// ---------- Sea ----------
local SEA, seaAt = 0, 0
local function seaActual()
	if SEA ~= 0 and os.clock() - seaAt < 5 then return SEA end
	seaAt = os.clock()
	local id = game.PlaceId
	local s = 0
	if id == 2753915549 then s = 1
	elseif id == 4442272183 then s = 2
	elseif id == 7449423635 then s = 3
	elseif #Scan.spawns > 0 then
		local maxLv = 0
		for _, sp in ipairs(Scan.spawns) do
			if not sp.boss and sp.level > maxLv then maxLv = sp.level end
		end
		if maxLv >= 1500 then s = 3
		elseif maxLv >= 700 then s = 2
		elseif maxLv > 0 then s = 1 end
	end
	if s ~= 0 then SEA = s end
	return SEA
end

local function zonaSiguiente(nivel)
	local mejor = nil
	for _, e in ipairs(Scan.enemies) do
		if not e.boss and e.level and e.level > nivel then
			if not mejor or e.level < mejor.level then
				mejor = { name = e.name, level = e.level }
			end
		end
	end
	return mejor
end

local function qElegir()
	local nivel = playerLevel()

	local sp = mejorSpawnNivel(nivel)
	if not sp then
		IslasMalas = {}
		sp = mejorSpawnNivel(nivel)
	end
	if not sp then
		local zona = zonaDeNivel(nivel)
		if zona then
			sp = { name = zona.name, nameN = zona.nameN, level = zona.level,
				pos = zona.pos, boss = false, key = "ZONA|" .. zona.nameN }
		end
	end
	if not sp then
		if #Scan.islands > 0 then
			local isl = Scan.islands[math.random(1, #Scan.islands)]
			goTo(Vector3.new(isl.pos.X, isl.pos.Y + 40, isl.pos.Z))
		end
		return false
	end

	QF.spawn = sp
	Farm.spawn = sp
	Farm.enemy = nil
	Farm.arrived = nil
	reiniciarBajas()
	QF.meta = 8
	QF.aceptada = false
	QF.mobFiltro = ""
	QF.intentos = 0
	QF.t = os.clock()
	QF.prevX = 0
	QF.sinAvance = os.clock()
	QF.sinTracker = os.clock()
	QF.npc = nil
	QF.npcPos = nil
	QF.fase = "viajar"
	return true
end

local function questTick()
	local _, hrp = getChar()
	if not hrp then return end
	if not Fly.on then startFly() end
	local ahora = os.clock()

	if QF.fase == "elegir" then
		if not qElegir() then status("Buscando zona de tu nivel · explorando") end
		return
	end

	if QF.fase == "viajar" then
		local d = (QF.spawn.pos - hrp.Position).Magnitude
		if d > 160 then
			goToGround(QF.spawn.pos)
			status(string.format("Viajando a %s [%d] · %d m",
				QF.spawn.name, QF.spawn.level or 0, math.floor(d)))
			return
		end
		QF.fase = "buscarNPC"
		QF.t = ahora
		return
	end

	if QF.fase == "buscarNPC" then
		local q = npcCerca(QF.spawn.pos, 1200)
		if q then
			QF.npc = q
			QF.npcPos = q.pos
			QF.fase = "irnpc"
			status(string.format("Dador: %s", q.model.Name))
			return
		end
		if ahora - QF.t > 20 then
			IslasMalas[QF.spawn.key] = os.clock()
			QF.fase = "elegir"
			QF.npc = nil
			QF.npcPos = nil
			status("Sin dador aquí · otra isla")
		else
			status(string.format("Buscando dador · %d m",
				math.floor((QF.spawn.pos - hrp.Position).Magnitude)))
		end
		return
	end

	if QF.fase == "irnpc" then
		if not QF.npcPos or not QF.npc or not QF.npc.model.Parent then
			QF.fase = "buscarNPC"
			QF.t = ahora
			return
		end
		local d = distanciaAlNPC(QF.npcPos, hrp)
		if d > 7 then
			goTo(puntoJuntoANPC(QF.npcPos, hrp), true)
			status(string.format("Al dador · %d m", math.floor(d)))
			return
		end
		QF.fase = "pedir"
		QF.t = 0
		return
	end

	if QF.fase == "pedir" then
		if ahora - QF.t < 2.5 then return end
		QF.t = ahora
		local bx, by, bvis, btxt = leerTracker(true)

		local _, hrp2 = getChar()
		if hrp2 and QF.npcPos and not State.seguro then
			hrp2.CFrame = CFrame.new(QF.npcPos + Vector3.new(0, 3, 0))
			Fly.pos = hrp2.Position
			Fly.vel = Vector3.zero
			task.wait(0.15)
		end

		tocarNPC(QF.npc)
		task.wait(0.25)

		local cabeza = QF.npc and QF.npc.model and QF.npc.model:FindFirstChild("Head")
		local punto = (cabeza and cabeza.Position) or QF.npcPos
		if punto then
			clicEnPantalla(punto + Vector3.new(0, 1, 0))
		end

		task.wait(0.6)
		local abierto = aceptarDialogo()
		if not abierto then
			if punto then clicEnPantalla(punto + Vector3.new(0, 1, 0)) end
			task.wait(0.6)
			abierto = aceptarDialogo()
		end
		task.wait(0.4)
		if not abierto then aceptarDialogo() end
		task.wait(0.5)

		local ax, ay, avis, atxt, amob = leerTracker(true)

		if avis and ay > 0 then
			local en = mobEN(atxt)
			local filtro = en and normalizar(en) or amob
			local sp = spawnDeMob(filtro)
			if not sp then
				sp = spawnCercaDeNPC(QF.npcPos, playerLevel())
				if sp then filtro = sp.nameN end
			end
			QF.meta = ay
			QF.aceptada = true
			QF.mobFiltro = filtro
			local p = filtro ~= "" and posDeMob(filtro) or nil
			if not p and sp then p = sp.pos end
			if p then
				QF.spawn = { name = (sp and sp.name) or en or amob, nameN = filtro,
					level = (sp and sp.level) or playerLevel(), pos = p,
					boss = false, key = "MISION|" .. filtro }
			end
			Farm.spawn = QF.spawn
			reiniciarBajas()
			Bajas.n = ax
			QF.prevX = ax
			QF.sinAvance = ahora
			QF.sinTracker = ahora
			QF.fase = "matar"
			Farm.filtro = filtro
			Farm.contar = true
			status(string.format("Misión: %d/%d %s", ax, ay, filtro ~= "" and filtro or "?"))
			return
		elseif bvis and not avis then
			QF.fase = "elegir"
			Farm.contar = false
			Combat.enRango = false
			status("Misión entregada · nueva vuelta")
			return
		end

		QF.intentos = QF.intentos + 1
		if QF.intentos >= 12 then
			IslasMalas[QF.spawn.key] = os.clock()
			QF.fase = "elegir"
			QF.npc = nil
			QF.npcPos = nil
			status("El dador no dio misión · otra isla")
		else
			status(string.format("Pidiendo misión (%d/12)", QF.intentos))
		end
		return
	end

	if QF.fase == "matar" then
		if not QF.aceptada then
			QF.fase = "elegir"
			Farm.contar = false
			Combat.enRango = false
			return
		end

		local x, y, vis, txt, mob = leerTracker()
		if vis then
			QF.sinTracker = ahora
			QF.meta = y
			if mob ~= "" then
				local en = mobEN(txt)
				QF.mobFiltro = en and normalizar(en) or mob
			end
			if x > Bajas.n then Bajas.n = x end
			if x > QF.prevX then
				QF.prevX = x
				QF.sinAvance = ahora
			end
			if y > 0 and x >= y then
				QF.fase = "cobrar"
				QF.t = 0
				Farm.contar = false
				Combat.enRango = false
				status("Misión completa · volviendo al dador")
				return
			end
		elseif ahora - QF.sinTracker > 25 then
			QF.fase = "elegir"
			Farm.contar = false
			Combat.enRango = false
			status("La misión desapareció · nueva vuelta")
			return
		end

		if ahora - QF.sinAvance > 240 then
			QF.sinAvance = ahora
			local en = mobEN(txt)
			if en then QF.mobFiltro = normalizar(en) end
			local sp = spawnDeMob(QF.mobFiltro)
			if sp and QF.spawn then
				QF.spawn.pos = sp.pos
				Farm.spawn = QF.spawn
			end
			status("Sin avance · reubicando " .. (QF.mobFiltro ~= "" and QF.mobFiltro or "objetivo"))
			return
		end

		local p = posDeMob(QF.mobFiltro)
		if p and QF.spawn and (p - QF.spawn.pos).Magnitude > 120 then
			QF.spawn.pos = p
			Farm.spawn = QF.spawn
		end

		Farm.spawn = QF.spawn
		Farm.filtro = QF.mobFiltro
		Farm.contar = true
		farmTick()
		return
	end

	if QF.fase == "cobrar" then
		if not QF.npcPos or not QF.npc or not QF.npc.model.Parent then
			QF.fase = "buscarNPC"
			QF.t = ahora
			return
		end
		local d = distanciaAlNPC(QF.npcPos, hrp)
		if d > 7 then
			goTo(puntoJuntoANPC(QF.npcPos, hrp), true)
			status(string.format("Cobrando · %d m", math.floor(d)))
			return
		end
		if ahora - QF.t >= 2.5 then
			QF.t = ahora
			tocarNPC(QF.npc)
			task.wait(0.4)
			aceptarDialogo()
			task.wait(0.3)
			local _, _, vis2 = leerTracker(true)
			if not vis2 then
				QF.fase = "elegir"
				status("Recompensa cobrada · nueva misión")
			end
		end
		return
	end
end

--// ---------- cofres: tick ----------
local Cofre = { objetivo = nil, intentos = 0, lock = 0, mejorD = math.huge, patrulla = nil, patrullaAt = 0 }
local Islas = { visitadas = {} }

local function cofreValido(e)
	if not e or not e.model or not e.model.Parent then return false end
	if not e.part or not e.part.Parent then return false end
	return not cofreHecho(e)
end

local function mejorCofre(hrp)
	local mejor, mejorD = nil, math.huge
	for model, e in pairs(Cofres.modelos) do
		if not model.Parent then
			Cofres.modelos[model] = nil
		elseif cofreValido(e) then
			e.pos = e.part.Position
			local d = (e.pos - hrp.Position).Magnitude
			if d < mejorD then
				mejor, mejorD = e, d
			end
		end
	end
	return mejor
end

local function abrirCofre(e)
	local c, hrp = getChar()
	if not hrp then return end
	local prompt = e.prompt or e.model:FindFirstChildWhichIsA("ProximityPrompt", true)
	local click = e.click or e.model:FindFirstChildWhichIsA("ClickDetector", true)

	if prompt then
		pcall(function() fireproximityprompt(prompt) end)
		pcall(function() prompt:InputHoldBegin() end)
		local espera = 0.2
		if prompt.HoldDuration and prompt.HoldDuration > 0 then
			espera = prompt.HoldDuration + 0.1
		end
		task.delay(espera, function()
			pcall(function() prompt:InputHoldEnd() end)
		end)
	end

	if click and type(fireclickdetector) == "function" then
		pcall(function() fireclickdetector(click) end)
	end

	if type(firetouchinterest) == "function" then
		local partes = { e.part }
		for _, p in ipairs(e.model:GetDescendants()) do
			if p:IsA("BasePart") and p ~= e.part then
				table.insert(partes, p)
				if #partes >= 8 then break end
			end
		end
		for _, p in ipairs(partes) do
			pcall(function() firetouchinterest(hrp, p, 0) end)
			pcall(function() firetouchinterest(p, hrp, 0) end)
			task.wait(0.02)
			pcall(function() firetouchinterest(hrp, p, 1) end)
			pcall(function() firetouchinterest(p, hrp, 1) end)
		end
	end
	return prompt
end

local function islaSiguienteCofre(hrp)
	if #Scan.islands == 0 then return nil end
	local ahora = os.clock()
	local mejor, mejorD = nil, math.huge
	for _, isl in ipairs(Scan.islands) do
		local v = Islas.visitadas[isl.name]
		if not v or ahora - v > 240 then
			local d = (isl.pos - hrp.Position).Magnitude
			if d < mejorD then
				mejor, mejorD = isl, d
			end
		end
	end
	return mejor
end

local function elegirPatrulla(hrp)
	local isl = islaSiguienteCofre(hrp)
	if isl then
		Islas.visitadas[isl.name] = os.clock()
		local g = groundAt(isl.pos)
		local y = isl.pos.Y
		if g and g.Y > 2 then y = g.Y end
		return Vector3.new(isl.pos.X, y + 110, isl.pos.Z)
	end
	local a = math.random() * math.pi * 2
	return hrp.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * math.random(400, 900) + Vector3.new(0, 80, 0)
end

local function chestTick()
	local _, hrp = getChar()
	if not hrp then return end
	if not Fly.on then startFly() end

	local ahora = os.clock()

	if ahora - Cofres.ultimoCarpetas > 1.5 then
		Cofres.ultimoCarpetas = ahora
		pcall(escanearCarpetasCofre)
	end

	if ahora - Cofres.ultimoProfundo > 25 and not Cofres.profundoActivo then
		Cofres.ultimoProfundo = ahora
		Cofres.profundoActivo = true
		task.spawn(function()
			pcall(escanearCofresProfundo)
			Cofres.profundoActivo = false
		end)
	end

	if Cofre.objetivo then
		if not cofreValido(Cofre.objetivo) then
			Cofre.objetivo = nil
			Cofre.intentos = 0
		else
			local dNow = (Cofre.objetivo.part.Position - hrp.Position).Magnitude
			if dNow < Cofre.mejorD - 4 then
				Cofre.mejorD = dNow
				Cofre.lock = ahora
			end
			if ahora - Cofre.lock > 20 then
				marcarHecho(Cofre.objetivo)
				Cofre.objetivo = nil
				Cofre.intentos = 0
				status("Cofre inalcanzable · siguiente")
				return
			end
		end
	end

	if not Cofre.objetivo then
		local e = mejorCofre(hrp)
		if e then
			Cofre.objetivo = e
			Cofre.intentos = 0
			Cofre.mejorD = math.huge
			Cofre.lock = ahora
			Cofre.patrulla = nil
		else
			if not Cofre.patrulla
				or ahora - Cofre.patrullaAt > 20
				or (hrp.Position - Cofre.patrulla).Magnitude < 40 then
				Cofre.patrulla = elegirPatrulla(hrp)
				Cofre.patrullaAt = ahora
			end
			goTo(Cofre.patrulla)
			status("Sin cofres pendientes · explorando")
			return
		end
	end

	local e = Cofre.objetivo
	local pos = e.part.Position
	local d3 = (pos - hrp.Position).Magnitude

	if d3 > 200 then
		goTo(pos + Vector3.new(0, 60, 0))
		status(string.format("%s · lejos %d m", e.model.Name, math.floor(d3)))
		return
	end

	if d3 > 5 then
		goTo(pos + Vector3.new(0, 2, 0))
		status(string.format("%s · %d m", e.model.Name, math.floor(d3)))
		return
	end

	Cofre.intentos = Cofre.intentos + 1
	local prompt = abrirCofre(e)
	status(string.format("Abriendo %s · intento %d", e.model.Name, Cofre.intentos))
	task.wait(0.4)

	local abierto = (not e.model.Parent) or (prompt and prompt.Enabled == false)

	if not abierto and Cofre.intentos <= 2 and not State.seguro then
		local c2, hrp2 = getChar()
		if hrp2 then
			hrp2.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0))
			Fly.pos = hrp2.Position
			Fly.vel = Vector3.zero
		end
		task.wait(0.12)
		prompt = abrirCofre(e)
		task.wait(0.4)
		if not e.model.Parent then abierto = true end
		if prompt and prompt.Enabled == false then abierto = true end
	end

	if abierto or Cofre.intentos >= 2 then
		marcarHecho(e)
		Cofre.objetivo = nil
		Cofre.intentos = 0
		if not abierto then
			status("Sin respuesta: " .. e.model.Name .. " · siguiente")
		end
	end
end

--// ---------- frutas: tick ----------
local Fruta = { objetivo = nil, intentos = 0, lock = 0, mejorD = math.huge, patrulla = nil, patrullaAt = 0 }

local function mejorFruta(hrp)
	local mejor, mejorD = nil, math.huge
	for model, e in pairs(Frutas.modelos) do
		if not model.Parent then
			Frutas.modelos[model] = nil
		elseif frutaValida(e) then
			local d = (e.part.Position - hrp.Position).Magnitude
			if d < mejorD then
				mejor, mejorD = e, d
			end
		end
	end
	return mejor
end

local function recogerFruta(e)
	local _, hrp = getChar()
	if not hrp then return end
	local prompt = e.model:FindFirstChildWhichIsA("ProximityPrompt", true)
	if prompt then
		pcall(function() fireproximityprompt(prompt) end)
	end
	if type(firetouchinterest) == "function" then
		local partes = { e.part }
		for _, p in ipairs(e.model:GetDescendants()) do
			if p:IsA("BasePart") and p ~= e.part then
				table.insert(partes, p)
				if #partes >= 6 then break end
			end
		end
		for _, p in ipairs(partes) do
			pcall(function() firetouchinterest(hrp, p, 0) end)
			pcall(function() firetouchinterest(p, hrp, 0) end)
			task.wait(0.02)
			pcall(function() firetouchinterest(hrp, p, 1) end)
			pcall(function() firetouchinterest(p, hrp, 1) end)
		end
	end
end

local function frutaTick()
	local _, hrp = getChar()
	if not hrp then return end
	if not Fly.on then startFly() end
	local ahora = os.clock()

	if Fruta.objetivo and not frutaValida(Fruta.objetivo) then
		Fruta.objetivo = nil
		Fruta.intentos = 0
	end

	if Fruta.objetivo then
		local dNow = (Fruta.objetivo.part.Position - hrp.Position).Magnitude
		if dNow < Fruta.mejorD - 4 then
			Fruta.mejorD = dNow
			Fruta.lock = ahora
		end
		if ahora - Fruta.lock > 20 then
			frutaHecha[Fruta.objetivo.model] = ahora
			Fruta.objetivo = nil
			Fruta.intentos = 0
			status("Fruta inalcanzable · siguiente")
			return
		end
	end

	if not Fruta.objetivo then
		local e = mejorFruta(hrp)
		if e then
			Fruta.objetivo = e
			Fruta.intentos = 0
			Fruta.mejorD = math.huge
			Fruta.lock = ahora
			Fruta.patrulla = nil
		else
			if not Fruta.patrulla
				or ahora - Fruta.patrullaAt > 20
				or (hrp.Position - Fruta.patrulla).Magnitude < 40 then
				Fruta.patrulla = elegirPatrulla(hrp)
				Fruta.patrullaAt = ahora
			end
			goTo(Fruta.patrulla)
			status("Sin frutas a la vista · explorando")
			return
		end
	end

	local e = Fruta.objetivo
	local pos = e.part.Position
	local d3 = (pos - hrp.Position).Magnitude

	if d3 > 200 then
		goTo(pos + Vector3.new(0, 60, 0))
		status(string.format("%s · lejos %d m", e.nombre, math.floor(d3)))
		return
	end
	if d3 > 5 then
		goTo(pos + Vector3.new(0, 2, 0))
		status(string.format("%s · %d m", e.nombre, math.floor(d3)))
		return
	end

	Fruta.intentos = Fruta.intentos + 1
	recogerFruta(e)
	status(string.format("Recogiendo %s · intento %d", e.nombre, Fruta.intentos))
	task.wait(0.35)

	local recogida = not e.model.Parent
	if not recogida and Fruta.intentos <= 2 then
		local c2, hrp2 = getChar()
		if hrp2 then
			hrp2.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0))
			Fly.pos = hrp2.Position
			Fly.vel = Vector3.zero
		end
		task.wait(0.12)
		recogerFruta(e)
		task.wait(0.35)
		if not e.model.Parent then recogida = true end
	end

	if recogida then
		frutaHecha[e.model] = os.clock()
		Fruta.objetivo = nil
		Fruta.intentos = 0
		status("Fruta recogida: " .. e.nombre)
	elseif Fruta.intentos >= 2 then
		frutaHecha[e.model] = os.clock()
		Fruta.objetivo = nil
		Fruta.intentos = 0
		status("No se pudo recoger: " .. e.nombre)
	end
end

--// ---------- raid ----------
local Raid = { zona = nil, zonaAt = 0, enemy = nil, buscarAt = 0, centro = nil, nucleo = "-" }

local RAID_PISTAS = {
	{ "factory", 6 }, { "fabrica", 6 }, { "fábrica", 6 }, { "manufactura", 6 },
	{ "warehouse", 5 }, { "almacen", 5 }, { "almacén", 5 }, { "bodega", 5 },
	{ "raid", 4 }, { "hangar", 4 }, { "depot", 4 }, { "deposito", 4 },
	{ "cafe", 2 }, { "café", 2 }, { "cafeteria", 2 },
}

local NO_RAID = { "npc", "quest", "giver", "vendor", "shop", "merchant", "dialog", "talk", "dador", "mision" }

local function puntosZonaRaid(nombre)
	local n = string.lower(tostring(nombre))
	local pt = 0
	for _, p in ipairs(RAID_PISTAS) do
		if string.find(n, p[1], 1, true) and p[2] > pt then pt = p[2] end
	end
	return pt
end

local function cajaDe(o)
	if not o then return nil, 0 end
	if o:IsA("BasePart") then return o.Position, o.Size.Magnitude end
	if o:IsA("Model") then
		local ok, cf, size = pcall(function()
			local c, s = o:GetBoundingBox()
			return c, s
		end)
		if ok and cf then return cf.Position, size and size.Magnitude or 0 end
	end
	return nil, 0
end

local function posDeInstancia(o)
	if not o then return nil end
	local pos = cajaDe(o)
	if pos then return pos end
	local p = o:FindFirstChildWhichIsA("BasePart", true)
	if p then return p.Position end
	local ok, piv = pcall(function() return o:GetPivot().Position end)
	if ok and piv and piv.Magnitude > 50 then return piv end
	return nil
end

local function buscarNucleo(cont)
	if not cont then return nil end
	local mejor, mejorPt = nil, 0
	local cola, pasos = { cont }, 0
	while #cola > 0 and pasos < 6000 do
		local nodo = table.remove(cola)
		for _, o in ipairs(nodo:GetChildren()) do
			pasos = pasos + 1
			local n = string.lower(tostring(o.Name))
			local pt = 0
			if string.find(n, "nucleo", 1, true) or string.find(n, "núcleo", 1, true) then pt = 8
			elseif string.find(n, "core", 1, true) then pt = 8
			elseif string.find(n, "spawn", 1, true) then pt = 5
			elseif string.find(n, "boss", 1, true) then pt = 5
			elseif string.find(n, "centro", 1, true) or string.find(n, "center", 1, true) then pt = 4
			elseif string.find(n, "altar", 1, true) or string.find(n, "portal", 1, true) then pt = 4
			end
			if pt > mejorPt then
				local pos = posDeInstancia(o)
				if pos and pos.Y > -100 then
					mejor = { name = o.Name, pos = pos, pt = pt }
					mejorPt = pt
				end
			end
			if o:IsA("Model") or o:IsA("Folder") or o:IsA("Configuration") then
				table.insert(cola, o)
			end
		end
	end
	return mejor
end

local function buscarZonaRaid()
	local mejor, mejorPt, mejorTam = nil, 0, math.huge
	local function probar(o)
		local pt = puntosZonaRaid(o.Name)
		if pt <= 0 or pt < mejorPt then return end
		local pos, tam = cajaDe(o)
		if not pos then
			pos = posDeInstancia(o)
			tam = math.huge
		end
		if not pos or pos.Y < -100 or pos.Magnitude < 50 then return end
		if pt > mejorPt or tam < mejorTam then
			mejor = { name = o.Name, pos = pos, pt = pt, obj = o }
			mejorPt = pt
			mejorTam = tam
		end
	end
	local map = WS:FindFirstChild("Map")
	if map then
		for _, o in ipairs(map:GetChildren()) do
			probar(o)
			for _, h in ipairs(o:GetChildren()) do probar(h) end
		end
	end
	for _, o in ipairs(WS:GetChildren()) do probar(o) end
	return mejor
end

local function esNPCDeRaid(o)
	local p, v = o, 0
	while p and p ~= WS and v < 8 do
		local n = string.lower(tostring(p.Name))
		if n == "npcs" or n == "npc" then return true end
		p = p.Parent
		v = v + 1
	end
	local n = string.lower(tostring(o.Name))
	for _, w in ipairs(NO_RAID) do
		if string.find(n, w, 1, true) then return true end
	end
	return false
end

local function enemigoEnRadio(pos, radio, contenedor)
	local mejor, mejorD = nil, radio
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	if LP.Character then params.FilterDescendantsInstances = { LP.Character } end
	local ok, partes = pcall(function() return WS:GetPartBoundsInRadius(pos, radio, params) end)
	if ok and partes then
		local vistos = {}
		for _, p in ipairs(partes) do
			local m = p:FindFirstAncestorOfClass("Model")
			if m and not vistos[m] and not Players:GetPlayerFromCharacter(m)
				and not esNPCDeRaid(m) then
				vistos[m] = true
				local hum = m:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					local dentro = (contenedor ~= nil) and m:IsDescendantOf(contenedor)
					local esBoss = dentro or (hum.MaxHealth or 0) >= 3000
						or m:GetAttribute("IsBoss") or m:GetAttribute("RaidBoss")
						or string.find(string.lower(m.Name), "boss", 1, true) ~= nil
					if esBoss then
						local hrp = hum.RootPart or m:FindFirstChild("HumanoidRootPart")
						if hrp then
							local d = (hrp.Position - pos).Magnitude
							if d < mejorD then
								mejor = { model = m, hum = hum, hrp = hrp, name = m.Name,
									boss = true, level = nivelDeMob(m) }
								mejorD = d
							end
						end
					end
				end
			end
		end
	end
	return mejor, mejorD
end

local function raidTick()
	local _, hrp = getChar()
	if not hrp then return end
	if not Fly.on then startFly() end
	ensureWeapon()
	local ahora = os.clock()

	if not Raid.zona or ahora - Raid.zonaAt > 12 then
		Raid.zonaAt = ahora
		local z = buscarZonaRaid()
		if z then
			Raid.zona = z
			local nu = buscarNucleo(z.obj)
			if nu then
				Raid.centro = nu.pos
				Raid.nucleo = nu.name
			else
				Raid.centro = z.pos
				Raid.nucleo = z.name
			end
		end
	end

	if not Raid.zona or not Raid.centro then
		Combat.enRango = false
		status("Auto raid · no encuentro la fábrica")
		return
	end

	if Raid.enemy and (not Raid.enemy.model.Parent or Raid.enemy.hum.Health <= 0) then
		Raid.enemy = nil
		Combat.enRango = false
	end

	if ahora - Raid.buscarAt > 1 then
		Raid.buscarAt = ahora
		local e = enemigoEnRadio(Raid.centro, 220, Raid.zona.obj)
		if e then Raid.enemy = e end
	end

	local e = Raid.enemy
	if e then
		local tp = e.hrp.Position
		local punto = Vector3.new(tp.X, tp.Y + RAID_ALTURA_BOSS, tp.Z)
		local d3 = (punto - hrp.Position).Magnitude
		if d3 > 14 then
			Combat.enRango = false
			if d3 > 150 then
				goTo(Vector3.new(tp.X, tp.Y + RAID_ALTURA_NUCLEO, tp.Z), true)
			else
				goTo(punto, true)
			end
		else
			goTo(punto, true)
			Combat.enRango = true
		end
		local dir = Vector3.new(tp.X - hrp.Position.X, 0, tp.Z - hrp.Position.Z)
		if dir.Magnitude > 0.1 then Fly.dir = dir.Unit end
		status(string.format("RAID · %s · HP %d · %d m", e.name,
			math.floor(e.hum.Health), math.floor(d3)))
		return
	end

	Combat.enRango = false
	local punto = Raid.centro + Vector3.new(0, RAID_ALTURA_NUCLEO, 0)
	local d = (punto - hrp.Position).Magnitude
	goTo(punto, true)
	if d > 25 then
		status(string.format("Al núcleo · %s · %d m", Raid.nucleo, math.floor(d)))
	else
		status("Sobre el núcleo · esperando al jefe")
	end
end

--// ---------- eventos marinos ----------
local Eventos = { objetivo = nil, buscarAt = 0, golpeAt = 0, nombre = "-",
	patrulla = nil, patrullaAt = 0, profundoAt = 0, escaneando = false, cache = {} }

local EVENTOS_PISTAS = {
	"leviathan", "leviatán", "leviatan",
	"shark", "tiburon", "tiburón",
	"terror",
	"seabeast", "sea beast", "seamonster", "sea monster",
	"beast", "monster", "monstruo", "kraken",
	"rumbling", "waterspout", "whirlpool",
}

local function esNombreEvento(n)
	local s = string.lower(tostring(n))
	for _, w in ipairs(EVENTOS_PISTAS) do
		if string.find(s, w, 1, true) then return true end
	end
	return false
end

local function parteDeEvento(m)
	if not m then return nil end
	if m:IsA("BasePart") then return m end
	local hum = m:FindFirstChildOfClass("Humanoid")
	if hum and hum.RootPart then return hum.RootPart end
	if m.PrimaryPart then return m.PrimaryPart end
	return m:FindFirstChildWhichIsA("BasePart", true)
end

local function escanearEventosProfundo()
	local out, cola, cuenta = {}, { { WS, 0 } }, 0
	while #cola > 0 and cuenta < 5000 do
		local nodo = table.remove(cola)
		local obj, prof = nodo[1], nodo[2]
		for _, m in ipairs(obj:GetChildren()) do
			cuenta = cuenta + 1
			if cuenta % 800 == 0 then
				task.wait()
				if not running then return end
			end
			if (m:IsA("Model") or m:IsA("BasePart")) and esNombreEvento(m.Name)
				and not m:IsDescendantOf(LP) and not Players:GetPlayerFromCharacter(m) then
				local part = parteDeEvento(m)
				if part and part.Position.Y > -100 then
					local hum = m:FindFirstChildOfClass("Humanoid")
					table.insert(out, { model = m, part = part, hum = hum, name = m.Name,
						hp = hum and hum.Health or nil })
				end
			end
			if prof < 4 and not m:IsA("BasePart") then
				table.insert(cola, { m, prof + 1 })
			end
		end
	end
	Eventos.cache = out
end

local function buscarEventoMarino(hrp)
	local mejor, mejorD = nil, math.huge

	local function probar(m)
		if not m or not m.Parent then return end
		if not (m:IsA("Model") or m:IsA("BasePart")) then return end
		if not esNombreEvento(m.Name) then return end
		if m:IsDescendantOf(LP) then return end
		if Players:GetPlayerFromCharacter(m) then return end
		local part = parteDeEvento(m)
		if not part or part.Position.Y < -100 then return end
		local d = (part.Position - hrp.Position).Magnitude
		if d < mejorD then
			local hum = m:FindFirstChildOfClass("Humanoid")
			mejor = { model = m, part = part, hum = hum, name = m.Name,
				hp = hum and hum.Health or nil }
			mejorD = d
		end
	end

	for _, e in ipairs(Scan.enemies) do
		if e.hrp.Parent and e.hum.Health > 0 and esNombreEvento(e.name) then
			local d = (e.hrp.Position - hrp.Position).Magnitude
			if d < mejorD then
				mejor = { model = e.model, part = e.hrp, hum = e.hum, name = e.name,
					hp = e.hum.Health }
				mejorD = d
			end
		end
	end

	local contenedores = { WS }
	for _, n in ipairs({ "Enemies", "Enemigos", "Map", "_WorldOrigin", "SeaEvents", "Events", "Eventos" }) do
		local f = WS:FindFirstChild(n)
		if f then table.insert(contenedores, f) end
	end
	for _, cont in ipairs(contenedores) do
		for _, m in ipairs(cont:GetChildren()) do probar(m) end
	end

	for _, e in ipairs(Eventos.cache) do
		if e.model.Parent and e.part.Parent and (not e.hum or e.hum.Health > 0) then
			local d = (e.part.Position - hrp.Position).Magnitude
			if d < mejorD then
				mejor = e
				mejorD = d
			end
		end
	end

	return mejor, mejorD
end

local function eventoTick()
	local _, hrp = getChar()
	if not hrp then return end
	if not Fly.on then startFly() end
	ensureWeapon()
	local ahora = os.clock()

	if ahora - Eventos.profundoAt > 5 and not Eventos.escaneando then
		Eventos.profundoAt = ahora
		Eventos.escaneando = true
		task.spawn(function()
			pcall(escanearEventosProfundo)
			Eventos.escaneando = false
		end)
	end

	if ahora - Eventos.buscarAt > 1 then
		Eventos.buscarAt = ahora
		local e = buscarEventoMarino(hrp)
		Eventos.objetivo = e
		Eventos.nombre = e and e.name or "-"
	end

	local e = Eventos.objetivo
	if not e or not e.model.Parent or (e.hum and e.hum.Health <= 0) then
		Eventos.objetivo = nil
		Combat.enRango = false
		if not Eventos.patrulla
			or ahora - Eventos.patrullaAt > 15
			or (hrp.Position - Eventos.patrulla).Magnitude < 80 then
			local a = math.random() * math.pi * 2
			Eventos.patrulla = hrp.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * math.random(700, 1600)
			Eventos.patrullaAt = ahora
		end
		goTo(Vector3.new(Eventos.patrulla.X, math.max(Eventos.patrulla.Y, 60), Eventos.patrulla.Z))
		status("Eventos marinos · peinando el océano")
		return
	end

	local pos = e.part.Position
	local altura = e.hum and ALTURA_MOB or 20
	local punto = Vector3.new(pos.X, pos.Y + altura, pos.Z)
	local d3 = (punto - hrp.Position).Magnitude

	if d3 > 14 then
		Combat.enRango = false
		if d3 > 150 then
			goTo(Vector3.new(pos.X, pos.Y + State.altura, pos.Z), true)
		else
			goTo(punto, true)
		end
	else
		goTo(punto, true)
		Combat.enRango = (e.hum ~= nil)
	end

	if not e.hum and ahora - Eventos.golpeAt > 0.15 then
		Eventos.golpeAt = ahora
		if (pos - hrp.Position).Magnitude <= 45 then
			golpe(e.part)
		end
	end

	status(string.format("EVENTO · %s%s · %d m", e.name,
		e.hp and (" · HP " .. math.floor(e.hp)) or "", math.floor(d3)))
end

local function travelTick()
	local _, hrp = getChar()
	if not hrp or not State.travelPos then return end
	local d = (State.travelPos - hrp.Position).Magnitude
	if d > 12 then
		goToGround(State.travelPos)
		status(string.format("Viaje · %d m", math.floor(d)))
	else
		if Fly.on then
			Fly.target = Fly.pos
			Fly.vel = Vector3.zero
		end
		status("Llegada")
	end
end

--// ---------- jefes ----------
local Boss = { spawn = nil, enemy = nil, arrived = nil, lock = 0 }

local function bossPermitido(nombre)
	local niv = nivelesJefe[nombre]
	if not niv then return false end
	return niv <= playerLevel() + (State.margenJefe or 0)
end

local function bossCercano(pos, radio)
	local mejor, mejorD = nil, radio
	for _, e in ipairs(Scan.enemies) do
		if e.boss and e.hrp.Parent and e.hum.Health > 0 and bossPermitido(e.name) then
			local d = (e.hrp.Position - pos).Magnitude
			if d < mejorD then
				mejor, mejorD = e, d
			end
		end
	end
	return mejor
end

local function pickBossSpawn()
	local _, hrp = getChar()
	local mejor, mejorD = nil, math.huge
	local mio = playerLevel()
	local margen = State.margenJefe or 0
	for _, s in ipairs(Scan.spawns) do
		if s.boss and s.level <= mio + margen then
			local d = hrp and (s.pos - hrp.Position).Magnitude or 0
			if d < mejorD then
				mejor, mejorD = s, d
			end
		end
	end
	return mejor
end

local function bossTick()
	local _, hrp = getChar()
	if not hrp then return end
	ensureWeapon()

	if Boss.enemy then
		if not Boss.enemy.model.Parent or Boss.enemy.hum.Health <= 0 or os.clock() - Boss.lock > 60 then
			Boss.enemy = nil
			Combat.enRango = false
			Boss.lock = 0
		end
	end

	if not Boss.enemy then
		Boss.enemy = bossCercano(hrp.Position, 250)
		if Boss.enemy then
			Boss.lock = os.clock()
			Boss.spawn = nil
			Boss.arrived = nil
		end
	end

	if Boss.enemy then
		engage(Boss.enemy)
		local niv = nivelesJefe[Boss.enemy.name]
		status(string.format("JEFE · %s [%s] · HP %d", Boss.enemy.name,
			niv and tostring(niv) or "?", math.floor(Boss.enemy.hum.Health)))
		return
	end

	if not Boss.spawn then
		Boss.spawn = pickBossSpawn()
		if not Boss.spawn then
			status(string.format("Sin jefes de nivel ≤ %d",
				math.floor(playerLevel() + (State.margenJefe or 0))))
			return
		end
		Boss.arrived = nil
	end

	local spawn = Boss.spawn
	local dSpawn = (spawn.pos - hrp.Position).Magnitude
	if dSpawn < 110 then
		if not Boss.arrived then Boss.arrived = os.clock() end
		if os.clock() - Boss.arrived > 12 then
			Boss.spawn = nil
			Boss.arrived = nil
			status("Jefe no aparece en " .. spawn.name .. " · buscando otro")
			return
		end
		goTo(spawn.pos + Vector3.new(0, 12, 0), true)
		status(string.format("Buscando jefe %s · %d m", spawn.name, math.floor(dSpawn)))
	else
		Boss.arrived = nil
		goTo(spawn.pos + Vector3.new(0, 20, 0), true)
		status(string.format("Yendo al jefe %s · %d m", spawn.name, math.floor(dSpawn)))
	end
end

--// ---------- ESP ----------
local updateESP, limpiarFrutas, limpiarIslas, clearESP
do
	local espFolder = nil
	local espLabels, islaLabels = {}, {}

	local function asegurarCarpetaESP()
		if not espFolder or not espFolder.Parent then
			espFolder = Instance.new("Folder")
			espFolder.Name = "KAB_ESP"
			espFolder.Parent = WS
		end
		return espFolder
	end

	local function crearEtiqueta(pos, color)
		local anchor = Instance.new("Part")
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanQuery = false
		anchor.CanTouch = false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(0.2, 0.2, 0.2)
		anchor.CFrame = CFrame.new(pos)
		anchor.Parent = asegurarCarpetaESP()
		local bill = Instance.new("BillboardGui")
		bill.Size = UDim2.fromOffset(250, 26)
		bill.AlwaysOnTop = true
		bill.MaxDistance = 20000
		bill.Adornee = anchor
		bill.Parent = anchor
		local txt = Instance.new("TextLabel")
		txt.Size = UDim2.fromScale(1, 1)
		txt.BackgroundTransparency = 1
		txt.Font = Enum.Font.GothamBold
		txt.TextSize = 13
		txt.TextColor3 = color
		txt.TextStrokeTransparency = 0.2
		txt.Text = ""
		txt.Parent = bill
		return { anchor = anchor, text = txt }
	end

	limpiarFrutas = function()
		for model, l in pairs(espLabels) do
			if l.anchor and l.anchor.Parent then l.anchor:Destroy() end
			if l.hl and l.hl.Parent then l.hl:Destroy() end
			espLabels[model] = nil
		end
	end

	limpiarIslas = function()
		for nombre, l in pairs(islaLabels) do
			if l.anchor and l.anchor.Parent then l.anchor:Destroy() end
			islaLabels[nombre] = nil
		end
	end

	updateESP = function()
		local _, hrp = getChar()
		if not hrp then return end

		local vivas = {}
		if State.esp then
			for _, f in ipairs(Scan.fruits) do
				if f.model.Parent and f.part.Parent then
					vivas[f.model] = true
					local l = espLabels[f.model]
					if not l or not l.anchor.Parent then
						l = crearEtiqueta(f.part.Position, COL.accent)
						local hl = Instance.new("Highlight")
						hl.Name = "KAB_HL"
						hl.FillColor = COL.accent
						hl.OutlineColor = Color3.new(1, 1, 1)
						hl.FillTransparency = 0.55
						hl.OutlineTransparency = 0
						hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						hl.Parent = f.model
						l.hl = hl
						espLabels[f.model] = l
					end
					l.anchor.CFrame = CFrame.new(f.part.Position)
					l.text.Text = string.format("%s · %d m", f.name,
						math.floor((f.part.Position - hrp.Position).Magnitude))
				end
			end
		end
		for model, l in pairs(espLabels) do
			if not vivas[model] or not model.Parent then
				if l.anchor then l.anchor:Destroy() end
				if l.hl then l.hl:Destroy() end
				espLabels[model] = nil
			end
		end

		local vistas = {}
		if State.espIslas then
			for _, isl in ipairs(Scan.islands) do
				vistas[isl.name] = true
				local l = islaLabels[isl.name]
				if not l or not l.anchor.Parent then
					l = crearEtiqueta(isl.pos + Vector3.new(0, 40, 0), COL.gold)
					islaLabels[isl.name] = l
				end
				l.anchor.CFrame = CFrame.new(isl.pos + Vector3.new(0, 40, 0))
				l.text.Text = string.format("%s · %d m", isl.name,
					math.floor((isl.pos - hrp.Position).Magnitude))
			end
		end
		for nombre, l in pairs(islaLabels) do
			if not vistas[nombre] then
				if l.anchor then l.anchor:Destroy() end
				islaLabels[nombre] = nil
			end
		end
	end

	clearESP = function()
		limpiarFrutas()
		limpiarIslas()
		if espFolder and espFolder.Parent then espFolder:Destroy() end
		espFolder = nil
	end
end

--// ---------- atacante ----------
task.spawn(function()
	while running do
		task.wait(CONFIG.AtaqueCada)
		if Combat.enRango and (State.mode == "farm" or State.mode == "boss"
			or State.mode == "raid" or State.mode == "eventos") then
			local _, hrp = getChar()
			if hrp then
				atacarZona(hrp.Position, State.seguro and 22 or CONFIG.RadioAtaque,
					(State.mode == "farm") and Farm.filtro or nil)
			end
		end
	end
end)

--// ---------- bucle principal ----------
local nextScan = { enemies = 0, spawns = 0, fruits = 0, islands = 0, diag = 0 }
local refreshWeaponsAt, weaponSig = 0, ""

local function ejecutar(nombre, fn)
	local ok, err = pcall(fn)
	if not ok then
		lastError = nombre .. ": " .. tostring(err)
		status("ERROR " .. lastError)
	end
end

local function refreshWeaponList()
	if not weaponDrop then return end
	local items, frutas, names = {}, {}, {}
	local bp = LP:FindFirstChild("Backpack")
	for _, cont in ipairs({ LP.Character, bp }) do
		if cont then
			for _, t in ipairs(cont:GetChildren()) do
				if t:IsA("Tool") then
					table.insert(items, { Text = t.Name, Value = t.Name })
					table.insert(names, t.Name)
					if string.find(string.lower(tostring(t.ToolTip or "")), "fruit", 1, true) then
						table.insert(frutas, t.Name)
					end
				end
			end
		end
	end
	local firma = table.concat(names, "|")
	if firma ~= weaponSig then
		weaponSig = firma
		weaponDrop.SetOptions(items)
	end
	if not State.weapon and #items > 0 then
		State.weapon = frutas[1] or items[1].Value
		weaponDrop.SetText(State.weapon)
		ensureWeapon()
	end
end

local function tick()
	local now = os.clock()
	latido = latido + 1
	if now >= nextScan.enemies then
		nextScan.enemies = now + 1
		pcall(refreshEnemies)
	end
	if now >= nextScan.spawns then
		nextScan.spawns = now + 4
		pcall(refreshSpawns)
	end
	if now >= nextScan.islands then
		nextScan.islands = now + 10
		pcall(refreshIslands)
		if islandDrop then
			local items = {}
			for _, isl in ipairs(Scan.islands) do
				table.insert(items, { Text = isl.name, Value = isl.name })
			end
			if #items > 0 then islandDrop.SetOptions(items) end
		end
	end
	if now >= refreshWeaponsAt then
		refreshWeaponsAt = now + 5
		pcall(refreshWeaponList)
	end
	if State.esp or State.mode == "frutas" then
		if now >= nextScan.fruits then
			nextScan.fruits = now + 1
			pcall(actualizarFrutas)
		end
	end
	if State.esp or State.espIslas then pcall(updateESP) end

	if State.mode == "farm" then
		ejecutar("farm", questTick)
	elseif State.mode == "boss" then
		ejecutar("boss", bossTick)
	elseif State.mode == "raid" then
		ejecutar("raid", raidTick)
	elseif State.mode == "eventos" then
		ejecutar("eventos", eventoTick)
	elseif State.mode == "frutas" then
		ejecutar("frutas", frutaTick)
	elseif State.mode == "chests" then
		ejecutar("cofres", chestTick)
	elseif State.mode == "travel" then
		ejecutar("viaje", travelTick)
	elseif Fly.on then
		Combat.enRango = false
		stopFly()
	end

	if now >= nextScan.diag and diagLabel then
		nextScan.diag = now + 1
		local x, y, vis, txt, mob = leerTracker()
		local nivel = playerLevel()
		local sp = "-"
		if QF.spawn then sp = string.format("%s [%d]", QF.spawn.name, QF.spawn.level or 0) end
		local npcN = "-"
		if QF.npc and QF.npc.model then npcN = QF.npc.model.Name end
		local sig = zonaSiguiente(nivel)
		local sigTxt = sig and string.format("%s [%d]", sig.name, sig.level) or "-"
		local raidTxt = Raid.zona and Raid.zona.name or "-"
		if Raid.nucleo and Raid.nucleo ~= "-" then raidTxt = raidTxt .. " · núcleo " .. Raid.nucleo end
		if Raid.enemy then raidTxt = raidTxt .. " · " .. Raid.enemy.name end
		diagLabel.Text = string.format(
			"Latido: %d\nNivel: %d\nMar: %d\nSpawns: %d\nMobs vivos: %d\nNPCs: %d\nRaid: %s\nEvento: %s\nSeguro: %s\nFase: %s\nIsla: %s\nNPC: %s\nSiguiente: %s\nMisión: %s\nMob misión: %s\nBajas: %d/%d\nTracker: %s\nVuelo: %s\nError: %s",
			latido, nivel, seaActual(), #Scan.spawns, #Scan.enemies, #NPCs.lista,
			raidTxt, Eventos.nombre, State.seguro and "SI" or "no",
			QF.fase, sp, npcN, sigTxt,
			vis and string.format("%d/%d", x, y) or "-",
			(mob ~= "" and mob or "-"),
			Bajas.n, QF.meta,
			(txt ~= "" and txt:sub(1, 30) or "-"),
			Fly.on and "activo" or "off", lastError)
	end
end

task.spawn(function()
	while running do
		task.wait(0.1)
		pcall(tick)
	end
end)

LP.CharacterAdded:Connect(function()
	task.wait(1.2)
	Fly.on = false
	Fly.target = nil
	if Fly.bv then
		pcall(function() Fly.bv:Destroy() end)
		Fly.bv = nil
	end
	Combat.enRango = false
	Combat.lastAtk = 0
	QF.fase = "elegir"
	QF.spawn = nil
	QF.npc = nil
	QF.npcPos = nil
	QF.aceptada = false
	QF.intentos = 0
	QF.mobFiltro = ""
	Farm.enemy = nil
	Farm.spawn = nil
	Farm.filtro = ""
	Farm.contar = false
	Raid.enemy = nil
	Eventos.objetivo = nil
	Eventos.cache = {}
	reiniciarBajas()
	if State.mode then startFly() end
end)

getgenv().KAB_Unload = function()
	running = false
	pcall(stopFly)
	pcall(clearESP)
	if loadGui and loadGui.Parent then loadGui:Destroy() end
	if gui and gui.Parent then gui:Destroy() end
	getgenv().KAB_Unload = nil
end

--// ---------- interfaz ----------
local function construirUI()
	local function mk(cls, props, parent)
		local o = Instance.new(cls)
		if props then
			for k, v in pairs(props) do o[k] = v end
		end
		if parent then o.Parent = parent end
		return o
	end
	local function corner(o, r)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, r)
		c.Parent = o
		return c
	end
	local function stroke(o, color, thick, trans)
		local s = Instance.new("UIStroke")
		s.Color = color
		s.Thickness = thick or 1
		s.Transparency = trans or 0
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = o
		return s
	end

	local camVp = (WS.CurrentCamera and WS.CurrentCamera.ViewportSize) or Vector2.new(800, 360)
	mainW = math.min(560, math.max(320, math.floor(camVp.X - 16)))
	mainH = math.min(372, math.max(240, math.floor(camVp.Y - 16)))

	gui = mk("ScreenGui", { Name = "KAB_v88", ResetOnSpawn = false, IgnoreGuiInset = true,
		DisplayOrder = 999999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, PG)

	main = mk("Frame", { Size = UDim2.fromOffset(mainW, mainH), AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(math.max(4, math.floor((camVp.X - mainW) / 2)),
			math.max(4, math.floor((camVp.Y - mainH) / 2))),
		BackgroundColor3 = COL.bg, BorderSizePixel = 0 }, gui)
	corner(main, 14)
	stroke(main, COL.accent, 1.4, 0.25)

	clampPanel = function(w, h)
		local vp = (WS.CurrentCamera and WS.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
		w = w or main.AbsoluteSize.X
		h = h or main.AbsoluteSize.Y
		main.Position = UDim2.fromOffset(
			math.clamp(main.Position.X.Offset, 0, math.max(0, vp.X - w)),
			math.clamp(main.Position.Y.Offset, 0, math.max(0, vp.Y - h)))
	end

	local header = mk("Frame", { Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = Color3.fromRGB(16, 21, 34), BorderSizePixel = 0 }, main)
	corner(header, 14)

	local dragBar = mk("TextButton", { Size = UDim2.new(1, -84, 1, 0), BackgroundTransparency = 1,
		Text = "", AutoButtonColor = false, ZIndex = 1 }, header)

	mk("TextLabel", { Size = UDim2.new(1, -100, 1, 0), Position = UDim2.fromOffset(16, 0),
		BackgroundTransparency = 1, Text = "KAB HUB v1.0", TextColor3 = COL.text,
		Font = Enum.Font.GothamBlack, TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2 }, header)

	local closeBtn = mk("TextButton", { Size = UDim2.fromOffset(30, 30),
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
		BackgroundColor3 = COL.red, Text = "X", TextColor3 = COL.text,
		Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = false, ZIndex = 3 }, header)
	corner(closeBtn, 8)

	minBtn = mk("TextButton", { Size = UDim2.fromOffset(30, 30),
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -44, 0.5, 0),
		BackgroundColor3 = COL.card, Text = "-", TextColor3 = COL.text,
		Font = Enum.Font.GothamBold, TextSize = 18, AutoButtonColor = false, ZIndex = 3 }, header)
	corner(minBtn, 8)

	tabsBar = mk("ScrollingFrame", { Size = UDim2.new(0, 132, 1, -84),
		Position = UDim2.fromOffset(10, 50), BackgroundColor3 = Color3.fromRGB(16, 21, 34),
		BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y }, main)
	corner(tabsBar, 10)
	mk("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, tabsBar)
	mk("UIListLayout", { Padding = UDim.new(0, 6) }, tabsBar)

	content = mk("Frame", { Size = UDim2.new(1, -160, 1, -84), Position = UDim2.fromOffset(150, 50),
		BackgroundColor3 = Color3.fromRGB(16, 21, 34), BorderSizePixel = 0,
		ClipsDescendants = true }, main)
	corner(content, 10)
	stroke(content, COL.stroke, 1, 0.5)

	statusLabel = mk("TextLabel", { Size = UDim2.new(1, -24, 0, 22),
		Position = UDim2.new(0, 12, 1, -28), BackgroundTransparency = 1, Text = "Listo",
		TextColor3 = COL.gold, Font = Enum.Font.GothamBold, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, main)

	local modal = mk("Frame", { Name = "KAB_Modal", Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45,
		BorderSizePixel = 0, Visible = false, Active = true, ZIndex = 60 }, gui)

	local mbox = mk("Frame", { Size = UDim2.fromOffset(320, 160),
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(16, 21, 34), BorderSizePixel = 0, ZIndex = 61 }, modal)
	corner(mbox, 12)
	stroke(mbox, COL.accent, 1.2, 0.3)

	mk("TextLabel", { Size = UDim2.new(1, -32, 0, 76), Position = UDim2.fromOffset(16, 14),
		BackgroundTransparency = 1, Text = "¿Estás seguro que deseas eliminar el script de la pantalla?",
		TextColor3 = COL.text, Font = Enum.Font.GothamSemibold, TextSize = 14,
		TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 62 }, mbox)

	local siBtn = mk("TextButton", { Size = UDim2.new(0.5, -24, 0, 40),
		Position = UDim2.new(0, 16, 1, -54), BackgroundColor3 = COL.red, Text = "Confirmar",
		TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 14,
		AutoButtonColor = false, ZIndex = 62 }, mbox)
	corner(siBtn, 8)

	local noBtn = mk("TextButton", { Size = UDim2.new(0.5, -24, 0, 40),
		Position = UDim2.new(0.5, 8, 1, -54), BackgroundColor3 = Color3.fromRGB(45, 55, 78),
		Text = "Cancelar", TextColor3 = COL.text, Font = Enum.Font.GothamBold,
		TextSize = 14, AutoButtonColor = false, ZIndex = 62 }, mbox)
	corner(noBtn, 8)

	siBtn.MouseButton1Click:Connect(function()
		if getgenv().KAB_Unload then getgenv().KAB_Unload() end
	end)
	noBtn.MouseButton1Click:Connect(function() modal.Visible = false end)
	closeBtn.MouseButton1Click:Connect(function() modal.Visible = true end)

	local dragging, dragStart, startPos = false, nil, nil
	dragBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if not dragging or not dragStart then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local d = input.Position - dragStart
			local vp = (WS.CurrentCamera and WS.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
			main.Position = UDim2.fromOffset(
				math.clamp(startPos.X.Offset + d.X, 0, math.max(0, vp.X - main.AbsoluteSize.X)),
				math.clamp(startPos.Y.Offset + d.Y, 0, math.max(0, vp.Y - main.AbsoluteSize.Y)))
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	local pages, tabButtons = {}, {}

	local function selectTab(name)
		for k, p in pairs(pages) do p.Visible = (k == name) end
		for k, b in pairs(tabButtons) do
			b.BackgroundColor3 = (k == name) and Color3.fromRGB(30, 45, 78) or Color3.fromRGB(20, 26, 40)
		end
	end

	local function addTab(name)
		local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = Color3.fromRGB(20, 26, 40), Text = name, TextColor3 = COL.text,
			Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false }, tabsBar)
		corner(b, 8)
		local page = mk("ScrollingFrame", { Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
			CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false }, content)
		mk("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 30),
			PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, page)
		mk("UIListLayout", { Padding = UDim.new(0, 6) }, page)
		pages[name] = page
		tabButtons[name] = b
		b.MouseButton1Click:Connect(function() selectTab(name) end)
		return page
	end

	local function addHeader(parent, text)
		mk("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1,
			Text = text, TextColor3 = COL.gold, Font = Enum.Font.GothamBlack,
			TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, parent)
	end

	local function addToggle(parent, t, desc, callback)
		local card = mk("Frame", { Size = UDim2.new(1, 0, 0, 50),
			BackgroundColor3 = COL.card, BorderSizePixel = 0 }, parent)
		corner(card, 8)
		local line = stroke(card, COL.stroke, 1, 0.5)
		mk("TextLabel", { Size = UDim2.new(1, -78, 0, 18), Position = UDim2.fromOffset(12, 5),
			BackgroundTransparency = 1, Text = t, TextColor3 = COL.text,
			Font = Enum.Font.GothamBold, TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, card)
		mk("TextLabel", { Size = UDim2.new(1, -78, 0, 24), Position = UDim2.fromOffset(12, 22),
			BackgroundTransparency = 1, Text = desc, TextColor3 = COL.dim,
			Font = Enum.Font.Gotham, TextSize = 10, TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left }, card)

		local btn = mk("TextButton", { Size = UDim2.fromOffset(46, 24),
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
			BackgroundColor3 = Color3.fromRGB(45, 55, 76), Text = "",
			AutoButtonColor = false }, card)
		corner(btn, 12)
		local knob = mk("Frame", { Size = UDim2.fromOffset(18, 18),
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = COL.text, BorderSizePixel = 0 }, btn)
		corner(knob, 9)

		local api = { Value = false }
		function api.Set(v, silent)
			v = v and true or false
			api.Value = v
			TweenService:Create(btn, TweenInfo.new(0.15), {
				BackgroundColor3 = v and COL.green or Color3.fromRGB(45, 55, 76) }):Play()
			TweenService:Create(knob, TweenInfo.new(0.15), {
				Position = v and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }):Play()
			line.Transparency = v and 0.15 or 0.5
			if not silent and callback then
				local ok, err = pcall(callback, v)
				if not ok then status("Error: " .. tostring(err)) end
			end
		end
		btn.MouseButton1Click:Connect(function() api.Set(not api.Value) end)
		return api
	end

	local function addDropdown(parent, placeholder, openH)
		local box = mk("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = COL.card,
			BorderSizePixel = 0, ClipsDescendants = true }, parent)
		corner(box, 8)
		stroke(box, COL.stroke, 1, 0.45)

		local head = mk("TextButton", { Size = UDim2.new(1, 0, 0, 36),
			BackgroundTransparency = 1, Text = "" }, box)
		local label = mk("TextLabel", { Size = UDim2.new(1, -40, 1, 0),
			Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = placeholder,
			TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd }, head)
		local arrow = mk("TextLabel", { Size = UDim2.fromOffset(24, 36),
			Position = UDim2.new(1, -28, 0, 0), BackgroundTransparency = 1, Text = "v",
			TextColor3 = COL.gold, Font = Enum.Font.GothamBold, TextSize = 12 }, head)

		local list = mk("ScrollingFrame", { Size = UDim2.new(1, -12, 0, openH - 44),
			Position = UDim2.fromOffset(6, 38), BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y }, box)
		mk("UIListLayout", { Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder }, list)

		local open = false
		local api = { Value = nil, OnSelect = nil }

		local function setOpen(v)
			open = v
			arrow.Text = v and "^" or "v"
			TweenService:Create(box, TweenInfo.new(0.15), {
				Size = UDim2.new(1, 0, 0, v and openH or 36) }):Play()
		end

		head.MouseButton1Click:Connect(function() setOpen(not open) end)

		function api.SetOptions(items)
			for _, ch in ipairs(list:GetChildren()) do
				if ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end
			end
			if #items == 0 then
				mk("TextLabel", { Size = UDim2.new(1, -6, 0, 26), BackgroundTransparency = 1,
					Text = "Nada detectado", TextColor3 = COL.dim, Font = Enum.Font.Gotham,
					TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left }, list)
				return
			end
			for i, item in ipairs(items) do
				local b = mk("TextButton", { Size = UDim2.new(1, -6, 0, 28),
					BackgroundColor3 = Color3.fromRGB(28, 36, 56), Text = "  " .. item.Text,
					TextColor3 = COL.text, Font = Enum.Font.GothamMedium, TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i }, list)
				corner(b, 6)
				b.MouseButton1Click:Connect(function()
					api.Value = item.Value
					label.Text = item.Text
					setOpen(false)
					if api.OnSelect then pcall(api.OnSelect, item.Value, item.Text) end
				end)
			end
		end

		function api.SetText(t) label.Text = t end
		return api
	end

	local function addSegment(parent, t, options, callback)
		local card = mk("Frame", { Size = UDim2.new(1, 0, 0, 68),
			BackgroundColor3 = COL.card, BorderSizePixel = 0 }, parent)
		corner(card, 8)
		mk("TextLabel", { Size = UDim2.new(1, -24, 0, 18), Position = UDim2.fromOffset(12, 7),
			BackgroundTransparency = 1, Text = t, TextColor3 = COL.text,
			Font = Enum.Font.GothamBold, TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left }, card)
		local row = mk("Frame", { Size = UDim2.new(1, -24, 0, 30),
			Position = UDim2.fromOffset(12, 30), BackgroundTransparency = 1 }, card)
		mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 6) }, row)

		local btns = {}
		local function apply(key)
			for k, b in pairs(btns) do
				b.BackgroundColor3 = (k == key) and Color3.fromRGB(32, 62, 110) or Color3.fromRGB(24, 30, 46)
			end
			if callback then pcall(callback, key) end
		end
		for _, op in ipairs(options) do
			local b = mk("TextButton", { Size = UDim2.new(1 / #options, -6, 1, 0),
				BackgroundColor3 = Color3.fromRGB(24, 30, 46), Text = op.Text,
				TextColor3 = COL.text, Font = Enum.Font.GothamBold, TextSize = 11,
				AutoButtonColor = false }, row)
			corner(b, 7)
			btns[op.Key] = b
			b.MouseButton1Click:Connect(function() apply(op.Key) end)
		end
		return apply
	end

	local farmPage = addTab("Farmeo")
	weaponDrop = addDropdown(farmPage, "Elegir arma", 150)
	weaponDrop.OnSelect = function(_, text)
		State.weapon = text
		ensureWeapon()
	end
	addToggle(farmPage, "Farmeo automático",
		"Isla de tu nivel → dador → misión → matar → cobrar.",
		function(v)
			if v then
				State.mode = "farm"
				startFly()
				refreshEnemies()
				refreshSpawns()
				refrescarNPCs()
				QF.fase = "elegir"
				QF.spawn = nil
				QF.npc = nil
				QF.npcPos = nil
				QF.aceptada = false
				QF.intentos = 0
				QF.mobFiltro = ""
				QF.meta = 8
				Farm.enemy = nil
				Farm.spawn = nil
				Farm.filtro = ""
				Farm.contar = false
				IslasMalas = {}
				reiniciarBajas()
				if State.autoMin then setMinimized(true) end
				status("Farmeo activado")
			else
				if State.mode == "farm" then State.mode = nil end
				Combat.enRango = false
				Farm.contar = false
				Farm.filtro = ""
				QF.fase = "elegir"
				status("Farmeo apagado")
			end
		end)

	addToggle(farmPage, "Auto jefes",
		"Vuela al jefe vivo de tu nivel y le pega hasta matarlo.",
		function(v)
			if v then
				State.mode = "boss"
				startFly()
				refreshSpawns()
				if State.autoMin then setMinimized(true) end
				status("Auto jefes activado")
			else
				if State.mode == "boss" then State.mode = nil end
				Combat.enRango = false
				status("Auto jefes apagado")
			end
		end)
	addSegment(farmPage, "Margen de nivel de jefe", {
		{ Key = "0", Text = "+0" },
		{ Key = "100", Text = "+100" },
		{ Key = "200", Text = "+200" },
	}, function(k) State.margenJefe = tonumber(k) or 0 end)

	addToggle(farmPage, "Auto frutas",
		"Vuela a las frutas tiradas en el mar y las recoge.",
		function(v)
			if v then
				State.mode = "frutas"
				startFly()
				Frutas.ultimoProfundo = 0
				escanearFrutasCarpetas()
				if State.autoMin then setMinimized(true) end
				status("Auto frutas activado")
			else
				if State.mode == "frutas" then State.mode = nil end
				status("Auto frutas apagado")
			end
		end)

	addToggle(farmPage, "Auto raid",
		"Entra a la fábrica, se pone sobre el núcleo y le pega al jefe cuando esté activo.",
		function(v)
			if v then
				State.mode = "raid"
				startFly()
				Raid.zona = nil
				Raid.zonaAt = 0
				Raid.centro = nil
				Raid.nucleo = "-"
				Raid.enemy = nil
				Raid.buscarAt = 0
				refreshEnemies()
				if State.autoMin then setMinimized(true) end
				status("Auto raid activado")
			else
				if State.mode == "raid" then State.mode = nil end
				Combat.enRango = false
				Raid.enemy = nil
				status("Auto raid apagado")
			end
		end)

	addToggle(farmPage, "Auto eventos marinos",
		"Busca en el océano al Leviathan, Tiburón y demás eventos y les pega.",
		function(v)
			if v then
				State.mode = "eventos"
				startFly()
				Eventos.objetivo = nil
				Eventos.buscarAt = 0
				Eventos.nombre = "-"
				Eventos.patrulla = nil
				Eventos.patrullaAt = 0
				Eventos.profundoAt = 0
				Eventos.cache = {}
				refreshEnemies()
				if State.autoMin then setMinimized(true) end
				status("Auto eventos marinos activado")
			else
				if State.mode == "eventos" then State.mode = nil end
				Combat.enRango = false
				Eventos.objetivo = nil
				status("Auto eventos marinos apagado")
			end
		end)

	local chestPage = addTab("Cofres")
	addToggle(chestPage, "Auto cofres",
		"Recorre el mapa entero abriendo todos los cofres.",
		function(v)
			if v then
				State.mode = "chests"
				startFly()
				escanearCarpetasCofre()
				Cofres.ultimoProfundo = 0
				if State.autoMin then setMinimized(true) end
				status("Cofres activado")
			else
				if State.mode == "chests" then State.mode = nil end
				status("Cofres apagado")
			end
		end)
	mk("TextLabel", { Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = Color3.fromRGB(16, 21, 34),
		BorderSizePixel = 0, Text = "Solo cofres reales (Chest/Cofre). Si no responde al primer toque, se pega y reintenta.",
		TextColor3 = COL.dim, Font = Enum.Font.Gotham, TextSize = 10, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left }, chestPage)

	local espPage = addTab("ESP")
	addToggle(espPage, "ESP de frutas",
		"Muestra las frutas tiradas con nombre y distancia.",
		function(v)
			State.esp = v
			if not v then limpiarFrutas() end
		end)
	addToggle(espPage, "ESP de islas",
		"Muestra todas las islas del mar con su distancia.",
		function(v)
			State.espIslas = v
			if not v then limpiarIslas() end
		end)

	local tpPage = addTab("Teleport")
	islandDrop = addDropdown(tpPage, "Elegir destino", 170)
	islandDrop.OnSelect = function(_, text)
		for _, isl in ipairs(Scan.islands) do
			if isl.name == text then
				State.travelPos = isl.pos + Vector3.new(0, 30, 0)
				break
			end
		end
	end
	travelToggle = addToggle(tpPage, "Ir a la isla",
		"Vuela al destino y se queda flotando ahí.",
		function(v)
			if v then
				if not State.travelPos then
					status("Elige una isla primero")
					travelToggle.Set(false, true)
					return
				end
				State.mode = "travel"
				startFly()
				if State.autoMin then setMinimized(true) end
				status("Viaje activado")
			else
				if State.mode == "travel" then State.mode = nil end
				status("Viaje apagado")
			end
		end)

	local setPage = addTab("Ajustes")
	addToggle(setPage, "Modo seguro",
		"Menos golpes por segundo, sin teleport a cofres y radio de ataque menor.",
		function(v) State.seguro = v end)
	addSegment(setPage, "Velocidad", {
		{ Key = "low", Text = "Lenta" }, { Key = "mid", Text = "Normal" }, { Key = "high", Text = "Rápida" },
	}, function(k) State.speed = ({ low = 90, mid = 170, high = 260 })[k] end)
	addSegment(setPage, "Altura", {
		{ Key = "low", Text = "Baja" }, { Key = "mid", Text = "Normal" }, { Key = "high", Text = "Alta" },
	}, function(k) State.altura = ({ low = 18, mid = 45, high = 90 })[k] end)
	addSegment(setPage, "Altura de combate", {
		{ Key = "low", Text = "3" }, { Key = "mid", Text = "5" }, { Key = "high", Text = "8" },
	}, function(k) State.alturaCombate = ({ low = 3, mid = 5, high = 8 })[k] end)
	addToggle(setPage, "Usar habilidades Z/X/C/V",
		"Apagado por defecto: el farm golpea por remoto, como el juego.",
		function(v) State.skills = v end)
	addHeader(setPage, "DIAGNÓSTICO")
	diagLabel = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 340),
		BackgroundColor3 = Color3.fromRGB(16, 21, 34), BorderSizePixel = 0, Text = "midiendo...",
		TextColor3 = COL.dim, Font = Enum.Font.Code, TextSize = 10, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, setPage)
	corner(diagLabel, 6)

	selectTab("Farmeo")
end

pcall(correrCarga)
pcall(construirUI)
if minBtn and minBtn.Parent then
	minBtn.MouseButton1Click:Connect(function() setMinimized(not minimized) end)
end
status("KAB HUB v1.0 cargado")
