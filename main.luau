--// ============================================================
--// KAB HUB v4.5 — EDICIÓN BLOX FRUITS — PARTE 1/5
--// Guard · configuración · traducciones · utilidades · entrada · nivel
--// ============================================================

if getgenv().KAB_Destroy then
	pcall(getgenv().KAB_Destroy)
	getgenv().KAB_Destroy = nil
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = workspace

local okVIM, VIM = pcall(game.GetService, game, "VirtualInputManager")
local VirtualInputManager = okVIM and VIM or nil

repeat task.wait(0.1) until Players.LocalPlayer
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local CONFIG = {
	HubTitle = "KAB HUB",
	Version = "v4.5",

	BackgroundImage = "rbxassetid://13922481082",
	ImageTransparency = 0.22,
	OverlayTransparency = 0.48,
	BubbleSize = 54,
	SizeScales = { Pequeno = 0.84, Mediano = 1.00, Grande = 1.16 },

	-- paleta
	DarkSea = Color3.fromRGB(11, 15, 26),
	SidebarBg = Color3.fromRGB(14, 19, 34),
	PanelBg = Color3.fromRGB(18, 24, 42),
	CardBg = Color3.fromRGB(12, 17, 30),
	AccentGold = Color3.fromRGB(245, 190, 65),
	AccentCyan = Color3.fromRGB(0, 230, 255),
	ActiveGreen = Color3.fromRGB(46, 204, 113),
	DangerRed = Color3.fromRGB(210, 55, 68),
	WarnAmber = Color3.fromRGB(245, 170, 45),
	TextWhite = Color3.fromRGB(245, 248, 255),
	TextMuted = Color3.fromRGB(175, 188, 212),

	-- vuelo
	FlyResponsiveness = 6,
	FlyAccel = 7,
	FlyTurn = 6,
	FlySmooth = 5,
	MaxFlySpeed = 330,
	HoverHeight = 4.5,
	HoverAbove = 8,
	HoverAboveByCategory = { Melee = 4.5, Sword = 6, Fruit = 10, Gun = 10 },
	GroundRayLength = 1400,
	LandOffset = 3.2,
	AuraSize = 7,
	AuraTransparency = 0.7,

	-- combate
	AttackInterval = 0.22,
	SkillInterval = 1.1,
	ClickInterval = 0.045,
	UseSkills = true,
	SkillKeys = { "Z", "X", "C", "V" },
	CameraLock = true,
	AimOffsetY = 1.5,
	AimMouseInterval = 0.03,

	-- armas: distancia de combate y uso de habilidades por categoría
	Weapons = {
		Melee = {
			Label = "Melee",
			Keys = { "combat", "melee", "boxing", "black leg", "superhuman", "death step",
				"dragon talon", "godhuman", "electric claw", "dark step", "fishman karate",
				"sharkman karate", "sanguine art" },
			Dist = 13,
			UseSkills = true,
			SkillChance = 0.35,
		},
		Sword = {
			Label = "Espada",
			Keys = { "sword", "blade", "saber", "cutlass", "katana", "rapier", "dark blade",
				"trident", "axe", "scythe", "spear", "scimitar", "bisento", "reaper" },
			Dist = 16,
			UseSkills = true,
			SkillChance = 0.45,
		},
		Fruit = {
			Label = "Fruta del Diablo",
			Keys = { "fruit" },
			Dist = 34,
			UseSkills = true,
			SkillChance = 1,
		},
		Gun = {
			Label = "Arma de fuego",
			Keys = { "gun", "pistol", "rifle", "bazooka", "cannon", "slingshot", "bow", "revolver" },
			Dist = 55,
			UseSkills = true,
			SkillChance = 0.3,
		},
	},
	WeaponOrder = { "Melee", "Sword", "Fruit", "Gun" },

	-- mar y jefes
	SeaPlaces = { [2753915549] = 1, [4442272183] = 2, [7449423635] = 3 },
	HighestOnlySeas = { [1] = true, [2] = true },
	SameIslandRadius = 700,
	BossMinHealth = 400,
	BossKeywords = { "boss", "jefe", "king", "queen", "lord", "leader", "god", "admiral",
		"beast", "darkbeard", "yeti", "kraken", "hydra", "leviathan", "elite", "champion", "titan" },

	-- nivel
	SameLevelOnly = false,
	LevelTolerance = 6,
	QuestTimeout = 30,
	QuestDistance = 20,

	-- escaneo
	ScanIntervals = { enemies = 1.2, chests = 2.0, islands = 5.0, portals = 3.5 },
	PromptCooldown = 3.5,
	ChestReach = 14,
	ChestBlacklist = 40,
	ChestLockTime = 6,

	-- teleport
	TeleportArriveRadius = 18,
	TeleportStuckTime = 3.5,

	EnemiesFolder = "Enemies",
	MapFolders = { "Map", "Islands", "Island", "World" },

	LevelKeys = { "Level", "Nivel", "Lv", "Lvl" },
	AcceptKeywords = { "accept", "aceptar", "take", "tomar", "start", "comenzar" },
	ChestKeywords = { "chest", "cofre", "caja", "treasure", "tesoro", "baul" },
	ChestOpenKeywords = { "open", "abrir", "loot", "recoger" },
	RaidKeywords = { "raid", "portal", "dungeon", "mazmorra" },
	IslandKeywords = { "island", "isla" },
	FishToolKeywords = { "rod", "caña", "cana", "pesc", "fish" },
	ShopKeywords = { "shop", "buy", "sell", "dealer", "trade", "store", "tienda", "comprar",
		"vender", "boat", "barco", "teacher", "maestro", "spawn" },
}

-- 1 = Mar 1, 2 = Mar 2, 3 = Mar 3
local SeaId = CONFIG.SeaPlaces[game.PlaceId] or 1

--// ---------- nombres de islas en español ----------
local ISLAND_ES = {
	["starter island"] = "Isla Inicial",
	["marine fortress"] = "Fortaleza Marina",
	["marineford"] = "Marineford",
	["jungle"] = "Jungla",
	["pirate village"] = "Aldea Pirata",
	["desert"] = "Desierto",
	["desert island"] = "Isla del Desierto",
	["frozen village"] = "Aldea Helada",
	["colosseum"] = "Coliseo",
	["prison"] = "Prisión",
	["magma village"] = "Aldea de Magma",
	["underwater city"] = "Ciudad Submarina",
	["fishman island"] = "Isla de los Hombres Pez",
	["kingdom of rose"] = "Reino de las Rosas",
	["green zone"] = "Zona Verde",
	["graveyard"] = "Cementerio",
	["snow mountain"] = "Montaña Nevada",
	["hot and cold"] = "Frío y Calor",
	["cursed ship"] = "Barco Maldito",
	["ice castle"] = "Castillo de Hielo",
	["forgotten island"] = "Isla Olvidada",
	["port town"] = "Pueblo Portuario",
	["cafe"] = "Cafetería",
	["mansion"] = "Mansión",
	["upper skylands"] = "Cielos Superiores",
	["sky island"] = "Isla del Cielo",
	["skylands"] = "Cielos",
	["fountain city"] = "Ciudad de la Fuente",
	["halloween village"] = "Aldea de Halloween",
	["great tree"] = "Gran Árbol",
	["giant tree"] = "Árbol Gigante",
	["hydra island"] = "Isla Hydra",
	["hydra"] = "Hydra",
	["castle on the sea"] = "Castillo en el Mar",
	["haunted castle"] = "Castillo Embrujado",
	["sea of treats"] = "Mar de Dulces",
	["floating turtle"] = "Tortuga Flotante",
	["tiki outpost"] = "Puesto Tiki",
	["dressrosa"] = "Dressrosa",
	["zou"] = "Zou",
	["cake land"] = "Tierra de Pasteles",
	["castle"] = "Castillo",
	["village"] = "Aldea",
	["island"] = "Isla",
	["cave"] = "Cueva",
	["ruins"] = "Ruinas",
	["temple"] = "Templo",
}

local ISLAND_NORM = {}
for en, es in pairs(ISLAND_ES) do
	ISLAND_NORM[(en:gsub("[%s_%-]", ""))] = es
end

local function translateIsland(name)
	local raw = tostring(name)
	local exact = ISLAND_ES[raw:lower()]
	if exact then return exact end

	local key = raw:lower():gsub("[%s_%-]", "")
	local hit = ISLAND_NORM[key]
	if hit then return hit end

	local noNum = key:gsub("%d+$", "")
	hit = ISLAND_NORM[noNum]
	if hit then return hit end

	local bestKey, bestLen = nil, 4
	for k in pairs(ISLAND_NORM) do
		if #k > bestLen and key:find(k, 1, true) then
			bestKey, bestLen = k, #k
		end
	end
	if bestKey then return ISLAND_NORM[bestKey] end

	return raw
end

local GUI_NAME = "KAB_HUB_StudioGui"
local existing = PlayerGui:FindFirstChild(GUI_NAME)
if existing then existing:Destroy() end

local UI = {}
local refreshDropdown

local RAY_EXCLUDE = (Enum.RaycastFilterType and Enum.RaycastFilterType.Exclude)
	or Enum.RaycastFilterType.Blacklist

local Connections, LEDGradients = {}, {}
local function track(c) table.insert(Connections, c) return c end
local function clearAll(t)
	for _, v in ipairs(t) do
		if typeof(v) == "RBXScriptConnection" and v.Connected then v:Disconnect() end
	end
	table.clear(t)
end

local State = {
	AutoFarm = false,
	AutoChest = false,
	Boss = false,
	Raid = false,
	ESP = false,
	CameraLock = true,
	Weapon = nil,
	Tool = nil,
}
local Scan = { enemies = {}, givers = {}, chests = {}, portals = {}, islands = {}, bosses = {}, islandKey = "" }
local Hub = { Running = true, Busy = false, Minimized = false, LoopId = 0 }

local function addCorner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function addStroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1.5
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function attachLED(parent, rot)
	local grad = Instance.new("UIGradient")
	grad.Rotation = rot or 0
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 245, 255)),
		ColorSequenceKeypoint.new(0.25, Color3.fromRGB(115, 95, 255)),
		ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 50, 155)),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(255, 195, 50)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 245, 255)),
	})
	grad.Parent = parent
	table.insert(LEDGradients, grad)
	return grad
end

local function tween(obj, duration, props)
	local t = TweenService:Create(obj, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function matches(text, list)
	text = tostring(text or ""):lower()
	for _, k in ipairs(list) do
		if text:find(k, 1, true) then return true end
	end
	return false
end

local function getChar()
	local c = LocalPlayer.Character
	if not c then return nil, nil, nil end
	return c, c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
end

local function isPlayerModel(model)
	return Players:GetPlayerFromCharacter(model) ~= nil
end

local function getRoot(model)
	local hum = model:FindFirstChildOfClass("Humanoid")
	return (hum and hum.RootPart) or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
end

local function firstNumberValue(container, keys)
	if not container then return nil end
	for _, k in ipairs(keys) do
		local v = container:FindFirstChild(k)
		if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then return v.Value end
	end
	return nil
end

local function parseLevelText(text)
	if not text then return nil end
	local l = tostring(text):lower()
	local n = l:match("lvl?%.?%s*:?%s*(%d+)")
		or l:match("nivel%.?%s*:?%s*(%d+)")
		or l:match("%[(%d+)%]")
		or l:match("^%s*(%d+)%s*$")
	return n and tonumber(n) or nil
end

local function makeRayParams(ignoreWater)
	local p = RaycastParams.new()
	p.FilterType = RAY_EXCLUDE
	p.IgnoreWater = ignoreWater ~= false
	local char = LocalPlayer.Character
	p.FilterDescendantsInstances = char and { char } or {}
	return p
end

--// ---------- entrada: VirtualInputManager con respaldo de ejecutor ----------
local lastMouseX, lastMouseY = nil, nil

local function inputMove(x, y)
	if VirtualInputManager then
		pcall(function() VirtualInputManager:SendMouseMoveEvent(x, y, game) end)
		return
	end
	if type(mousemoverel) == "function" then
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local cx = lastMouseX or (vp.X * 0.5)
		local cy = lastMouseY or (vp.Y * 0.5)
		pcall(mousemoverel, x - cx, y - cy)
		lastMouseX, lastMouseY = x, y
	end
end

local function inputClick(x, y)
	if VirtualInputManager then
		pcall(function() VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1) end)
		task.wait(0.02)
		pcall(function() VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1) end)
		return
	end
	if type(mouse1click) == "function" then pcall(mouse1click) end
end

local function inputKey(down, key)
	if VirtualInputManager then
		pcall(function() VirtualInputManager:SendKeyEvent(down, key, false, game) end)
		return
	end
	local fn = down and keypress or keyrelease
	if type(fn) == "function" then pcall(fn, key) end
end

local playerLevelCache, playerLevelTime = nil, 0

local function readPlayerLevel()
	local data = LocalPlayer:FindFirstChild("Data")
	local lv = firstNumberValue(data, CONFIG.LevelKeys)
	if lv then return lv end

	local ls = LocalPlayer:FindFirstChild("leaderstats")
	lv = firstNumberValue(ls, CONFIG.LevelKeys)
	if lv then return lv end

	local attr = LocalPlayer:GetAttribute("Level")
	if typeof(attr) == "number" then return attr end

	-- respaldo: etiquetas de la interfaz del juego (barrido con presupuesto)
	local budget = 500
	for _, d in ipairs(PlayerGui:GetDescendants()) do
		budget -= 1
		if budget <= 0 then break end
		if d:IsA("TextLabel") and d.Visible then
			local nm = d.Name:lower()
			if nm == "level" or nm == "nivel" or nm == "lv" or nm == "lvl"
				or nm:find("level", 1, true) or nm:find("nivel", 1, true) then
				local n = d.Text:match("(%d+)")
				if n then return tonumber(n) end
			end
		end
	end
	return nil
end

local function getPlayerLevel()
	local now = os.clock()
	if now - playerLevelTime < 2 then return playerLevelCache end
	playerLevelTime = now
	playerLevelCache = readPlayerLevel()
	return playerLevelCache
end

local function levelBand(level)
	if not level or level <= 0 then return 10 end
	return math.min(math.max(math.floor(level * 0.05), 10), 60)
end
--// ============================================================
--// KAB HUB v4.5 — EDICIÓN BLOX FRUITS — PARTE 2/5
--// Nivel de enemigo · prompts · raycast · escaneos · selección
--// ============================================================

local LEVEL_TTL = 20
local levelCache = setmetatable({}, { __mode = "k" })

local function readEnemyLevel(model)
	-- rutas baratas primero
	local val = model:FindFirstChild("Level")
	if val and (val:IsA("IntValue") or val:IsA("NumberValue")) then return val.Value end

	local a = model:GetAttribute("Level")
	if typeof(a) == "number" then return a end

	local head = model:FindFirstChild("Head")
	if head then
		local ha = head:GetAttribute("Level")
		if typeof(ha) == "number" then return ha end
	end

	local direct = parseLevelText(model.Name)
	if direct then return direct end

	-- último recurso: etiquetas del modelo, con presupuesto
	local best, fallback
	local budget = 90

	local function scan(container)
		for _, d in ipairs(container:GetDescendants()) do
			budget -= 1
			if budget <= 0 then return end
			if d:IsA("TextLabel") then
				local nm = d.Name:lower()
				if nm:find("level", 1, true) or nm:find("nivel", 1, true) or nm == "lv" or nm == "lvl" then
					local v = parseLevelText(d.Text)
					if v then best = v return end
				elseif not fallback then
					local v = parseLevelText(d.Text)
					if v then fallback = v end
				end
			end
		end
	end

	if head then scan(head) end
	if not best and budget > 0 then scan(model) end

	if not best then best = fallback end

	-- respaldo por vida: los NPC escalan la vida con el nivel
	if not best then
		local hum = model:FindFirstChildOfClass("Humanoid")
		if hum and hum.MaxHealth > 0 then
			best = math.max(1, math.floor(hum.MaxHealth / 12.5))
		end
	end

	return best
end

local function getEnemyLevel(model, force)
	local rec = levelCache[model]
	local now = os.clock()
	if rec and not force and (now - rec.t) < LEVEL_TTL then return rec.v end
	local lvl = readEnemyLevel(model)
	levelCache[model] = { v = lvl, t = now }
	return lvl
end

local PROMPT_TTL = 5
local promptCache = setmetatable({}, { __mode = "k" })

local function getPrompt(model)
	local rec = promptCache[model]
	local now = os.clock()
	if rec and (now - rec.t) < PROMPT_TTL then return rec.v end
	local found
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("ProximityPrompt") then found = d break end
	end
	promptCache[model] = { v = found, t = now }
	return found
end

local function getClickDetector(model)
	return model:FindFirstChildWhichIsA("ClickDetector", true)
end

local function firePrompt(prompt)
	if not prompt or not prompt.Parent then return false end
	if type(fireproximityprompt) == "function" then
		return pcall(fireproximityprompt, prompt)
	end
	if type(fireprompt) == "function" then
		return pcall(fireprompt, prompt)
	end
	pcall(function()
		prompt:InputHoldBegin()
		task.delay((prompt.HoldDuration or 0) + 0.05, function()
			pcall(function() prompt:InputHoldEnd() end)
		end)
	end)
	return true
end

local function fireClick(cd)
	if not cd or not cd.Parent then return false end
	if type(fireclickdetector) == "function" then
		return pcall(fireclickdetector, cd)
	end
	return pcall(function() cd:FireClick() end)
end

local function nearest(list, pos, getPos, filter)
	local best, bestDist = nil, math.huge
	for _, e in ipairs(list) do
		local p = getPos(e)
		if p and (not filter or filter(e)) then
			local d = (p - pos).Magnitude
			if d < bestDist then best, bestDist = e, d end
		end
	end
	return best, bestDist
end

-- Devuelve nil si el raycast no encuentra suelo
local function groundAt(pos)
	local params = makeRayParams(true)
	local origin = pos + Vector3.new(0, CONFIG.GroundRayLength, 0)
	local hit = Workspace:Raycast(origin, Vector3.new(0, -CONFIG.GroundRayLength * 2, 0), params)
	if hit then return hit.Position end
	return nil
end

local function mapSources()
	local srcs = {}
	for _, name in ipairs(CONFIG.MapFolders) do
		local f = Workspace:FindFirstChild(name)
		if f then table.insert(srcs, f) end
	end
	if #srcs == 0 then table.insert(srcs, Workspace) end
	return srcs
end

local function deepScan(root, maxDepth, fn)
	local queue = { { root, 0 } }
	local i = 1
	while queue[i] do
		local inst, depth = queue[i][1], queue[i][2]
		i += 1
		if inst ~= root then fn(inst, depth) end
		if depth < maxDepth then
			for _, c in ipairs(inst:GetChildren()) do
				if c:IsA("Model") or c:IsA("Folder") then
					table.insert(queue, { c, depth + 1 })
				end
			end
		end
	end
end

local function isBoss(model)
	if not model:IsA("Model") then return false end
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not hum then return false end
	if hum.MaxHealth >= CONFIG.BossMinHealth then return true end
	if matches(model.Name, CONFIG.BossKeywords) then return true end
	if model:GetAttribute("Boss") or model:FindFirstChild("Boss") then return true end
	return false
end

local function scanEnemies()
	local list, givers, bosses = {}, {}, {}
	local seen = {}

	local function addEnemy(model)
		if seen[model] then return end
		seen[model] = true
		local hum = model:FindFirstChildOfClass("Humanoid")
		local root = getRoot(model)
		if hum and root and root.Parent and hum.Health > 0 then
			local entry = { Model = model, Root = root, Level = getEnemyLevel(model) }
			table.insert(list, entry)
			if isBoss(model) then
				table.insert(bosses, entry)
			end
		end
	end

	local enemiesFolder = Workspace:FindFirstChild(CONFIG.EnemiesFolder)
	if enemiesFolder then
		deepScan(enemiesFolder, 3, function(inst)
			if inst:IsA("Model") and not isPlayerModel(inst) then addEnemy(inst) end
		end)
	else
		for _, model in ipairs(Workspace:GetChildren()) do
			if model:IsA("Model") and not isPlayerModel(model) then addEnemy(model) end
		end
		deepScan(Workspace, 2, function(inst)
			if inst:IsA("Model") and not isPlayerModel(inst) then addEnemy(inst) end
		end)
	end

	local function considerGiver(model)
		if not model:IsA("Model") or isPlayerModel(model) then return end
		if enemiesFolder and model:IsDescendantOf(enemiesFolder) then return end
		if seen[model] then return end
		if matches(model.Name, CONFIG.ChestKeywords) then return end
		if matches(model.Name, CONFIG.RaidKeywords) then return end
		if matches(model.Name, CONFIG.ShopKeywords) then return end

		local root = getRoot(model)
		if not root or not root.Parent then return end
		local prompt = getPrompt(model)
		local click = getClickDetector(model)
		seen[model] = true
		if prompt or click then
			table.insert(givers, {
				Model = model,
				Root = root,
				Level = getEnemyLevel(model),
				Prompt = prompt,
				Click = click,
			})
		end
	end

	deepScan(Workspace, 2, considerGiver)

	Scan.enemies, Scan.givers, Scan.bosses = list, givers, bosses
end

local looted = setmetatable({}, { __mode = "k" })

local function isChest(obj)
	if not (obj:IsA("Model") or obj:IsA("BasePart")) then return false, nil end
	if matches(obj.Name, CONFIG.ChestKeywords) then return true, getPrompt(obj) end
	local prompt = getPrompt(obj)
	if prompt then
		local txt = tostring(prompt.ObjectText) .. " " .. tostring(prompt.ActionText)
		if matches(txt, CONFIG.ChestKeywords) or matches(txt, CONFIG.ChestOpenKeywords) then
			return true, prompt
		end
	end
	if obj:FindFirstChild("Chest") then return true, prompt end
	return false, prompt
end

local function scanChests()
	local list, seen = {}, {}
	local now = os.clock()

	local function consider(obj)
		if seen[obj] then return end
		if not (obj:IsA("Model") or obj:IsA("BasePart")) then return end
		seen[obj] = true

		local until_ = looted[obj]
		if until_ and now < until_ then return end

		local ok, prompt = isChest(obj)
		if not ok then return end

		local pos
		if obj:IsA("BasePart") then
			pos = obj.Position
		else
			local root = getRoot(obj)
			pos = root and root.Position
		end
		if pos then
			table.insert(list, { Object = obj, Position = pos, Prompt = prompt })
		end
	end

	for _, src in ipairs(mapSources()) do
		deepScan(src, 3, consider)
	end
	deepScan(Workspace, 2, consider)

	Scan.chests = list
end

local function scanPortals()
	local list, seen = {}, {}
	local function consider(obj)
		if seen[obj] then return end
		if not (obj:IsA("Model") or obj:IsA("BasePart")) then return end
		seen[obj] = true
		if not matches(obj.Name, CONFIG.RaidKeywords) then return end
		local root = obj:IsA("BasePart") and obj or getRoot(obj)
		if not root then return end
		local prompt = getPrompt(obj)
		local click = getClickDetector(obj)
		if prompt or click then
			table.insert(list, { Model = obj, Root = root, Prompt = prompt, Click = click })
		end
	end
	deepScan(Workspace, 2, consider)
	Scan.portals = list
end

-- PrimaryPart primero; el bounding box solo como último recurso
local function islandPosition(obj)
	if obj:IsA("BasePart") then return obj.Position, obj end
	local primary = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
	if primary then return primary.Position, primary end
	local ok, cf = pcall(function() return obj:GetBoundingBox() end)
	if ok and cf then return cf.Position, nil end
	return nil
end

local function scanIslands()
	local list, seenName, seenPos = {}, {}, {}

	local function add(obj)
		if not (obj:IsA("BasePart") or obj:IsA("Model")) then return end
		if obj:FindFirstChildOfClass("Humanoid") then return end
		if matches(obj.Name, CONFIG.ChestKeywords) then return end

		local pos, part = islandPosition(obj)
		if not pos then return end
		if obj:IsA("BasePart") and obj.Size.Magnitude < 40 then return end

		local key = math.floor(pos.X / 120) .. ":" .. math.floor(pos.Z / 120)
		if seenName[obj.Name] or seenPos[key] then return end
		seenName[obj.Name] = true
		seenPos[key] = true

		table.insert(list, {
			Name = obj.Name,
			Display = translateIsland(obj.Name),
			Position = pos,
			Object = obj,
			Part = part,
		})
	end

	for _, folder in ipairs(mapSources()) do
		for _, obj in ipairs(folder:GetChildren()) do add(obj) end
	end
	for _, obj in ipairs(Workspace:GetChildren()) do
		if matches(obj.Name, CONFIG.IslandKeywords) then add(obj) end
	end

	table.sort(list, function(a, b) return a.Display:lower() < b.Display:lower() end)

	local names = {}
	for _, i in ipairs(list) do table.insert(names, i.Name) end
	Scan.islandKey = table.concat(names, "|")
	Scan.islands = list
end

local function scanAll()
	scanEnemies()
	scanChests()
	scanPortals()
	scanIslands()
end

--// ---------- selección de objetivo ----------
local function collectPool(pos)
	local pool = {}
	local myLevel = getPlayerLevel()
	local band = (CONFIG.SameLevelOnly and myLevel) and (levelBand(myLevel) * 3) or nil

	for _, e in ipairs(Scan.enemies) do
		if e.Model.Parent and e.Root.Parent then
			local hum = e.Model:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				local rank = e.Level or math.max(1, math.floor(hum.MaxHealth / 12.5))
				if not band or math.abs(rank - myLevel) <= band then
					e.Dist = (e.Root.Position - pos).Magnitude
					e.Rank = rank
					table.insert(pool, e)
				end
			end
		end
	end
	return pool
end

local function currentIsland(pos)
	local best, bestDist = nil, CONFIG.SameIslandRadius
	for _, isl in ipairs(Scan.islands) do
		local d = (isl.Position - pos).Magnitude
		if d < bestDist then best, bestDist = isl, d end
	end
	return best
end

-- El más fuerte del mar; entre los más fuertes, el más cercano y de tu isla
local function pickBestEnemy(pos)
	local pool = collectPool(pos)
	if #pool == 0 then return nil end

	local maxRank = 0
	for _, e in ipairs(pool) do
		if e.Rank > maxRank then maxRank = e.Rank end
	end

	local tolerance = math.max(CONFIG.LevelTolerance * 2, 4)
	local island = currentIsland(pos)
	local best, bestScore
	for _, e in ipairs(pool) do
		if e.Rank >= maxRank - tolerance then
			local score = e.Dist
			if island and (e.Root.Position - island.Position).Magnitude > 900 then
				score += 3000
			end
			if not bestScore or score < bestScore then best, bestScore = e, score end
		end
	end
	return best
end

local function normName(s)
	return (tostring(s or ""):lower():gsub("[%s_%-%d]", ""))
end
--// ============================================================
--// KAB HUB v4.5 — EDICIÓN BLOX FRUITS — PARTE 3/5
--// Vuelo con aura · armas · autoclicker · farmeo · jefes · cofres
--// ============================================================

local Fly = {
	active = false,
	locked = false,
	target = nil,
	smooth = nil,
	holdPosition = nil,
	facing = Vector3.new(0, 0, -1),
	savedWalk = nil,
	speed = 0,
	aura = nil,
	savedCollide = nil,
}

-- Quita las colisiones del personaje: no se engancha con paredes ni terreno
local function setCharacterCollisions(char, off)
	if not char then return end
	if off then
		Fly.savedCollide = {}
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") then
				Fly.savedCollide[d] = d.CanCollide
				d.CanCollide = false
			end
		end
	else
		if Fly.savedCollide then
			for part, state in pairs(Fly.savedCollide) do
				if part.Parent then part.CanCollide = state end
			end
		end
		Fly.savedCollide = nil
	end
end

-- Aura visual alrededor del personaje mientras vuela
local function setAura(on, char)
	if Fly.aura then
		Fly.aura:Destroy()
		Fly.aura = nil
	end
	if not on or not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local ball = Instance.new("Part")
	ball.Name = "KAB_Aura"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(CONFIG.AuraSize, CONFIG.AuraSize, CONFIG.AuraSize)
	ball.Material = Enum.Material.ForceField
	ball.Color = CONFIG.AccentCyan
	ball.Transparency = CONFIG.AuraTransparency
	ball.Anchored = true
	ball.CanCollide = false
	ball.CanQuery = false
	ball.CanTouch = false
	ball.CFrame = root.CFrame
	ball.Parent = char
	Fly.aura = ball
end

function Fly.setActive(on)
	if on == Fly.active then return end
	Fly.active = on
	local char, root, hum = getChar()

	if on then
		if hum then
			Fly.savedWalk = Fly.savedWalk or (hum.WalkSpeed > 0 and hum.WalkSpeed or 16)
			hum.PlatformStand = true
			hum.AutoRotate = false
		end
		if char then
			setCharacterCollisions(char, true)
			setAura(true, char)
		end
		if root then
			Fly.holdPosition = root.Position
			Fly.target = root.Position
			Fly.smooth = root.Position
			root.AssemblyLinearVelocity = Vector3.zero
		end
	else
		setAura(false, nil)
		if char then setCharacterCollisions(char, false) end
		if hum then
			hum.PlatformStand = false
			hum.AutoRotate = true
			hum.WalkSpeed = Fly.savedWalk or 16
		end
		if root then root.AssemblyLinearVelocity = Vector3.zero end
		Fly.target = nil
		Fly.smooth = nil
		Fly.locked = false
		Fly.holdPosition = nil
		Fly.speed = 0
	end
end

function Fly.lockAt(pos)
	Fly.locked = true
	Fly.holdPosition = pos
	Fly.target = pos
	Fly.smooth = pos
	Fly.speed = 0
	local _, root, hum = getChar()
	if root then
		root.CFrame = CFrame.new(pos, pos + Fly.facing)
		root.AssemblyLinearVelocity = Vector3.zero
	end
	if hum then
		Fly.savedWalk = Fly.savedWalk or (hum.WalkSpeed > 0 and hum.WalkSpeed or 16)
		hum.PlatformStand = true
		hum.WalkSpeed = 0
		hum.AutoRotate = false
	end
end

function Fly.unlock()
	Fly.locked = false
	Fly.holdPosition = nil
	Fly.speed = 0
	local _, _, hum = getChar()
	if hum then
		hum.PlatformStand = false
		hum.WalkSpeed = Fly.savedWalk or 16
		hum.AutoRotate = true
	end
end

track(RunService.RenderStepped:Connect(function(rawDt)
	if not Fly.active then return end
	local _, root = getChar()
	if not root then return end
	local dt = math.clamp(rawDt, 0.001, 0.08)

	if Fly.aura and Fly.aura.Parent then
		Fly.aura.CFrame = root.CFrame
	end

	if Fly.locked then
		local p = Fly.holdPosition
		if p and (root.Position - p).Magnitude > 1.5 then
			root.CFrame = CFrame.new(p, p + Fly.facing)
		end
		root.AssemblyLinearVelocity = Vector3.zero
		return
	end

	local goal = Fly.target or Fly.holdPosition or root.Position
	if not Fly.smooth then Fly.smooth = root.Position end
	Fly.smooth = Fly.smooth:Lerp(goal, math.clamp(dt * CONFIG.FlySmooth, 0, 1))

	local delta = Fly.smooth - root.Position
	local dist = delta.Magnitude

	-- zona muerta: evita el temblor cuando ya está en el punto
	if dist < 0.9 then
		Fly.holdPosition = root.Position
		Fly.speed = Fly.speed * math.clamp(1 - dt * 10, 0, 1)
		root.AssemblyLinearVelocity = Vector3.zero
		return
	end

	local want = math.min(CONFIG.MaxFlySpeed, dist * CONFIG.FlyResponsiveness)
	Fly.speed += (want - Fly.speed) * math.clamp(dt * CONFIG.FlyAccel, 0, 1)

	local dir = delta / dist
	local step = math.min(Fly.speed * dt, dist)
	local current = root.Position + dir * step

	local flatDir = Vector3.new(dir.X, 0, dir.Z)
	if flatDir.Magnitude > 0.05 then
		local blended = Fly.facing:Lerp(flatDir.Unit, math.clamp(dt * CONFIG.FlyTurn, 0, 1))
		if Vector3.new(blended.X, 0, blended.Z).Magnitude > 0.01 then
			Fly.facing = Vector3.new(blended.X, 0, blended.Z).Unit
		end
	end

	root.CFrame = CFrame.new(current, current + Fly.facing)
	root.AssemblyLinearVelocity = Vector3.zero
end))

--// ---------- armas y apuntado ----------
local Combat = { Equipped = nil, LastEquip = 0, Aim = nil, Screen = nil, LastAim = 0, OnScreen = false }
local skillIndex = 0
local lastAttack, lastSkill, lastCast = 0, 0, 0
local Quest = { Until = 0 }
local noticeText = nil

local function getWeapons()
	local list = {}
	local function collect(container)
		if not container then return end
		for _, t in ipairs(container:GetChildren()) do
			if t:IsA("Tool") and not matches(t.Name, CONFIG.FishToolKeywords) then
				table.insert(list, t)
			end
		end
	end
	collect(LocalPlayer.Character)
	collect(LocalPlayer:FindFirstChild("Backpack"))
	return list
end

local function findWeapon(typeKey)
	local name = State.Tool
	if name then
		local char = LocalPlayer.Character
		local t = char and char:FindFirstChild(name)
		if t and t:IsA("Tool") then return t end
		local bp = LocalPlayer:FindFirstChild("Backpack")
		t = bp and bp:FindFirstChild(name)
		if t and t:IsA("Tool") then return t end
	end

	local def = CONFIG.Weapons[typeKey]
	if not def or #def.Keys == 0 then return nil end

	local char = LocalPlayer.Character
	if char then
		for _, t in ipairs(char:GetChildren()) do
			if t:IsA("Tool") and matches(t.Name, def.Keys) then return t end
		end
	end
	for _, w in ipairs(getWeapons()) do
		if matches(w.Name, def.Keys) then return w end
	end
	return nil
end

local function equipTool(tool)
	local char, _, hum = getChar()
	if not char or not tool or not tool.Parent then return false end
	if tool.Parent == char then return true end
	if hum then
		local ok = pcall(function() hum:EquipTool(tool) end)
		if ok and tool.Parent == char then return true end
	end
	pcall(function() tool.Parent = char end)
	return tool.Parent == char
end

-- Equipa como mucho una vez por segundo y solo devuelve herramientas equipadas
local function ensureWeapon()
	local typeKey = State.Weapon
	if not typeKey then
		Combat.Equipped = nil
		return nil
	end

	local char = LocalPlayer.Character
	if not char then return nil end

	local def = CONFIG.Weapons[typeKey]
	if not def then
		Combat.Equipped = nil
		return nil
	end

	local equipped = char:FindFirstChildWhichIsA("Tool")
	if equipped then
		local okName = (State.Tool and equipped.Name == State.Tool) or matches(equipped.Name, def.Keys)
		if okName then
			Combat.Equipped = equipped
			return equipped
		end
	end

	local now = os.clock()
	if now - Combat.LastEquip < 1 then return Combat.Equipped end
	Combat.LastEquip = now

	local tool = findWeapon(typeKey)
	if tool then
		equipTool(tool)
		Combat.Equipped = (tool.Parent == char) and tool or nil
		return Combat.Equipped
	end

	Combat.Equipped = nil
	return nil
end

local function classifyTool(name)
	local n = tostring(name):lower()
	if n:find("fruit", 1, true) then return "Fruit" end
	for key, def in pairs(CONFIG.Weapons) do
		if key ~= "Fruit" and matches(n, def.Keys) then return key end
	end
	return nil
end

-- Elige sola la mejor arma del inventario: equipada > fruta > espada > melee > pistola
local function autoPickWeapon()
	local char = LocalPlayer.Character
	local priority = { Fruit = 1, Sword = 2, Melee = 3, Gun = 4 }
	local best, bestCat, bestScore

	for _, w in ipairs(getWeapons()) do
		local cat = classifyTool(w.Name)
		if cat then
			local score = priority[cat] or 9
			if char and w.Parent == char then score -= 0.5 end
			if not bestScore or score < bestScore then
				best, bestCat, bestScore = w, cat, score
			end
		end
	end

	if not best then return nil end
	State.Weapon = bestCat
	State.Tool = best.Name
	Combat.Equipped = nil
	ensureWeapon()
	return best
end

-- Devuelve si el objetivo quedó dentro de la pantalla
local function aimAt(part)
	if not part or not part.Parent then return false end
	local cam = Workspace.CurrentCamera
	if not cam then return false end

	local goal = part.Position + Vector3.new(0, CONFIG.AimOffsetY, 0)

	if CONFIG.CameraLock and State.CameraLock then
		cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, goal), 0.35)
	end

	-- el cursor real se mueve con throttle para no secuestrar el mouse
	local now = os.clock()
	if now - Combat.LastAim < CONFIG.AimMouseInterval then
		return Combat.OnScreen
	end
	Combat.LastAim = now

	local sp, onScreen = cam:WorldToViewportPoint(goal)
	Combat.OnScreen = onScreen and true or false
	if onScreen then
		Combat.Screen = Vector2.new(sp.X, sp.Y)
		inputMove(sp.X, sp.Y)
	end
	return Combat.OnScreen
end

local function useSkill()
	if not CONFIG.UseSkills then return end
	skillIndex = (skillIndex % #CONFIG.SkillKeys) + 1
	local key = CONFIG.SkillKeys[skillIndex]
	inputKey(true, key)
	task.delay(0.07, function() inputKey(false, key) end)
end

-- Autoclicker: pulsa la pantalla sobre el NPC mientras farmeas o pegas a jefes
local Clicker = { active = false }

local function startClicker()
	if Clicker.active then return end
	Clicker.active = true
	task.spawn(function()
		while Clicker.active and Hub.Running do
			local sp = Combat.Screen
			if sp and State.Weapon and Combat.OnScreen then
				inputClick(sp.X, sp.Y)
				task.wait(CONFIG.ClickInterval)
			else
				task.wait(0.05)
			end
		end
	end)
end

local function stopClicker()
	Clicker.active = false
end

-- El clicker hace el clic; Activate solo si el objetivo quedó fuera de pantalla
local function attack(enemy)
	if not enemy then return end
	local onScreen = aimAt(enemy.Root)
	local typeKey = State.Weapon
	if not typeKey then return end

	if typeKey == "Fruit" then
		if not onScreen then useSkill() end
		return
	end

	if onScreen then return end
	local tool = ensureWeapon()
	if tool then
		pcall(function() tool:Activate() end)
	end
end

local function invokeStartQuest(name, level)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local comm = remotes and remotes:FindFirstChild("CommF_")
	if not comm then return false end
	return pcall(function() comm:InvokeServer("StartQuest", name, level) end)
end

-- Reintenta unos segundos: el cuadro de quest tarda en aparecer
local function clickAcceptButton()
	for _ = 1, 12 do
		for _, obj in ipairs(PlayerGui:GetDescendants()) do
			if obj:IsA("TextButton") and obj.Visible and obj.AbsoluteSize.Magnitude > 0
				and matches(obj.Text, CONFIG.AcceptKeywords) then
				pcall(function() obj:Activate() end)
				local pos = obj.AbsolutePosition + (obj.AbsoluteSize * 0.5)
				inputClick(pos.X, pos.Y)
				return true
			end
		end
		task.wait(0.2)
	end
	return false
end

-- Primero el prompt del NPC (ruta real del juego); el remote queda de respaldo
local function takeQuest(giver)
	if giver.Prompt then
		firePrompt(giver.Prompt)
	else
		invokeStartQuest(giver.Model.Name, giver.Level or getPlayerLevel() or 1)
	end
	if giver.Click then fireClick(giver.Click) end
	task.spawn(clickAcceptButton)
end

local function findGiverFor(enemy, pos)
	local key = normName(enemy.Model.Name)
	if key == "" then return nil end

	local best, bestScore = nil, math.huge
	for _, g in ipairs(Scan.givers) do
		if g.Model.Parent and g.Root.Parent then
			local gk = normName(g.Model.Name)
			local lvlDiff = 0
			if g.Level and enemy.Level then
				lvlDiff = math.abs(g.Level - enemy.Level)
			end
			local score

			if gk == key or (gk ~= "" and (gk:find(key, 1, true) or key:find(gk, 1, true))) then
				score = (g.Root.Position - enemy.Root.Position).Magnitude + lvlDiff * 60
			else
				if not g.Level or lvlDiff > 8 then continue end
				score = 6000 + (g.Root.Position - pos).Magnitude + lvlDiff * 200
			end

			if score < bestScore then best, bestScore = g, score end
		end
	end
	return best
end

local function findGiverByLevel(pos, level)
	local band = levelBand(level or 1) * 2
	local best, bestScore = nil, math.huge
	for _, g in ipairs(Scan.givers) do
		if g.Model.Parent and g.Root.Parent then
			local score
			if g.Level and level then
				local diff = math.abs(g.Level - level)
				if diff > band then continue end
				score = diff * 100 + (g.Root.Position - pos).Magnitude * 0.2
			else
				score = 5000 + (g.Root.Position - pos).Magnitude
			end
			if score < bestScore then best, bestScore = g, score end
		end
	end
	return best
end

local function hoverFor(typeKey)
	return CONFIG.HoverAboveByCategory[typeKey] or CONFIG.HoverAbove
end

-- Se coloca por encima de la cabeza, fuera del alcance de los NPC
local function engage(enemy, now, def)
	local _, root = getChar()
	if not root then return 0 end

	local head = enemy.Root.Position
	Fly.target = head + Vector3.new(0, hoverFor(State.Weapon), 0)

	local dist = (head - root.Position).Magnitude
	Combat.Aim = enemy.Root

	local flat = Vector3.new(head.X - root.Position.X, 0, head.Z - root.Position.Z)
	if flat.Magnitude > 0.6 then Fly.facing = flat.Unit end

	ensureWeapon()

	local reach = (def and def.Dist or 16) + 6
	if dist < reach then
		if now - lastAttack > CONFIG.AttackInterval then
			lastAttack = now
			attack(enemy)
		end

		local chance = def and def.SkillChance or 0.4
		if def and def.UseSkills and now - lastSkill > CONFIG.SkillInterval and math.random() < chance then
			lastSkill = now
			useSkill()
		end
	end

	return dist
end

local function farmTick(now)
	local _, root = getChar()
	if not root then return end
	Fly.setActive(true)

	local level = getPlayerLevel()
	local enemy = pickBestEnemy(root.Position)

	if not enemy then
		Combat.Aim = nil
		if now > Quest.Until then
			local giver = findGiverByLevel(root.Position, level)
			if giver then
				local gDist = (giver.Root.Position - root.Position).Magnitude
				Fly.target = giver.Root.Position + Vector3.new(0, CONFIG.HoverHeight, 0)
				noticeText = "Misión Nv " .. tostring(giver.Level or "?") .. " · " .. giver.Model.Name
				if gDist < CONFIG.QuestDistance then
					Quest.Until = now + CONFIG.QuestTimeout
					takeQuest(giver)
				end
				return
			end
		end
		Fly.target = root.Position
		if CONFIG.HighestOnlySeas[SeaId] then
			noticeText = "Buscando el NPC más fuerte del mar"
		else
			noticeText = level and ("Sin NPC de nivel " .. level .. " · buscando") or "Leyendo nivel..."
		end
		return
	end

	if enemy.Level and now > Quest.Until then
		local giver = findGiverFor(enemy, root.Position)
		if giver then
			local gDist = (giver.Root.Position - root.Position).Magnitude
			if gDist < CONFIG.QuestDistance then
				Quest.Until = now + CONFIG.QuestTimeout
				takeQuest(giver)
			else
				Fly.target = giver.Root.Position + Vector3.new(0, CONFIG.HoverHeight, 0)
				noticeText = "Misión Nv " .. tostring(enemy.Level) .. " · " .. giver.Model.Name
				return
			end
		end
	end

	local def = CONFIG.Weapons[State.Weapon]
	local dist = engage(enemy, now, def)

	noticeText = string.format("%s%s · %.0f m", enemy.Model.Name,
		enemy.Level and (" [Nv " .. enemy.Level .. "]") or "", dist)
end

local function bossTick(now)
	local _, root = getChar()
	if not root then return end
	Fly.setActive(true)

	local boss = nearest(Scan.bosses, root.Position, function(b) return b.Root.Position end, function(b)
		if not (b.Model.Parent and b.Root.Parent) then return false end
		local hum = b.Model:FindFirstChildOfClass("Humanoid")
		return hum ~= nil and hum.Health > 0
	end)

	if not boss then
		Combat.Aim = nil
		noticeText = "Sin jefes en este mar"
		Fly.target = root.Position
		return
	end

	local def = CONFIG.Weapons[State.Weapon]
	local dist = engage(boss, now, def)

	noticeText = string.format("Jefe: %s%s · %.0f m", boss.Model.Name,
		boss.Level and (" [Nv " .. boss.Level .. "]") or "", dist)
end

local Chest = { Current = nil, Until = 0 }

local function chestTick(now)
	local _, root = getChar()
	if not root then return end
	Fly.setActive(true)
	Combat.Aim = nil

	local chest
	if Chest.Current and Chest.Current.Object.Parent and now < Chest.Until then
		chest = Chest.Current
	else
		Chest.Current = nil
		chest = nearest(Scan.chests, root.Position, function(c) return c.Position end, function(c)
			return c.Object.Parent ~= nil
		end)
		if chest then
			Chest.Current = chest
			Chest.Until = now + CONFIG.ChestLockTime
		end
	end

	if chest then
		local dist = (chest.Position - root.Position).Magnitude
		Fly.target = chest.Position + Vector3.new(0, CONFIG.HoverHeight, 0)
		noticeText = string.format("Cofre · %.0f m", dist)
		if dist < CONFIG.ChestReach then
			looted[chest.Object] = now + CONFIG.ChestBlacklist
			Chest.Current = nil
			if chest.Prompt then firePrompt(chest.Prompt) end
			local cd = chest.Object:FindFirstChildWhichIsA("ClickDetector", true)
			if cd then fireClick(cd) end
		end
		return
	end

	noticeText = "Patrullando el mapa en busca de cofres"
	if not Fly.target or (Fly.target - root.Position).Magnitude < 30 then
		if #Scan.islands > 0 then
			local isl = Scan.islands[math.random(#Scan.islands)]
			local a = math.random() * math.pi * 2
			local p = isl.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * math.random(40, 200)
			local ground = groundAt(p)
			Fly.target = Vector3.new(p.X, (ground and ground.Y or p.Y) + CONFIG.HoverHeight + 10, p.Z)
		else
			local p = root.Position + Vector3.new(math.random(-700, 700), 0, math.random(-700, 700))
			local ground = groundAt(p)
			Fly.target = Vector3.new(p.X, (ground and ground.Y or p.Y) + CONFIG.HoverHeight + 10, p.Z)
		end
	end
end

local function raidTick(now)
	local _, root = getChar()
	if not root then return end
	Fly.setActive(true)
	Combat.Aim = nil

	local portal = nearest(Scan.portals, root.Position, function(p) return p.Root.Position end)
	if not portal then
		noticeText = "Sin portal de raid"
		Fly.target = root.Position
		return
	end

	Fly.target = portal.Root.Position + Vector3.new(0, CONFIG.HoverHeight, 0)
	noticeText = "Raid: " .. portal.Model.Name

	if (portal.Root.Position - root.Position).Magnitude < 16 and now - lastCast > CONFIG.PromptCooldown then
		lastCast = now
		firePrompt(portal.Prompt)
		if portal.Click then fireClick(portal.Click) end
	end
end
--// ============================================================
--// KAB HUB v4.5 — EDICIÓN BLOX FRUITS — PARTE 4/5
--// ESP · teleport · bucle · interfaz base · pestañas · páginas
--// ============================================================

--// ---------- ESP ----------
local ESP = { folder = nil, labels = {} }

local function islandLivePos(item)
	local obj = item.Object
	if not obj or not obj.Parent then return nil end
	if obj:IsA("BasePart") then return obj.Position end
	local pos = islandPosition(obj)
	return pos
end

function updateESP()
	local _, root = getChar()
	if not root then return end
	for _, item in ipairs(ESP.labels) do
		local label = item.Label
		if label and label.Parent then
			local pos = islandLivePos(item)
			if pos then
				if item.Part and item.Part.Parent then
					item.Part.CFrame = CFrame.new(pos)
				end
				label.Text = string.format("%s\n%.0f m", item.Display, (pos - root.Position).Magnitude)
			else
				label.Text = item.Display .. "\n-- m"
			end
		end
	end
end

function rebuildESP()
	if ESP.folder then ESP.folder:Destroy() end
	ESP.folder, ESP.labels = nil, {}
	if not State.ESP then return end

	ESP.folder = Instance.new("Folder")
	ESP.folder.Name = "KAB_IslandESP"
	ESP.folder.Parent = Workspace

	for _, isl in ipairs(Scan.islands) do
		local anchor = Instance.new("Part")
		anchor.Name = "ESP"
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanQuery = false
		anchor.CanTouch = false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(1, 1, 1)
		anchor.CFrame = CFrame.new(isl.Position)
		anchor.Parent = ESP.folder

		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(185, 44)
		bb.AlwaysOnTop = true
		bb.MaxDistance = 100000
		bb.Adornee = anchor
		bb.Parent = ESP.folder

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
		lbl.BackgroundTransparency = 0.35
		lbl.Text = isl.Display .. "\n-- m"
		lbl.TextColor3 = CONFIG.AccentCyan
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.Parent = bb
		addCorner(lbl, 6)
		addStroke(lbl, CONFIG.AccentGold, 1, 0.25)

		table.insert(ESP.labels, { Label = lbl, Display = isl.Display, Part = anchor, Object = isl.Object })
	end

	updateESP()
end

function setESP(on)
	if not on then
		if ESP.folder then ESP.folder:Destroy() end
		ESP.folder, ESP.labels = nil, {}
		return
	end
	rebuildESP()
end

--// ---------- teleport ----------
local TP = {
	Active = false,
	Phase = "idle",
	Name = "",
	Landing = nil,
	Island = nil,
	LastMove = 0,
	LastDist = math.huge,
}
local selectedIsland = nil
local startTeleport

local function anyMovement()
	return State.AutoFarm or State.AutoChest or State.Boss or State.Raid or TP.Active
end

local function landAt(pos, name)
	local _, root = getChar()
	if root then
		root.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0))
		root.AssemblyLinearVelocity = Vector3.zero
	end
	Fly.lockAt(pos + Vector3.new(0, CONFIG.LandOffset, 0))
	TP.Phase = "locked"
	noticeText = "Aterrizado en " .. name
end

-- Distancia horizontal: el objetivo está sobre el suelo, medir en 3D nunca llegaba
local function teleportTick(now)
	local _, root = getChar()
	if not root then return end

	if TP.Island and not TP.Island.Object.Parent then
		local again = nearest(Scan.islands, root.Position, function(i) return i.Position end)
		if again then
			startTeleport(again)
			return
		end
	end

	if TP.Phase == "travel" then
		Fly.setActive(true)
		Combat.Aim = nil
		local landing = TP.Landing
		local flat = Vector3.new(landing.X - root.Position.X, 0, landing.Z - root.Position.Z)
		local hDist = flat.Magnitude
		local vDist = math.abs(landing.Y - root.Position.Y)

		Fly.target = landing + Vector3.new(0, CONFIG.HoverHeight, 0)
		noticeText = string.format("Volando a %s · %.0f m", TP.Name, hDist)

		if hDist < CONFIG.TeleportArriveRadius and vDist < 30 then
			landAt(landing, TP.Name)
			return
		end

		if math.abs(hDist - TP.LastDist) > 12 then
			TP.LastDist = hDist
			TP.LastMove = now
		elseif now - TP.LastMove > CONFIG.TeleportStuckTime then
			TP.LastMove = now
			local base = (TP.Island and TP.Island.Position) or root.Position
			TP.Landing = groundAt(base) or TP.Landing
		end
	elseif TP.Phase == "locked" then
		noticeText = "Bloqueado en " .. TP.Name
	end
end

function startTeleport(island)
	if not island or not island.Object.Parent then return false end
	local landing = groundAt(island.Position)
	if not landing then return false end

	TP.Island = island
	TP.Name = island.Display or island.Name
	TP.Landing = landing
	TP.Phase = "travel"
	TP.Active = true
	TP.LastMove = os.clock()
	TP.LastDist = math.huge
	Fly.unlock()
	Fly.setActive(true)
	Fly.target = landing + Vector3.new(0, CONFIG.HoverHeight, 0)
	return true
end

function stopTeleport()
	TP.Active, TP.Phase = false, "idle"
	TP.Island, TP.Landing = nil, nil
	Fly.unlock()
	Fly.target = nil
	if not anyMovement() then Fly.setActive(false) end
end

function setBottomNotice(visible, text)
	if not UI.BottomNotice or not UI.BottomNoticeLabel then return end
	if text then UI.BottomNoticeLabel.Text = text end
	UI.BottomNotice.Visible = visible
end

-- El teleport solo manda mientras viaja; ya aterrizado libera a los demás
local function activeDriver()
	if TP.Active and TP.Phase == "travel" then return "teleport" end
	if State.Boss then return "boss" end
	if State.AutoFarm then return "farm" end
	if State.AutoChest then return "chest" end
	if State.Raid then return "raid" end
	return nil
end

local nextScan = { enemies = 0, chests = 0, islands = 0, portals = 0 }
local lastIslandKey, lastESP, lastEspScan = "", 0, 0
local lastLoopError = nil
local lastTickAt = os.clock()

local function safeScan(fn)
	local ok, err = pcall(fn)
	if not ok then
		if err ~= lastLoopError then
			warn("[KAB] escaneo: " .. tostring(err))
			lastLoopError = err
		end
	end
end

local function tickBody()
	local now = os.clock()
	lastTickAt = now

	if now >= nextScan.enemies then
		nextScan.enemies = now + CONFIG.ScanIntervals.enemies
		safeScan(scanEnemies)
	end
	if now >= nextScan.chests then
		nextScan.chests = now + CONFIG.ScanIntervals.chests
		safeScan(scanChests)
	end
	if now >= nextScan.portals then
		nextScan.portals = now + CONFIG.ScanIntervals.portals
		safeScan(scanPortals)
	end
	if now >= nextScan.islands then
		nextScan.islands = now + CONFIG.ScanIntervals.islands
		safeScan(scanIslands)

		if Scan.islandKey ~= lastIslandKey then
			lastIslandKey = Scan.islandKey
			if State.ESP then rebuildESP() end
			if refreshDropdown then refreshDropdown() end
		end
	end

	if State.ESP then
		if #Scan.islands == 0 then
			if now - lastEspScan > 1 then
				lastEspScan = now
				safeScan(scanIslands)
			end
		elseif now - lastESP > 0.15 then
			lastESP = now
			updateESP()
		end
	end

	local driver = activeDriver()
	-- si otro módulo toma el control, se libera el bloqueo del teleport
	if driver ~= "teleport" and Fly.locked then Fly.unlock() end

	if driver == "farm" or driver == "boss" then
		startClicker()
	else
		stopClicker()
	end

	if driver == "teleport" then
		teleportTick(now)
	elseif driver == "boss" then
		bossTick(now)
	elseif driver == "farm" then
		farmTick(now)
	elseif driver == "chest" then
		chestTick(now)
	elseif driver == "raid" then
		raidTick(now)
	else
		Combat.Aim = nil
		if Fly.active and not Fly.locked then
			Fly.setActive(false)
		end
	end

	if noticeText then
		setBottomNotice(true, noticeText)
		noticeText = nil
	end
end

-- Cada bucle lleva un identificador: si el vigilante relanza, el viejo muere solo
function startMainLoop()
	Hub.LoopId += 1
	local myId = Hub.LoopId
	task.spawn(function()
		lastTickAt = os.clock()
		while Hub.Running and Hub.LoopId == myId do
			task.wait(0.1)
			local ok, err = pcall(tickBody)
			if not ok then
				if err ~= lastLoopError then
					warn("[KAB] bucle: " .. tostring(err))
					lastLoopError = err
				end
			end
		end
	end)
end

task.spawn(function()
	while Hub.Running do
		task.wait(1)
		if Hub.Running and os.clock() - lastTickAt > 5 then
			warn("[KAB] bucle atascado, reiniciando")
			lastTickAt = os.clock()
			startMainLoop()
		end
	end
end)

-- La cámara se fija al objetivo después del script de cámara del juego
RunService:BindToRenderStep("KAB_Aim", Enum.RenderPriority.Camera.Value + 1, function()
	if Combat.Aim and Combat.Aim.Parent then
		aimAt(Combat.Aim)
	end
end)

--// ---------- interfaz: base ----------
do
	UI.ScreenGui = Instance.new("ScreenGui")
	UI.ScreenGui.Name = GUI_NAME
	UI.ScreenGui.ResetOnSpawn = false
	UI.ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	UI.ScreenGui.Parent = PlayerGui

	UI.BASE_SIZE = UDim2.fromOffset(520, 340)

	local main = Instance.new("Frame")
	main.Size = UI.BASE_SIZE
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Position = UDim2.fromScale(0.5, 0.5)
	main.BackgroundColor3 = CONFIG.DarkSea
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	main.Parent = UI.ScreenGui
	UI.MainFrame = main
	addCorner(main, 14)
	attachLED(addStroke(main, Color3.fromRGB(255, 255, 255), 2.8, 0), 0)

	UI.MainUIScale = Instance.new("UIScale")
	UI.MainUIScale.Scale = CONFIG.SizeScales.Mediano
	UI.MainUIScale.Parent = main

	local bg = Instance.new("ImageLabel")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundTransparency = 1
	bg.Image = CONFIG.BackgroundImage
	bg.ImageTransparency = CONFIG.ImageTransparency
	bg.ScaleType = Enum.ScaleType.Crop
	bg.ZIndex = 1
	bg.Parent = main

	local overlay = Instance.new("Frame")
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundColor3 = CONFIG.DarkSea
	overlay.BackgroundTransparency = CONFIG.OverlayTransparency
	overlay.BorderSizePixel = 0
	overlay.ZIndex = 2
	overlay.Parent = main

	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(1, 0, 0, 44)
	topBar.BackgroundColor3 = Color3.fromRGB(9, 13, 24)
	topBar.BackgroundTransparency = 0.22
	topBar.BorderSizePixel = 0
	topBar.ZIndex = 5
	topBar.Parent = main
	UI.TopBar = topBar

	local divider = Instance.new("Frame")
	divider.Size = UDim2.new(1, 0, 0, 2)
	divider.Position = UDim2.new(0, 0, 1, -2)
	divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	divider.BackgroundTransparency = 0.25
	divider.BorderSizePixel = 0
	divider.ZIndex = 5
	divider.Parent = topBar
	attachLED(divider, 0)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -110, 1, 0)
	title.Position = UDim2.fromOffset(16, 0)
	title.BackgroundTransparency = 1
	title.Text = CONFIG.HubTitle .. "  " .. CONFIG.Version
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 17
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 6
	title.Parent = topBar
	attachLED(title, 20)

	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromOffset(74, 30)
	holder.AnchorPoint = Vector2.new(1, 0.5)
	holder.Position = UDim2.new(1, -10, 0.5, 0)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 6
	holder.Parent = topBar

	local hLay = Instance.new("UIListLayout")
	hLay.FillDirection = Enum.FillDirection.Horizontal
	hLay.HorizontalAlignment = Enum.HorizontalAlignment.Right
	hLay.VerticalAlignment = Enum.VerticalAlignment.Center
	hLay.Padding = UDim.new(0, 8)
	hLay.Parent = holder

	local minBtn = Instance.new("TextButton")
	minBtn.Size = UDim2.fromOffset(30, 30)
	minBtn.BackgroundColor3 = CONFIG.PanelBg
	minBtn.BackgroundTransparency = 0.15
	minBtn.Text = "-"
	minBtn.TextColor3 = CONFIG.TextWhite
	minBtn.Font = Enum.Font.GothamBold
	minBtn.TextSize = 20
	minBtn.ZIndex = 7
	minBtn.Parent = holder
	UI.MinimizeBtn = minBtn
	addCorner(minBtn, 8)
	addStroke(minBtn, Color3.fromRGB(120, 145, 200), 1, 0.45)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(30, 30)
	closeBtn.BackgroundColor3 = CONFIG.DangerRed
	closeBtn.BackgroundTransparency = 0.15
	closeBtn.Text = "X"
	closeBtn.TextColor3 = CONFIG.TextWhite
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 14
	closeBtn.ZIndex = 7
	closeBtn.Parent = holder
	UI.CloseBtn = closeBtn
	addCorner(closeBtn, 8)
	addStroke(closeBtn, Color3.fromRGB(255, 130, 130), 1, 0.45)

	local notice = Instance.new("Frame")
	notice.Size = UDim2.new(1, -24, 0, 28)
	notice.AnchorPoint = Vector2.new(0.5, 1)
	notice.Position = UDim2.new(0.5, 0, 1, -8)
	notice.BackgroundColor3 = Color3.fromRGB(32, 22, 12)
	notice.BackgroundTransparency = 0.12
	notice.BorderSizePixel = 0
	notice.Visible = false
	notice.ZIndex = 15
	notice.Parent = main
	UI.BottomNotice = notice
	addCorner(notice, 8)
	addStroke(notice, CONFIG.WarnAmber, 1.3, 0.1)

	local noticeLabel = Instance.new("TextLabel")
	noticeLabel.Size = UDim2.fromScale(1, 1)
	noticeLabel.BackgroundTransparency = 1
	noticeLabel.Text = ""
	noticeLabel.TextColor3 = CONFIG.WarnAmber
	noticeLabel.Font = Enum.Font.GothamBold
	noticeLabel.TextSize = 12
	noticeLabel.ZIndex = 16
	noticeLabel.Parent = notice
	UI.BottomNoticeLabel = noticeLabel
end

--// ---------- interfaz: pestañas ----------
local Pages = {}
local Toggles = {}

local function turnOffOthers(name)
	for key, ctrl in pairs(Toggles) do
		if key ~= name and ctrl.Get() then ctrl.Set(false) end
	end
end

local function selectTab(name)
	for tabName, data in pairs(Pages) do
		local on = (tabName == name)
		data.Page.Visible = on
		tween(data.Button, 0.15, {
			BackgroundColor3 = on and Color3.fromRGB(28, 42, 76) or Color3.fromRGB(16, 22, 38),
			BackgroundTransparency = on and 0.10 or 0.35,
		})
		data.Stroke.Transparency = on and 0.10 or 0.78
		data.Label.TextColor3 = on and CONFIG.TextWhite or CONFIG.TextMuted
	end
end

do
	local sidebar = Instance.new("ScrollingFrame")
	sidebar.Size = UDim2.new(0, 136, 1, -60)
	sidebar.Position = UDim2.fromOffset(10, 50)
	sidebar.BackgroundColor3 = CONFIG.SidebarBg
	sidebar.BackgroundTransparency = 0.34
	sidebar.BorderSizePixel = 0
	sidebar.ScrollBarThickness = 2
	sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
	sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sidebar.ZIndex = 5
	sidebar.Parent = UI.MainFrame
	addCorner(sidebar, 10)
	addStroke(sidebar, Color3.fromRGB(90, 120, 180), 1, 0.6)

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = sidebar

	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 7)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Parent = sidebar

	local pagesHolder = Instance.new("Frame")
	pagesHolder.Size = UDim2.new(1, -164, 1, -60)
	pagesHolder.Position = UDim2.fromOffset(154, 50)
	pagesHolder.BackgroundColor3 = CONFIG.PanelBg
	pagesHolder.BackgroundTransparency = 0.36
	pagesHolder.BorderSizePixel = 0
	pagesHolder.ClipsDescendants = true
	pagesHolder.ZIndex = 5
	pagesHolder.Parent = UI.MainFrame
	addCorner(pagesHolder, 10)
	addStroke(pagesHolder, Color3.fromRGB(90, 120, 180), 1, 0.6)

	local order = 0
	UI.CreateTab = function(tabName)
		order += 1
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 36)
		btn.BackgroundColor3 = Color3.fromRGB(16, 22, 38)
		btn.BackgroundTransparency = 0.35
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.LayoutOrder = order
		btn.ZIndex = 6
		btn.Parent = sidebar
		addCorner(btn, 8)
		local stroke = addStroke(btn, CONFIG.AccentCyan, 1.3, 0.78)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -16, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = tabName
		lbl.TextColor3 = CONFIG.TextMuted
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 13
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 7
		lbl.Parent = btn

		local page = Instance.new("ScrollingFrame")
		page.Size = UDim2.fromScale(1, 1)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 4
		page.ScrollBarImageColor3 = CONFIG.AccentCyan
		page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Visible = false
		page.ZIndex = 6
		page.Parent = pagesHolder

		local pPad = Instance.new("UIPadding")
		pPad.PaddingTop = UDim.new(0, 10)
		pPad.PaddingBottom = UDim.new(0, 36)
		pPad.PaddingLeft = UDim.new(0, 10)
		pPad.PaddingRight = UDim.new(0, 10)
		pPad.Parent = page

		local pLay = Instance.new("UIListLayout")
		pLay.Padding = UDim.new(0, 8)
		pLay.SortOrder = Enum.SortOrder.LayoutOrder
		pLay.Parent = page

		Pages[tabName] = { Button = btn, Stroke = stroke, Label = lbl, Page = page }
		track(btn.MouseButton1Click:Connect(function() selectTab(tabName) end))
		return page
	end
end

-- Orden explícito dentro de cada página: encabezados, tarjetas y desplegables
local layoutOrder = 0

local function createSectionHeader(parent, text)
	layoutOrder += 1
	local h = Instance.new("TextLabel")
	h.Size = UDim2.new(1, 0, 0, 18)
	h.BackgroundTransparency = 1
	h.Text = text
	h.TextColor3 = CONFIG.AccentGold
	h.Font = Enum.Font.GothamBlack
	h.TextSize = 11
	h.TextXAlignment = Enum.TextXAlignment.Left
	h.LayoutOrder = layoutOrder
	h.ZIndex = 7
	h.Parent = parent
	return h
end

local function createToggleCard(parent, titleText, descText, onChanged)
	layoutOrder += 1
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 62)
	card.BackgroundColor3 = CONFIG.CardBg
	card.BackgroundTransparency = 0.22
	card.BorderSizePixel = 0
	card.LayoutOrder = layoutOrder
	card.ZIndex = 7
	card.Parent = parent
	addCorner(card, 10)
	local stroke = addStroke(card, Color3.fromRGB(90, 120, 180), 1.1, 0.55)

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -78, 0, 20)
	t.Position = UDim2.fromOffset(12, 9)
	t.BackgroundTransparency = 1
	t.Text = titleText
	t.TextColor3 = CONFIG.TextWhite
	t.Font = Enum.Font.GothamBold
	t.TextSize = 13
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.ZIndex = 8
	t.Parent = card

	local d = Instance.new("TextLabel")
	d.Size = UDim2.new(1, -78, 0, 24)
	d.Position = UDim2.fromOffset(12, 30)
	d.BackgroundTransparency = 1
	d.Text = descText
	d.TextColor3 = CONFIG.TextMuted
	d.Font = Enum.Font.Gotham
	d.TextSize = 11
	d.TextWrapped = true
	d.TextXAlignment = Enum.TextXAlignment.Left
	d.ZIndex = 8
	d.Parent = card

	local switch = Instance.new("TextButton")
	switch.Size = UDim2.fromOffset(48, 24)
	switch.AnchorPoint = Vector2.new(1, 0.5)
	switch.Position = UDim2.new(1, -12, 0.5, 0)
	switch.BackgroundColor3 = Color3.fromRGB(45, 55, 76)
	switch.Text = ""
	switch.AutoButtonColor = false
	switch.ZIndex = 8
	switch.Parent = card
	addCorner(switch, 12)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(18, 18)
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Position = UDim2.new(0, 3, 0.5, 0)
	knob.BackgroundColor3 = CONFIG.TextWhite
	knob.BorderSizePixel = 0
	knob.ZIndex = 9
	knob.Parent = switch
	addCorner(knob, 9)

	local state = false
	local ctrl = {}
	function ctrl.Set(val, silent)
		state = val and true or false
		tween(switch, 0.16, { BackgroundColor3 = state and CONFIG.ActiveGreen or Color3.fromRGB(45, 55, 76) })
		tween(knob, 0.16, { Position = state and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) })
		stroke.Color = state and CONFIG.ActiveGreen or Color3.fromRGB(90, 120, 180)
		stroke.Transparency = state and 0.15 or 0.55
		if not silent and onChanged then onChanged(state) end
	end
	function ctrl.Get() return state end
	track(switch.MouseButton1Click:Connect(function() ctrl.Set(not state, false) end))
	return ctrl
end

-- Desplegable reutilizable (armas e islas)
local function createDropdown(parent, placeholder, heightOpen)
	layoutOrder += 1
	local box = Instance.new("Frame")
	box.Size = UDim2.new(1, 0, 0, 38)
	box.BackgroundColor3 = CONFIG.CardBg
	box.BackgroundTransparency = 0.20
	box.BorderSizePixel = 0
	box.ClipsDescendants = true
	box.LayoutOrder = layoutOrder
	box.ZIndex = 7
	box.Parent = parent
	addCorner(box, 9)
	addStroke(box, CONFIG.AccentCyan, 1.1, 0.55)

	local header = Instance.new("TextButton")
	header.Size = UDim2.new(1, 0, 0, 38)
	header.BackgroundTransparency = 1
	header.Text = ""
	header.ZIndex = 8
	header.Parent = box

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -40, 1, 0)
	title.Position = UDim2.fromOffset(12, 0)
	title.BackgroundTransparency = 1
	title.Text = placeholder
	title.TextColor3 = CONFIG.TextWhite
	title.Font = Enum.Font.GothamBold
	title.TextSize = 12
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 9
	title.Parent = header

	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.fromOffset(26, 38)
	arrow.Position = UDim2.new(1, -30, 0, 0)
	arrow.BackgroundTransparency = 1
	arrow.Text = "▼"
	arrow.TextColor3 = CONFIG.AccentGold
	arrow.Font = Enum.Font.GothamBold
	arrow.TextSize = 12
	arrow.ZIndex = 9
	arrow.Parent = header

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -12, 0, heightOpen - 46)
	scroll.Position = UDim2.fromOffset(6, 40)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 3
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ZIndex = 8
	scroll.Parent = box

	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 4)
	lay.Parent = scroll

	local open = false
	local api = {}

	function api.SetOpen(value)
		open = value
		arrow.Text = open and "▲" or "▼"
		tween(box, 0.18, { Size = UDim2.new(1, 0, 0, open and heightOpen or 38) })
	end

	function api.SetText(text)
		title.Text = text
	end

	function api.SetOptions(list)
		for _, c in ipairs(scroll:GetChildren()) do
			if c:IsA("TextButton") or c:IsA("TextLabel") then c:Destroy() end
		end
		if #list == 0 then
			local empty = Instance.new("TextLabel")
			empty.Size = UDim2.new(1, -6, 0, 26)
			empty.BackgroundTransparency = 1
			empty.Text = "Nada detectado"
			empty.TextColor3 = CONFIG.TextMuted
			empty.Font = Enum.Font.Gotham
			empty.TextSize = 12
			empty.TextXAlignment = Enum.TextXAlignment.Left
			empty.ZIndex = 9
			empty.Parent = scroll
			return
		end
		for _, item in ipairs(list) do
			local opt = Instance.new("TextButton")
			opt.Size = UDim2.new(1, -6, 0, 28)
			opt.BackgroundColor3 = Color3.fromRGB(22, 30, 52)
			opt.BackgroundTransparency = 0.20
			opt.Text = "  " .. item.Text
			opt.TextColor3 = CONFIG.TextWhite
			opt.Font = Enum.Font.GothamMedium
			opt.TextSize = 12
			opt.TextXAlignment = Enum.TextXAlignment.Left
			opt.ZIndex = 9
			opt.Parent = scroll
			addCorner(opt, 6)
			track(opt.MouseButton1Click:Connect(function()
				api.SetText(item.Text)
				api.SetOpen(false)
				if item.OnPick then item.OnPick() end
			end))
		end
	end

	track(header.MouseButton1Click:Connect(function()
		api.SetOpen(not open)
	end))

	return api
end
--// ---------- pestaña Farmeo ----------
local FarmPage = UI.CreateTab("Farmeo")
createSectionHeader(FarmPage, "ARMA DE COMBATE")

local WeaponDropdown = createDropdown(FarmPage, "Arma automática", 164)

local function refreshWeaponList()
	local options = {}
	local covered = {}

	for _, w in ipairs(getWeapons()) do
		local cat = classifyTool(w.Name)
		if cat then
			covered[cat] = true
			table.insert(options, {
				Text = w.Name,
				OnPick = function()
					State.Weapon = cat
					State.Tool = w.Name
					Combat.Equipped = nil
					ensureWeapon()
					noticeText = "Arma: " .. w.Name
				end,
			})
		end
	end

	for _, key in ipairs(CONFIG.WeaponOrder) do
		if not covered[key] then
			local def = CONFIG.Weapons[key]
			table.insert(options, {
				Text = def.Label .. " (automática)",
				OnPick = function()
					State.Weapon = key
					State.Tool = nil
					Combat.Equipped = nil
					ensureWeapon()
					noticeText = "Arma: " .. def.Label
				end,
			})
		end
	end

	WeaponDropdown.SetOptions(options)
end

refreshWeaponList()

do
	local picked = autoPickWeapon()
	if picked then
		WeaponDropdown.SetText(picked.Name)
		noticeText = "Arma detectada: " .. picked.Name
	else
		WeaponDropdown.SetText("Sin armas en el inventario")
	end
end

createSectionHeader(FarmPage, "OPCIONES DE FARMEO")

local farmToggle
farmToggle = createToggleCard(FarmPage, "Farmeo de nivel", "Vuela sobre el NPC más fuerte y le golpea con autoclicker mientras está fuera de su alcance.", function(on)
	if on and not State.Weapon then
		setBottomNotice(true, "Elige un arma primero")
		farmToggle.Set(false, true)
		return
	end
	if on then turnOffOthers("AutoFarm") end
	State.AutoFarm = on
	if on then
		Fly.setActive(true)
		Quest.Until = 0
		Combat.Equipped = nil
		ensureWeapon()
		noticeText = "Farmeo activado"
	else
		Combat.Aim = nil
		if not anyMovement() then Fly.setActive(false) end
		noticeText = nil
		setBottomNotice(false)
	end
end)
Toggles.AutoFarm = farmToggle

local chestToggle
chestToggle = createToggleCard(FarmPage, "Auto cofres", "Recorre el mapa volando y abre cofres sin límite de rango.", function(on)
	if on then turnOffOthers("AutoChest") end
	State.AutoChest = on
	if on then
		Fly.setActive(true)
		noticeText = "Buscando cofres"
	else
		Chest.Current, Chest.Until = nil, 0
		if not anyMovement() then Fly.setActive(false) end
		noticeText = nil
		setBottomNotice(false)
	end
end)
Toggles.AutoChest = chestToggle

local bossToggle
bossToggle = createToggleCard(FarmPage, "Auto jefes", "Vuela a los jefes del mar actual y los ataca con el arma elegida, sin importar el nivel.", function(on)
	if on and not State.Weapon then
		setBottomNotice(true, "Elige un arma primero")
		bossToggle.Set(false, true)
		return
	end
	if on then turnOffOthers("AutoBoss") end
	State.Boss = on
	if on then
		Fly.setActive(true)
		Combat.Equipped = nil
		ensureWeapon()
		noticeText = "Buscando jefes"
	else
		Combat.Aim = nil
		if not anyMovement() then Fly.setActive(false) end
		noticeText = nil
		setBottomNotice(false)
	end
end)
Toggles.AutoBoss = bossToggle
--// ---------- pestaña Raids y ESP ----------
local RaidPage = UI.CreateTab("Raids y ESP")
createSectionHeader(RaidPage, "RAIDS Y VISUALIZACIÓN")

local raidToggle
raidToggle = createToggleCard(RaidPage, "Auto raids", "Vuela al portal de raid más cercano y lo activa.", function(on)
	if on then turnOffOthers("AutoRaid") end
	State.Raid = on
	if on then
		Fly.setActive(true)
		noticeText = "Buscando raid"
	else
		if not anyMovement() then Fly.setActive(false) end
		noticeText = nil
		setBottomNotice(false)
	end
end)
Toggles.AutoRaid = raidToggle

createToggleCard(RaidPage, "ESP de islas", "Muestra el nombre de cada isla y su distancia en tiempo real.", function(on)
	State.ESP = on
	if on then
		setESP(false)
		noticeText = "Buscando islas para el ESP"
		task.spawn(function()
			for _ = 1, 25 do
				if not State.ESP then return end
				scanIslands()
				if #Scan.islands > 0 then break end
				task.wait(0.6)
			end
			if State.ESP then setESP(true) end
		end)
	else
		setESP(false)
		setBottomNotice(false)
	end
end)

--// ---------- pestaña Teleport ----------
local TeleportPage = UI.CreateTab("Teleport")
createSectionHeader(TeleportPage, "SELECCIÓN DE DESTINO")

local IslandDropdown = createDropdown(TeleportPage, "Seleccionar isla...", 164)

refreshDropdown = function()
	local list = {}
	for _, isl in ipairs(Scan.islands) do
		table.insert(list, {
			Text = isl.Display,
			OnPick = function()
				selectedIsland = isl
				if TP.Active then startTeleport(isl) end
			end,
		})
	end
	IslandDropdown.SetOptions(list)
end

local teleportToggle
teleportToggle = createToggleCard(TeleportPage, "Activar teleport", "Vuela a la isla elegida, aterriza y bloquea al personaje.", function(on)
	if on then
		if not selectedIsland or not selectedIsland.Object.Parent then
			setBottomNotice(true, "Elige una isla primero")
			teleportToggle.Set(false, true)
			return
		end
		if not startTeleport(selectedIsland) then
			setBottomNotice(true, "No se pudo calcular el aterrizaje")
			teleportToggle.Set(false, true)
			return
		end
		turnOffOthers("Teleport")
	else
		stopTeleport()
		setBottomNotice(false)
	end
end)
Toggles.Teleport = teleportToggle

--// ---------- pestaña Ajustes ----------
local SettingsPage = UI.CreateTab("Ajustes")
createSectionHeader(SettingsPage, "CÁMARA")

local cameraToggle = createToggleCard(SettingsPage, "Lock de cámara", "La cámara sigue al objetivo automáticamente. Apágalo si prefieres moverla tú.", function(on)
	State.CameraLock = on
end)
cameraToggle.Set(true, true)
Toggles.CameraLock = cameraToggle

createSectionHeader(SettingsPage, "TAMAÑO DE LA INTERFAZ")

do
	layoutOrder += 1
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 86)
	card.BackgroundColor3 = CONFIG.CardBg
	card.BackgroundTransparency = 0.22
	card.BorderSizePixel = 0
	card.LayoutOrder = layoutOrder
	card.ZIndex = 7
	card.Parent = SettingsPage
	addCorner(card, 10)
	addStroke(card, Color3.fromRGB(90, 120, 180), 1.1, 0.55)

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -24, 0, 22)
	t.Position = UDim2.fromOffset(12, 8)
	t.BackgroundTransparency = 1
	t.Text = "Tamaño de la interfaz"
	t.TextColor3 = CONFIG.TextWhite
	t.Font = Enum.Font.GothamBold
	t.TextSize = 13
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.ZIndex = 8
	t.Parent = card

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -24, 0, 34)
	row.Position = UDim2.fromOffset(12, 40)
	row.BackgroundTransparency = 1
	row.ZIndex = 8
	row.Parent = card

	local rLay = Instance.new("UIListLayout")
	rLay.FillDirection = Enum.FillDirection.Horizontal
	rLay.HorizontalAlignment = Enum.HorizontalAlignment.Center
	rLay.Padding = UDim.new(0, 8)
	rLay.Parent = row

	local buttons = {}
	local function applySize(key)
		tween(UI.MainUIScale, 0.20, { Scale = CONFIG.SizeScales[key] or 1.0 })
		for k, data in pairs(buttons) do
			local active = (k == key)
			tween(data.Btn, 0.15, { BackgroundColor3 = active and Color3.fromRGB(32, 62, 110) or Color3.fromRGB(22, 28, 46) })
			data.Stroke.Color = active and CONFIG.AccentCyan or Color3.fromRGB(80, 100, 145)
			data.Stroke.Transparency = active and 0.05 or 0.65
			data.Btn.TextColor3 = active and CONFIG.TextWhite or CONFIG.TextMuted
		end
	end

	for _, opt in ipairs({
		{ Key = "Pequeno", Text = "Pequeño" },
		{ Key = "Mediano", Text = "Mediano" },
		{ Key = "Grande", Text = "Grande" },
	}) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0.333, -6, 1, 0)
		b.BackgroundColor3 = Color3.fromRGB(22, 28, 46)
		b.Text = opt.Text
		b.TextColor3 = CONFIG.TextMuted
		b.Font = Enum.Font.GothamBold
		b.TextSize = 12
		b.ZIndex = 9
		b.Parent = row
		addCorner(b, 8)
		local st = addStroke(b, Color3.fromRGB(80, 100, 145), 1.2, 0.65)
		buttons[opt.Key] = { Btn = b, Stroke = st }
		track(b.MouseButton1Click:Connect(function() applySize(opt.Key) end))
	end
	applySize("Mediano")
end
--// ============================================================
--// KAB HUB v4.5 — EDICIÓN BLOX FRUITS — PARTE 5/5
--// Confirmación · burbuja · arrastre · minimizar · destruir · arranque
--// ============================================================

do
	local dimmer = Instance.new("Frame")
	dimmer.Size = UDim2.fromScale(1, 1)
	dimmer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	dimmer.BackgroundTransparency = 0.32
	dimmer.BorderSizePixel = 0
	dimmer.Visible = false
	dimmer.Active = true
	dimmer.ZIndex = 20
	dimmer.Parent = UI.MainFrame
	UI.ConfirmDimmer = dimmer

	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(315, 145)
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.BackgroundColor3 = Color3.fromRGB(15, 20, 34)
	box.BackgroundTransparency = 0.04
	box.BorderSizePixel = 0
	box.ZIndex = 21
	box.Parent = dimmer
	addCorner(box, 12)
	attachLED(addStroke(box, Color3.fromRGB(255, 255, 255), 1.8, 0.1), 45)

	local msg = Instance.new("TextLabel")
	msg.Size = UDim2.new(1, -28, 0, 56)
	msg.Position = UDim2.fromOffset(14, 16)
	msg.BackgroundTransparency = 1
	msg.Text = "¿Deseas eliminar el script de la pantalla?"
	msg.TextColor3 = CONFIG.TextWhite
	msg.Font = Enum.Font.GothamSemibold
	msg.TextSize = 15
	msg.TextWrapped = true
	msg.ZIndex = 22
	msg.Parent = box

	local okBtn = Instance.new("TextButton")
	okBtn.Size = UDim2.new(0.5, -20, 0, 38)
	okBtn.Position = UDim2.new(0, 14, 1, -52)
	okBtn.BackgroundColor3 = CONFIG.DangerRed
	okBtn.Text = "Confirmar"
	okBtn.TextColor3 = CONFIG.TextWhite
	okBtn.Font = Enum.Font.GothamBold
	okBtn.TextSize = 14
	okBtn.ZIndex = 22
	okBtn.Parent = box
	UI.ConfirmBtn = okBtn
	addCorner(okBtn, 8)

	local noBtn = Instance.new("TextButton")
	noBtn.Size = UDim2.new(0.5, -20, 0, 38)
	noBtn.Position = UDim2.new(0.5, 6, 1, -52)
	noBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 78)
	noBtn.Text = "Cancelar"
	noBtn.TextColor3 = CONFIG.TextWhite
	noBtn.Font = Enum.Font.GothamBold
	noBtn.TextSize = 14
	noBtn.ZIndex = 22
	noBtn.Parent = box
	UI.CancelBtn = noBtn
	addCorner(noBtn, 8)

	local bubble = Instance.new("TextButton")
	bubble.Size = UDim2.fromOffset(CONFIG.BubbleSize, CONFIG.BubbleSize)
	bubble.AnchorPoint = Vector2.new(0.5, 0.5)
	bubble.Position = UDim2.new(0.08, 0, 0.35, 0)
	bubble.BackgroundColor3 = CONFIG.DarkSea
	bubble.Text = "HUB"
	bubble.TextColor3 = Color3.fromRGB(255, 255, 255)
	bubble.Font = Enum.Font.GothamBlack
	bubble.TextSize = 14
	bubble.AutoButtonColor = false
	bubble.Visible = false
	bubble.ZIndex = 30
	bubble.Parent = UI.ScreenGui
	UI.HubBubble = bubble
	addCorner(bubble, math.floor(CONFIG.BubbleSize / 2))
	attachLED(addStroke(bubble, Color3.fromRGB(255, 255, 255), 2.5, 0), 90)
end

local ledAngle = 0
track(RunService.Heartbeat:Connect(function(dt)
	if #LEDGradients == 0 then return end
	ledAngle = (ledAngle + dt * 95) % 360
	for i, grad in ipairs(LEDGradients) do
		if grad and grad.Parent then grad.Rotation = (ledAngle + (i * 25)) % 360 end
	end
end))

local function makeDraggable(handle, target, onTap)
	local dragging, moved, activeInput = false, false, nil
	local startPos, startPx = nil, nil

	local function viewport()
		local cam = Workspace.CurrentCamera
		return cam and cam.ViewportSize or Vector2.new(1280, 720)
	end

	track(handle.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		dragging, moved, activeInput, startPos = true, false, input, input.Position
		local vp = viewport()
		local p = target.Position
		startPx = Vector2.new(p.X.Scale * vp.X + p.X.Offset, p.Y.Scale * vp.Y + p.Y.Offset)
	end))

	track(UserInputService.InputChanged:Connect(function(input)
		if not dragging or not target.Parent then return end
		if input ~= activeInput and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

		local delta = input.Position - startPos
		if delta.Magnitude > 8 then moved = true end
		if not moved then return end

		local vp = viewport()
		local hw, hh = target.AbsoluteSize.X * 0.5, target.AbsoluteSize.Y * 0.5
		target.Position = UDim2.fromOffset(
			math.clamp(startPx.X + delta.X, hw + 6, vp.X - hw - 6),
			math.clamp(startPx.Y + delta.Y, hh + 6, vp.Y - hh - 40)
		)
	end))

	track(UserInputService.InputEnded:Connect(function(input)
		if not dragging or input ~= activeInput then return end
		dragging, activeInput, startPx = false, nil, nil
		if not moved and onTap then onTap() end
	end))
end
local function minimizeUI()
	if Hub.Busy or Hub.Minimized then return end
	Hub.Busy = true
	UI.ConfirmDimmer.Visible = false
	local t = tween(UI.MainFrame, 0.18, { Size = UDim2.fromOffset(0, 0) })
	t.Completed:Wait()
	UI.MainFrame.Visible = false
	Hub.Minimized = true
	UI.HubBubble.Size = UDim2.fromOffset(0, 0)
	UI.HubBubble.Visible = true
	tween(UI.HubBubble, 0.18, { Size = UDim2.fromOffset(CONFIG.BubbleSize, CONFIG.BubbleSize) })
	Hub.Busy = false
end

local function restoreUI()
	if Hub.Busy or not Hub.Minimized then return end
	Hub.Busy = true
	local t = tween(UI.HubBubble, 0.14, { Size = UDim2.fromOffset(0, 0) })
	t.Completed:Wait()
	UI.HubBubble.Visible = false
	Hub.Minimized = false
	UI.MainFrame.Size = UDim2.fromOffset(0, 0)
	UI.MainFrame.Visible = true
	tween(UI.MainFrame, 0.20, { Size = UI.BASE_SIZE })
	Hub.Busy = false
end

local function destroyUI()
	Hub.Running = false
	stopClicker()
	State.AutoFarm, State.AutoChest, State.Boss, State.Raid, State.ESP = false, false, false, false, false
	State.Weapon, State.Tool = nil, nil
	TP.Active, TP.Phase = false, "idle"
	selectedIsland = nil
	Chest.Current, Chest.Until = nil, 0
	Combat.Aim, Combat.Equipped, Combat.Screen = nil, nil, nil
	Combat.OnScreen = false
	setESP(false)
	Fly.unlock()
	Fly.target = nil
	Fly.setActive(false)
	pcall(function() RunService:UnbindFromRenderStep("KAB_Aim") end)
	clearAll(Connections)
	table.clear(LEDGradients)
	UI.ScreenGui:Destroy()
	if getgenv().KAB_Destroy == destroyUI then
		getgenv().KAB_Destroy = nil
	end
end

getgenv().KAB_Destroy = destroyUI

makeDraggable(UI.TopBar, UI.MainFrame, nil)
makeDraggable(UI.HubBubble, UI.HubBubble, restoreUI)

track(UI.MinimizeBtn.MouseButton1Click:Connect(minimizeUI))
track(UI.CloseBtn.MouseButton1Click:Connect(function()
	if Hub.Busy then return end
	UI.ConfirmDimmer.Visible = true
end))
track(UI.CancelBtn.MouseButton1Click:Connect(function()
	UI.ConfirmDimmer.Visible = false
end))
track(UI.ConfirmBtn.MouseButton1Click:Connect(destroyUI))

track(LocalPlayer.CharacterAdded:Connect(function()
	Fly.active, Fly.locked, Fly.target, Fly.holdPosition = false, false, nil, nil
	Fly.smooth = nil
	Fly.facing = Vector3.new(0, 0, -1)
	Fly.speed = 0
	Fly.aura = nil
	Fly.savedCollide = nil
	Chest.Current, Chest.Until = nil, 0
	TP.Phase = "idle"
	TP.Active = false
	Combat.Equipped, Combat.Aim, Combat.Screen = nil, nil, nil
	Combat.OnScreen = false
	local _, _, hum = getChar()
	if hum then
		hum.PlatformStand = false
		hum.WalkSpeed = Fly.savedWalk or 16
		hum.AutoRotate = true
	end
	task.delay(1.5, function()
		if not Hub.Running then return end
		refreshWeaponList()
		local picked = autoPickWeapon()
		if picked then WeaponDropdown.SetText(picked.Name) end
	end)
end))

selectTab("Farmeo")
local okLoad, loadErr = pcall(scanAll)
if not okLoad then warn("[KAB] escaneo inicial: " .. tostring(loadErr)) end
refreshDropdown()
setBottomNotice(true, "KAB HUB listo · elige arma y opción")
print("[KAB] interfaz lista")
startMainLoop()
