--// ============================================================
--// KAB HUB v6.3 — EDICIÓN BLOX FRUITS
--// PARTE 1/3 · Guardas · servicios · configuración · utilidades
--// ============================================================

if getgenv().KAB_Destruir then
	pcall(getgenv().KAB_Destruir)
	getgenv().KAB_Destruir = nil
end

local Jugadores = game:GetService("Players")
local Ejecucion = game:GetService("RunService")
local Animacion = game:GetService("TweenService")
local EntradaUsuario = game:GetService("UserInputService")
local UsuarioVirtual = game:GetService("VirtualUser")
local Espacio = workspace

local okVIM, VIM = pcall(game.GetService, game, "VirtualInputManager")
local GestorVirtual = okVIM and VIM or nil

repeat task.wait(0.1) until Jugadores.LocalPlayer
local Jugador = Jugadores.LocalPlayer
local InterfazJugador = Jugador:WaitForChild("PlayerGui")

local CONFIGURACION = {
	Titulo = "KAB HUB",
	Version = "v6.3",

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

	RespuestaVuelo = 6,
	GiroVuelo = 6,
	SuavizadoVuelo = 9,
	VelocidadMaximaVuelo = 220,
	VelocidadAscenso = 150,
	AlturaSobreCabeza = 4.5,
	AlturaCrucero = 70,
	AlturaCruceroSuelo = 140,
	DistanciaDescenso = 190,
	DistanciaAscenso = 320,
	LongitudRayo = 1600,
	TamanoAura = 6.2,
	TexturaAura = "rbxassetid://5541532049",
	RangoCombate = 8,
	ToleranciaNivelFarm = 15,
	SoloMismoNivel = true,

	IntervaloClic = 0.03,
	IntervaloRefuerzo = 0.14,
	IntervaloHabilidad = 1.0,
	TeclasHabilidad = { "Z", "X", "C", "V" },
	BloqueoCamara = true,
	DesplazamientoApuntado = 1.5,
	VelocidadGiroCamara = 12,
	AutoMinimizar = true,
	TiempoAtascoVuelo = 2.2,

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

	ProfundidadEscaneo = 4,
	LimiteEscaneo = 9000,
	RadioEnemigos = 900,
	NombresJefe = {
		gorillaking = true, reygorila = true, bobby = true, saberexpert = true,
		fajita = true, thestrongest = true, elmasfuerte = true, swan = true, cisne = true,
		wysper = true, thundergod = true, diosdelrayo = true, cursedcaptain = true,
		capitanmaldito = true, ghostcaptain = true, darkbeard = true, barbanegra = true,
		greybeard = true, barbagris = true, iceadmiral = true, almirantehielo = true,
		cursedskeleton = true, esqueletomaldito = true, diamond = true, diamante = true,
		jeremy = true, seaking = true, reydelmar = true, fishmanlord = true,
		senordeloshombrespez = true, ripindra = true, stone = true, piedra = true,
		yeti = true, hydra = true, kraken = true, doughking = true, reymasa = true,
		longma = true, soulreaper = true, segadoredealmas = true, cakequeen = true,
		reinapastel = true, mammoth = true, mamut = true, kitsune = true,
	},

	TiempoMision = 30,
	DistanciaMision = 20,

	Intervalos = { escaneo = 2.4, jefes = 3.0, islas = 8.0, frutas = 3.0 },
	AlcanceCofre = 14,
	BloqueoCofre = 2.5,

	RadioLlegada = 18,
	TiempoAtascado = 3.5,

	CarpetasMapa = { "Map", "Islands", "Island", "World" },
	NombresFabrica = { "factory", "fabrica" },

	ClavesNivel = { "Level", "Nivel", "Lv", "Lvl" },
	PalabrasCofre = { "chest", "cofre", "caja", "treasure", "tesoro", "baul" },
	PalabrasAbrir = { "open", "abrir", "loot", "recoger" },
	PalabrasRaid = { "raid", "portal", "dungeon", "mazmorra" },
	PalabrasIsla = { "island", "isla" },
	PalabrasHerramientaPesca = { "rod", "caña", "cana", "pesc", "fish" },
	PalabrasTienda = { "shop", "buy", "sell", "dealer", "trade", "store", "tienda", "comprar",
		"vender", "boat", "barco", "teacher", "maestro", "spawn", "display" },

	ColoresRareza = {
		Comun = Color3.fromRGB(235, 235, 235),
		PocoComun = Color3.fromRGB(90, 220, 120),
		Rara = Color3.fromRGB(90, 160, 255),
		Legendaria = Color3.fromRGB(190, 110, 255),
		Mitica = Color3.fromRGB(255, 70, 70),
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
}

local IdMar = CONFIGURACION.LugaresMar[game.PlaceId] or 1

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
	local a = Animacion:Create(objeto,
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

local function normalizar(s)
	return (tostring(s or ""):lower():gsub("[^%a]", ""))
end

local function esPalabra(texto, clave)
	return (" " .. texto .. " "):find("%f[%a]" .. clave .. "%f[%A]") ~= nil
end

local function obtenerPersonaje()
	local p = Jugador.Character
	if not p then return nil, nil, nil end
	return p, p:FindFirstChild("HumanoidRootPart"), p:FindFirstChildOfClass("Humanoid")
end

local function esJugador(modelo)
	return Jugadores:GetPlayerFromCharacter(modelo) ~= nil
end

local function obtenerRaiz(modelo)
	if modelo:IsA("BasePart") then return modelo end
	local hum = modelo:FindFirstChildOfClass("Humanoid")
	return (hum and hum.RootPart) or modelo:FindFirstChild("HumanoidRootPart") or modelo.PrimaryPart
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

local function crearParamsRayo(ignorarAgua)
	local p = RaycastParams.new()
	p.FilterType = EXCLUIR_RAYO
	p.IgnoreWater = ignorarAgua ~= false
	local personaje = Jugador.Character
	p.FilterDescendantsInstances = personaje and { personaje } or {}
	return p
end

local function sueloEn(posicion)
	if not posicion then return nil end
	local params = crearParamsRayo(true)
	local origen = posicion + Vector3.new(0, CONFIGURACION.LongitudRayo, 0)
	local golpe = Espacio:Raycast(origen, Vector3.new(0, -CONFIGURACION.LongitudRayo * 2, 0), params)
	if golpe then return golpe.Position end
	return nil
end

local function estaEnSuelo(posicion, alcance)
	local params = crearParamsRayo(true)
	local golpe = Espacio:Raycast(posicion + Vector3.new(0, 2, 0),
		Vector3.new(0, -(alcance or 8), 0), params)
	return golpe ~= nil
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

local function fuentesDelMapa()
	local fuentes = {}
	for _, nombre in ipairs(CONFIGURACION.CarpetasMapa) do
		local f = Espacio:FindFirstChild(nombre)
		if f then table.insert(fuentes, f) end
	end
	if #fuentes == 0 then table.insert(fuentes, Espacio) end
	return fuentes
end

local Estado = {
	Farmear = false, Cofres = false, Jefes = false, Raids = false,
	Resaltado = false, Frutas = false, BloqueoCamara = true,
	ModoEntrada = "auto", Arma = nil, Herramienta = nil,
}

local Escaneo = {
	enemigos = {}, dadores = {}, cofres = {}, portales = {}, islas = {}, jefes = {},
	claveIslas = "",
}

local Nucleo = { Activo = true, Minimizado = false, IdBucle = 0 }
local Entrada = { modo = "pc" }

local Vuelo = {
	activo = false, bloqueado = false, objetivo = nil, posicionFija = nil,
	direccion = Vector3.new(0, 0, -1), velocidad = Vector3.zero,
	velocidadGuardada = nil, aura = nil, auraPartes = {}, resaltado = nil,
	colisionGuardada = nil,
}

local Combate = {
	Equipada = nil, UltimoEquipado = 0, Objetivo = nil, Pantalla = nil,
	EnPantalla = false, EnAlcance = false, UltimaHabilidad = 0,
}

local Clicador = { activo = false, ultimoRefuerzo = 0 }
local Cofre = { Actual = nil, Hasta = 0, Espera = 0 }
local Mision = { Hasta = 0, Dador = nil }
local Teletransporte = { Activo = false, Fase = "inactivo", Destino = nil }
local Resaltado = { carpeta = nil, etiquetas = {} }
local EspFrutas = { carpeta = nil, etiquetas = {} }

local islaElegida = nil
local Aviso = nil
local ponerAviso = function() end
local minimizarInterfaz, restaurarInterfaz, destruirInterfaz, soltarTodo
local refrescarDesplegable, refrescarListaArmas

local function detectarModo()
	if Estado.ModoEntrada == "movil" then return "movil" end
	if Estado.ModoEntrada == "pc" then return "pc" end
	if EntradaUsuario.TouchEnabled and not EntradaUsuario.KeyboardEnabled then
		return "movil"
	end
	return "pc"
end

Entrada.modo = detectarModo()

local function clicPantalla(x, y)
	if Entrada.modo == "movil" then
		pcall(function() UsuarioVirtual:ClickButton1(Vector2.new(x, y)) end)
	end
	if GestorVirtual then
		pcall(function() GestorVirtual:SendMouseButtonEvent(x, y, 0, true, game, 1) end)
		pcall(function() GestorVirtual:SendMouseButtonEvent(x, y, 0, false, game, 1) end)
	end
end

local function pulsarTecla(abajo, tecla)
	if GestorVirtual then
		pcall(function() GestorVirtual:SendKeyEvent(abajo, tecla, false, game) end)
		return
	end
	local fn = abajo and keypress or keyrelease
	if type(fn) == "function" then pcall(fn, tecla) end
end
--// ============================================================
--// PARTE 2/3 · Escaneo · vuelo · combate · teletransporte · bucle
--// ============================================================

local TIEMPO_NIVEL = 20
local cacheNivel = setmetatable({}, { __mode = "k" })

local function leerNivelEnemigo(modelo)
	local valor = modelo:FindFirstChild("Level")
	if valor and (valor:IsA("IntValue") or valor:IsA("NumberValue")) then return valor.Value end

	local atributo = modelo:GetAttribute("Level")
	if typeof(atributo) == "number" then return atributo end

	local directo = analizarNivel(modelo.Name)
	if directo then return directo end

	local cabeza = modelo:FindFirstChild("Head")
	if cabeza then
		local atributoCabeza = cabeza:GetAttribute("Level")
		if typeof(atributoCabeza) == "number" then return atributoCabeza end
	end

	local hum = modelo:FindFirstChildOfClass("Humanoid")
	if hum and hum.MaxHealth > 0 then
		return math.max(1, math.floor(hum.MaxHealth / 12.5))
	end
	return nil
end

local function obtenerNivelEnemigo(modelo, forzar)
	local registro = cacheNivel[modelo]
	local ahora = os.clock()
	if registro and not forzar and (ahora - registro.t) < TIEMPO_NIVEL then return registro.v end
	local nivel = leerNivelEnemigo(modelo)
	cacheNivel[modelo] = { v = nivel, t = ahora }
	return nivel
end

local cacheNivelJugador, tiempoNivelJugador = nil, 0

local function leerNivelJugador()
	local datos = Jugador:FindFirstChild("Data")
	local nv = primerNumero(datos, CONFIGURACION.ClavesNivel)
	if nv then return nv end

	local marcador = Jugador:FindFirstChild("leaderstats")
	nv = primerNumero(marcador, CONFIGURACION.ClavesNivel)
	if nv then return nv end

	local atributo = Jugador:GetAttribute("Level")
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

local function textoDeJefe(modelo)
	for _, d in ipairs(modelo:GetDescendants()) do
		if d:IsA("TextLabel") then
			if d.Text:match("^%[%d+:%d+%]$") then return true end
			local n = normalizar(d.Text)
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

	local nombre = normalizar(modelo.Name)
	if CONFIGURACION.NombresJefe[nombre] then return true end
	for clave in pairs(CONFIGURACION.NombresJefe) do
		if #clave > 4 and nombre:find(clave, 1, true) then return true end
	end
	if hum.MaxHealth >= 2000 and textoDeJefe(modelo) then return true end
	return false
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
	if objeto:FindFirstChild("Chest") then return true, prompt end
	return false, prompt
end

local function datosFruta(nombre)
	local limpio = (" " .. tostring(nombre):lower():gsub("[^%a]", " ") .. " ")
	for k, datos in pairs(CONFIGURACION.Frutas) do
		if esPalabra(limpio, k) then return datos end
	end
	local compacto = limpio:gsub("%s", "")
	for k, datos in pairs(CONFIGURACION.Frutas) do
		if compacto:find(k, 1, true) then return datos end
	end
	return nil
end

local function dentroDeTienda(objeto)
	local actual = objeto.Parent
	local saltos = 0
	while actual and actual ~= Espacio and saltos < 4 do
		local nombre = normalizar(actual.Name)
		if nombre:find("shop", 1, true) or nombre:find("store", 1, true)
			or nombre:find("tienda", 1, true) or nombre:find("dealer", 1, true)
			or nombre:find("spawn", 1, true) or nombre:find("display", 1, true) then
			return true
		end
		actual = actual.Parent
		saltos += 1
	end
	return false
end

local function considerarFruta(objeto, lista, vistos)
	if vistos[objeto] then return end
	if not (objeto:IsA("Model") or objeto:IsA("Tool")) then return end
	if objeto:FindFirstChildOfClass("Humanoid") then return end
	if dentroDeTienda(objeto) then return end

	local asa = objeto:FindFirstChild("Handle")
	if not asa then return end

	local datos = datosFruta(objeto.Name)
	if not datos then
		local prompt = obtenerPrompt(objeto)
		if prompt then datos = datosFruta(tostring(prompt.ObjectText)) end
	end
	if not datos then return end
	if not estaEnSuelo(asa.Position, 8) then return end

	vistos[objeto] = true
	table.insert(lista, {
		Objeto = objeto,
		Posicion = asa.Position,
		Mostrar = datos[1],
		Rareza = datos[2],
		Color = CONFIGURACION.ColoresRareza[datos[3]] or CONFIGURACION.BlancoTexto,
	})
end

local escaneando = false

local function escaneoGlobalInterno()
	local _, raiz = obtenerPersonaje()
	local miPos = raiz and raiz.Position or Vector3.zero

	local enemigos, cofres, portales, frutas, dadores = {}, {}, {}, {}, {}
	local vistos = {}
	local visitados = 0
	local personaje = Jugador.Character
	local camara = Espacio.CurrentCamera

	local cola = {}
	for _, hijo in ipairs(Espacio:GetChildren()) do
		if hijo ~= personaje and hijo ~= camara then
			table.insert(cola, { hijo, 0 })
		end
	end

	local i = 1
	while cola[i] do
		local inst, prof = cola[i][1], cola[i][2]
		i += 1
		visitados += 1

		if visitados % 200 == 0 then task.wait() end
		if visitados > CONFIGURACION.LimiteEscaneo or not Nucleo.Activo then break end

		if not vistos[inst] then
			local clase = inst.ClassName
			local esModelo = (clase == "Model")
			local esParte = inst:IsA("BasePart")

			if (esModelo or clase == "Tool") and not esJugador(inst) then
				local hum = esModelo and inst:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					local raizE = obtenerRaiz(inst)
					if raizE and raizE.Parent then
						vistos[inst] = true
						if (raizE.Position - miPos).Magnitude <= CONFIGURACION.RadioEnemigos then
							table.insert(enemigos, {
								Modelo = inst, Raiz = raizE, Nivel = obtenerNivelEnemigo(inst),
							})
						end
					end
				end
			end

			if not vistos[inst] and (esModelo or esParte) then
				if not saqueados[inst] then
					local okCofre, prompt = esCofre(inst)
					if okCofre then
						local pos = posicionObjeto(inst)
						if pos then
							vistos[inst] = true
							table.insert(cofres, { Objeto = inst, Posicion = pos, Prompt = prompt })
						end
					elseif coincide(inst.Name, CONFIGURACION.PalabrasRaid) then
						local raizP = obtenerRaiz(inst)
						if raizP then
							local promptP = obtenerPrompt(inst)
							local detector = obtenerDetectorClic(inst)
							if promptP or detector then
								vistos[inst] = true
								table.insert(portales, {
									Modelo = inst, Raiz = raizP, Prompt = promptP, Detector = detector,
								})
							end
						end
					end
				end
			end

			if not vistos[inst] and (esModelo or clase == "Tool") then
				considerarFruta(inst, frutas, vistos)
			end

			if not vistos[inst] and (esModelo or esParte) then
				local raizD = obtenerRaiz(inst)
				if raizD and raizD.Parent and not inst:FindFirstChildOfClass("Humanoid") then
					if not coincide(inst.Name, CONFIGURACION.PalabrasCofre)
						and not coincide(inst.Name, CONFIGURACION.PalabrasRaid)
						and not coincide(inst.Name, CONFIGURACION.PalabrasTienda) then
						local promptD = obtenerPrompt(inst)
						local detectorD = obtenerDetectorClic(inst)
						if promptD or detectorD then
							vistos[inst] = true
							table.insert(dadores, {
								Modelo = inst, Raiz = raizD, Prompt = promptD, Detector = detectorD,
							})
						end
					end
				end
			end
		end

		if prof < CONFIGURACION.ProfundidadEscaneo then
			for _, hijo in ipairs(inst:GetChildren()) do
				if hijo:IsA("Model") or hijo:IsA("Folder") or hijo:IsA("Tool") then
					table.insert(cola, { hijo, prof + 1 })
				end
			end
		end
	end

	Escaneo.enemigos, Escaneo.cofres, Escaneo.portales = enemigos, cofres, portales
	Escaneo.dadores, Escaneo.frutas = dadores, frutas
end

local function escaneoGlobal()
	if escaneando then return end
	escaneando = true
	local ok, err = pcall(escaneoGlobalInterno)
	if not ok then warn("[KAB] escaneo global: " .. tostring(err)) end
	escaneando = false
end

local function buscarJefesGlobal()
	local lista, vistos = {}, {}
	local visitados = 0

	for _, inst in ipairs(Espacio:GetDescendants()) do
		visitados += 1
		if visitados % 400 == 0 then task.wait() end
		if not Nucleo.Activo then break end

		if inst:IsA("Model") and not vistos[inst] and not esJugador(inst) then
			local hum = inst:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				local raiz = obtenerRaiz(inst)
				if raiz and raiz.Parent then
					local nombre = normalizar(inst.Name)
					local hallado = (inst:GetAttribute("Boss") ~= nil) or (inst:FindFirstChild("Boss") ~= nil)

					if not hallado then
						for k in pairs(CONFIGURACION.NombresJefe) do
							if nombre == k or (#k > 4 and nombre:find(k, 1, true)) then
								hallado = true
								break
							end
						end
					end

					if hallado then
						vistos[inst] = true
						table.insert(lista, {
							Modelo = inst, Raiz = raiz, Nivel = obtenerNivelEnemigo(inst),
						})
					end
				end
			end
		end
	end

	Escaneo.jefes = lista
end

local cacheFabrica, tiempoFabrica = nil, 0

local function buscarFabrica()
	if cacheFabrica and cacheFabrica.Parent then return cacheFabrica end
	if os.clock() - tiempoFabrica < 10 then return cacheFabrica end
	tiempoFabrica = os.clock()

	for _, inst in ipairs(Espacio:GetDescendants()) do
		if inst:IsA("Model") or inst:IsA("BasePart") then
			local nombre = normalizar(inst.Name)
			if nombre:find("factory", 1, true) or nombre:find("fabrica", 1, true) then
				cacheFabrica = inst
				return inst
			end
		end
	end
	return nil
end

local function escanearFrutas()
	local lista, vistos = {}, {}
	for _, hijo in ipairs(Espacio:GetChildren()) do considerarFruta(hijo, lista, vistos) end
	for _, hijo in ipairs(Espacio:GetChildren()) do
		if hijo:IsA("Folder") or hijo:IsA("Model") then
			for _, nieto in ipairs(hijo:GetChildren()) do
				considerarFruta(nieto, lista, vistos)
			end
		end
	end
	Escaneo.frutas = lista
end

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
	local buscado = normalizar(clave)
	for _, isla in ipairs(Escaneo.islas) do
		if normalizar(isla.Nombre):find(buscado, 1, true) then return isla end
	end
	return nil
end

local function islaActual(posicion)
	local mejor, mejorDistancia = nil, CONFIGURACION.RadioMismaIsla
	for _, isla in ipairs(Escaneo.islas) do
		local d = (isla.Posicion - posicion).Magnitude
		if d < mejorDistancia then mejor, mejorDistancia = isla, d end
	end
	return mejor
end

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
			Etiqueta = etiqueta, Mostrar = isla.Mostrar, Parte = ancla, Objeto = isla.Objeto,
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
				globo.Size = UDim2.fromOffset(160, 32)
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
			registro.Etiqueta.Text = string.format("%s · %s · %.0f m", fruta.Mostrar,
				fruta.Rareza, (posicion - raiz.Position).Magnitude)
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

local function despegar()
	if Vuelo.activo then return end
	local personaje, raiz, hum = obtenerPersonaje()
	if not personaje or not raiz or not hum then return end

	Vuelo.activo = true
	Vuelo.velocidad = Vector3.zero
	if hum.WalkSpeed > 0 then Vuelo.velocidadGuardada = hum.WalkSpeed end
	Vuelo.velocidadGuardada = Vuelo.velocidadGuardada or 16
	hum.PlatformStand = true
	hum.AutoRotate = false
	hum.WalkSpeed = 0

	ajustarColisionesPersonaje(personaje, true)
	ponerAura(true)

	Vuelo.posicionFija = raiz.Position
	Vuelo.objetivo = raiz.Position + Vector3.new(0, 4, 0)
	raiz.AssemblyLinearVelocity = Vector3.zero
end

local function aterrizar()
	Vuelo.activo = false
	Vuelo.bloqueado = false
	Vuelo.objetivo = nil
	Vuelo.posicionFija = nil
	Vuelo.velocidad = Vector3.zero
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

local function bloquearEn(posicion)
	Vuelo.bloqueado = true
	Vuelo.posicionFija = posicion
	Vuelo.objetivo = posicion
	Vuelo.velocidad = Vector3.zero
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

local function liberar()
	Vuelo.bloqueado = false
	Vuelo.posicionFija = nil
	Vuelo.velocidad = Vector3.zero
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
	if not objetivo then
		Vuelo.velocidad = Vuelo.velocidad:Lerp(Vector3.zero, math.clamp(dt * 6, 0, 1))
		return
	end

	local delta = objetivo - raiz.Position
	local distancia = delta.Magnitude
	local deseada = Vector3.zero

	if distancia > 0.25 then
		local rapidez = math.clamp(distancia * CONFIGURACION.RespuestaVuelo, 10,
			CONFIGURACION.VelocidadMaximaVuelo)
		if distancia < 26 then
			rapidez = rapidez * math.max(distancia / 26, 0.16)
		end
		if distancia > CONFIGURACION.DistanciaAscenso then
			rapidez = math.min(rapidez, CONFIGURACION.VelocidadAscenso)
		end
		deseada = delta.Unit * rapidez
	end

	Vuelo.velocidad = Vuelo.velocidad:Lerp(deseada,
		math.clamp(dt * CONFIGURACION.SuavizadoVuelo, 0, 1))
	if Vuelo.velocidad.Magnitude < 0.06 then Vuelo.velocidad = Vector3.zero end

	local plano = Vector3.new(Vuelo.velocidad.X, 0, Vuelo.velocidad.Z)
	if plano.Magnitude > 0.6 then
		Vuelo.direccion = Vuelo.direccion:Lerp(plano.Unit, math.clamp(dt * CONFIGURACION.GiroVuelo, 0, 1))
		if Vector3.new(Vuelo.direccion.X, 0, Vuelo.direccion.Z).Magnitude > 0.01 then
			Vuelo.direccion = Vector3.new(Vuelo.direccion.X, 0, Vuelo.direccion.Z).Unit
		end
	end

	local nueva = raiz.Position + Vuelo.velocidad * dt
	raiz.CFrame = CFrame.lookAt(nueva, nueva + Vuelo.direccion)
	raiz.AssemblyLinearVelocity = Vector3.zero
	raiz.AssemblyAngularVelocity = Vector3.zero
end

rastrear(Ejecucion.RenderStepped:Connect(function(dtBruto)
	if not Nucleo.Activo or not Vuelo.activo then return end
	local _, raiz = obtenerPersonaje()
	if not raiz then return end
	local dt = math.clamp(dtBruto, 0.008, 0.05)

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
	recolectar(Jugador.Character)
	recolectar(Jugador:FindFirstChild("Backpack"))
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
		local personaje = Jugador.Character
		local h = personaje and personaje:FindFirstChild(nombre)
		if h and h:IsA("Tool") then return h end
		local mochila = Jugador:FindFirstChild("Backpack")
		h = mochila and mochila:FindFirstChild(nombre)
		if h and h:IsA("Tool") then return h end
	end

	local def = CONFIGURACION.Armas[tipo]
	if not def or #def.Claves == 0 then return nil end

	local personaje = Jugador.Character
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

	local personaje = Jugador.Character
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
	local personaje = Jugador.Character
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

local function objetivoVivo(objetivo)
	if not objetivo then return false end
	if not objetivo.Modelo.Parent or not objetivo.Raiz.Parent then return false end
	local hum = objetivo.Modelo:FindFirstChildOfClass("Humanoid")
	return hum ~= nil and hum.Health > 0
end

local function distanciaArma()
	local def = CONFIGURACION.Armas[Estado.Arma or "Cuerpo"]
	return def and def.Distancia or 13
end

local indiceHabilidad = 0

local function lanzarHabilidad(ahora)
	if ahora - Combate.UltimaHabilidad < CONFIGURACION.IntervaloHabilidad then return end
	Combate.UltimaHabilidad = ahora
	indiceHabilidad = (indiceHabilidad % #CONFIGURACION.TeclasHabilidad) + 1
	local tecla = Enum.KeyCode[CONFIGURACION.TeclasHabilidad[indiceHabilidad]]
	if not tecla then return end
	pulsarTecla(true, tecla)
	task.delay(0.06, function() pulsarTecla(false, tecla) end)
end

local function alturaPara(distancia)
	if distancia > CONFIGURACION.DistanciaAscenso then return CONFIGURACION.AlturaCruceroSuelo end
	if distancia > CONFIGURACION.DistanciaDescenso then return CONFIGURACION.AlturaCrucero end
	return math.min(CONFIGURACION.AlturaSobreCabeza, CONFIGURACION.RangoCombate - 3)
end

local function combatir(objetivo, raiz, ahora, etiqueta)
	if not objetivoVivo(objetivo) then return false end
	local objetivoPos = objetivo.Raiz.Position
	local distancia = (objetivoPos - raiz.Position).Magnitude
	local altura = alturaPara(distancia)

	Vuelo.objetivo = objetivoPos + Vector3.new(0, altura, 0)
	Aviso = string.format("%s · %s · %.0f m", etiqueta, objetivo.Modelo.Name, distancia)

	Combate.EnAlcance = distancia <= CONFIGURACION.RangoCombate
	if Combate.EnAlcance then
		asegurarArma()
		lanzarHabilidad(ahora)
	end
	return true
end

local function patrullar(raiz)
	Aviso = "Sin objetivos · patrullando"
	if Vuelo.objetivo and (Vuelo.objetivo - raiz.Position).Magnitude > 40 then return end
	local base
	if #Escaneo.islas > 0 then
		base = Escaneo.islas[math.random(#Escaneo.islas)].Posicion
	else
		base = raiz.Position
	end
	local angulo = math.random() * math.pi * 2
	local punto = base + Vector3.new(math.cos(angulo), 0, math.sin(angulo)) * math.random(80, 300)
	local suelo = sueloEn(punto)
	Vuelo.objetivo = Vector3.new(punto.X, (suelo and suelo.Y or base.Y)
		+ CONFIGURACION.AlturaCrucero, punto.Z)
end

local function elegirMejorEnemigo(posicion)
	local miNivel = obtenerNivelJugador()
	if not miNivel then return nil end

	local tolerancia = CONFIGURACION.SoloMismoNivel and CONFIGURACION.ToleranciaNivelFarm or math.huge
	local mejor, mejorPuntaje, respaldo, respaldoDif

	for _, e in ipairs(Escaneo.enemigos) do
		if e.Modelo.Parent and e.Raiz.Parent then
			local hum = e.Modelo:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				local rango = e.Nivel or math.max(1, math.floor(hum.MaxHealth / 12.5))
				local diferencia = math.abs(rango - miNivel)
				local distancia = (e.Raiz.Position - posicion).Magnitude

				if not respaldoDif or diferencia < respaldoDif then
					respaldo, respaldoDif = e, diferencia
				end

				if diferencia <= tolerancia then
					local puntaje = distancia + diferencia * 30
					if not mejorPuntaje or puntaje < mejorPuntaje then
						mejor, mejorPuntaje = e, puntaje
					end
				end
			end
		end
	end

	if mejor then return mejor end
	return respaldo
end

local function actualizarApuntado(dt)
	local objetivo = Combate.Objetivo
	local camara = Espacio.CurrentCamera
	if not objetivo or not camara or not objetivoVivo(objetivo) then
		Combate.Pantalla = nil
		Combate.EnPantalla = false
		return
	end

	local cabeza = objetivo.Modelo:FindFirstChild("Head")
	local posicion = (cabeza and cabeza.Position or objetivo.Raiz.Position)
		+ Vector3.new(0, CONFIGURACION.DesplazamientoApuntado, 0)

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

rastrear(Ejecucion.RenderStepped:Connect(function(dt)
	if not Nucleo.Activo then return end
	if not (Estado.Farmear or Estado.Jefes or Estado.Raids) then return end
	actualizarApuntado(dt)
end))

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

local function iniciarTeletransporte(isla)
	if not isla or not isla.Posicion then return false end
	local _, raiz = obtenerPersonaje()
	if not raiz then return false end

	local suelo = sueloEn(isla.Posicion) or isla.Posicion
	Teletransporte.Destino = suelo
	Teletransporte.Fase = "viaje"
	Teletransporte.Activo = true

	despegar()
	Vuelo.bloqueado = false
	Vuelo.objetivo = suelo + Vector3.new(0, CONFIGURACION.AlturaCruceroSuelo, 0)
	Aviso = "Calculando ruta"
	return true
end

local function tickTeletransporte(ahora)
	local _, raiz = obtenerPersonaje()
	local destino = Teletransporte.Destino
	if not raiz or not destino then return end

	if Teletransporte.Fase == "aterrizado" then
		Aviso = "Llegada · personaje bloqueado"
		return
	end

	local distancia = (destino - raiz.Position).Magnitude
	if distancia > 14 then
		Vuelo.objetivo = destino + Vector3.new(0, alturaPara(distancia), 0)
		Aviso = string.format("Viaje · %.0f m", distancia)
		return
	end

	bloquearEn(destino + Vector3.new(0, 3, 0))
	Teletransporte.Fase = "aterrizado"
end

local function detenerTeletransporte()
	Teletransporte.Activo = false
	Teletransporte.Fase = "inactivo"
	Teletransporte.Destino = nil
	liberar()
	aterrizar()
	ponerAviso(nil)
end

local function tickCofres(ahora)
	local _, raiz = obtenerPersonaje()
	if not raiz then return end
	if not Vuelo.activo then despegar() end
	Combate.Objetivo = nil
	Combate.EnAlcance = false

	if Cofre.Espera > 0 and ahora < Cofre.Espera then return end

	local actual = Cofre.Actual
	if actual and (not actual.Objeto.Parent or saqueados[actual.Objeto]) then
		Cofre.Actual = nil
		actual = nil
	end

	if not actual then
		actual = masCercano(Escaneo.cofres, raiz.Position, function(c) return c.Posicion end,
			function(c)
				return c.Objeto.Parent ~= nil and not saqueados[c.Objeto]
			end)
		Cofre.Actual = actual
	end

	if actual then
		local distancia = (actual.Posicion - raiz.Position).Magnitude
		local altura = math.min(alturaPara(distancia), math.max(distancia * 0.5, 3))
		Vuelo.objetivo = actual.Posicion + Vector3.new(0, altura, 0)
		Aviso = string.format("Cofre · %.0f m", distancia)

		if distancia < CONFIGURACION.AlcanceCofre then
			saqueados[actual.Objeto] = true
			abrirCofre(actual.Objeto, actual.Prompt)
			Cofre.Actual = nil
			Cofre.Espera = ahora + 0.6
		end
		return
	end

	Aviso = "Patrullando el mapa en busca de cofres"
	if not Vuelo.objetivo or (Vuelo.objetivo - raiz.Position).Magnitude < 30 then
		local punto
		if #Escaneo.islas > 0 then
			local isla = Escaneo.islas[math.random(#Escaneo.islas)]
			local angulo = math.random() * math.pi * 2
			punto = isla.Posicion + Vector3.new(math.cos(angulo), 0, math.sin(angulo))
				* math.random(40, 200)
		else
			punto = raiz.Position + Vector3.new(math.random(-700, 700), 0, math.random(-700, 700))
		end
		local suelo = sueloEn(punto)
		Vuelo.objetivo = Vector3.new(punto.X, (suelo and suelo.Y or punto.Y)
			+ CONFIGURACION.AlturaCrucero, punto.Z)
	end
end

local function tickFarmeo(ahora)
	local _, raiz = obtenerPersonaje()
	if not raiz then return end
	if not Vuelo.activo then despegar() end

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
			Vuelo.objetivo = dador.Raiz.Position + Vector3.new(0, alturaPara(distancia), 0)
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

local function tickJefes(ahora)
	local _, raiz = obtenerPersonaje()
	if not raiz then return end
	if not Vuelo.activo then despegar() end

	if objetivoVivo(Combate.Objetivo) and combatir(Combate.Objetivo, raiz, ahora, "Jefe") then
		return
	end
	Combate.Objetivo = nil
	Combate.EnAlcance = false

	local jefe = masCercano(Escaneo.jefes, raiz.Position, function(j) return j.Raiz.Position end,
		objetivoVivo)
	if jefe then
		Combate.Objetivo = jefe
		Combate.Equipada = nil
		combatir(jefe, raiz, ahora, "Jefe")
		return
	end

	patrullar(raiz)
end

local function tickRaids(ahora)
	local _, raiz = obtenerPersonaje()
	if not raiz then return end
	if not Vuelo.activo then despegar() end

	local fabrica = buscarFabrica()
	local posicionFabrica = fabrica and posicionObjeto(fabrica)

	if not posicionFabrica then
		Combate.Objetivo = nil
		Combate.EnAlcance = false
		Aviso = "Buscando la Fábrica"
		patrullar(raiz)
		return
	end

	local distanciaIsla = (posicionFabrica - raiz.Position).Magnitude
	Vuelo.objetivo = posicionFabrica + Vector3.new(0, alturaPara(distanciaIsla), 0)
	Aviso = string.format("Fábrica · %.0f m", distanciaIsla)

	if distanciaIsla > 40 then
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
		function(j) return objetivoVivo(j) and (j.Raiz.Position - posicionFabrica).Magnitude < 700 end)
	if jefe then
		Combate.Objetivo = jefe
		Combate.Equipada = nil
		combatir(jefe, raiz, ahora, "Raid")
		return
	end

	Aviso = "En la Fábrica · sin jefe activo"
end

local function conductorActivo()
	if Estado.Raids then return "raids" end
	if Teletransporte.Activo then return "teletransporte" end
	if Estado.Jefes then return "jefes" end
	if Estado.Farmear then return "farmeo" end
	if Estado.Cofres then return "cofres" end
	return nil
end

local siguienteEscaneo = { escaneo = 0, jefes = 0, islas = 0, frutas = 0 }
local ultimaClaveIslas, ultimoResaltado, ultimoEscaneoResaltado = "", 0, 0
local ultimoError, ultimoTick = nil, os.clock()
local ultimaPosVuelo, tiempoSinAvance = nil, 0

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

	if ahora >= siguienteEscaneo.escaneo then
		siguienteEscaneo.escaneo = ahora + CONFIGURACION.Intervalos.escaneo
		task.spawn(escaneoGlobal)
	end
	if ahora >= siguienteEscaneo.jefes then
		siguienteEscaneo.jefes = ahora + CONFIGURACION.Intervalos.jefes
		task.spawn(buscarJefesGlobal)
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
	if conductor ~= "teletransporte" and Vuelo.bloqueado then liberar() end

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
		if Vuelo.activo then aterrizar() end
	end

	if Aviso then
		ponerAviso(Aviso)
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

rastrear(Ejecucion.Heartbeat:Connect(function(dt)
	if not Nucleo.Activo then return end
	local conductor = conductorActivo()
	local _, raiz, hum = obtenerPersonaje()
	if not hum then return end

	if conductor then
		if not Vuelo.activo then despegar() end
		if raiz then
			if not Vuelo.objetivo and not Vuelo.posicionFija then
				Vuelo.objetivo = raiz.Position + Vector3.new(0, 6, 0)
			end
			if Vuelo.objetivo and (Vuelo.objetivo - raiz.Position).Magnitude > 20 then
				if ultimaPosVuelo and (raiz.Position - ultimaPosVuelo).Magnitude < 0.5 then
					tiempoSinAvance += dt
				else
					tiempoSinAvance = 0
				end
				if tiempoSinAvance > CONFIGURACION.TiempoAtascoVuelo then
					tiempoSinAvance = 0
					Vuelo.objetivo = raiz.Position + Vector3.new(math.random(-80, 80), 30,
						math.random(-80, 80))
				end
			else
				tiempoSinAvance = 0
			end
			ultimaPosVuelo = raiz.Position
		end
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

rastrear(Jugador.CharacterAdded:Connect(function(personaje)
	task.wait(0.5)
	Combate.Objetivo, Combate.Equipada = nil, nil
	Combate.EnPantalla, Combate.EnAlcance, Combate.Pantalla = false, false, nil
	Vuelo.colisionGuardada = nil
	if Vuelo.activo or conductorActivo() then
		Vuelo.activo = false
		despegar()
	end
end))

local function escanearTodo()
	escaneoGlobal()
	buscarJefesGlobal()
	escanearIslas()
end
--// ============================================================
--// PARTE 3/3 · Interfaz por fases · arranque
--// ============================================================

local function construirInterfaz()
	local Paginas, Interruptores = {}, {}
	local ordenDiseno = 0
	local Interfaz = {}

	local crearPestana, crearEncabezado, crearTarjeta, crearInterruptor
	local crearSegmentado, crearDesplegable, apagarOtros, seleccionarPestana
	local DesplegableArmas, DesplegableIslas

	Interfaz.Pantalla = Instance.new("ScreenGui")
	Interfaz.Pantalla.Name = NOMBRE_INTERFAZ
	Interfaz.Pantalla.ResetOnSpawn = false
	Interfaz.Pantalla.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	Interfaz.Pantalla.Parent = InterfazJugador

	Interfaz.Carga = Instance.new("Frame")
	Interfaz.Carga.Size = UDim2.fromOffset(300, 132)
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
	cargaTitulo.Position = UDim2.fromOffset(10, 14)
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
	cargaBarra.Position = UDim2.fromOffset(16, 60)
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
	Interfaz.CargaEstado.Size = UDim2.new(1, -20, 0, 40)
	Interfaz.CargaEstado.Position = UDim2.fromOffset(10, 78)
	Interfaz.CargaEstado.BackgroundTransparency = 1
	Interfaz.CargaEstado.Text = "Iniciando..."
	Interfaz.CargaEstado.TextColor3 = CONFIGURACION.TextoApagado
	Interfaz.CargaEstado.Font = Enum.Font.GothamMedium
	Interfaz.CargaEstado.TextSize = 11
	Interfaz.CargaEstado.TextWrapped = true
	Interfaz.CargaEstado.TextYAlignment = Enum.TextYAlignment.Top
	Interfaz.CargaEstado.ZIndex = 101
	Interfaz.CargaEstado.Parent = Interfaz.Carga

	local fallos = 0

	local function paso(nombre, avance, fn)
		if Interfaz.CargaEstado and Interfaz.CargaEstado.Parent then
			Interfaz.CargaEstado.Text = string.format("%s · %.0f%%", nombre, avance * 100)
			Interfaz.CargaEstado.TextColor3 = CONFIGURACION.TextoApagado
		end
		if Interfaz.CargaRelleno and Interfaz.CargaRelleno.Parent then
			animar(Interfaz.CargaRelleno, 0.18, { Size = UDim2.fromScale(avance, 1) })
		end
		local ok, err = pcall(fn)
		if not ok then
			fallos += 1
			local texto = string.format("FALLO en %s: %s", nombre, tostring(err))
			warn("[KAB] " .. texto)
			if Interfaz.CargaEstado and Interfaz.CargaEstado.Parent then
				Interfaz.CargaEstado.Text = texto:sub(1, 110)
				Interfaz.CargaEstado.TextColor3 = CONFIGURACION.RojoPeligro
			end
			task.wait(1.6)
		end
		task.wait(0.1)
	end

	paso("Panel", 0.12, function()
		Interfaz.Atenuador = Instance.new("Frame")
		Interfaz.Atenuador.Size = UDim2.fromScale(1, 1)
		Interfaz.Atenuador.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		Interfaz.Atenuador.BackgroundTransparency = 0.35
		Interfaz.Atenuador.BorderSizePixel = 0
		Interfaz.Atenuador.Visible = false
		Interfaz.Atenuador.Active = true
		Interfaz.Atenuador.ZIndex = 90
		Interfaz.Atenuador.Parent = Interfaz.Pantalla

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

		rastrear(Ejecucion.Heartbeat:Connect(function()
			if aviso.Visible and avisoUltimo > 0 and os.clock() - avisoUltimo > 1.8 then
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
		rastrear(Ejecucion.Heartbeat:Connect(function(dt)
			if #DegradadosLED == 0 then return end
			anguloLED = (anguloLED + dt * 95) % 360
			for i, degradado in ipairs(DegradadosLED) do
				if degradado and degradado.Parent then
					degradado.Rotation = (anguloLED + (i * 25)) % 360
				end
			end
		end))

		minimizarInterfaz = function()
			if Nucleo.Minimizado or not Interfaz.Marco then return end
			Nucleo.Minimizado = true
			Interfaz.Atenuador.Visible = false
			Interfaz.Marco.Visible = false
			Interfaz.Burbuja.Visible = true
		end

		restaurarInterfaz = function()
			if not Nucleo.Minimizado or not Interfaz.Marco then return end
			Nucleo.Minimizado = false
			Interfaz.Burbuja.Visible = false
			Interfaz.Marco.Visible = true
		end
	end)

	paso("Pestañas", 0.24, function()
		local principal = Interfaz.Marco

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

		seleccionarPestana = function(nombre)
			for nombrePestana, datos in pairs(Paginas) do
				local activa = (nombrePestana == nombre)
				datos.Pagina.Visible = activa
				animar(datos.Boton, 0.15, {
					BackgroundColor3 = activa and Color3.fromRGB(28, 42, 76)
						or Color3.fromRGB(16, 22, 38),
					BackgroundTransparency = activa and 0.10 or 0.35,
				})
				datos.Borde.Transparency = activa and 0.10 or 0.78
				datos.Etiqueta.TextColor3 = activa and CONFIGURACION.BlancoTexto
					or CONFIGURACION.TextoApagado
			end
		end

		local ordenPestana = 0

		crearPestana = function(nombrePestana)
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

			Paginas[nombrePestana] = {
				Boton = boton, Borde = borde, Etiqueta = etiqueta, Pagina = pagina,
			}
			rastrear(boton.MouseButton1Click:Connect(function() seleccionarPestana(nombrePestana) end))
			return pagina
		end
	end)

	paso("Constructores", 0.36, function()
		crearEncabezado = function(padre, texto)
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

		crearTarjeta = function(padre, alto)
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

		crearInterruptor = function(padre, tituloTexto, descripcionTexto, alCambiar)
			local tarjeta, borde = crearTarjeta(padre, 62)

			local tituloTarjeta = Instance.new("TextLabel")
			tituloTarjeta.Size = UDim2.new(1, -78, 0, 20)
			tituloTarjeta.Position = UDim2.fromOffset(12, 9)
			tituloTarjeta.BackgroundTransparency = 1
			tituloTarjeta.Text = tituloTexto
			tituloTarjeta.TextColor3 = CONFIGURACION.BlancoTexto
			tituloTarjeta.Font = Enum.Font.GothamBold
			tituloTarjeta.TextSize = 13
			tituloTarjeta.TextXAlignment = Enum.TextXAlignment.Left
			tituloTarjeta.ZIndex = 8
			tituloTarjeta.Parent = tarjeta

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
					BackgroundColor3 = encendido and CONFIGURACION.VerdeActivo
						or Color3.fromRGB(45, 55, 76),
				})
				animar(perilla, 0.16, {
					Position = encendido and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				})
				borde.Color = encendido and CONFIGURACION.VerdeActivo
					or Color3.fromRGB(90, 120, 180)
				borde.Transparency = encendido and 0.15 or 0.55
				if not silencioso and alCambiar then alCambiar(encendido) end
			end

			function control.Leer() return encendido end

			rastrear(palanca.MouseButton1Click:Connect(function()
				control.Poner(not encendido, false)
			end))
			return control
		end

		crearSegmentado = function(padre, tituloTexto, opciones, alElegir)
			local tarjeta = crearTarjeta(padre, 80)

			local tituloSegmento = Instance.new("TextLabel")
			tituloSegmento.Size = UDim2.new(1, -24, 0, 22)
			tituloSegmento.Position = UDim2.fromOffset(12, 8)
			tituloSegmento.BackgroundTransparency = 1
			tituloSegmento.Text = tituloTexto
			tituloSegmento.TextColor3 = CONFIGURACION.BlancoTexto
			tituloSegmento.Font = Enum.Font.GothamBold
			tituloSegmento.TextSize = 12
			tituloSegmento.TextXAlignment = Enum.TextXAlignment.Left
			tituloSegmento.ZIndex = 8
			tituloSegmento.Parent = tarjeta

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
						BackgroundColor3 = activo and Color3.fromRGB(32, 62, 110)
							or Color3.fromRGB(22, 28, 46),
					})
					datos.Borde.Color = activo and CONFIGURACION.Cian
						or Color3.fromRGB(80, 100, 145)
					datos.Borde.Transparency = activo and 0.05 or 0.65
					datos.Boton.TextColor3 = activo and CONFIGURACION.BlancoTexto
						or CONFIGURACION.TextoApagado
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
				rastrear(boton.MouseButton1Click:Connect(function()
					api.Aplicar(opcion.Clave, false)
				end))
			end

			api.Aplicar(opciones[1].Clave, true)
			return api
		end

		crearDesplegable = function(padre, marcador, alturaAbierta)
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
				tituloCaja.Text = texto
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

		apagarOtros = function(nombre)
			for clave, control in pairs(Interruptores) do
				if clave ~= nombre and control.Leer() then control.Poner(false) end
			end
		end
	end)

	paso("Farmeo", 0.48, function()
		local pagina = crearPestana("Farmeo")
		crearEncabezado(pagina, "ARMA DE COMBATE")

		DesplegableArmas = crearDesplegable(pagina, "Arma automática", 164)

		refrescarListaArmas = function()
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

		crearEncabezado(pagina, "OPCIONES DE FARMEO")

		local interruptorFarmeo
		interruptorFarmeo = crearInterruptor(pagina, "Farmeo de nivel",
			"Busca NPC de nivel parecido al tuyo y los golpea desde su cabeza.",
			function(encendido)
				if encendido and not Estado.Arma then
					ponerAviso("Elige un arma primero")
					interruptorFarmeo.Poner(false, true)
					return
				end
				if encendido then apagarOtros("Farmear") end
				Estado.Farmear = encendido
				if encendido then
					despegar()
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
					if not conductorActivo() then aterrizar() end
					ponerAviso(nil)
				end
			end)
		Interruptores.Farmear = interruptorFarmeo

		local interruptorCofres
		interruptorCofres = crearInterruptor(pagina, "Auto cofres",
			"Recorre el mapa volando y abre cofres sin límite de rango.",
			function(encendido)
				if encendido then apagarOtros("Cofres") end
				Estado.Cofres = encendido
				if encendido then
					despegar()
					Aviso = "Buscando cofres"
				else
					Cofre.Actual, Cofre.Espera = nil, 0
					if not conductorActivo() then aterrizar() end
					ponerAviso(nil)
				end
			end)
		Interruptores.Cofres = interruptorCofres

		local interruptorJefes
		interruptorJefes = crearInterruptor(pagina, "Auto jefes",
			"Va al jefe vivo más cercano de cualquier isla, sin límite de rango.",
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
					Combate.Equipada = nil
					asegurarArma(true)
					Aviso = "Buscando jefes"
					task.spawn(buscarJefesGlobal)
					if CONFIGURACION.AutoMinimizar then
						task.delay(0.3, function()
							if Estado.Jefes and not Nucleo.Minimizado then minimizarInterfaz() end
						end)
					end
				else
					Combate.Objetivo = nil
					Combate.EnAlcance = false
					if not conductorActivo() then aterrizar() end
					ponerAviso(nil)
				end
			end)
		Interruptores.Jefes = interruptorJefes
	end)

	paso("Raids y ESP", 0.58, function()
		local pagina = crearPestana("Raids y ESP")
		crearEncabezado(pagina, "RAIDS Y VISUALIZACIÓN")

		local interruptorRaids
		interruptorRaids = crearInterruptor(pagina, "Auto raid",
			"Vuela a la Fábrica y ataca al jefe si está activo. Si no, espera ahí.",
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
					Combate.Equipada = nil
					asegurarArma(true)
					Aviso = "Buscando la Fábrica"
					task.spawn(buscarFabrica)
				else
					Combate.Objetivo = nil
					Combate.EnAlcance = false
					if not conductorActivo() then aterrizar() end
					ponerAviso(nil)
				end
			end)
		Interruptores.Raids = interruptorRaids

		crearInterruptor(pagina, "ESP de frutas",
			"Marca solo frutas reales tiradas en el suelo, con nombre y rareza exactos.",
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

		crearInterruptor(pagina, "Resaltado de islas",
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
					ponerAviso(nil)
				end
			end)
	end)

	paso("Teletransporte", 0.68, function()
		local pagina = crearPestana("Teletransporte")
		crearEncabezado(pagina, "SELECCIÓN DE DESTINO")

		DesplegableIslas = crearDesplegable(pagina, "Seleccionar isla...", 164)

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
		interruptorTeleport = crearInterruptor(pagina, "Activar teletransporte",
			"Vuela a la isla elegida, aterriza y bloquea al personaje en el suelo.",
			function(encendido)
				if encendido then
					if not islaElegida or not islaElegida.Objeto.Parent then
						ponerAviso("Elige una isla primero")
						interruptorTeleport.Poner(false, true)
						return
					end
					apagarOtros("Teletransporte")
					if not iniciarTeletransporte(islaElegida) then
						ponerAviso("No se pudo calcular el aterrizaje")
						interruptorTeleport.Poner(false, true)
						return
					end
				else
					detenerTeletransporte()
				end
			end)
		Interruptores.Teletransporte = interruptorTeleport
	end)

	paso("Ajustes", 0.76, function()
		local pagina = crearPestana("Ajustes")

		crearEncabezado(pagina, "CÁMARA")
		crearInterruptor(pagina, "Bloqueo de cámara",
			"La cámara sigue al objetivo automáticamente. Apágalo si prefieres moverla tú.",
			function(encendido) Estado.BloqueoCamara = encendido end)

		crearEncabezado(pagina, "MODO DE ENTRADA")
		crearSegmentado(pagina, "Móvil sin cursor · PC con mouse real", {
			{ Clave = "auto", Texto = "Automático" },
			{ Clave = "movil", Texto = "Móvil" },
			{ Clave = "pc", Texto = "PC" },
		}, function(clave)
			Estado.ModoEntrada = clave
			Entrada.modo = detectarModo()
		end)

		crearEncabezado(pagina, "TAMAÑO DE LA INTERFAZ")
		crearSegmentado(pagina, "Tamaño de la interfaz", {
			{ Clave = "Pequeno", Texto = "Pequeño" },
			{ Clave = "Mediano", Texto = "Mediano" },
			{ Clave = "Grande", Texto = "Grande" },
		}, function(clave)
			animar(Interfaz.Escala, 0.20, { Scale = CONFIGURACION.EscalasTamano[clave] or 1.0 })
		end)
	end)

	paso("Cierre", 0.86, function()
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
		agregarEsquina(botonNo, 8)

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
				arrastrando, movido = true, false
				entradaActiva, posicionInicial = entrada, entrada.Position
				local vp = ventana()
				local p = destino.Position
				pixelInicial = Vector2.new(p.X.Scale * vp.X + p.X.Offset, p.Y.Scale * vp.Y + p.Y.Offset)
			end))

			rastrear(EntradaUsuario.InputChanged:Connect(function(entrada)
				if not arrastrando or not destino.Parent then return end
				if entrada ~= entradaActiva
					and entrada.UserInputType ~= Enum.UserInputType.MouseMovement then return end

				local delta = entrada.Position - posicionInicial
				if delta.Magnitude > 8 then movido = true end
				if not movido then return end

				local vp = ventana()
				local mitadAncho = destino.AbsoluteSize.X * 0.5
				local mitadAlto = destino.AbsoluteSize.Y * 0.5
				destino.Position = UDim2.fromOffset(
					math.clamp(pixelInicial.X + delta.X, mitadAncho + 6, vp.X - mitadAncho - 6),
					math.clamp(pixelInicial.Y + delta.Y, mitadAlto + 6, vp.Y - mitadAlto - 40)
				)
			end))

			rastrear(EntradaUsuario.InputEnded:Connect(function(entrada)
				if not arrastrando or entrada ~= entradaActiva then return end
				arrastrando, entradaActiva, posicionInicial = false, nil, nil
				if not movido and alTocar then alTocar() end
			end))
		end

		soltarTodo = function()
			for _, control in pairs(Interruptores) do
				if control.Leer() then control.Poner(false) end
			end
			Estado.Farmear, Estado.Cofres, Estado.Jefes, Estado.Raids = false, false, false, false
			Teletransporte.Activo, Teletransporte.Fase = false, "inactivo"
			Combate.Objetivo, Combate.EnPantalla, Combate.EnAlcance = nil, false, false
			detenerClicador()
			liberar()
			aterrizar()
			ponerAviso("Aterrizado · todo apagado")
		end

		destruirInterfaz = function()
			Nucleo.Activo = false
			detenerClicador()
			Estado.Farmear, Estado.Cofres, Estado.Jefes, Estado.Raids = false, false, false, false
			Estado.Resaltado, Estado.Frutas = false, false
			Estado.Arma, Estado.Herramienta = nil, nil
			Teletransporte.Activo, Teletransporte.Fase = false, "inactivo"
			Teletransporte.Destino = nil
			islaElegida = nil
			Cofre.Actual, Cofre.Hasta, Cofre.Espera = nil, 0, 0
			Combate.Objetivo, Combate.Equipada, Combate.Pantalla = nil, nil, nil
			Combate.EnPantalla, Combate.EnAlcance = false, false
			ponerResaltado(false)
			limpiarFrutas()
			liberar()
			aterrizar()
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
	end)

	paso("Arranque", 1, function()
		refrescarListaArmas()
		local elegida = elegirArmaAutomatica()
		if elegida then
			DesplegableArmas.PonerTexto(elegida.Name)
		else
			DesplegableArmas.PonerTexto("Sin armas en el inventario")
		end

		if seleccionarPestana then seleccionarPestana("Farmeo") end
		if refrescarDesplegable then refrescarDesplegable() end

		task.spawn(function()
			local ok, err = pcall(escanearTodo)
			if not ok then warn("[KAB] escaneo inicial: " .. tostring(err)) end
		end)

		task.wait(0.35)

		if Interfaz.Carga then
			local salida = animar(Interfaz.Carga, 0.24, { BackgroundTransparency = 1 })
			salida.Completed:Wait()
			Interfaz.Carga:Destroy()
			Interfaz.Carga = nil
			Interfaz.CargaRelleno = nil
			Interfaz.CargaEstado = nil
		end

		Interfaz.Marco.Visible = true
		animar(Interfaz.Marco, 0.26, { Size = Interfaz.BaseSize })
		task.wait(0.28)
		ponerAviso(fallos > 0 and ("Listo con " .. fallos .. " fallo(s)") or "KAB HUB listo")

		print("[KAB] interfaz lista · fallos: " .. fallos)
		iniciarBuclePrincipal()
		iniciarVigilancia()
	end)
end

local okConstruccion, errConstruccion = pcall(construirInterfaz)
if not okConstruccion then
	warn("[KAB] interfaz: " .. tostring(errConstruccion))
end
