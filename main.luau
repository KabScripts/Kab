--// KAB HUB v7.1 · Blox Fruits · archivo único
if type(getgenv().KAB_Unload) == "function" then pcall(getgenv().KAB_Unload) end
getgenv().KAB_Unload = nil

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local RS = game:GetService("ReplicatedStorage")
local WS = workspace

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local CONFIG = {
	FlyMax = 260, FlyMin = 60, Combate = 12,
	AtaqueCada = 0.1, Habilidad = 0.6, Margen = 25,
	RangoCofre = 7, RangoSpawn = 150, Altura = 45,
	Grupo = 45, RadioAtaque = 26,
}

local COL = {
	bg = Color3.fromRGB(12, 16, 26),
	card = Color3.fromRGB(22, 29, 45),
	stroke = Color3.fromRGB(70, 95, 140),
	accent = Color3.fromRGB(0, 225, 255),
	gold = Color3.fromRGB(250, 195, 70),
	green = Color3.fromRGB(60, 220, 130),
	red = Color3.fromRGB(235, 70, 80),
	text = Color3.fromRGB(240, 245, 255),
	dim = Color3.fromRGB(150, 168, 195),
}

local State = { mode = nil, esp = false, espIslas = false, skills = false, autoMin = false,
	margenJefe = 0, alturaCombate = 8, weapon = nil, travelPos = nil, speed = 170,
	altura = CONFIG.Altura }
local Scan = { enemies = {}, spawns = {}, fruits = {}, islands = {} }
local nombresJefe = {}
local nivelesJefe = {}
local running = true
local lastError = ""
local status = function(_) end
local setMinimized = function(_) end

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

local function puntajeMob(n, m)
	if m == "" or n == "" then return 0 end
	if n == m then return 4 end
	if string.sub(n, 1, #m) == m then return 3 end
	if string.find(n, m, 1, true) then return 2 end
	if string.find(n, "mummy", 1, true) and string.find(m, "mummy", 1, true) then return 2 end
	return 0
end

local function groundAt(pos)
	if not pos then return nil, nil end
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	p.IgnoreWater = true
	if LP.Character then p.FilterDescendantsInstances = { LP.Character } end
	local hit = WS:Raycast(pos + Vector3.new(0, 1200, 0), Vector3.new(0, -2400, 0), p)
	if not hit then return nil, nil end
	return hit.Position, hit.Instance
end

local nivelCache, nivelTime = 1, 0
local function playerLevel()
	if os.clock() - nivelTime < 3 then return nivelCache end
	nivelTime = os.clock()
	for _, src in ipairs({ LP:FindFirstChild("Data"), LP:FindFirstChild("leaderstats"), LP }) do
		if src then
			for _, k in ipairs({ "Level", "Nivel", "Lv" }) do
				local v = src:FindFirstChild(k)
				if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then
					nivelCache = v.Value
					return nivelCache
				end
			end
		end
	end
	local a = LP:GetAttribute("Level")
	if typeof(a) == "number" then nivelCache = a end
	return nivelCache
end

local function levelOf(model)
	local v = model:FindFirstChild("Level")
	if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then return v.Value end
	local a = model:GetAttribute("Level")
	if typeof(a) == "number" then return a end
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
	if g and (pos.Y - g.Y) <= 120 and (pos.Y - g.Y) >= -5 then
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
		hrp.AssemblyLinearVelocity = Vector3.zero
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

local function goTo(pos)
	if not Fly.on then startFly() end
	Fly.target = pos
end

local function goToGround(pos)
	local g = groundAt(pos)
	local baseY = pos.Y
	if g and math.abs(g.Y - pos.Y) < 120 then baseY = g.Y end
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
		local want = delta.Unit * speed
		Fly.vel = Fly.vel:Lerp(want, math.clamp(dt * 4, 0, 1))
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
					Fly.vel = Vector3.zero
				else
					Atasco.n = 0
					Fly.pos = t + Vector3.new(0, 40, 0)
					Fly.vel = Vector3.zero
				end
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
	if string.find(string.lower(m.Name), "boss", 1, true) then return true end
	return false
end

local function refreshEnemies()
	local out = {}
	local roots = {}
	for _, n in ipairs({ "Enemies", "Enemigos", "enemies" }) do
		local f = WS:FindFirstChild(n)
		if f then table.insert(roots, f) end
	end
	if #roots == 0 then
		for _, o in ipairs(WS:GetChildren()) do
			if o:IsA("Folder") and not esCarpetaNPC(o.Name) then
				local has = false
				for _, ch in ipairs(o:GetChildren()) do
					if ch:IsA("Model") and ch:FindFirstChildOfClass("Humanoid") then
						has = true
						break
					end
				end
				if has then table.insert(roots, o) end
			end
		end
	end
	local excluir = { "quest", "giver", "shop", "vendor", "merchant", "alchemist", "blacksmith", "npc", "dialogue", "talk" }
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
						nameN = normalizar(m.Name), level = levelOf(m), boss = esJefe(m) })
				end
			end
		end
	end
	Scan.enemies = out
end

local function refreshSpawns()
	local out = {}
	local wo = WS:FindFirstChild("_WorldOrigin")
	local folder = wo and wo:FindFirstChild("EnemySpawns")
	if folder then
		for _, o in ipairs(folder:GetChildren()) do
			local lvl = tonumber(string.match(o.Name, "Lv%.?%s*(%d+)"))
			local name = string.match(o.Name, "^(.-)%s*%[") or o.Name
			local part
			if o:IsA("BasePart") then
				part = o
			else
				part = o:FindFirstChildWhichIsA("BasePart", true)
			end
			if lvl and part then
				local esBoss = string.find(string.lower(o.Name), "boss", 1, true) ~= nil
				if esBoss then
					nombresJefe[name] = true
					nivelesJefe[name] = lvl
				end
				table.insert(out, {
					name = name,
					nameN = normalizar(name),
					level = lvl,
					pos = part.Position,
					boss = esBoss,
					key = string.format("%s|%d|%d,%d,%d", name, lvl,
						math.floor(part.Position.X), math.floor(part.Position.Y), math.floor(part.Position.Z)),
				})
			end
		end
	end
	Scan.spawns = out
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
	if not o or not o.Parent then return end
	if Cofres.modelos[o] then return end
	if o:IsA("Folder") then return end
	if not (o:IsA("Model") or o:IsA("BasePart")) then return end
	if o:IsDescendantOf(LP) then return end
	if not esNombreCofre(o.Name) then return end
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
	local cola = { WS }
	local cuenta = 0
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

local function contarCofres()
	local pend = 0
	for m, e in pairs(Cofres.modelos) do
		if m.Parent and not cofreHecho(e) then pend = pend + 1 end
	end
	return pend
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
	n = string.lower(tostring(n))
	local limpio = n:gsub("%s+$", "")
	return limpio:sub(-5) == "fruit" or limpio:sub(-5) == "fruta"
end

local function frutaParte(o)
	local h = o:FindFirstChild("Handle")
	if h and h:IsA("BasePart") then return h end
	if o:IsA("BasePart") then return o end
	return o:FindFirstChildWhichIsA("BasePart", true)
end

local function registrarFruta(o)
	if not o or not o.Parent then return end
	if Frutas.modelos[o] then return end
	if not esNombreFruta(o.Name) then return end
	if o:IsA("Tool") then
	elseif o:IsA("Model") and o.Parent == WS and terminaEnFruta(o.Name) then
	else
		return
	end
	if o:FindFirstChildOfClass("Humanoid") then return end
	if o:IsDescendantOf(LP) then return end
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
	local cola = { WS }
	local cuenta = 0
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
local Combat = { lastAtk = 0, lastSkill = 0, idx = 0, enRango = false, equipAt = 0 }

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
	comboN = comboN % 4 + 1
	local dur = (comboN == 4) and 0.9 or 0.4
	pcall(function() regAtk:FireServer(dur, comboN) end)
	pcall(function() regHit:FireServer(parte, {}, nil, "") end)
	return true
end

local function atacarZona(pos, radio, filtro)
	if not pos then return 0 end
	local n = 0
	for _, e in ipairs(Scan.enemies) do
		if e.hrp.Parent and e.hum.Health > 0 then
			if not filtro or puntajeMob(e.nameN, filtro) > 0 then
				if (e.hrp.Position - pos).Magnitude <= radio then
					local parte = e.model:FindFirstChild("Head") or e.hrp
					if golpe(parte) then
						n = n + 1
						if n >= 8 then break end
					end
				end
			end
		end
	end
	return n
end

local SKILLS = { Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V }

local function skill()
	if not State.skills then return end
	Combat.idx = Combat.idx % #SKILLS + 1
	local key = SKILLS[Combat.idx]
	pcall(function() VIM:SendKeyEvent(true, key, false, game) end)
	task.delay(0.06, function()
		pcall(function() VIM:SendKeyEvent(false, key, false, game) end)
	end)
end

local function buscarEnemigo(pos, radio, filtro)
	local mejor, mejorD = nil, radio or math.huge
	for _, e in ipairs(Scan.enemies) do
		if e.hrp.Parent and e.hum.Health > 0 then
			if not filtro or puntajeMob(e.nameN, filtro) > 0 then
				local d = (e.hrp.Position - pos).Magnitude
				if d < mejorD then
					mejor, mejorD = e, d
				end
			end
		end
	end
	return mejor
end

local function centroDe(e)
	local cx, cy, cz, n = 0, 0, 0, 0
	for _, o in ipairs(Scan.enemies) do
		if (o.hrp.Position - e.hrp.Position).Magnitude <= CONFIG.Grupo then
			local p = o.hrp.Position
			cx = cx + p.X
			cy = cy + p.Y
			cz = cz + p.Z
			n = n + 1
		end
	end
	if n == 0 then return e.hrp.Position end
	return Vector3.new(cx / n, cy / n, cz / n)
end

local function engage(e, solo)
	local c, hrp, hum = getChar()
	if not hrp or not hum then return end
	ensureWeapon()
	local centro = solo and e.hrp.Position or centroDe(e)
	local punto = centro + Vector3.new(0, State.alturaCombate or 8, 0)
	local d3 = (punto - hrp.Position).Magnitude

	if d3 > 150 then
		Combat.enRango = false
		goTo(Vector3.new(centro.X, centro.Y + State.altura, centro.Z))
		return
	end
	if d3 > 14 then
		Combat.enRango = false
		goTo(punto)
		return
	end

	goTo(punto)
	Combat.enRango = true

	local dir = Vector3.new(e.hrp.Position.X - hrp.Position.X, 0, e.hrp.Position.Z - hrp.Position.Z)
	if dir.Magnitude > 0.1 then Fly.dir = dir.Unit end

	if State.skills and os.clock() - Combat.lastSkill >= CONFIG.Habilidad then
		Combat.lastSkill = os.clock()
		skill()
	end
end

--// ---------- bajas ----------
local Bajas = { n = 0, vistos = {} }

local function reiniciarBajas()
	Bajas.n = 0
	Bajas.vistos = {}
end

local function contarBajas(hrp, filtro)
	for _, e in ipairs(Scan.enemies) do
		if e.hrp.Parent and e.hum.Health > 0 then
			if filtro and filtro ~= "" and puntajeMob(e.nameN, filtro) > 0 then
				if (e.hrp.Position - hrp.Position).Magnitude <= CONFIG.RadioAtaque + 6 then
					Bajas.vistos[e.model] = true
				end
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

--// ---------- farmeo base ----------
local spawnSkip = {}
local Farm = { spawn = nil, enemy = nil, arrived = nil, kills = 0, filtro = "", contar = false }

local function pickSpawn()
	local lvl = playerLevel()
	local _, hrp = getChar()
	local now = os.clock()
	local best, bestScore = nil, nil
	for _, s in ipairs(Scan.spawns) do
		local skip = spawnSkip[s.key]
		if s.level <= lvl + CONFIG.Margen and not s.boss and (not skip or now > skip) then
			local d = hrp and (s.pos - hrp.Position).Magnitude or 0
			local score = s.level * 100000 - d
			if not bestScore or score > bestScore then
				best, bestScore = s, score
			end
		end
	end
	return best
end

local function siguienteIsla(hrp)
	if #Scan.islands == 0 then return nil end
	local actual, dActual = nil, math.huge
	for _, isl in ipairs(Scan.islands) do
		local d = (isl.pos - hrp.Position).Magnitude
		if d < dActual then
			actual, dActual = isl, d
		end
	end
	local mejor, mejorD = nil, math.huge
	for _, isl in ipairs(Scan.islands) do
		if isl ~= actual then
			local d = (isl.pos - hrp.Position).Magnitude
			if d < mejorD then
				mejor, mejorD = isl, d
			end
		end
	end
	return mejor or actual
end

local function patrol()
	local _, hrp = getChar()
	if not hrp then return end
	local destino = siguienteIsla(hrp)
	if not destino then
		local a = math.random() * math.pi * 2
		goToGround(hrp.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * math.random(200, 400))
		return
	end
	local a = math.random() * math.pi * 2
	goToGround(destino.pos + Vector3.new(math.cos(a), 0, math.sin(a)) * math.random(40, 120))
	status("Cambiando de isla · " .. destino.name)
end

local function farmTick()
	local _, hrp = getChar()
	if not hrp then return end
	ensureWeapon()

	if Farm.contar then contarBajas(hrp, Farm.filtro) end

	if Farm.enemy and (not Farm.enemy.model.Parent or Farm.enemy.hum.Health <= 0) then
		Farm.enemy = nil
		Combat.enRango = false
	end

	local spawn = nil
	if Farm.spawn then
		for _, s in ipairs(Scan.spawns) do
			if s.key == Farm.spawn.key then
				spawn = s
				break
			end
		end
		if not spawn then spawn = Farm.spawn end
	end
	if not spawn then
		spawn = pickSpawn()
		if not spawn then
			status("Sin spawns válidos · revisa Diagnóstico")
			return
		end
		Farm.spawn = spawn
		Farm.arrived = nil
		Farm.enemy = nil
		Combat.enRango = false
	end

	if not Farm.enemy then
		Farm.enemy = buscarEnemigo(hrp.Position, 120, Farm.filtro)
			or buscarEnemigo(spawn.pos, CONFIG.RangoSpawn, Farm.filtro)
			or buscarEnemigo(spawn.pos, 5000, Farm.filtro)
	end

	if Farm.enemy then
		Farm.arrived = nil
		engage(Farm.enemy)
		status(string.format("%s · HP %d · bajas %d", Farm.enemy.name,
			math.floor(Farm.enemy.hum.Health), Bajas.n))
		return
	end

	local dSpawn = (spawn.pos - hrp.Position).Magnitude
	if dSpawn < 110 then
		if not Farm.arrived then Farm.arrived = os.clock() end
		if os.clock() - Farm.arrived > 10 then
			Farm.arrived = nil
			status("Sin mobs en " .. spawn.name .. " · esperando")
			return
		end
		goTo(spawn.pos + Vector3.new(0, 14, 0))
		status(string.format("Esperando mobs en %s · %d m", spawn.name, math.floor(dSpawn)))
	else
		Farm.arrived = nil
		goTo(spawn.pos + Vector3.new(0, State.altura, 0))
		status(string.format("Yendo a %s [%d] · %d m", spawn.name, spawn.level, math.floor(dSpawn)))
	end
end

--// ---------- quests ----------
local CommF
do
	local Remotes = RS:FindFirstChild("Remotes")
	CommF = Remotes and Remotes:FindFirstChild("CommF_")
	if not CommF then CommF = RS:FindFirstChild("CommF_", true) end
end

local function invokeCommF(...)
	if not CommF then return nil end
	local args = { ... }
	local ok, res = pcall(function()
		return CommF:InvokeServer(table.unpack(args))
	end)
	if ok then return res end
	return nil
end

local function QA(sea, lv, name, idx, mob, qx, qy, qz, mx, my, mz)
	return {
		sea = sea, lv = lv, name = name, idx = idx, mob = mob,
		mobN = normalizar(mob),
		q = Vector3.new(qx, qy, qz),
		mon = Vector3.new(mx, my, mz),
	}
end

local QUESTS = {
	-- ===== SEA 1 =====
	QA(1, 1, "BanditQuest1", 1, "Bandit", 1060.94, 16.46, 1547.78, 1038.55, 41.30, 1576.51),
	QA(1, 10, "JungleQuest", 1, "Monkey", -1601.66, 36.85, 153.39, -1448.14, 50.85, 63.61),
	QA(1, 15, "JungleQuest", 2, "Gorilla", -1601.66, 36.85, 153.39, -1142.65, 40.46, -515.39),
	QA(1, 30, "BuggyQuest1", 1, "Pirate", -1140.18, 4.75, 3827.41, -1201.09, 40.63, 3857.60),
	QA(1, 40, "BuggyQuest1", 2, "Brute", -1140.18, 4.75, 3827.41, -1387.53, 24.59, 4100.96),
	QA(1, 60, "DesertQuest", 1, "Desert Bandit", 896.52, 6.44, 4390.15, 985.00, 16.11, 4417.91),
	QA(1, 75, "DesertQuest", 2, "Desert Officer", 896.52, 6.44, 4390.15, 1547.15, 14.45, 4381.80),
	QA(1, 90, "SnowQuest", 1, "Snow Bandit", 1386.81, 87.27, -1298.36, 1356.30, 105.77, -1328.24),
	QA(1, 100, "SnowQuest", 2, "Snowman", 1386.81, 87.27, -1298.36, 1218.80, 138.01, -1488.03),
	QA(1, 120, "MarineQuest2", 1, "Chief Petty Officer", -5035.50, 28.68, 4324.18, -4931.16, 65.79, 4121.84),
	QA(1, 150, "SkyQuest", 1, "Sky Bandit", -4842.14, 717.70, -2623.05, -4955.64, 365.46, -2908.19),
	QA(1, 175, "SkyQuest", 2, "Dark Master", -4842.14, 717.70, -2623.05, -5148.17, 439.05, -2332.96),
	QA(1, 190, "JailKeeperQuest", 1, "Prisoner", 5310.61, 0.35, 474.95, 4937.32, 0.33, 649.57),
	QA(1, 210, "JailKeeperQuest", 2, "Dangerous Prisoner", 5310.61, 0.35, 474.95, 5099.66, 0.35, 1055.76),
	QA(1, 250, "ColosseumQuest", 1, "Toga Warrior", -1577.79, 7.42, -2984.48, -1872.52, 49.08, -2913.81),
	QA(1, 275, "ColosseumQuest", 2, "Gladiator", -1577.79, 7.42, -2984.48, -1521.37, 81.20, -3066.31),
	QA(1, 300, "MagmaQuest", 1, "Military Soldier", -5316.12, 12.26, 8517.00, -5369.00, 61.24, 8556.49),
	QA(1, 325, "MagmaQuest", 2, "Military Spy", -5316.12, 12.26, 8517.00, -5787.00, 75.83, 8651.70),
	QA(1, 375, "FishmanQuest", 1, "Fishman Warrior", 61122.65, 18.50, 1569.40, 60844.11, 98.46, 1298.40),
	QA(1, 400, "FishmanQuest", 2, "Fishman Commando", 61122.65, 18.50, 1569.40, 61738.40, 64.21, 1433.84),
	QA(1, 450, "SkyExp1Quest", 1, "God's Guard", -4721.86, 845.30, -1953.85, -4628.05, 866.93, -1931.24),
	QA(1, 475, "SkyExp1Quest", 2, "Shanda", -7863.16, 5545.52, -378.42, -7685.15, 5601.08, -441.39),
	QA(1, 525, "SkyExp2Quest", 1, "Royal Squad", -7903.38, 5635.99, -1410.92, -7654.25, 5637.11, -1407.76),
	QA(1, 550, "SkyExp2Quest", 2, "Royal Soldier", -7903.38, 5635.99, -1410.92, -7760.41, 5679.91, -1884.81),
	QA(1, 625, "FountainQuest", 1, "Galley Pirate", 5258.28, 38.53, 4050.04, 5557.17, 152.33, 3998.78),
	QA(1, 650, "FountainQuest", 2, "Galley Captain", 5258.28, 38.53, 4050.04, 5677.68, 92.79, 4966.63),
	-- ===== SEA 2 =====
	QA(2, 700, "Area1Quest", 1, "Raider", -427.73, 73.00, 1835.94, 68.87, 93.64, 2429.68),
	QA(2, 725, "Area1Quest", 2, "Mercenary", -427.73, 73.00, 1835.94, -864.85, 122.47, 1453.15),
	QA(2, 775, "Area2Quest", 1, "Swan Pirate", 635.61, 73.10, 917.81, 1065.37, 137.64, 1324.38),
	QA(2, 800, "Area2Quest", 2, "Factory Staff", 635.61, 73.10, 917.81, 533.22, 128.47, 355.63),
	QA(2, 875, "MarineQuest3", 1, "Marine Lieutenant", -2440.99, 73.04, -3217.71, -2489.26, 84.61, -3151.88),
	QA(2, 900, "MarineQuest3", 2, "Marine Captain", -2440.99, 73.04, -3217.71, -2335.20, 79.79, -3245.87),
	QA(2, 950, "ZombieQuest", 1, "Zombie", -5494.34, 48.51, -794.59, -5536.50, 101.09, -835.59),
	QA(2, 975, "ZombieQuest", 2, "Vampire", -5494.34, 48.51, -794.59, -5806.11, 16.72, -1164.44),
	QA(2, 1000, "SnowMountainQuest", 1, "Snow Trooper", 607.06, 401.45, -5370.55, 535.21, 432.74, -5484.92),
	QA(2, 1050, "SnowMountainQuest", 2, "Winter Warrior", 607.06, 401.45, -5370.55, 1234.44, 456.95, -5174.13),
	QA(2, 1100, "IceSideQuest", 1, "Lab Subordinate", -6061.84, 15.93, -4902.04, -5720.56, 63.31, -4784.61),
	QA(2, 1125, "IceSideQuest", 2, "Horned Warrior", -6061.84, 15.93, -4902.04, -6292.75, 91.18, -5502.65),
	QA(2, 1175, "FireSideQuest", 1, "Magma Ninja", -5429.05, 15.98, -5297.96, -5461.84, 130.36, -5836.47),
	QA(2, 1200, "FireSideQuest", 2, "Lava Pirate", -5429.05, 15.98, -5297.96, -5251.19, 55.16, -4774.41),
	QA(2, 1250, "ShipQuest1", 1, "Ship Deckhand", 1040.29, 125.08, 32911.04, 921.12, 125.98, 33088.33),
	QA(2, 1275, "ShipQuest1", 2, "Ship Engineer", 1040.29, 125.08, 32911.04, 886.28, 40.48, 32800.83),
	QA(2, 1300, "ShipQuest2", 1, "Ship Steward", 971.42, 125.08, 33245.54, 943.86, 129.58, 33444.37),
	QA(2, 1325, "ShipQuest2", 2, "Ship Officer", 971.42, 125.08, 33245.54, 955.38, 181.08, 33331.89),
	QA(2, 1350, "FrostQuest", 1, "Arctic Warrior", 5668.14, 28.20, -6484.60, 5935.45, 77.26, -6472.76),
	QA(2, 1375, "FrostQuest", 2, "Snow Lurker", 5668.28, 28.20, -6484.60, 5628.48, 57.57, -6618.35),
	QA(2, 1425, "ForgottenQuest", 1, "Sea Soldier", -3054.58, 236.87, -10147.79, -3185.02, 58.79, -9663.61),
	QA(2, 1450, "ForgottenQuest", 2, "Water Fighter", -3054.58, 236.87, -10147.79, -3262.93, 298.69, -10552.53),
	-- ===== SEA 3 =====
	QA(3, 1500, "PiratePortQuest", 1, "Pirate Millionaire", -289.62, 43.82, 5580.09, -435.68, 189.70, 5551.08),
	QA(3, 1525, "PiratePortQuest", 2, "Pistol Billionaire", -289.62, 43.82, 5580.09, -236.54, 217.47, 6006.09),
	QA(3, 1575, "AmazonQuest", 1, "Dragon Crew Warrior", 5833.11, 51.60, -1103.07, 6302.00, 104.77, -1082.61),
	QA(3, 1600, "AmazonQuest", 2, "Dragon Crew Archer", 5833.11, 51.60, -1103.07, 6831.12, 441.77, 446.59),
	QA(3, 1625, "AmazonQuest2", 1, "Female Islander", 5446.88, 601.63, 749.46, 5792.52, 848.14, 1084.18),
	QA(3, 1650, "AmazonQuest2", 2, "Giant Islander", 5446.88, 601.63, 749.46, 5009.51, 664.11, -40.96),
	QA(3, 1700, "MarineTreeIsland", 1, "Marine Commodore", 2179.99, 28.73, -6740.06, 2198.01, 128.71, -7109.50),
	QA(3, 1725, "MarineTreeIsland", 2, "Marine Rear Admiral", 2179.99, 28.73, -6740.06, 3294.31, 385.41, -7048.63),
	QA(3, 1775, "DeepForestIsland3", 1, "Fishman Raider", -10582.76, 331.79, -8757.67, -10553.27, 521.38, -8176.95),
	QA(3, 1800, "DeepForestIsland3", 2, "Fishman Captain", -10583.10, 331.79, -8759.46, -10789.40, 427.19, -9131.44),
	QA(3, 1825, "DeepForestIsland", 1, "Forest Pirate", -13232.66, 332.40, -7626.48, -13489.40, 400.30, -7770.25),
	QA(3, 1850, "DeepForestIsland", 2, "Mythological Pirate", -13232.66, 332.40, -7626.48, -13508.62, 582.46, -6985.30),
	QA(3, 1900, "DeepForestIsland2", 1, "Jungle Pirate", -12682.10, 390.89, -9902.12, -12267.10, 459.75, -10277.20),
	QA(3, 1925, "DeepForestIsland2", 2, "Musketeer Pirate", -12682.10, 390.89, -9902.12, -13291.51, 520.47, -9904.64),
	QA(3, 1975, "HauntedQuest1", 1, "Reborn Skeleton", -9480.81, 142.13, 5566.37, -8761.77, 183.43, 6168.33),
	QA(3, 2000, "HauntedQuest1", 2, "Living Zombie", -9480.81, 142.13, 5566.37, -10103.75, 238.57, 6179.76),
	QA(3, 2025, "HauntedQuest2", 1, "Demonic Soul", -9516.99, 178.01, 6078.47, -9712.03, 204.70, 6193.32),
	QA(3, 2050, "HauntedQuest2", 2, "Posessed Mummy", -9516.99, 178.01, 6078.47, -9545.78, 69.62, 6339.56),
	QA(3, 2075, "NutsIslandQuest", 1, "Peanut Scout", -2105.53, 37.25, -10195.51, -2150.59, 122.50, -10358.99),
	QA(3, 2100, "NutsIslandQuest", 2, "Peanut President", -2105.53, 37.25, -10195.51, -2150.59, 122.50, -10358.99),
	QA(3, 2125, "IceCreamIslandQuest", 1, "Ice Cream Chef", -819.38, 64.93, -10967.28, -789.94, 209.38, -11009.98),
	QA(3, 2150, "IceCreamIslandQuest", 2, "Ice Cream Commander", -819.38, 64.93, -10967.28, -789.94, 209.38, -11009.98),
	QA(3, 2200, "CakeQuest1", 1, "Cookie Crafter", -2022.30, 36.93, -12030.98, -2321.71, 36.70, -12216.79),
	QA(3, 2225, "CakeQuest1", 2, "Cake Guard", -2022.30, 36.93, -12030.98, -1418.11, 36.67, -12255.73),
	QA(3, 2250, "CakeQuest2", 1, "Baking Staff", -1928.32, 37.73, -12840.63, -1980.44, 36.67, -12983.84),
	QA(3, 2275, "CakeQuest2", 2, "Head Baker", -1928.32, 37.73, -12840.63, -2251.58, 52.27, -13033.40),
	QA(3, 2300, "ChocQuest1", 1, "Cocoa Warrior", 231.75, 23.90, -12200.29, 167.98, 26.23, -12238.87),
	QA(3, 2325, "ChocQuest1", 2, "Chocolate Bar Battler", 231.75, 23.90, -12200.29, 701.31, 25.58, -12708.21),
	QA(3, 2350, "ChocQuest2", 1, "Sweet Thief", 151.20, 23.89, -12774.62, -140.26, 25.58, -12652.31),
	QA(3, 2375, "ChocQuest2", 2, "Candy Rebel", 151.20, 23.89, -12774.62, 47.92, 25.58, -13029.24),
	QA(3, 2400, "CandyQuest1", 1, "Candy Pirate", -1149.33, 13.58, -14445.61, -1437.56, 17.15, -14385.69),
	QA(3, 2425, "CandyQuest1", 2, "Snow Demon", -1149.33, 13.58, -14445.61, -916.22, 17.15, -14638.81),
	QA(3, 2450, "TikiQuest1", 1, "Isle Outlaw", -16549.89, 55.69, -179.91, -16162.82, 11.69, -96.45),
	QA(3, 2475, "TikiQuest1", 2, "Island Boy", -16549.89, 55.69, -179.91, -16357.31, 20.63, 1005.65),
	QA(3, 2500, "TikiQuest2", 1, "Sun-kissed Warrior", -16541.02, 54.77, 1051.46, -16357.31, 20.63, 1005.65),
	QA(3, 2525, "TikiQuest2", 2, "Isle Champion", -16541.02, 54.77, 1051.46, -16848.94, 21.69, 1041.45),
	QA(3, 2550, "TikiQuest3", 1, "Serpent Hunter", -16665.19, 104.60, 1579.69, -16621.41, 121.41, 1290.69),
	QA(3, 2575, "TikiQuest3", 2, "Skull Slayer", -16665.19, 104.60, 1579.69, -16811.57, 84.63, 1542.24),
}

--// ---------- detección de Sea ----------
local SEA = 0
local seaAt = 0

local function detectarSea()
	local id = game.PlaceId
	if id == 2753915549 then return 1 end
	if id == 4442272183 then return 2 end
	if id == 7449423635 then return 3 end

	if #Scan.spawns > 0 then
		local maxLv = 0
		for _, s in ipairs(Scan.spawns) do
			if not s.boss and s.level > maxLv then maxLv = s.level end
		end
		if maxLv >= 1500 then return 3 end
		if maxLv >= 700 then return 2 end
		if maxLv > 0 then return 1 end
	end

	local mapa = WS:FindFirstChild("Map")
	if not mapa then return 0 end

	local marcas = {
		[1] = { "jungle", "pirate village", "desert", "snow island", "marine fortress",
			"skylands", "prison", "colosseum", "magma village", "underwater city", "fountain city" },
		[2] = { "kingdom of rose", "cafe", "green zone", "graveyard", "snow mountain",
			"ice castle", "forgotten island", "cursed ship", "dark arena", "twin-capes" },
		[3] = { "haunted castle", "cakeloaf", "chocolateisland", "tikioutpost", "turtle",
			"great tree", "castle on the sea", "candy cane", "hydra" },
	}

	local nombres = {}
	for _, o in ipairs(mapa:GetChildren()) do
		nombres[#nombres + 1] = string.lower(o.Name)
	end

	local puntaje = { [1] = 0, [2] = 0, [3] = 0 }
	for mar, lista in pairs(marcas) do
		for _, clave in ipairs(lista) do
			for _, n in ipairs(nombres) do
				if string.find(n, clave, 1, true) then
					puntaje[mar] = puntaje[mar] + 1
					break
				end
			end
		end
	end

	local mejorMar, mejorPuntaje = 0, 0
	for mar = 1, 3 do
		if puntaje[mar] > mejorPuntaje then
			mejorMar, mejorPuntaje = mar, puntaje[mar]
		end
	end
	return mejorMar
end

local function seaActual()
	if SEA ~= 0 and os.clock() - seaAt < 5 then return SEA end
	seaAt = os.clock()
	local s = detectarSea()
	if s ~= 0 then SEA = s end
	return SEA
end

local Quest = {
	estado = "off", fase = "tomar", sea = 0,
	entry = nil, spawnObj = nil, obj = nil, objAt = 0,
	ultimoIntento = 0, ultimoCobro = 0, recompensas = 0, meta = 8,
	sinBajas = 0, prevBajas = 0, confirmada = false,
	npcAt = 0, npcUlt = 0, npcSub = 0, fallos = 0, adoptar = false,
}

local Vetos = {}

--// ---------- NPCs de misión ----------
local NPCQ = { lista = {}, at = 0 }

local function esQuestGiver(m)
	if m:GetAttribute("NPCReady") ~= nil then return true end
	if m:GetAttribute("NPCLoaded") ~= nil then return true end
	if m:FindFirstChild("QuestBBG", true) then return true end
	if m:FindFirstChild("QUEST", true) then return true end
	local n = string.lower(m.Name)
	if string.find(n, "quest giver", 1, true) then return true end
	return false
end

local function refrescarNPCQuests()
	local npcs = WS:FindFirstChild("NPCs")
	if not npcs then return end
	local out = {}
	local function revisar(cont)
		for _, m in ipairs(cont:GetChildren()) do
			if m:IsA("Model") then
				if esQuestGiver(m) then
					local p = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart", true)
					if p then
						table.insert(out, {
							model = m,
							pos = p.Position,
							click = m:FindFirstChildWhichIsA("ClickDetector", true),
							prompt = m:FindFirstChildWhichIsA("ProximityPrompt", true),
						})
					end
				end
			elseif m:IsA("Folder") then
				revisar(m)
			end
		end
	end
	revisar(npcs)
	NPCQ.lista = out
	NPCQ.at = os.clock()
end

local MejorNPC = { nombre = nil, at = 0 }
local function preguntarMejorNPC()
	if os.clock() - MejorNPC.at < 6 then return MejorNPC.nombre end
	MejorNPC.at = os.clock()
	local rem = RS:FindFirstChild("Remotes")
	local r = rem and rem:FindFirstChild("GetBestQuestNPC")
	if not r then return nil end
	local ok, res = pcall(function() return r:InvokeServer() end)
	if not ok then return nil end
	if type(res) == "string" then
		MejorNPC.nombre = res
	elseif type(res) == "table" then
		MejorNPC.nombre = tostring(res.Name or res[1] or "")
	elseif typeof(res) == "Instance" then
		MejorNPC.nombre = res.Name
	end
	return MejorNPC.nombre
end

local function npcQuestCerca(pos)
	if os.clock() - NPCQ.at > 3 then refrescarNPCQuests() end
	local pista = preguntarMejorNPC()
	local mejor, mejorD = nil, math.huge
	for _, q in ipairs(NPCQ.lista) do
		if q.model.Parent then
			local d = (q.pos - pos).Magnitude
			if pista and pista ~= "" and string.find(string.lower(q.model.Name), string.lower(pista), 1, true) then
				d = d * 0.1
			end
			if d < mejorD then
				mejor, mejorD = q, d
			end
		end
	end
	return mejor, mejorD
end

local function abrirDialogoNPC(q)
	if q.click and type(fireclickdetector) == "function" then
		pcall(function() fireclickdetector(q.click) end)
	end
	if q.prompt then
		pcall(function() fireproximityprompt(q.prompt) end)
	end
	local c, hrp = getChar()
	if hrp and type(firetouchinterest) == "function" then
		local partes = {}
		local raiz = q.model:FindFirstChild("HumanoidRootPart")
		if raiz then table.insert(partes, raiz) end
		for _, d in ipairs(q.model:GetDescendants()) do
			if d:IsA("BasePart") and d ~= raiz then
				table.insert(partes, d)
				if #partes >= 6 then break end
			end
		end
		for _, p in ipairs(partes) do
			pcall(function() firetouchinterest(hrp, p, 0) end)
			task.wait(0.03)
			pcall(function() firetouchinterest(hrp, p, 1) end)
		end
		return true
	end
	return false
end

--// ---------- selección de misión ----------
local function mobExiste(entry)
	if #Scan.spawns == 0 then return true end
	for _, s in ipairs(Scan.spawns) do
		if not s.boss and puntajeMob(s.nameN, entry.mobN) >= 3 then
			return true
		end
	end
	return false
end

local function mejorSpawnPorNivel(nivel)
	local ahora = os.clock()
	local mejor = nil
	for _, s in ipairs(Scan.spawns) do
		if not s.boss and s.level <= nivel then
			local veto = Vetos["LV" .. s.level]
			if not veto or ahora > veto then
				if not mejor or s.level > mejor.level then
					mejor = s
				end
			end
		end
	end
	return mejor
end

local function elegirObjetivoQuest()
	local nivel = playerLevel()
	local mar = seaActual()
	if mar == 0 then return nil end
	local ahora = os.clock()

	local entry = nil
	local masBaja, masBajaLv = nil, math.huge

	for _, e in ipairs(QUESTS) do
		if e.sea == mar and mobExiste(e) then
			if e.lv < masBajaLv then
				masBaja, masBajaLv = e, e.lv
			end
			local veto = Vetos[e.name .. "#" .. e.idx]
			if (not veto or ahora > veto) and e.lv <= nivel then
				if not entry or e.lv > entry.lv then
					entry = e
				end
			end
		end
	end

	local mejorReal = mejorSpawnPorNivel(nivel)
	local forzarDialogo = (CommF == nil)

	if mejorReal and (forzarDialogo or not entry or mejorReal.level > entry.lv) then
		local dyn = {
			name = "", idx = 0,
			mob = mejorReal.name,
			mobN = mejorReal.nameN,
			lv = mejorReal.level,
			q = mejorReal.pos,
			mon = mejorReal.pos,
		}
		return { spawn = mejorReal, entry = dyn }
	end

	entry = entry or masBaja
	if not entry then return nil end

	local spawn = nil
	local mejorD = math.huge
	for _, s in ipairs(Scan.spawns) do
		if not s.boss and puntajeMob(s.nameN, entry.mobN) >= 3 then
			local d = (s.pos - entry.mon).Magnitude
			if d < mejorD then
				mejorD, spawn = d, s
			end
		end
	end

	if not spawn then
		spawn = {
			name = entry.mob, nameN = entry.mobN, level = entry.lv,
			pos = entry.mon, boss = false,
			key = "TABLA|" .. entry.name .. "#" .. entry.idx,
		}
	end

	return { spawn = spawn, entry = entry }
end

--// ---------- progreso ----------
local PanelQ = { label = nil, at = 0 }

local function progresoMision()
	if PanelQ.label and PanelQ.label.Parent and PanelQ.label.Visible then
		local x, y = string.match(PanelQ.label.Text, "%((%d+)%s*/%s*(%d+)%)")
		if x then return tonumber(x), tonumber(y), true end
	end
	if os.clock() - PanelQ.at < 1.2 then
		return 0, 0, false
	end
	PanelQ.at = os.clock()
	PanelQ.label = nil
	for _, d in ipairs(PG:GetDescendants()) do
		if d:IsA("TextLabel") and d.Visible and d.Text ~= "" then
			local x, y = string.match(d.Text, "%((%d+)%s*/%s*(%d+)%)")
			if x then
				PanelQ.label = d
				return tonumber(x), tonumber(y), true
			end
		end
	end
	return 0, 0, false
end

local function promptCerca(pos, radio)
	local npcs = WS:FindFirstChild("NPCs")
	if not npcs then return nil end
	local mejorQ, dQ = nil, radio
	local mejor, dM = nil, 12
	for _, m in ipairs(npcs:GetChildren()) do
		if m:IsA("Model") then
			local p = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart", true)
			if p then
				local d = (p.Position - pos).Magnitude
				local pr = m:FindFirstChildWhichIsA("ProximityPrompt", true)
				if pr then
					if d < dQ then
						local txt = string.lower(tostring(pr.ActionText or "") .. " "
							.. tostring(pr.ObjectText or "") .. " " .. m.Name)
						if string.find(txt, "quest", 1, true)
							or string.find(txt, "misión", 1, true)
							or string.find(txt, "mision", 1, true) then
							mejorQ, dQ = pr, d
						end
					end
					if d < dM then
						mejor, dM = pr, d
					end
				end
			end
		end
	end
	return mejorQ or mejor
end

local function esNuestroBoton(g)
	local p = g
	while p do
		if p.Name == "KAB_v71" then return true end
		p = p.Parent
	end
	return false
end

local function aceptarDialogo()
	for _, g in ipairs(PG:GetDescendants()) do
		if g:IsA("TextButton") and g.Visible and g.AbsoluteSize.X > 4 and not esNuestroBoton(g) then
			local t = string.lower(tostring(g.Text or ""))
			if string.find(t, "accept", 1, true) or string.find(t, "aceptar", 1, true)
				or string.find(t, "start", 1, true) or string.find(t, "comenzar", 1, true)
				or string.find(t, "begin", 1, true) or string.find(t, "take", 1, true)
				or string.find(t, "tomar", 1, true) then
				local p = g.AbsolutePosition + g.AbsoluteSize * 0.5
				pcall(function()
					local VU = game:GetService("VirtualUser")
					VU:CaptureController()
					VU:ClickButton1(Vector2.new(p.X, p.Y))
				end)
				pcall(function()
					VIM:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 1)
					task.wait(0.03)
					VIM:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 1)
				end)
				return true
			end
		end
	end
	return false
end

local function irAlNpc(entry, hrp)
	local q = npcQuestCerca(entry.q)
	local destino = (q and q.pos) or entry.q
	local dq = (destino - hrp.Position).Magnitude

	if Quest.npcUlt == 0 then
		Quest.npcUlt = dq
		Quest.npcAt = os.clock()
	end
	if dq < Quest.npcUlt - 8 then
		Quest.npcUlt = dq
		Quest.npcAt = os.clock()
	end
	if os.clock() - Quest.npcAt > 6 then
		Quest.npcAt = os.clock()
		Quest.npcUlt = dq
		Quest.npcSub = Quest.npcSub + 1
		if Quest.npcSub >= 3 then
			return false, destino, true
		end
		goTo(Vector3.new(hrp.Position.X, hrp.Position.Y + 250, hrp.Position.Z))
		status("Atascado · subiendo y reintentando (" .. Quest.npcSub .. ")")
		return false, destino, false
	end

	if hrp.Position.Y < destino.Y - 300 then
		goTo(Vector3.new(hrp.Position.X, destino.Y + 180, hrp.Position.Z))
		status("Recuperando altura · " .. entry.mob)
		return false, destino, false
	end

	if dq > 60 then
		goTo(Vector3.new(destino.X, destino.Y + State.altura, destino.Z))
		status(string.format("%s · al NPC · %d m", entry.mob, math.floor(dq)))
		return false, destino, false
	end

	goTo(destino + Vector3.new(0, 3, 0))
	if dq > 12 then
		status(string.format("%s · acercándome · %d m", entry.mob, math.floor(dq)))
		return false, destino, false
	end
	return true, destino, false
end

local function empezarCombate(entry, meta, prog)
	Quest.meta = meta
	Quest.confirmada = true
	Quest.fase = "matar"
	Quest.fallos = 0
	reiniciarBajas()
	Bajas.n = prog or 0
	Quest.prevBajas = Bajas.n
	Quest.sinBajas = os.clock()
	Farm.enemy = nil
	Farm.arrived = nil
	Farm.spawn = Quest.spawnObj
	Farm.filtro = entry.mobN
	Farm.contar = true
	Combat.enRango = false
	status(string.format("Misión aceptada: %d %s", meta, entry.mob))
end

local function aceptarPorDialogo(entry, hrp)
	local q, dq = npcQuestCerca(entry.mon)
	if not q then
		goTo(entry.mon + Vector3.new(0, State.altura, 0))
		Quest.estado = "buscando NPC"
		status("Buscando quest giver cerca de " .. entry.mob)
		return
	end
	if dq > 15 then
		goTo(q.pos + Vector3.new(0, 4, 0))
		Quest.estado = "al NPC"
		status(string.format("%s · al NPC · %d m", q.model.Name, math.floor(dq)))
		return
	end

	Quest.estado = "pidiendo misión"
	if os.clock() - Quest.ultimoIntento >= 3 then
		Quest.ultimoIntento = os.clock()
		abrirDialogoNPC(q)
		task.wait(0.6)
		aceptarDialogo()
		task.wait(0.4)
		local prog, pedido, visible = progresoMision()
		if visible and pedido >= 1 and pedido <= 50 then
			empezarCombate(entry, pedido, prog)
		else
			Quest.fallos = Quest.fallos + 1
			if Quest.fallos >= 4 then
				Vetos["LV" .. entry.lv] = os.clock() + 120
				Quest.obj = nil
				Quest.objAt = 0
				Quest.fallos = 0
				status("El NPC no dio misión · probando otro nivel")
			else
				status(string.format("Reintentando diálogo (%d/4)", Quest.fallos))
			end
		end
	end
end

local function questTick()
	local _, hrp = getChar()
	if not hrp then return end
	if not Fly.on then startFly() end

	local ahora = os.clock()
	if Farm.filtro == nil then Farm.filtro = "" end
	if Quest.sinBajas == 0 then
		Quest.sinBajas = ahora
		Quest.prevBajas = Bajas.n
	end

	local mar = seaActual()
	if mar == 0 then
		Quest.estado = "sea no detectado"
		Quest.fase = "tomar"
		Farm.filtro = ""
		Farm.contar = false
		Combat.enRango = false
		status("No se pudo detectar el Sea · farmeo detenido")
		return
	end

	if Quest.sea ~= mar then
		Quest.sea = mar
		Quest.obj = nil
		Quest.objAt = 0
		Quest.fase = "tomar"
		Quest.entry = nil
		Quest.spawnObj = nil
		Quest.confirmada = false
		reiniciarBajas()
		Quest.prevBajas = 0
		Quest.sinBajas = ahora
		Farm.enemy = nil
		Farm.filtro = ""
		Farm.contar = false
		Combat.enRango = false
	end

	if Quest.fase == "tomar" then
		Farm.filtro = ""
		Farm.contar = false

		if ahora - Quest.objAt > 1 or not Quest.obj then
			Quest.objAt = ahora
			Quest.obj = elegirObjetivoQuest()
		end
		if not Quest.obj then
			Quest.estado = "sin objetivo"
			Combat.enRango = false
			status("No hay misiones disponibles para tu nivel")
			return
		end

		local entry = Quest.obj.entry
		if Quest.entry ~= entry then
			Quest.npcAt = 0
			Quest.npcUlt = 0
			Quest.npcSub = 0
		end
		Quest.entry = entry
		Quest.spawnObj = Quest.obj.spawn

		if entry.name == "" then
			aceptarPorDialogo(entry, hrp)
			return
		end

		Quest.estado = "yendo a la misión"
		local listo, destino, inalcanzable = irAlNpc(entry, hrp)

		if inalcanzable then
			Quest.npcAt = 0
			Quest.npcUlt = 0
			Quest.npcSub = 0
			invokeCommF("StartQuest", entry.name, entry.idx)
			task.wait(0.5)
			local prog, pedido, visible = progresoMision()
			if visible and pedido >= 1 and pedido <= 50 then
				empezarCombate(entry, pedido, prog)
				return
			end
			Vetos[entry.name .. "#" .. entry.idx] = ahora + 180
			Quest.obj = nil
			Quest.objAt = 0
			status("NPC inalcanzable · probando otra misión")
			return
		end

		if not listo then return end
		Quest.npcAt = 0
		Quest.npcUlt = 0
		Quest.npcSub = 0

		Quest.estado = "pidiendo misión"
		if ahora - Quest.ultimoIntento >= 3 then
			Quest.ultimoIntento = ahora

			if Quest.adoptar then
				Quest.adoptar = false
				local prog, pedido, visible = progresoMision()
				if visible and pedido >= 1 and pedido <= 50 then
					empezarCombate(entry, pedido, prog)
					status(string.format("Misión existente adoptada: %d/%d", prog, pedido))
					return
				end
			end

			local pr = promptCerca(destino, 45)
			if pr then
				pcall(function() fireproximityprompt(pr) end)
				task.wait(0.3)
			end

			local confirmada = false
			local meta = 8
			for intento = 1, 3 do
				invokeCommF("StartQuest", entry.name, entry.idx)
				task.wait(0.45)
				aceptarDialogo()
				task.wait(0.25)
				local _, pedido, visible = progresoMision()
				if visible and pedido >= 1 and pedido <= 50 then
					meta = pedido
					confirmada = true
					break
				end
			end

			if not confirmada then
				Vetos[entry.name .. "#" .. entry.idx] = ahora + 180
				Quest.obj = nil
				Quest.objAt = 0
				Quest.confirmada = false
				Farm.filtro = ""
				Farm.contar = false
				Combat.enRango = false
				status("Misión no confirmada · probando otra")
				return
			end

			empezarCombate(entry, meta, 0)
		end
		return
	end

	if Quest.fase == "matar" then
		local entry = Quest.entry
		if not entry or not Quest.confirmada then
			Quest.fase = "tomar"
			Farm.filtro = ""
			Farm.contar = false
			Combat.enRango = false
			return
		end

		local prog, pedido, visible = progresoMision()
		if visible and pedido >= 1 and pedido <= 50 then
			Quest.meta = pedido
			if prog > Bajas.n and prog <= Quest.meta then
				Bajas.n = prog
			end
		end

		if Bajas.n ~= Quest.prevBajas then
			Quest.prevBajas = Bajas.n
			Quest.sinBajas = ahora
		end

		Quest.estado = string.format("matando %d/%d %s", Bajas.n, Quest.meta, entry.mob)

		if Bajas.n >= Quest.meta then
			Quest.fase = "cobrar"
			Quest.ultimoCobro = 0
			Quest.confirmada = false
			Farm.contar = false
			Farm.filtro = ""
			Farm.enemy = nil
			Combat.enRango = false
			status("Misión completada · volviendo al NPC")
			return
		end

		local hayAlguno = buscarEnemigo(hrp.Position, 6000, entry.mobN)
		if not hayAlguno and Bajas.n == 0 and ahora - Quest.sinBajas > 25 then
			if entry.name == "" then
				Vetos["LV" .. entry.lv] = ahora + 120
			else
				Vetos[entry.name .. "#" .. entry.idx] = ahora + 180
			end
			Quest.fase = "tomar"
			Quest.obj = nil
			Quest.objAt = 0
			Quest.sinBajas = ahora
			Quest.confirmada = false
			Farm.contar = false
			Farm.filtro = ""
			Farm.enemy = nil
			Combat.enRango = false
			status("Sin enemigos de la misión · eligiendo otra")
			return
		end

		Farm.spawn = Quest.spawnObj
		Farm.filtro = entry.mobN
		Farm.contar = true
		farmTick()
		return
	end

	if Quest.fase == "cobrar" then
		local entry = Quest.entry
		if not entry then
			Quest.fase = "tomar"
			return
		end
		Farm.filtro = ""
		Farm.contar = false
		Quest.estado = "cobrando"

		local q, dq = npcQuestCerca(Quest.spawnObj and Quest.spawnObj.pos or hrp.Position)
		if q and dq > 15 then
			goTo(q.pos + Vector3.new(0, 4, 0))
			status(string.format("Cobrando · %d m", math.floor(dq)))
			return
		end

		local destino = (q and q.pos) or (entry.q or hrp.Position)
		local d2 = (destino - hrp.Position).Magnitude
		if d2 > 12 then
			goTo(destino + Vector3.new(0, 4, 0))
			status(string.format("Cobrando · %d m", math.floor(d2)))
			return
		end

		if ahora - Quest.ultimoCobro >= 3 then
			Quest.ultimoCobro = ahora
			if q then abrirDialogoNPC(q) end
			local pr = promptCerca(destino, 50)
			if pr then
				pcall(function() fireproximityprompt(pr) end)
				task.wait(0.2)
			end
			if entry.name ~= "" then
				invokeCommF("Reward", entry.name, entry.idx)
			end
			invokeCommF("Reward")
			task.wait(0.2)
			aceptarDialogo()
			Quest.recompensas = Quest.recompensas + 1
			Quest.fase = "tomar"
			Quest.obj = nil
			Quest.objAt = 0
			reiniciarBajas()
			Quest.prevBajas = 0
			Quest.sinBajas = 0
			Quest.confirmada = false
			Quest.npcAt = 0
			Quest.npcUlt = 0
			Quest.npcSub = 0
			Farm.enemy = nil
			Farm.contar = false
			Farm.filtro = ""
			Combat.enRango = false
			status("Recompensa cobrada · total " .. Quest.recompensas)
		end
		return
	end
end

--// ---------- cofres ----------
local Cofre = { objetivo = nil, intentos = 0, lock = 0, mejorD = math.huge, patrulla = nil, patrullaAt = 0 }
local Islas = { visitadas = {} }

local function cofreValido(e)
	if not e or not e.model or not e.model.Parent then return false end
	if not e.part or not e.part.Parent then return false end
	if cofreHecho(e) then return false end
	return true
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
		if g then y = g.Y end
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

	local abierto = false
	if not e.model.Parent then abierto = true end
	if prompt and prompt.Enabled == false then abierto = true end

	if not abierto and Cofre.intentos <= 2 then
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

	if abierto then
		marcarHecho(e)
		Cofre.objetivo = nil
		Cofre.intentos = 0
	elseif Cofre.intentos >= 2 then
		marcarHecho(e)
		Cofre.objetivo = nil
		Cofre.intentos = 0
		status("Sin respuesta: " .. e.model.Name .. " · siguiente")
	end
end

--// ---------- frutas: auto ----------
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
		if not Boss.enemy.model.Parent or Boss.enemy.hum.Health <= 0 then
			Boss.enemy = nil
			Combat.enRango = false
			Boss.lock = 0
		elseif os.clock() - Boss.lock > 60 then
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
		local tp = Boss.enemy.hrp.Position
		local punto = Vector3.new(tp.X, tp.Y + (State.alturaCombate or 8), tp.Z)
		local d3 = (punto - hrp.Position).Magnitude

		if d3 > 14 then
			Combat.enRango = false
			if d3 > 150 then
				goToGround(tp)
			else
				goTo(punto)
			end
		else
			goTo(punto)
			Combat.enRango = true
		end

		local niv = nivelesJefe[Boss.enemy.name]
		status(string.format("JEFE · %s [%s] · HP %d · %d m", Boss.enemy.name,
			niv and tostring(niv) or "?", math.floor(Boss.enemy.hum.Health), math.floor(d3)))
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
		goTo(spawn.pos + Vector3.new(0, 12, 0))
		status(string.format("Buscando jefe %s · %d m", spawn.name, math.floor(dSpawn)))
	else
		Boss.arrived = nil
		goToGround(spawn.pos)
		status(string.format("Yendo al jefe %s · %d m", spawn.name, math.floor(dSpawn)))
	end
end

--// ---------- ESP (bloque aislado) ----------
local updateESP, limpiarFrutas, limpiarIslas, clearESP
do
	local espFolder = nil
	local espLabels = {}
	local islaLabels = {}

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

--// ---------- interfaz (bloque aislado) ----------
local gui, main, mainW, mainH, clampPanel, statusLabel, minBtn, tabsBar, content
local diagLabel, weaponDrop, islandDrop, travelToggle
local minimized = false

do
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

	gui = Instance.new("ScreenGui")
	gui.Name = "KAB_v71"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 999999
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = PG

	main = Instance.new("Frame")
	main.Size = UDim2.fromOffset(mainW, mainH)
	main.AnchorPoint = Vector2.new(0, 0)
	main.Position = UDim2.fromOffset(
		math.max(4, math.floor((camVp.X - mainW) / 2)),
		math.max(4, math.floor((camVp.Y - mainH) / 2))
	)
	main.BackgroundColor3 = COL.bg
	main.BorderSizePixel = 0
	main.Parent = gui
	corner(main, 14)
	stroke(main, COL.accent, 1.4, 0.25)

	clampPanel = function(w, h)
		local vp = (WS.CurrentCamera and WS.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
		w = w or main.AbsoluteSize.X
		h = h or main.AbsoluteSize.Y
		local x = math.clamp(main.Position.X.Offset, 0, math.max(0, vp.X - w))
		local y = math.clamp(main.Position.Y.Offset, 0, math.max(0, vp.Y - h))
		main.Position = UDim2.fromOffset(x, y)
	end

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 42)
	header.BackgroundColor3 = Color3.fromRGB(16, 21, 34)
	header.BorderSizePixel = 0
	header.Parent = main
	corner(header, 14)

	local dragBar = Instance.new("TextButton")
	dragBar.Size = UDim2.new(1, -84, 1, 0)
	dragBar.BackgroundTransparency = 1
	dragBar.Text = ""
	dragBar.AutoButtonColor = false
	dragBar.ZIndex = 1
	dragBar.Parent = header

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -100, 1, 0)
	title.Position = UDim2.fromOffset(16, 0)
	title.BackgroundTransparency = 1
	title.Text = "KAB HUB v7.1"
	title.TextColor3 = COL.text
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 16
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 2
	title.Parent = header

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(30, 30)
	closeBtn.AnchorPoint = Vector2.new(1, 0.5)
	closeBtn.Position = UDim2.new(1, -8, 0.5, 0)
	closeBtn.BackgroundColor3 = COL.red
	closeBtn.Text = "X"
	closeBtn.TextColor3 = COL.text
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 13
	closeBtn.AutoButtonColor = false
	closeBtn.ZIndex = 3
	closeBtn.Parent = header
	corner(closeBtn, 8)

	minBtn = Instance.new("TextButton")
	minBtn.Size = UDim2.fromOffset(30, 30)
	minBtn.AnchorPoint = Vector2.new(1, 0.5)
	minBtn.Position = UDim2.new(1, -44, 0.5, 0)
	minBtn.BackgroundColor3 = COL.card
	minBtn.Text = "-"
	minBtn.TextColor3 = COL.text
	minBtn.Font = Enum.Font.GothamBold
	minBtn.TextSize = 18
	minBtn.AutoButtonColor = false
	minBtn.ZIndex = 3
	minBtn.Parent = header
	corner(minBtn, 8)

	tabsBar = Instance.new("ScrollingFrame")
	tabsBar.Size = UDim2.new(0, 132, 1, -84)
	tabsBar.Position = UDim2.fromOffset(10, 50)
	tabsBar.BackgroundColor3 = Color3.fromRGB(16, 21, 34)
	tabsBar.BorderSizePixel = 0
	tabsBar.ScrollBarThickness = 2
	tabsBar.CanvasSize = UDim2.new(0, 0, 0, 0)
	tabsBar.AutomaticCanvasSize = Enum.AutomaticSize.Y
	tabsBar.Parent = main
	corner(tabsBar, 10)

	local tabPad = Instance.new("UIPadding")
	tabPad.PaddingTop = UDim.new(0, 8)
	tabPad.PaddingLeft = UDim.new(0, 8)
	tabPad.PaddingRight = UDim.new(0, 8)
	tabPad.PaddingBottom = UDim.new(0, 8)
	tabPad.Parent = tabsBar

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.Padding = UDim.new(0, 6)
	tabLayout.Parent = tabsBar

	content = Instance.new("Frame")
	content.Size = UDim2.new(1, -160, 1, -84)
	content.Position = UDim2.fromOffset(150, 50)
	content.BackgroundColor3 = Color3.fromRGB(16, 21, 34)
	content.BorderSizePixel = 0
	content.ClipsDescendants = true
	content.Parent = main
	corner(content, 10)
	stroke(content, COL.stroke, 1, 0.5)

	statusLabel = Instance.new("TextLabel")
	statusLabel.Size = UDim2.new(1, -24, 0, 22)
	statusLabel.Position = UDim2.new(0, 12, 1, -28)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Text = "Listo"
	statusLabel.TextColor3 = COL.gold
	statusLabel.Font = Enum.Font.GothamBold
	statusLabel.TextSize = 11
	statusLabel.TextXAlignment = Enum.TextXAlignment.Left
	statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
	statusLabel.Parent = main

	status = function(t)
		if statusLabel and statusLabel.Parent then
			statusLabel.Text = tostring(t)
		end
	end

	local modal = Instance.new("Frame")
	modal.Name = "KAB_Modal"
	modal.Size = UDim2.fromScale(1, 1)
	modal.BackgroundColor3 = Color3.new(0, 0, 0)
	modal.BackgroundTransparency = 0.45
	modal.BorderSizePixel = 0
	modal.Visible = false
	modal.Active = true
	modal.ZIndex = 60
	modal.Parent = gui

	local mbox = Instance.new("Frame")
	mbox.Size = UDim2.fromOffset(320, 160)
	mbox.AnchorPoint = Vector2.new(0.5, 0.5)
	mbox.Position = UDim2.fromScale(0.5, 0.5)
	mbox.BackgroundColor3 = Color3.fromRGB(16, 21, 34)
	mbox.BorderSizePixel = 0
	mbox.ZIndex = 61
	mbox.Parent = modal
	corner(mbox, 12)
	stroke(mbox, COL.accent, 1.2, 0.3)

	local mtext = Instance.new("TextLabel")
	mtext.Size = UDim2.new(1, -32, 0, 76)
	mtext.Position = UDim2.fromOffset(16, 14)
	mtext.BackgroundTransparency = 1
	mtext.Text = "¿Estás seguro que deseas eliminar el script de la pantalla?"
	mtext.TextColor3 = COL.text
	mtext.Font = Enum.Font.GothamSemibold
	mtext.TextSize = 14
	mtext.TextWrapped = true
	mtext.TextXAlignment = Enum.TextXAlignment.Center
	mtext.ZIndex = 62
	mtext.Parent = mbox

	local siBtn = Instance.new("TextButton")
	siBtn.Size = UDim2.new(0.5, -24, 0, 40)
	siBtn.Position = UDim2.new(0, 16, 1, -54)
	siBtn.BackgroundColor3 = COL.red
	siBtn.Text = "Confirmar"
	siBtn.TextColor3 = COL.text
	siBtn.Font = Enum.Font.GothamBold
	siBtn.TextSize = 14
	siBtn.AutoButtonColor = false
	siBtn.ZIndex = 62
	siBtn.Parent = mbox
	corner(siBtn, 8)

	local noBtn = Instance.new("TextButton")
	noBtn.Size = UDim2.new(0.5, -24, 0, 40)
	noBtn.Position = UDim2.new(0.5, 8, 1, -54)
	noBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 78)
	noBtn.Text = "Cancelar"
	noBtn.TextColor3 = COL.text
	noBtn.Font = Enum.Font.GothamBold
	noBtn.TextSize = 14
	noBtn.AutoButtonColor = false
	noBtn.ZIndex = 62
	noBtn.Parent = mbox
	corner(noBtn, 8)

	local function mostrarModal(v)
		modal.Visible = v and true or false
	end

	siBtn.MouseButton1Click:Connect(function()
		if getgenv().KAB_Unload then getgenv().KAB_Unload() end
	end)

	noBtn.MouseButton1Click:Connect(function()
		mostrarModal(false)
	end)

	closeBtn.MouseButton1Click:Connect(function()
		mostrarModal(true)
	end)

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
			local w = main.AbsoluteSize.X
			local h = main.AbsoluteSize.Y
			local x = math.clamp(startPos.X.Offset + d.X, 0, math.max(0, vp.X - w))
			local y = math.clamp(startPos.Y.Offset + d.Y, 0, math.max(0, vp.Y - h))
			main.Position = UDim2.fromOffset(x, y)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	local pages, tabButtons = {}, {}
	local activeTab = nil

	local function selectTab(name)
		activeTab = name
		for k, p in pairs(pages) do p.Visible = (k == name) end
		for k, b in pairs(tabButtons) do
			b.BackgroundColor3 = (k == name) and Color3.fromRGB(30, 45, 78) or Color3.fromRGB(20, 26, 40)
		end
	end

	local function addTab(name)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, 0, 0, 34)
		b.BackgroundColor3 = Color3.fromRGB(20, 26, 40)
		b.Text = name
		b.TextColor3 = COL.text
		b.Font = Enum.Font.GothamBold
		b.TextSize = 12
		b.AutoButtonColor = false
		b.Parent = tabsBar
		corner(b, 8)

		local page = Instance.new("ScrollingFrame")
		page.Size = UDim2.fromScale(1, 1)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 4
		page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Visible = false
		page.Parent = content

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 10)
		pad.PaddingBottom = UDim.new(0, 34)
		pad.PaddingLeft = UDim.new(0, 10)
		pad.PaddingRight = UDim.new(0, 10)
		pad.Parent = page

		local lay = Instance.new("UIListLayout")
		lay.Padding = UDim.new(0, 8)
		lay.Parent = page

		pages[name] = page
		tabButtons[name] = b
		b.MouseButton1Click:Connect(function() selectTab(name) end)
		return page
	end

	local function addHeader(parent, text)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, 0, 0, 16)
		l.BackgroundTransparency = 1
		l.Text = text
		l.TextColor3 = COL.gold
		l.Font = Enum.Font.GothamBlack
		l.TextSize = 11
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.Parent = parent
		return l
	end

	local function addToggle(parent, t, desc, callback)
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 0, 54)
		card.BackgroundColor3 = COL.card
		card.BorderSizePixel = 0
		card.Parent = parent
		corner(card, 8)
		local line = stroke(card, COL.stroke, 1, 0.5)

		local tl = Instance.new("TextLabel")
		tl.Size = UDim2.new(1, -80, 0, 18)
		tl.Position = UDim2.fromOffset(12, 8)
		tl.BackgroundTransparency = 1
		tl.Text = t
		tl.TextColor3 = COL.text
		tl.Font = Enum.Font.GothamBold
		tl.TextSize = 13
		tl.TextXAlignment = Enum.TextXAlignment.Left
		tl.Parent = card

		local dl = Instance.new("TextLabel")
		dl.Size = UDim2.new(1, -80, 0, 26)
		dl.Position = UDim2.fromOffset(12, 26)
		dl.BackgroundTransparency = 1
		dl.Text = desc
		dl.TextColor3 = COL.dim
		dl.Font = Enum.Font.Gotham
		dl.TextSize = 10
		dl.TextWrapped = true
		dl.TextXAlignment = Enum.TextXAlignment.Left
		dl.Parent = card

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(46, 24)
		btn.AnchorPoint = Vector2.new(1, 0.5)
		btn.Position = UDim2.new(1, -12, 0.5, 0)
		btn.BackgroundColor3 = Color3.fromRGB(45, 55, 76)
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.Parent = card
		corner(btn, 12)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.fromOffset(18, 18)
		knob.AnchorPoint = Vector2.new(0, 0.5)
		knob.Position = UDim2.new(0, 3, 0.5, 0)
		knob.BackgroundColor3 = COL.text
		knob.BorderSizePixel = 0
		knob.Parent = btn
		corner(knob, 9)

		local api = { Value = false }
		function api.Set(v, silent)
			v = v and true or false
			api.Value = v
			TweenService:Create(btn, TweenInfo.new(0.15), {
				BackgroundColor3 = v and COL.green or Color3.fromRGB(45, 55, 76),
			}):Play()
			TweenService:Create(knob, TweenInfo.new(0.15), {
				Position = v and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			}):Play()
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
		local box = Instance.new("Frame")
		box.Size = UDim2.new(1, 0, 0, 36)
		box.BackgroundColor3 = COL.card
		box.BorderSizePixel = 0
		box.ClipsDescendants = true
		box.Parent = parent
		corner(box, 8)
		stroke(box, COL.stroke, 1, 0.45)

		local head = Instance.new("TextButton")
		head.Size = UDim2.new(1, 0, 0, 36)
		head.BackgroundTransparency = 1
		head.Text = ""
		head.Parent = box

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -40, 1, 0)
		label.Position = UDim2.fromOffset(12, 0)
		label.BackgroundTransparency = 1
		label.Text = placeholder
		label.TextColor3 = COL.text
		label.Font = Enum.Font.GothamBold
		label.TextSize = 12
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.Parent = head

		local arrow = Instance.new("TextLabel")
		arrow.Size = UDim2.fromOffset(24, 36)
		arrow.Position = UDim2.new(1, -28, 0, 0)
		arrow.BackgroundTransparency = 1
		arrow.Text = "v"
		arrow.TextColor3 = COL.gold
		arrow.Font = Enum.Font.GothamBold
		arrow.TextSize = 12
		arrow.Parent = head

		local list = Instance.new("ScrollingFrame")
		list.Size = UDim2.new(1, -12, 0, openH - 44)
		list.Position = UDim2.fromOffset(6, 38)
		list.BackgroundTransparency = 1
		list.BorderSizePixel = 0
		list.ScrollBarThickness = 3
		list.CanvasSize = UDim2.new(0, 0, 0, 0)
		list.AutomaticCanvasSize = Enum.AutomaticSize.Y
		list.Parent = box

		local lay = Instance.new("UIListLayout")
		lay.Padding = UDim.new(0, 4)
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Parent = list

		local open = false
		local api = { Value = nil, OnSelect = nil }

		local function setOpen(v)
			open = v
			arrow.Text = v and "^" or "v"
			TweenService:Create(box, TweenInfo.new(0.15), {
				Size = UDim2.new(1, 0, 0, v and openH or 36),
			}):Play()
		end

		head.MouseButton1Click:Connect(function() setOpen(not open) end)

		function api.SetOptions(items)
			for _, ch in ipairs(list:GetChildren()) do
				if ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end
			end
			if #items == 0 then
				local e = Instance.new("TextLabel")
				e.Size = UDim2.new(1, -6, 0, 26)
				e.BackgroundTransparency = 1
				e.Text = "Nada detectado"
				e.TextColor3 = COL.dim
				e.Font = Enum.Font.Gotham
				e.TextSize = 12
				e.TextXAlignment = Enum.TextXAlignment.Left
				e.Parent = list
				return
			end
			for i, item in ipairs(items) do
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, -6, 0, 28)
				b.BackgroundColor3 = Color3.fromRGB(28, 36, 56)
				b.Text = "  " .. item.Text
				b.TextColor3 = COL.text
				b.Font = Enum.Font.GothamMedium
				b.TextSize = 12
				b.TextXAlignment = Enum.TextXAlignment.Left
				b.LayoutOrder = i
				b.Parent = list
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
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 0, 72)
		card.BackgroundColor3 = COL.card
		card.BorderSizePixel = 0
		card.Parent = parent
		corner(card, 8)

		local tl = Instance.new("TextLabel")
		tl.Size = UDim2.new(1, -24, 0, 18)
		tl.Position = UDim2.fromOffset(12, 8)
		tl.BackgroundTransparency = 1
		tl.Text = t
		tl.TextColor3 = COL.text
		tl.Font = Enum.Font.GothamBold
		tl.TextSize = 12
		tl.TextXAlignment = Enum.TextXAlignment.Left
		tl.Parent = card

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -24, 0, 32)
		row.Position = UDim2.fromOffset(12, 32)
		row.BackgroundTransparency = 1
		row.Parent = card

		local lay = Instance.new("UIListLayout")
		lay.FillDirection = Enum.FillDirection.Horizontal
		lay.Padding = UDim.new(0, 6)
		lay.Parent = row

		local btns = {}
		local function apply(key)
			for k, b in pairs(btns) do
				b.BackgroundColor3 = (k == key) and Color3.fromRGB(32, 62, 110) or Color3.fromRGB(24, 30, 46)
			end
			if callback then pcall(callback, key) end
		end
		for _, op in ipairs(options) do
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1 / #options, -6, 1, 0)
			b.BackgroundColor3 = Color3.fromRGB(24, 30, 46)
			b.Text = op.Text
			b.TextColor3 = COL.text
			b.Font = Enum.Font.GothamBold
			b.TextSize = 11
			b.AutoButtonColor = false
			b.Parent = row
			corner(b, 7)
			btns[op.Key] = b
			b.MouseButton1Click:Connect(function() apply(op.Key) end)
		end
		return apply
	end

	--// pestañas
	local farmPage = addTab("Farmeo")
	addHeader(farmPage, "ARMA")
	weaponDrop = addDropdown(farmPage, "Elegir arma", 150)
	weaponDrop.OnSelect = function(_, text)
		State.weapon = text
		ensureWeapon()
	end
	addHeader(farmPage, "FARMEO")
	local farmToggle = addToggle(farmPage, "Farmeo automático",
		"Detecta el Sea, elige el mob real de tu nivel y toma la misión.",
		function(v)
			if v then
				State.mode = "farm"
				startFly()
				refreshSpawns()
				refrescarNPCQuests()
				Quest.entry = nil
				Quest.spawnObj = nil
				Quest.obj = nil
				Quest.objAt = 0
				Quest.fase = "tomar"
				Quest.ultimoIntento = 0
				Quest.ultimoCobro = 0
				Quest.meta = 8
				Quest.estado = "iniciando"
				Quest.sinBajas = 0
				Quest.prevBajas = 0
				Quest.confirmada = false
				Quest.npcAt = 0
				Quest.npcUlt = 0
				Quest.npcSub = 0
				Quest.fallos = 0
				Quest.adoptar = true
				Quest.sea = seaActual()
				Farm.enemy = nil
				Farm.filtro = ""
				Farm.contar = false
				reiniciarBajas()
				if State.autoMin then setMinimized(true) end
				status("Farmeo activado")
			else
				if State.mode == "farm" then State.mode = nil end
				Combat.enRango = false
				Farm.contar = false
				Farm.filtro = ""
				Quest.estado = "off"
				status("Farmeo apagado")
			end
		end)

	addHeader(farmPage, "AUTO JEFES")
	local bossToggle = addToggle(farmPage, "Auto jefes",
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
	}, function(k)
		State.margenJefe = tonumber(k) or 0
	end)
	local infoJefes = Instance.new("TextLabel")
	infoJefes.Size = UDim2.new(1, 0, 0, 40)
	infoJefes.BackgroundColor3 = Color3.fromRGB(16, 21, 34)
	infoJefes.BorderSizePixel = 0
	infoJefes.Text = "Solo ataca jefes con nivel menor o igual al tuyo."
	infoJefes.TextColor3 = COL.dim
	infoJefes.Font = Enum.Font.Gotham
	infoJefes.TextSize = 10
	infoJefes.TextWrapped = true
	infoJefes.TextXAlignment = Enum.TextXAlignment.Left
	infoJefes.Parent = farmPage
	corner(infoJefes, 6)

	addHeader(farmPage, "AUTO FRUTAS")
	local frutaToggle = addToggle(farmPage, "Auto frutas",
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
	local infoFrutas = Instance.new("TextLabel")
	infoFrutas.Size = UDim2.new(1, 0, 0, 54)
	infoFrutas.BackgroundColor3 = Color3.fromRGB(16, 21, 34)
	infoFrutas.BorderSizePixel = 0
	infoFrutas.Text = "Busca frutas tiradas en todo el mar (sea 1, 2 o 3), vuela a la más cercana y la toca para recogerla."
	infoFrutas.TextColor3 = COL.dim
	infoFrutas.Font = Enum.Font.Gotham
	infoFrutas.TextSize = 10
	infoFrutas.TextWrapped = true
	infoFrutas.TextXAlignment = Enum.TextXAlignment.Left
	infoFrutas.Parent = farmPage
	corner(infoFrutas, 6)

	local chestPage = addTab("Cofres")
	addHeader(chestPage, "COFRES")
	local chestToggle = addToggle(chestPage, "Auto cofres",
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
	local infoCofres = Instance.new("TextLabel")
	infoCofres.Size = UDim2.new(1, 0, 0, 54)
	infoCofres.BackgroundColor3 = Color3.fromRGB(16, 21, 34)
	infoCofres.BorderSizePixel = 0
	infoCofres.Text = "Solo cofres reales (Chest/Cofre). Si un cofre no responde al primer toque, se pega a él y reintenta."
	infoCofres.TextColor3 = COL.dim
	infoCofres.Font = Enum.Font.Gotham
	infoCofres.TextSize = 10
	infoCofres.TextWrapped = true
	infoCofres.TextXAlignment = Enum.TextXAlignment.Left
	infoCofres.Parent = chestPage
	corner(infoCofres, 6)

	local espPage = addTab("ESP")
	addHeader(espPage, "FRUTAS")
	local espFrutas = addToggle(espPage, "ESP de frutas",
		"Muestra las frutas tiradas en todo el mar con nombre y distancia.",
		function(v)
			State.esp = v
			if not v then limpiarFrutas() end
		end)
	addHeader(espPage, "ISLAS")
	local espIslas = addToggle(espPage, "ESP de islas",
		"Muestra todas las islas del mar con su distancia.",
		function(v)
			State.espIslas = v
			if not v then limpiarIslas() end
		end)

	local tpPage = addTab("Teleport")
	addHeader(tpPage, "ISLAS")
	islandDrop = addDropdown(tpPage, "Elegir destino", 170)
	islandDrop.OnSelect = function(_, text)
		for _, isl in ipairs(Scan.islands) do
			if isl.name == text then
				State.travelPos = isl.pos + Vector3.new(0, 30, 0)
				break
			end
		end
	end
	addHeader(tpPage, "TELETRANSPORTE")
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
	addHeader(setPage, "VUELO")
	addSegment(setPage, "Velocidad", {
		{ Key = "low", Text = "Lenta" },
		{ Key = "mid", Text = "Normal" },
		{ Key = "high", Text = "Rápida" },
	}, function(k)
		State.speed = ({ low = 90, mid = 170, high = 260 })[k]
	end)
	addSegment(setPage, "Altura", {
		{ Key = "low", Text = "Baja" },
		{ Key = "mid", Text = "Normal" },
		{ Key = "high", Text = "Alta" },
	}, function(k)
		State.altura = ({ low = 18, mid = 45, high = 90 })[k]
	end)
	addSegment(setPage, "Altura de combate", {
		{ Key = "low", Text = "5" },
		{ Key = "mid", Text = "8" },
		{ Key = "high", Text = "12" },
	}, function(k)
		State.alturaCombate = ({ low = 5, mid = 8, high = 12 })[k]
	end)
	addHeader(setPage, "COMBATE")
	addToggle(setPage, "Usar habilidades Z/X/C/V",
		"Apagado por defecto: el farm golpea por remoto, como el juego.",
		function(v) State.skills = v end)
	addHeader(setPage, "DIAGNÓSTICO")
	diagLabel = Instance.new("TextLabel")
	diagLabel.Size = UDim2.new(1, 0, 0, 300)
	diagLabel.BackgroundColor3 = Color3.fromRGB(16, 21, 34)
	diagLabel.BorderSizePixel = 0
	diagLabel.Text = "midiendo..."
	diagLabel.TextColor3 = COL.dim
	diagLabel.Font = Enum.Font.Code
	diagLabel.TextSize = 10
	diagLabel.TextWrapped = true
	diagLabel.TextXAlignment = Enum.TextXAlignment.Left
	diagLabel.TextYAlignment = Enum.TextYAlignment.Top
	diagLabel.Parent = setPage
	corner(diagLabel, 6)

	selectTab("Farmeo")
end

--// ---------- atacante ----------
task.spawn(function()
	while running do
		task.wait(CONFIG.AtaqueCada)
		if Combat.enRango and (State.mode == "farm" or State.mode == "boss") then
			local _, hrp = getChar()
			if hrp then
				atacarZona(hrp.Position, CONFIG.RadioAtaque,
					(State.mode == "farm") and (Farm.filtro or "") or nil)
			end
		end
	end
end)

--// ---------- bucle principal ----------
local nextScan = { enemies = 0, spawns = 0, fruits = 0, islands = 0, diag = 0 }
local refreshWeaponsAt = 0
local weaponSig = ""

local function refreshWeaponList()
	local items, frutas, names = {}, {}, {}
	local c = LP.Character
	local bp = LP:FindFirstChild("Backpack")
	for _, cont in ipairs({ c, bp }) do
		if cont then
			for _, t in ipairs(cont:GetChildren()) do
				if t:IsA("Tool") then
					table.insert(items, { Text = t.Name, Value = t.Name })
					table.insert(names, t.Name)
					local tip = string.lower(tostring(t.ToolTip or ""))
					if string.find(tip, "fruit", 1, true) then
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
		local items = {}
		for _, isl in ipairs(Scan.islands) do
			table.insert(items, { Text = isl.name, Value = isl.name })
		end
		if #items > 0 then islandDrop.SetOptions(items) end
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
		pcall(questTick)
	elseif State.mode == "boss" then
		pcall(bossTick)
	elseif State.mode == "frutas" then
		pcall(frutaTick)
	elseif State.mode == "chests" then
		pcall(chestTick)
	elseif State.mode == "travel" then
		pcall(travelTick)
	elseif Fly.on then
		Combat.enRango = false
		stopFly()
	end

	if now >= nextScan.diag then
		nextScan.diag = now + 1
		local npcD = "-"
		local dst = "-"
		if Quest.entry then
			local _, h = getChar()
			if h then
				npcD = string.format("%d m", math.floor((Quest.entry.q - h.Position).Magnitude))
			end
			local d = Quest.entry.q
			dst = string.format("%d, %d, %d", math.floor(d.X), math.floor(d.Y), math.floor(d.Z))
		end
		local npcQ = "-"
		local _, hh = getChar()
		if hh then
			local q, dq = npcQuestCerca(hh.Position)
			if q then
				npcQ = string.format("%s · %d m", q.model.Name, math.floor(dq))
			end
		end
		diagLabel.Text = string.format(
			"Nivel: %s\nMar: %d\nEnemigos: %d\nSpawns: %d\nIslas: %d\nModo: %s\nFase: %s\nMisión: %s\nNivel misión: %d\nBajas: %d/%d\nCobros: %d\nNPC quest: %s\nDestino: %s\nCommF: %s\nRemotos: %s\nVuelo: %s\nError: %s",
			tostring(playerLevel()), seaActual(), #Scan.enemies, #Scan.spawns,
			#Scan.islands, tostring(State.mode),
			tostring(Quest.fase),
			(Quest.entry and (Quest.entry.name ~= ""
				and string.format("%s #%d · %s", Quest.entry.name, Quest.entry.idx, Quest.entry.mob)
				or ("[diálogo] " .. Quest.entry.mob)) or "-"),
			(Quest.entry and Quest.entry.lv or 0),
			Bajas.n, Quest.meta,
			Quest.recompensas,
			npcQ,
			dst,
			CommF and "OK" or "FALTA",
			(regAtk and regHit) and "OK" or "FALTAN",
			Fly.on and "activo" or "off",
			lastError
		)
	end
end

task.spawn(function()
	while running do
		task.wait(0.1)
		local ok, err = pcall(tick)
		if not ok then
			lastError = tostring(err)
			status("Error: " .. lastError)
		end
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
	Quest.fase = "tomar"
	Quest.obj = nil
	Quest.objAt = 0
	Quest.confirmada = false
	Quest.npcAt = 0
	Quest.npcUlt = 0
	Quest.npcSub = 0
	Quest.fallos = 0
	Quest.adoptar = true
	Quest.sinBajas = 0
	Quest.prevBajas = 0
	Farm.enemy = nil
	Farm.filtro = ""
	Farm.contar = false
	reiniciarBajas()
	if State.mode then startFly() end
end)

--// ---------- minimizar / cerrar ----------
setMinimized = function(v)
	minimized = v and true or false
	tabsBar.Visible = not minimized
	content.Visible = not minimized
	statusLabel.Visible = not minimized
	main.Size = minimized and UDim2.fromOffset(mainW, 42) or UDim2.fromOffset(mainW, mainH)
	minBtn.Text = minimized and "+" or "-"
	clampPanel(mainW, minimized and 42 or mainH)
end
minBtn.MouseButton1Click:Connect(function() setMinimized(not minimized) end)

getgenv().KAB_Unload = function()
	running = false
	pcall(stopFly)
	pcall(clearESP)
	if gui and gui.Parent then gui:Destroy() end
	getgenv().KAB_Unload = nil
end

status("KAB HUB v7.1 cargado")
