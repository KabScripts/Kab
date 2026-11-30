--// ============================================================
--// KAB HUB v5.6 — EDICIÓN BLOX FRUITS
--// PARTE 1/10 · Guarda · servicios · configuración
--// ============================================================

if getgenv().KAB_Destruir then
	pcall(getgenv().KAB_Destruir)
	getgenv().KAB_Destruir = nil
end

local Jugadores = game:GetService("Players")
local ServicioEjecucion = game:GetService("RunService")
local ServicioAnimacion = game:GetService("TweenService")
local ServicioEntradaUsuario = game:GetService("UserInputService")
local AlmacenReplicado = game:GetService("ReplicatedStorage")
local UsuarioVirtual = game:GetService("VirtualUser")
local Espacio = workspace

local okVIM, VIM = pcall(game.GetService, game, "VirtualInputManager")
local GestorEntradaVirtual = okVIM and VIM or nil

repeat task.wait(0.1) until Jugadores.LocalPlayer
local JugadorLocal = Jugadores.LocalPlayer
local InterfazJugador = JugadorLocal:WaitForChild("PlayerGui")

local CONFIGURACION = {
	Titulo = "KAB HUB",
	Version = "v5.6",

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

	RespuestaVuelo = 9,
	GiroVuelo = 8,
	VelocidadMaximaVuelo = 185,
	AlturaVuelo = 6,
	AlturaSobreCabeza = 10,
	AlturaCrucero = 34,
	DistanciaDescenso = 150,
	LongitudRayo = 1400,
	DesfaseAterrizaje = 3.2,
	TamanoAura = 6.2,
	TexturaAura = "rbxassetid://5541532049",

	IntervaloClic = 0.03,
	IntervaloRefuerzo = 0.15,
	IntervaloHabilidad = 1.1,
	TeclasHabilidad = { "Z", "X", "C", "V" },
	BloqueoCamara = true,
	DesplazamientoApuntado = 1.5,
	VelocidadGiroCamara = 12,
	AutoMinimizar = true,
	TiempoAtascoVuelo = 2.5,

	Armas = {
		Cuerpo = {
			Etiqueta = "Cuerpo a cuerpo (M1)",
			Claves = { "combat", "melee", "boxing", "black leg", "superhuman", "death step",
				"dragon talon", "godhuman", "electric claw", "dark step", "fishman karate",
				"sharkman karate", "sanguine art" },
			Distancia = 13,
		},
		Espada = {
			Etiqueta = "Espada",
			Claves = { "sword", "blade", "saber", "cutlass", "katana", "rapier", "dark blade",
				"trident", "axe", "scythe", "spear", "scimitar", "bisento", "reaper" },
			Distancia = 15,
		},
		Fruta = {
			Etiqueta = "Fruta del Diablo",
			Claves = { "fruit" },
			Distancia = 36,
		},
		Pistola = {
			Etiqueta = "Arma de fuego",
			Claves = { "gun", "pistol", "rifle", "bazooka", "cannon", "slingshot", "bow", "revolver" },
			Distancia = 55,
		},
	},
	OrdenArmas = { "Cuerpo", "Espada", "Fruta", "Pistola" },

	LugaresMar = { [2753915549] = 1, [4442272183] = 2, [7449423635] = 3 },
	RadioMismaIsla = 700,

	ProfundidadJefes = 5,
	LimiteJefes = 14000,
	NombresJefe = {
		gorillaking = true,
		reygorila = true,
		bobby = true,
		stone = true,
		piedra = true,
		yeti = true,
		saberexpert = true,
		swan = true,
		cisne = true,
		fajita = true,
		wysper = true,
		thundergod = true,
		cursedcaptain = true,
		ghostcaptain = true,
		darkbeard = true,
		kraken = true,
		hydra = true,
		doughking = true,
		ripindra = true,
		longma = true,
		soulreaper = true,
		iceadmiral = true,
		cursedskeleton = true,
		greybeard = true,
		diamond = true,
		diamante = true,
		jeremy = true,
		seaking = true,
		fishmanlord = true,
		thestrongest = true,
		mammoth = true,
		mamut = true,
		cakequeen = true,
		reina = true,
	},

	SoloMismoNivel = false,
	ToleranciaNivel = 6,
	TiempoMision = 30,
	DistanciaMision = 20,

	Intervalos = { enemigos = 1.5, cofres = 3.5, islas = 6.0, portales = 4.0, jefes = 3.5, frutas = 3.0 },
	AlcanceCofre = 14,
	ListaNegraCofre = 40,
	BloqueoCofre = 2.5,

	RadioLlegada = 18,
	TiempoAtascado = 3.5,

	CarpetasMapa = { "Map", "Islands", "Island", "World" },
	CarpetasCofre = { "Chests", "Chest", "Treasure", "Treasures" },
	CarpetaEnemigos = "Enemies",

	NombresFabrica = { "factory", "fabrica" },

	ClavesNivel = { "Level", "Nivel", "Lv", "Lvl" },
	PalabrasCofre = { "chest", "cofre", "caja", "treasure", "tesoro", "baul" },
	PalabrasAbrir = { "open", "abrir", "loot", "recoger" },
	PalabrasRaid = { "raid", "portal", "dungeon", "mazmorra" },
	PalabrasIsla = { "island", "isla" },
	PalabrasHerramientaPesca = { "rod", "caña", "cana", "pesc", "fish" },
	PalabrasTienda = { "shop", "buy", "sell", "dealer", "trade", "store", "tienda", "comprar",
		"vender", "boat", "barco", "teacher", "maestro", "spawn" },

	RarezasFruta = {
		{ Nombre = "Común", Color = Color3.fromRGB(235, 235, 235),
			Claves = { "rocket", "spin", "chop", "spring", "bomb", "smoke", "spike", "flame" } },
		{ Nombre = "Poco común", Color = Color3.fromRGB(90, 220, 120),
			Claves = { "falcon", "ice", "sand", "dark", "diamond", "light", "rubber", "barrier", "ghost", "magma", "revive" } },
		{ Nombre = "Rara", Color = Color3.fromRGB(90, 160, 255),
			Claves = { "quake", "buddha", "love", "spider", "sound", "phoenix", "rumble", "paw", "creation" } },
		{ Nombre = "Legendaria", Color = Color3.fromRGB(190, 110, 255),
			Claves = { "portal", "gravity", "dough", "shadow", "blizzard", "control", "venom", "pain" } },
		{ Nombre = "Mítica", Color = Color3.fromRGB(255, 70, 70),
			Claves = { "dragon", "leopard", "kitsune", "mammoth", "trex", "gas", "yeti", "spirit", "eagle" } },
	},
}

local IdMar = CONFIGURACION.LugaresMar[game.PlaceId] or 1
--// ============================================================
--// PARTE 2/10 · Traducciones · utilidades base
--// ============================================================

local ISLAS_ES = {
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
	["island"] = "Isla",
	["cave"] = "Cueva",
	["ruins"] = "Ruinas",
	["temple"] = "Templo",
}

local ISLAS_NORMALIZADAS = {}
for en, es in pairs(ISLAS_ES) do
	ISLAS_NORMALIZADAS[(en:gsub("[%s_%-]", ""))] = es
end

local function traducirIsla(nombre)
	local bruto = tostring(nombre)
	local exacto = ISLAS_ES[bruto:lower()]
	if exacto then return exacto end

	local clave = bruto:lower():gsub("[%s_%-]", "")
	local hallado = ISLAS_NORMALIZADAS[clave]
	if hallado then return hallado end

	hallado = ISLAS_NORMALIZADAS[clave:gsub("%d+$", "")]
	if hallado then return hallado end

	local mejorClave, mejorLargo = nil, 4
	for k in pairs(ISLAS_NORMALIZADAS) do
		if #k > mejorLargo and clave:find(k, 1, true) then
			mejorClave, mejorLargo = k, #k
		end
	end
	if mejorClave then return ISLAS_NORMALIZADAS[mejorClave] end

	return bruto
end

local NOMBRE_INTERFAZ = "KAB_HUB_StudioGui"
local interfazPrevia = InterfazJugador:FindFirstChild(NOMBRE_INTERFAZ)
if interfazPrevia then interfazPrevia:Destroy() end

local Interfaz = {}
local refrescarDesplegable

local EXCLUIR_RAYO = (Enum.RaycastFilterType and Enum.RaycastFilterType.Exclude)
	or Enum.RaycastFilterType.Blacklist

local Conexiones, DegradadosLED = {}, {}
local function rastrear(c) table.insert(Conexiones, c) return c end

local function limpiarTodo(t)
	for _, v in ipairs(t) do
		if typeof(v) == "RBXScriptConnection" and v.Connected then v:Disconnect() end
	end
	table.clear(t)
end

local function agregarEsquina(padre, radio)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radio)
	c.Parent = padre
	return c
end

local function agregarBorde(padre, color, grosor, transparencia)
	local b = Instance.new("UIStroke")
	b.Color = color
	b.Thickness = grosor or 1.5
	b.Transparency = transparencia or 0
	b.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	b.Parent = padre
	return b
end

local function adjuntarLED(padre, rotacion)
	local d = Instance.new("UIGradient")
	d.Rotation = rotacion or 0
	d.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 245, 255)),
		ColorSequenceKeypoint.new(0.25, Color3.fromRGB(115, 95, 255)),
		ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 50, 155)),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(255, 195, 50)),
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

local function coincide(texto, lista)
	texto = tostring(texto or ""):lower()
	for _, k in ipairs(lista) do
		if texto:find(k, 1, true) then return true end
	end
	return false
end

local function obtenerPersonaje()
	local p = JugadorLocal.Character
	if not p then return nil, nil, nil end
	return p, p:FindFirstChild("HumanoidRootPart"), p:FindFirstChildOfClass("Humanoid")
end

local function esJugador(modelo)
	return Jugadores:GetPlayerFromCharacter(modelo) ~= nil
end

local function obtenerRaiz(modelo)
	local hum = modelo:FindFirstChildOfClass("Humanoid")
	return (hum and hum.RootPart) or modelo:FindFirstChild("HumanoidRootPart") or modelo.PrimaryPart
end

local function primerNumero(contenedor, claves)
	if not contenedor then return nil end
	for _, k in ipairs(claves) do
		local v = contenedor:FindFirstChild(k)
		if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then return v.Value end
	end
	return nil
end

local function analizarNivel(texto)
	if not texto then return nil end
	local t = tostring(texto):lower()
	local n = t:match("lvl?%.?%s*:?%s*(%d+)")
		or t:match("nivel%.?%s*:?%s*(%d+)")
		or t:match("%[(%d+)%]")
		or t:match("^%s*(%d+)%s*$")
	return n and tonumber(n) or nil
end

local function normalizarNombre(s)
	return (tostring(s or ""):lower():gsub("[^%a]", ""))
end

local function crearParamsRayo(ignorarAgua)
	local p = RaycastParams.new()
	p.FilterType = EXCLUIR_RAYO
	p.IgnoreWater = ignorarAgua ~= false
	local personaje = JugadorLocal.Character
	p.FilterDescendantsInstances = personaje and { personaje } or {}
	return p
end
--// ============================================================
--// PARTE 3/10 · Estado · entrada · nivel
--// ============================================================

local Estado = {
	Farmear = false,
	Cofres = false,
	Jefes = false,
	Raids = false,
	Resaltado = false,
	Frutas = false,
	BloqueoCamara = true,
	ModoEntrada = "auto",
	Arma = nil,
	Herramienta = nil,
}

local Escaneo = {
	enemigos = {},
	dadores = {},
	cofres = {},
	portales = {},
	islas = {},
	jefes = {},
	frutas = {},
	claveIslas = "",
}

local Nucleo = { Activo = true, Minimizado = false, IdBucle = 0 }

local Entrada = { modo = "pc" }

local function detectarModo()
	if Estado.ModoEntrada == "movil" then return "movil" end
	if Estado.ModoEntrada == "pc" then return "pc" end
	if ServicioEntradaUsuario.TouchEnabled and not ServicioEntradaUsuario.KeyboardEnabled then
		return "movil"
	end
	return "pc"
end

Entrada.modo = detectarModo()

local function esMovil()
	return Entrada.modo == "movil"
end

local function clicPantalla(x, y)
	if esMovil() then
		pcall(function() UsuarioVirtual:ClickButton1(Vector2.new(x, y)) end)
	end
	if GestorEntradaVirtual then
		pcall(function() GestorEntradaVirtual:SendMouseButtonEvent(x, y, 0, true, game, 1) end)
		pcall(function() GestorEntradaVirtual:SendMouseButtonEvent(x, y, 0, false, game, 1) end)
	end
end

local function pulsarTecla(abajo, tecla)
	if GestorEntradaVirtual then
		pcall(function() GestorEntradaVirtual:SendKeyEvent(abajo, tecla, false, game) end)
		return
	end
	local fn = abajo and keypress or keyrelease
	if type(fn) == "function" then pcall(fn, tecla) end
end

local cacheNivelJugador, tiempoNivelJugador = nil, 0

local function leerNivelJugador()
	local datos = JugadorLocal:FindFirstChild("Data")
	local nv = primerNumero(datos, CONFIGURACION.ClavesNivel)
	if nv then return nv end

	local marcador = JugadorLocal:FindFirstChild("leaderstats")
	nv = primerNumero(marcador, CONFIGURACION.ClavesNivel)
	if nv then return nv end

	local atributo = JugadorLocal:GetAttribute("Level")
	if typeof(atributo) == "number" then return atributo end
	return nil
end

local function obtenerNivelJugador()
	local ahora = os.clock()
	if ahora - tiempoNivelJugador < 2 then return cacheNivelJugador end
	tiempoNivelJugador = ahora
	cacheNivelJugador = leerNivelJugador()
	return cacheNivelJugador
end

local function bandaDeNivel(nivel)
	if not nivel or nivel <= 0 then return 10 end
	return math.min(math.max(math.floor(nivel * 0.05), 10), 60)
end
--// ============================================================
--// PARTE 4/10 · Nivel · prompts · raycast · recorrido
--// ============================================================

local TIEMPO_NIVEL = 20
local cacheNivel = setmetatable({}, { __mode = "k" })

local function leerNivelEnemigo(modelo)
	local valor = modelo:FindFirstChild("Level")
	if valor and (valor:IsA("IntValue") or valor:IsA("NumberValue")) then return valor.Value end

	local atributo = modelo:GetAttribute("Level")
	if typeof(atributo) == "number" then return atributo end

	local cabeza = modelo:FindFirstChild("Head")
	if cabeza then
		local atributoCabeza = cabeza:GetAttribute("Level")
		if typeof(atributoCabeza) == "number" then return atributoCabeza end
	end

	local directo = analizarNivel(modelo.Name)
	if directo then return directo end

	local mejor, respaldo
	local presupuesto = 90

	local function revisar(contenedor)
		for _, d in ipairs(contenedor:GetDescendants()) do
			presupuesto -= 1
			if presupuesto <= 0 then return end
			if d:IsA("TextLabel") then
				local nm = d.Name:lower()
				if nm:find("level", 1, true) or nm:find("nivel", 1, true) or nm == "lv" or nm == "lvl" then
					local v = analizarNivel(d.Text)
					if v then mejor = v return end
				elseif not respaldo then
					local v = analizarNivel(d.Text)
					if v then respaldo = v end
				end
			end
		end
	end

	if cabeza then revisar(cabeza) end
	if not mejor and presupuesto > 0 then revisar(modelo) end
	if not mejor then mejor = respaldo end

	if not mejor then
		local hum = modelo:FindFirstChildOfClass("Humanoid")
		if hum and hum.MaxHealth > 0 then
			mejor = math.max(1, math.floor(hum.MaxHealth / 12.5))
		end
	end

	return mejor
end

local function obtenerNivelEnemigo(modelo, forzar)
	local registro = cacheNivel[modelo]
	local ahora = os.clock()
	if registro and not forzar and (ahora - registro.t) < TIEMPO_NIVEL then return registro.v end
	local nivel = leerNivelEnemigo(modelo)
	cacheNivel[modelo] = { v = nivel, t = ahora }
	return nivel
end

local TIEMPO_PROMPT = 5
local cachePrompt = setmetatable({}, { __mode = "k" })

local function obtenerPrompt(modelo)
	local registro = cachePrompt[modelo]
	local ahora = os.clock()
	if registro and (ahora - registro.t) < TIEMPO_PROMPT then return registro.v end
	local hallado
	for _, d in ipairs(modelo:GetDescendants()) do
		if d:IsA("ProximityPrompt") then hallado = d break end
	end
	cachePrompt[modelo] = { v = hallado, t = ahora }
	return hallado
end

local function obtenerDetectorClic(modelo)
	return modelo:FindFirstChildWhichIsA("ClickDetector", true)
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

local function masCercano(lista, posicion, obtenerPos, filtro)
	local mejor, mejorDistancia = nil, math.huge
	for _, e in ipairs(lista) do
		local p = obtenerPos(e)
		if p and (not filtro or filtro(e)) then
			local d = (p - posicion).Magnitude
			if d < mejorDistancia then mejor, mejorDistancia = e, d end
		end
	end
	return mejor, mejorDistancia
end

local function posicionObjeto(objeto)
	if objeto:IsA("BasePart") then return objeto.Position end
	local raiz = obtenerRaiz(objeto)
	if raiz then return raiz.Position end
	local parte = objeto:FindFirstChildWhichIsA("BasePart", true)
	if parte then return parte.Position end
	local ok, caja = pcall(function() return objeto:GetBoundingBox() end)
	if ok and caja then return caja.Position end
	return nil
end

local function sueloEn(posicion)
	local params = crearParamsRayo(true)
	local origen = posicion + Vector3.new(0, CONFIGURACION.LongitudRayo, 0)
	local golpe = Espacio:Raycast(origen, Vector3.new(0, -CONFIGURACION.LongitudRayo * 2, 0), params)
	if golpe then return golpe.Position end
	return nil
end

local function estaEnSuelo(posicion, alcance)
	local params = crearParamsRayo(true)
	local distancia = alcance or 15
	local golpe = Espacio:Raycast(posicion + Vector3.new(0, 2, 0), Vector3.new(0, -distancia, 0), params)
	return golpe ~= nil
end

local function fuentesDelMapa()
	local fuentes = {}
	for _, nombre in ipairs(CONFIGURACION.CarpetasMapa) do
		local f = Espacio:FindFirstChild(nombre)
		if f then table.insert(fuentes, f) end
	end
	if #fuentes == 0 then table.insert(fuentes, Espacio) end
	return fuentes
end

local function escaneoProfundo(raiz, profundidadMax, limite, fn)
	local cola = { { raiz, 0 } }
	local i, visitados = 1, 0
	while cola[i] do
		local inst, profundidad = cola[i][1], cola[i][2]
		i += 1
		visitados += 1
		if visitados > (limite or 3000) then return end
		if inst ~= raiz then fn(inst, profundidad) end
		if profundidad < profundidadMax then
			for _, hijo in ipairs(inst:GetChildren()) do
				if hijo:IsA("Model") or hijo:IsA("Folder") or hijo:IsA("Tool") then
					table.insert(cola, { hijo, profundidad + 1 })
				end
			end
		end
	end
end
--// ============================================================
--// PARTE 5/10 · Escaneo de enemigos · jefes · cofres · frutas
--// ============================================================

local function textoDeJefe(modelo)
	for _, d in ipairs(modelo:GetDescendants()) do
		if d:IsA("TextLabel") then
			if d.Text:match("^%[%d+:%d+%]$") then return true end
			local n = normalizarNombre(d.Text)
			if #n > 2 and CONFIGURACION.NombresJefe[n] then return true end
		end
	end
	return false
end

local function esJefe(modelo)
	if not modelo:IsA("Model") then return false end
	local hum = modelo:FindFirstChildOfClass("Humanoid")
	if not hum then return false end
	if modelo:GetAttribute("Boss") or modelo:FindFirstChild("Boss") then return true end

	local nombre = normalizarNombre(modelo.Name)
	if CONFIGURACION.NombresJefe[nombre] then return true end
	for clave in pairs(CONFIGURACION.NombresJefe) do
		if nombre:find(clave, 1, true) then return true end
	end
	if hum.MaxHealth >= 800 and textoDeJefe(modelo) then return true end
	return false
end

local function escanearEnemigos()
	local lista, dadores = {}, {}
	local vistos = {}

	local function agregarEnemigo(modelo)
		if vistos[modelo] then return end
		vistos[modelo] = true
		local hum = modelo:FindFirstChildOfClass("Humanoid")
		local raiz = obtenerRaiz(modelo)
		if hum and raiz and raiz.Parent and hum.Health > 0 then
			table.insert(lista, { Modelo = modelo, Raiz = raiz, Nivel = obtenerNivelEnemigo(modelo) })
		end
	end

	local carpeta = Espacio:FindFirstChild(CONFIGURACION.CarpetaEnemigos)
	if carpeta then
		escaneoProfundo(carpeta, 3, 4000, function(inst)
			if inst:IsA("Model") and not esJugador(inst) then agregarEnemigo(inst) end
		end)
	else
		for _, modelo in ipairs(Espacio:GetChildren()) do
			if modelo:IsA("Model") and not esJugador(modelo) then agregarEnemigo(modelo) end
		end
		escaneoProfundo(Espacio, 2, 4000, function(inst)
			if inst:IsA("Model") and not esJugador(inst) then agregarEnemigo(inst) end
		end)
	end

	local function considerarDador(modelo)
		if not modelo:IsA("Model") or esJugador(modelo) then return end
		if carpeta and modelo:IsDescendantOf(carpeta) then return end
		if vistos[modelo] then return end
		if coincide(modelo.Name, CONFIGURACION.PalabrasCofre) then return end
		if coincide(modelo.Name, CONFIGURACION.PalabrasRaid) then return end
		if coincide(modelo.Name, CONFIGURACION.PalabrasTienda) then return end

		local raiz = obtenerRaiz(modelo)
		if not raiz or not raiz.Parent then return end
		local prompt = obtenerPrompt(modelo)
		local detector = obtenerDetectorClic(modelo)
		vistos[modelo] = true
		if prompt or detector then
			table.insert(dadores, { Modelo = modelo, Raiz = raiz, Prompt = prompt, Detector = detector })
		end
	end

	escaneoProfundo(Espacio, 2, 4000, considerarDador)

	Escaneo.enemigos, Escaneo.dadores = lista, dadores
end

local function escanearJefes()
	local lista, vistos = {}, {}

	local function considerar(inst)
		if vistos[inst] then return end
		vistos[inst] = true
		if not inst:IsA("Model") or esJugador(inst) then return end
		local hum = inst:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then return end
		if not esJefe(inst) then return end
		local raiz = obtenerRaiz(inst)
		if raiz and raiz.Parent then
			table.insert(lista, { Modelo = inst, Raiz = raiz, Nivel = obtenerNivelEnemigo(inst) })
		end
	end

	local carpetaEnemigos = Espacio:FindFirstChild(CONFIGURACION.CarpetaEnemigos)
	if carpetaEnemigos then
		escaneoProfundo(carpetaEnemigos, 6, 6000, considerar)
	end

	for _, hijo in ipairs(Espacio:GetChildren()) do
		if hijo:IsA("Model") then considerar(hijo) end
		if hijo:IsA("Folder") then
			local n = hijo.Name:lower()
			if n:find("boss", 1, true) or n:find("enem", 1, true) or n:find("mob", 1, true) then
				escaneoProfundo(hijo, 5, 4000, considerar)
			end
		end
	end

	escaneoProfundo(Espacio, CONFIGURACION.ProfundidadJefes, CONFIGURACION.LimiteJefes, considerar)
	Escaneo.jefes = lista
end

local saqueados = setmetatable({}, { __mode = "k" })

local function esCofre(objeto)
	if not (objeto:IsA("Model") or objeto:IsA("BasePart")) then return false, nil end
	local prompt = obtenerPrompt(objeto)
	if coincide(objeto.Name, CONFIGURACION.PalabrasCofre) then return true, prompt end
	if prompt then
		local txt = tostring(prompt.ObjectText) .. " " .. tostring(prompt.ActionText)
		if coincide(txt, CONFIGURACION.PalabrasCofre) or coincide(txt, CONFIGURACION.PalabrasAbrir) then
			return true, prompt
		end
	end
	if objeto:FindFirstChild("Chest") or objeto:FindFirstChildWhichIsA("ClickDetector", true) then
		return true, prompt
	end
	return false, prompt
end

local function escanearCofres()
	local lista, vistos = {}, {}
	local ahora = os.clock()

	local function considerar(objeto)
		if vistos[objeto] then return end
		if not (objeto:IsA("Model") or objeto:IsA("BasePart")) then return end
		vistos[objeto] = true

		local hasta = saqueados[objeto]
		if hasta and ahora < hasta then return end

		local ok, prompt = esCofre(objeto)
		if not ok then return end

		local posicion = posicionObjeto(objeto)
		if posicion then
			table.insert(lista, { Objeto = objeto, Posicion = posicion, Prompt = prompt })
		end
	end

	for _, nombre in ipairs(CONFIGURACION.CarpetasCofre) do
		local carpeta = Espacio:FindFirstChild(nombre)
		if carpeta then escaneoProfundo(carpeta, 4, 3000, considerar) end
	end
	for _, fuente in ipairs(fuentesDelMapa()) do
		escaneoProfundo(fuente, 3, 2500, considerar)
	end
	escaneoProfundo(Espacio, 3, 4000, considerar)

	Escaneo.cofres = lista
end

local function escanearPortales()
	local lista, vistos = {}, {}
	local function considerar(objeto)
		if vistos[objeto] then return end
		if not (objeto:IsA("Model") or objeto:IsA("BasePart")) then return end
		vistos[objeto] = true
		if not coincide(objeto.Name, CONFIGURACION.PalabrasRaid) then return end
		local raiz = objeto:IsA("BasePart") and objeto or obtenerRaiz(objeto)
		if not raiz then return end
		local prompt = obtenerPrompt(objeto)
		local detector = obtenerDetectorClic(objeto)
		if prompt or detector then
			table.insert(lista, { Modelo = objeto, Raiz = raiz, Prompt = prompt, Detector = detector })
		end
	end
	escaneoProfundo(Espacio, 3, 3000, considerar)
	Escaneo.portales = lista
end

local function rarezaDe(nombre)
	local n = normalizarNombre(nombre)
	for _, fila in ipairs(CONFIGURACION.RarezasFruta) do
		for _, clave in ipairs(fila.Claves) do
			if n:find(clave, 1, true) then
				return fila.Nombre, fila.Color
			end
		end
	end
	return "Común", CONFIGURACION.BlancoTexto
end

local function escanearFrutas()
	local lista, vistos = {}, {}

	local function considerar(objeto)
		if vistos[objeto] then return end
		if not (objeto:IsA("Model") or objeto:IsA("Tool")) then return end
		vistos[objeto] = true
		if objeto:FindFirstChildOfClass("Humanoid") then return end

		local asa = objeto:FindFirstChild("Handle") or objeto:FindFirstChildWhichIsA("BasePart", true)
		if not asa then return end

		local clave = normalizarNombre(objeto.Name)
		local esFruta = clave:find("fruit", 1, true) or clave:find("fruta", 1, true)

		if not esFruta then
			local prompt = obtenerPrompt(objeto)
			if prompt then
				local txt = normalizarNombre(tostring(prompt.ObjectText) .. tostring(prompt.ActionText))
				esFruta = txt:find("fruit", 1, true) or txt:find("fruta", 1, true)
			end
		end
		if not esFruta then return end
		if not estaEnSuelo(asa.Position, 15) then return end

		local texto = objeto.Name:gsub("%s*[Ff]ruit%s*", ""):gsub("%s*[Ff]ruta%s*", ""):gsub("%-", " ")
		texto = texto:gsub("^%s+", ""):gsub("%s+$", "")
		if texto == "" then texto = objeto.Name end

		local rareza, color = rarezaDe(objeto.Name)
		table.insert(lista, {
			Objeto = objeto,
			Posicion = asa.Position,
			Mostrar = texto,
			Rareza = rareza,
			Color = color,
		})
	end

	for _, hijo in ipairs(Espacio:GetChildren()) do considerar(hijo) end
	escaneoProfundo(Espacio, 3, 6000, considerar)
	Escaneo.frutas = lista
end
--// ============================================================
--// PARTE 6/10 · Islas · selección · vuelo
--// ============================================================

local Mision = { Hasta = 0, Dador = nil }
local islaElegida = nil
local tickFarmeo, tickJefes, tickRaids

local function posicionIsla(objeto)
	if objeto:IsA("BasePart") then return objeto.Position, objeto end
	local primaria = objeto.PrimaryPart or objeto:FindFirstChildWhichIsA("BasePart", true)
	if primaria then return primaria.Position, primaria end
	local ok, caja = pcall(function() return objeto:GetBoundingBox() end)
	if ok and caja then return caja.Position, nil end
	return nil
end

local function escanearIslas()
	local lista, nombresVistos, posicionesVistas = {}, {}, {}

	local function agregar(objeto)
		if not (objeto:IsA("BasePart") or objeto:IsA("Model")) then return end
		if objeto:FindFirstChildOfClass("Humanoid") then return end
		if coincide(objeto.Name, CONFIGURACION.PalabrasCofre) then return end

		local posicion, parte = posicionIsla(objeto)
		if not posicion then return end
		if objeto:IsA("BasePart") and objeto.Size.Magnitude < 40 then return end

		local clave = math.floor(posicion.X / 120) .. ":" .. math.floor(posicion.Z / 120)
		if nombresVistos[objeto.Name] or posicionesVistas[clave] then return end
		nombresVistos[objeto.Name] = true
		posicionesVistas[clave] = true

		table.insert(lista, {
			Nombre = objeto.Name,
			Mostrar = traducirIsla(objeto.Name),
			Posicion = posicion,
			Objeto = objeto,
			Parte = parte,
		})
	end

	for _, carpeta in ipairs(fuentesDelMapa()) do
		for _, objeto in ipairs(carpeta:GetChildren()) do agregar(objeto) end
	end
	for _, objeto in ipairs(Espacio:GetChildren()) do
		if coincide(objeto.Name, CONFIGURACION.PalabrasIsla) then agregar(objeto) end
	end

	table.sort(lista, function(a, b) return a.Mostrar:lower() < b.Mostrar:lower() end)

	local nombres = {}
	for _, isla in ipairs(lista) do table.insert(nombres, isla.Nombre) end
	Escaneo.claveIslas = table.concat(nombres, "|")
	Escaneo.islas = lista
end

local function islaPorNombre(clave)
	local buscado = normalizarNombre(clave)
	for _, isla in ipairs(Escaneo.islas) do
		if normalizarNombre(isla.Nombre):find(buscado, 1, true) then return isla end
	end
	return nil
end

local function islaFabrica()
	for _, clave in ipairs(CONFIGURACION.NombresFabrica) do
		local isla = islaPorNombre(clave)
		if isla then return isla end
	end
	return nil
end

local function recolectarGrupo(posicion)
	local grupo = {}
	local miNivel = obtenerNivelJugador()
	local banda = (CONFIGURACION.SoloMismoNivel and miNivel) and (bandaDeNivel(miNivel) * 3) or nil

	for _, e in ipairs(Escaneo.enemigos) do
		if e.Modelo.Parent and e.Raiz.Parent then
			local hum = e.Modelo:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				local rango = e.Nivel or math.max(1, math.floor(hum.MaxHealth / 12.5))
				if not banda or math.abs(rango - miNivel) <= banda then
					e.Distancia = (e.Raiz.Position - posicion).Magnitude
					e.Rango = rango
					table.insert(grupo, e)
				end
			end
		end
	end
	return grupo
end

local function islaActual(posicion)
	local mejor, mejorDistancia = nil, CONFIGURACION.RadioMismaIsla
	for _, isla in ipairs(Escaneo.islas) do
		local d = (isla.Posicion - posicion).Magnitude
		if d < mejorDistancia then mejor, mejorDistancia = isla, d end
	end
	return mejor
end

local function elegirMejorEnemigo(posicion)
	local grupo = recolectarGrupo(posicion)
	if #grupo == 0 then return nil end

	local rangoMaximo = 0
	for _, e in ipairs(grupo) do
		if e.Rango > rangoMaximo then rangoMaximo = e.Rango end
	end

	local tolerancia = math.max(CONFIGURACION.ToleranciaNivel * 2, 4)
	local isla = islaActual(posicion)
	local mejor, mejorPuntaje
	for _, e in ipairs(grupo) do
		if e.Rango >= rangoMaximo - tolerancia then
			local puntaje = e.Distancia
			if isla and (e.Raiz.Position - isla.Posicion).Magnitude > 900 then
				puntaje += 3000
			end
			if not mejorPuntaje or puntaje < mejorPuntaje then mejor, mejorPuntaje = e, puntaje end
		end
	end
	return mejor
end

local Vuelo = {
	activo = false,
	bloqueado = false,
	objetivo = nil,
	posicionFija = nil,
	direccion = Vector3.new(0, 0, -1),
	velocidadGuardada = nil,
	aura = nil,
	auraPartes = {},
	resaltado = nil,
	colisionGuardada = nil,
}

local function ajustarColisionesPersonaje(personaje, apagar)
	if not personaje then return end
	if apagar then
		Vuelo.colisionGuardada = Vuelo.colisionGuardada or {}
		for _, d in ipairs(personaje:GetDescendants()) do
			if d:IsA("BasePart") then
				Vuelo.colisionGuardada[d] = d.CanCollide
				d.CanCollide = false
			end
		end
	else
		if Vuelo.colisionGuardada then
			for parte, estado in pairs(Vuelo.colisionGuardada) do
				if parte.Parent then parte.CanCollide = estado end
			end
		end
		Vuelo.colisionGuardada = nil
	end
end

local function ponerAura(encender)
	if Vuelo.aura then
		Vuelo.aura:Destroy()
		Vuelo.aura = nil
		Vuelo.auraPartes = {}
	end
	if Vuelo.resaltado then
		Vuelo.resaltado:Destroy()
		Vuelo.resaltado = nil
	end
	if not encender then return end

	local camara = Espacio.CurrentCamera
	local personaje, raiz = obtenerPersonaje()
	if not camara or not raiz or not personaje then return end

	local resaltado = Instance.new("Highlight")
	resaltado.FillColor = CONFIGURACION.Cian
	resaltado.FillTransparency = 0.62
	resaltado.OutlineColor = CONFIGURACION.Cian
	resaltado.OutlineTransparency = 0.25
	resaltado.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	resaltado.Parent = personaje
	Vuelo.resaltado = resaltado

	local carpeta = Instance.new("Folder")
	carpeta.Name = "KAB_Aura"

	local function crearEsfera(nombre, tamano, material, transparencia)
		local parte = Instance.new("Part")
		parte.Name = nombre
		parte.Shape = Enum.PartType.Ball
		parte.Size = Vector3.new(tamano, tamano, tamano)
		parte.Material = material
		parte.Color = CONFIGURACION.Cian
		parte.Transparency = transparencia
		parte.Anchored = true
		parte.CanCollide = false
		parte.CanQuery = false
		parte.CanTouch = false
		parte.CastShadow = false
		parte.Massless = true
		parte.CFrame = raiz.CFrame
		parte.Parent = carpeta
		table.insert(Vuelo.auraPartes, parte)
		return parte
	end

	local brillo = crearEsfera("Brillo", CONFIGURACION.TamanoAura * 0.55, Enum.Material.Neon, 0.70)
	crearEsfera("Cascara", CONFIGURACION.TamanoAura, Enum.Material.Neon, 0.90)

	local hexagonos = crearEsfera("Hexagonos", CONFIGURACION.TamanoAura * 0.98,
		Enum.Material.SmoothPlastic, 0.50)
	hexagonos.Color = Color3.fromRGB(150, 245, 255)
	local malla = Instance.new("SpecialMesh")
	malla.MeshType = Enum.MeshType.Sphere
	malla.TextureId = CONFIGURACION.TexturaAura
	malla.Scale = Vector3.new(1, 1, 1)
	malla.Parent = hexagonos

	local luz = Instance.new("PointLight")
	luz.Color = CONFIGURACION.Cian
	luz.Range = 16
	luz.Brightness = 2
	luz.Shadows = false
	luz.Parent = brillo

	carpeta.Parent = camara
	Vuelo.aura = carpeta
end

function Vuelo.despegar()
	if Vuelo.activo then return end
	Vuelo.activo = true
	local personaje, raiz, hum = obtenerPersonaje()

	if hum then
		if hum.WalkSpeed > 0 then Vuelo.velocidadGuardada = hum.WalkSpeed end
		Vuelo.velocidadGuardada = Vuelo.velocidadGuardada or 16
		hum.PlatformStand = true
		hum.AutoRotate = false
	end
	if personaje then
		ajustarColisionesPersonaje(personaje, true)
		ponerAura(true)
	end
	if raiz then
		Vuelo.posicionFija = raiz.Position
		Vuelo.objetivo = raiz.Position
		raiz.AssemblyLinearVelocity = Vector3.zero
	end
end

function Vuelo.aterrizar()
	Vuelo.activo = false
	Vuelo.bloqueado = false
	Vuelo.objetivo = nil
	Vuelo.posicionFija = nil
	ponerAura(false)

	local personaje, raiz, hum = obtenerPersonaje()
	if personaje then ajustarColisionesPersonaje(personaje, false) end
	if raiz then
		raiz.AssemblyLinearVelocity = Vector3.zero
		raiz.AssemblyAngularVelocity = Vector3.zero
	end
	if hum then
		hum.PlatformStand = false
		hum.AutoRotate = true
		local velocidad = Vuelo.velocidadGuardada or 16
		if velocidad <= 0 then velocidad = 16 end
		hum.WalkSpeed = velocidad
	end
end

function Vuelo.activar(encender)
	if encender then
		Vuelo.despegar()
	else
		Vuelo.aterrizar()
	end
end

function Vuelo.bloquearEn(posicion)
	Vuelo.bloqueado = true
	Vuelo.posicionFija = posicion
	Vuelo.objetivo = posicion
	local _, raiz, hum = obtenerPersonaje()
	if raiz then
		raiz.CFrame = CFrame.new(posicion, posicion + Vuelo.direccion)
		raiz.AssemblyLinearVelocity = Vector3.zero
	end
	if hum then
		if hum.WalkSpeed > 0 then Vuelo.velocidadGuardada = hum.WalkSpeed end
		Vuelo.velocidadGuardada = Vuelo.velocidadGuardada or 16
		hum.PlatformStand = true
		hum.WalkSpeed = 0
		hum.AutoRotate = false
	end
end

function Vuelo.liberar()
	Vuelo.bloqueado = false
	Vuelo.posicionFija = nil
	local _, _, hum = obtenerPersonaje()
	if hum then
		hum.PlatformStand = false
		local velocidad = Vuelo.velocidadGuardada or 16
		if velocidad <= 0 then velocidad = 16 end
		hum.WalkSpeed = velocidad
		hum.AutoRotate = true
	end
end

local function moverVuelo(dt, raiz)
	local objetivo = Vuelo.objetivo
	if not objetivo then return end

	local delta = objetivo - raiz.Position
	local distancia = delta.Magnitude
	if distancia < 0.12 then return end

	local direccion = delta.Unit
	local velocidad = math.clamp(distancia * CONFIGURACION.RespuestaVuelo, 20,
		CONFIGURACION.VelocidadMaximaVuelo)
	local paso = math.min(distancia, velocidad * dt)
	local nueva = raiz.Position + direccion * paso

	local plano = Vector3.new(direccion.X, 0, direccion.Z)
	if plano.Magnitude > 0.05 then
		local mezcla = Vuelo.direccion:Lerp(plano.Unit, math.clamp(dt * CONFIGURACION.GiroVuelo, 0, 1))
		if Vector3.new(mezcla.X, 0, mezcla.Z).Magnitude > 0.01 then
			Vuelo.direccion = Vector3.new(mezcla.X, 0, mezcla.Z).Unit
		end
	end

	raiz.CFrame = CFrame.lookAt(nueva, nueva + Vuelo.direccion)
	raiz.AssemblyLinearVelocity = Vector3.zero
	raiz.AssemblyAngularVelocity = Vector3.zero
end
--// ============================================================
--// PARTE 7/10 · Bucle de vuelo · armas · clicador
--// ============================================================

rastrear(ServicioEjecucion.RenderStepped:Connect(function(dtBruto)
	if not Nucleo.Activo or not Vuelo.activo then return end
	local _, raiz = obtenerPersonaje()
	if not raiz then return end
	local dt = math.clamp(dtBruto, 0.001, 0.08)

	if Vuelo.bloqueado then
		local p = Vuelo.posicionFija
		if p and (raiz.Position - p).Magnitude > 1.2 then
			raiz.CFrame = CFrame.new(p, p + Vuelo.direccion)
		end
		raiz.AssemblyLinearVelocity = Vector3.zero
	else
		moverVuelo(dt, raiz)
	end

	if #Vuelo.auraPartes > 0 then
		local cframe = raiz.CFrame
		for _, parte in ipairs(Vuelo.auraPartes) do
			if parte.Parent then parte.CFrame = cframe end
		end
	end
end))

local Combate = {
	Equipada = nil,
	UltimoEquipado = 0,
	Objetivo = nil,
	Pantalla = nil,
	EnPantalla = false,
	EnAlcance = false,
	UltimaHabilidad = 0,
}

local indiceHabilidad = 0
local Aviso = nil

local function obtenerArmas()
	local lista = {}
	local function recolectar(contenedor)
		if not contenedor then return end
		for _, h in ipairs(contenedor:GetChildren()) do
			if h:IsA("Tool") and not coincide(h.Name, CONFIGURACION.PalabrasHerramientaPesca) then
				table.insert(lista, h)
			end
		end
	end
	recolectar(JugadorLocal.Character)
	recolectar(JugadorLocal:FindFirstChild("Backpack"))
	return lista
end

local function clasificarHerramienta(nombre)
	local n = tostring(nombre):lower()
	if n:find("fruit", 1, true) then return "Fruta" end
	for clave, def in pairs(CONFIGURACION.Armas) do
		if clave ~= "Fruta" and coincide(n, def.Claves) then return clave end
	end
	return nil
end

local function buscarArma(tipo)
	local nombre = Estado.Herramienta
	if nombre then
		local personaje = JugadorLocal.Character
		local h = personaje and personaje:FindFirstChild(nombre)
		if h and h:IsA("Tool") then return h end
		local mochila = JugadorLocal:FindFirstChild("Backpack")
		h = mochila and mochila:FindFirstChild(nombre)
		if h and h:IsA("Tool") then return h end
	end

	local def = CONFIGURACION.Armas[tipo]
	if not def or #def.Claves == 0 then return nil end

	local personaje = JugadorLocal.Character
	if personaje then
		for _, h in ipairs(personaje:GetChildren()) do
			if h:IsA("Tool") and coincide(h.Name, def.Claves) then return h end
		end
	end
	for _, arma in ipairs(obtenerArmas()) do
		if coincide(arma.Name, def.Claves) then return arma end
	end
	return nil
end

local function equiparHerramienta(herramienta)
	local personaje, _, hum = obtenerPersonaje()
	if not personaje or not herramienta or not herramienta.Parent then return false end
	if herramienta.Parent == personaje then return true end
	if hum then
		pcall(function() hum:EquipTool(herramienta) end)
		if herramienta.Parent == personaje then return true end
	end
	pcall(function() herramienta.Parent = personaje end)
	if herramienta.Parent == personaje then return true end
	task.delay(0.2, function()
		if herramienta.Parent and herramienta.Parent ~= personaje then
			pcall(function() herramienta.Parent = personaje end)
		end
	end)
	return false
end

local function asegurarArma(forzar)
	local tipo = Estado.Arma
	if not tipo then
		Combate.Equipada = nil
		return nil
	end

	local personaje = JugadorLocal.Character
	if not personaje then return nil end

	local def = CONFIGURACION.Armas[tipo]
	if not def then
		Combate.Equipada = nil
		return nil
	end

	local equipada = personaje:FindFirstChildWhichIsA("Tool")
	if equipada then
		local vale = (Estado.Herramienta and equipada.Name == Estado.Herramienta)
			or coincide(equipada.Name, def.Claves)
		if vale then
			Combate.Equipada = equipada
			return equipada
		end
	end

	local ahora = os.clock()
	if not forzar and ahora - Combate.UltimoEquipado < 1 then return Combate.Equipada end
	Combate.UltimoEquipado = ahora

	local herramienta = buscarArma(tipo)
	if herramienta then
		equiparHerramienta(herramienta)
		Combate.Equipada = (herramienta.Parent == personaje) and herramienta or nil
		return Combate.Equipada
	end

	Combate.Equipada = nil
	return nil
end

local function elegirArmaAutomatica()
	local personaje = JugadorLocal.Character
	local prioridad = { Cuerpo = 1, Espada = 2, Fruta = 3, Pistola = 4 }
	local mejor, mejorCategoria, mejorPuntaje

	for _, arma in ipairs(obtenerArmas()) do
		local categoria = clasificarHerramienta(arma.Name)
		if categoria then
			local puntaje = prioridad[categoria] or 9
			if personaje and arma.Parent == personaje then puntaje -= 0.5 end
			if not mejorPuntaje or puntaje < mejorPuntaje then
				mejor, mejorCategoria, mejorPuntaje = arma, categoria, puntaje
			end
		end
	end

	if not mejor then return nil end
	Estado.Arma = mejorCategoria
	Estado.Herramienta = mejor.Name
	Combate.Equipada = nil
	asegurarArma(true)
	return mejor
end

local Clicador = { activo = false, ultimoRefuerzo = 0 }

local function iniciarClicador()
	if Clicador.activo then return end
	Clicador.activo = true
	task.spawn(function()
		while Clicador.activo and Nucleo.Activo do
			local punto = Combate.Pantalla
			if punto and Combate.EnPantalla and Combate.EnAlcance then
				local camara = Espacio.CurrentCamera
				local vp = camara and camara.ViewportSize or Vector2.new(1280, 720)
				local x = math.clamp(punto.X, 30, vp.X - 30)
				local y = math.clamp(punto.Y, 60, vp.Y - 60)
				clicPantalla(x, y)

				local ahora = os.clock()
				if ahora - Clicador.ultimoRefuerzo > CONFIGURACION.IntervaloRefuerzo then
					Clicador.ultimoRefuerzo = ahora
					local herramienta = asegurarArma()
					if herramienta then
						pcall(function() herramienta:Activate() end)
					end
				end

				task.wait(CONFIGURACION.IntervaloClic)
			else
				task.wait(0.03)
			end
		end
	end)
end

local function detenerClicador()
	Clicador.activo = false
end
--// ============================================================
--// PARTE 8/10 · Cofres · resaltado · ESP de frutas
--// ============================================================

local Cofre = { Actual = nil, Hasta = 0 }

local function abrirCofre(objeto, prompt)
	if prompt then dispararPrompt(prompt) end
	for _, d in ipairs(objeto:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			dispararPrompt(d)
		elseif d:IsA("ClickDetector") then
			dispararClic(d)
		end
	end
	local detector = obtenerDetectorClic(objeto)
	if detector then dispararClic(detector) end
end

local function tickCofres(ahora)
	local _, raiz = obtenerPersonaje()
	if not raiz then return end
	Vuelo.activar(true)
	Combate.Objetivo = nil
	Combate.EnAlcance = false

	local cofre
	if Cofre.Actual and Cofre.Actual.Objeto.Parent and ahora < Cofre.Hasta then
		cofre = Cofre.Actual
	else
		Cofre.Actual = nil
		cofre = masCercano(Escaneo.cofres, raiz.Position, function(c) return c.Posicion end, function(c)
			return c.Objeto.Parent ~= nil and (saqueados[c.Objeto] or 0) < ahora
		end)
		if cofre then
			Cofre.Actual = cofre
			Cofre.Hasta = ahora + CONFIGURACION.BloqueoCofre
		end
	end

	if cofre then
		local distancia = (cofre.Posicion - raiz.Position).Magnitude
		local altura = distancia > CONFIGURACION.DistanciaDescenso and CONFIGURACION.AlturaCrucero
			or CONFIGURACION.AlturaVuelo
		Vuelo.objetivo = cofre.Posicion + Vector3.new(0, altura, 0)
		Aviso = string.format("Cofre · %.0f m", distancia)
		if distancia < CONFIGURACION.AlcanceCofre then
			saqueados[cofre.Objeto] = ahora + CONFIGURACION.ListaNegraCofre
			Cofre.Actual = nil
			abrirCofre(cofre.Objeto, cofre.Prompt)
		end
		return
	end

	Aviso = "Patrullando el mapa en busca de cofres"
	if not Vuelo.objetivo or (Vuelo.objetivo - raiz.Position).Magnitude < 30 then
		local punto
		if #Escaneo.islas > 0 then
			local isla = Escaneo.islas[math.random(#Escaneo.islas)]
			local angulo = math.random() * math.pi * 2
			punto = isla.Posicion + Vector3.new(math.cos(angulo), 0, math.sin(angulo)) * math.random(40, 200)
		else
			punto = raiz.Position + Vector3.new(math.random(-700, 700), 0, math.random(-700, 700))
		end
		local suelo = sueloEn(punto)
		Vuelo.objetivo = Vector3.new(punto.X, (suelo and suelo.Y or punto.Y)
			+ CONFIGURACION.AlturaVuelo + 10, punto.Z)
	end
end

local Resaltado = { carpeta = nil, etiquetas = {} }

local function posicionVivaIsla(item)
	local objeto = item.Objeto
	if not objeto or not objeto.Parent then return nil end
	if objeto:IsA("BasePart") then return objeto.Position end
	return posicionIsla(objeto)
end

local function actualizarResaltado()
	local _, raiz = obtenerPersonaje()
	if not raiz then return end
	for _, item in ipairs(Resaltado.etiquetas) do
		local etiqueta = item.Etiqueta
		if etiqueta and etiqueta.Parent then
			local posicion = posicionVivaIsla(item)
			if posicion then
				if item.Parte and item.Parte.Parent then
					item.Parte.CFrame = CFrame.new(posicion)
				end
				etiqueta.Text = string.format("%s\n%.0f m", item.Mostrar,
					(posicion - raiz.Position).Magnitude)
			else
				etiqueta.Text = item.Mostrar .. "\n-- m"
			end
		end
	end
end

local function reconstruirResaltado()
	if Resaltado.carpeta then Resaltado.carpeta:Destroy() end
	Resaltado.carpeta, Resaltado.etiquetas = nil, {}
	if not Estado.Resaltado then return end

	Resaltado.carpeta = Instance.new("Folder")
	Resaltado.carpeta.Name = "KAB_ResaltadoIslas"
	Resaltado.carpeta.Parent = Espacio

	for _, isla in ipairs(Escaneo.islas) do
		local ancla = Instance.new("Part")
		ancla.Name = "Ancla"
		ancla.Anchored = true
		ancla.CanCollide = false
		ancla.CanQuery = false
		ancla.CanTouch = false
		ancla.Transparency = 1
		ancla.Size = Vector3.new(1, 1, 1)
		ancla.CFrame = CFrame.new(isla.Posicion)
		ancla.Parent = Resaltado.carpeta

		local globo = Instance.new("BillboardGui")
		globo.Size = UDim2.fromOffset(185, 44)
		globo.AlwaysOnTop = true
		globo.MaxDistance = 100000
		globo.Adornee = ancla
		globo.Parent = Resaltado.carpeta

		local etiqueta = Instance.new("TextLabel")
		etiqueta.Size = UDim2.fromScale(1, 1)
		etiqueta.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
		etiqueta.BackgroundTransparency = 0.35
		etiqueta.Text = isla.Mostrar .. "\n-- m"
		etiqueta.TextColor3 = CONFIGURACION.Cian
		etiqueta.Font = Enum.Font.GothamBold
		etiqueta.TextSize = 12
		etiqueta.Parent = globo
		agregarEsquina(etiqueta, 6)
		agregarBorde(etiqueta, CONFIGURACION.Dorado, 1, 0.25)

		table.insert(Resaltado.etiquetas, {
			Etiqueta = etiqueta,
			Mostrar = isla.Mostrar,
			Parte = ancla,
			Objeto = isla.Objeto,
		})
	end

	actualizarResaltado()
end

local function ponerResaltado(encender)
	if not encender then
		if Resaltado.carpeta then Resaltado.carpeta:Destroy() end
		Resaltado.carpeta, Resaltado.etiquetas = nil, {}
		return
	end
	reconstruirResaltado()
end

local EspFrutas = { carpeta = nil, etiquetas = {} }

local function limpiarFrutas()
	if EspFrutas.carpeta then EspFrutas.carpeta:Destroy() end
	EspFrutas.carpeta, EspFrutas.etiquetas = nil, {}
end

local function asegurarCarpetaFrutas()
	if EspFrutas.carpeta and EspFrutas.carpeta.Parent then return EspFrutas.carpeta end
	local carpeta = Instance.new("Folder")
	carpeta.Name = "KAB_ESP_Frutas"
	carpeta.Parent = Espacio
	EspFrutas.carpeta = carpeta
	EspFrutas.etiquetas = {}
	return carpeta
end

local function actualizarFrutas()
	if not Estado.Frutas then return end
	local _, raiz = obtenerPersonaje()
	if not raiz then return end

	local vigentes = {}
	for _, fruta in ipairs(Escaneo.frutas) do
		local objeto = fruta.Objeto
		if objeto and objeto.Parent then
			vigentes[objeto] = true
			local registro = EspFrutas.etiquetas[objeto]
			if not registro then
				local ancla = Instance.new("Part")
				ancla.Name = "AnclaFruta"
				ancla.Anchored = true
				ancla.CanCollide = false
				ancla.CanQuery = false
				ancla.CanTouch = false
				ancla.Transparency = 1
				ancla.Size = Vector3.new(1, 1, 1)
				ancla.CFrame = CFrame.new(fruta.Posicion)
				ancla.Parent = asegurarCarpetaFrutas()

				local globo = Instance.new("BillboardGui")
				globo.Size = UDim2.fromOffset(140, 30)
				globo.AlwaysOnTop = true
				globo.MaxDistance = 100000
				globo.Adornee = ancla
				globo.Parent = EspFrutas.carpeta

				local etiqueta = Instance.new("TextLabel")
				etiqueta.Size = UDim2.fromScale(1, 1)
				etiqueta.BackgroundTransparency = 1
				etiqueta.Font = Enum.Font.GothamBold
				etiqueta.TextSize = 11
				etiqueta.TextColor3 = fruta.Color
				etiqueta.TextStrokeTransparency = 0.35
				etiqueta.Text = fruta.Mostrar
				etiqueta.Parent = globo

				registro = { Ancla = ancla, Etiqueta = etiqueta, Fruta = fruta }
				EspFrutas.etiquetas[objeto] = registro
			end

			local posicion = posicionObjeto(objeto) or fruta.Posicion
			if registro.Ancla.Parent then registro.Ancla.CFrame = CFrame.new(posicion) end
			registro.Etiqueta.Text = string.format("%s · %s · %.0f m", fruta.Mostrar, fruta.Rareza,
				(posicion - raiz.Position).Magnitude)
			registro.Etiqueta.TextColor3 = fruta.Color
		end
	end

	for objeto, registro in pairs(EspFrutas.etiquetas) do
		if not vigentes[objeto] then
			if registro.Ancla then registro.Ancla:Destroy() end
			EspFrutas.etiquetas[objeto] = nil
		end
	end
end

local function ponerFrutas(encender)
	if not encender then
		limpiarFrutas()
		return
	end
	asegurarCarpetaFrutas()
end
--// ============================================================
--// PARTE 9/10 · Combate · apuntado · válvula · bucle
--// ============================================================

local function distanciaArma()
	local def = CONFIGURACION.Armas[Estado.Arma or "Cuerpo"]
	return def and def.Distancia or 13
end

local function objetivoVivo(objetivo)
	if not objetivo then return false end
	if not objetivo.Modelo.Parent or not objetivo.Raiz.Parent then return false end
	local hum = objetivo.Modelo:FindFirstChildOfClass("Humanoid")
	return hum ~= nil and hum.Health > 0
end

local function lanzarHabilidad(ahora)
	if ahora - Combate.UltimaHabilidad < CONFIGURACION.IntervaloHabilidad then return end
	Combate.UltimaHabilidad = ahora
	indiceHabilidad = (indiceHabilidad % #CONFIGURACION.TeclasHabilidad) + 1
	local tecla = Enum.KeyCode[CONFIGURACION.TeclasHabilidad[indiceHabilidad]]
	if not tecla then return end
	pulsarTecla(true, tecla)
	task.delay(0.06, function() pulsarTecla(false, tecla) end)
end

local function combatir(objetivo, raiz, ahora, etiqueta)
	if not objetivoVivo(objetivo) then return false end
	local distancia = (objetivo.Raiz.Position - raiz.Position).Magnitude
	local alto = distancia > CONFIGURACION.DistanciaDescenso
	local altura = alto and CONFIGURACION.AlturaCrucero or CONFIGURACION.AlturaSobreCabeza

	Vuelo.objetivo = objetivo.Raiz.Position + Vector3.new(0, altura, 0)
	Aviso = string.format("%s · %s · %.0f m", etiqueta, objetivo.Modelo.Name, distancia)

	Combate.EnAlcance = (not alto) and distancia <= distanciaArma() + 4
	if Combate.EnAlcance then
		asegurarArma()
		lanzarHabilidad(ahora)
	end
	return true
end

local function patrullar(raiz)
	Aviso = "Sin objetivos · patrullando"
	if Vuelo.objetivo and (Vuelo.objetivo - raiz.Position).Magnitude > 30 then return end
	local base
	if #Escaneo.islas > 0 then
		base = Escaneo.islas[math.random(#Escaneo.islas)].Posicion
	else
		base = raiz.Position
	end
	local angulo = math.random() * math.pi * 2
	local punto = base + Vector3.new(math.cos(angulo), 0, math.sin(angulo)) * math.random(60, 260)
	local suelo = sueloEn(punto)
	Vuelo.objetivo = Vector3.new(punto.X, (suelo and suelo.Y or base.Y)
		+ CONFIGURACION.AlturaVuelo + 12, punto.Z)
end

function tickFarmeo(ahora)
	local _, raiz = obtenerPersonaje()
	if not raiz then return end
	Vuelo.activar(true)

	if objetivoVivo(Combate.Objetivo) and combatir(Combate.Objetivo, raiz, ahora, "Farmeo") then
		return
	end
	Combate.Objetivo = nil
	Combate.EnAlcance = false

	local elegido = elegirMejorEnemigo(raiz.Position)
	if elegido then
		Combate.Objetivo = elegido
		Combate.Equipada = nil
		combatir(elegido, raiz, ahora, "Farmeo")
		return
	end

	if ahora >= Mision.Hasta then
		local dador = masCercano(Escaneo.dadores, raiz.Position, function(d) return d.Raiz.Position end)
		if dador then
			Mision.Dador = dador
			Mision.Hasta = ahora + CONFIGURACION.TiempoMision
			local distancia = (dador.Raiz.Position - raiz.Position).Magnitude
			Vuelo.objetivo = dador.Raiz.Position + Vector3.new(0, CONFIGURACION.AlturaSobreCabeza, 0)
			Aviso = string.format("Encargo · %.0f m", distancia)
			if distancia < CONFIGURACION.DistanciaMision then
				if dador.Prompt then dispararPrompt(dador.Prompt) end
				if dador.Detector then dispararClic(dador.Detector) end
			end
			return
		end
	end

	patrullar(raiz)
end

function tickJefes(ahora)
	local _, raiz = obtenerPersonaje()
	if not raiz then return end
	Vuelo.activar(true)

	if objetivoVivo(Combate.Objetivo) and combatir(Combate.Objetivo, raiz, ahora, "Jefe") then
		return
	end
	Combate.Objetivo = nil
	Combate.EnAlcance = false

	local jefe = masCercano(Escaneo.jefes, raiz.Position, function(j) return j.Raiz.Position end, objetivoVivo)
	if jefe then
		Combate.Objetivo = jefe
		Combate.Equipada = nil
		combatir(jefe, raiz, ahora, "Jefe")
		return
	end

	patrullar(raiz)
end

function tickRaids(ahora)
	local _, raiz = obtenerPersonaje()
	if not raiz then return end
	Vuelo.activar(true)

	local fabrica = islaFabrica()
	if not fabrica then
		Combate.Objetivo = nil
		Combate.EnAlcance = false
		Aviso = "Buscando Fábrica"
		patrullar(raiz)
		return
	end

	local distanciaIsla = (fabrica.Posicion - raiz.Position).Magnitude
	local alto = distanciaIsla > CONFIGURACION.DistanciaDescenso
	Vuelo.objetivo = fabrica.Posicion + Vector3.new(0, alto and CONFIGURACION.AlturaCrucero
		or CONFIGURACION.AlturaSobreCabeza, 0)
	Aviso = string.format("Fábrica · %.0f m", distanciaIsla)

	if distanciaIsla > 320 then
		Combate.Objetivo = nil
		Combate.EnAlcance = false
		return
	end

	if objetivoVivo(Combate.Objetivo) and combatir(Combate.Objetivo, raiz, ahora, "Raid") then
		return
	end
	Combate.Objetivo = nil
	Combate.EnAlcance = false

	local jefe = masCercano(Escaneo.jefes, raiz.Position, function(j) return j.Raiz.Position end,
		function(j) return objetivoVivo(j) and (j.Raiz.Position - fabrica.Posicion).Magnitude < 600 end)
	if jefe then
		Combate.Objetivo = jefe
		Combate.Equipada = nil
		combatir(jefe, raiz, ahora, "Raid")
		return
	end

	local portal = masCercano(Escaneo.portales, raiz.Position, function(p) return p.Raiz.Position end,
		function(p) return (p.Raiz.Position - fabrica.Posicion).Magnitude < 400 end)
	if portal then
		local distancia = (portal.Raiz.Position - raiz.Position).Magnitude
		if distancia < CONFIGURACION.AlcanceCofre then
			if portal.Prompt then dispararPrompt(portal.Prompt) end
			if portal.Detector then dispararClic(portal.Detector) end
		end
	end
end

local function actualizarApuntado(dt)
	local objetivo = Combate.Objetivo
	local camara = Espacio.CurrentCamera
	if not objetivo or not camara or not objetivoVivo(objetivo) then
		Combate.Pantalla = nil
		Combate.EnPantalla = false
		return
	end

	local posicion = objetivo.Raiz.Position + Vector3.new(0, CONFIGURACION.DesplazamientoApuntado, 0)

	if Estado.BloqueoCamara then
		local deseado = CFrame.lookAt(camara.CFrame.Position, posicion)
		camara.CFrame = camara.CFrame:Lerp(deseado, math.clamp(dt * CONFIGURACION.VelocidadGiroCamara, 0, 1))
	end

	local punto, enPantalla = camara:WorldToViewportPoint(posicion)
	if enPantalla and punto.Z > 0 then
		Combate.Pantalla = Vector2.new(punto.X, punto.Y)
		Combate.EnPantalla = true
	else
		Combate.Pantalla = nil
		Combate.EnPantalla = false
	end
end

rastrear(ServicioEjecucion.RenderStepped:Connect(function(dt)
	if not Nucleo.Activo then return end
	if not (Estado.Farmear or Estado.Jefes or Estado.Raids) then return end
	actualizarApuntado(dt)
end))

local function conductorActivo()
	if Estado.Raids then return "raids" end
	if Teletransporte.Activo and Teletransporte.Fase == "viaje" then return "teletransporte" end
	if Estado.Jefes then return "jefes" end
	if Estado.Farmear then return "farmeo" end
	if Estado.Cofres then return "cofres" end
	return nil
end

-- Válvula: nunca deja al personaje atado ni con aura sin estar volando de verdad
local ultimaPosVuelo, tiempoSinAvance = nil, 0

rastrear(ServicioEjecucion.Heartbeat:Connect(function(dt)
	if not Nucleo.Activo then return end
	local _, raiz, hum = obtenerPersonaje()
	if not hum then return end

	if Vuelo.activo then
		if not Vuelo.objetivo and not Vuelo.posicionFija then
			Vuelo.aterrizar()
			ultimaPosVuelo, tiempoSinAvance = nil, 0
			return
		end

		if raiz and Vuelo.objetivo and (Vuelo.objetivo - raiz.Position).Magnitude > 20 then
			if ultimaPosVuelo and (raiz.Position - ultimaPosVuelo).Magnitude < 0.6 then
				tiempoSinAvance += dt
			else
				tiempoSinAvance = 0
			end
			if tiempoSinAvance > CONFIGURACION.TiempoAtascoVuelo then
				tiempoSinAvance = 0
				Vuelo.aterrizar()
			end
		else
			tiempoSinAvance = 0
		end
		ultimaPosVuelo = raiz and raiz.Position or nil
		return
	end

	ultimaPosVuelo, tiempoSinAvance = nil, 0
	if Vuelo.aura then ponerAura(false) end
	Vuelo.bloqueado = false
	if hum.PlatformStand then hum.PlatformStand = false end
	if hum.WalkSpeed <= 0 then
		local velocidad = Vuelo.velocidadGuardada or 16
		hum.WalkSpeed = (velocidad > 0) and velocidad or 16
	end
	hum.AutoRotate = true
	if raiz then raiz.AssemblyLinearVelocity = Vector3.zero end
end))

local siguienteEscaneo = { enemigos = 0, cofres = 0, islas = 0, portales = 0, jefes = 0, frutas = 0 }
local ultimaClaveIslas, ultimoResaltado, ultimoEscaneoResaltado = "", 0, 0
local ultimoError, ultimoTick = nil, os.clock()

local function escaneoSeguro(fn)
	local ok, err = pcall(fn)
	if not ok and err ~= ultimoError then
		warn("[KAB] escaneo: " .. tostring(err))
		ultimoError = err
	end
end

local function cuerpoDelTick()
	local ahora = os.clock()
	ultimoTick = ahora

	if ahora >= siguienteEscaneo.enemigos then
		siguienteEscaneo.enemigos = ahora + CONFIGURACION.Intervalos.enemigos
		escaneoSeguro(escanearEnemigos)
	end
	if ahora >= siguienteEscaneo.jefes then
		siguienteEscaneo.jefes = ahora + CONFIGURACION.Intervalos.jefes
		escaneoSeguro(escanearJefes)
	end
	if ahora >= siguienteEscaneo.cofres then
		siguienteEscaneo.cofres = ahora + CONFIGURACION.Intervalos.cofres
		escaneoSeguro(escanearCofres)
	end
	if ahora >= siguienteEscaneo.portales then
		siguienteEscaneo.portales = ahora + CONFIGURACION.Intervalos.portales
		escaneoSeguro(escanearPortales)
	end
	if ahora >= siguienteEscaneo.islas then
		siguienteEscaneo.islas = ahora + CONFIGURACION.Intervalos.islas
		escaneoSeguro(escanearIslas)

		if Escaneo.claveIslas ~= ultimaClaveIslas then
			ultimaClaveIslas = Escaneo.claveIslas
			if Estado.Resaltado then reconstruirResaltado() end
			if refrescarDesplegable then refrescarDesplegable() end
		end
	end

	if Estado.Frutas then
		if ahora >= siguienteEscaneo.frutas then
			siguienteEscaneo.frutas = ahora + CONFIGURACION.Intervalos.frutas
			escaneoSeguro(escanearFrutas)
		end
		actualizarFrutas()
	end

	if Estado.Resaltado then
		if #Escaneo.islas == 0 then
			if ahora - ultimoEscaneoResaltado > 1 then
				ultimoEscaneoResaltado = ahora
				escaneoSeguro(escanearIslas)
			end
		elseif ahora - ultimoResaltado > 0.15 then
			ultimoResaltado = ahora
			actualizarResaltado()
		end
	end

	local conductor = conductorActivo()
	if conductor ~= "teletransporte" and Vuelo.bloqueado then Vuelo.liberar() end

	if conductor == "farmeo" or conductor == "jefes" or conductor == "raids" then
		iniciarClicador()
	else
		detenerClicador()
	end

	if conductor == "teletransporte" then
		tickTeletransporte(ahora)
	elseif conductor == "jefes" then
		tickJefes(ahora)
	elseif conductor == "farmeo" then
		tickFarmeo(ahora)
	elseif conductor == "cofres" then
		tickCofres(ahora)
	elseif conductor == "raids" then
		tickRaids(ahora)
	else
		Combate.Objetivo = nil
		Combate.EnAlcance = false
		Combate.EnPantalla = false
		Combate.Pantalla = nil
		Vuelo.aterrizar()
	end

	if Aviso then
		ponerAviso(true, Aviso)
		Aviso = nil
	end
end

local function iniciarBuclePrincipal()
	Nucleo.IdBucle += 1
	local miId = Nucleo.IdBucle
	task.spawn(function()
		ultimoTick = os.clock()
		while Nucleo.Activo and Nucleo.IdBucle == miId do
			task.wait(0.1)
			local ok, err = pcall(cuerpoDelTick)
			if not ok and err ~= ultimoError then
				warn("[KAB] bucle: " .. tostring(err))
				ultimoError = err
			end
		end
	end)
end

local function iniciarVigilancia()
	task.spawn(function()
		while Nucleo.Activo do
			task.wait(1)
			if os.clock() - ultimoTick > 5 then
				warn("[KAB] bucle atascado, reiniciando")
				ultimoTick = os.clock()
				iniciarBuclePrincipal()
			end
		end
	end)
end

rastrear(JugadorLocal.CharacterAdded:Connect(function(personaje)
	task.wait(0.4)
	Combate.Objetivo, Combate.Equipada = nil, nil
	Combate.EnPantalla, Combate.EnAlcance, Combate.Pantalla = false, false, nil
	if Vuelo.activo then
		local _, raiz, hum = obtenerPersonaje()
		if raiz and hum then
			ajustarColisionesPersonaje(personaje, true)
			hum.PlatformStand = true
			hum.AutoRotate = false
			Vuelo.posicionFija = raiz.Position
			Vuelo.objetivo = raiz.Position
		end
	end
end))
--// ============================================================
--// PARTE 10/10 · Interfaz (trozos A a R)
--// ============================================================

local Paginas = {}
local Interruptores = {}
local ordenDiseno = 0
local minimizarInterfaz, restaurarInterfaz, destruirInterfaz, soltarTodo

Interfaz.Pantalla = Instance.new("ScreenGui")
Interfaz.Pantalla.Name = NOMBRE_INTERFAZ
Interfaz.Pantalla.ResetOnSpawn = false
Interfaz.Pantalla.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Interfaz.Pantalla.Parent = InterfazJugador

Interfaz.Carga = Instance.new("Frame")
Interfaz.Carga.Size = UDim2.fromOffset(300, 118)
Interfaz.Carga.AnchorPoint = Vector2.new(0.5, 0.5)
Interfaz.Carga.Position = UDim2.fromScale(0.5, 0.5)
Interfaz.Carga.BackgroundColor3 = Color3.fromRGB(9, 13, 24)
Interfaz.Carga.BackgroundTransparency = 0.06
Interfaz.Carga.BorderSizePixel = 0
Interfaz.Carga.ZIndex = 100
Interfaz.Carga.Parent = Interfaz.Pantalla
agregarEsquina(Interfaz.Carga, 12)
adjuntarLED(agregarBorde(Interfaz.Carga, Color3.fromRGB(255, 255, 255), 2, 0), 0)

local cargaTitulo = Instance.new("TextLabel")
cargaTitulo.Size = UDim2.new(1, -20, 0, 30)
cargaTitulo.Position = UDim2.fromOffset(10, 16)
cargaTitulo.BackgroundTransparency = 1
cargaTitulo.Text = "KAB HUB DOMINA"
cargaTitulo.TextColor3 = Color3.fromRGB(255, 255, 255)
cargaTitulo.Font = Enum.Font.GothamBlack
cargaTitulo.TextSize = 19
cargaTitulo.ZIndex = 101
cargaTitulo.Parent = Interfaz.Carga
adjuntarLED(cargaTitulo, 15)

local cargaBarra = Instance.new("Frame")
cargaBarra.Size = UDim2.new(1, -32, 0, 8)
cargaBarra.Position = UDim2.fromOffset(16, 62)
cargaBarra.BackgroundColor3 = Color3.fromRGB(24, 32, 50)
cargaBarra.BorderSizePixel = 0
cargaBarra.ZIndex = 101
cargaBarra.Parent = Interfaz.Carga
agregarEsquina(cargaBarra, 4)

Interfaz.CargaRelleno = Instance.new("Frame")
Interfaz.CargaRelleno.Size = UDim2.fromScale(0, 1)
Interfaz.CargaRelleno.BackgroundColor3 = CONFIGURACION.Cian
Interfaz.CargaRelleno.BorderSizePixel = 0
Interfaz.CargaRelleno.ZIndex = 102
Interfaz.CargaRelleno.Parent = cargaBarra
agregarEsquina(Interfaz.CargaRelleno, 4)

Interfaz.CargaEstado = Instance.new("TextLabel")
Interfaz.CargaEstado.Size = UDim2.new(1, -20, 0, 16)
Interfaz.CargaEstado.Position = UDim2.fromOffset(10, 82)
Interfaz.CargaEstado.BackgroundTransparency = 1
Interfaz.CargaEstado.Text = "Iniciando..."
Interfaz.CargaEstado.TextColor3 = CONFIGURACION.TextoApagado
Interfaz.CargaEstado.Font = Enum.Font.GothamMedium
Interfaz.CargaEstado.TextSize = 11
Interfaz.CargaEstado.ZIndex = 101
Interfaz.CargaEstado.Parent = Interfaz.Carga

Interfaz.Atenuador = Instance.new("Frame")
Interfaz.Atenuador.Size = UDim2.fromScale(1, 1)
Interfaz.Atenuador.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Interfaz.Atenuador.BackgroundTransparency = 0.35
Interfaz.Atenuador.BorderSizePixel = 0
Interfaz.Atenuador.Visible = false
Interfaz.Atenuador.Active = true
Interfaz.Atenuador.ZIndex = 90
Interfaz.Atenuador.Parent = Interfaz.Pantalla
--// ---------- 10B · marco y barra ----------
Interfaz.BaseSize = UDim2.fromOffset(520, 340)

local principal = Instance.new("Frame")
principal.Size = UDim2.fromOffset(0, 0)
principal.AnchorPoint = Vector2.new(0.5, 0.5)
principal.Position = UDim2.fromScale(0.5, 0.5)
principal.BackgroundColor3 = CONFIGURACION.AzulMarino
principal.BorderSizePixel = 0
principal.ClipsDescendants = true
principal.Visible = false
principal.Parent = Interfaz.Pantalla
Interfaz.Marco = principal
agregarEsquina(principal, 14)
adjuntarLED(agregarBorde(principal, Color3.fromRGB(255, 255, 255), 2.8, 0), 0)

Interfaz.Escala = Instance.new("UIScale")
Interfaz.Escala.Scale = CONFIGURACION.EscalasTamano.Mediano
Interfaz.Escala.Parent = principal

local fondo = Instance.new("ImageLabel")
fondo.Size = UDim2.fromScale(1, 1)
fondo.BackgroundTransparency = 1
fondo.Image = CONFIGURACION.ImagenFondo
fondo.ImageTransparency = CONFIGURACION.TransparenciaImagen
fondo.ScaleType = Enum.ScaleType.Crop
fondo.ZIndex = 1
fondo.Parent = principal

local capa = Instance.new("Frame")
capa.Size = UDim2.fromScale(1, 1)
capa.BackgroundColor3 = CONFIGURACION.AzulMarino
capa.BackgroundTransparency = CONFIGURACION.TransparenciaCapa
capa.BorderSizePixel = 0
capa.ZIndex = 2
capa.Parent = principal

local barra = Instance.new("Frame")
barra.Size = UDim2.new(1, 0, 0, 44)
barra.BackgroundColor3 = Color3.fromRGB(9, 13, 24)
barra.BackgroundTransparency = 0.22
barra.BorderSizePixel = 0
barra.ZIndex = 5
barra.Parent = principal
Interfaz.Barra = barra

local divisor = Instance.new("Frame")
divisor.Size = UDim2.new(1, 0, 0, 2)
divisor.Position = UDim2.new(0, 0, 1, -2)
divisor.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
divisor.BackgroundTransparency = 0.25
divisor.BorderSizePixel = 0
divisor.ZIndex = 5
divisor.Parent = barra
adjuntarLED(divisor, 0)

local titulo = Instance.new("TextLabel")
titulo.Size = UDim2.new(1, -150, 1, 0)
titulo.Position = UDim2.fromOffset(16, 0)
titulo.BackgroundTransparency = 1
titulo.Text = CONFIGURACION.Titulo .. "  " .. CONFIGURACION.Version
titulo.TextColor3 = Color3.fromRGB(255, 255, 255)
titulo.Font = Enum.Font.GothamBlack
titulo.TextSize = 17
titulo.TextXAlignment = Enum.TextXAlignment.Left
titulo.ZIndex = 6
titulo.Parent = barra
adjuntarLED(titulo, 20)

local contenedor = Instance.new("Frame")
contenedor.Size = UDim2.fromOffset(112, 30)
contenedor.AnchorPoint = Vector2.new(1, 0.5)
contenedor.Position = UDim2.new(1, -10, 0.5, 0)
contenedor.BackgroundTransparency = 1
contenedor.ZIndex = 6
contenedor.Parent = barra

local filaBotones = Instance.new("UIListLayout")
filaBotones.FillDirection = Enum.FillDirection.Horizontal
filaBotones.HorizontalAlignment = Enum.HorizontalAlignment.Right
filaBotones.VerticalAlignment = Enum.VerticalAlignment.Center
filaBotones.Padding = UDim.new(0, 8)
filaBotones.Parent = contenedor

local botonSoltar = Instance.new("TextButton")
botonSoltar.Size = UDim2.fromOffset(30, 30)
botonSoltar.BackgroundColor3 = Color3.fromRGB(30, 70, 50)
botonSoltar.BackgroundTransparency = 0.15
botonSoltar.Text = "v"
botonSoltar.TextColor3 = CONFIGURACION.BlancoTexto
botonSoltar.Font = Enum.Font.GothamBold
botonSoltar.TextSize = 16
botonSoltar.ZIndex = 7
botonSoltar.Parent = contenedor
Interfaz.BotonSoltar = botonSoltar
agregarEsquina(botonSoltar, 8)
agregarBorde(botonSoltar, CONFIGURACION.VerdeActivo, 1, 0.45)

local botonMin = Instance.new("TextButton")
botonMin.Size = UDim2.fromOffset(30, 30)
botonMin.BackgroundColor3 = CONFIGURACION.FondoPanel
botonMin.BackgroundTransparency = 0.15
botonMin.Text = "-"
botonMin.TextColor3 = CONFIGURACION.BlancoTexto
botonMin.Font = Enum.Font.GothamBold
botonMin.TextSize = 20
botonMin.ZIndex = 7
botonMin.Parent = contenedor
Interfaz.BotonMinimizar = botonMin
agregarEsquina(botonMin, 8)
agregarBorde(botonMin, Color3.fromRGB(120, 145, 200), 1, 0.45)

local botonCerrar = Instance.new("TextButton")
botonCerrar.Size = UDim2.fromOffset(30, 30)
botonCerrar.BackgroundColor3 = CONFIGURACION.RojoPeligro
botonCerrar.BackgroundTransparency = 0.15
botonCerrar.Text = "X"
botonCerrar.TextColor3 = CONFIGURACION.BlancoTexto
botonCerrar.Font = Enum.Font.GothamBold
botonCerrar.TextSize = 14
botonCerrar.ZIndex = 7
botonCerrar.Parent = contenedor
Interfaz.BotonCerrar = botonCerrar
agregarEsquina(botonCerrar, 8)
agregarBorde(botonCerrar, Color3.fromRGB(255, 130, 130), 1, 0.45)
--// ---------- 10C · aviso ----------
local aviso = Instance.new("Frame")
aviso.Size = UDim2.new(1, -24, 0, 28)
aviso.AnchorPoint = Vector2.new(0.5, 1)
aviso.Position = UDim2.new(0.5, 0, 1, -8)
aviso.BackgroundColor3 = Color3.fromRGB(32, 22, 12)
aviso.BackgroundTransparency = 0.12
aviso.BorderSizePixel = 0
aviso.Visible = false
aviso.ZIndex = 15
aviso.Parent = principal
Interfaz.AvisoInferior = aviso
agregarEsquina(aviso, 8)
agregarBorde(aviso, CONFIGURACION.Ambar, 1.3, 0.1)

local etiquetaAviso = Instance.new("TextLabel")
etiquetaAviso.Size = UDim2.fromScale(1, 1)
etiquetaAviso.BackgroundTransparency = 1
etiquetaAviso.Text = ""
etiquetaAviso.TextColor3 = CONFIGURACION.Ambar
etiquetaAviso.Font = Enum.Font.GothamBold
etiquetaAviso.TextSize = 12
etiquetaAviso.ZIndex = 16
etiquetaAviso.Parent = aviso
Interfaz.AvisoInferiorEtiqueta = etiquetaAviso
--// ---------- 10D · barra lateral ----------
local barraLateral = Instance.new("ScrollingFrame")
barraLateral.Size = UDim2.new(0, 136, 1, -60)
barraLateral.Position = UDim2.fromOffset(10, 50)
barraLateral.BackgroundColor3 = CONFIGURACION.FondoBarra
barraLateral.BackgroundTransparency = 0.34
barraLateral.BorderSizePixel = 0
barraLateral.ScrollBarThickness = 2
barraLateral.CanvasSize = UDim2.new(0, 0, 0, 0)
barraLateral.AutomaticCanvasSize = Enum.AutomaticSize.Y
barraLateral.ZIndex = 5
barraLateral.Parent = principal
agregarEsquina(barraLateral, 10)
agregarBorde(barraLateral, Color3.fromRGB(90, 120, 180), 1, 0.6)

local relleno = Instance.new("UIPadding")
relleno.PaddingTop = UDim.new(0, 8)
relleno.PaddingBottom = UDim.new(0, 8)
relleno.PaddingLeft = UDim.new(0, 8)
relleno.PaddingRight = UDim.new(0, 8)
relleno.Parent = barraLateral

local listaLateral = Instance.new("UIListLayout")
listaLateral.Padding = UDim.new(0, 7)
listaLateral.SortOrder = Enum.SortOrder.LayoutOrder
listaLateral.Parent = barraLateral

local contenedorPaginas = Instance.new("Frame")
contenedorPaginas.Size = UDim2.new(1, -164, 1, -60)
contenedorPaginas.Position = UDim2.fromOffset(154, 50)
contenedorPaginas.BackgroundColor3 = CONFIGURACION.FondoPanel
contenedorPaginas.BackgroundTransparency = 0.36
contenedorPaginas.BorderSizePixel = 0
contenedorPaginas.ClipsDescendants = true
contenedorPaginas.ZIndex = 5
contenedorPaginas.Parent = principal
agregarEsquina(contenedorPaginas, 10)
agregarBorde(contenedorPaginas, Color3.fromRGB(90, 120, 180), 1, 0.6)
--// ---------- 10E · pestañas ----------
local function seleccionarPestana(nombre)
	for nombrePestana, datos in pairs(Paginas) do
		local activa = (nombrePestana == nombre)
		datos.Pagina.Visible = activa
		animar(datos.Boton, 0.15, {
			BackgroundColor3 = activa and Color3.fromRGB(28, 42, 76) or Color3.fromRGB(16, 22, 38),
			BackgroundTransparency = activa and 0.10 or 0.35,
		})
		datos.Borde.Transparency = activa and 0.10 or 0.78
		datos.Etiqueta.TextColor3 = activa and CONFIGURACION.BlancoTexto or CONFIGURACION.TextoApagado
	end
end

local ordenPestana = 0
Interfaz.CrearPestana = function(nombrePestana)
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
	agregarEsquina(boton, 8)
	local borde = agregarBorde(boton, CONFIGURACION.Cian, 1.3, 0.78)

	local etiqueta = Instance.new("TextLabel")
	etiqueta.Size = UDim2.new(1, -16, 1, 0)
	etiqueta.Position = UDim2.fromOffset(10, 0)
	etiqueta.BackgroundTransparency = 1
	etiqueta.Text = nombrePestana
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
	pagina.CanvasSize = UDim2.new(0, 0, 0, 0)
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

	Paginas[nombrePestana] = { Boton = boton, Borde = borde, Etiqueta = etiqueta, Pagina = pagina }
	rastrear(boton.MouseButton1Click:Connect(function() seleccionarPestana(nombrePestana) end))
	return pagina
end
--// ---------- 10F · constructores ----------
local function crearEncabezado(padre, texto)
	ordenDiseno += 1
	local encabezado = Instance.new("TextLabel")
	encabezado.Size = UDim2.new(1, 0, 0, 18)
	encabezado.BackgroundTransparency = 1
	encabezado.Text = texto
	encabezado.TextColor3 = CONFIGURACION.Dorado
	encabezado.Font = Enum.Font.GothamBlack
	encabezado.TextSize = 11
	encabezado.TextXAlignment = Enum.TextXAlignment.Left
	encabezado.LayoutOrder = ordenDiseno
	encabezado.ZIndex = 7
	encabezado.Parent = padre
	return encabezado
end

local function crearTarjeta(padre, alto)
	ordenDiseno += 1
	local tarjeta = Instance.new("Frame")
	tarjeta.Size = UDim2.new(1, 0, 0, alto)
	tarjeta.BackgroundColor3 = CONFIGURACION.FondoTarjeta
	tarjeta.BackgroundTransparency = 0.22
	tarjeta.BorderSizePixel = 0
	tarjeta.LayoutOrder = ordenDiseno
	tarjeta.ZIndex = 7
	tarjeta.Parent = padre
	agregarEsquina(tarjeta, 10)
	local borde = agregarBorde(tarjeta, Color3.fromRGB(90, 120, 180), 1.1, 0.55)
	return tarjeta, borde
end

local function crearInterruptor(padre, tituloTexto, descripcionTexto, alCambiar)
	local tarjeta, borde = crearTarjeta(padre, 62)

	local titulo = Instance.new("TextLabel")
	titulo.Size = UDim2.new(1, -78, 0, 20)
	titulo.Position = UDim2.fromOffset(12, 9)
	titulo.BackgroundTransparency = 1
	titulo.Text = tituloTexto
	titulo.TextColor3 = CONFIGURACION.BlancoTexto
	titulo.Font = Enum.Font.GothamBold
	titulo.TextSize = 13
	titulo.TextXAlignment = Enum.TextXAlignment.Left
	titulo.ZIndex = 8
	titulo.Parent = tarjeta

	local descripcion = Instance.new("TextLabel")
	descripcion.Size = UDim2.new(1, -78, 0, 24)
	descripcion.Position = UDim2.fromOffset(12, 30)
	descripcion.BackgroundTransparency = 1
	descripcion.Text = descripcionTexto
	descripcion.TextColor3 = CONFIGURACION.TextoApagado
	descripcion.Font = Enum.Font.Gotham
	descripcion.TextSize = 11
	descripcion.TextWrapped = true
	descripcion.TextXAlignment = Enum.TextXAlignment.Left
	descripcion.ZIndex = 8
	descripcion.Parent = tarjeta

	local palanca = Instance.new("TextButton")
	palanca.Size = UDim2.fromOffset(48, 24)
	palanca.AnchorPoint = Vector2.new(1, 0.5)
	palanca.Position = UDim2.new(1, -12, 0.5, 0)
	palanca.BackgroundColor3 = Color3.fromRGB(45, 55, 76)
	palanca.Text = ""
	palanca.AutoButtonColor = false
	palanca.ZIndex = 8
	palanca.Parent = tarjeta
	agregarEsquina(palanca, 12)

	local perilla = Instance.new("Frame")
	perilla.Size = UDim2.fromOffset(18, 18)
	perilla.AnchorPoint = Vector2.new(0, 0.5)
	perilla.Position = UDim2.new(0, 3, 0.5, 0)
	perilla.BackgroundColor3 = CONFIGURACION.BlancoTexto
	perilla.BorderSizePixel = 0
	perilla.ZIndex = 9
	perilla.Parent = palanca
	agregarEsquina(perilla, 9)

	local encendido = false
	local control = {}
	function control.Poner(valor, silencioso)
		encendido = valor and true or false
		animar(palanca, 0.16, {
			BackgroundColor3 = encendido and CONFIGURACION.VerdeActivo or Color3.fromRGB(45, 55, 76),
		})
		animar(perilla, 0.16, {
			Position = encendido and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		})
		borde.Color = encendido and CONFIGURACION.VerdeActivo or Color3.fromRGB(90, 120, 180)
		borde.Transparency = encendido and 0.15 or 0.55
		if not silencioso and alCambiar then alCambiar(encendido) end
	end
	function control.Leer() return encendido end
	rastrear(palanca.MouseButton1Click:Connect(function() control.Poner(not encendido, false) end))
	return control
end
--// ---------- 10G · segmentado ----------
local function crearSegmentado(padre, tituloTexto, opciones, alElegir)
	local tarjeta = crearTarjeta(padre, 80)

	local titulo = Instance.new("TextLabel")
	titulo.Size = UDim2.new(1, -24, 0, 22)
	titulo.Position = UDim2.fromOffset(12, 8)
	titulo.BackgroundTransparency = 1
	titulo.Text = tituloTexto
	titulo.TextColor3 = CONFIGURACION.BlancoTexto
	titulo.Font = Enum.Font.GothamBold
	titulo.TextSize = 12
	titulo.TextXAlignment = Enum.TextXAlignment.Left
	titulo.ZIndex = 8
	titulo.Parent = tarjeta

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

	local botones = {}
	local api = {}

	function api.Aplicar(clave, silencioso)
		for k, datos in pairs(botones) do
			local activo = (k == clave)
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
		local boton = Instance.new("TextButton")
		boton.Size = UDim2.new(0.333, -6, 1, 0)
		boton.BackgroundColor3 = Color3.fromRGB(22, 28, 46)
		boton.Text = opcion.Texto
		boton.TextColor3 = CONFIGURACION.TextoApagado
		boton.Font = Enum.Font.GothamBold
		boton.TextSize = 12
		boton.ZIndex = 9
		boton.Parent = fila
		agregarEsquina(boton, 8)
		local borde = agregarBorde(boton, Color3.fromRGB(80, 100, 145), 1.2, 0.65)
		botones[opcion.Clave] = { Boton = boton, Borde = borde }
		rastrear(boton.MouseButton1Click:Connect(function() api.Aplicar(opcion.Clave, false) end))
	end

	api.Aplicar(opciones[1].Clave, true)
	return api
end
--// ---------- 10H · desplegable ----------
local function crearDesplegable(padre, marcador, alturaAbierta)
	ordenDiseno += 1
	local caja = Instance.new("Frame")
	caja.Size = UDim2.new(1, 0, 0, 38)
	caja.BackgroundColor3 = CONFIGURACION.FondoTarjeta
	caja.BackgroundTransparency = 0.20
	caja.BorderSizePixel = 0
	caja.ClipsDescendants = true
	caja.LayoutOrder = ordenDiseno
	caja.ZIndex = 7
	caja.Parent = padre
	agregarEsquina(caja, 9)
	agregarBorde(caja, CONFIGURACION.Cian, 1.1, 0.55)

	local cabecera = Instance.new("TextButton")
	cabecera.Size = UDim2.new(1, 0, 0, 38)
	cabecera.BackgroundTransparency = 1
	cabecera.Text = ""
	cabecera.ZIndex = 8
	cabecera.Parent = caja

	local titulo = Instance.new("TextLabel")
	titulo.Size = UDim2.new(1, -40, 1, 0)
	titulo.Position = UDim2.fromOffset(12, 0)
	titulo.BackgroundTransparency = 1
	titulo.Text = marcador
	titulo.TextColor3 = CONFIGURACION.BlancoTexto
	titulo.Font = Enum.Font.GothamBold
	titulo.TextSize = 12
	titulo.TextXAlignment = Enum.TextXAlignment.Left
	titulo.ZIndex = 9
	titulo.Parent = cabecera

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

	local lista = Instance.new("ScrollingFrame")
	lista.Size = UDim2.new(1, -12, 0, alturaAbierta - 46)
	lista.Position = UDim2.fromOffset(6, 40)
	lista.BackgroundTransparency = 1
	lista.BorderSizePixel = 0
	lista.ScrollBarThickness = 3
	lista.CanvasSize = UDim2.new(0, 0, 0, 0)
	lista.AutomaticCanvasSize = Enum.AutomaticSize.Y
	lista.ZIndex = 8
	lista.Parent = caja

	local ordenLista = Instance.new("UIListLayout")
	ordenLista.Padding = UDim.new(0, 4)
	ordenLista.Parent = lista

	local abierto = false
	local api = {}

	function api.PonerAbierto(valor)
		abierto = valor
		flecha.Text = abierto and "^" or "v"
		animar(caja, 0.18, { Size = UDim2.new(1, 0, 0, abierto and alturaAbierta or 38) })
	end

	function api.PonerTexto(texto)
		titulo.Text = texto
  end
  function api.PonerOpciones(opciones)
		for _, hijo in ipairs(lista:GetChildren()) do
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
			vacio.Parent = lista
			return
		end
		for _, item in ipairs(opciones) do
			local opcion = Instance.new("TextButton")
			opcion.Size = UDim2.new(1, -6, 0, 28)
			opcion.BackgroundColor3 = Color3.fromRGB(22, 30, 52)
			opcion.BackgroundTransparency = 0.20
			opcion.Text = "  " .. item.Texto
			opcion.TextColor3 = CONFIGURACION.BlancoTexto
			opcion.Font = Enum.Font.GothamMedium
			opcion.TextSize = 12
			opcion.TextXAlignment = Enum.TextXAlignment.Left
			opcion.ZIndex = 9
			opcion.Parent = lista
			agregarEsquina(opcion, 6)
			rastrear(opcion.MouseButton1Click:Connect(function()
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
--// ---------- 10J · pestaña Farmeo ----------
local function apagarOtros(nombre)
	for clave, control in pairs(Interruptores) do
		if clave ~= nombre and control.Leer() then control.Poner(false) end
	end
end

local PaginaFarmeo = Interfaz.CrearPestana("Farmeo")
crearEncabezado(PaginaFarmeo, "ARMA DE COMBATE")

local DesplegableArmas = crearDesplegable(PaginaFarmeo, "Arma automática", 164)

local function refrescarListaArmas()
	local opciones = {}
	local cubiertas = {}

	for _, arma in ipairs(obtenerArmas()) do
		local categoria = clasificarHerramienta(arma.Name)
		if categoria then
			cubiertas[categoria] = true
			table.insert(opciones, {
				Texto = arma.Name,
				AlElegir = function()
					Estado.Arma = categoria
					Estado.Herramienta = arma.Name
					Combate.Equipada = nil
					Combate.UltimoEquipado = 0
					asegurarArma(true)
					Aviso = "Arma: " .. arma.Name
				end,
			})
		end
	end

	for _, clave in ipairs(CONFIGURACION.OrdenArmas) do
		if not cubiertas[clave] then
			local def = CONFIGURACION.Armas[clave]
			table.insert(opciones, {
				Texto = def.Etiqueta .. " (automática)",
				AlElegir = function()
					Estado.Arma = clave
					Estado.Herramienta = nil
					Combate.Equipada = nil
					Combate.UltimoEquipado = 0
					asegurarArma(true)
					Aviso = "Arma: " .. def.Etiqueta
				end,
			})
		end
	end

	DesplegableArmas.PonerOpciones(opciones)
end

crearEncabezado(PaginaFarmeo, "OPCIONES DE FARMEO")

local interruptorFarmeo
interruptorFarmeo = crearInterruptor(PaginaFarmeo, "Farmeo de nivel",
	"Vuela alto sobre el NPC más fuerte y lo golpea desde fuera de su alcance.",
	function(encendido)
		if encendido and not Estado.Arma then
			ponerAviso(true, "Elige un arma primero")
			interruptorFarmeo.Poner(false, true)
			return
		end
		if encendido then apagarOtros("Farmear") end
		Estado.Farmear = encendido
		if encendido then
			Vuelo.activar(true)
			Mision.Hasta = 0
			Combate.Equipada = nil
			asegurarArma(true)
			Aviso = "Farmeo activado"
			if CONFIGURACION.AutoMinimizar then
				task.delay(0.3, function()
					if Estado.Farmear and not Nucleo.Minimizado then minimizarInterfaz() end
				end)
			end
		else
			Combate.Objetivo = nil
			Combate.EnAlcance = false
			Vuelo.aterrizar()
			ponerAviso(false)
		end
	end)
Interruptores.Farmear = interruptorFarmeo
local interruptorCofres
interruptorCofres = crearInterruptor(PaginaFarmeo, "Auto cofres",
	"Recorre el mapa volando y abre cofres sin límite de rango.",
	function(encendido)
		if encendido then apagarOtros("Cofres") end
		Estado.Cofres = encendido
		if encendido then
			Vuelo.activar(true)
			Aviso = "Buscando cofres"
		else
			Cofre.Actual, Cofre.Hasta = nil, 0
			Vuelo.aterrizar()
			ponerAviso(false)
		end
	end)
Interruptores.Cofres = interruptorCofres

local interruptorJefes
interruptorJefes = crearInterruptor(PaginaFarmeo, "Auto jefes",
	"Busca jefes por todo el mar sin límite de rango y los ataca desde arriba.",
	function(encendido)
		if encendido and not Estado.Arma then
			ponerAviso(true, "Elige un arma primero")
			interruptorJefes.Poner(false, true)
			return
		end
		if encendido then apagarOtros("Jefes") end
		Estado.Jefes = encendido
		if encendido then
			Vuelo.activar(true)
			Combate.Equipada = nil
			asegurarArma(true)
			Aviso = "Buscando jefes"
			if CONFIGURACION.AutoMinimizar then
				task.delay(0.3, function()
					if Estado.Jefes and not Nucleo.Minimizado then minimizarInterfaz() end
				end)
			end
		else
			Combate.Objetivo = nil
			Combate.EnAlcance = false
			Vuelo.aterrizar()
			ponerAviso(false)
		end
	end)
Interruptores.Jefes = interruptorJefes
--// ---------- 10L · raids · frutas · teletransporte ----------
local PaginaRaids = Interfaz.CrearPestana("Raids y resaltado")
crearEncabezado(PaginaRaids, "RAIDS Y VISUALIZACIÓN")

local interruptorRaids
interruptorRaids = crearInterruptor(PaginaRaids, "Auto raid",
	"Vuela a Fábrica y mata al jefe que está ahí.",
	function(encendido)
		if encendido and not Estado.Arma then
			ponerAviso(true, "Elige un arma primero")
			interruptorRaids.Poner(false, true)
			return
		end
		if encendido then apagarOtros("Raids") end
		Estado.Raids = encendido
		if encendido then
			Vuelo.activar(true)
			Combate.Equipada = nil
			asegurarArma(true)
			Aviso = "Buscando Fábrica"
			if CONFIGURACION.AutoMinimizar then
				task.delay(0.3, function()
					if Estado.Raids and not Nucleo.Minimizado then minimizarInterfaz() end
				end)
			end
		else
			Combate.Objetivo = nil
			Combate.EnAlcance = false
			Vuelo.aterrizar()
			ponerAviso(false)
		end
	end)
Interruptores.Raids = interruptorRaids

crearInterruptor(PaginaRaids, "ESP de frutas",
	"Marca la fruta tirada, su rareza y su distancia. El color indica la rareza.",
	function(encendido)
		Estado.Frutas = encendido
		ponerFrutas(encendido)
		if encendido then
			Aviso = "Buscando frutas en el suelo"
			escanearFrutas()
			actualizarFrutas()
		else
			limpiarFrutas()
		end
	end)

crearInterruptor(PaginaRaids, "Resaltado de islas",
	"Muestra el nombre de cada isla y su distancia en tiempo real.",
	function(encendido)
		Estado.Resaltado = encendido
		if encendido then
			ponerResaltado(false)
			Aviso = "Buscando islas para el resaltado"
			task.spawn(function()
				for _ = 1, 25 do
					if not Estado.Resaltado then return end
					escanearIslas()
					if #Escaneo.islas > 0 then break end
					task.wait(0.6)
				end
				if Estado.Resaltado then ponerResaltado(true) end
			end)
		else
			ponerResaltado(false)
			ponerAviso(false)
		end
	end)

local PaginaTeleport = Interfaz.CrearPestana("Teletransporte")
crearEncabezado(PaginaTeleport, "SELECCIÓN DE DESTINO")

local DesplegableIslas = crearDesplegable(PaginaTeleport, "Seleccionar isla...", 164)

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

local interruptorTeleport
interruptorTeleport = crearInterruptor(PaginaTeleport, "Activar teletransporte",
	"Vuela a la isla elegida, aterriza y bloquea al personaje.",
	function(encendido)
		if encendido then
			if not islaElegida or not islaElegida.Objeto.Parent then
				ponerAviso(true, "Elige una isla primero")
				interruptorTeleport.Poner(false, true)
				return
			end
			if not iniciarTeletransporte(islaElegida) then
				ponerAviso(true, "No se pudo calcular el aterrizaje")
				interruptorTeleport.Poner(false, true)
				return
			end
			apagarOtros("Teletransporte")
		else
			detenerTeletransporte()
			ponerAviso(false)
		end
	end)
Interruptores.Teletransporte = interruptorTeleport
--// ---------- 10M · ajustes ----------
local PaginaAjustes = Interfaz.CrearPestana("Ajustes")

crearEncabezado(PaginaAjustes, "CÁMARA")
crearInterruptor(PaginaAjustes, "Bloqueo de cámara",
	"La cámara sigue al objetivo automáticamente. Apágalo si prefieres moverla tú.",
	function(encendido) Estado.BloqueoCamara = encendido end)

crearEncabezado(PaginaAjustes, "MODO DE ENTRADA")
crearSegmentado(PaginaAjustes, "Móvil sin cursor · PC con mouse real", {
	{ Clave = "auto", Texto = "Automático" },
	{ Clave = "movil", Texto = "Móvil" },
	{ Clave = "pc", Texto = "PC" },
}, function(clave)
	Estado.ModoEntrada = clave
	Entrada.modo = detectarModo()
end)

crearEncabezado(PaginaAjustes, "TAMAÑO DE LA INTERFAZ")
crearSegmentado(PaginaAjustes, "Tamaño de la interfaz", {
	{ Clave = "Pequeno", Texto = "Pequeño" },
	{ Clave = "Mediano", Texto = "Mediano" },
	{ Clave = "Grande", Texto = "Grande" },
}, function(clave)
	animar(Interfaz.Escala, 0.20, { Scale = CONFIGURACION.EscalasTamano[clave] or 1.0 })
end)
--// ---------- 10N · confirmación · burbuja ----------
local cajaConfirmar = Instance.new("Frame")
cajaConfirmar.Size = UDim2.fromOffset(315, 145)
cajaConfirmar.AnchorPoint = Vector2.new(0.5, 0.5)
cajaConfirmar.Position = UDim2.fromScale(0.5, 0.5)
cajaConfirmar.BackgroundColor3 = Color3.fromRGB(15, 20, 34)
cajaConfirmar.BackgroundTransparency = 0.04
cajaConfirmar.BorderSizePixel = 0
cajaConfirmar.ZIndex = 91
cajaConfirmar.Parent = Interfaz.Atenuador
agregarEsquina(cajaConfirmar, 12)
adjuntarLED(agregarBorde(cajaConfirmar, Color3.fromRGB(255, 255, 255), 1.8, 0.1), 45)

local mensaje = Instance.new("TextLabel")
mensaje.Size = UDim2.new(1, -28, 0, 56)
mensaje.Position = UDim2.fromOffset(14, 16)
mensaje.BackgroundTransparency = 1
mensaje.Text = "¿Deseas eliminar el script de la pantalla?"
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
botonSi.Text = "Confirmar"
botonSi.TextColor3 = CONFIGURACION.BlancoTexto
botonSi.Font = Enum.Font.GothamBold
botonSi.TextSize = 14
botonSi.ZIndex = 92
botonSi.Parent = cajaConfirmar
Interfaz.BotonConfirmar = botonSi
agregarEsquina(botonSi, 8)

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
Interfaz.BotonCancelar = botonNo
agregarEsquina(botonNo, 8)

local burbuja = Instance.new("TextButton")
burbuja.Size = UDim2.fromOffset(CONFIGURACION.TamanoBurbuja, CONFIGURACION.TamanoBurbuja)
burbuja.AnchorPoint = Vector2.new(0.5, 0.5)
burbuja.Position = UDim2.new(0.07, 0, 0.22, 0)
burbuja.BackgroundColor3 = CONFIGURACION.AzulMarino
burbuja.Text = "HUB"
burbuja.TextColor3 = Color3.fromRGB(255, 255, 255)
burbuja.Font = Enum.Font.GothamBlack
burbuja.TextSize = 14
burbuja.AutoButtonColor = false
burbuja.Visible = false
burbuja.ZIndex = 95
burbuja.Parent = Interfaz.Pantalla
Interfaz.Burbuja = burbuja
agregarEsquina(burbuja, math.floor(CONFIGURACION.TamanoBurbuja / 2))
adjuntarLED(agregarBorde(burbuja, Color3.fromRGB(255, 255, 255), 2.5, 0), 90)

local anguloLED = 0
rastrear(ServicioEjecucion.Heartbeat:Connect(function(dt)
	if #DegradadosLED == 0 then return end
	anguloLED = (anguloLED + dt * 95) % 360
	for i, degradado in ipairs(DegradadosLED) do
		if degradado and degradado.Parent then degradado.Rotation = (anguloLED + (i * 25)) % 360 end
	end
end))
--// ---------- 10O · arrastre · minimizar · soltar ----------
local function hacerArrastrable(asa, destino, alTocar)
	local arrastrando, movido, entradaActiva = false, false, nil
	local posicionInicial, pixelInicial = nil, nil

	local function ventana()
		local camara = Espacio.CurrentCamera
		return camara and camara.ViewportSize or Vector2.new(1280, 720)
	end

	rastrear(asa.InputBegan:Connect(function(entrada)
		if entrada.UserInputType ~= Enum.UserInputType.MouseButton1
			and entrada.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		arrastrando, movido, entradaActiva, posicionInicial = true, false, entrada, entrada.Position
		local vp = ventana()
		local p = destino.Position
		pixelInicial = Vector2.new(p.X.Scale * vp.X + p.X.Offset, p.Y.Scale * vp.Y + p.Y.Offset)
	end))

	rastrear(ServicioEntradaUsuario.InputChanged:Connect(function(entrada)
		if not arrastrando or not destino.Parent then return end
		if entrada ~= entradaActiva
			and entrada.UserInputType ~= Enum.UserInputType.MouseMovement then return end

		local delta = entrada.Position - posicionInicial
		if delta.Magnitude > 8 then movido = true end
		if not movido then return end

		local vp = ventana()
		local mitadAncho, mitadAlto = destino.AbsoluteSize.X * 0.5, destino.AbsoluteSize.Y * 0.5
		destino.Position = UDim2.fromOffset(
			math.clamp(pixelInicial.X + delta.X, mitadAncho + 6, vp.X - mitadAncho - 6),
			math.clamp(pixelInicial.Y + delta.Y, mitadAlto + 6, vp.Y - mitadAlto - 40)
		)
	end))

	rastrear(ServicioEntradaUsuario.InputEnded:Connect(function(entrada)
		if not arrastrando or entrada ~= entradaActiva then return end
		arrastrando, entradaActiva, posicionInicial = false, nil, nil
		if not movido and alTocar then alTocar() end
	end))
end

function minimizarInterfaz()
	if Nucleo.Minimizado then return end
	Nucleo.Minimizado = true
	Interfaz.Atenuador.Visible = false
	Interfaz.Marco.Visible = false
	Interfaz.Burbuja.Size = UDim2.fromOffset(CONFIGURACION.TamanoBurbuja, CONFIGURACION.TamanoBurbuja)
	Interfaz.Burbuja.Visible = true
end

function restaurarInterfaz()
	if not Nucleo.Minimizado then return end
	Nucleo.Minimizado = false
	Interfaz.Burbuja.Visible = false
	Interfaz.Marco.Visible = true
end

function soltarTodo()
	for _, control in pairs(Interruptores) do
		if control.Leer() then control.Poner(false) end
	end
	Estado.Farmear, Estado.Cofres, Estado.Jefes, Estado.Raids = false, false, false, false
	Teletransporte.Activo, Teletransporte.Fase = false, "inactivo"
	Combate.Objetivo, Combate.EnPantalla, Combate.EnAlcance = nil, false, false
	detenerClicador()
	Vuelo.liberar()
	Vuelo.aterrizar()
	ponerAviso(true, "Aterrizado · todo apagado")
end
--// ---------- 10P · destrucción ----------
function destruirInterfaz()
	Nucleo.Activo = false
	detenerClicador()
	Estado.Farmear, Estado.Cofres, Estado.Jefes, Estado.Raids, Estado.Resaltado = false, false, false, false, false
	Estado.Frutas = false
	Estado.Arma, Estado.Herramienta = nil, nil
	Teletransporte.Activo, Teletransporte.Fase = false, "inactivo"
	islaElegida = nil
	Cofre.Actual, Cofre.Hasta = nil, 0
	Combate.Objetivo, Combate.Equipada, Combate.Pantalla = nil, nil, nil
	Combate.EnPantalla, Combate.EnAlcance = false, false
	ponerResaltado(false)
	limpiarFrutas()
	Vuelo.liberar()
	Vuelo.aterrizar()
	limpiarTodo(Conexiones)
	table.clear(DegradadosLED)
	Interfaz.Pantalla:Destroy()
	if getgenv().KAB_Destruir == destruirInterfaz then
		getgenv().KAB_Destruir = nil
	end
end

getgenv().KAB_Destruir = destruirInterfaz

hacerArrastrable(Interfaz.Barra, Interfaz.Marco, nil)
hacerArrastrable(Interfaz.Burbuja, Interfaz.Burbuja, restaurarInterfaz)

rastrear(Interfaz.BotonSoltar.MouseButton1Click:Connect(soltarTodo))
rastrear(Interfaz.BotonMinimizar.MouseButton1Click:Connect(minimizarInterfaz))
rastrear(Interfaz.BotonCerrar.MouseButton1Click:Connect(function()
	Interfaz.Atenuador.Visible = true
end))
rastrear(Interfaz.BotonCancelar.MouseButton1Click:Connect(function()
	Interfaz.Atenuador.Visible = false
end))
rastrear(Interfaz.BotonConfirmar.MouseButton1Click:Connect(destruirInterfaz))
--// ---------- 10Q · carga ----------
local function iniciarSecuenciaCarga()
	local pasos = {
		{ texto = "Enlazando interfaz...", avance = 0.12 },
		{ texto = "Leyendo enemigos...", avance = 0.30, accion = escanearEnemigos },
		{ texto = "Rastreando jefes...", avance = 0.48, accion = escanearJefes },
		{ texto = "Mapeando islas...", avance = 0.66, accion = escanearIslas },
		{ texto = "Detectando cofres y portales...", avance = 0.84, accion = function()
			escanearCofres()
			escanearPortales()
		end },
		{ texto = "Preparando armas...", avance = 1, accion = function()
			refrescarListaArmas()
			local elegida = elegirArmaAutomatica()
			if elegida then DesplegableArmas.PonerTexto(elegida.Name) end
		end },
	}

	for _, paso in ipairs(pasos) do
		if Interfaz.CargaEstado then Interfaz.CargaEstado.Text = paso.texto end
		animar(Interfaz.CargaRelleno, 0.22, { Size = UDim2.fromScale(paso.avance, 1) })
		if paso.accion then pcall(paso.accion) end
		task.wait(0.22)
	end

	refrescarListaArmas()
	local elegida = elegirArmaAutomatica()
	if elegida then
		DesplegableArmas.PonerTexto(elegida.Name)
	else
		DesplegableArmas.PonerTexto("Sin armas en el inventario")
	end

	seleccionarPestana("Farmeo")
	refrescarDesplegable()
	Interfaz.CargaEstado.Text = "Listo"
	task.wait(0.2)

	local salida = animar(Interfaz.Carga, 0.24, { BackgroundTransparency = 1 })
	salida.Completed:Wait()
	Interfaz.Carga:Destroy()
	Interfaz.Carga = nil
	Interfaz.CargaRelleno = nil
	Interfaz.CargaEstado = nil

	principal.Visible = true
	animar(principal, 0.26, { Size = Interfaz.BaseSize })
	task.wait(0.28)
	ponerAviso(true, "KAB HUB listo · elige arma y opción")

	print("[KAB] interfaz lista")
	iniciarBuclePrincipal()
	iniciarVigilancia()
end

iniciarSecuenciaCarga()
