--// ============================================================
--// KAB HUB v3.1 — BLOX FRUITS EDITION — PARTE 1/5
--// Config · helpers de UI · utilidades · nivel del jugador
--// ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = workspace

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local CONFIG = {
	HubTitle = "KAB HUB",
	BackgroundImage = "rbxassetid://13922481082",
	ImageTransparency = 0.22,
	OverlayTransparency = 0.48,
	BubbleSize = 54,
	SizeScales = { Pequeno = 0.84, Mediano = 1.00, Grande = 1.16 },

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

	-- VUELO
	FlyResponsiveness = 7,
	MaxFlySpeed = 480,
	HoverHeight = 5.5,
	GroundRayLength = 1400,
	LandOffset = 3.2,

	-- COMBATE
	AttackInterval = 0.28,
	SkillInterval = 1.05,
	UseTools = true,
	UseSkills = true,
	SkillKeys = { "Z", "X", "C", "V" },
	UseAttackRemote = false,
	AttackRemoteName = "Attack",
	LevelTolerance = 0,

	-- ESCANEO
	ScanInterval = 0.6,
	PromptCooldown = 3.5,
	QuestInterval = 10,
	FishCastInterval = 1.6,
	QuestDistance = 20,

	-- RUTAS BLOX FRUITS
	EnemiesFolder = "Enemies",
	ChestsFolder = "Chests",
	MapFolders = { "Map", "Islands", "Island", "World" },

	-- PALABRAS CLAVE
	LevelKeys = { "Level", "Nivel", "Lv", "Lvl" },
	QuestKeywords = { "quest", "mision", "misión", "aceptar", "hablar", "talk", "accept" },
	AcceptKeywords = { "accept", "aceptar", "take", "tomar", "start", "comenzar" },
	ChestKeywords = { "chest", "cofre", "caja" },
	RaidKeywords = { "raid", "portal", "dungeon", "mazmorra" },
	IslandKeywords = { "island", "isla" },
	WaterKeywords = { "water", "agua", "ocean", "sea", "mar" },
	FishToolKeywords = { "rod", "caña", "cana", "pesc", "fish" },
}

local GUI_NAME = "KAB_HUB_StudioGui"
local existing = PlayerGui:FindFirstChild(GUI_NAME)
if existing then existing:Destroy() end

local Connections, LEDGradients = {}, {}
local function track(c) table.insert(Connections, c) return c end
local function clearAll(t)
	for _, v in ipairs(t) do
		if typeof(v) == "RBXScriptConnection" and v.Connected then v:Disconnect() end
	end
	table.clear(t)
end

local State = { AutoFarm = false, AutoChest = false, AutoFish = false, Raid = false, ESP = false }
local Scan = { enemies = {}, givers = {}, chests = {}, portals = {}, islands = {}, water = {} }
local Hub = { Running = true, Busy = false, Minimized = false }

--// ---------- helpers de UI (usados también por el ESP) ----------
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

--// ---------- utilidades generales ----------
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
	return n and tonumber(n) or nil
end

-- Nivel del jugador: Data.Level (BF) -> leaderstats -> atributo
local function getPlayerLevel()
	local data = LocalPlayer:FindFirstChild("Data")
	local lv = firstNumberValue(data, CONFIG.LevelKeys)
	if lv then return lv end

	local ls = LocalPlayer:FindFirstChild("leaderstats")
	lv = firstNumberValue(ls, CONFIG.LevelKeys)
	if lv then return lv end

	local attr = LocalPlayer:GetAttribute("Level")
	if typeof(attr) == "number" then return attr end
	return nil
end
--// ============================================================
--// KAB HUB v3.1 — PARTE 2/5
--// Nivel de enemigo · prompts · raycast · escaneo BF
--// ============================================================

-- Nivel del enemigo: Head.Level (BF) -> BillboardGui -> nombre -> atributo
local levelCache = setmetatable({}, { __mode = "k" })
local function getEnemyLevel(model)
	local cached = levelCache[model]
	if cached ~= nil then return cached or nil end

	local lvl
	local head = model:FindFirstChild("Head")
	local named = head and head:FindFirstChild("Level")
	if named and named:IsA("TextLabel") then
		lvl = parseLevelText(named.Text)
	end

	if not lvl then
		for _, d in ipairs((head or model):GetDescendants()) do
			if d:IsA("TextLabel") then
				lvl = parseLevelText(d.Text)
				if lvl then break end
			end
		end
	end

	if not lvl then lvl = parseLevelText(model.Name) end
	if not lvl then
		local attr = model:GetAttribute("Level")
		if typeof(attr) == "number" then lvl = attr end
	end

	levelCache[model] = lvl or false
	return lvl
end

local promptCache = setmetatable({}, { __mode = "k" })
local function getPrompt(model)
	local cached = promptCache[model]
	if cached ~= nil then return cached or nil end
	local found
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("ProximityPrompt") then found = d break end
	end
	promptCache[model] = found or false
	return found
end

local function getClickDetector(model)
	return model:FindFirstChildWhichIsA("ClickDetector", true)
end

local function firePrompt(prompt)
	if not prompt or not prompt.Parent then return end
	if type(fireproximityprompt) == "function" then
		pcall(fireproximityprompt, prompt)
		return
	end
	pcall(function()
		prompt:InputHoldBegin()
		task.delay((prompt.HoldDuration or 0) + 0.05, function()
			pcall(function() prompt:InputHoldEnd() end)
		end)
	end)
end

local function fireClick(cd)
	if not cd or not cd.Parent then return end
	if type(fireclickdetector) == "function" then
		pcall(fireclickdetector, cd)
		return
	end
	pcall(function() cd:FireClick() end)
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

local function groundAt(pos)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local char = LocalPlayer.Character
	params.FilterDescendantsInstances = char and { char } or {}
	local origin = pos + Vector3.new(0, CONFIG.GroundRayLength, 0)
	local hit = Workspace:Raycast(origin, Vector3.new(0, -CONFIG.GroundRayLength * 2, 0), params)
	if hit then return hit.Position end
	return pos
end

--// ---------- escaneo (rutas reales de Blox Fruits) ----------
local function scanEnemies()
	local list, givers = {}, {}

	local enemiesFolder = Workspace:FindFirstChild(CONFIG.EnemiesFolder)
	if enemiesFolder then
		for _, model in ipairs(enemiesFolder:GetChildren()) do
			local hum = model:FindFirstChildOfClass("Humanoid")
			local root = getRoot(model)
			if hum and root and hum.Health > 0 then
				table.insert(list, { Model = model, Root = root, Level = getEnemyLevel(model) })
			end
		end
	else
		for _, model in ipairs(Workspace:GetChildren()) do
			if model:IsA("Model") and not isPlayerModel(model) then
				local hum = model:FindFirstChildOfClass("Humanoid")
				local root = getRoot(model)
				if hum and root and hum.Health > 0 then
					table.insert(list, { Model = model, Root = root, Level = getEnemyLevel(model) })
				end
			end
		end
	end

	-- NPCs de misión: fuera de Enemies, con nivel y con prompt/click
	local sources = {}
	for _, folderName in ipairs(CONFIG.MapFolders) do
		local f = Workspace:FindFirstChild(folderName)
		if f then table.insert(sources, f) end
	end
	if #sources == 0 then table.insert(sources, Workspace) end

	for _, src in ipairs(sources) do
		for _, model in ipairs(src:GetDescendants()) do
			if model:IsA("Model") and not isPlayerModel(model) then
				if not (enemiesFolder and model:IsDescendantOf(enemiesFolder)) then
					local root = getRoot(model)
					local prompt = getPrompt(model)
					local click = getClickDetector(model)
					if root and (prompt or click) then
						local lvl = getEnemyLevel(model)
						table.insert(givers, {
							Model = model,
							Root = root,
							Level = lvl,
							Prompt = prompt,
							Click = click,
						})
					end
				end
			end
		end
	end

	Scan.enemies, Scan.givers = list, givers
end

local function scanChests()
	local list = {}
	local folder = Workspace:FindFirstChild(CONFIG.ChestsFolder)
	local pool = folder and folder:GetChildren() or Workspace:GetChildren()

	for _, obj in ipairs(pool) do
		if obj:IsA("BasePart") or obj:IsA("Model") then
			if matches(obj.Name, CONFIG.ChestKeywords) then
				local pos = obj:IsA("BasePart") and obj.Position or (getRoot(obj) and getRoot(obj).Position)
				if pos then
					table.insert(list, { Object = obj, Position = pos, Prompt = getPrompt(obj) })
				end
			end
		end
	end
	Scan.chests = list
end

local function scanIslands()
	local list, folders = {}, {}
	for _, folderName in ipairs(CONFIG.MapFolders) do
		local f = Workspace:FindFirstChild(folderName)
		if f then table.insert(folders, f) end
	end

	local function addIsland(obj)
		if not (obj:IsA("BasePart") or obj:IsA("Model")) then return end
		local pos
		if obj:IsA("BasePart") then
			pos = obj.Position
		else
			local primary = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
			pos = primary and primary.Position
		end
		if pos then table.insert(list, { Name = obj.Name, Position = pos, Object = obj }) end
	end

	for _, folder in ipairs(folders) do
		for _, obj in ipairs(folder:GetChildren()) do addIsland(obj) end
	end

	if #list == 0 then
		for _, obj in ipairs(Workspace:GetChildren()) do
			if matches(obj.Name, CONFIG.IslandKeywords) then addIsland(obj) end
		end
	end
	Scan.islands = list
end

local function scanWater()
	local list = {}
	for _, obj in ipairs(Workspace:GetChildren()) do
		if obj:IsA("BasePart") and matches(obj.Name, CONFIG.WaterKeywords) then
			table.insert(list, { Position = obj.Position })
		end
	end
	Scan.water = list
end

function scanAll()
	scanEnemies()
	scanChests()
	scanIslands()
	scanWater()
end
--// ============================================================
--// KAB HUB v3.1 — PARTE 3/5
--// Motor de vuelo · armas · skills · misión · farmeo
--// ============================================================

local Fly = {
	active = false,
	locked = false,
	target = nil,
	holdPosition = nil,
	facing = Vector3.new(0, 0, -1),
	savedWalk = nil,
}

function Fly.setActive(on)
	if on == Fly.active then return end
	Fly.active = on
	local _, _, hum = getChar()
	if hum then
		if on then
			Fly.savedWalk = Fly.savedWalk or hum.WalkSpeed
			hum.PlatformStand = true
		else
			hum.PlatformStand = false
		end
	end
	if not on then
		Fly.target = nil
		Fly.locked = false
		Fly.holdPosition = nil
	end
end

function Fly.lockAt(pos)
	Fly.locked = true
	Fly.holdPosition = pos
	local _, _, hum = getChar()
	if hum then
		Fly.savedWalk = Fly.savedWalk or hum.WalkSpeed
		hum.WalkSpeed = 0
		hum.AutoRotate = false
		hum.PlatformStand = false
	end
end

function Fly.unlock()
	Fly.locked = false
	Fly.holdPosition = nil
	local _, _, hum = getChar()
	if hum then
		hum.WalkSpeed = Fly.savedWalk or 16
		hum.AutoRotate = true
	end
end

local function stepTowards(current, target, dt)
	local delta = target - current
	local dist = delta.Magnitude
	if dist < 0.08 then return current end
	local dir = delta / dist
	local speed = math.min(dist * CONFIG.FlyResponsiveness, CONFIG.MaxFlySpeed)
	return current + dir * math.min(speed * dt, dist)
end

track(RunService.RenderStepped:Connect(function(dt)
	if not Fly.active then return end
	local _, root = getChar()
	if not root then return end

	if Fly.locked then
		local p = Fly.holdPosition or root.Position
		root.CFrame = CFrame.new(p, p + Fly.facing)
		root.AssemblyLinearVelocity = Vector3.zero
		return
	end

	local target = Fly.target
	if not target then return end

	local current = stepTowards(root.Position, target, dt)
	local flat = Vector3.new(target.X - current.X, 0, target.Z - current.Z)
	if flat.Magnitude > 0.6 then Fly.facing = flat.Unit end
	root.CFrame = CFrame.new(current, current + Fly.facing)
	root.AssemblyLinearVelocity = Vector3.zero
end))

--// ---------- armas y skills ----------
local attackIndex, skillIndex = 0, 0
local lastAttack, lastSkill, lastQuest, lastCast = 0, 0, 0, 0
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

local function equipTool(tool)
	local char = LocalPlayer.Character
	if not char or not tool or not tool.Parent then return false end
	if tool.Parent ~= char then pcall(function() tool.Parent = char end) end
	return tool.Parent == char
end

local function attack(target)
	local char = LocalPlayer.Character
	if not char then return end

	if CONFIG.UseAttackRemote then
		local rem = ReplicatedStorage:FindFirstChild(CONFIG.AttackRemoteName, true)
		if rem and rem:IsA("RemoteEvent") then
			pcall(function() rem:FireServer(target.Model) end)
		end
	end

	if not CONFIG.UseTools then return end
	local weapons = getWeapons()
	if #weapons == 0 then return end

	attackIndex = (attackIndex % #weapons) + 1
	local tool = weapons[attackIndex]
	if equipTool(tool) then
		task.delay(0.05, function()
			pcall(function() tool:Activate() end)
		end)
	end
end

local function useSkill()
	if not CONFIG.UseSkills then return end
	local char = LocalPlayer.Character
	if not char then return end
	local equipped = char:FindFirstChildWhichIsA("Tool")
	if not equipped then return end

	skillIndex = (skillIndex % #CONFIG.SkillKeys) + 1
	local key = CONFIG.SkillKeys[skillIndex]
	pcall(function()
		VirtualInputManager:SendKeyEvent(true, key, false, game)
	end)
	task.delay(0.07, function()
		pcall(function()
			VirtualInputManager:SendKeyEvent(false, key, false, game)
		end)
	end)
end

local function hasFishTool()
	local char = LocalPlayer.Character
	local bag = {}
	if char then for _, t in ipairs(char:GetChildren()) do if t:IsA("Tool") then table.insert(bag, t) end end end
	local bp = LocalPlayer:FindFirstChild("Backpack")
	if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then table.insert(bag, t) end end end
	for _, t in ipairs(bag) do
		if matches(t.Name, CONFIG.FishToolKeywords) then return t end
	end
	return nil
end

--// ---------- misión (Blox Fruits) ----------
local function invokeStartQuest(name, level)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local comm = remotes and remotes:FindFirstChild("CommF_")
	if not comm then return false end
	local ok = pcall(function()
		comm:InvokeServer("StartQuest", name, level)
	end)
	return ok
end

local function clickAcceptButton()
	local found = false
	for _, obj in ipairs(PlayerGui:GetDescendants()) do
		if obj:IsA("TextButton") and obj.Visible and matches(obj.Text, CONFIG.AcceptKeywords) then
			pcall(function() obj:Activate() end)
			local pos = obj.AbsolutePosition + (obj.AbsoluteSize * 0.5)
			pcall(function()
				VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
				task.wait(0.04)
				VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
			end)
			found = true
			break
		end
	end
	return found
end

local function takeQuest(giver)
	local name = giver.Model.Name
	local lvl = giver.Level or getPlayerLevel() or 1
	invokeStartQuest(name, lvl)
	if giver.Prompt then firePrompt(giver.Prompt) end
	if giver.Click then fireClick(giver.Click) end
	task.delay(0.8, clickAcceptButton)
end

local function bestEnemy(pos, level)
	local function inRange(n, tol)
		return n.Level ~= nil and level ~= nil and math.abs(n.Level - level) <= tol
	end
	local e = nearest(Scan.enemies, pos, function(n) return n.Root.Position end, function(n) return inRange(n, CONFIG.LevelTolerance) end)
	if e then return e end
	for tol = 1, 8 do
		e = nearest(Scan.enemies, pos, function(n) return n.Root.Position end, function(n) return inRange(n, tol) end)
		if e then return e end
	end
	return nearest(Scan.enemies, pos, function(n) return n.Root.Position end)
end

local function farmTick(now)
	local _, root = getChar()
	if not root then return end
	Fly.setActive(true)

	if now - lastQuest > CONFIG.QuestInterval then
		lastQuest = now
		local giver = nearest(Scan.givers, root.Position, function(g) return g.Root.Position end)
		if giver then
			Fly.target = giver.Root.Position + Vector3.new(0, CONFIG.HoverHeight, 0)
			noticeText = "Misión: " .. giver.Model.Name
			if (giver.Root.Position - root.Position).Magnitude > CONFIG.QuestDistance then
				return
			end
			takeQuest(giver)
		end
	end

	local level = getPlayerLevel()
	local enemy = bestEnemy(root.Position, level)
	if not enemy then
		Fly.target = root.Position
		noticeText = level and ("Sin enemigos nivel " .. level) or "Leyendo nivel..."
		return
	end

	local head = enemy.Root.Position
	local hover = head + Vector3.new(0, (enemy.Root.Size.Y * 0.5) + CONFIG.HoverHeight, 0)
	Fly.target = hover
	noticeText = string.format("%s%s · %.0f m", enemy.Model.Name, enemy.Level and (" [Lv " .. enemy.Level .. "]") or "", (head - root.Position).Magnitude)

	local close = (hover - root.Position).Magnitude < 30
	if close then
		if now - lastAttack > CONFIG.AttackInterval then
			lastAttack = now
			attack(enemy)
		end
		if now - lastSkill > CONFIG.SkillInterval then
			lastSkill = now
			useSkill()
		end
	end
end

local chestFired = {}
local function chestTick(now)
	local _, root = getChar()
	if not root then return end
	Fly.setActive(true)

	local chest = nearest(Scan.chests, root.Position, function(c) return c.Position end, function(c)
		return (now - (chestFired[c.Object] or 0)) > CONFIG.PromptCooldown
	end)

	if chest then
		Fly.target = chest.Position + Vector3.new(0, CONFIG.HoverHeight, 0)
		noticeText = "Cofre · " .. math.floor((chest.Position - root.Position).Magnitude) .. " m"
		if (chest.Position - root.Position).Magnitude < 12 then
			chestFired[chest.Object] = now
			if chest.Prompt then firePrompt(chest.Prompt) end
			local cd = chest.Object:FindFirstChildWhichIsA("ClickDetector", true)
			if cd then fireClick(cd) end
		end
		return
	end

	noticeText = "Patrullando el mapa"
	if not Fly.target or (Fly.target - root.Position).Magnitude < 30 then
		local center = Vector3.zero
		if #Scan.islands > 0 then
			center = Vector3.zero
			for _, i in ipairs(Scan.islands) do center += i.Position end
			center = center / #Scan.islands
		end
		local dir = Vector3.new(math.random() * 2 - 1, 0, math.random() * 2 - 1)
		if dir.Magnitude < 0.1 then dir = Vector3.new(1, 0, 0) end
		Fly.target = center + dir.Unit * math.random(150, 1600) + Vector3.new(0, CONFIG.HoverHeight + 25, 0)
	end
end
--// ============================================================
--// KAB HUB v3.1 — PARTE 4/5
--// Raid · pesca · ESP · teleport · bucle · UI base
--// ============================================================

local function raidTick(now)
	local _, root = getChar()
	if not root then return end
	Fly.setActive(true)
	local portal = nearest(Scan.portals, root.Position, function(p) return p.Root.Position end)
	if not portal then
		noticeText = "Sin portal de raid"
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

local function fishTick(now)
	local _, root = getChar()
	if not root then return end
	Fly.setActive(true)

	local spot = nearest(Scan.water, root.Position, function(w) return w.Position end)
	if not spot then
		noticeText = "Sin agua detectada"
		return
	end
	Fly.target = spot.Position + Vector3.new(0, CONFIG.HoverHeight + 5, 0)

	local rod = hasFishTool()
	if not rod then
		noticeText = "Equípate la caña de pescar"
		return
	end
	noticeText = "Pescando"
	if now - lastCast > CONFIG.FishCastInterval then
		lastCast = now
		if equipTool(rod) then
			task.delay(0.08, function()
				pcall(function() rod:Activate() end)
			end)
		end
	end
end

--// ---------- ESP de islas ----------
local ESP = { folder = nil, labels = {} }

function updateESP()
	local _, root = getChar()
	if not root then return end
	for _, item in ipairs(ESP.labels) do
		if item.Label and item.Label.Parent and item.Part and item.Part.Parent then
			item.Label.Text = string.format("%s\n%.0f m", item.Name, (item.Position - root.Position).Magnitude)
		end
	end
end

function setESP(on)
	if ESP.folder then ESP.folder:Destroy() end
	ESP.folder, ESP.labels = nil, {}
	if not on then return end

	ESP.folder = Instance.new("Folder")
	ESP.folder.Name = "IslandESP"
	ESP.folder.Parent = ScreenGui

	for _, isl in ipairs(Scan.islands) do
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(185, 44)
		bb.AlwaysOnTop = true
		bb.MaxDistance = 100000
		bb.Parent = ESP.folder

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
		lbl.BackgroundTransparency = 0.35
		lbl.Text = isl.Name .. "\n0 m"
		lbl.TextColor3 = CONFIG.AccentCyan
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.Parent = bb
		addCorner(lbl, 6)
		addStroke(lbl, CONFIG.AccentGold, 1, 0.25)

		table.insert(ESP.labels, { Label = lbl, Name = isl.Name, Part = isl.Object, Position = isl.Position })
	end
end

--// ---------- teleport ----------
local TP = { Active = false, Phase = "idle", Name = "", Target = nil, Landing = nil }
local selectedIsland = nil

local function anyMovement()
	return State.AutoFarm or State.AutoChest or State.AutoFish or State.Raid or TP.Active
end

local function teleportTick()
	local _, root = getChar()
	if not root then return end

	if TP.Phase == "travel" then
		Fly.setActive(true)
		Fly.target = TP.Target
		noticeText = "Volando a " .. TP.Name
		if (TP.Target - root.Position).Magnitude < 18 then
			TP.Phase = "descend"
			Fly.target = TP.Landing + Vector3.new(0, CONFIG.LandOffset, 0)
		end
	elseif TP.Phase == "descend" then
		Fly.target = TP.Landing + Vector3.new(0, CONFIG.LandOffset, 0)
		if (Fly.target - root.Position).Magnitude < 7 then
			TP.Phase = "locked"
			Fly.lockAt(TP.Landing + Vector3.new(0, CONFIG.LandOffset, 0))
			noticeText = "Aterrizado en " .. TP.Name
		end
	elseif TP.Phase == "locked" then
		noticeText = "Bloqueado en " .. TP.Name
	end
end

function startTeleport(island)
	if not island then return false end
	local landing = groundAt(island.Position)
	TP.Active, TP.Phase, TP.Name, TP.Landing = true, "travel", island.Name, landing
	TP.Target = landing + Vector3.new(0, CONFIG.HoverHeight + 70, 0)
	Fly.setActive(true)
	return true
end

function stopTeleport()
	TP.Active, TP.Phase = false, "idle"
	Fly.unlock()
	if not anyMovement() then Fly.setActive(false) end
end

--// ---------- bucle principal ----------
local lastScan = 0
function startMainLoop()
	task.spawn(function()
		while Hub.Running do
			task.wait(0.2)
			local now = os.clock()

			if now - lastScan > CONFIG.ScanInterval then
				lastScan = now
				scanAll()
			end

			if State.ESP then updateESP() end

			if TP.Active then
				teleportTick()
			elseif State.AutoFarm then
				farmTick(now)
			elseif State.AutoChest then
				chestTick(now)
			elseif State.Raid then
				raidTick(now)
			elseif State.AutoFish then
				fishTick(now)
			elseif Fly.active and not Fly.locked then
				Fly.setActive(false)
			end

			if noticeText then
				setBottomNotice(true, noticeText)
				noticeText = nil
			end
		end
	end)
end

--// ---------- base de la interfaz ----------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local BASE_SIZE = UDim2.fromOffset(520, 340)

local MainFrame = Instance.new("Frame")
MainFrame.Size = BASE_SIZE
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.fromScale(0.5, 0.5)
MainFrame.BackgroundColor3 = CONFIG.DarkSea
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
addCorner(MainFrame, 14)
attachLED(addStroke(MainFrame, Color3.fromRGB(255, 255, 255), 2.8, 0), 0)

local MainUIScale = Instance.new("UIScale")
MainUIScale.Scale = CONFIG.SizeScales.Mediano
MainUIScale.Parent = MainFrame

local BgImage = Instance.new("ImageLabel")
BgImage.Size = UDim2.fromScale(1, 1)
BgImage.BackgroundTransparency = 1
BgImage.Image = CONFIG.BackgroundImage
BgImage.ImageTransparency = CONFIG.ImageTransparency
BgImage.ScaleType = Enum.ScaleType.Crop
BgImage.ZIndex = 1
BgImage.Parent = MainFrame

local BgOverlay = Instance.new("Frame")
BgOverlay.Size = UDim2.fromScale(1, 1)
BgOverlay.BackgroundColor3 = CONFIG.DarkSea
BgOverlay.BackgroundTransparency = CONFIG.OverlayTransparency
BgOverlay.BorderSizePixel = 0
BgOverlay.ZIndex = 2
BgOverlay.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BackgroundColor3 = Color3.fromRGB(9, 13, 24)
TopBar.BackgroundTransparency = 0.22
TopBar.BorderSizePixel = 0
TopBar.ZIndex = 5
TopBar.Parent = MainFrame

local TopDivider = Instance.new("Frame")
TopDivider.Size = UDim2.new(1, 0, 0, 2)
TopDivider.Position = UDim2.new(0, 0, 1, -2)
TopDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TopDivider.BackgroundTransparency = 0.25
TopDivider.BorderSizePixel = 0
TopDivider.ZIndex = 5
TopDivider.Parent = TopBar
attachLED(TopDivider, 0)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -110, 1, 0)
TitleLabel.Position = UDim2.fromOffset(16, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = CONFIG.HubTitle
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBlack
TitleLabel.TextSize = 18
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 6
TitleLabel.Parent = TopBar
attachLED(TitleLabel, 20)

local ControlsHolder = Instance.new("Frame")
ControlsHolder.Size = UDim2.fromOffset(74, 30)
ControlsHolder.AnchorPoint = Vector2.new(1, 0.5)
ControlsHolder.Position = UDim2.new(1, -10, 0.5, 0)
ControlsHolder.BackgroundTransparency = 1
ControlsHolder.ZIndex = 6
ControlsHolder.Parent = TopBar

local ControlsLayout = Instance.new("UIListLayout")
ControlsLayout.FillDirection = Enum.FillDirection.Horizontal
ControlsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
ControlsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
ControlsLayout.Padding = UDim.new(0, 8)
ControlsLayout.Parent = ControlsHolder

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.fromOffset(30, 30)
MinimizeBtn.BackgroundColor3 = CONFIG.PanelBg
MinimizeBtn.BackgroundTransparency = 0.15
MinimizeBtn.Text = "-"
MinimizeBtn.TextColor3 = CONFIG.TextWhite
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 20
MinimizeBtn.ZIndex = 7
MinimizeBtn.Parent = ControlsHolder
addCorner(MinimizeBtn, 8)
addStroke(MinimizeBtn, Color3.fromRGB(120, 145, 200), 1, 0.45)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(30, 30)
CloseBtn.BackgroundColor3 = CONFIG.DangerRed
CloseBtn.BackgroundTransparency = 0.15
CloseBtn.Text = "X"
CloseBtn.TextColor3 = CONFIG.TextWhite
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.ZIndex = 7
CloseBtn.Parent = ControlsHolder
addCorner(CloseBtn, 8)
addStroke(CloseBtn, Color3.fromRGB(255, 130, 130), 1, 0.45)

local BottomNotice = Instance.new("Frame")
BottomNotice.Size = UDim2.new(1, -24, 0, 28)
BottomNotice.AnchorPoint = Vector2.new(0.5, 1)
BottomNotice.Position = UDim2.new(0.5, 0, 1, -8)
BottomNotice.BackgroundColor3 = Color3.fromRGB(32, 22, 12)
BottomNotice.BackgroundTransparency = 0.12
BottomNotice.BorderSizePixel = 0
BottomNotice.Visible = false
BottomNotice.ZIndex = 15
BottomNotice.Parent = MainFrame
addCorner(BottomNotice, 8)
addStroke(BottomNotice, CONFIG.WarnAmber, 1.3, 0.1)

local BottomNoticeLabel = Instance.new("TextLabel")
BottomNoticeLabel.Size = UDim2.fromScale(1, 1)
BottomNoticeLabel.BackgroundTransparency = 1
BottomNoticeLabel.Text = ""
BottomNoticeLabel.TextColor3 = CONFIG.WarnAmber
BottomNoticeLabel.Font = Enum.Font.GothamBold
BottomNoticeLabel.TextSize = 12
BottomNoticeLabel.ZIndex = 16
BottomNoticeLabel.Parent = BottomNotice

function setBottomNotice(visible, text)
	if text then BottomNoticeLabel.Text = text end
	BottomNotice.Visible = visible
end
--// ============================================================
--// KAB HUB v3.1 — PARTE 5/5
--// Pestañas · toggles · modal · cierre · arranque
--// ============================================================

local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Size = UDim2.new(0, 136, 1, -60)
Sidebar.Position = UDim2.fromOffset(10, 50)
Sidebar.BackgroundColor3 = CONFIG.SidebarBg
Sidebar.BackgroundTransparency = 0.34
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 2
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
Sidebar.ZIndex = 5
Sidebar.Parent = MainFrame
addCorner(Sidebar, 10)
addStroke(Sidebar, Color3.fromRGB(90, 120, 180), 1, 0.6)

local SidebarPad = Instance.new("UIPadding")
SidebarPad.PaddingTop = UDim.new(0, 8)
SidebarPad.PaddingBottom = UDim.new(0, 8)
SidebarPad.PaddingLeft = UDim.new(0, 8)
SidebarPad.PaddingRight = UDim.new(0, 8)
SidebarPad.Parent = Sidebar

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 7)
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Parent = Sidebar

local PagesHolder = Instance.new("Frame")
PagesHolder.Size = UDim2.new(1, -164, 1, -60)
PagesHolder.Position = UDim2.fromOffset(154, 50)
PagesHolder.BackgroundColor3 = CONFIG.PanelBg
PagesHolder.BackgroundTransparency = 0.36
PagesHolder.BorderSizePixel = 0
PagesHolder.ClipsDescendants = true
PagesHolder.ZIndex = 5
PagesHolder.Parent = MainFrame
addCorner(PagesHolder, 10)
addStroke(PagesHolder, Color3.fromRGB(90, 120, 180), 1, 0.6)

local Tabs = {}
local function selectTab(name)
	for tabName, data in pairs(Tabs) do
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

local function createTab(tabName)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 36)
	btn.BackgroundColor3 = Color3.fromRGB(16, 22, 38)
	btn.BackgroundTransparency = 0.35
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 6
	btn.Parent = Sidebar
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
	page.Parent = PagesHolder

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 10)
	pad.PaddingBottom = UDim.new(0, 36)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = page

	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 8)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Parent = page

	Tabs[tabName] = { Button = btn, Stroke = stroke, Label = lbl, Page = page }
	track(btn.MouseButton1Click:Connect(function() selectTab(tabName) end))
	return page
end

local function createSectionHeader(parent, text)
	local h = Instance.new("TextLabel")
	h.Size = UDim2.new(1, 0, 0, 18)
	h.BackgroundTransparency = 1
	h.Text = text
	h.TextColor3 = CONFIG.AccentGold
	h.Font = Enum.Font.GothamBlack
	h.TextSize = 11
	h.TextXAlignment = Enum.TextXAlignment.Left
	h.ZIndex = 7
	h.Parent = parent
	return h
end

local function createToggleCard(parent, titleText, descText, onChanged)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 62)
	card.BackgroundColor3 = CONFIG.CardBg
	card.BackgroundTransparency = 0.22
	card.BorderSizePixel = 0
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

--// Pestaña 1: Farmeo
local FarmeoPage = createTab("Farmeo")
createSectionHeader(FarmeoPage, "OPCIONES DE FARMEO")

createToggleCard(FarmeoPage, "Farmeo de nivel", "Vuela, toma la misión y ataca enemigos de tu mismo nivel con M1 y skills.", function(on)
	State.AutoFarm = on
	if on then
		Fly.setActive(true)
		lastQuest = 0
		noticeText = "Farmeo activado"
	else
		if not anyMovement() then Fly.setActive(false) end
		noticeText = nil
		setBottomNotice(false)
	end
end)

createToggleCard(FarmeoPage, "Auto cofres", "Recorre todo el mapa volando y abre cofres sin límite de rango.", function(on)
	State.AutoChest = on
	if on then
		Fly.setActive(true)
		noticeText = "Buscando cofres"
	else
		if not anyMovement() then Fly.setActive(false) end
		noticeText = nil
		setBottomNotice(false)
	end
end)

--// Pestaña 2: Pescar
local PescarPage = createTab("Pescar")
createSectionHeader(PescarPage, "OPCIONES DE PESCA")

createToggleCard(PescarPage, "Auto pesca", "Vuela al agua, equipa la caña y lanza automáticamente.", function(on)
	State.AutoFish = on
	if on then
		Fly.setActive(true)
		noticeText = "Pesca activada"
	else
		if not anyMovement() then Fly.setActive(false) end
		noticeText = nil
		setBottomNotice(false)
	end
end)

--// Pestaña 3: Raids y ESP
local RaidsPage = createTab("Raids y ESP")
createSectionHeader(RaidsPage, "RAIDS Y VISUALIZACIÓN DE ISLAS")

createToggleCard(RaidsPage, "Auto raids", "Vuela al portal de raid más cercano y lo activa.", function(on)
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

createToggleCard(RaidsPage, "ESP islas", "Muestra el nombre de cada isla y su distancia en tiempo real.", function(on)
	State.ESP = on
	if on then
		scanAll()
		setESP(true)
	else
		setESP(false)
	end
end)

--// Pestaña 4: Teleport
local TeleportPage = createTab("Teleport")
createSectionHeader(TeleportPage, "SELECCIÓN DE DESTINO")

local DropdownContainer = Instance.new("Frame")
DropdownContainer.Size = UDim2.new(1, 0, 0, 38)
DropdownContainer.BackgroundColor3 = CONFIG.CardBg
DropdownContainer.BackgroundTransparency = 0.20
DropdownContainer.BorderSizePixel = 0
DropdownContainer.ClipsDescendants = true
DropdownContainer.ZIndex = 7
DropdownContainer.Parent = TeleportPage
addCorner(DropdownContainer, 9)
addStroke(DropdownContainer, CONFIG.AccentCyan, 1.1, 0.55)

local DropdownHeader = Instance.new("TextButton")
DropdownHeader.Size = UDim2.new(1, 0, 0, 38)
DropdownHeader.BackgroundTransparency = 1
DropdownHeader.Text = ""
DropdownHeader.ZIndex = 8
DropdownHeader.Parent = DropdownContainer

local DropdownTitle = Instance.new("TextLabel")
DropdownTitle.Size = UDim2.new(1, -40, 1, 0)
DropdownTitle.Position = UDim2.fromOffset(12, 0)
DropdownTitle.BackgroundTransparency = 1
DropdownTitle.Text = "Seleccionar isla..."
DropdownTitle.TextColor3 = CONFIG.TextWhite
DropdownTitle.Font = Enum.Font.GothamBold
DropdownTitle.TextSize = 12
DropdownTitle.TextXAlignment = Enum.TextXAlignment.Left
DropdownTitle.ZIndex = 9
DropdownTitle.Parent = DropdownHeader

local DropdownArrow = Instance.new("TextLabel")
DropdownArrow.Size = UDim2.fromOffset(26, 38)
DropdownArrow.Position = UDim2.new(1, -30, 0, 0)
DropdownArrow.BackgroundTransparency = 1
DropdownArrow.Text = "▼"
DropdownArrow.TextColor3 = CONFIG.AccentGold
DropdownArrow.Font = Enum.Font.GothamBold
DropdownArrow.TextSize = 12
DropdownArrow.ZIndex = 9
DropdownArrow.Parent = DropdownHeader

local DropdownScroll = Instance.new("ScrollingFrame")
DropdownScroll.Size = UDim2.new(1, -12, 0, 118)
DropdownScroll.Position = UDim2.fromOffset(6, 40)
DropdownScroll.BackgroundTransparency = 1
DropdownScroll.BorderSizePixel = 0
DropdownScroll.ScrollBarThickness = 3
DropdownScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
DropdownScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
DropdownScroll.ZIndex = 8
DropdownScroll.Parent = DropdownContainer

local ddLayout = Instance.new("UIListLayout")
ddLayout.Padding = UDim.new(0, 4)
ddLayout.Parent = DropdownScroll

local ddOpen = false

local function rebuildIslandList()
	for _, c in ipairs(DropdownScroll:GetChildren()) do
		if c:IsA("TextButton") or c:IsA("TextLabel") then c:Destroy() end
	end
	scanAll()
	if #Scan.islands == 0 then
		local empty = Instance.new("TextLabel")
		empty.Size = UDim2.new(1, -6, 0, 26)
		empty.BackgroundTransparency = 1
		empty.Text = "  Sin islas detectadas"
		empty.TextColor3 = CONFIG.TextMuted
		empty.Font = Enum.Font.Gotham
		empty.TextSize = 12
		empty.TextXAlignment = Enum.TextXAlignment.Left
		empty.ZIndex = 9
		empty.Parent = DropdownScroll
		return
	end

	local sorted = table.clone(Scan.islands)
	table.sort(sorted, function(a, b) return a.Name:lower() < b.Name:lower() end)

	for _, isl in ipairs(sorted) do
		local opt = Instance.new("TextButton")
		opt.Size = UDim2.new(1, -6, 0, 28)
		opt.BackgroundColor3 = Color3.fromRGB(22, 30, 52)
		opt.BackgroundTransparency = 0.20
		opt.Text = "  " .. isl.Name
		opt.TextColor3 = CONFIG.TextWhite
		opt.Font = Enum.Font.GothamMedium
		opt.TextSize = 12
		opt.TextXAlignment = Enum.TextXAlignment.Left
		opt.ZIndex = 9
		opt.Parent = DropdownScroll
		addCorner(opt, 6)
		track(opt.MouseButton1Click:Connect(function()
			selectedIsland = isl
			DropdownTitle.Text = "Isla: " .. isl.Name
			ddOpen = false
			DropdownArrow.Text = "▼"
			tween(DropdownContainer, 0.18, { Size = UDim2.new(1, 0, 0, 38) })
		end))
	end
end

track(DropdownHeader.MouseButton1Click:Connect(function()
	ddOpen = not ddOpen
	if ddOpen then rebuildIslandList() end
	DropdownArrow.Text = ddOpen and "▲" or "▼"
	tween(DropdownContainer, 0.18, { Size = UDim2.new(1, 0, 0, ddOpen and 164 or 38) })
end))

createToggleCard(TeleportPage, "Activar Teleport", "Vuela a la isla elegida, aterriza y bloquea al personaje hasta desactivar.", function(on)
	if on then
		if not selectedIsland then
			noticeText = "Elige una isla primero"
			setBottomNotice(true, noticeText)
			return
		end
		if not startTeleport(selectedIsland) then
			noticeText = "No se pudo calcular el aterrizaje"
		end
	else
		stopTeleport()
		noticeText = nil
		setBottomNotice(false)
	end
end)

--// Pestaña 5: Ajustes
local AjustesPage = createTab("Ajustes")
createSectionHeader(AjustesPage, "CONFIGURACIÓN DE LA INTERFAZ")

local SizeCard = Instance.new("Frame")
SizeCard.Size = UDim2.new(1, 0, 0, 86)
SizeCard.BackgroundColor3 = CONFIG.CardBg
SizeCard.BackgroundTransparency = 0.22
SizeCard.BorderSizePixel = 0
SizeCard.ZIndex = 7
SizeCard.Parent = AjustesPage
addCorner(SizeCard, 10)
addStroke(SizeCard, Color3.fromRGB(90, 120, 180), 1.1, 0.55)

local SizeTitle = Instance.new("TextLabel")
SizeTitle.Size = UDim2.new(1, -24, 0, 22)
SizeTitle.Position = UDim2.fromOffset(12, 8)
SizeTitle.BackgroundTransparency = 1
SizeTitle.Text = "Tamaño de la interfaz"
SizeTitle.TextColor3 = CONFIG.TextWhite
SizeTitle.Font = Enum.Font.GothamBold
SizeTitle.TextSize = 13
SizeTitle.TextXAlignment = Enum.TextXAlignment.Left
SizeTitle.ZIndex = 8
SizeTitle.Parent = SizeCard

local BtnRow = Instance.new("Frame")
BtnRow.Size = UDim2.new(1, -24, 0, 34)
BtnRow.Position = UDim2.fromOffset(12, 40)
BtnRow.BackgroundTransparency = 1
BtnRow.ZIndex = 8
BtnRow.Parent = SizeCard

local RowLay = Instance.new("UIListLayout")
RowLay.FillDirection = Enum.FillDirection.Horizontal
RowLay.HorizontalAlignment = Enum.HorizontalAlignment.Center
RowLay.Padding = UDim.new(0, 8)
RowLay.Parent = BtnRow

local sizeButtons = {}
local function applyUISize(key)
	tween(MainUIScale, 0.20, { Scale = CONFIG.SizeScales[key] or 1.0 })
	for k, data in pairs(sizeButtons) do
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
	b.Parent = BtnRow
	addCorner(b, 8)
	local st = addStroke(b, Color3.fromRGB(80, 100, 145), 1.2, 0.65)
	sizeButtons[opt.Key] = { Btn = b, Stroke = st }
	track(b.MouseButton1Click:Connect(function() applyUISize(opt.Key) end))
end
applyUISize("Mediano")

--// Modal de cierre
local ConfirmDimmer = Instance.new("Frame")
ConfirmDimmer.Size = UDim2.fromScale(1, 1)
ConfirmDimmer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
ConfirmDimmer.BackgroundTransparency = 0.32
ConfirmDimmer.BorderSizePixel = 0
ConfirmDimmer.Visible = false
ConfirmDimmer.Active = true
ConfirmDimmer.ZIndex = 20
ConfirmDimmer.Parent = MainFrame

local ConfirmBox = Instance.new("Frame")
ConfirmBox.Size = UDim2.fromOffset(315, 145)
ConfirmBox.AnchorPoint = Vector2.new(0.5, 0.5)
ConfirmBox.Position = UDim2.fromScale(0.5, 0.5)
ConfirmBox.BackgroundColor3 = Color3.fromRGB(15, 20, 34)
ConfirmBox.BackgroundTransparency = 0.04
ConfirmBox.BorderSizePixel = 0
ConfirmBox.ZIndex = 21
ConfirmBox.Parent = ConfirmDimmer
addCorner(ConfirmBox, 12)
attachLED(addStroke(ConfirmBox, Color3.fromRGB(255, 255, 255), 1.8, 0.1), 45)

local ConfirmMsg = Instance.new("TextLabel")
ConfirmMsg.Size = UDim2.new(1, -28, 0, 56)
ConfirmMsg.Position = UDim2.fromOffset(14, 16)
ConfirmMsg.BackgroundTransparency = 1
ConfirmMsg.Text = "¿Deseas eliminar el script de la pantalla?"
ConfirmMsg.TextColor3 = CONFIG.TextWhite
ConfirmMsg.Font = Enum.Font.GothamSemibold
ConfirmMsg.TextSize = 15
ConfirmMsg.TextWrapped = true
ConfirmMsg.ZIndex = 22
ConfirmMsg.Parent = ConfirmBox

local ConfirmBtn = Instance.new("TextButton")
ConfirmBtn.Size = UDim2.new(0.5, -20, 0, 38)
ConfirmBtn.Position = UDim2.new(0, 14, 1, -52)
ConfirmBtn.BackgroundColor3 = CONFIG.DangerRed
ConfirmBtn.Text = "Confirmar"
ConfirmBtn.TextColor3 = CONFIG.TextWhite
ConfirmBtn.Font = Enum.Font.GothamBold
ConfirmBtn.TextSize = 14
ConfirmBtn.ZIndex = 22
ConfirmBtn.Parent = ConfirmBox
addCorner(ConfirmBtn, 8)

local CancelBtn = Instance.new("TextButton")
CancelBtn.Size = UDim2.new(0.5, -20, 0, 38)
CancelBtn.Position = UDim2.new(0.5, 6, 1, -52)
CancelBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 78)
CancelBtn.Text = "Cancelar"
CancelBtn.TextColor3 = CONFIG.TextWhite
CancelBtn.Font = Enum.Font.GothamBold
CancelBtn.TextSize = 14
CancelBtn.ZIndex = 22
CancelBtn.Parent = ConfirmBox
addCorner(CancelBtn, 8)

--// Burbuja flotante
local HubBubble = Instance.new("TextButton")
HubBubble.Size = UDim2.fromOffset(CONFIG.BubbleSize, CONFIG.BubbleSize)
HubBubble.AnchorPoint = Vector2.new(0.5, 0.5)
HubBubble.Position = UDim2.new(0.08, 0, 0.35, 0)
HubBubble.BackgroundColor3 = CONFIG.DarkSea
HubBubble.Text = "HUB"
HubBubble.TextColor3 = Color3.fromRGB(255, 255, 255)
HubBubble.Font = Enum.Font.GothamBlack
HubBubble.TextSize = 14
HubBubble.AutoButtonColor = false
HubBubble.Visible = false
HubBubble.ZIndex = 30
HubBubble.Parent = ScreenGui
addCorner(HubBubble, math.floor(CONFIG.BubbleSize / 2))
attachLED(addStroke(HubBubble, Color3.fromRGB(255, 255, 255), 2.5, 0), 90)
attachLED(HubBubble, 0)

--// Animación LED
local ledAngle = 0
track(RunService.Heartbeat:Connect(function(dt)
	if #LEDGradients == 0 then return end
	ledAngle = (ledAngle + dt * 95) % 360
	for i, grad in ipairs(LEDGradients) do
		if grad and grad.Parent then grad.Rotation = (ledAngle + (i * 25)) % 360 end
	end
end))

--// Arrastre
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
		dragging, activeInput, startPos = false, nil, nil
		if not moved and onTap then onTap() end
	end))
end

--// Minimizar / restaurar
local function minimizeUI()
	if Hub.Busy or Hub.Minimized then return end
	Hub.Busy = true
	ConfirmDimmer.Visible = false
	local t = tween(MainFrame, 0.18, { Size = UDim2.fromOffset(0, 0) })
	t.Completed:Wait()
	MainFrame.Visible = false
	Hub.Minimized = true
	HubBubble.Size = UDim2.fromOffset(0, 0)
	HubBubble.Visible = true
	tween(HubBubble, 0.18, { Size = UDim2.fromOffset(CONFIG.BubbleSize, CONFIG.BubbleSize) })
	Hub.Busy = false
end

local function restoreUI()
	if Hub.Busy or not Hub.Minimized then return end
	Hub.Busy = true
	local t = tween(HubBubble, 0.14, { Size = UDim2.fromOffset(0, 0) })
	t.Completed:Wait()
	HubBubble.Visible = false
	Hub.Minimized = false
	MainFrame.Size = UDim2.fromOffset(0, 0)
	MainFrame.Visible = true
	tween(MainFrame, 0.20, { Size = BASE_SIZE })
	Hub.Busy = false
end

--// Cierre total
local function destroyUI()
	Hub.Running = false
	State.AutoFarm, State.AutoChest, State.AutoFish, State.Raid, State.ESP = false, false, false, false, false
	TP.Active, TP.Phase = false, "idle"
	selectedIsland = nil
	setESP(false)
	Fly.unlock()
	Fly.setActive(false)
	clearAll(Connections)
	table.clear(LEDGradients)
	ScreenGui:Destroy()
end

makeDraggable(TopBar, MainFrame, nil)
makeDraggable(HubBubble, HubBubble, restoreUI)

track(MinimizeBtn.MouseButton1Click:Connect(minimizeUI))
track(CloseBtn.MouseButton1Click:Connect(function()
	if Hub.Busy then return end
	ConfirmDimmer.Visible = true
	tween(ConfirmBox, 0.16, { Size = UDim2.fromOffset(315, 145) })
end))
track(CancelBtn.MouseButton1Click:Connect(function()
	ConfirmDimmer.Visible = false
end))
track(ConfirmBtn.MouseButton1Click:Connect(destroyUI))

--// Respawn
track(LocalPlayer.CharacterAdded:Connect(function()
	Fly.active, Fly.locked, Fly.target, Fly.holdPosition = false, false, nil, nil
	Fly.facing = Vector3.new(0, 0, -1)
	TP.Phase = "idle"
	TP.Active = false
	local _, _, hum = getChar()
	if hum then
		hum.PlatformStand = false
		hum.WalkSpeed = Fly.savedWalk or 16
		hum.AutoRotate = true
	end
end))

--// Arranque
selectTab("Farmeo")
scanAll()
setBottomNotice(true, "KAB HUB listo · elige una opción")
startMainLoop()
