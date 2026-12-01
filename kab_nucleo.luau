--// KAB HUB · núcleo
local N = {}
local Lib, traer = ...

local Jugadores = game:GetService("Players")
local Run = game:GetService("RunService")
local Virtual = game:GetService("VirtualUser")
local Almacen = game:GetService("ReplicatedStorage")
local Espacio = workspace
local Jugador = Jugadores.LocalPlayer

local EXCLUIR = (Enum.RaycastFilterType and Enum.RaycastFilterType.Exclude)
	or Enum.RaycastFilterType.Blacklist

local firetouch = getgenv().firetouchinterest or _G.firetouchinterest

local function remotoF()
	local r = Almacen:FindFirstChild("Remotes")
	return (r and r:FindFirstChild("CommF_")) or Almacen:FindFirstChild("CommF_")
end

local function remotoE()
	local r = Almacen:FindFirstChild("Remotes")
	return (r and r:FindFirstChild("CommE")) or Almacen:FindFirstChild("CommE")
end

local CONFIG = {
	VelMax = 180, Respuesta = 7, Suavizado = 9,
	AlturaCabeza = 4, AlturaCrucero = 55, AlturaLejos = 140,
	DistanciaAscenso = 280, DistanciaSalto = 110, AjusteFino = 1.5,
	TiempoAtasco = 2.2, LongitudRayo = 2000,
	RangoCombate = 13, Tolerancia = 60, MargenMision = 15,
	IntervaloAtaque = 0.08, IntervaloHabilidad = 0.9, IntervaloArma = 0.7,
	LimiteEscaneo = 80000, AlcanceCofre = 14, AlcanceFruta = 12, DistanciaMision = 16,
}

local Estado = { Modo = nil, Arma = nil, Herramienta = nil, EspFrutas = false, BloqueoCamara = false }
local Escaneo = { enemigos = {}, cofres = {}, frutas = {}, misiones = {}, islas = {} } spawns = {}
local Vuelo = { activo = false, bloqueado = false, destino = nil, ultimo = nil, fijo = nil,
	pos = Vector3.zero, vel = Vector3.zero, dir = Vector3.new(0, 0, -1), guardada = nil }
local Combate = { Herramienta = nil, UltimoAtaque = 0, UltimaHabilidad = 0, UltimaArma = 0, Indice = 0, Actual = nil }
local Mision = { Prompt = nil, Mob = nil, Estado = "", Actualizado = 0, Espera = 0 }
local saqueados = setmetatable({}, { __mode = "k" })
local Conexiones, Modulos = {}, {}
local Activo = true
local V

N.Estado, N.Escaneo, N.Vuelo, N.Config, N.Util = Estado, Escaneo, Vuelo, CONFIG, {}
N.Modulos = Modulos

--// ---------- utilidades ----------
local function rastrear(c)
	table.insert(Conexiones, c)
	return c
end

local function char()
	local c = Jugador.Character
	if not c then return nil, nil, nil end
	return c, c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
end

local function raizDe(m)
	if not m then return nil end
	if m:IsA("BasePart") then return m end
	local h = m:FindFirstChildOfClass("Humanoid")
	if h and h.RootPart then return h.RootPart end
	return m.PrimaryPart or m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
end

local function normalizar(s)
	return (tostring(s or ""):lower():gsub("[^%a]", ""))
end

local function nivelDe(m)
	if not m then return nil end
	local v = m:FindFirstChild("Level")
	if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then return v.Value end
	local a = m:GetAttribute("Level")
	if typeof(a) == "number" then return a end
	return nil
end

local cacheNivel, tiempoNivel = nil, 0
local function nivelJugador()
	if os.clock() - tiempoNivel < 3 then return cacheNivel end
	tiempoNivel = os.clock()
	for _, fuente in ipairs({ Jugador:FindFirstChild("Data"), Jugador:FindFirstChild("leaderstats"), Jugador }) do
		if fuente then
			for _, k in ipairs({ "Level", "Nivel", "Lv" }) do
				local v = fuente:FindFirstChild(k)
				if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then
					cacheNivel = v.Value
					return cacheNivel
				end
			end
		end
	end
	local a = Jugador:GetAttribute("Level")
	if typeof(a) == "number" then
		cacheNivel = a
		return a
	end
	cacheNivel = nil
	return nil
end

local function masCercano(lista, pos, obtener, filtro)
	local mejor, mejorD = nil, math.huge
	for _, e in ipairs(lista) do
		local p = obtener(e)
		if p and (not filtro or filtro(e)) then
			local d = (p - pos).Magnitude
			if d < mejorD then mejor, mejorD = e, d end
		end
	end
	return mejor
end

local function params()
	local p = RaycastParams.new()
	p.FilterType = EXCLUIR
	p.IgnoreWater = true
	local c = Jugador.Character
	p.FilterDescendantsInstances = c and { c } or {}
	return p
end

local function sueloEn(pos)
	if not pos then return nil end
	local golpe = Espacio:Raycast(pos + Vector3.new(0, CONFIG.LongitudRayo, 0),
		Vector3.new(0, -CONFIG.LongitudRayo * 2, 0), params())
	return golpe and golpe.Position or nil
end

local function invocar(...)
	local f = remotoF()
	if not f then return nil end
	local args = { ... }
	local ok, res = pcall(function() return f:InvokeServer(unpack(args)) end)
	return ok and res or nil
end

local function pulsar(abajo, tecla)
	local gestor = game:GetService("VirtualInputManager")
	pcall(function() gestor:SendKeyEvent(abajo, tecla, false, game) end)
end

local function prompt(p)
	if not p or not p.Parent then return end
	if type(fireproximityprompt) == "function" then
		pcall(fireproximityprompt, p)
		return
	end
	pcall(function() p:InputHoldBegin() end)
end

local function clic(d)
	if not d or not d.Parent then return end
	if type(fireclickdetector) == "function" then pcall(fireclickdetector, d) end
end

local function tocar(parte)
	local _, raiz = char()
	if not raiz or not parte or not parte.Parent or type(firetouch) ~= "function" then return end
	pcall(firetouch, raiz, parte, 0)
	task.delay(0.06, function()
		if raiz.Parent and parte.Parent then pcall(firetouch, raiz, parte, 1) end
	end)
end

local function vivo(e)
	if not e or not e.Modelo or not e.Modelo.Parent or not e.Raiz or not e.Raiz.Parent then return false end
	local h = e.Modelo:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.Health > 0
end

local function alturaPara(d)
	if d > CONFIG.DistanciaAscenso then return CONFIG.AlturaLejos end
	if d > 140 then return CONFIG.AlturaCrucero end
	return CONFIG.AlturaCabeza
end

local function clasificar(t)
	local tip = tostring(t.ToolTip or ""):lower()
	if tip == "melee" then return "Cuerpo" end
	if tip == "sword" or tip == "blade" then return "Espada" end
	if tip == "gun" then return "Pistola" end
	if tip == "blox fruit" or tip == "fruit" then return "Fruta" end
	local n = t.Name:lower()
	if n:find("sword", 1, true) or n:find("blade", 1, true) then return "Espada" end
	if n:find("gun", 1, true) or n:find("pistol", 1, true) then return "Pistola" end
	return nil
end

local function armas()
	local lista = {}
	for _, c in ipairs({ Jugador.Character, Jugador:FindFirstChild("Backpack") }) do
		if c then
			for _, h in ipairs(c:GetChildren()) do
				if h:IsA("Tool") then table.insert(lista, h) end
			end
		end
	end
	return lista
end

N.Util.Char = char
N.Util.RaizDe = raizDe
N.Util.Normalizar = normalizar
N.Util.NivelDe = nivelDe
N.Util.NivelJugador = nivelJugador
N.Util.MasCercano = masCercano
N.Util.SueloEn = sueloEn
N.Util.Invocar = invocar
N.Util.Prompt = prompt
N.Util.Clic = clic
N.Util.Tocar = tocar
N.Util.Vivo = vivo
N.Util.AlturaPara = alturaPara
N.Util.Clasificar = clasificar
N.Util.Armas = armas

function N.Aviso(t)
	if V then V.Aviso(t) end
end

--// ---------- escaneo ----------
local function humanosEn(c, limite)
	local n = 0
	for _, h in ipairs(c:GetChildren()) do
		if h:IsA("Model") and h:FindFirstChildOfClass("Humanoid") then
			n += 1
			if n >= limite then break end
		end
	end
	return n
end

local carpeta, tiempoCarpeta = nil, 0
local function carpetaEnemigos()
	if carpeta and carpeta.Parent then return carpeta end
	if os.clock() - tiempoCarpeta < 4 then return nil end
	tiempoCarpeta = os.clock()
	local fija = Espacio:FindFirstChild("Enemies") or Espacio:FindFirstChild("Enemigos")
		or Espacio:FindFirstChild("enemies")
	if fija then
		carpeta = fija
		return fija
	end
	local mejor, cuenta = nil, 0
	for _, o in ipairs(Espacio:GetChildren()) do
		if o:IsA("Folder") and o.Name ~= "Personajes" and o.Name ~= "Characters" then
			local n = humanosEn(o, 4)
			if n > cuenta then mejor, cuenta = o, n end
		end
	end
	carpeta = (mejor and cuenta >= 1) and mejor or nil
	return carpeta
end
N.Util.CarpetaEnemigos = carpetaEnemigos

local function registro(m)
	local h = m:FindFirstChildOfClass("Humanoid")
	local r = h and h.RootPart
	if not h or h.Health <= 0 or not r then return nil end
	return { Modelo = m, Raiz = r, Nivel = nivelDe(m), Nombre = m.Name }
end

local function escanearEnemigos()
	local lista = {}
	local c = carpetaEnemigos()
	if c then
		for _, m in ipairs(c:GetChildren()) do
			if m:IsA("Model") and not Jugadores:GetPlayerFromCharacter(m) then
				local r = registro(m)
				if r then table.insert(lista, r) end
			end
		end
	end
	Escaneo.enemigos = lista
end
N.Util.EscanearEnemigos = escanearEnemigos

local function escanearObjetos()
	local cofres, frutas, vistos, n = {}, {}, {}, 0
	local carpetaCofres = Espacio:FindFirstChild("ChestModels")
		or Espacio:FindFirstChild("CofreModels") or Espacio:FindFirstChild("Cofres")
	if carpetaCofres then
		for _, o in ipairs(carpetaCofres:GetChildren()) do
			local p = raizDe(o)
			if p then
				vistos[o] = true
				table.insert(cofres, {
					Objeto = o, Parte = p, Posicion = p.Position,
					Prompt = o:FindFirstChildWhichIsA("ProximityPrompt", true),
					Detector = o:FindFirstChildWhichIsA("ClickDetector", true),
				})
			end
		end
	end
	for _, o in ipairs(Espacio:GetDescendants()) do
		n += 1
		if n % 500 == 0 then task.wait() end
		if not Activo or n > CONFIG.LimiteEscaneo then break end
		if not vistos[o] then
			local clase = o.ClassName
			local nombre = o.Name:lower()
			if (clase == "Model" or clase == "BasePart")
				and (nombre:find("chest", 1, true) or nombre:find("cofre", 1, true)) then
				local p = o:IsA("BasePart") and o or raizDe(o)
				if p then
					vistos[o] = true
					table.insert(cofres, {
						Objeto = o, Parte = p, Posicion = p.Position,
						Prompt = o:FindFirstChildWhichIsA("ProximityPrompt", true),
						Detector = o:FindFirstChildWhichIsA("ClickDetector", true),
					})
				end
			elseif clase == "Model" and not o:FindFirstChildOfClass("Humanoid") then
				local limpio = normalizar(o.Name)
				if limpio:sub(-5) == "fruit" then limpio = limpio:sub(1, -6) end
				local asa = o:FindFirstChild("Handle")
				if asa and #limpio > 2 then
					local dentro = false
					for _, p in ipairs(Jugadores:GetPlayers()) do
						if o:IsDescendantOf(p) then
							dentro = true
							break
						end
					end
					if not dentro then
						vistos[o] = true
						table.insert(frutas, {
							Objeto = o, Parte = asa, Posicion = asa.Position,
							Nombre = limpio:gsub("^%l", string.upper),
						})
					end
				end
			end
		end
	end
	Escaneo.cofres, Escaneo.frutas = cofres, frutas
end
N.Util.EscanearObjetos = escanearObjetos

local function escanearMisiones()
	local lista, vistos = {}, {}
	local function revisar(c)
		for _, d in ipairs(c:GetDescendants()) do
			if d:IsA("ProximityPrompt") and d.Name:lower():find("quest") and not vistos[d] then
				vistos[d] = true
				local modelo = d:FindFirstAncestorOfClass("Model")
				local parte = modelo and raizDe(modelo)
				if modelo and parte then
					table.insert(lista, {
						Prompt = d, Npc = modelo, Posicion = parte.Position,
						Nivel = nivelDe(modelo) or nivelDe(modelo.Parent) or 0, Mob = modelo.Name,
					})
				end
			end
		end
	end
	for _, nombre in ipairs({ "NPCs", "Npcs", "NPC", "Npc", "_WorldOrigin", "Game", "Islands", "Map" }) do
		local c = Espacio:FindFirstChild(nombre)
		if c then revisar(c) end
	end
	if #lista == 0 then revisar(Espacio) end
	Escaneo.misiones = lista
end

N.Util.EscanearMisiones = escanearMisiones

local function escanearIslas()
	local lista = {}
	local c = Espacio:FindFirstChild("Map")
	if c then
		for _, o in ipairs(c:GetChildren()) do
			local p = raizDe(o)
			if p then table.insert(lista, { Objeto = o, Posicion = p.Position, Nombre = o.Name }) end
		end
	end
	Escaneo.islas = lista
end
N.Util.EscanearIslas = escanearIslas

local function escanearSpawns()
	local lista = {}
	local wo = Espacio:FindFirstChild("_WorldOrigin")
	local c = wo and wo:FindFirstChild("EnemySpawns")
	if c then
		for _, o in ipairs(c:GetChildren()) do
			local parte = o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart")
			local nivel = tonumber(o.Name:match("%[Lv%.%s*(%d+)%]"))
			local nombre = o.Name:match("^(.-)%s*%[Lv%.")
			if parte and nivel and nombre and #nombre > 1 then
				table.insert(lista, {
					Nombre = nombre, Nivel = nivel, Pos = parte.Position,
					Jefe = o.Name:lower():find("boss", 1, true) ~= nil,
				})
			end
		end
	end
	Escaneo.spawns = lista
end
N.Util.EscanearSpawns = escanearSpawns

local cacheSpawn, tiempoSpawn = nil, 0
function N.Util.MejorSpawn()
	if os.clock() - tiempoSpawn < 3 then return cacheSpawn end
	tiempoSpawn = os.clock()
	local mio = nivelJugador() or 1
	local _, r = char()
	local mejor, mejorN, mejorD = nil, -1, math.huge
	for _, s in ipairs(Escaneo.spawns) do
		if s.Nivel <= mio + CONFIG.MargenMision then
			local d = r and (s.Pos - r.Position).Magnitude or 0
			if s.Nivel > mejorN or (s.Nivel == mejorN and d < mejorD) then
				mejor, mejorN, mejorD = s, s.Nivel, d
			end
		end
	end
	if not mejor then
		local menor = math.huge
		for _, s in ipairs(Escaneo.spawns) do
			if s.Nivel < menor then mejor, menor = s, s.Nivel end
		end
	end
	cacheSpawn = mejor
	return mejor
end

--// ---------- vuelo ----------
function N.Despegar()
	if Vuelo.activo then return end
	local p, r, h = char()
	if not p or not r or not h or h.Health <= 0 then return end
	Vuelo.activo = true
	Vuelo.vel, Vuelo.pos = Vector3.zero, r.Position
	Vuelo.destino = r.Position + Vector3.new(0, 6, 0)
	Vuelo.ultimo = Vuelo.destino
	Vuelo.guardada = (h.WalkSpeed > 0 and h.WalkSpeed) or Vuelo.guardada or 16
	h.PlatformStand, h.AutoRotate, h.WalkSpeed = true, false, 0
	for _, d in ipairs(p:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide, d.Massless = false, true
		end
	end
	r.CanCollide, r.Anchored = false, true
	r.AssemblyLinearVelocity = Vector3.zero
end

function N.Aterrizar()
	Vuelo.activo, Vuelo.bloqueado, Vuelo.destino, Vuelo.fijo, Vuelo.ultimo = false, false, nil, nil, nil
	Vuelo.vel = Vector3.zero
	local p, r, h = char()
	if r then
		local s = sueloEn(r.Position)
		if s then r.CFrame = CFrame.new(s + Vector3.new(0, 3.5, 0)) end
	end
	if p then
		for _, d in ipairs(p:GetDescendants()) do
			if d:IsA("BasePart") then
				d.CanCollide, d.Massless = true, false
			end
		end
	end
	if r then
		r.CanCollide, r.Anchored = true, false
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
	end
	if h then
		h.PlatformStand, h.AutoRotate = false, true
		h.WalkSpeed = (Vuelo.guardada or 16) > 0 and Vuelo.guardada or 16
		pcall(function() h:ChangeState(Enum.HumanoidStateType.Running) end)
	end
end

function N.VueloActivo()
	return Vuelo.activo
end

function N.IrA(pos)
	local _, r = char()
	if r and (pos - r.Position).Magnitude > CONFIG.DistanciaSalto then
		Vuelo.pos = pos + Vector3.new(0, 20, 0)
		r.CFrame = CFrame.new(Vuelo.pos, Vuelo.pos + Vuelo.dir)
		Vuelo.vel = Vector3.zero
	end
	Vuelo.destino = pos
end

function N.Volar(pos, extra)
	if not Vuelo.activo then N.Despegar() end
	N.IrA(pos + Vector3.new(0, extra or CONFIG.AlturaCabeza, 0))
end

function N.Bloquear(pos)
	Vuelo.bloqueado, Vuelo.fijo = true, pos
end

rastrear(Run.RenderStepped:Connect(function(dtBruto)
	if not Activo or not Vuelo.activo then return end
	local _, r, h = char()
	if not r then return end
	if h and h.Health <= 0 then
		N.Aterrizar()
		return
	end
	local dt = math.clamp(dtBruto, 0.008, 0.05)
	if Vuelo.bloqueado then
		if Vuelo.fijo then r.CFrame = CFrame.new(Vuelo.fijo, Vuelo.fijo + Vuelo.dir) end
		return
	end
	if not Vuelo.destino then
		Vuelo.vel = Vuelo.vel:Lerp(Vector3.zero, math.clamp(dt * 6, 0, 1))
		return
	end
	local delta = Vuelo.destino - Vuelo.pos
	local dist = delta.Magnitude
	if dist <= CONFIG.AjusteFino then
		Vuelo.pos, Vuelo.vel = Vuelo.destino, Vector3.zero
		r.CFrame = CFrame.lookAt(Vuelo.pos, Vuelo.pos + Vuelo.dir)
		return
	end
	local vel = math.clamp(dist * CONFIG.Respuesta, 10, CONFIG.VelMax)
	if dist > CONFIG.DistanciaAscenso then
		vel = math.min(vel, 150)
	elseif dist < 26 then
		vel *= math.max(dist / 26, 0.2)
	end
	Vuelo.vel = Vuelo.vel:Lerp(delta.Unit * vel, math.clamp(dt * CONFIG.Suavizado, 0, 1))
	if Vuelo.vel.Magnitude > CONFIG.VelMax then Vuelo.vel = Vuelo.vel.Unit * CONFIG.VelMax end
	Vuelo.pos += Vuelo.vel * dt
	local plano = Vector3.new(Vuelo.vel.X, 0, Vuelo.vel.Z)
	if plano.Magnitude > 0.8 then
		local nuevo = Vuelo.dir:Lerp(plano.Unit, math.clamp(dt * 6, 0, 1))
		Vuelo.dir = Vector3.new(nuevo.X, 0, nuevo.Z)
		if Vuelo.dir.Magnitude > 0.01 then Vuelo.dir = Vuelo.dir.Unit end
	end
	r.CFrame = CFrame.lookAt(Vuelo.pos, Vuelo.pos + Vuelo.dir)
end))

local ultimaPos, atasco = nil, 0
rastrear(Run.Heartbeat:Connect(function(dt)
	if not Activo or not Vuelo.activo or Vuelo.bloqueado then return end
	local _, r = char()
	if not r then return end
	if Vuelo.destino ~= Vuelo.ultimo then
		Vuelo.ultimo, atasco, ultimaPos = Vuelo.destino, 0, r.Position
		return
	end
	if Vuelo.destino and (Vuelo.destino - r.Position).Magnitude > 25 then
		if ultimaPos and (r.Position - ultimaPos).Magnitude < 0.5 then
			atasco += dt
		else
			atasco = 0
		end
		if atasco > CONFIG.TiempoAtasco then
			atasco = 0
			local salto = r.Position + Vector3.new(math.random(-80, 80), 40, math.random(-80, 80))
			Vuelo.pos, Vuelo.vel = salto, Vector3.zero
			r.CFrame = CFrame.new(salto, salto + Vuelo.dir)
			Vuelo.destino, Vuelo.ultimo = salto, salto
		end
		ultimaPos = r.Position
	else
		atasco, ultimaPos = 0, r.Position
	end
end))

--// ---------- combate ----------
local function armaBuscada()
	local tipo = Estado.Arma
	if not tipo then return nil end
	for _, a in ipairs(armas()) do
		if clasificar(a) == tipo then return a end
	end
	return nil
end

local function asegurarArma(forzar)
	local p, _, h = char()
	local tipo = Estado.Arma
	if not p or not tipo then return end
	local eq = p:FindFirstChildWhichIsA("Tool")
	if eq and clasificar(eq) == tipo then
		Combate.Herramienta = eq
		return
	end
	if not forzar and os.clock() - Combate.UltimaArma < CONFIG.IntervaloArma then return end
	Combate.UltimaArma = os.clock()
	local a = armaBuscada()
	if a and h then
		pcall(function() h:EquipTool(a) end)
		Combate.Herramienta = a
	end
end
N.Util.AsegurarArma = asegurarArma

local function atacar()
	local e = remotoE()
	if e then pcall(function() e:FireServer("Attack") end) end
	local h = Combate.Herramienta
	if h and h.Parent then pcall(function() h:Activate() end) end
	pcall(function()
		Virtual:CaptureController()
		Virtual:ClickButton1(Vector2.new(500, 300))
	end)
end

local function habilidad()
	Combate.Indice = (Combate.Indice % 4) + 1
	local tecla = ({ "Z", "X", "C", "V" })[Combate.Indice]
	pulsar(true, Enum.KeyCode[tecla])
	task.delay(0.06, function() pulsar(false, Enum.KeyCode[tecla]) end)
end

function N.Combate(objetivo, etiqueta)
	if not vivo(objetivo) then return false end
	local _, r = char()
	if not r then return false end
	local pos = objetivo.Raiz.Position
	Combate.Actual = objetivo
	local plano = Vector3.new(pos.X - r.Position.X, 0, pos.Z - r.Position.Z)
	local distPlano = plano.Magnitude
	N.IrA(Vector3.new(pos.X, pos.Y + alturaPara(distPlano), pos.Z))
	N.Aviso(string.format("%s · %s · %.0f m", etiqueta, objetivo.Nombre, distPlano))
	if distPlano <= CONFIG.RangoCombate and math.abs(pos.Y - r.Position.Y) <= CONFIG.RangoCombate then
local rumbo = Vector3.new(pos.X - r.Position.X, 0, pos.Z - r.Position.Z)
		if rumbo.Magnitude > 0.1 then Vuelo.dir = rumbo.Unit end
		asegurarArma()
		local ahora = os.clock()
		if ahora - Combate.UltimoAtaque >= CONFIG.IntervaloAtaque then
			Combate.UltimoAtaque = ahora
			atacar()
		end
		if ahora - Combate.UltimaHabilidad >= CONFIG.IntervaloHabilidad then
			Combate.UltimaHabilidad = ahora
			habilidad()
		end
	end
	return true
end

function N.Patrullar(raiz)
	N.Aviso("Sin objetivos · patrullando")
	if Vuelo.destino and (Vuelo.destino - raiz.Position).Magnitude > 60 then return end
	local base = raiz.Position
	if #Escaneo.islas > 0 then base = Escaneo.islas[math.random(#Escaneo.islas)].Posicion end
	local a = math.random() * math.pi * 2
	local punto = base + Vector3.new(math.cos(a), 0, math.sin(a)) * math.random(60, 200)
	local suelo = sueloEn(punto)
	N.IrA(Vector3.new(punto.X, (suelo and suelo.Y or punto.Y) + CONFIG.AlturaCrucero, punto.Z))
end

--// ---------- módulos ----------
function N.Reclamar(nombre)
	for clave, mod in pairs(Modulos) do
		if clave ~= nombre and mod.Detener then pcall(mod.Detener) end
	end
	Estado.Modo = nombre
end

function N.Liberar(nombre)
	if Estado.Modo == nombre then
		Estado.Modo = nil
		if Vuelo.activo then N.Aterrizar() end
		N.Aviso(nil)
	end
end

function N.Montar(nombre, pagina, mod)
	local env = {
		Marco = pagina,
		Encabezado = function(_, texto) return V.Encabezado(pagina, texto) end,
		Interruptor = function(_, titulo, desc, cb) return V.Interruptor(pagina, titulo, desc, cb) end,
		Desplegable = function(_, marcador, alto) return V.Desplegable(pagina, marcador, alto) end,
		Segmentado = function(_, titulo, ops, cb) return V.Segmentado(pagina, titulo, ops, cb) end,
		Etiqueta = function(_, texto, alto) return V.Etiqueta(pagina, texto, alto) end,
	}
	local ok, err = pcall(mod.Montar, env, N)
	if not ok then
		warn("[KAB] módulo " .. nombre .. ": " .. tostring(err))
		V.Encabezado(pagina, "ERROR")
		V.Etiqueta(pagina, "El módulo " .. nombre .. " no montó: " .. tostring(err), 60)
	end
end

--// ---------- bucle ----------
local siguiente = { enemigos = 0, objetos = 0, mapa = 0 }
local ultimoTick = os.clock()

local function cuerpo()
	local ahora = os.clock()
	ultimoTick = ahora
	local mod = Estado.Modo and Modulos[Estado.Modo]

	if mod and ahora >= siguiente.enemigos then
		siguiente.enemigos = ahora + 1.2
		pcall(escanearEnemigos)
	end
	if (Estado.Modo == "cofres" or Estado.EspFrutas) and ahora >= siguiente.objetos then
		siguiente.objetos = ahora + 5
		pcall(escanearObjetos)
	end
	if ahora >= siguiente.mapa then
		siguiente.mapa = ahora + 8
		pcall(escanearMisiones)
		pcall(escanearIslas)
        pcall(escanearSpawns)
	end

	if mod and mod.Tick then
		local ok, err = pcall(mod.Tick, ahora)
		if not ok then warn("[KAB] tick " .. tostring(Estado.Modo) .. ": " .. tostring(err)) end
	end

	if not Estado.Modo and Vuelo.activo then N.Aterrizar() end
end

local function bucle()
	while Activo do
		task.wait(0.1)
		pcall(cuerpo)
	end
end

rastrear(Run.RenderStepped:Connect(function(dt)
	if not Activo or not Estado.BloqueoCamara then return end
	local cam = Espacio.CurrentCamera
	if not cam or not Combate.Actual or not vivo(Combate.Actual) then return end
	local cabeza = Combate.Actual.Modelo:FindFirstChild("Head")
	local punto = (cabeza and cabeza.Position or Combate.Actual.Raiz.Position) + Vector3.new(0, 1.5, 0)
	cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, punto), math.clamp(dt * 8, 0, 1))
end))

rastrear(Jugador.CharacterAdded:Connect(function()
	task.wait(0.8)
	Combate.Herramienta, Combate.Actual = nil, nil
	Vuelo.activo, Vuelo.bloqueado, Vuelo.destino = false, false, nil
	local _, _, h = char()
	if h then h.PlatformStand = false end
	if Estado.Modo then N.Despegar() end
end))

--// ---------- interfaz ----------
local function informe()
	local l = {}
	l[#l + 1] = string.format("workspace: %d hijos · %d descendientes",
		#Espacio:GetChildren(), #Espacio:GetDescendants())
	for _, nombre in ipairs({ "Enemies", "Enemigos", "ChestModels", "CofreModels", "NPCs", "Map", "Personajes" }) do
		local o = Espacio:FindFirstChild(nombre)
		l[#l + 1] = o and string.format("%s: existe (%d hijos)", nombre, #o:GetChildren())
			or (nombre .. ": no existe")
	end
	local c = carpetaEnemigos()
	l[#l + 1] = "carpeta detectada: " .. (c and c.Name or "NINGUNA")
	l[#l + 1] = "NPCs con prompt: " .. tostring(#Escaneo.misiones)
	for _, x in ipairs(l) do print("[KAB] " .. x) end
	return table.concat(l, "\n")
end

function N.Arrancar()
	V = Lib.Crear()
	local carga = Lib.Carga()
	carga.Progreso("Revisando el mapa", 0.15)
	task.wait(0.2)
	local reporte = informe()

	local orden = {
		{ "farm", "Farmeo" }, { "cofres", "Cofres" }, { "esp", "Visual" }, { "viaje", "Viaje" },
	}
	for i, item in ipairs(orden) do
		carga.Progreso("Cargando " .. item[2], 0.25 + i * 0.11)
		local pagina = V.Pestana(item[2])
		local fuente = traer("kab_" .. item[1] .. ".luau")
		if not fuente then
			V.Encabezado(pagina, "ERROR")
			V.Etiqueta(pagina, "No se pudo bajar kab_" .. item[1] .. ".luau", 50)
		else
			local fn, err = loadstring(fuente, "KAB_" .. item[1])
			if not fn then
				V.Encabezado(pagina, "ERROR")
				V.Etiqueta(pagina, "Sintaxis: " .. tostring(err), 50)
			else
				local ok, mod = pcall(fn)
				if not ok or type(mod) ~= "table" then
					V.Encabezado(pagina, "ERROR")
					V.Etiqueta(pagina, "Inicio: " .. tostring(mod), 50)
				else
					Modulos[item[1]] = mod
					N.Montar(item[1], pagina, mod)
				end
			end
		end
		task.wait(0.05)
	end

	local aj = V.Pestana("Ajustes")
	V.Encabezado(aj, "CÁMARA")
	V.Interruptor(aj, "Bloqueo de cámara",
		"La cámara sigue al objetivo. Apágalo si prefieres moverla tú.",
		function(v) Estado.BloqueoCamara = v end)
	V.Encabezado(aj, "TAMAÑO")
	V.Segmentado(aj, "Escala", {
		{ Clave = "P", Texto = "Pequeño" },
		{ Clave = "M", Texto = "Mediano" },
		{ Clave = "G", Texto = "Grande" },
	}, function(k)
		V.Escala(({ P = 0.84, M = 1, G = 1.16 })[k])
	end)
	V.Encabezado(aj, "DIAGNÓSTICO")
	V.Etiqueta(aj, reporte, 110)

	V.Seleccionar("Farmeo")
	rastrear(V.BotonSoltar.MouseButton1Click:Connect(function()
		for _, mod in pairs(Modulos) do
			if mod.Detener then pcall(mod.Detener) end
		end
		Estado.Modo = nil
		N.Aterrizar()
		N.Aviso("Todo apagado")
	end))
	rastrear(V.BotonCerrar.MouseButton1Click:Connect(function() V.Atenuador(true) end))
	V.Confirmacion(function() N.Salir() end)

	carga.Progreso("Listo", 1)
	task.wait(0.4)
	carga.Cerrar()
	V.Mostrar()
	N.Aviso("KAB HUB listo")

	task.spawn(bucle)
	task.spawn(function()
		while Activo do
			task.wait(1.5)
			if os.clock() - ultimoTick > 6 then
				ultimoTick = os.clock()
				task.spawn(bucle)
			end
		end
	end)
	task.spawn(function()
		while Activo do
			task.wait(45)
			pcall(function()
				Virtual:CaptureController()
				Virtual:ClickButton2(Vector2.new())
			end)
		end
	end)
end

function N.Salir()
	Activo = false
	for _, mod in pairs(Modulos) do
		if mod.Detener then pcall(mod.Detener) end
	end
	pcall(N.Aterrizar)
	for _, c in ipairs(Conexiones) do
		if typeof(c) == "RBXScriptConnection" and c.Connected then c:Disconnect() end
	end
	table.clear(Conexiones)
	if V then V.Destruir() end
	getgenv().KAB_Salir = nil
end

return N
