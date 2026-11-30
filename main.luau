--// ============================================================
--// KAB HUB v7.3 · BLOX FRUITS
--// PARTE 1/3 · arranque · servicios · configuración · utilidades
--// ============================================================

if type(getgenv().KAB_Destruir) == "function" then
	pcall(getgenv().KAB_Destruir)
end
getgenv().KAB_Destruir = nil

local ServicioJugadores = game:GetService("Players")
local ServicioEjecucion = game:GetService("RunService")
local ServicioAnimacion = game:GetService("TweenService")
local ServicioEntrada = game:GetService("UserInputService")
local ServicioVirtual = game:GetService("VirtualUser")
local Almacen = game:GetService("ReplicatedStorage")
local Espacio = workspace

local okVIM, VIM = pcall(function() return game:GetService("VirtualInputManager") end)
local GestorVirtual = okVIM and VIM or nil

local firetouchinterest = getgenv().firetouchinterest or _G.firetouchinterest

repeat task.wait(0.1) until ServicioJugadores.LocalPlayer
local Jugador = ServicioJugadores.LocalPlayer
local InterfazJugador = Jugador:WaitForChild("PlayerGui")

local function remotoF()
	local r = Almacen:FindFirstChild("Remotes")
	local f = r and r:FindFirstChild("CommF_")
	if f then return f end
	return Almacen:FindFirstChild("CommF_")
end

local function remotoE()
	local r = Almacen:FindFirstChild("Remotes")
	local e = r and r:FindFirstChild("CommE")
	if e then return e end
	return Almacen:FindFirstChild("CommE")
end

local CONFIGURACION = {
	Titulo = "KAB HUB",
	Version = "v1.0",

	ImagenFondo = "rbxassetid://13922481082",
	TransparenciaImagen = 0.22,
	TransparenciaCapa = 0.48,
	TamanoBurbuja = 54,
	EscalasTamano = { Pequeno = 0.84, Mediano = 1.00, Grande = 1.16 },

	AzulMarino = Color3.fromRGB(11, 15, 26),
	FondoBarra = Color3.fromRGB(14, 19, 34),
	FondoPanel = Color3.fromRGB(18, 24, 42),
	FondoTarjeta = Color3.fromRGB(12, 17, 30),
	Dorado = Color3.fromRGB(245, 190, 65),
	Cian = Color3.fromRGB(0, 230, 255),
	VerdeActivo = Color3.fromRGB(46, 204, 113),
	RojoPeligro = Color3.fromRGB(210, 55, 68),
	Ambar = Color3.fromRGB(245, 170, 45),
	BlancoTexto = Color3.fromRGB(245, 248, 255),
	TextoApagado = Color3.fromRGB(175, 188, 212),

	VelMaxVuelo = 180,
	RespuestaVuelo = 7,
	SuavizadoVuelo = 9,
	AlturaSobreCabeza = 4,
	AlturaCrucero = 55,
	AlturaCruceroSuelo = 140,
	DistanciaAscenso = 280,
	DistanciaSalto = 600,
	RadioLlegada = 14,
	TiempoAtasco = 2.2,
	LongitudRayo = 2000,
	AjusteFino = 1.5,

	RangoCombate = 13,
	ToleranciaNivel = 15,
	MargenMision = 8,
	IntervaloAtaque = 0.08,
	IntervaloHabilidad = 0.9,
	TeclasHabilidad = { "Z", "X", "C", "V" },
	IntervaloAsegurar = 0.7,

	IntervaloMapa = 4.0,
	LimiteEscaneo = 80000,
	LimiteObjetos = 80000,
	IntervaloFrutas = 2.0,

	AlcanceCofre = 14,
	AlcanceFruta = 12,
	AlcanceRaid = 22,
	DistanciaMision = 16,
	EsperaMision = 2.0,

	Armas = {
		Cuerpo = {
			Etiqueta = "Cuerpo a cuerpo (M1)",
			Tips = { "melee" },
			Claves = { "combat", "melee", "boxing", "black leg", "superhuman", "death step",
				"dragon talon", "godhuman", "electric claw", "dark step", "fishman karate",
				"sharkman karate", "sanguine art", "dragon breath" },
		},
		Espada = {
			Etiqueta = "Espada",
			Tips = { "sword", "blade" },
			Claves = { "sword", "blade", "saber", "cutlass", "katana", "rapier", "dark blade",
				"trident", "axe", "scythe", "spear", "scimitar", "bisento", "reaper", "staff" },
		},
		Fruta = {
			Etiqueta = "Fruta del Diablo",
			Tips = { "blox fruit", "fruit" },
			Claves = {},
		},
		Pistola = {
			Etiqueta = "Arma de fuego",
			Tips = { "gun" },
			Claves = { "gun", "pistol", "rifle", "bazooka", "cannon", "slingshot", "bow", "revolver" },
		},
	},
	OrdenArmas = { "Cuerpo", "Espada", "Fruta", "Pistola" },
	PalabrasPesca = { "fishing rod", "caña", "cana de pescar", "rod" },

	Jefes = {
		"gorilla king", "bobby", "saber expert", "fajita", "the strongest", "swan",
		"wysper", "thunder god", "cursed captain", "ghost captain", "darkbeard",
		"greybeard", "ice admiral", "cursed skeleton", "diamond", "jeremy", "sea king",
		"fishman lord", "rip indra", "stone", "yeti", "hydra", "kraken", "dough king",
		"longma", "soul reaper", "cake queen", "mammoth", "kitsune", "cyborg", "titan",
		"cursed pirate", "dream keeper", "dragon", "red head", "yellow beard",
	},

	Frutas = {
		["rocket"] = { "Rocket", "Común", "Comun" },
		["spin"] = { "Spin", "Común", "Comun" },
		["chop"] = { "Chop", "Común", "Comun" },
		["spring"] = { "Spring", "Común", "Comun" },
		["bomb"] = { "Bomb", "Común", "Comun" },
		["smoke"] = { "Smoke", "Común", "Comun" },
		["spike"] = { "Spike", "Común", "Comun" },
		["flame"] = { "Flame", "Común", "Comun" },
		["falcon"] = { "Falcon", "Poco común", "PocoComun" },
		["ice"] = { "Ice", "Poco común", "PocoComun" },
		["sand"] = { "Sand", "Poco común", "PocoComun" },
		["dark"] = { "Dark", "Poco común", "PocoComun" },
		["diamond"] = { "Diamond", "Poco común", "PocoComun" },
		["light"] = { "Light", "Poco común", "PocoComun" },
		["rubber"] = { "Rubber", "Poco común", "PocoComun" },
		["barrier"] = { "Barrier", "Poco común", "PocoComun" },
		["ghost"] = { "Ghost", "Poco común", "PocoComun" },
		["magma"] = { "Magma", "Poco común", "PocoComun" },
		["revive"] = { "Revive", "Poco común", "PocoComun" },
		["quake"] = { "Quake", "Rara", "Rara" },
		["buddha"] = { "Buddha", "Rara", "Rara" },
		["love"] = { "Love", "Rara", "Rara" },
		["spider"] = { "Spider", "Rara", "Rara" },
		["sound"] = { "Sound", "Rara", "Rara" },
		["phoenix"] = { "Phoenix", "Rara", "Rara" },
		["rumble"] = { "Rumble", "Rara", "Rara" },
		["paw"] = { "Paw", "Rara", "Rara" },
		["creation"] = { "Creation", "Rara", "Rara" },
		["portal"] = { "Portal", "Legendaria", "Legendaria" },
		["gravity"] = { "Gravity", "Legendaria", "Legendaria" },
		["blizzard"] = { "Blizzard", "Legendaria", "Legendaria" },
		["control"] = { "Control", "Legendaria", "Legendaria" },
		["venom"] = { "Venom", "Legendaria", "Legendaria" },
		["shadow"] = { "Shadow", "Legendaria", "Legendaria" },
		["pain"] = { "Pain", "Legendaria", "Legendaria" },
		["dragon"] = { "Dragon", "Mítica", "Mitica" },
		["leopard"] = { "Leopard", "Mítica", "Mitica" },
		["kitsune"] = { "Kitsune", "Mítica", "Mitica" },
		["mammoth"] = { "Mammoth", "Mítica", "Mitica" },
		["trex"] = { "T-Rex", "Mítica", "Mitica" },
		["dough"] = { "Dough", "Mítica", "Mitica" },
		["gas"] = { "Gas", "Mítica", "Mitica" },
		["yeti"] = { "Yeti", "Mítica", "Mitica" },
		["spirit"] = { "Spirit", "Mítica", "Mitica" },
		["eagle"] = { "Eagle", "Mítica", "Mitica" },
	},
	ColoresRareza = {
		Comun = Color3.fromRGB(235, 235, 235),
		PocoComun = Color3.fromRGB(90, 220, 120),
		Rara = Color3.fromRGB(90, 160, 255),
		Legendaria = Color3.fromRGB(190, 110, 255),
		Mitica = Color3.fromRGB(255, 70, 70),
	},

	Islas = {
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
		["factory"] = "Fábrica",
		["castle"] = "Castillo",
		["village"] = "Aldea",
		["cave"] = "Cueva",
		["ruins"] = "Ruinas",
		["temple"] = "Templo",
	},
}

local NOMBRE_INTERFAZ = "KAB_Hub_Interfaz"
local interfazPrevia = InterfazJugador:FindFirstChild(NOMBRE_INTERFAZ)
if interfazPrevia then interfazPrevia:Destroy() end

local EXCLUIR = (Enum.RaycastFilterType and Enum.RaycastFilterType.Exclude)
	or Enum.RaycastFilterType.Blacklist

local Conexiones, DegradadosLED = {}, {}

local function rastrear(c)
	table.insert(Conexiones, c)
	return c
end

local function limpiarConexiones(t)
	for _, v in ipairs(t) do
		if typeof(v) == "RBXScriptConnection" and v.Connected then v:Disconnect() end
	end
	table.clear(t)
end

local function esquina(padre, radio)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radio)
	c.Parent = padre
	return c
end

local function borde(padre, color, grosor, transparencia)
	local b = Instance.new("UIStroke")
	b.Color = color
	b.Thickness = grosor or 1.4
	b.Transparency = transparencia or 0
	b.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	b.Parent = padre
	return b
end

local function led(padre, rotacion)
	local d = Instance.new("UIGradient")
	d.Rotation = rotacion or 0
	d.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 245, 255)),
		ColorSequenceKeypoint.new(0.33, Color3.fromRGB(115, 95, 255)),
		ColorSequenceKeypoint.new(0.66, Color3.fromRGB(255, 50, 155)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 245, 255)),
	})
	d.Parent = padre
	table.insert(DegradadosLED, d)
	return d
end

local function animar(objeto, duracion, propiedades)
	local a = ServicioAnimacion:Create(objeto,
		TweenInfo.new(duracion, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), propiedades)
	a:Play()
	return a
end

local function normalizar(s)
	return (tostring(s or ""):lower():gsub("[^%a]", ""))
end

local function coincide(texto, lista)
	texto = tostring(texto or ""):lower()
	for _, k in ipairs(lista) do
		if texto:find(k, 1, true) then return true end
	end
	return false
end

local function traducirIsla(nombre)
	local bruto = tostring(nombre)
	return CONFIGURACION.Islas[bruto:lower()] or bruto
end

local function getChar()
	local c = Jugador.Character
	if not c then return nil, nil, nil end
	return c, c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
end

local function getRaiz(modelo)
	if not modelo then return nil end
	if modelo:IsA("BasePart") then return modelo end
	local h = modelo:FindFirstChildOfClass("Humanoid")
	if h and h.RootPart then return h.RootPart end
	return modelo.PrimaryPart or modelo:FindFirstChild("HumanoidRootPart")
		or modelo:FindFirstChildWhichIsA("BasePart")
end

local function esJugador(modelo)
	return ServicioJugadores:GetPlayerFromCharacter(modelo) ~= nil
end

local function paramsRayo()
	local p = RaycastParams.new()
	p.FilterType = EXCLUIR
	p.IgnoreWater = true
	local c = Jugador.Character
	p.FilterDescendantsInstances = c and { c } or {}
	return p
end

local function sueloEn(posicion)
	if not posicion then return nil end
	local origen = posicion + Vector3.new(0, CONFIGURACION.LongitudRayo, 0)
	local golpe = Espacio:Raycast(origen, Vector3.new(0, -CONFIGURACION.LongitudRayo * 2, 0), paramsRayo())
	return golpe and golpe.Position or nil
end

local function primerNumero(contenedor, claves)
	if not contenedor then return nil end
	for _, k in ipairs(claves) do
		local v = contenedor:FindFirstChild(k)
		if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then return v.Value end
	end
	return nil
end

local CLAVES_NIVEL = { "Level", "Nivel", "Lv", "Lvl" }

local cacheNivelJugador, tiempoNivelJugador = nil, 0

local function nivelJugador()
	local ahora = os.clock()
	if ahora - tiempoNivelJugador < 3 then return cacheNivelJugador end
	tiempoNivelJugador = ahora
	local nv = primerNumero(Jugador:FindFirstChild("Data"), CLAVES_NIVEL)
		or primerNumero(Jugador:FindFirstChild("leaderstats"), CLAVES_NIVEL)
	cacheNivelJugador = nv
	return nv
end

local function nivelDe(modelo)
	if not modelo then return nil end
	local v = modelo:FindFirstChild("Level")
	if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then return v.Value end
	local a = modelo:GetAttribute("Level")
	if typeof(a) == "number" then return a end
	return nil
end

local function masCercano(lista, posicion, obtenerPos, filtro)
	local mejor, mejorDist = nil, math.huge
	for _, e in ipairs(lista) do
		local p = obtenerPos(e)
		if p and (not filtro or filtro(e)) then
			local d = (p - posicion).Magnitude
			if d < mejorDist then mejor, mejorDist = e, d end
		end
	end
	return mejor, mejorDist
end

local function dispararPrompt(prompt)
	if not prompt or not prompt.Parent then return false end
	if type(fireproximityprompt) == "function" then
		return pcall(fireproximityprompt, prompt)
	end
	pcall(function()
		prompt:InputHoldBegin()
		task.delay((prompt.HoldDuration or 0) + 0.05, function()
			pcall(function() prompt:InputHoldEnd() end)
		end)
	end)
	return true
end

local function dispararClic(detector)
	if not detector or not detector.Parent then return false end
	if type(fireclickdetector) == "function" then
		return pcall(fireclickdetector, detector)
	end
	return pcall(function() detector:FireClick() end)
end

local function tocarParte(parte)
	local _, raiz = getChar()
	if not raiz or not parte or not parte.Parent then return end
	if type(firetouchinterest) == "function" then
		pcall(firetouchinterest, raiz, parte, 0)
		task.delay(0.06, function()
			if raiz.Parent and parte.Parent then
				pcall(firetouchinterest, raiz, parte, 1)
			end
		end)
	end
end

local function invocarF(...)
	local f = remotoF()
	if not f then return nil end
	local args = { ... }
	local ok, res = pcall(function() return f:InvokeServer(unpack(args)) end)
	if ok then return res end
	return nil
end

local function pulsarTecla(abajo, tecla)
	if GestorVirtual then
		pcall(function() GestorVirtual:SendKeyEvent(abajo, tecla, false, game) end)
		return
	end
	local fn = abajo and keypress or keyrelease
	if type(fn) == "function" then pcall(fn, tecla) end
end

local function obtenerArmas()
	local lista = {}
	local function recolectar(c)
		if not c then return end
		for _, h in ipairs(c:GetChildren()) do
			if h:IsA("Tool") and not coincide(h.Name, CONFIGURACION.PalabrasPesca) then
				table.insert(lista, h)
			end
		end
	end
	recolectar(Jugador.Character)
	recolectar(Jugador:FindFirstChild("Backpack"))
	return lista
end

local function clasificar(herramienta)
	local tip = tostring(herramienta.ToolTip or ""):lower()
	for clave, def in pairs(CONFIGURACION.Armas) do
		for _, t in ipairs(def.Tips) do
			if tip == t then return clave end
		end
	end
	local nombre = herramienta.Name:lower()
	for clave, def in pairs(CONFIGURACION.Armas) do
		if #def.Claves > 0 and coincide(nombre, def.Claves) then return clave end
	end
	return nil
end

local Estado = {
	Farmear = false, Cofres = false, Jefes = false, Raids = false,
	EspFrutas = false, RecogerFrutas = false, EspIslas = false,
	BloqueoCamara = false, Arma = nil, Herramienta = nil, AntiAFK = true,
}

local Nucleo = { Activo = true, Minimizado = false, IdBucle = 0 }

local Vuelo = {
	activo = false, bloqueado = false, destino = nil, ultimoDestino = nil, fijo = nil,
	pos = Vector3.zero, vel = Vector3.zero, dir = Vector3.new(0, 0, -1), velGuardada = nil,
}

local Combate = {
	Actual = nil, Herramienta = nil, UltimoAsegurar = 0,
	UltimoAtaque = 0, UltimaHabilidad = 0, IndiceHabilidad = 0,
}
local Mision = { Prompt = nil, Mob = nil, Estado = "", Actualizado = 0, Espera = 0 }
local Cofre = { Objeto = nil, Espera = 0 }
local Fruta = { Espera = 0 }
local Teletransporte = { Activo = false, Destino = nil }
local Esp = { carpetaIslas = nil, etiquetasIslas = {}, carpetaFrutas = nil, etiquetasFrutas = {} }
local Escaneo = { enemigos = {}, jefes = {}, cofres = {}, frutas = {}, islas = {}, misiones = {}, total = 0 }
local saqueados = setmetatable({}, { __mode = "k" })
local ultimaPosVuelo, tiempoAtasco = nil, 0

local islaElegida = nil
local Aviso = nil
local ponerAviso = function() end
local minimizarInterfaz, restaurarInterfaz, destruirInterfaz, soltarTodo
local refrescarDesplegable, refrescarArmas
--// ============================================================
--// PARTE 2/3 · detección · vuelo · combate · misiones · bucle
--// ============================================================

local function enemigoVivo(e)
	if not e or not e.Modelo or not e.Modelo.Parent then return false end
	local r = e.Raiz
	if not r or not r.Parent then return false end
	local h = e.Modelo:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.Health > 0
end

local function esJefeModelo(m)
	local nombre = normalizar(m.Name)
	for _, clave in ipairs(CONFIGURACION.Jefes) do
		local n = normalizar(clave)
		if nombre == n or nombre:find(n, 1, true) then return true end
	end
	return m:GetAttribute("Boss") ~= nil or m:FindFirstChild("Boss") ~= nil
end

local function nombreDeCofre(objeto)
	return tostring(objeto.Name):lower():find("chest", 1, true) ~= nil
end

local function datosFruta(nombre)
	local limpio = normalizar(nombre)
	if limpio:sub(-5) == "fruit" then limpio = limpio:sub(1, -6) end
	local exacto = CONFIGURACION.Frutas[limpio]
	if exacto then return exacto end
	for clave, datos in pairs(CONFIGURACION.Frutas) do
		if limpio:find(clave, 1, true) then return datos end
	end
	return nil
end

local function dentroDeJugador(objeto)
	for _, p in ipairs(ServicioJugadores:GetPlayers()) do
		if objeto:IsDescendantOf(p) then return true end
	end
	return false
end

local function dentroDeTienda(objeto)
	local actual, saltos = objeto.Parent, 0
	while actual and actual ~= Espacio and saltos < 5 do
		local n = normalizar(actual.Name)
		if n:find("shop", 1, true) or n:find("store", 1, true) or n:find("dealer", 1, true)
			or n:find("display", 1, true) then
			return true
		end
		actual = actual.Parent
		saltos += 1
	end
	return false
end

local function registrarCofre(lista, obj)
	local parte = obj:IsA("BasePart") and obj or getRaiz(obj)
	if not parte then return end
	table.insert(lista, {
		Objeto = obj, Parte = parte, Posicion = parte.Position,
		Prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true),
		Detector = obj:FindFirstChildWhichIsA("ClickDetector", true),
	})
end

local carpetaDetectada, tiempoDeteccion = nil, 0

local function humanosEn(contenedor, limite)
	local n = 0
	for _, hijo in ipairs(contenedor:GetChildren()) do
		if hijo:IsA("Model") and hijo:FindFirstChildOfClass("Humanoid") then
			n += 1
			if n >= limite then break end
		end
	end
	return n
end

local function carpetaEnemigos()
	if carpetaDetectada and carpetaDetectada.Parent then return carpetaDetectada end
	if os.clock() - tiempoDeteccion < 4 then return nil end
	tiempoDeteccion = os.clock()

	local fija = Espacio:FindFirstChild("Enemies") or Espacio:FindFirstChild("enemies")
	if fija and humanosEn(fija, 1) > 0 then
		carpetaDetectada = fija
		return fija
	end

	local mejor, mejorCuenta = nil, 0
	for _, obj in ipairs(Espacio:GetChildren()) do
		if obj:IsA("Folder") or obj:IsA("Model") then
			local c = humanosEn(obj, 4)
			if c > mejorCuenta then mejor, mejorCuenta = obj, c end
		end
	end
	if mejor and mejorCuenta >= 2 then
		carpetaDetectada = mejor
		return mejor
	end
	carpetaDetectada = nil
	return nil
end

local function armarRegistro(m)
	local h = m:FindFirstChildOfClass("Humanoid")
	local r = h and h.RootPart
	if not h or h.Health <= 0 or not r then return nil end
	return { Modelo = m, Raiz = r, Nivel = nivelDe(m), Nombre = m.Name }
end

local function escanearEnemigos()
	local lista = {}
	local carpeta = carpetaEnemigos()

	if carpeta then
		for _, m in ipairs(carpeta:GetChildren()) do
			if m:IsA("Model") and not esJugador(m) then
				local reg = armarRegistro(m)
				if reg then table.insert(lista, reg) end
			end
		end
		Escaneo.enemigos = lista
		return
	end

	local limite = CONFIGURACION.LimiteEscaneo or 60000
	local visitados = 0
	for _, m in ipairs(Espacio:GetDescendants()) do
		visitados += 1
		if visitados % 400 == 0 then task.wait() end
		if not Nucleo.Activo or visitados > limite then break end
		if m:IsA("Model") and not esJugador(m) then
			local reg = armarRegistro(m)
			if reg then table.insert(lista, reg) end
		end
	end
	Escaneo.enemigos = lista
	Escaneo.total = visitados
end

local function escanearJefes()
	local lista = {}
	local carpeta = carpetaEnemigos()
	if carpeta then
		for _, m in ipairs(carpeta:GetChildren()) do
			if m:IsA("Model") and not esJugador(m) and esJefeModelo(m) then
				local reg = armarRegistro(m)
				if reg then table.insert(lista, reg) end
			end
		end
	else
		for _, e in ipairs(Escaneo.enemigos) do
			if esJefeModelo(e.Modelo) then table.insert(lista, e) end
		end
	end
	Escaneo.jefes = lista
end

local function escanearObjetos()
	local cofres, frutas, vistos, visitados = {}, {}, {}, 0
	local limite = CONFIGURACION.LimiteObjetos or 60000
	local personaje = Jugador.Character

	for _, obj in ipairs(Espacio:GetDescendants()) do
		visitados += 1
		if visitados % 500 == 0 then task.wait() end
		if not Nucleo.Activo or visitados > limite then break end
		if vistos[obj] then continue end
		local clase = obj.ClassName

		if clase == "Model" and obj ~= personaje and not esJugador(obj) then
			if nombreDeCofre(obj) then
				vistos[obj] = true
				registrarCofre(cofres, obj)
			elseif not obj:FindFirstChildOfClass("Humanoid") then
				if not dentroDeJugador(obj) and not dentroDeTienda(obj) then
					local datos = datosFruta(obj.Name)
					local asa = datos and obj:FindFirstChild("Handle")
					if asa then
						vistos[obj] = true
						table.insert(frutas, {
							Objeto = obj, Parte = asa, Posicion = asa.Position,
							Mostrar = datos[1], Rareza = datos[2],
							Color = CONFIGURACION.ColoresRareza[datos[3]] or CONFIGURACION.BlancoTexto,
						})
					end
				end
			end
		elseif clase == "BasePart" and nombreDeCofre(obj) then
			vistos[obj] = true
			registrarCofre(cofres, obj)
		end
	end
	Escaneo.cofres, Escaneo.frutas = cofres, frutas
	Escaneo.total = visitados
end

local function escanearMisiones()
	local lista = {}
	local carpeta = Espacio:FindFirstChild("Islands")
	if not carpeta then Escaneo.misiones = lista return end
	for _, d in ipairs(carpeta:GetDescendants()) do
		if d:IsA("ProximityPrompt") and d.Name == "Quest" then
			local npc = d.Parent
			local isla = npc and npc.Parent
			local parte = npc and getRaiz(npc)
			if npc and parte then
				table.insert(lista, {
					Prompt = d, Npc = npc, Posicion = parte.Position,
					Nivel = nivelDe(npc) or nivelDe(isla) or 1,
					Mob = npc.Name,
				})
			end
		end
	end
	Escaneo.misiones = lista
end

local function escanearIslas()
	local lista = {}
	local carpeta = Espacio:FindFirstChild("Islands")
	if carpeta then
		for _, obj in ipairs(carpeta:GetChildren()) do
			local parte = getRaiz(obj)
			if parte then
				table.insert(lista, { Objeto = obj, Posicion = parte.Position, Mostrar = traducirIsla(obj.Name) })
			end
		end
	else
		for _, obj in ipairs(Espacio:GetChildren()) do
			if CONFIGURACION.Islas[tostring(obj.Name):lower()] then
				local parte = getRaiz(obj)
				if parte then
					table.insert(lista, { Objeto = obj, Posicion = parte.Position, Mostrar = traducirIsla(obj.Name) })
				end
			end
		end
	end
	table.sort(lista, function(a, b) return a.Mostrar:lower() < b.Mostrar:lower() end)
	Escaneo.islas = lista
end

local function escanearMapa()
	escanearEnemigos()
	escanearJefes()
	escanearObjetos()
	escanearMisiones()
	escanearIslas()
end

--// ---------- ESP ----------
local function limpiarEsp()
	for _, c in ipairs({ "carpetaIslas", "carpetaFrutas" }) do
		local carpeta = Esp[c]
		if carpeta then carpeta:Destroy() end
		Esp[c] = nil
	end
	Esp.etiquetasIslas, Esp.etiquetasFrutas = {}, {}
end

local function crearEtiqueta(texto, color, tamano)
	local ancla = Instance.new("Part")
	ancla.Anchored = true
	ancla.CanCollide = false
	ancla.CanQuery = false
	ancla.CanTouch = false
	ancla.Transparency = 1
	ancla.Size = Vector3.new(1, 1, 1)

	local globo = Instance.new("BillboardGui")
	globo.Size = UDim2.fromOffset(190, tamano or 34)
	globo.AlwaysOnTop = true
	globo.MaxDistance = 100000
	globo.Adornee = ancla
	globo.Parent = ancla

	local etiqueta = Instance.new("TextLabel")
	etiqueta.Size = UDim2.fromScale(1, 1)
	etiqueta.BackgroundTransparency = 1
	etiqueta.Font = Enum.Font.GothamBold
	etiqueta.TextSize = 12
	etiqueta.TextColor3 = color
	etiqueta.TextStrokeTransparency = 0.4
	etiqueta.Text = texto
	etiqueta.Parent = globo

	return ancla, etiqueta
end

local function asegurarCarpeta(nombre)
	local c = Instance.new("Folder")
	c.Name = nombre
	c.Parent = Espacio
	return c
end

local function actualizarEspIslas()
	if not Estado.EspIslas then return end
	local _, raiz = getChar()
	if not raiz then return end
	if not Esp.carpetaIslas then
		Esp.carpetaIslas = asegurarCarpeta("KAB_ESP_Islas")
		for _, isla in ipairs(Escaneo.islas) do
			local ancla, etiqueta = crearEtiqueta(isla.Mostrar .. "\n-- m", CONFIGURACION.Cian, 40)
			ancla.Parent = Esp.carpetaIslas
			table.insert(Esp.etiquetasIslas, { Ancla = ancla, Etiqueta = etiqueta, Isla = isla })
		end
	end
	for _, item in ipairs(Esp.etiquetasIslas) do
		if item.Ancla.Parent and item.Isla.Objeto.Parent then
			item.Ancla.CFrame = CFrame.new(item.Isla.Posicion)
			item.Etiqueta.Text = string.format("%s\n%.0f m", item.Isla.Mostrar,
				(item.Isla.Posicion - raiz.Position).Magnitude)
		end
	end
end

local function actualizarEspFrutas()
	if not Estado.EspFrutas then return end
	local _, raiz = getChar()
	if not raiz then return end
	if not Esp.carpetaFrutas then Esp.carpetaFrutas = asegurarCarpeta("KAB_ESP_Frutas") end
	local vigentes = {}
	for _, fruta in ipairs(Escaneo.frutas) do
		if fruta.Objeto.Parent then
			vigentes[fruta.Objeto] = true
			local registro = Esp.etiquetasFrutas[fruta.Objeto]
			if not registro then
				local ancla, etiqueta = crearEtiqueta("", fruta.Color, 30)
				ancla.Parent = Esp.carpetaFrutas
				registro = { Ancla = ancla, Etiqueta = etiqueta }
				Esp.etiquetasFrutas[fruta.Objeto] = registro
			end
			local pos = fruta.Parte.Position
			registro.Ancla.CFrame = CFrame.new(pos)
			registro.Etiqueta.Text = string.format("%s · %s · %.0f m", fruta.Mostrar,
				fruta.Rareza, (pos - raiz.Position).Magnitude)
		end
	end
	for objeto, registro in pairs(Esp.etiquetasFrutas) do
		if not vigentes[objeto] then
			registro.Ancla:Destroy()
			Esp.etiquetasFrutas[objeto] = nil
		end
	end
end

--// ---------- vuelo ----------
local function despegar()
	if Vuelo.activo then return end
	local personaje, raiz, hum = getChar()
	if not personaje or not raiz or not hum or hum.Health <= 0 then return end

	Vuelo.activo = true
	Vuelo.vel = Vector3.zero
	Vuelo.pos = raiz.Position
	Vuelo.destino = raiz.Position + Vector3.new(0, 6, 0)
	Vuelo.ultimoDestino = Vuelo.destino
	Vuelo.velGuardada = (hum.WalkSpeed > 0 and hum.WalkSpeed) or Vuelo.velGuardada or 16

	hum.PlatformStand = true
	hum.AutoRotate = false
	hum.WalkSpeed = 0
	for _, d in ipairs(personaje:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.Massless = true
		end
	end
	raiz.CanCollide = false
	raiz.Anchored = true
	raiz.AssemblyLinearVelocity = Vector3.zero
end

local function aterrizar()
	Vuelo.activo, Vuelo.bloqueado, Vuelo.destino, Vuelo.fijo = false, false, nil, nil
	Vuelo.ultimoDestino = nil
	Vuelo.vel = Vector3.zero

	local personaje, raiz, hum = getChar()
	if raiz then
		local suelo = sueloEn(raiz.Position)
		if suelo then
			raiz.CFrame = CFrame.new(suelo + Vector3.new(0, 3.5, 0))
		end
	end
	if personaje then
		for _, d in ipairs(personaje:GetDescendants()) do
			if d:IsA("BasePart") then
				d.CanCollide = true
				d.Massless = false
			end
		end
	end
	if raiz then
		raiz.CanCollide = true
		raiz.Anchored = false
		raiz.AssemblyLinearVelocity = Vector3.zero
		raiz.AssemblyAngularVelocity = Vector3.zero
	end
	if hum then
		hum.PlatformStand = false
		hum.AutoRotate = true
		local v = Vuelo.velGuardada or 16
		hum.WalkSpeed = (v > 0) and v or 16
		pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
	end
end

local function irA(posicion)
	local _, raiz = getChar()
	if raiz and (posicion - raiz.Position).Magnitude > CONFIGURACION.DistanciaSalto then
		Vuelo.pos = posicion + Vector3.new(0, 80, 0)
		raiz.CFrame = CFrame.new(Vuelo.pos, Vuelo.pos + Vuelo.dir)
		Vuelo.vel = Vector3.zero
	end
	Vuelo.destino = posicion
end

local function volarHasta(posicion, alturaExtra)
	if not Vuelo.activo then despegar() end
	irA(posicion + Vector3.new(0, alturaExtra or CONFIGURACION.AlturaSobreCabeza, 0))
end

rastrear(ServicioEjecucion.RenderStepped:Connect(function(dtBruto)
	if not Nucleo.Activo or not Vuelo.activo then return end
	local _, raiz, hum = getChar()
	if not raiz then return end
	if hum and hum.Health <= 0 then
		aterrizar()
		return
	end
	local dt = math.clamp(dtBruto, 0.008, 0.05)

	if Vuelo.bloqueado then
		if Vuelo.fijo then
			Vuelo.pos = Vuelo.fijo
			raiz.CFrame = CFrame.new(Vuelo.fijo, Vuelo.fijo + Vuelo.dir)
		end
		return
	end

	if not Vuelo.destino then
		Vuelo.vel = Vuelo.vel:Lerp(Vector3.zero, math.clamp(dt * 6, 0, 1))
		return
	end

	local delta = Vuelo.destino - Vuelo.pos
	local dist = delta.Magnitude

	if dist <= CONFIGURACION.AjusteFino then
		Vuelo.pos = Vuelo.destino
		Vuelo.vel = Vector3.zero
		raiz.CFrame = CFrame.lookAt(Vuelo.pos, Vuelo.pos + Vuelo.dir)
		return
	end

	local rapidez = math.clamp(dist * CONFIGURACION.RespuestaVuelo, 10, CONFIGURACION.VelMaxVuelo)
	if dist > CONFIGURACION.DistanciaAscenso then
		rapidez = math.min(rapidez, 150)
	elseif dist < 26 then
		rapidez = rapidez * math.max(dist / 26, 0.2)
	end

	local deseada = delta.Unit * rapidez
	Vuelo.vel = Vuelo.vel:Lerp(deseada, math.clamp(dt * CONFIGURACION.SuavizadoVuelo, 0, 1))
	if Vuelo.vel.Magnitude > CONFIGURACION.VelMaxVuelo then
		Vuelo.vel = Vuelo.vel.Unit * CONFIGURACION.VelMaxVuelo
	end

	Vuelo.pos = Vuelo.pos + Vuelo.vel * dt

	local plano = Vector3.new(Vuelo.vel.X, 0, Vuelo.vel.Z)
	if plano.Magnitude > 0.8 then
		Vuelo.dir = Vuelo.dir:Lerp(plano.Unit, math.clamp(dt * 6, 0, 1))
		Vuelo.dir = Vector3.new(Vuelo.dir.X, 0, Vuelo.dir.Z)
		if Vuelo.dir.Magnitude > 0.01 then Vuelo.dir = Vuelo.dir.Unit end
	end

	raiz.CFrame = CFrame.lookAt(Vuelo.pos, Vuelo.pos + Vuelo.dir)
end))

--// ---------- combate ----------
local function buscarHerramienta(tipo)
	local nombre = Estado.Herramienta
	if nombre then
		local personaje = Jugador.Character
		local h = personaje and personaje:FindFirstChild(nombre)
		if h and h:IsA("Tool") then return h end
		local mochila = Jugador:FindFirstChild("Backpack")
		h = mochila and mochila:FindFirstChild(nombre)
		if h and h:IsA("Tool") then return h end
	end
	local def = CONFIGURACION.Armas[tipo]
	if not def then return nil end
	for _, arma in ipairs(obtenerArmas()) do
		if clasificar(arma) == tipo then return arma end
	end
	return nil
end

local function asegurarHerramienta(forzar)
	local tipo = Estado.Arma
	local personaje, _, hum = getChar()
	if not tipo or not personaje then
		Combate.Herramienta = nil
		return nil
	end
	local equipada = personaje:FindFirstChildWhichIsA("Tool")
	if equipada and (clasificar(equipada) == tipo
		or (Estado.Herramienta and equipada.Name == Estado.Herramienta)) then
		Combate.Herramienta = equipada
		return equipada
	end
	local ahora = os.clock()
	if not forzar and ahora - Combate.UltimoAsegurar < CONFIGURACION.IntervaloAsegurar then
		return Combate.Herramienta
	end
	Combate.UltimoAsegurar = ahora
	local arma = buscarHerramienta(tipo)
	if arma and hum then
		pcall(function() hum:EquipTool(arma) end)
		task.wait()
		Combate.Herramienta = (arma.Parent == personaje) and arma or nil
		return Combate.Herramienta
	end
	Combate.Herramienta = nil
	return nil
end

local function atacar()
	local e = remotoE()
	if e then pcall(function() e:FireServer("Attack") end) end
	local h = Combate.Herramienta
	if h and h.Parent then pcall(function() h:Activate() end) end
end

local function habilidad()
	Combate.IndiceHabilidad = (Combate.IndiceHabilidad % #CONFIGURACION.TeclasHabilidad) + 1
	local tecla = Enum.KeyCode[CONFIGURACION.TeclasHabilidad[Combate.IndiceHabilidad]]
	if not tecla then return end
	pulsarTecla(true, tecla)
	task.delay(0.06, function() pulsarTecla(false, tecla) end)
end

local function alturaPara(distancia)
	if distancia > CONFIGURACION.DistanciaAscenso then return CONFIGURACION.AlturaCruceroSuelo end
	if distancia > 140 then return CONFIGURACION.AlturaCrucero end
	return CONFIGURACION.AlturaSobreCabeza
end

local function tickCombate(objetivo, etiqueta)
	if not enemigoVivo(objetivo) then return false end
	local _, raiz = getChar()
	if not raiz then return false end

	local pos = objetivo.Raiz.Position
	Combate.Actual = objetivo
	local dist = (pos - raiz.Position).Magnitude
	local altura = alturaPara(dist)

	irA(Vector3.new(pos.X, pos.Y + altura, pos.Z))
	Aviso = string.format("%s · %s%s · %.0f m", etiqueta, objetivo.Nombre,
		objetivo.Nivel and (" [Lv " .. objetivo.Nivel .. "]") or "", dist)

	if dist <= CONFIGURACION.RangoCombate then
		asegurarHerramienta()
		local ahora = os.clock()
		if ahora - Combate.UltimoAtaque >= CONFIGURACION.IntervaloAtaque then
			Combate.UltimoAtaque = ahora
			atacar()
		end
		if ahora - Combate.UltimaHabilidad >= CONFIGURACION.IntervaloHabilidad then
			Combate.UltimaHabilidad = ahora
			habilidad()
		end
	end
	return true
end

--// ---------- misiones ----------
local function estadoMision()
	local ahora = os.clock()
	if ahora - Mision.Actualizado < 1.2 then return Mision.Estado end
	Mision.Actualizado = ahora
	local res = invocarF("CheckQuest")
	if type(res) == "string" then
		Mision.Estado = res
	elseif type(res) == "table" then
		Mision.Estado = "InProgress"
		Mision.Mob = res.Mob or res[1] or Mision.Mob
	else
		Mision.Estado = ""
	end
	return Mision.Estado
end

local function misionDeMob(mob)
	if not mob then return nil end
	local buscado = normalizar(mob)
	for _, m in ipairs(Escaneo.misiones) do
		if normalizar(m.Mob):find(buscado, 1, true) then return m end
	end
	return nil
end

local function elegirMision()
	local miNivel = nivelJugador() or 1
	local mejor, mejorDif = nil, math.huge
	for _, m in ipairs(Escaneo.misiones) do
		local dif = math.abs(m.Nivel - miNivel)
		if m.Nivel <= miNivel + CONFIGURACION.MargenMision and dif < mejorDif then
			mejor, mejorDif = m, dif
		end
	end
	if mejor then return mejor end
	for _, m in ipairs(Escaneo.misiones) do
		local dif = math.abs(m.Nivel - miNivel)
		if dif < mejorDif then mejor, mejorDif = m, dif end
	end
	return mejor
end

local function tickMision(ahora, raiz)
	local estado = estadoMision()

	if estado == "Ready" or estado == "Reward" then
		local m = misionDeMob(Mision.Mob)
		if not m then return false end
		local dist = (m.Posicion - raiz.Position).Magnitude
		volarHasta(m.Posicion, alturaPara(dist))
		Aviso = string.format("Entregar misión · %.0f m", dist)
		if dist < CONFIGURACION.DistanciaMision then
			dispararPrompt(m.Prompt)
			if ahora >= Mision.Espera then
				Mision.Espera = ahora + CONFIGURACION.EsperaMision
				invocarF("Reward")
			end
		end
		return true
	end

	if estado == "InProgress" then
		local m = misionDeMob(Mision.Mob)
		if not m then return false end
		local dist = (m.Posicion - raiz.Position).Magnitude
		if dist < 300 then return false end
		volarHasta(m.Posicion, alturaPara(dist))
		Aviso = string.format("Zona de misión · %.0f m", dist)
		return true
	end

	if ahora < Mision.Espera then return true end
	local m = elegirMision()
	if not m then return false end
	Mision.Prompt, Mision.Mob = m.Prompt, m.Mob
	local dist = (m.Posicion - raiz.Position).Magnitude
	volarHasta(m.Posicion, alturaPara(dist))
	Aviso = string.format("Misión %s [Lv %d] · %.0f m", m.Mob, m.Nivel, dist)
	if dist < CONFIGURACION.DistanciaMision then
		dispararPrompt(m.Prompt)
		invocarF("StartQuest", m.Mob, m.Nivel)
		Mision.Espera = ahora + CONFIGURACION.EsperaMision
	end
	return true
end

local function elegirEnemigo(posicion)
	local miNivel = nivelJugador() or 1
	local mob = Mision.Mob and normalizar(Mision.Mob) or nil
	local mejor, mejorPuntaje
	for _, e in ipairs(Escaneo.enemigos) do
		if enemigoVivo(e) then
			local nivel = e.Nivel or miNivel
			local dif = math.abs(nivel - miNivel)
			local nombreOk = mob and normalizar(e.Nombre):find(mob, 1, true)
			if dif <= CONFIGURACION.ToleranciaNivel or nombreOk then
				local puntaje = (e.Raiz.Position - posicion).Magnitude + dif * 20
				if nombreOk then puntaje -= 150 end
				if not mejorPuntaje or puntaje < mejorPuntaje then
					mejor, mejorPuntaje = e, puntaje
				end
			end
		end
	end
	return mejor
end

local function patrullar(raiz)
	Aviso = "Sin objetivos · patrullando"
	if Vuelo.destino and (Vuelo.destino - raiz.Position).Magnitude > 60 then return end
	local base = raiz.Position
	if #Escaneo.islas > 0 then
		base = Escaneo.islas[math.random(#Escaneo.islas)].Posicion
	end
	local angulo = math.random() * math.pi * 2
	local punto = base + Vector3.new(math.cos(angulo), 0, math.sin(angulo)) * math.random(60, 200)
	local suelo = sueloEn(punto)
	irA(Vector3.new(punto.X, (suelo and suelo.Y or punto.Y) + CONFIGURACION.AlturaCrucero, punto.Z))
end

--// ---------- conductores ----------
local function tickFarmeo(ahora)
	local _, raiz = getChar()
	if not raiz then return end
	if not Vuelo.activo then despegar() end

	local enemigo = elegirEnemigo(raiz.Position)
	if enemigo and tickCombate(enemigo, "Farmeo") then return end

	if tickMision(ahora, raiz) then return end
	patrullar(raiz)
end

local function tickJefes(ahora)
	local _, raiz = getChar()
	if not raiz then return end
	if not Vuelo.activo then despegar() end

	local jefe = masCercano(Escaneo.jefes, raiz.Position, function(j) return j.Raiz.Position end, enemigoVivo)
	if jefe and tickCombate(jefe, "Jefe") then return end

	Aviso = "Sin jefes · barriendo el mapa"
	if not Vuelo.destino or (Vuelo.destino - raiz.Position).Magnitude < 40 then
		patrullar(raiz)
	end
end

local cacheRaid, tiempoRaid = nil, 0

local function buscarNpcRaid()
	if cacheRaid and cacheRaid.Prompt and cacheRaid.Prompt.Parent then return cacheRaid end
	if os.clock() - tiempoRaid < 10 then return cacheRaid end
	tiempoRaid = os.clock()
	for _, obj in ipairs(Espacio:GetDescendants()) do
		if obj:IsA("ProximityPrompt") then
			local n = normalizar(obj.Parent and obj.Parent.Name or obj.Name)
			if n:find("raid", 1, true) then
				local parte = obj.Parent and getRaiz(obj.Parent.Parent or obj.Parent)
				if parte then
					cacheRaid = { Prompt = obj, Posicion = parte.Position }
					return cacheRaid
				end
			end
		end
	end
	cacheRaid = nil
	return nil
end

local function tickRaids(ahora)
	local _, raiz = getChar()
	if not raiz then return end
	if not Vuelo.activo then despegar() end

	local npc = buscarNpcRaid()
	if npc then
		local dist = (npc.Posicion - raiz.Position).Magnitude
		volarHasta(npc.Posicion, alturaPara(dist))
		Aviso = string.format("Raid · %.0f m", dist)
		if dist < CONFIGURACION.AlcanceRaid and ahora >= Mision.Espera then
			Mision.Espera = ahora + 4
			invocarF("Raids", "Buy")
			dispararPrompt(npc.Prompt)
		end
		return
	end

	local enemigo = elegirEnemigo(raiz.Position)
	if enemigo and tickCombate(enemigo, "Raid") then return end
	patrullar(raiz)
end

local function tickCofres(ahora)
	local _, raiz = getChar()
	if not raiz then return end
	if not Vuelo.activo then despegar() end
	if ahora < Cofre.Espera then return end

	if Cofre.Objeto and (not Cofre.Objeto.Objeto.Parent or saqueados[Cofre.Objeto.Objeto]) then
		Cofre.Objeto = nil
	end
	if not Cofre.Objeto then
		Cofre.Objeto = masCercano(Escaneo.cofres, raiz.Position, function(c) return c.Posicion end,
			function(c) return c.Objeto.Parent ~= nil and not saqueados[c.Objeto] end)
	end

	local cofre = Cofre.Objeto
	if cofre then
		local dist = (cofre.Posicion - raiz.Position).Magnitude
		irA(cofre.Posicion + Vector3.new(0, 3, 0))
		Aviso = string.format("Cofre · %.0f m", dist)
		if dist < CONFIGURACION.AlcanceCofre then
			saqueados[cofre.Objeto] = true
			dispararPrompt(cofre.Prompt)
			dispararClic(cofre.Detector)
			tocarParte(cofre.Parte)
			Cofre.Objeto = nil
			Cofre.Espera = ahora + 0.4
		end
		return
	end
	Aviso = "Sin cofres · patrullando"
	patrullar(raiz)
end

local function tickFrutas(ahora)
	if not Estado.RecogerFrutas then return end
	local _, raiz = getChar()
	if not raiz or ahora < Fruta.Espera then return end
	local fruta = masCercano(Escaneo.frutas, raiz.Position, function(f) return f.Posicion end,
		function(f) return f.Objeto.Parent ~= nil end)
	if not fruta then return end
	local dist = (fruta.Posicion - raiz.Position).Magnitude
	if not Vuelo.activo then despegar() end
	irA(fruta.Posicion + Vector3.new(0, 2, 0))
	Aviso = string.format("Fruta %s · %.0f m", fruta.Mostrar, dist)
	if dist < CONFIGURACION.AlcanceFruta then
		tocarParte(fruta.Parte)
		dispararClic(fruta.Objeto:FindFirstChildWhichIsA("ClickDetector", true))
		Fruta.Espera = ahora + 1
	end
end

local function tickTeleport()
	local _, raiz = getChar()
	local destino = Teletransporte.Destino
	if not raiz or not destino then return end
	local dist = (destino - raiz.Position).Magnitude
	if dist > CONFIGURACION.RadioLlegada then
		volarHasta(destino, alturaPara(dist))
		Aviso = string.format("Viaje · %.0f m", dist)
		return
	end
	if not Vuelo.activo then despegar() end
	Vuelo.bloqueado = true
	Vuelo.fijo = destino + Vector3.new(0, 3, 0)
	Aviso = "Llegada · personaje bloqueado"
end

local function iniciarTeletransporte(isla)
	if not isla or not isla.Posicion then return false end
	local _, raiz = getChar()
	if not raiz then return false end
	local suelo = sueloEn(isla.Posicion) or isla.Posicion
	Teletransporte.Destino = suelo
	Teletransporte.Activo = true
	despegar()
	Vuelo.bloqueado = false
	Aviso = "Calculando ruta"
	return true
end

local function detenerTeletransporte()
	Teletransporte.Activo, Teletransporte.Destino = false, nil
	aterrizar()
	ponerAviso(nil)
end

--// ---------- bucle ----------
local function conductor()
	if Estado.Raids then return "raids" end
	if Teletransporte.Activo then return "teleport" end
	if Estado.Jefes then return "jefes" end
	if Estado.Farmear then return "farmeo" end
	if Estado.Cofres then return "cofres" end
	return nil
end

local siguiente = { enemigos = 0, jefes = 0, objetos = 0, misiones = 0 }
local ultimoTick = os.clock()
local ultimoError = nil

local function seguro(fn)
	local ok, err = pcall(fn)
	if not ok and err ~= ultimoError then
		warn("[KAB] " .. tostring(err))
		ultimoError = err
	end
end

local function cuerpo()
	local ahora = os.clock()
	ultimoTick = ahora
	local activo = conductor()

	if activo and activo ~= "teleport" and ahora >= siguiente.enemigos then
		siguiente.enemigos = ahora + 1.2
		seguro(escanearEnemigos)
	end
	if (Estado.Jefes or Estado.Raids) and ahora >= siguiente.jefes then
		siguiente.jefes = ahora + 2.0
		seguro(escanearJefes)
	end
	if (Estado.Cofres or Estado.EspFrutas or Estado.RecogerFrutas) and ahora >= siguiente.objetos then
		siguiente.objetos = ahora + 6.0
		seguro(escanearObjetos)
	end
	if ahora >= siguiente.misiones then
		siguiente.misiones = ahora + 8.0
		seguro(escanearMisiones)
		seguro(escanearIslas)
		if refrescarDesplegable and #Escaneo.islas > 0 then refrescarDesplegable() end
	end

	if Estado.EspIslas then seguro(actualizarEspIslas) end
	if Estado.EspFrutas then seguro(actualizarEspFrutas) end

	if activo ~= "teleport" and Vuelo.bloqueado then
		Vuelo.bloqueado, Vuelo.fijo = false, nil
	end

	if activo == "teleport" then
		tickTeleport()
	elseif activo == "raids" then
		tickRaids(ahora)
	elseif activo == "jefes" then
		tickJefes(ahora)
	elseif activo == "farmeo" then
		tickFarmeo(ahora)
	elseif activo == "cofres" then
		tickCofres(ahora)
	end

	if Estado.RecogerFrutas then tickFrutas(ahora) end

	if not activo then
		Combate.Actual = nil
		if Vuelo.activo then aterrizar() end
	end

	if Aviso then
		ponerAviso(Aviso)
		Aviso = nil
	end
end

local function iniciarBucle()
	Nucleo.IdBucle += 1
	local id = Nucleo.IdBucle
	task.spawn(function()
		ultimoTick = os.clock()
		while Nucleo.Activo and Nucleo.IdBucle == id do
			task.wait(0.1)
			seguro(cuerpo)
		end
	end)
end

local function iniciarVigilancia()
	task.spawn(function()
		while Nucleo.Activo do
			task.wait(1.5)
			if os.clock() - ultimoTick > 6 then
				ultimoTick = os.clock()
				iniciarBucle()
			end
		end
	end)
end

rastrear(ServicioEjecucion.Heartbeat:Connect(function(dt)
	if not Nucleo.Activo or not Vuelo.activo then return end
	local _, raiz = getChar()
	if not raiz or Vuelo.bloqueado then return end

	if Vuelo.destino ~= Vuelo.ultimoDestino then
		Vuelo.ultimoDestino = Vuelo.destino
		tiempoAtasco, ultimaPosVuelo = 0, raiz.Position
		return
	end

	if Vuelo.destino and (Vuelo.destino - raiz.Position).Magnitude > 25 then
		if ultimaPosVuelo and (raiz.Position - ultimaPosVuelo).Magnitude < 0.5 then
			tiempoAtasco += dt
		else
			tiempoAtasco = 0
		end
		if tiempoAtasco > CONFIGURACION.TiempoAtasco then
			tiempoAtasco = 0
			local salto = raiz.Position + Vector3.new(math.random(-80, 80), 40, math.random(-80, 80))
			Vuelo.pos = salto
			Vuelo.vel = Vector3.zero
			raiz.CFrame = CFrame.new(salto, salto + Vuelo.dir)
			Vuelo.destino = salto
			Vuelo.ultimoDestino = salto
		end
		ultimaPosVuelo = raiz.Position
	else
		tiempoAtasco, ultimaPosVuelo = 0, raiz.Position
	end
end))

rastrear(ServicioEjecucion.RenderStepped:Connect(function(dt)
	if not Nucleo.Activo or not Estado.BloqueoCamara then return end
	local cam = Espacio.CurrentCamera
	local objetivo = Combate.Actual
	if not cam or not objetivo or not enemigoVivo(objetivo) then return end
	local cabeza = objetivo.Modelo:FindFirstChild("Head")
	local punto = (cabeza and cabeza.Position or objetivo.Raiz.Position) + Vector3.new(0, 1.5, 0)
	cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, punto), math.clamp(dt * 8, 0, 1))
end))

rastrear(Jugador.CharacterAdded:Connect(function()
	task.wait(0.8)
	Combate.Herramienta, Combate.Actual = nil, nil
	Vuelo.activo, Vuelo.bloqueado, Vuelo.destino = false, false, nil
	local _, _, hum = getChar()
	if hum then hum.PlatformStand = false end
	if conductor() then despegar() end
end))

local function escanearTodo()
	escanearMapa()
end
--// ============================================================
--// PARTE 3/3 · pantalla de carga · diagnóstico · interfaz
--// ============================================================

local Interfaz = {}
local Pestanas, Interruptores = {}, {}
local ordenDiseno = 0

local crearPestana, crearEncabezado, crearTarjeta, crearInterruptor, crearSegmentado, crearDesplegable
local apagarOtros, seleccionarPestana
local DesplegableArmas, DesplegableIslas

local function informeMapa()
	local lineas = {}
	lineas[#lineas + 1] = string.format("hijos workspace: %d · descendientes: %d",
		#Espacio:GetChildren(), #Espacio:GetDescendants())

	for _, nombre in ipairs({ "Enemies", "Islands", "_WorldOrigin", "Map", "Chest", "Chests" }) do
		local obj = Espacio:FindFirstChild(nombre)
		if obj then
			local humanos = 0
			for _, h in ipairs(obj:GetChildren()) do
				if h:IsA("Model") and h:FindFirstChildOfClass("Humanoid") then humanos += 1 end
			end
			lineas[#lineas + 1] = string.format("%s: EXISTE, %d hijos, %d con Humanoid",
				nombre, #obj:GetChildren(), humanos)
		else
			lineas[#lineas + 1] = nombre .. ": no existe"
		end
	end

	local detectada = carpetaEnemigos()
	lineas[#lineas + 1] = "carpeta detectada: " .. (detectada and detectada.Name or "NINGUNA")

	for _, l in ipairs(lineas) do print("[KAB] " .. l) end
	return table.concat(lineas, "\n")
end

local function construir()
	local pantalla = Instance.new("ScreenGui")
	pantalla.Name = NOMBRE_INTERFAZ
	pantalla.ResetOnSpawn = false
	pantalla.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	pantalla.Parent = InterfazJugador
	Interfaz.Pantalla = pantalla

	local carga = Instance.new("Frame")
	carga.Size = UDim2.fromOffset(320, 150)
	carga.AnchorPoint = Vector2.new(0.5, 0.5)
	carga.Position = UDim2.fromScale(0.5, 0.5)
	carga.BackgroundColor3 = Color3.fromRGB(9, 13, 24)
	carga.BackgroundTransparency = 0.06
	carga.BorderSizePixel = 0
	carga.ZIndex = 100
	carga.Parent = pantalla
	Interfaz.Carga = carga
	esquina(carga, 12)
	led(borde(carga, Color3.new(1, 1, 1), 2, 0), 0)

	local cargaTitulo = Instance.new("TextLabel")
	cargaTitulo.Size = UDim2.new(1, -20, 0, 30)
	cargaTitulo.Position = UDim2.fromOffset(10, 14)
	cargaTitulo.BackgroundTransparency = 1
	cargaTitulo.Text = "KAB HUB DOMINA"
	cargaTitulo.TextColor3 = Color3.new(1, 1, 1)
	cargaTitulo.Font = Enum.Font.GothamBlack
	cargaTitulo.TextSize = 19
	cargaTitulo.ZIndex = 101
	cargaTitulo.Parent = carga
	led(cargaTitulo, 15)

	local cargaBarra = Instance.new("Frame")
	cargaBarra.Size = UDim2.new(1, -32, 0, 8)
	cargaBarra.Position = UDim2.fromOffset(16, 60)
	cargaBarra.BackgroundColor3 = Color3.fromRGB(24, 32, 50)
	cargaBarra.BorderSizePixel = 0
	cargaBarra.ZIndex = 101
	cargaBarra.Parent = carga
	esquina(cargaBarra, 4)

	local cargaRelleno = Instance.new("Frame")
	cargaRelleno.Size = UDim2.fromScale(0, 1)
	cargaRelleno.BackgroundColor3 = CONFIGURACION.Cian
	cargaRelleno.BorderSizePixel = 0
	cargaRelleno.ZIndex = 102
	cargaRelleno.Parent = cargaBarra
	esquina(cargaRelleno, 4)

	local cargaEstado = Instance.new("TextLabel")
	cargaEstado.Size = UDim2.new(1, -20, 0, 50)
	cargaEstado.Position = UDim2.fromOffset(10, 78)
	cargaEstado.BackgroundTransparency = 1
	cargaEstado.Text = "Iniciando..."
	cargaEstado.TextColor3 = CONFIGURACION.TextoApagado
	cargaEstado.Font = Enum.Font.GothamMedium
	cargaEstado.TextSize = 11
	cargaEstado.TextWrapped = true
	cargaEstado.TextYAlignment = Enum.TextYAlignment.Top
	cargaEstado.ZIndex = 101
	cargaEstado.Parent = carga
	Interfaz.CargaEstado = cargaEstado

	local function progreso(texto, avance)
		if cargaEstado.Parent then
			cargaEstado.Text = string.format("%s · %.0f%%", texto, avance * 100)
		end
		if cargaRelleno.Parent then
			animar(cargaRelleno, 0.15, { Size = UDim2.fromScale(avance, 1) })
		end
	end

	progreso("Iniciando", 0.06)
	task.wait(0.35)

	progreso("Revisando el mapa", 0.16)
	task.wait(0.1)
	local reporte = informeMapa()

	progreso("Buscando NPC", 0.28)
	task.wait(0.1)
	pcall(escanearEnemigos)
	progreso("Buscando objetos", 0.36)
	task.wait(0.1)
	pcall(escanearObjetos)
	pcall(escanearMisiones)
	pcall(escanearIslas)

	progreso("Detectando armas", 0.44)
	task.wait(0.08)

	local elegida
	for _, arma in ipairs(obtenerArmas()) do
		local categoria = clasificar(arma)
		if categoria then
			elegida = elegida or { categoria, arma.Name }
		end
	end
	if elegida then
		Estado.Arma, Estado.Herramienta = elegida[1], elegida[2]
	end

	progreso("Construyendo panel", 0.5)
	task.wait(0.08)

	local atenuador = Instance.new("Frame")
	atenuador.Size = UDim2.fromScale(1, 1)
	atenuador.BackgroundColor3 = Color3.new(0, 0, 0)
	atenuador.BackgroundTransparency = 0.4
	atenuador.BorderSizePixel = 0
	atenuador.Visible = false
	atenuador.Active = true
	atenuador.ZIndex = 90
	atenuador.Parent = pantalla
	Interfaz.Atenuador = atenuador

	local marco = Instance.new("Frame")
	marco.Size = UDim2.fromOffset(520, 340)
	marco.AnchorPoint = Vector2.new(0.5, 0.5)
	marco.Position = UDim2.fromScale(0.5, 0.5)
	marco.BackgroundColor3 = CONFIGURACION.AzulMarino
	marco.BorderSizePixel = 0
	marco.ClipsDescendants = true
	marco.Visible = false
	marco.Parent = pantalla
	Interfaz.Marco = marco
	esquina(marco, 14)
	led(borde(marco, Color3.new(1, 1, 1), 2.6, 0), 0)

	local escala = Instance.new("UIScale")
	escala.Scale = CONFIGURACION.EscalasTamano.Mediano
	escala.Parent = marco
	Interfaz.Escala = escala

	local fondo = Instance.new("ImageLabel")
	fondo.Size = UDim2.fromScale(1, 1)
	fondo.BackgroundTransparency = 1
	fondo.Image = CONFIGURACION.ImagenFondo
	fondo.ImageTransparency = CONFIGURACION.TransparenciaImagen
	fondo.ScaleType = Enum.ScaleType.Crop
	fondo.ZIndex = 1
	fondo.Parent = marco

	local capa = Instance.new("Frame")
	capa.Size = UDim2.fromScale(1, 1)
	capa.BackgroundColor3 = CONFIGURACION.AzulMarino
	capa.BackgroundTransparency = CONFIGURACION.TransparenciaCapa
	capa.BorderSizePixel = 0
	capa.ZIndex = 2
	capa.Parent = marco

	local barra = Instance.new("Frame")
	barra.Size = UDim2.new(1, 0, 0, 44)
	barra.BackgroundColor3 = Color3.fromRGB(9, 13, 24)
	barra.BackgroundTransparency = 0.2
	barra.BorderSizePixel = 0
	barra.ZIndex = 5
	barra.Parent = marco
	Interfaz.Barra = barra

	local divisor = Instance.new("Frame")
	divisor.Size = UDim2.new(1, 0, 0, 2)
	divisor.Position = UDim2.new(0, 0, 1, -2)
	divisor.BackgroundColor3 = Color3.new(1, 1, 1)
	divisor.BackgroundTransparency = 0.25
	divisor.BorderSizePixel = 0
	divisor.ZIndex = 5
	divisor.Parent = barra
	led(divisor, 0)

	local titulo = Instance.new("TextLabel")
	titulo.Size = UDim2.new(1, -150, 1, 0)
	titulo.Position = UDim2.fromOffset(16, 0)
	titulo.BackgroundTransparency = 1
	titulo.Text = CONFIGURACION.Titulo .. "  " .. CONFIGURACION.Version
	titulo.TextColor3 = Color3.new(1, 1, 1)
	titulo.Font = Enum.Font.GothamBlack
	titulo.TextSize = 17
	titulo.TextXAlignment = Enum.TextXAlignment.Left
	titulo.ZIndex = 6
	titulo.Parent = barra
	led(titulo, 20)

	local contenedorBotones = Instance.new("Frame")
	contenedorBotones.Size = UDim2.fromOffset(112, 30)
	contenedorBotones.AnchorPoint = Vector2.new(1, 0.5)
	contenedorBotones.Position = UDim2.new(1, -10, 0.5, 0)
	contenedorBotones.BackgroundTransparency = 1
	contenedorBotones.ZIndex = 6
	contenedorBotones.Parent = barra

	local filaBotones = Instance.new("UIListLayout")
	filaBotones.FillDirection = Enum.FillDirection.Horizontal
	filaBotones.HorizontalAlignment = Enum.HorizontalAlignment.Right
	filaBotones.VerticalAlignment = Enum.VerticalAlignment.Center
	filaBotones.Padding = UDim.new(0, 8)
	filaBotones.Parent = contenedorBotones

	local function botonBarra(texto, color, textoColor)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(30, 30)
		b.BackgroundColor3 = color
		b.BackgroundTransparency = 0.15
		b.Text = texto
		b.TextColor3 = textoColor
		b.Font = Enum.Font.GothamBold
		b.TextSize = 14
		b.AutoButtonColor = false
		b.ZIndex = 7
		b.Parent = contenedorBotones
		esquina(b, 8)
		borde(b, textoColor, 1, 0.45)
		return b
	end

	local botonSoltar = botonBarra("v", Color3.fromRGB(30, 70, 50), CONFIGURACION.VerdeActivo)
	Interfaz.BotonSoltar = botonSoltar
	local botonMin = botonBarra("-", CONFIGURACION.FondoPanel, CONFIGURACION.BlancoTexto)
	botonMin.TextSize = 20
	Interfaz.BotonMinimizar = botonMin
	local botonCerrar = botonBarra("X", CONFIGURACION.RojoPeligro, Color3.fromRGB(255, 130, 130))
	Interfaz.BotonCerrar = botonCerrar

	local aviso = Instance.new("Frame")
	aviso.Size = UDim2.new(1, -24, 0, 28)
	aviso.AnchorPoint = Vector2.new(0.5, 1)
	aviso.Position = UDim2.new(0.5, 0, 1, -8)
	aviso.BackgroundColor3 = Color3.fromRGB(32, 22, 12)
	aviso.BackgroundTransparency = 0.12
	aviso.BorderSizePixel = 0
	aviso.Visible = false
	aviso.ZIndex = 15
	aviso.Parent = marco
	esquina(aviso, 8)
	borde(aviso, CONFIGURACION.Ambar, 1.3, 0.1)

	local etiquetaAviso = Instance.new("TextLabel")
	etiquetaAviso.Size = UDim2.fromScale(1, 1)
	etiquetaAviso.BackgroundTransparency = 1
	etiquetaAviso.Text = ""
	etiquetaAviso.TextColor3 = CONFIGURACION.Ambar
	etiquetaAviso.Font = Enum.Font.GothamBold
	etiquetaAviso.TextSize = 12
	etiquetaAviso.ZIndex = 16
	etiquetaAviso.Parent = aviso

	local avisoUltimo = 0
	ponerAviso = function(texto)
		if texto == nil then
			aviso.Visible = false
			avisoUltimo = 0
			return
		end
		etiquetaAviso.Text = tostring(texto)
		aviso.Visible = true
		avisoUltimo = os.clock()
	end

	rastrear(ServicioEjecucion.Heartbeat:Connect(function()
		if aviso.Visible and avisoUltimo > 0 and os.clock() - avisoUltimo > 2 then
			aviso.Visible = false
			avisoUltimo = 0
		end
	end))

	local burbuja = Instance.new("TextButton")
	burbuja.Size = UDim2.fromOffset(CONFIGURACION.TamanoBurbuja, CONFIGURACION.TamanoBurbuja)
	burbuja.AnchorPoint = Vector2.new(0.5, 0.5)
	burbuja.Position = UDim2.new(0.07, 0, 0.22, 0)
	burbuja.BackgroundColor3 = CONFIGURACION.AzulMarino
	burbuja.Text = "HUB"
	burbuja.TextColor3 = Color3.new(1, 1, 1)
	burbuja.Font = Enum.Font.GothamBlack
	burbuja.TextSize = 14
	burbuja.AutoButtonColor = false
	burbuja.Visible = false
	burbuja.ZIndex = 95
	burbuja.Parent = pantalla
	Interfaz.Burbuja = burbuja
	esquina(burbuja, math.floor(CONFIGURACION.TamanoBurbuja / 2))
	led(borde(burbuja, Color3.new(1, 1, 1), 2.5, 0), 90)

	local angulo = 0
	rastrear(ServicioEjecucion.Heartbeat:Connect(function(dt)
		if #DegradadosLED == 0 then return end
		angulo = (angulo + dt * 95) % 360
		for i, d in ipairs(DegradadosLED) do
			if d and d.Parent then d.Rotation = (angulo + i * 25) % 360 end
		end
	end))

	minimizarInterfaz = function()
		if Nucleo.Minimizado then return end
		Nucleo.Minimizado = true
		atenuador.Visible = false
		marco.Visible = false
		burbuja.Visible = true
	end

	restaurarInterfaz = function()
		if not Nucleo.Minimizado then return end
		Nucleo.Minimizado = false
		burbuja.Visible = false
		marco.Visible = true
	end

	progreso("Preparando pestañas", 0.58)
	task.wait(0.06)

	local barraLateral = Instance.new("ScrollingFrame")
	barraLateral.Size = UDim2.new(0, 136, 1, -60)
	barraLateral.Position = UDim2.fromOffset(10, 50)
	barraLateral.BackgroundColor3 = CONFIGURACION.FondoBarra
	barraLateral.BackgroundTransparency = 0.34
	barraLateral.BorderSizePixel = 0
	barraLateral.ScrollBarThickness = 2
	barraLateral.AutomaticCanvasSize = Enum.AutomaticSize.Y
	barraLateral.ZIndex = 5
	barraLateral.Parent = marco
	esquina(barraLateral, 10)
	borde(barraLateral, Color3.fromRGB(90, 120, 180), 1, 0.6)

	local relleno = Instance.new("UIPadding")
	relleno.PaddingTop = UDim.new(0, 8)
	relleno.PaddingBottom = UDim.new(0, 8)
	relleno.PaddingLeft = UDim.new(0, 8)
	relleno.PaddingRight = UDim.new(0, 8)
	relleno.Parent = barraLateral

	local lista = Instance.new("UIListLayout")
	lista.Padding = UDim.new(0, 7)
	lista.SortOrder = Enum.SortOrder.LayoutOrder
	lista.Parent = barraLateral

	local contenedorPaginas = Instance.new("Frame")
	contenedorPaginas.Size = UDim2.new(1, -164, 1, -60)
	contenedorPaginas.Position = UDim2.fromOffset(154, 50)
	contenedorPaginas.BackgroundColor3 = CONFIGURACION.FondoPanel
	contenedorPaginas.BackgroundTransparency = 0.36
	contenedorPaginas.BorderSizePixel = 0
	contenedorPaginas.ClipsDescendants = true
	contenedorPaginas.ZIndex = 5
	contenedorPaginas.Parent = marco
	esquina(contenedorPaginas, 10)
	borde(contenedorPaginas, Color3.fromRGB(90, 120, 180), 1, 0.6)

	seleccionarPestana = function(nombre)
		for clave, datos in pairs(Pestanas) do
			local activa = clave == nombre
			datos.Pagina.Visible = activa
			animar(datos.Boton, 0.15, {
				BackgroundColor3 = activa and Color3.fromRGB(28, 42, 76) or Color3.fromRGB(16, 22, 38),
				BackgroundTransparency = activa and 0.1 or 0.35,
			})
			datos.Borde.Transparency = activa and 0.1 or 0.78
			datos.Etiqueta.TextColor3 = activa and CONFIGURACION.BlancoTexto or CONFIGURACION.TextoApagado
		end
	end

	local ordenPestana = 0
	crearPestana = function(nombre)
		ordenPestana += 1
		local boton = Instance.new("TextButton")
		boton.Size = UDim2.new(1, 0, 0, 36)
		boton.BackgroundColor3 = Color3.fromRGB(16, 22, 38)
		boton.BackgroundTransparency = 0.35
		boton.Text = ""
		boton.AutoButtonColor = false
		boton.LayoutOrder = ordenPestana
		boton.ZIndex = 6
		boton.Parent = barraLateral
		esquina(boton, 8)
		local linea = borde(boton, CONFIGURACION.Cian, 1.3, 0.78)

		local etiqueta = Instance.new("TextLabel")
		etiqueta.Size = UDim2.new(1, -16, 1, 0)
		etiqueta.Position = UDim2.fromOffset(10, 0)
		etiqueta.BackgroundTransparency = 1
		etiqueta.Text = nombre
		etiqueta.TextColor3 = CONFIGURACION.TextoApagado
		etiqueta.Font = Enum.Font.GothamBold
		etiqueta.TextSize = 13
		etiqueta.TextXAlignment = Enum.TextXAlignment.Left
		etiqueta.ZIndex = 7
		etiqueta.Parent = boton

		local pagina = Instance.new("ScrollingFrame")
		pagina.Size = UDim2.fromScale(1, 1)
		pagina.BackgroundTransparency = 1
		pagina.BorderSizePixel = 0
		pagina.ScrollBarThickness = 4
		pagina.ScrollBarImageColor3 = CONFIGURACION.Cian
		pagina.AutomaticCanvasSize = Enum.AutomaticSize.Y
		pagina.Visible = false
		pagina.ZIndex = 6
		pagina.Parent = contenedorPaginas

		local rellenoPagina = Instance.new("UIPadding")
		rellenoPagina.PaddingTop = UDim.new(0, 10)
		rellenoPagina.PaddingBottom = UDim.new(0, 36)
		rellenoPagina.PaddingLeft = UDim.new(0, 10)
		rellenoPagina.PaddingRight = UDim.new(0, 10)
		rellenoPagina.Parent = pagina

		local listaPagina = Instance.new("UIListLayout")
		listaPagina.Padding = UDim.new(0, 8)
		listaPagina.SortOrder = Enum.SortOrder.LayoutOrder
		listaPagina.Parent = pagina

		Pestanas[nombre] = { Boton = boton, Borde = linea, Etiqueta = etiqueta, Pagina = pagina }
		rastrear(boton.MouseButton1Click:Connect(function() seleccionarPestana(nombre) end))
		return pagina
	end

	crearEncabezado = function(padre, texto)
		ordenDiseno += 1
		local e = Instance.new("TextLabel")
		e.Size = UDim2.new(1, 0, 0, 18)
		e.BackgroundTransparency = 1
		e.Text = texto
		e.TextColor3 = CONFIGURACION.Dorado
		e.Font = Enum.Font.GothamBlack
		e.TextSize = 11
		e.TextXAlignment = Enum.TextXAlignment.Left
		e.LayoutOrder = ordenDiseno
		e.ZIndex = 7
		e.Parent = padre
		return e
	end

	crearTarjeta = function(padre, alto)
		ordenDiseno += 1
		local t = Instance.new("Frame")
		t.Size = UDim2.new(1, 0, 0, alto)
		t.BackgroundColor3 = CONFIGURACION.FondoTarjeta
		t.BackgroundTransparency = 0.22
		t.BorderSizePixel = 0
		t.LayoutOrder = ordenDiseno
		t.ZIndex = 7
		t.Parent = padre
		esquina(t, 10)
		local linea = borde(t, Color3.fromRGB(90, 120, 180), 1.1, 0.55)
		return t, linea
	end

	crearInterruptor = function(padre, tituloTexto, descripcionTexto, alCambiar)
		local tarjeta, linea = crearTarjeta(padre, 62)

		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -78, 0, 20)
		t.Position = UDim2.fromOffset(12, 9)
		t.BackgroundTransparency = 1
		t.Text = tituloTexto
		t.TextColor3 = CONFIGURACION.BlancoTexto
		t.Font = Enum.Font.GothamBold
		t.TextSize = 13
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.ZIndex = 8
		t.Parent = tarjeta

		local d = Instance.new("TextLabel")
		d.Size = UDim2.new(1, -78, 0, 24)
		d.Position = UDim2.fromOffset(12, 30)
		d.BackgroundTransparency = 1
		d.Text = descripcionTexto
		d.TextColor3 = CONFIGURACION.TextoApagado
		d.Font = Enum.Font.Gotham
		d.TextSize = 11
		d.TextWrapped = true
		d.TextXAlignment = Enum.TextXAlignment.Left
		d.ZIndex = 8
		d.Parent = tarjeta

		local palanca = Instance.new("TextButton")
		palanca.Size = UDim2.fromOffset(48, 24)
		palanca.AnchorPoint = Vector2.new(1, 0.5)
		palanca.Position = UDim2.new(1, -12, 0.5, 0)
		palanca.BackgroundColor3 = Color3.fromRGB(45, 55, 76)
		palanca.Text = ""
		palanca.AutoButtonColor = false
		palanca.ZIndex = 8
		palanca.Parent = tarjeta
		esquina(palanca, 12)

		local perilla = Instance.new("Frame")
		perilla.Size = UDim2.fromOffset(18, 18)
		perilla.AnchorPoint = Vector2.new(0, 0.5)
		perilla.Position = UDim2.new(0, 3, 0.5, 0)
		perilla.BackgroundColor3 = CONFIGURACION.BlancoTexto
		perilla.BorderSizePixel = 0
		perilla.ZIndex = 9
		perilla.Parent = palanca
		esquina(perilla, 9)

		local encendido = false
		local control = {}

		function control.Leer() return encendido end

		function control.Poner(valor, silencioso)
			encendido = valor and true or false
			animar(palanca, 0.16, {
				BackgroundColor3 = encendido and CONFIGURACION.VerdeActivo or Color3.fromRGB(45, 55, 76),
			})
			animar(perilla, 0.16, {
				Position = encendido and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			})
			linea.Color = encendido and CONFIGURACION.VerdeActivo or Color3.fromRGB(90, 120, 180)
			linea.Transparency = encendido and 0.15 or 0.55
			if not silencioso and alCambiar then alCambiar(encendido) end
		end

		rastrear(palanca.MouseButton1Click:Connect(function()
			control.Poner(not encendido, false)
		end))
		return control
	end

	crearSegmentado = function(padre, tituloTexto, opciones, alElegir)
		local tarjeta = crearTarjeta(padre, 80)

		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -24, 0, 22)
		t.Position = UDim2.fromOffset(12, 8)
		t.BackgroundTransparency = 1
		t.Text = tituloTexto
		t.TextColor3 = CONFIGURACION.BlancoTexto
		t.Font = Enum.Font.GothamBold
		t.TextSize = 12
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.ZIndex = 8
		t.Parent = tarjeta

		local fila = Instance.new("Frame")
		fila.Size = UDim2.new(1, -24, 0, 34)
		fila.Position = UDim2.fromOffset(12, 36)
		fila.BackgroundTransparency = 1
		fila.ZIndex = 8
		fila.Parent = tarjeta

		local listaFila = Instance.new("UIListLayout")
		listaFila.FillDirection = Enum.FillDirection.Horizontal
		listaFila.HorizontalAlignment = Enum.HorizontalAlignment.Center
		listaFila.Padding = UDim.new(0, 8)
		listaFila.Parent = fila

		local botones, api = {}, {}

		function api.Aplicar(clave, silencioso)
			for k, datos in pairs(botones) do
				local activo = k == clave
				animar(datos.Boton, 0.15, {
					BackgroundColor3 = activo and Color3.fromRGB(32, 62, 110) or Color3.fromRGB(22, 28, 46),
				})
				datos.Borde.Color = activo and CONFIGURACION.Cian or Color3.fromRGB(80, 100, 145)
				datos.Borde.Transparency = activo and 0.05 or 0.65
				datos.Boton.TextColor3 = activo and CONFIGURACION.BlancoTexto or CONFIGURACION.TextoApagado
			end
			if not silencioso and alElegir then alElegir(clave) end
		end

		for _, opcion in ipairs(opciones) do
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(0.333, -6, 1, 0)
			b.BackgroundColor3 = Color3.fromRGB(22, 28, 46)
			b.Text = opcion.Texto
			b.TextColor3 = CONFIGURACION.TextoApagado
			b.Font = Enum.Font.GothamBold
			b.TextSize = 12
			b.ZIndex = 9
			b.Parent = fila
			esquina(b, 8)
			local linea = borde(b, Color3.fromRGB(80, 100, 145), 1.2, 0.65)
			botones[opcion.Clave] = { Boton = b, Borde = linea }
			rastrear(b.MouseButton1Click:Connect(function() api.Aplicar(opcion.Clave, false) end))
		end

		api.Aplicar(opciones[1].Clave, true)
		return api
	end

	crearDesplegable = function(padre, marcador, alturaAbierta)
		ordenDiseno += 1
		local caja = Instance.new("Frame")
		caja.Size = UDim2.new(1, 0, 0, 38)
		caja.BackgroundColor3 = CONFIGURACION.FondoTarjeta
		caja.BackgroundTransparency = 0.2
		caja.BorderSizePixel = 0
		caja.ClipsDescendants = true
		caja.LayoutOrder = ordenDiseno
		caja.ZIndex = 7
		caja.Parent = padre
		esquina(caja, 9)
		borde(caja, CONFIGURACION.Cian, 1.1, 0.55)

		local cabecera = Instance.new("TextButton")
		cabecera.Size = UDim2.new(1, 0, 0, 38)
		cabecera.BackgroundTransparency = 1
		cabecera.Text = ""
		cabecera.ZIndex = 8
		cabecera.Parent = caja

		local tituloCaja = Instance.new("TextLabel")
		tituloCaja.Size = UDim2.new(1, -40, 1, 0)
		tituloCaja.Position = UDim2.fromOffset(12, 0)
		tituloCaja.BackgroundTransparency = 1
		tituloCaja.Text = marcador
		tituloCaja.TextColor3 = CONFIGURACION.BlancoTexto
		tituloCaja.Font = Enum.Font.GothamBold
		tituloCaja.TextSize = 12
		tituloCaja.TextXAlignment = Enum.TextXAlignment.Left
		tituloCaja.ZIndex = 9
		tituloCaja.Parent = cabecera

		local flecha = Instance.new("TextLabel")
		flecha.Size = UDim2.fromOffset(26, 38)
		flecha.Position = UDim2.new(1, -30, 0, 0)
		flecha.BackgroundTransparency = 1
		flecha.Text = "v"
		flecha.TextColor3 = CONFIGURACION.Dorado
		flecha.Font = Enum.Font.GothamBold
		flecha.TextSize = 12
		flecha.ZIndex = 9
		flecha.Parent = cabecera

		local listaOpc = Instance.new("ScrollingFrame")
		listaOpc.Size = UDim2.new(1, -12, 0, alturaAbierta - 46)
		listaOpc.Position = UDim2.fromOffset(6, 40)
		listaOpc.BackgroundTransparency = 1
		listaOpc.BorderSizePixel = 0
		listaOpc.ScrollBarThickness = 3
		listaOpc.AutomaticCanvasSize = Enum.AutomaticSize.Y
		listaOpc.ZIndex = 8
		listaOpc.Parent = caja

		local ordenLista = Instance.new("UIListLayout")
		ordenLista.Padding = UDim.new(0, 4)
		ordenLista.Parent = listaOpc

		local abierto, api = false, {}

		function api.PonerAbierto(valor)
			abierto = valor and true or false
			flecha.Text = abierto and "^" or "v"
			animar(caja, 0.18, { Size = UDim2.new(1, 0, 0, abierto and alturaAbierta or 38) })
		end

		function api.PonerTexto(texto)
			tituloCaja.Text = texto
		end

		function api.PonerOpciones(opciones)
			for _, hijo in ipairs(listaOpc:GetChildren()) do
				if hijo:IsA("TextButton") or hijo:IsA("TextLabel") then hijo:Destroy() end
			end
			if #opciones == 0 then
				local vacio = Instance.new("TextLabel")
				vacio.Size = UDim2.new(1, -6, 0, 26)
				vacio.BackgroundTransparency = 1
				vacio.Text = "Nada detectado"
				vacio.TextColor3 = CONFIGURACION.TextoApagado
				vacio.Font = Enum.Font.Gotham
				vacio.TextSize = 12
				vacio.TextXAlignment = Enum.TextXAlignment.Left
				vacio.ZIndex = 9
				vacio.Parent = listaOpc
				return
			end
			for _, item in ipairs(opciones) do
				local o = Instance.new("TextButton")
				o.Size = UDim2.new(1, -6, 0, 28)
				o.BackgroundColor3 = Color3.fromRGB(22, 30, 52)
				o.BackgroundTransparency = 0.2
				o.Text = "  " .. item.Texto
				o.TextColor3 = CONFIGURACION.BlancoTexto
				o.Font = Enum.Font.GothamMedium
				o.TextSize = 12
				o.TextXAlignment = Enum.TextXAlignment.Left
				o.ZIndex = 9
				o.Parent = listaOpc
				esquina(o, 6)
				rastrear(o.MouseButton1Click:Connect(function()
					api.PonerTexto(item.Texto)
					api.PonerAbierto(false)
					if item.AlElegir then item.AlElegir() end
				end))
			end
		end

		rastrear(cabecera.MouseButton1Click:Connect(function()
			api.PonerAbierto(not abierto)
		end))
		return api
	end

	apagarOtros = function(nombre)
		for clave, control in pairs(Interruptores) do
			if clave ~= nombre and control.Leer() then control.Poner(false) end
		end
	end

	progreso("Cargando farmeo", 0.66)
	task.wait(0.06)

	local pagina = crearPestana("Farmeo")
	crearEncabezado(pagina, "ESTADO EN VIVO")

	ordenDiseno += 1
	local estadoLabel = Instance.new("TextLabel")
	estadoLabel.Size = UDim2.new(1, 0, 0, 30)
	estadoLabel.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
	estadoLabel.BackgroundTransparency = 0.25
	estadoLabel.BorderSizePixel = 0
	estadoLabel.Font = Enum.Font.Code
	estadoLabel.TextSize = 10
	estadoLabel.TextColor3 = CONFIGURACION.TextoApagado
	estadoLabel.TextWrapped = true
	estadoLabel.TextXAlignment = Enum.TextXAlignment.Left
	estadoLabel.LayoutOrder = ordenDiseno
	estadoLabel.ZIndex = 7
	estadoLabel.Text = "Lv ? · Carp ? · NPC 0 · Jefes 0 · Cofres 0 · Frutas 0 · Islas 0 · Mis 0"
	estadoLabel.Parent = pagina
	esquina(estadoLabel, 6)

	local cuadros = 0
	rastrear(ServicioEjecucion.Heartbeat:Connect(function()
		if not estadoLabel.Parent then return end
		cuadros += 1
		if cuadros % 15 ~= 0 then return end
		local carpeta = carpetaEnemigos()
		estadoLabel.Text = string.format(
			"Lv %s · Carp %s · NPC %d · Jefes %d · Cofres %d · Frutas %d · Islas %d · Mis %d",
			tostring(nivelJugador() or "?"), carpeta and carpeta.Name or "NO",
			#Escaneo.enemigos, #Escaneo.jefes, #Escaneo.cofres,
			#Escaneo.frutas, #Escaneo.islas, #Escaneo.misiones)
	end))

	crearEncabezado(pagina, "ARMA DE COMBATE")

	DesplegableArmas = crearDesplegable(pagina, "Arma automática", 170)

	refrescarArmas = function()
		local opciones = {}
		for _, arma in ipairs(obtenerArmas()) do
			local categoria = clasificar(arma)
			if categoria then
				table.insert(opciones, {
					Texto = arma.Name,
					AlElegir = function()
						Estado.Arma, Estado.Herramienta = categoria, arma.Name
						Combate.Herramienta = nil
						Combate.UltimoAsegurar = 0
						asegurarHerramienta(true)
					end,
				})
			end
		end
		DesplegableArmas.PonerOpciones(opciones)
	end

	refrescarArmas()
	if elegida then
		DesplegableArmas.PonerTexto(elegida[2])
	else
		DesplegableArmas.PonerTexto("Sin armas en el inventario")
	end

	crearEncabezado(pagina, "FARMEO")

	local interruptorFarmeo
	interruptorFarmeo = crearInterruptor(pagina, "Farmeo por nivel",
		"Busca NPC de nivel parecido al tuyo y los mata volando sobre su cabeza.",
		function(encendido)
			if encendido and not Estado.Arma then
				ponerAviso("Elige un arma primero")
				interruptorFarmeo.Poner(false, true)
				return
			end
			if encendido then apagarOtros("Farmear") end
			Estado.Farmear = encendido
			Mision.Espera = 0
			if encendido then
				despegar()
				asegurarHerramienta(true)
				escanearEnemigos()
				escanearMisiones()
				ponerAviso("Farmeo activado")
			elseif not conductor() then
				aterrizar()
			end
		end)
	Interruptores.Farmear = interruptorFarmeo

	local interruptorCofres
	interruptorCofres = crearInterruptor(pagina, "Auto cofres",
		"Recorre el mapa volando y abre los cofres al llegar a ellos.",
		function(encendido)
			if encendido then apagarOtros("Cofres") end
			Estado.Cofres = encendido
			Cofre.Objeto, Cofre.Espera = nil, 0
			if encendido then
				despegar()
				escanearObjetos()
			elseif not conductor() then
				aterrizar()
			end
		end)
	Interruptores.Cofres = interruptorCofres

	progreso("Cargando jefes", 0.78)
	task.wait(0.06)

	pagina = crearPestana("Jefes y Raids")
	crearEncabezado(pagina, "JEFES")

	local interruptorJefes
	interruptorJefes = crearInterruptor(pagina, "Auto jefes",
		"Busca jefes reales en todo el mapa y los ataca.",
		function(encendido)
			if encendido and not Estado.Arma then
				ponerAviso("Elige un arma primero")
				interruptorJefes.Poner(false, true)
				return
			end
			if encendido then apagarOtros("Jefes") end
			Estado.Jefes = encendido
			if encendido then
				despegar()
				asegurarHerramienta(true)
				escanearEnemigos()
				escanearJefes()
			elseif not conductor() then
				aterrizar()
			end
		end)
	Interruptores.Jefes = interruptorJefes

	crearEncabezado(pagina, "RAIDS")

	local interruptorRaids
	interruptorRaids = crearInterruptor(pagina, "Auto raid",
		"Va al NPC de raid, compra la ficha y la inicia.",
		function(encendido)
			if encendido and not Estado.Arma then
				ponerAviso("Elige un arma primero")
				interruptorRaids.Poner(false, true)
				return
			end
			if encendido then apagarOtros("Raids") end
			Estado.Raids = encendido
			if encendido then
				despegar()
				asegurarHerramienta(true)
			elseif not conductor() then
				aterrizar()
			end
		end)
	Interruptores.Raids = interruptorRaids

	progreso("Cargando frutas", 0.87)
	task.wait(0.06)

	pagina = crearPestana("Frutas")
	crearEncabezado(pagina, "FRUTAS EN EL SUELO")

	crearInterruptor(pagina, "ESP de frutas",
		"Muestra solo frutas tiradas en el mapa, con rareza y distancia.",
		function(encendido)
			Estado.EspFrutas = encendido
			if encendido then
				escanearObjetos()
			elseif Esp.carpetaFrutas then
				Esp.carpetaFrutas:Destroy()
				Esp.carpetaFrutas = nil
				Esp.etiquetasFrutas = {}
			end
		end)

	crearInterruptor(pagina, "Recoger frutas",
		"Vuela y recoge las frutas detectadas en el mapa.",
		function(encendido)
			Estado.RecogerFrutas = encendido
			if encendido then escanearObjetos() end
		end)

	crearEncabezado(pagina, "ISLAS")

	crearInterruptor(pagina, "Resaltado de islas",
		"Muestra el nombre y la distancia de cada isla.",
		function(encendido)
			Estado.EspIslas = encendido
			if encendido then
				escanearIslas()
			elseif Esp.carpetaIslas then
				Esp.carpetaIslas:Destroy()
				Esp.carpetaIslas = nil
				Esp.etiquetasIslas = {}
			end
		end)

	progreso("Cargando teletransporte", 0.93)
	task.wait(0.06)

	pagina = crearPestana("Teletransporte")
	crearEncabezado(pagina, "DESTINO")

	DesplegableIslas = crearDesplegable(pagina, "Seleccionar isla...", 170)

	refrescarDesplegable = function()
		local opciones = {}
		for _, isla in ipairs(Escaneo.islas) do
			table.insert(opciones, {
				Texto = isla.Mostrar,
				AlElegir = function()
					islaElegida = isla
					if Teletransporte.Activo then iniciarTeletransporte(isla) end
				end,
			})
		end
		DesplegableIslas.PonerOpciones(opciones)
	end

	refrescarDesplegable()

	local interruptorTp
	interruptorTp = crearInterruptor(pagina, "Activar teletransporte",
		"Vuela a la isla elegida y te deja bloqueado en el suelo.",
		function(encendido)
			if encendido then
				if not islaElegida or not islaElegida.Objeto.Parent then
					ponerAviso("Elige una isla primero")
					interruptorTp.Poner(false, true)
					return
				end
				apagarOtros("Teletransporte")
				if not iniciarTeletransporte(islaElegida) then
					ponerAviso("No se pudo calcular la ruta")
					interruptorTp.Poner(false, true)
				end
			else
				detenerTeletransporte()
			end
		end)
	Interruptores.Teletransporte = interruptorTp

	progreso("Ajustes", 0.97)
	task.wait(0.06)

	pagina = crearPestana("Ajustes")
	crearEncabezado(pagina, "CÁMARA")

	crearInterruptor(pagina, "Bloqueo de cámara",
		"La cámara gira hacia el objetivo. Apágalo si prefieres moverla tú.",
		function(encendido) Estado.BloqueoCamara = encendido end)

	crearEncabezado(pagina, "TAMAÑO DE LA INTERFAZ")
	crearSegmentado(pagina, "Escala", {
		{ Clave = "Pequeno", Texto = "Pequeño" },
		{ Clave = "Mediano", Texto = "Mediano" },
		{ Clave = "Grande", Texto = "Grande" },
	}, function(clave)
		animar(Interfaz.Escala, 0.2, { Scale = CONFIGURACION.EscalasTamano[clave] or 1 })
	end)

	crearEncabezado(pagina, "DIAGNÓSTICO")
	ordenDiseno += 1
	local cajaInforme = Instance.new("TextLabel")
	cajaInforme.Size = UDim2.new(1, 0, 0, 120)
	cajaInforme.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
	cajaInforme.BackgroundTransparency = 0.25
	cajaInforme.BorderSizePixel = 0
	cajaInforme.Font = Enum.Font.Code
	cajaInforme.TextSize = 10
	cajaInforme.TextColor3 = CONFIGURACION.Cian
	cajaInforme.TextWrapped = true
	cajaInforme.TextXAlignment = Enum.TextXAlignment.Left
	cajaInforme.TextYAlignment = Enum.TextYAlignment.Top
	cajaInforme.LayoutOrder = ordenDiseno
	cajaInforme.ZIndex = 7
	cajaInforme.Text = reporte
	cajaInforme.Parent = pagina
	esquina(cajaInforme, 6)

	local function arrastrable(asa, destino, alTocar)
		local arrastrando, movido, entradaActiva, inicio, pixelInicial = false, false, nil, nil, nil
		local function vp()
			local cam = Espacio.CurrentCamera
			return cam and cam.ViewportSize or Vector2.new(1280, 720)
		end

		rastrear(asa.InputBegan:Connect(function(e)
			if e.UserInputType ~= Enum.UserInputType.MouseButton1
				and e.UserInputType ~= Enum.UserInputType.Touch then return end
			arrastrando, movido, entradaActiva = true, false, e
			inicio = e.Position
			local p, t = destino.Position, vp()
			pixelInicial = Vector2.new(p.X.Scale * t.X + p.X.Offset, p.Y.Scale * t.Y + p.Y.Offset)
		end))

		rastrear(ServicioEntrada.InputChanged:Connect(function(e)
			if not arrastrando or not destino.Parent then return end
			if e ~= entradaActiva and e.UserInputType ~= Enum.UserInputType.MouseMovement then return end
			local delta = e.Position - inicio
			if delta.Magnitude > 8 then movido = true end
			if not movido then return end
			local t = vp()
			local mitad = destino.AbsoluteSize * 0.5
			destino.Position = UDim2.fromOffset(
				math.clamp(pixelInicial.X + delta.X, mitad.X + 6, t.X - mitad.X - 6),
				math.clamp(pixelInicial.Y + delta.Y, mitad.Y + 6, t.Y - mitad.Y - 46)
			)
		end))

		rastrear(ServicioEntrada.InputEnded:Connect(function(e)
			if not arrastrando or e ~= entradaActiva then return end
			arrastrando, entradaActiva = false, nil
			if not movido and alTocar then alTocar() end
		end))
	end

	local cajaConfirmar = Instance.new("Frame")
	cajaConfirmar.Size = UDim2.fromOffset(315, 145)
	cajaConfirmar.AnchorPoint = Vector2.new(0.5, 0.5)
	cajaConfirmar.Position = UDim2.fromScale(0.5, 0.5)
	cajaConfirmar.BackgroundColor3 = Color3.fromRGB(15, 20, 34)
	cajaConfirmar.BorderSizePixel = 0
	cajaConfirmar.ZIndex = 91
	cajaConfirmar.Parent = atenuador
	esquina(cajaConfirmar, 12)
	led(borde(cajaConfirmar, Color3.new(1, 1, 1), 1.8, 0.1), 45)

	local mensaje = Instance.new("TextLabel")
	mensaje.Size = UDim2.new(1, -28, 0, 56)
	mensaje.Position = UDim2.fromOffset(14, 16)
	mensaje.BackgroundTransparency = 1
	mensaje.Text = "¿Cerrar el script?"
	mensaje.TextColor3 = CONFIGURACION.BlancoTexto
	mensaje.Font = Enum.Font.GothamSemibold
	mensaje.TextSize = 15
	mensaje.TextWrapped = true
	mensaje.ZIndex = 92
	mensaje.Parent = cajaConfirmar

	local botonSi = Instance.new("TextButton")
	botonSi.Size = UDim2.new(0.5, -20, 0, 38)
	botonSi.Position = UDim2.new(0, 14, 1, -52)
	botonSi.BackgroundColor3 = CONFIGURACION.RojoPeligro
	botonSi.Text = "Cerrar"
	botonSi.TextColor3 = CONFIGURACION.BlancoTexto
	botonSi.Font = Enum.Font.GothamBold
	botonSi.TextSize = 14
	botonSi.ZIndex = 92
	botonSi.Parent = cajaConfirmar
	esquina(botonSi, 8)
	Interfaz.BotonConfirmar = botonSi

	local botonNo = Instance.new("TextButton")
	botonNo.Size = UDim2.new(0.5, -20, 0, 38)
	botonNo.Position = UDim2.new(0.5, 6, 1, -52)
	botonNo.BackgroundColor3 = Color3.fromRGB(45, 55, 78)
	botonNo.Text = "Cancelar"
	botonNo.TextColor3 = CONFIGURACION.BlancoTexto
	botonNo.Font = Enum.Font.GothamBold
	botonNo.TextSize = 14
	botonNo.ZIndex = 92
	botonNo.Parent = cajaConfirmar
	esquina(botonNo, 8)
	Interfaz.BotonCancelar = botonNo

	soltarTodo = function()
		for _, control in pairs(Interruptores) do
			if control.Leer() then control.Poner(false) end
		end
		Teletransporte.Activo = false
		aterrizar()
		ponerAviso("Aterrizado · todo apagado")
	end

	destruirInterfaz = function()
		Nucleo.Activo = false
		limpiarConexiones(Conexiones)
		table.clear(DegradadosLED)
		limpiarEsp()
		aterrizar()
		pantalla:Destroy()
		getgenv().KAB_Destruir = nil
	end

	getgenv().KAB_Destruir = destruirInterfaz

	arrastrable(barra, marco, nil)
	arrastrable(burbuja, burbuja, restaurarInterfaz)

	rastrear(botonSoltar.MouseButton1Click:Connect(soltarTodo))
	rastrear(botonMin.MouseButton1Click:Connect(minimizarInterfaz))
	rastrear(botonCerrar.MouseButton1Click:Connect(function() atenuador.Visible = true end))
	rastrear(botonNo.MouseButton1Click:Connect(function() atenuador.Visible = false end))
	rastrear(botonSi.MouseButton1Click:Connect(destruirInterfaz))

	seleccionarPestana("Farmeo")

	progreso("Listo", 1)
	task.wait(0.45)

	local salida = animar(carga, 0.25, { BackgroundTransparency = 1 })
	salida.Completed:Wait()
	carga:Destroy()
	Interfaz.Carga = nil

	marco.Visible = true
	task.wait(0.05)
	ponerAviso("KAB HUB listo")
end

local ok, err = pcall(construir)
if not ok then
	warn("[KAB] interfaz: " .. tostring(err) .. "\n" .. debug.traceback())
	if Interfaz.Carga then Interfaz.Carga:Destroy() end
	Interfaz.Carga = nil
end

if Estado.AntiAFK and type(getconnections) == "function" then
	task.spawn(function()
		while Nucleo.Activo do
			task.wait(45)
			pcall(function()
				for _, c in pairs(getconnections(Jugador.Idled)) do c:Disable() end
				ServicioVirtual:CaptureController()
				ServicioVirtual:ClickButton2(Vector2.new())
			end)
		end
	end)
end

task.spawn(function()
	iniciarBucle()
	iniciarVigilancia()
end)
