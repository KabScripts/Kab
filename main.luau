--// KAB HUB v5.0 · Blox Fruits · archivo único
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
	Grupo = 45, RadioAtaque = 22,
	Aceleracion = 900,
	EsperaSpawn = 30,
	ToleranciaNivel = 3,
	QuestCada = 1.5,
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
local Scan = { enemies = {}, spawns = {}, chests = {}, fruits = {}, islands = {} }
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
local Fly = {
	on = false,
	pos = Vector3.zero,
	vel = Vector3.zero,
	target = nil,
	dir = Vector3.new(0, 0, -1),
	saved = 16,
	noclipConn = nil,
	lastGround = nil,
	lastGroundAt = 0,
	lastGroundPos = nil,
}

local function aplicarNoclip(p)
	if p:IsA("BasePart") then
		p.CanCollide = false
	end
end

local function mantenerNoclip(char)
	if Fly.noclipConn then
		pcall(function() Fly.noclipConn:Disconnect() end)
		Fly.noclipConn = nil
	end
	if not char then return end
	for _, p in ipairs(char:GetDescendants()) do
		aplicarNoclip(p)
	end
	Fly.noclipConn = char.DescendantAdded:Connect(aplicarNoclip)
end

local function groundAtCached(pos)
	local ahora = os.clock()
	if Fly.lastGroundPos and ahora - Fly.lastGroundAt < 1 then
		local a = Vector3.new(pos.X, 0, pos.Z)
		local b = Vector3.new(Fly.lastGroundPos.X, 0, Fly.lastGroundPos.Z)
		if (a - b).Magnitude < 25 then
			return Fly.lastGround
		end
	end
	local g = groundAt(pos)
	Fly.lastGround, Fly.lastGroundAt, Fly.lastGroundPos = g, ahora, pos
	return g
end

local function startFly()
	if Fly.on then return end
	local c, hrp, hum = getChar()
	if not c then return end
	Fly.on = true
	Fly.pos = hrp.Position
	Fly.vel = Vector3.zero
	Fly.target = hrp.Position
	local look = hrp.CFrame.LookVector
	Fly.dir = Vector3.new(look.X, 0, look.Z)
	if Fly.dir.Magnitude < 0.01 then
		Fly.dir = Vector3.new(0, 0, -1)
	else
		Fly.dir = Fly.dir.Unit
	end
	Fly.saved = (hum.WalkSpeed > 0 and hum.WalkSpeed) or 16
	hum.WalkSpeed = 0
	hum.AutoRotate = false
	hum.PlatformStand = true
	hrp.CanCollide = false
	hrp.Anchored = true
	for _, p in ipairs(c:GetDescendants()) do
		if p:IsA("BasePart") then p.CanCollide = false end
	end
	mantenerNoclip(c)
end

local function landHere()
	local c, hrp = getChar()
	if not hrp then return end
	local pos = hrp.Position
	local g = groundAt(pos)
	if g and (pos.Y - g.Y) <= 600 then
		hrp.CFrame = CFrame.new(g + Vector3.new(0, 3.5, 0))
	end
end

local function stopFly()
	if not Fly.on then return end
	Fly.on = false
	Fly.target = nil
	Fly.vel = Vector3.zero
	if Fly.noclipConn then
		pcall(function() Fly.noclipConn:Disconnect() end)
		Fly.noclipConn = nil
	end
	local c, hrp, hum = getChar()
	if hrp then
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

local function goTo(pos)
	if not Fly.on then startFly() end
	Fly.target = pos
end

local function goToGround(pos)
	local g = groundAtCached(pos)
	local baseY = pos.Y
	if g and math.abs(g.Y - pos.Y) < 200 then baseY = g.Y end
	goTo(Vector3.new(pos.X, baseY + State.altura, pos.Z))
end

local flyConn = RunService.RenderStepped:Connect(function(dtBruto)
	if not Fly.on then return end
	local c, hrp = getChar()
	if not hrp then return end

	local dt = math.clamp(dtBruto, 0.008, 0.05)
	local t = Fly.target or Fly.pos
	local delta = t - Fly.pos
	local dist = delta.Magnitude
	local speed = State.speed or 170

	local desVel = Vector3.zero
	if dist > 0.8 then
		local frenado = math.clamp(dist / 45, 0.12, 1)
		desVel = delta.Unit * (speed * frenado)
	end

	local diff = desVel - Fly.vel
	local maxDelta = CONFIG.Aceleracion * dt
	if diff.Magnitude > maxDelta then
		diff = diff.Unit * maxDelta
	end
	Fly.vel = Fly.vel + diff
	if Fly.vel.Magnitude > CONFIG.FlyMax then
		Fly.vel = Fly.vel.Unit * CONFIG.FlyMax
	end

	if dist > 0.01 then
		local antes = dist
		Fly.pos = Fly.pos + Fly.vel * dt
		if (t - Fly.pos).Magnitude > antes then
			Fly.pos = t
			Fly.vel = Vector3.zero
		end
	else
		Fly.pos = t
		Fly.vel = Vector3.zero
	end

	local plano = Vector3.new(Fly.vel.X, 0, Fly.vel.Z)
	if plano.Magnitude > 2 then
		local want = plano.Unit
		local a = 1 - math.exp(-dt * 9)
		Fly.dir = Fly.dir:Lerp(want, a)
		if Fly.dir.Magnitude > 0.001 then Fly.dir = Fly.dir.Unit end
	end

	hrp.CFrame = CFrame.lookAt(Fly.pos, Fly.pos + Fly.dir)
end)

--// ---------- escaneo ----------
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
			if o:IsA("Folder") then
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
	local excluir = { "quest", "giver", "shop", "vendor", "merchant", "alchemist", "blacksmith", "npc" }
	local function valido(m)
		local n = string.lower(m.Name)
		for _, w in ipairs(excluir) do
			if string.find(n, w, 1, true) then return false end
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
						level = levelOf(m), boss = esJefe(m) })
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

local looted = setmetatable({}, { __mode = "k" })
local lootedPos = {}
local LOOT_TTL = 120
local CHEST_WORDS = { "chest", "cofre", "crate", "treasure" }

local function clavePos(pos)
	return string.format("%d,%d,%d", math.floor(pos.X / 4), math.floor(pos.Y / 4), math.floor(pos.Z / 4))
end

local function isChestName(n)
	n = string.lower(tostring(n))
	for _, w in ipairs(CHEST_WORDS) do
		if string.find(n, w, 1, true) then return true end
	end
	return false
end

local function esCarpetaCofre(p)
	if not p then return false end
	return p.Name == "ChestModels" or p.Name == "Chests" or p.Name == "Cofres"
end

local function modeloCofreDe(parte)
	local node = parte
	for _ = 1, 6 do
		if not node or node == WS then break end
		if esCarpetaCofre(node.Parent) then return node end
		if node:IsA("Model") and isChestName(node.Name) then return node end
		node = node.Parent
	end
	return nil
end

local function chestEntry(model, part)
	if not part or not part:IsA("BasePart") then return nil end
	if not model or model:IsDescendantOf(LP) then return nil end
	return {
		model = model,
		part = part,
		pos = part.Position,
		prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true),
		click = model:FindFirstChildWhichIsA("ClickDetector", true),
	}
end

local chestDeepAt = 0

local function refreshChests()
	local out, seen = {}, {}
	local function add(model, part)
		if not model or seen[model] then return end
		local e = chestEntry(model, part)
		if e then
			seen[model] = true
			table.insert(out, e)
		end
	end
	for _, n in ipairs({ "ChestModels", "Chests", "Cofres", "Chest", "Treasure" }) do
		local f = WS:FindFirstChild(n)
		if f then
			for _, o in ipairs(f:GetChildren()) do
				if o:IsA("BasePart") then
					add(o, o)
				else
					add(o, o:FindFirstChildWhichIsA("BasePart", true))
				end
			end
		end
	end
	if #out == 0 and os.clock() >= chestDeepAt then
		chestDeepAt = os.clock() + 12
		local count = 0
		for _, o in ipairs(WS:GetDescendants()) do
			count = count + 1
			if count > 120000 then break end
			if (o:IsA("Model") or o:IsA("BasePart")) and isChestName(o.Name) then
				local part
				if o:IsA("BasePart") then
					part = o
				else
					part = o:FindFirstChildWhichIsA("BasePart", true)
				end
				add(o, part)
			end
		end
	end
	if #out > 0 or #Scan.chests == 0 then
		Scan.chests = out
	end
end

local function cofreYaAbierto(model, pos)
	if model and looted[model] then return true end
	if pos then
		local t = lootedPos[clavePos(pos)]
		if t and os.clock() - t < LOOT_TTL then return true end
	end
	return false
end

local function nearbyChest(radius)
	local _, hrp = getChar()
	if not hrp then return nil end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { LP.Character }
	local parts = WS:GetPartBoundsInRadius(hrp.Position, radius, params)
	local best, bestD = nil, math.huge
	for _, p in ipairs(parts) do
		local modelo = modeloCofreDe(p)
		if modelo and not cofreYaAbierto(modelo, p.Position) then
			local d = (p.Position - hrp.Position).Magnitude
			if d < bestD then
				local e = chestEntry(modelo, p)
				if e then
					bestD = d
					best = e
				end
			end
		end
	end
	return best, bestD
end

local FRUIT_WORDS = { "fruit", "fruta" }

local function isFruitName(n)
	n = string.lower(tostring(n))
	for _, w in ipairs(FRUIT_WORDS) do
		if string.find(n, w, 1, true) then return true end
	end
	return false
end

local function fruitPart(o)
	local h = o:FindFirstChild("Handle")
	if h and h:IsA("BasePart") then return h end
	if o:IsA("BasePart") then return o end
	return o:FindFirstChildWhichIsA("BasePart", true)
end

local function refreshFruits()
	local out, seen = {}, {}
	local function add(o)
		if seen[o] then return end
		local part = fruitPart(o)
		if not part then return end
		seen[o] = true
		table.insert(out, { model = o, part = part, pos = part.Position, name = o.Name })
	end
	for _, o in ipairs(WS:GetChildren()) do
		local clase = o.ClassName
		if (clase == "Tool" or clase == "Model") and isFruitName(o.Name) then
			local dentro = false
			for _, pl in ipairs(Players:GetPlayers()) do
				if o:IsDescendantOf(pl) then
					dentro = true
					break
				end
			end
			if not dentro and not o:FindFirstChildOfClass("Humanoid") then
				add(o)
			end
		end
	end
	for _, n in ipairs({ "Fruits", "Frutas", "FruitModels", "DroppedFruits" }) do
		local f = WS:FindFirstChild(n)
		if f then
			for _, o in ipairs(f:GetChildren()) do
				add(o)
			end
		end
	end
	Scan.fruits = out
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

local function atacarZona(pos, radio)
	if not pos then return 0 end
	local n = 0
	for _, e in ipairs(Scan.enemies) do
		if e.hrp.Parent and e.hum.Health > 0 then
			if (e.hrp.Position - pos).Magnitude <= radio then
				local parte = e.model:FindFirstChild("Head") or e.hrp
				if golpe(parte) then
					n = n + 1
					if n >= 8 then break end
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

local function nearestEnemy(pos, maxDist, filtro)
	local best, bestD = nil, maxDist or math.huge
	for _, e in ipairs(Scan.enemies) do
		if e.hrp.Parent and e.hum.Health > 0 and (not filtro or filtro(e)) then
			local d = (e.hrp.Position - pos).Magnitude
			if d < bestD then
				best, bestD = e, d
			end
		end
	end
	return best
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
		goToGround(centro)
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

--// ---------- quests ----------
local Quest = {
	on = false,
	estado = "",
	pendiente = nil,
	mob = nil,
	nivelQuest = 0,
	ultimo = 0,
	ultimoReward = 0,
	fallidos = {},
	recompensas = 0,
	error = "",
}

local CommF
do
	local Remotes = RS:FindFirstChild("Remotes")
	CommF = Remotes and Remotes:FindFirstChild("CommF_")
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

-- Tabla de quests. Si alguna falla en tu nivel, usa el campo manual de la pestaña Quests.
local QUESTS = {
	{ 1,    "Bandits",              "Bandit" },
	{ 10,   "Desert Bandits",       "Desert Bandit" },
	{ 20,   "Jungle Pirates",       "Jungle Pirate" },
	{ 30,   "Pirates",              "Pirate" },
	{ 40,   "Marines",              "Marine" },
	{ 60,   "Brutes",               "Brute" },
	{ 75,   "Desert Officers",      "Desert Officer" },
	{ 90,   "Snow Bandits",         "Snow Bandit" },
	{ 100,  "Snow Marines",         "Snow Marine" },
	{ 120,  "Marine Captains",      "Marine Captain" },
	{ 130,  "Fishman",              "Fishman" },
	{ 150,  "Sky Bandits",          "Sky Bandit" },
	{ 175,  "Dark Masters",         "Dark Master" },
	{ 190,  "Prisoners",            "Prisoner" },
	{ 210,  "Dangerous Prisoners",  "Dangerous Prisoner" },
	{ 240,  "Toga Warriors",        "Toga Warrior" },
	{ 260,  "Gladiators",           "Gladiator" },
	{ 275,  "Military Soldiers",    "Military Soldier" },
	{ 300,  "Military Spies",       "Military Spy" },
	{ 325,  "Galley Pirates",       "Galley Pirate" },
	{ 350,  "Galley Captains",      "Galley Captain" },
	{ 375,  "Raiders",              "Raider" },
	{ 400,  "Mercenaries",          "Mercenary" },
	{ 425,  "Frog Fishman",         "Frog Fishman" },
	{ 450,  "Arctic Warriors",      "Arctic Warrior" },
	{ 475,  "Snow Troopers",        "Snow Trooper" },
	{ 500,  "Winter Warriors",      "Winter Warrior" },
	{ 525,  "Lab Subordinates",     "Lab Subordinate" },
	{ 550,  "Horned Warriors",      "Horned Warrior" },
	{ 700,  "Raiders",              "Raider" },
	{ 725,  "Mercenaries",          "Mercenary" },
	{ 750,  "Frog Fishman",         "Frog Fishman" },
	{ 775,  "Arctic Warriors",      "Arctic Warrior" },
	{ 800,  "Snow Troopers",        "Snow Trooper" },
	{ 825,  "Winter Warriors",      "Winter Warrior" },
	{ 850,  "Lab Subordinates",     "Lab Subordinate" },
	{ 875,  "Horned Warriors",      "Horned Warrior" },
	{ 1500, "Pirate Millionaire",   "Pirate Millionaire" },
}

local function questCandidatos(nombre)
	local out, vistos = {}, {}
	local function push(n)
		if n and #n > 1 and not vistos[n] then
			vistos[n] = true
			table.insert(out, n)
		end
	end
	push(nombre)
	if nombre:sub(-1) == "s" then push(nombre:sub(1, -2)) end
	push(nombre .. "s")
	if nombre:sub(-1) == "y" then push(nombre:sub(1, -2) .. "ies") end
	return out
end

local function questDeNivel(nivel)
	local mejor = nil
	for _, q in ipairs(QUESTS) do
		if q[1] <= nivel and (not mejor or q[1] > mejor[1]) then
			mejor = q
		end
	end
	return mejor
end

local function questTick()
	if not Quest.on then return end
	local ahora = os.clock()
	if ahora - Quest.ultimo < CONFIG.QuestCada then return end
	Quest.ultimo = ahora

	local estado = invokeCommF("CheckQuest")
	if type(estado) ~= "string" then
		Quest.error = "CommF_ no responde"
		return
	end
	Quest.estado = estado

	if Quest.pendiente then
		if estado == "Ready" then
			Quest.mob = Quest.pendiente.mob
			Quest.nivelQuest = Quest.pendiente.nivel
			Quest.pendiente = nil
			Quest.error = ""
			status("Quest activa: " .. tostring(Quest.mob))
		elseif estado == "Start" then
			local nombre = Quest.pendiente.nombre
			Quest.fallidos[normalizar(nombre)] = true
			Quest.pendiente = nil
			Quest.error = "rechazada: " .. nombre
		end
	end

	if estado == "Reward" then
		if ahora - Quest.ultimoReward > 1.2 then
			Quest.ultimoReward = ahora
			invokeCommF("Reward")
			Quest.recompensas = Quest.recompensas + 1
			status("Recompensa cobrada · total " .. Quest.recompensas)
		end
		return
	end

	if estado == "Ready" then return end

	if Quest.pendiente then return end

	local q = questDeNivel(playerLevel())
	if not q then
		Quest.error = "sin quest para nivel " .. tostring(playerLevel())
		return
	end

	for _, nombre in ipairs(questCandidatos(q[2])) do
		if not Quest.fallidos[normalizar(nombre)] then
			local res = invokeCommF("StartQuest", nombre, q[1])
			if res ~= nil then
				Quest.pendiente = { nombre = nombre, nivel = q[1], mob = q[3] }
				Quest.error = ""
				return
			end
			Quest.fallidos[normalizar(nombre)] = true
		end
	end
	Quest.error = "no se pudo iniciar quest nivel " .. tostring(q[1])
end

--// ---------- módulos ----------
local spawnSkip = {}
local Farm = { spawn = nil, enemy = nil, arrived = nil }

local function mismoSpawn(e, spawn)
	if not spawn then return true end
	if not e.name or not spawn.name then return false end
	local a = normalizar(e.name)
	local b = normalizar(spawn.name)
	if a ~= b and not a:find(b, 1, true) and not b:find(a, 1, true) then
		return false
	end
	if e.level and spawn.level and math.abs(e.level - spawn.level) > CONFIG.ToleranciaNivel then
		return false
	end
	return true
end

local function spawnCoincide(s, mob)
	if not mob then return true end
	local ns = normalizar(s.name)
	local nm = normalizar(mob)
	return ns == nm or ns:find(nm, 1, true) == 1
end

local function pickSpawn()
	local lvl = playerLevel()
	local _, hrp = getChar()
	local ahora = os.clock()
	local best, bestScore = nil, nil
	for _, s in ipairs(Scan.spawns) do
		local skip = spawnSkip[s.key]
		if s.level <= lvl + CONFIG.Margen and not s.boss and (not skip or ahora > skip) then
			local d = hrp and (s.pos - hrp.Position).Magnitude or 0
			local score = s.level * 100000 - d
			if not bestScore or score > bestScore then
				best, bestScore = s, score
			end
		end
	end
	return best
end

local function pickQuestSpawn()
	local _, hrp = getChar()
	local mejor, mejorD = nil, math.huge
	for _, s in ipairs(Scan.spawns) do
		if not s.boss and spawnCoincide(s, Quest.mob) then
			local d = hrp and (s.pos - hrp.Position).Magnitude or 0
			if d < mejorD then
				mejor, mejorD = s, d
			end
		end
	end
	return mejor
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
		local p = hrp.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * math.random(200, 400)
		goToGround(p)
		return
	end
	local a = math.random() * math.pi * 2
	local p = destino.pos + Vector3.new(math.cos(a), 0, math.sin(a)) * math.random(40, 120)
	goToGround(p)
	status("Cambiando de isla · " .. destino.name)
end

local function farmTick()
	local _, hrp = getChar()
	if not hrp then return end
	ensureWeapon()

	if Farm.enemy and (not Farm.enemy.model.Parent or Farm.enemy.hum.Health <= 0) then
		Farm.enemy = nil
		Combat.enRango = false
	end

	if Farm.enemy and Farm.spawn and not mismoSpawn(Farm.enemy, Farm.spawn) then
		Farm.enemy = nil
		Combat.enRango = false
	end

	if Quest.on and Quest.mob and Farm.spawn and not spawnCoincide(Farm.spawn, Quest.mob) then
		Farm.spawn = nil
		Farm.arrived = nil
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
	end
	if not spawn then
		spawn = (Quest.on and pickQuestSpawn()) or pickSpawn()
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
		local filtro = function(e) return mismoSpawn(e, spawn) end
		Farm.enemy = nearestEnemy(hrp.Position, CONFIG.RangoSpawn, filtro)
			or nearestEnemy(spawn.pos, CONFIG.RangoSpawn, filtro)
	end

	if Farm.enemy then
		Farm.arrived = nil
		engage(Farm.enemy)
		status(string.format("%s [%s] · HP %d", Farm.enemy.name,
			tostring(Farm.enemy.level or "?"), math.floor(Farm.enemy.hum.Health)))
		return
	end

	local dSpawn = (spawn.pos - hrp.Position).Magnitude
	if dSpawn < 110 then
		if not Farm.arrived then Farm.arrived = os.clock() end
		if os.clock() - Farm.arrived > CONFIG.EsperaSpawn then
			spawnSkip[spawn.key] = os.clock() + 45
			Farm.spawn = nil
			Farm.arrived = nil
			status("Sin mobs en " .. spawn.name .. " · cambiando")
			return
		end
		goTo(spawn.pos + Vector3.new(0, 12, 0))
		status(string.format("Esperando %s [%s] · %ds", spawn.name, tostring(spawn.level),
			math.floor(CONFIG.EsperaSpawn - (os.clock() - Farm.arrived))))
	else
		Farm.arrived = nil
		goToGround(spawn.pos)
		status(string.format("Yendo a %s [%d] · %d m", spawn.name, spawn.level, math.floor(dSpawn)))
	end
end

--// ---------- cofres ----------
local Cofre = { objetivo = nil, intentos = 0, lock = 0, ignorar = {} }

local function cofreValido(ch)
	if not ch or not ch.model or not ch.model.Parent then return false end
	if not ch.part or not ch.part.Parent then return false end
	if cofreYaAbierto(ch.model, ch.pos) then return false end
	if ch.pos then
		local k = clavePos(ch.pos)
		local hasta = Cofre.ignorar[k]
		if hasta and os.clock() < hasta then return false end
	end
	return true
end

local function marcarAbierto(ch)
	if not ch then return end
	if ch.model then looted[ch.model] = true end
	if ch.pos then lootedPos[clavePos(ch.pos)] = os.clock() end
end

local Islas = { visitadas = {} }
local ultimoScan = 0

local function islaSiguiente(hrp)
	if #Scan.islands == 0 then return nil end
	local lista = {}
	for _, isl in ipairs(Scan.islands) do table.insert(lista, isl) end
	table.sort(lista, function(a, b)
		return (a.pos - hrp.Position).Magnitude < (b.pos - hrp.Position).Magnitude
	end)
	local ahora = os.clock()
	for _, isl in ipairs(lista) do
		local v = Islas.visitadas[isl.name]
		if not v or ahora - v > 240 then return isl end
	end
	for k in pairs(Islas.visitadas) do Islas.visitadas[k] = nil end
	return lista[1]
end

local function abrirCofre(ch)
	local c, hrp = getChar()
	if not hrp then return end

	local prompt = ch.prompt or ch.model:FindFirstChildWhichIsA("ProximityPrompt", true)
	local click = ch.click or ch.model:FindFirstChildWhichIsA("ClickDetector", true)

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
		local partes = { ch.part }
		for _, p in ipairs(ch.model:GetDescendants()) do
			if p:IsA("BasePart") and p ~= ch.part then
				table.insert(partes, p)
				if #partes >= 8 then break end
			end
		end
		for _, p in ipairs(partes) do
			pcall(function() firetouchinterest(hrp, p, 0) end)
			pcall(function() firetouchinterest(hrp, p, 1) end)
		end
	end

	return prompt
end

local function buscarCofre(hrp)
	local near = nearbyChest(70)
	if cofreValido(near) then return near end
	local best, bestD = nil, math.huge
	for _, ch in ipairs(Scan.chests) do
		if cofreValido(ch) then
			local d = (ch.pos - hrp.Position).Magnitude
			if d < bestD then
				best, bestD = ch, d
			end
		end
	end
	return best
end

local function chestTick()
	local c, hrp = getChar()
	if not hrp then return end
	if not Fly.on then startFly() end

	local ahora = os.clock()
	if ahora - ultimoScan > 1.5 then
		ultimoScan = ahora
		if not Cofre.objetivo then
			pcall(refreshChests)
		end
	end

	if Cofre.objetivo then
		if not cofreValido(Cofre.objetivo) then
			Cofre.objetivo = nil
			Cofre.intentos = 0
		elseif ahora - Cofre.lock > 25 then
			marcarAbierto(Cofre.objetivo)
			Cofre.objetivo = nil
			Cofre.intentos = 0
		end
	end

	if not Cofre.objetivo then
		local ch = buscarCofre(hrp)
		if ch then
			Cofre.objetivo = ch
			Cofre.intentos = 0
			Cofre.lock = ahora
		else
			local isl = islaSiguiente(hrp)
			if isl then
				Islas.visitadas[isl.name] = ahora
				local destino = isl.pos + Vector3.new(0, State.altura + 35, 0)
				if not Fly.target or (destino - Fly.target).Magnitude > 40 then
					goTo(destino)
				end
				status("Sin cofres · yendo a " .. isl.name)
			else
				pcall(patrol)
				status("Sin cofres · explorando")
			end
			return
		end
	end

	local ch = Cofre.objetivo
	local d3 = (ch.pos - hrp.Position).Magnitude

	if d3 > 300 then
		goTo(ch.pos + Vector3.new(0, State.altura + 30, 0))
		status(string.format("Cofre lejos · %d m", math.floor(d3)))
		return
	end

	if d3 > 6 then
		goTo(ch.pos + Vector3.new(0, 4, 0))
		status(string.format("Cofre · %d m", math.floor(d3)))
		return
	end

	local destino = ch.pos + Vector3.new(0, 4, 0)
	Fly.pos = destino
	Fly.target = destino
	Fly.vel = Vector3.zero
	hrp.CFrame = CFrame.lookAt(destino, destino + Fly.dir)

	Cofre.intentos = Cofre.intentos + 1
	local prompt = abrirCofre(ch)
	status(string.format("Abriendo cofre · intento %d", Cofre.intentos))
	task.wait(0.2)

	local abierto = false
	if not ch.model.Parent then abierto = true end
	if prompt and prompt.Enabled == false then abierto = true end

	if abierto then
		marcarAbierto(ch)
		Cofre.objetivo = nil
		Cofre.intentos = 0
	elseif Cofre.intentos >= 4 then
		local k = clavePos(ch.pos)
		Cofre.ignorar[k] = os.clock() + 30
		Cofre.objetivo = nil
		Cofre.intentos = 0
		Cofre.lock = 0
		status("Cofre sin respuesta · siguiente")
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

--// ---------- ESP ----------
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

local function limpiarFrutas()
	for model, l in pairs(espLabels) do
		if l.anchor and l.anchor.Parent then l.anchor:Destroy() end
		if l.hl and l.hl.Parent then l.hl:Destroy() end
		espLabels[model] = nil
	end
end

local function limpiarIslas()
	for nombre, l in pairs(islaLabels) do
		if l.anchor and l.anchor.Parent then l.anchor:Destroy() end
		islaLabels[nombre] = nil
	end
end

local function updateESP()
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

local function clearESP()
	limpiarFrutas()
	limpiarIslas()
	if espFolder and espFolder.Parent then espFolder:Destroy() end
	espFolder = nil
end

--// ---------- interfaz ----------
local gui = Instance.new("ScreenGui")
gui.Name = "KAB_v5"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = PG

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
local mainW = math.min(560, math.max(320, math.floor(camVp.X - 16)))
local mainH = math.min(372, math.max(240, math.floor(camVp.Y - 16)))

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(mainW, mainH)
main.Position = UDim2.fromScale(0.5, 0.5)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = COL.bg
main.BorderSizePixel = 0
main.Parent = gui
corner(main, 14)
stroke(main, COL.accent, 1.4, 0.25)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundColor3 = Color3.fromRGB(16, 21, 34)
header.BorderSizePixel = 0
header.Parent = main
corner(header, 14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -100, 1, 0)
title.Position = UDim2.fromOffset(16, 0)
title.BackgroundTransparency = 1
title.Text = "KAB HUB v5.0"
title.TextColor3 = COL.text
title.Font = Enum.Font.GothamBlack
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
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
closeBtn.Parent = header
corner(closeBtn, 8)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(30, 30)
minBtn.AnchorPoint = Vector2.new(1, 0.5)
minBtn.Position = UDim2.new(1, -44, 0.5, 0)
minBtn.BackgroundColor3 = COL.card
minBtn.Text = "-"
minBtn.TextColor3 = COL.text
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 18
minBtn.AutoButtonColor = false
minBtn.Parent = header
corner(minBtn, 8)

local tabsBar = Instance.new("ScrollingFrame")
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

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -160, 1, -84)
content.Position = UDim2.fromOffset(150, 50)
content.BackgroundColor3 = Color3.fromRGB(16, 21, 34)
content.BorderSizePixel = 0
content.ClipsDescendants = true
content.Parent = main
corner(content, 10)
stroke(content, COL.stroke, 1, 0.5)

local statusLabel = Instance.new("TextLabel")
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

local function addTextBox(parent, placeholder, callback)
	local box = Instance.new("Frame")
	box.Size = UDim2.new(1, 0, 0, 36)
	box.BackgroundColor3 = COL.card
	box.BorderSizePixel = 0
	box.Parent = parent
	corner(box, 8)
	stroke(box, COL.stroke, 1, 0.45)

	local tb = Instance.new("TextBox")
	tb.Size = UDim2.new(1, -24, 1, 0)
	tb.Position = UDim2.fromOffset(12, 0)
	tb.BackgroundTransparency = 1
	tb.PlaceholderText = placeholder
	tb.Text = ""
	tb.TextColor3 = COL.text
	tb.PlaceholderColor3 = COL.dim
	tb.Font = Enum.Font.GothamMedium
	tb.TextSize = 12
	tb.TextXAlignment = Enum.TextXAlignment.Left
	tb.ClearTextOnFocus = false
	tb.Parent = box
	tb.FocusLost:Connect(function()
		if callback then pcall(callback, tb.Text) end
	end)
	return tb
end

--// ---------- pestañas ----------
local farmPage = addTab("Farmeo")
addHeader(farmPage, "ARMA")
local weaponDrop = addDropdown(farmPage, "Elegir arma", 150)
weaponDrop.OnSelect = function(_, text)
	State.weapon = text
	ensureWeapon()
end
addHeader(farmPage, "FARMEO")

local farmToggle, questToggle

farmToggle = addToggle(farmPage, "Farmeo por nivel",
	"Mata mobs de tu nivel y se queda en el mismo spawn.",
	function(v)
		if v then
			if questToggle then questToggle.Set(false, true) end
			Quest.on = false
			State.mode = "farm"
			startFly()
			if State.autoMin then setMinimized(true) end
			status("Farmeo activado")
		else
			if State.mode == "farm" then State.mode = nil end
			Combat.enRango = false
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

--// ---------- pestaña quests ----------
local questPage = addTab("Quests")
addHeader(questPage, "QUESTS AUTOMÁTICAS")

questToggle = addToggle(questPage, "Quests automáticas",
	"Cobra, inicia y completa la quest de tu nivel. Verifica el nombre solo.",
	function(v)
		if v then
			if farmToggle then farmToggle.Set(false, true) end
			State.mode = "farm"
			Quest.on = true
			startFly()
			refreshSpawns()
			pcall(refreshEnemies)
			if State.autoMin then setMinimized(true) end
			status("Quests activadas")
		else
			Quest.on = false
			Quest.pendiente = nil
			if State.mode == "farm" then State.mode = nil end
			Combat.enRango = false
			status("Quests apagadas")
		end
	end)

addHeader(questPage, "ESTADO")
local questLabel = Instance.new("TextLabel")
questLabel.Size = UDim2.new(1, 0, 0, 118)
questLabel.BackgroundColor3 = Color3.fromRGB(16, 21, 34)
questLabel.BorderSizePixel = 0
questLabel.Text = "Estado: -\nQuest: -\nNivel: -\nRecompensas: 0\nError: -"
questLabel.TextColor3 = COL.dim
questLabel.Font = Enum.Font.Code
questLabel.TextSize = 10
questLabel.TextWrapped = true
questLabel.TextXAlignment = Enum.TextXAlignment.Left
questLabel.TextYAlignment = Enum.TextYAlignment.Top
questLabel.Parent = questPage
corner(questLabel, 6)

addHeader(questPage, "QUEST MANUAL")
addTextBox(questPage, "Nombre, nivel  (ej: Bandits, 1)", function(texto)
	local nombre, nivel = tostring(texto):match("^(.-)%s*,%s*(%d+)%s*$")
	if not nombre or #nombre < 2 then
		status("Formato: Nombre, nivel")
		return
	end
	nivel = tonumber(nivel)
	Quest.fallidos[normalizar(nombre)] = nil
	Quest.pendiente = { nombre = nombre, nivel = nivel, mob = nombre }
	invokeCommF("StartQuest", nombre, nivel)
	status(string.format("Probando %s · nivel %d", nombre, nivel))
end)
local infoQuest = Instance.new("TextLabel")
infoQuest.Size = UDim2.new(1, 0, 0, 46)
infoQuest.BackgroundColor3 = Color3.fromRGB(16, 21, 34)
infoQuest.BorderSizePixel = 0
infoQuest.Text = "Si la quest automática falla, escribe aquí el nombre exacto y su nivel. El panel te dice si el servidor la aceptó."
infoQuest.TextColor3 = COL.dim
infoQuest.Font = Enum.Font.Gotham
infoQuest.TextSize = 10
infoQuest.TextWrapped = true
infoQuest.TextXAlignment = Enum.TextXAlignment.Left
infoQuest.Parent = questPage
corner(infoQuest, 6)

local chestPage = addTab("Cofres")
addHeader(chestPage, "COFRES")
local chestToggle = addToggle(chestPage, "Auto cofres",
	"Recorre el mar abriendo cofres sin límite de distancia.",
	function(v)
		if v then
			State.mode = "chests"
			startFly()
			refreshChests()
			if State.autoMin then setMinimized(true) end
			status("Cofres activado")
		else
			if State.mode == "chests" then State.mode = nil end
			status("Cofres apagado")
		end
	end)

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
local islandDrop = addDropdown(tpPage, "Elegir destino", 170)
islandDrop.OnSelect = function(_, text)
	for _, isl in ipairs(Scan.islands) do
		if isl.name == text then
			State.travelPos = isl.pos + Vector3.new(0, 30, 0)
			break
		end
	end
end
addHeader(tpPage, "TELETRANSPORTE")
local travelToggle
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
local diagLabel = Instance.new("TextLabel")
diagLabel.Size = UDim2.new(1, 0, 0, 230)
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

--// ---------- arrastrar ----------
local dragging, dragStart, startPos = false, nil, nil
header.InputBegan:Connect(function(input)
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
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
			startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)
UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

--// ---------- atacante ----------
task.spawn(function()
	while running do
		task.wait(CONFIG.AtaqueCada)
		if Combat.enRango and (State.mode == "farm" or State.mode == "boss") then
			local _, hrp = getChar()
			if hrp then
				atacarZona(hrp.Position, CONFIG.RadioAtaque)
			end
		end
	end
end)

--// ---------- bucle principal ----------
local nextScan = { enemies = 0, spawns = 0, chests = 0, fruits = 0, islands = 0, diag = 0 }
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
	if State.mode == "chests" and now >= nextScan.chests then
		nextScan.chests = now + 4
		pcall(refreshChests)
	end
	if (State.esp or State.espIslas) and now >= nextScan.fruits then
		nextScan.fruits = now + 2
		pcall(refreshFruits)
	end
	if State.esp or State.espIslas then pcall(updateESP) end

	if Quest.on then
		pcall(questTick)
		if questLabel and questLabel.Parent then
			questLabel.Text = string.format(
				"Estado: %s\nQuest: %s\nNivel: %s\nRecompensas: %d\nError: %s",
				tostring(Quest.estado), tostring(Quest.mob or (Quest.pendiente and Quest.pendiente.nombre) or "-"),
				tostring(Quest.nivelQuest > 0 and Quest.nivelQuest or (Quest.pendiente and Quest.pendiente.nivel) or "-"),
				Quest.recompensas, Quest.error)
		end
	end

	if State.mode == "farm" then
		pcall(farmTick)
	elseif State.mode == "boss" then
		pcall(bossTick)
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
		local _, hrp = getChar()
		diagLabel.Text = string.format(
			"Nivel: %s\nEnemigos: %d\nSpawns: %d\nCofres: %d\nFrutas: %d\nIslas: %d\nModo: %s\nRemotos: %s\nQuest: %s\nRango: %s\nVuelo: %s\nError: %s",
			tostring(playerLevel()), #Scan.enemies, #Scan.spawns, #Scan.chests,
			#Scan.fruits, #Scan.islands, tostring(State.mode),
			(regAtk and regHit) and "OK" or "FALTAN",
			(Quest.estado ~= "" and Quest.estado or "-") .. (Quest.on and " (on)" or ""),
			Combat.enRango and "si" or "no",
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
	Fly.vel = Vector3.zero
	if Fly.noclipConn then
		pcall(function() Fly.noclipConn:Disconnect() end)
		Fly.noclipConn = nil
	end
	Combat.enRango = false
	Combat.lastAtk = 0
	if State.mode then startFly() end
end)

--// ---------- cerrar ----------
closeBtn.MouseButton1Click:Connect(function()
	if getgenv().KAB_Unload then getgenv().KAB_Unload() end
end)

local minimized = false
setMinimized = function(v)
	minimized = v and true or false
	tabsBar.Visible = not minimized
	content.Visible = not minimized
	statusLabel.Visible = not minimized
	main.Size = minimized and UDim2.fromOffset(mainW, 42) or UDim2.fromOffset(mainW, mainH)
	minBtn.Text = minimized and "+" or "-"
end
minBtn.MouseButton1Click:Connect(function() setMinimized(not minimized) end)

getgenv().KAB_Unload = function()
	running = false
	pcall(function() flyConn:Disconnect() end)
	pcall(stopFly)
	pcall(clearESP)
	if gui and gui.Parent then gui:Destroy() end
	getgenv().KAB_Unload = nil
end

status("KAB HUB v5.0 cargado")
