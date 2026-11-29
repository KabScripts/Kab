--// ============================================================
--// KAB HUB v5.0 — EDICIÓN BLOX FRUITS — PARTE 1/10
--// Guarda · servicios · configuración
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
	Version = "v5.0",

	ImagenFondo = "rbxassetid://13922481082",
	TransparenciaImagen = 0.22,
	TransparenciaCapa = 0.48,
	TamanoBurbuja = 54,
	EscalasTamano = { Pequeno = 0.84, Mediano = 1.00, Grande = 1.16 },

	-- paleta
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

	-- vuelo
	RespuestaVuelo = 6,
	AceleracionVuelo = 7,
	GiroVuelo = 6,
	SuavizadoVuelo = 5,
	VelocidadMaximaVuelo = 330,
	AlturaVuelo = 4.5,
	AlturaSobreCabeza = 3,
	LongitudRayo = 1400,
	DesfaseAterrizaje = 3.2,
	TamanoAura = 6.4,
	TransparenciaAura = 0.55,
	TexturaAura = "rbxassetid://5541532049",

	-- combate
	IntervaloAtaque = 0.22,
	IntervaloHabilidad = 1.1,
	IntervaloClic = 0.06,
	TeclasHabilidad = { "Z", "X", "C", "V" },
	BloqueoCamara = true,
	DesplazamientoApuntado = 1.5,
	IntervaloApuntado = 0.03,

	-- armas: distancia de combate por categoría
	Armas = {
		Cuerpo = {
			Etiqueta = "Cuerpo a cuerpo",
			Claves = { "combat", "melee", "boxing", "black leg", "superhuman", "death step",
				"dragon talon", "godhuman", "electric claw", "dark step", "fishman karate",
				"sharkman karate", "sanguine art" },
			Distancia = 11,
		},
		Espada = {
			Etiqueta = "Espada",
			Claves = { "sword", "blade", "saber", "cutlass", "katana", "rapier", "dark blade",
				"trident", "axe", "scythe", "spear", "scimitar", "bisento", "reaper" },
			Distancia = 14,
		},
		Fruta = {
			Etiqueta = "Fruta del Diablo",
			Claves = { "fruit" },
			Distancia = 34,
		},
		Pistola = {
			Etiqueta = "Arma de fuego",
			Claves = { "gun", "pistol", "rifle", "bazooka", "cannon", "slingshot", "bow", "revolver" },
			Distancia = 55,
		},
	},
	OrdenArmas = { "Cuerpo", "Espada", "Fruta", "Pistola" },

	-- mares y jefes
	LugaresMar = { [2753915549] = 1, [4442272183] = 2, [7449423635] = 3 },
	SoloMarMasAlto = { [1] = true, [2] = true },
	RadioMismaIsla = 700,
	VidaMinimaJefe = 1000,
	ProfundidadJefes = 7,
	LimiteJefes = 6000,
	PalabrasJefe = { "boss", "jefe", "king", "queen", "lord", "leader", "god", "admiral",
		"beast", "darkbeard", "yeti", "kraken", "hydra", "leviathan", "elite", "champion", "titan",
		"gorilla", "cursed captain", "ghost ship", "saber expert", "swan", "fajita", "wysper",
		"thunder god", "dough king", "rip indra", "longma", "soul reaper", "ice admiral", "skeleton" },

	-- nivel
	SoloMismoNivel = false,
	ToleranciaNivel = 6,
	TiempoMision = 30,
	DistanciaMision = 20,

	-- escaneo
	Intervalos = { enemigos = 1.2, cofres = 2.0, islas = 5.0, portales = 3.5, jefes = 3.0 },
	EnfriamientoPrompt = 3.5,
	AlcanceCofre = 14,
	ListaNegraCofre = 40,
	BloqueoCofre = 6,

	-- teletransporte
	RadioLlegada = 18,
	TiempoAtascado = 3.5,

	CarpetasMapa = { "Map", "Islands", "Island", "World" },
	CarpetaEnemigos = "Enemies",

	ClavesNivel = { "Level", "Nivel", "Lv", "Lvl" },
	PalabrasAceptar = { "accept", "aceptar", "take", "tomar", "start", "comenzar" },
	PalabrasCofre = { "chest", "cofre", "caja", "treasure", "tesoro", "baul" },
	PalabrasAbrir = { "open", "abrir", "loot", "recoger" },
	PalabrasRaid = { "raid", "portal", "dungeon", "mazmorra" },
	PalabrasIsla = { "island", "isla" },
	PalabrasHerramientaPesca = { "rod", "caña", "cana", "pesc", "fish" },
	PalabrasTienda = { "shop", "buy", "sell", "dealer", "trade", "store", "tienda", "comprar",
		"vender", "boat", "barco", "teacher", "maestro", "spawn" },
}

-- 1 = Mar 1, 2 = Mar 2, 3 = Mar 3
local IdMar = CONFIGURACION.LugaresMar[game.PlaceId] or 1
--// ============================================================
--// KAB HUB v5.0 — PARTE 2/10
--// Traducciones de islas · utilidades base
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

	local sinNumero = clave:gsub("%d+$", "")
	hallado = ISLAS_NORMALIZADAS[sinNumero]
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

local function crearParamsRayo(ignorarAgua)
	local p = RaycastParams.new()
	p.FilterType = EXCLUIR_RAYO
	p.IgnoreWater = ignorarAgua ~= false
	local personaje = JugadorLocal.Character
	p.FilterDescendantsInstances = personaje and { personaje } or {}
	return p
end
--// ============================================================
--// KAB HUB v5.0 — PARTE 3/10
--// Estado · detección de plataforma · entrada · nivel del jugador
--// ============================================================

local Estado = {
	Farmear = false,
	Cofres = false,
	Jefes = false,
	Raids = false,
	Resaltado = false,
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
	claveIslas = "",
}

local Nucleo = { Activo = true, Ocupado = false, Minimizado = false, IdBucle = 0 }

--// ---------- entrada: móvil sin cursor, PC con mouse real ----------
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

-- Solo en PC: mueve el puntero real
local function moverCursor(x, y)
	if esMovil() then return end
	if GestorEntradaVirtual then
		pcall(function() GestorEntradaVirtual:SendMouseMoveEvent(x, y, game) end)
	end
end

-- Móvil: pulsa la pantalla sin sacar cursor. PC: clic real de mouse
local function clicPantalla(x, y)
	if esMovil() then
		pcall(function() UsuarioVirtual:ClickButton1(Vector2.new(x, y)) end)
		return
	end
	if GestorEntradaVirtual then
		pcall(function() GestorEntradaVirtual:SendMouseButtonEvent(x, y, 0, true, game, 1) end)
		task.wait(0.02)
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

--// ---------- nivel del jugador ----------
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

	-- respaldo: etiquetas visibles de la interfaz del juego
	local presupuesto = 500
	for _, d in ipairs(InterfazJugador:GetDescendants()) do
		presupuesto -= 1
		if presupuesto <= 0 then break end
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
--// KAB HUB v5.0 — PARTE 4/10
--// Nivel de enemigo · prompts · raycast · recorrido del mapa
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

	-- respaldo por vida: los NPC escalan la vida con el nivel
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

-- Devuelve nil si el rayo no encuentra suelo
local function sueloEn(posicion)
	local params = crearParamsRayo(true)
	local origen = posicion + Vector3.new(0, CONFIGURACION.LongitudRayo, 0)
	local golpe = Espacio:Raycast(origen, Vector3.new(0, -CONFIGURACION.LongitudRayo * 2, 0), params)
	if golpe then return golpe.Position end
	return nil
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
				if hijo:IsA("Model") or hijo:IsA("Folder") then
					table.insert(cola, { hijo, profundidad + 1 })
				end
			end
		end
	end
end
--// ============================================================
--// KAB HUB v5.0 — PARTE 5/10
--// Escaneo de enemigos · jefes · cofres · portales
--// ============================================================

local function esJefe(modelo)
	if not modelo:IsA("Model") then return false end
	local hum = modelo:FindFirstChildOfClass("Humanoid")
	if not hum then return false end
	if hum.MaxHealth >= CONFIGURACION.VidaMinimaJefe then return true end
	if coincide(modelo.Name, CONFIGURACION.PalabrasJefe) then return true end
	if modelo:GetAttribute("Boss") or modelo:FindFirstChild("Boss") then return true end
	return false
end

local function escanearEnemigos()
	local lista, dadores, jefes = {}, {}, {}
	local vistos = {}

	local function agregarEnemigo(modelo)
		if vistos[modelo] then return end
		vistos[modelo] = true
		local hum = modelo:FindFirstChildOfClass("Humanoid")
		local raiz = obtenerRaiz(modelo)
		if hum and raiz and raiz.Parent and hum.Health > 0 then
			local entrada = { Modelo = modelo, Raiz = raiz, Nivel = obtenerNivelEnemigo(modelo) }
			table.insert(lista, entrada)
			if esJefe(modelo) then table.insert(jefes, entrada) end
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
			table.insert(dadores, {
				Modelo = modelo,
				Raiz = raiz,
				Nivel = obtenerNivelEnemigo(modelo),
				Prompt = prompt,
				Detector = detector,
			})
		end
	end

	escaneoProfundo(Espacio, 2, 4000, considerarDador)

	Escaneo.enemigos, Escaneo.dadores, Escaneo.jefes = lista, dadores, jefes
end

-- Escaneo aparte, profundo y sin límite de rango: jefes en todo el mapa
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

	escaneoProfundo(Espacio, CONFIGURACION.ProfundidadJefes, CONFIGURACION.LimiteJefes, considerar)
	Escaneo.jefes = lista
end

local saqueados = setmetatable({}, { __mode = "k" })

local function esCofre(objeto)
	if not (objeto:IsA("Model") or objeto:IsA("BasePart")) then return false, nil end
	if coincide(objeto.Name, CONFIGURACION.PalabrasCofre) then return true, obtenerPrompt(objeto) end
	local prompt = obtenerPrompt(objeto)
	if prompt then
		local txt = tostring(prompt.ObjectText) .. " " .. tostring(prompt.ActionText)
		if coincide(txt, CONFIGURACION.PalabrasCofre) or coincide(txt, CONFIGURACION.PalabrasAbrir) then
			return true, prompt
		end
	end
	if objeto:FindFirstChild("Chest") then return true, prompt end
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

		local posicion
		if objeto:IsA("BasePart") then
			posicion = objeto.Position
		else
			local raiz = obtenerRaiz(objeto)
			posicion = raiz and raiz.Position
		end
		if posicion then
			table.insert(lista, { Objeto = objeto, Posicion = posicion, Prompt = prompt })
		end
	end

	for _, fuente in ipairs(fuentesDelMapa()) do
		escaneoProfundo(fuente, 3, 4000, considerar)
	end
	escaneoProfundo(Espacio, 2, 4000, considerar)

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
	escaneoProfundo(Espacio, 2, 4000, considerar)
	Escaneo.portales = lista
end
--// ============================================================
--// KAB HUB v5.0 — PARTE 6/10
--// Escaneo de islas · selección de objetivo
--// ============================================================

-- PrimaryPart primero; la caja envolvente solo como último recurso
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

local function escanearTodo()
	escanearEnemigos()
	escanearJefes()
	escanearCofres()
	escanearPortales()
	escanearIslas()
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

-- El más fuerte del mar; entre los más fuertes, el más cercano y de tu isla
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

local function normalizarNombre(s)
	return (tostring(s or ""):lower():gsub("[%s_%-%d]", ""))
end
--// ============================================================
--// KAB HUB v5.0 — PARTE 7/10
--// Vuelo · aura · armas
--// ============================================================

local Vuelo = {
	activo = false,
	bloqueado = false,
	objetivo = nil,
	suave = nil,
	posicionFija = nil,
	direccion = Vector3.new(0, 0, -1),
	velocidadGuardada = nil,
	velocidad = 0,
	aura = nil,
	auraPartes = {},
	colisionGuardada = nil,
}

local function ajustarColisionesPersonaje(personaje, apagar)
	if not personaje then return end
	if apagar then
		Vuelo.colisionGuardada = {}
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

-- Aura: orbe cian en la cámara, sin colisión ni raycast, solo mientras vuela
local function ponerAura(encender)
	if Vuelo.aura then
		Vuelo.aura:Destroy()
		Vuelo.aura = nil
		Vuelo.auraPartes = {}
	end
	if not encender then return end

	local camara = Espacio.CurrentCamera
	local _, raiz = obtenerPersonaje()
	if not camara or not raiz then return end

	local carpeta = Instance.new("Folder")
	carpeta.Name = "KAB_Aura"

	local function crearParte(nombre, tamano, material, transparencia, color)
		local parte = Instance.new("Part")
		parte.Name = nombre
		parte.Shape = Enum.PartType.Ball
		parte.Size = Vector3.new(tamano, tamano, tamano)
		parte.Material = material
		parte.Color = color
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

	local nucleo = crearParte("Nucleo", CONFIGURACION.TamanoAura * 0.62,
		Enum.Material.Neon, CONFIGURACION.TransparenciaAura + 0.2, CONFIGURACION.Cian)
	local cascara = crearParte("Cascara", CONFIGURACION.TamanoAura,
		Enum.Material.Glass, CONFIGURACION.TransparenciaAura, CONFIGURACION.Cian)
	cascara.CastShadow = false

	local textura = crearParte("Textura", CONFIGURACION.TamanoAura * 0.92,
		Enum.Material.SmoothPlastic, 0.45, CONFIGURACION.Cian)
	textura.Size = Vector3.new(1, 1, 1)
	local malla = Instance.new("SpecialMesh")
	malla.MeshType = Enum.MeshType.Sphere
	malla.TextureId = CONFIGURACION.TexturaAura
	malla.Scale = Vector3.new(CONFIGURACION.TamanoAura * 0.92, CONFIGURACION.TamanoAura * 0.92,
		CONFIGURACION.TamanoAura * 0.92)
	malla.Parent = textura

	local luz = Instance.new("PointLight")
	luz.Color = CONFIGURACION.Cian
	luz.Range = 14
	luz.Brightness = 1.6
	luz.Shadows = false
	luz.Parent = nucleo

	carpeta.Parent = camara
	Vuelo.aura = carpeta
end

function Vuelo.activar(encender)
	if encender == Vuelo.activo then return end
	Vuelo.activo = encender
	local personaje, raiz, hum = obtenerPersonaje()

	if encender then
		if hum then
			Vuelo.velocidadGuardada = Vuelo.velocidadGuardada or (hum.WalkSpeed > 0 and hum.WalkSpeed or 16)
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
			Vuelo.suave = raiz.Position
			raiz.AssemblyLinearVelocity = Vector3.zero
		end
	else
		ponerAura(false)
		if personaje then ajustarColisionesPersonaje(personaje, false) end
		if hum then
			hum.PlatformStand = false
			hum.AutoRotate = true
			hum.WalkSpeed = Vuelo.velocidadGuardada or 16
		end
		if raiz then raiz.AssemblyLinearVelocity = Vector3.zero end
		Vuelo.objetivo = nil
		Vuelo.suave = nil
		Vuelo.bloqueado = false
		Vuelo.posicionFija = nil
		Vuelo.velocidad = 0
	end
end

function Vuelo.bloquearEn(posicion)
	Vuelo.bloqueado = true
	Vuelo.posicionFija = posicion
	Vuelo.objetivo = posicion
	Vuelo.suave = posicion
	Vuelo.velocidad = 0
	local _, raiz, hum = obtenerPersonaje()
	if raiz then
		raiz.CFrame = CFrame.new(posicion, posicion + Vuelo.direccion)
		raiz.AssemblyLinearVelocity = Vector3.zero
	end
	if hum then
		Vuelo.velocidadGuardada = Vuelo.velocidadGuardada or (hum.WalkSpeed > 0 and hum.WalkSpeed or 16)
		hum.PlatformStand = true
		hum.WalkSpeed = 0
		hum.AutoRotate = false
	end
end

function Vuelo.liberar()
	Vuelo.bloqueado = false
	Vuelo.posicionFija = nil
	Vuelo.velocidad = 0
	local _, _, hum = obtenerPersonaje()
	if hum then
		hum.PlatformStand = false
		hum.WalkSpeed = Vuelo.velocidadGuardada or 16
		hum.AutoRotate = true
	end
end

rastrear(ServicioEjecucion.RenderStepped:Connect(function(dtBruto)
	if not Vuelo.activo then return end
	local _, raiz = obtenerPersonaje()
	if not raiz then return end
	local dt = math.clamp(dtBruto, 0.001, 0.08)

	if Vuelo.bloqueado then
		local p = Vuelo.posicionFija
		if p and (raiz.Position - p).Magnitude > 1.5 then
			raiz.CFrame = CFrame.new(p, p + Vuelo.direccion)
		end
		raiz.AssemblyLinearVelocity = Vector3.zero
	else
		local meta = Vuelo.objetivo or Vuelo.posicionFija or raiz.Position
		if not Vuelo.suave then Vuelo.suave = raiz.Position end
		Vuelo.suave = Vuelo.suave:Lerp(meta, math.clamp(dt * CONFIGURACION.SuavizadoVuelo, 0, 1))

		local delta = Vuelo.suave - raiz.Position
		local distancia = delta.Magnitude

		if distancia < 0.9 then
			Vuelo.posicionFija = raiz.Position
			Vuelo.velocidad = Vuelo.velocidad * math.clamp(1 - dt * 10, 0, 1)
			raiz.AssemblyLinearVelocity = Vector3.zero
		else
			local deseada = math.min(CONFIGURACION.VelocidadMaximaVuelo, distancia * CONFIGURACION.RespuestaVuelo)
			Vuelo.velocidad += (deseada - Vuelo.velocidad) * math.clamp(dt * CONFIGURACION.AceleracionVuelo, 0, 1)

			local direccion = delta / distancia
			local paso = math.min(Vuelo.velocidad * dt, distancia)
			local actual = raiz.Position + direccion * paso

			local plana = Vector3.new(direccion.X, 0, direccion.Z)
			if plana.Magnitude > 0.05 then
				local mezcla = Vuelo.direccion:Lerp(plana.Unit, math.clamp(dt * CONFIGURACION.GiroVuelo, 0, 1))
				if Vector3.new(mezcla.X, 0, mezcla.Z).Magnitude > 0.01 then
					Vuelo.direccion = Vector3.new(mezcla.X, 0, mezcla.Z).Unit
				end
			end

			raiz.CFrame = CFrame.new(actual, actual + Vuelo.direccion)
			raiz.AssemblyLinearVelocity = Vector3.zero
		end
	end

	-- el aura sigue al personaje en el mismo frame, después de mover el root
	if #Vuelo.auraPartes > 0 then
		local cframe = raiz.CFrame
		for _, parte in ipairs(Vuelo.auraPartes) do
			if parte.Parent then parte.CFrame = cframe end
		end
	end
end))

--// ---------- armas ----------
local Combate = {
	Equipada = nil,
	UltimoEquipado = 0,
	Objetivo = nil,
	Pantalla = nil,
	UltimoApuntado = 0,
	EnPantalla = false,
	EnAlcance = false,
	UltimoAtaque = 0,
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

-- Sin límite de un segundo cuando se fuerza: equipa en el acto al elegir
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

-- Equipada > fruta > espada > cuerpo > pistola
local function elegirArmaAutomatica()
	local personaje = JugadorLocal.Character
	local prioridad = { Fruta = 1, Espada = 2, Cuerpo = 3, Pistola = 4 }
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
--// ============================================================
--// KAB HUB v5.0 — PARTE 8/10
--// Apuntado · clicador · ataque · misiones · combate
--// ============================================================

-- Devuelve si el objetivo quedó dentro de la pantalla
local function apuntarA(parte)
	if not parte or not parte.Parent then
		Combate.EnPantalla = false
		return false
	end
	local camara = Espacio.CurrentCamera
	if not camara then return false end

	local meta = parte.Position + Vector3.new(0, CONFIGURACION.DesplazamientoApuntado, 0)

	if CONFIGURACION.BloqueoCamara and Estado.BloqueoCamara then
		camara.CFrame = camara.CFrame:Lerp(CFrame.new(camara.CFrame.Position, meta), 0.35)
	end

	local ahora = os.clock()
	if ahora - Combate.UltimoApuntado < CONFIGURACION.IntervaloApuntado then
		return Combate.EnPantalla
	end
	Combate.UltimoApuntado = ahora

	local punto, enPantalla = camara:WorldToViewportPoint(meta)
	Combate.EnPantalla = enPantalla and true or false
	if enPantalla then
		Combate.Pantalla = Vector2.new(punto.X, punto.Y)
		moverCursor(punto.X, punto.Y)
	end
	return Combate.EnPantalla
end

-- Habilidades Z/X/C/V: solo con fruta
local function usarHabilidad()
	indiceHabilidad = (indiceHabilidad % #CONFIGURACION.TeclasHabilidad) + 1
	local tecla = CONFIGURACION.TeclasHabilidad[indiceHabilidad]
	pulsarTecla(true, tecla)
	task.delay(0.07, function() pulsarTecla(false, tecla) end)
end

-- Clicador: hilo propio, rápido, solo con objetivo en pantalla y en alcance
local Clicador = { activo = false }

local function iniciarClicador()
	if Clicador.activo then return end
	Clicador.activo = true
	task.spawn(function()
		while Clicador.activo and Nucleo.Activo do
			local punto = Combate.Pantalla
			if punto and Estado.Arma and Combate.EnPantalla and Combate.EnAlcance then
				clicPantalla(punto.X, punto.Y)
				task.wait(CONFIGURACION.IntervaloClic)
			else
				task.wait(0.04)
			end
		end
	end)
end

local function detenerClicador()
	Clicador.activo = false
end

-- El clicador hace el M1; aquí solo el respaldo y las habilidades de fruta
local function atacar(objetivo)
	if not objetivo then return end
	local enPantalla = apuntarA(objetivo.Raiz)
	if not Estado.Arma then return end

	if enPantalla then return end

	local herramienta = asegurarArma()
	if herramienta then
		pcall(function() herramienta:Activate() end)
	end
end

local function invocarMision(nombre, nivel)
	local remotos = AlmacenReplicado:FindFirstChild("Remotes")
	local comm = remotos and remotos:FindFirstChild("CommF_")
	if not comm then return false end
	return pcall(function() comm:InvokeServer("StartQuest", nombre, nivel) end)
end

-- Reintenta unos segundos: el cuadro de misión tarda en aparecer
local function clicarBotonAceptar()
	for _ = 1, 12 do
		for _, objeto in ipairs(InterfazJugador:GetDescendants()) do
			if objeto:IsA("TextButton") and objeto.Visible and objeto.AbsoluteSize.Magnitude > 0
				and coincide(objeto.Text, CONFIGURACION.PalabrasAceptar) then
				pcall(function() objeto:Activate() end)
				local posicion = objeto.AbsolutePosition + (objeto.AbsoluteSize * 0.5)
				clicPantalla(posicion.X, posicion.Y)
				return true
			end
		end
		task.wait(0.2)
	end
	return false
end

-- Primero el prompt del NPC (ruta real del juego); el remoto queda de respaldo
local function tomarMision(dador)
	if dador.Prompt then
		dispararPrompt(dador.Prompt)
	else
		invocarMision(dador.Modelo.Name, dador.Nivel or obtenerNivelJugador() or 1)
	end
	if dador.Detector then dispararClic(dador.Detector) end
	task.spawn(clicarBotonAceptar)
end

local function buscarDadorPara(enemigo, posicion)
	local clave = normalizarNombre(enemigo.Modelo.Name)
	if clave == "" then return nil end

	local mejor, mejorPuntaje = nil, math.huge
	for _, d in ipairs(Escaneo.dadores) do
		if d.Modelo.Parent and d.Raiz.Parent then
			local claveDador = normalizarNombre(d.Modelo.Name)
			local diferencia = 0
			if d.Nivel and enemigo.Nivel then
				diferencia = math.abs(d.Nivel - enemigo.Nivel)
			end
			local puntaje

			if claveDador == clave
				or (claveDador ~= "" and (claveDador:find(clave, 1, true) or clave:find(claveDador, 1, true))) then
				puntaje = (d.Raiz.Position - enemigo.Raiz.Position).Magnitude + diferencia * 60
			else
				if not d.Nivel or diferencia > 8 then continue end
				puntaje = 6000 + (d.Raiz.Position - posicion).Magnitude + diferencia * 200
			end

			if puntaje < mejorPuntaje then mejor, mejorPuntaje = d, puntaje end
		end
	end
	return mejor
end

local function buscarDadorPorNivel(posicion, nivel)
	local banda = bandaDeNivel(nivel or 1) * 2
	local mejor, mejorPuntaje = nil, math.huge
	for _, d in ipairs(Escaneo.dadores) do
		if d.Modelo.Parent and d.Raiz.Parent then
			local puntaje
			if d.Nivel and nivel then
				local diferencia = math.abs(d.Nivel - nivel)
				if diferencia > banda then continue end
				puntaje = diferencia * 100 + (d.Raiz.Position - posicion).Magnitude * 0.2
			else
				puntaje = 5000 + (d.Raiz.Position - posicion).Magnitude
			end
			if puntaje < mejorPuntaje then mejor, mejorPuntaje = d, puntaje end
		end
	end
	return mejor
end

-- Se queda 3 studs sobre la cabeza y no se suelta mientras pega
local function combatir(objetivo, ahora, def)
	local _, raiz = obtenerPersonaje()
	if not raiz then return 0 end

	local cabeza = objetivo.Raiz.Position
	Vuelo.objetivo = cabeza + Vector3.new(0, CONFIGURACION.AlturaSobreCabeza, 0)

	local distancia = (cabeza - raiz.Position).Magnitude
	Combate.Objetivo = objetivo.Raiz

	local plano = Vector3.new(cabeza.X - raiz.Position.X, 0, cabeza.Z - raiz.Position.Z)
	if plano.Magnitude > 0.6 then Vuelo.direccion = plano.Unit end

	asegurarArma()

	local alcance = (def and def.Distancia or 16) + 6
	Combate.EnAlcance = distancia < alcance

	if Combate.EnAlcance then
		if ahora - Combate.UltimoAtaque > CONFIGURACION.IntervaloAtaque then
			Combate.UltimoAtaque = ahora
			atacar(objetivo)
		end

		if Estado.Arma == "Fruta" and ahora - Combate.UltimaHabilidad > CONFIGURACION.IntervaloHabilidad then
			Combate.UltimaHabilidad = ahora
			usarHabilidad()
		end
	end

	return distancia
end
--// ============================================================
--// KAB HUB v5.0 — PARTE 9/10
--// Ticks de farmeo, jefes, cofres y raids
--// ============================================================

local Mision = { Hasta = 0 }

local function tickFarmeo(ahora)
	local _, raiz = obtenerPersonaje()
	if not raiz then return end
	Vuelo.activar(true)

	local nivel = obtenerNivelJugador()
	local enemigo = elegirMejorEnemigo(raiz.Position)

	if not enemigo then
		Combate.Objetivo = nil
		Combate.EnAlcance = false
		if ahora > Mision.Hasta then
			local dador = buscarDadorPorNivel(raiz.Position, nivel)
			if dador then
				local distanciaDador = (dador.Raiz.Position - raiz.Position).Magnitude
				Vuelo.objetivo = dador.Raiz.Position + Vector3.new(0, CONFIGURACION.AlturaVuelo, 0)
				Aviso = "Misión Nv " .. tostring(dador.Nivel or "?") .. " · " .. dador.Modelo.Name
				if distanciaDador < CONFIGURACION.DistanciaMision then
					Mision.Hasta = ahora + CONFIGURACION.TiempoMision
					tomarMision(dador)
				end
				return
			end
		end
		Vuelo.objetivo = raiz.Position
		if CONFIGURACION.SoloMarMasAlto[IdMar] then
			Aviso = "Buscando el NPC más fuerte del mar"
		else
			Aviso = nivel and ("Sin NPC de nivel " .. nivel .. " · buscando") or "Leyendo nivel..."
		end
		return
	end

	if enemigo.Nivel and ahora > Mision.Hasta then
		local dador = buscarDadorPara(enemigo, raiz.Position)
		if dador then
			local distanciaDador = (dador.Raiz.Position - raiz.Position).Magnitude
			if distanciaDador < CONFIGURACION.DistanciaMision then
				Mision.Hasta = ahora + CONFIGURACION.TiempoMision
				tomarMision(dador)
			else
				Vuelo.objetivo = dador.Raiz.Position + Vector3.new(0, CONFIGURACION.AlturaVuelo, 0)
				Aviso = "Misión Nv " .. tostring(enemigo.Nivel) .. " · " .. dador.Modelo.Name
				return
			end
		end
	end

	local def = CONFIGURACION.Armas[Estado.Arma]
	local distancia = combatir(enemigo, ahora, def)

	Aviso = string.format("%s%s · %.0f m", enemigo.Modelo.Name,
		enemigo.Nivel and (" [Nv " .. enemigo.Nivel .. "]") or "", distancia)
end

-- Jefes: todo el mapa, sin límite de rango ni de nivel, nunca NPCs normales
local function tickJefes(ahora)
	local _, raiz = obtenerPersonaje()
	if not raiz then return end
	Vuelo.activar(true)

	local jefe = masCercano(Escaneo.jefes, raiz.Position, function(j) return j.Raiz.Position end, function(j)
		if not (j.Modelo.Parent and j.Raiz.Parent) then return false end
		local hum = j.Modelo:FindFirstChildOfClass("Humanoid")
		return hum ~= nil and hum.Health > 0
	end)

	if not jefe then
		Combate.Objetivo = nil
		Combate.EnAlcance = false
		Aviso = "Buscando jefes por todo el mapa"

		if not Vuelo.objetivo or (Vuelo.objetivo - raiz.Position).Magnitude < 45 then
			local destino
			if #Escaneo.islas > 0 then
				local isla = Escaneo.islas[math.random(#Escaneo.islas)]
				local angulo = math.random() * math.pi * 2
				destino = isla.Posicion
					+ Vector3.new(math.cos(angulo), 0, math.sin(angulo)) * math.random(60, 260)
			else
				destino = raiz.Position + Vector3.new(math.random(-900, 900), 0, math.random(-900, 900))
			end
			local suelo = sueloEn(destino)
			Vuelo.objetivo = Vector3.new(destino.X, (suelo and suelo.Y or destino.Y)
				+ CONFIGURACION.AlturaVuelo + 10, destino.Z)
		end
		return
	end

	local def = CONFIGURACION.Armas[Estado.Arma]
	local distancia = combatir(jefe, ahora, def)

	Aviso = string.format("Jefe: %s%s · %.0f m", jefe.Modelo.Name,
		jefe.Nivel and (" [Nv " .. jefe.Nivel .. "]") or "", distancia)
end

local Cofre = { Actual = nil, Hasta = 0 }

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
			return c.Objeto.Parent ~= nil
		end)
		if cofre then
			Cofre.Actual = cofre
			Cofre.Hasta = ahora + CONFIGURACION.BloqueoCofre
		end
	end

	if cofre then
		local distancia = (cofre.Posicion - raiz.Position).Magnitude
		Vuelo.objetivo = cofre.Posicion + Vector3.new(0, CONFIGURACION.AlturaVuelo, 0)
		Aviso = string.format("Cofre · %.0f m", distancia)
		if distancia < CONFIGURACION.AlcanceCofre then
			saqueados[cofre.Objeto] = ahora + CONFIGURACION.ListaNegraCofre
			Cofre.Actual = nil
			if cofre.Prompt then dispararPrompt(cofre.Prompt) end
			local detector = cofre.Objeto:FindFirstChildWhichIsA("ClickDetector", true)
			if detector then dispararClic(detector) end
		end
		return
	end

	Aviso = "Patrullando el mapa en busca de cofres"
	if not Vuelo.objetivo or (Vuelo.objetivo - raiz.Position).Magnitude < 30 then
		if #Escaneo.islas > 0 then
			local isla = Escaneo.islas[math.random(#Escaneo.islas)]
			local angulo = math.random() * math.pi * 2
			local punto = isla.Posicion
				+ Vector3.new(math.cos(angulo), 0, math.sin(angulo)) * math.random(40, 200)
			local suelo = sueloEn(punto)
			Vuelo.objetivo = Vector3.new(punto.X, (suelo and suelo.Y or punto.Y)
				+ CONFIGURACION.AlturaVuelo + 10, punto.Z)
		else
			local punto = raiz.Position + Vector3.new(math.random(-700, 700), 0, math.random(-700, 700))
			local suelo = sueloEn(punto)
			Vuelo.objetivo = Vector3.new(punto.X, (suelo and suelo.Y or punto.Y)
				+ CONFIGURACION.AlturaVuelo + 10, punto.Z)
		end
	end
end

local function tickRaids(ahora)
	local _, raiz = obtenerPersonaje()
	if not raiz then return end
	Vuelo.activar(true)
	Combate.Objetivo = nil
	Combate.EnAlcance = false

	local portal = masCercano(Escaneo.portales, raiz.Position, function(p) return p.Raiz.Position end)
	if not portal then
		Aviso = "Sin portal de raid"
		Vuelo.objetivo = raiz.Position
		return
	end

	Vuelo.objetivo = portal.Raiz.Position + Vector3.new(0, CONFIGURACION.AlturaVuelo, 0)
	Aviso = "Raid: " .. portal.Modelo.Name

	if (portal.Raiz.Position - raiz.Position).Magnitude < 16
		and ahora - Combate.UltimaHabilidad > CONFIGURACION.EnfriamientoPrompt then
		Combate.UltimaHabilidad = ahora
		dispararPrompt(portal.Prompt)
		if portal.Detector then dispararClic(portal.Detector) end
	end
end
--// ============================================================
--// KAB HUB v5.0 — PARTE 10/10
--// Resaltado · teletransporte · bucle · interfaz · arranque
--// ============================================================

local Resaltado = { carpeta = nil, etiquetas = {} }

local function posicionVivaIsla(item)
	local objeto = item.Objeto
	if not objeto or not objeto.Parent then return nil end
	if objeto:IsA("BasePart") then return objeto.Position end
	local posicion = posicionIsla(objeto)
	return posicion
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

local Teletransporte = {
	Activo = false,
	Fase = "inactivo",
	Nombre = "",
	Aterrizaje = nil,
	Isla = nil,
	UltimoMovimiento = 0,
	UltimaDistancia = math.huge,
}
local islaElegida = nil
local iniciarTeletransporte

local function hayMovimiento()
	return Estado.Farmear or Estado.Cofres or Estado.Jefes or Estado.Raids or Teletransporte.Activo
end

local function aterrizarEn(posicion, nombre)
	local _, raiz = obtenerPersonaje()
	if raiz then
		raiz.CFrame = CFrame.new(posicion + Vector3.new(0, 2, 0))
		raiz.AssemblyLinearVelocity = Vector3.zero
	end
	Vuelo.bloquearEn(posicion + Vector3.new(0, CONFIGURACION.DesfaseAterrizaje, 0))
	Teletransporte.Fase = "bloqueado"
	Aviso = "Aterrizado en " .. nombre
end

-- Distancia horizontal: el destino está en el suelo, medir en 3D nunca llegaba
local function tickTeletransporte(ahora)
	local _, raiz = obtenerPersonaje()
	if not raiz then return end

	if Teletransporte.Isla and not Teletransporte.Isla.Objeto.Parent then
		local otra = masCercano(Escaneo.islas, raiz.Position, function(i) return i.Posicion end)
		if otra then
			iniciarTeletransporte(otra)
			return
		end
	end

	if Teletransporte.Fase == "viaje" then
		Vuelo.activar(true)
		Combate.Objetivo = nil
		local aterrizaje = Teletransporte.Aterrizaje
		local plano = Vector3.new(aterrizaje.X - raiz.Position.X, 0, aterrizaje.Z - raiz.Position.Z)
		local distanciaH = plano.Magnitude
		local distanciaV = math.abs(aterrizaje.Y - raiz.Position.Y)

		Vuelo.objetivo = aterrizaje + Vector3.new(0, CONFIGURACION.AlturaVuelo, 0)
		Aviso = string.format("Volando a %s · %.0f m", Teletransporte.Nombre, distanciaH)

		if distanciaH < CONFIGURACION.RadioLlegada and distanciaV < 30 then
			aterrizarEn(aterrizaje, Teletransporte.Nombre)
			return
		end

		if math.abs(distanciaH - Teletransporte.UltimaDistancia) > 12 then
			Teletransporte.UltimaDistancia = distanciaH
			Teletransporte.UltimoMovimiento = ahora
		elseif ahora - Teletransporte.UltimoMovimiento > CONFIGURACION.TiempoAtascado then
			Teletransporte.UltimoMovimiento = ahora
			local base = (Teletransporte.Isla and Teletransporte.Isla.Posicion) or raiz.Position
			Teletransporte.Aterrizaje = sueloEn(base) or Teletransporte.Aterrizaje
		end
	elseif Teletransporte.Fase == "bloqueado" then
		Aviso = "Bloqueado en " .. Teletransporte.Nombre
	end
end

function iniciarTeletransporte(isla)
	if not isla or not isla.Objeto.Parent then return false end
	local aterrizaje = sueloEn(isla.Posicion)
	if not aterrizaje then return false end

	Teletransporte.Isla = isla
	Teletransporte.Nombre = isla.Mostrar or isla.Nombre
	Teletransporte.Aterrizaje = aterrizaje
	Teletransporte.Fase = "viaje"
	Teletransporte.Activo = true
	Teletransporte.UltimoMovimiento = os.clock()
	Teletransporte.UltimaDistancia = math.huge
	Vuelo.liberar()
	Vuelo.activar(true)
	Vuelo.objetivo = aterrizaje + Vector3.new(0, CONFIGURACION.AlturaVuelo, 0)
	return true
end

local function detenerTeletransporte()
	Teletransporte.Activo, Teletransporte.Fase = false, "inactivo"
	Teletransporte.Isla, Teletransporte.Aterrizaje = nil, nil
	Vuelo.liberar()
	Vuelo.objetivo = nil
	if not hayMovimiento() then Vuelo.activar(false) end
end

local function ponerAviso(visible, texto)
	if not Interfaz.AvisoInferior or not Interfaz.AvisoInferiorEtiqueta then return end
	if texto then Interfaz.AvisoInferiorEtiqueta.Text = texto end
	Interfaz.AvisoInferior.Visible = visible
end

local function conductorActivo()
	if Teletransporte.Activo and Teletransporte.Fase == "viaje" then return "teletransporte" end
	if Estado.Jefes then return "jefes" end
	if Estado.Farmear then return "farmeo" end
	if Estado.Cofres then return "cofres" end
	if Estado.Raids then return "raids" end
	return nil
end

local siguienteEscaneo = { enemigos = 0, cofres = 0, islas = 0, portales = 0, jefes = 0 }
local ultimaClaveIslas, ultimoResaltado, ultimoEscaneoResaltado = "", 0, 0
local ultimoError, ultimoTick = nil, os.clock()

local function escaneoSeguro(fn)
	local ok, err = pcall(fn)
	if not ok then
		if err ~= ultimoError then
			warn("[KAB] escaneo: " .. tostring(err))
			ultimoError = err
		end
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

	if conductor == "farmeo" or conductor == "jefes" then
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
		if Vuelo.activo and not Vuelo.bloqueado then Vuelo.activar(false) end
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
			if not ok then
				if err ~= ultimoError then
					warn("[KAB] bucle: " .. tostring(err))
					ultimoError = err
				end
			end
		end
	end)
end

task.spawn(function()
	while Nucleo.Activo do
		task.wait(1)
		if Nucleo.Activo and os.clock() - ultimoTick > 5 then
			warn("[KAB] bucle atascado, reiniciando")
			ultimoTick = os.clock()
			iniciarBuclePrincipal()
		end
	end
end)

ServicioEjecucion:BindToRenderStep("KAB_Apuntado", Enum.RenderPriority.Camera.Value + 1, function()
	if Combate.Objetivo and Combate.Objetivo.Parent then
		apuntarA(Combate.Objetivo)
	end
end)
--// ============================================================
--// KAB HUB v5.0 — PARTE 11/11
--// Interfaz: base · pestañas · páginas · cierre · arranque
--// ============================================================

local Paginas = {}
local Interruptores = {}

do
	Interfaz.Pantalla = Instance.new("ScreenGui")
	Interfaz.Pantalla.Name = NOMBRE_INTERFAZ
	Interfaz.Pantalla.ResetOnSpawn = false
	Interfaz.Pantalla.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	Interfaz.Pantalla.Parent = InterfazJugador

	Interfaz.BaseSize = UDim2.fromOffset(520, 340)

	local principal = Instance.new("Frame")
	principal.Size = Interfaz.BaseSize
	principal.AnchorPoint = Vector2.new(0.5, 0.5)
	principal.Position = UDim2.fromScale(0.5, 0.5)
	principal.BackgroundColor3 = CONFIGURACION.AzulMarino
	principal.BorderSizePixel = 0
	principal.ClipsDescendants = true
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
	titulo.Size = UDim2.new(1, -110, 1, 0)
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
	contenedor.Size = UDim2.fromOffset(74, 30)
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
end
local function apagarOtros(nombre)
	for clave, control in pairs(Interruptores) do
		if clave ~= nombre and control.Leer() then control.Poner(false) end
	end
end

function seleccionarPestana(nombre)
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

do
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
	barraLateral.Parent = Interfaz.Marco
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
	contenedorPaginas.Parent = Interfaz.Marco
	agregarEsquina(contenedorPaginas, 10)
	agregarBorde(contenedorPaginas, Color3.fromRGB(90, 120, 180), 1, 0.6)

	local orden = 0
	Interfaz.CrearPestana = function(nombrePestana)
		orden += 1
		local boton = Instance.new("TextButton")
		boton.Size = UDim2.new(1, 0, 0, 36)
		boton.BackgroundColor3 = Color3.fromRGB(16, 22, 38)
		boton.BackgroundTransparency = 0.35
		boton.Text = ""
		boton.AutoButtonColor = false
		boton.LayoutOrder = orden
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
end

local ordenDiseno = 0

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

local function crearTarjetaInterruptor(padre, tituloTexto, descripcionTexto, alCambiar)
	ordenDiseno += 1
	local tarjeta = Instance.new("Frame")
	tarjeta.Size = UDim2.new(1, 0, 0, 62)
	tarjeta.BackgroundColor3 = CONFIGURACION.FondoTarjeta
	tarjeta.BackgroundTransparency = 0.22
	tarjeta.BorderSizePixel = 0
	tarjeta.LayoutOrder = ordenDiseno
	tarjeta.ZIndex = 7
	tarjeta.Parent = padre
	agregarEsquina(tarjeta, 10)
	local borde = agregarBorde(tarjeta, Color3.fromRGB(90, 120, 180), 1.1, 0.55)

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
	flecha.Text = "▼"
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
		flecha.Text = abierto and "▲" or "▼"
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
--// ---------- pestaña Farmeo ----------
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

refrescarListaArmas()

do
	local elegida = elegirArmaAutomatica()
	if elegida then
		DesplegableArmas.PonerTexto(elegida.Name)
		Aviso = "Arma detectada: " .. elegida.Name
	else
		DesplegableArmas.PonerTexto("Sin armas en el inventario")
	end
end

crearEncabezado(PaginaFarmeo, "OPCIONES DE FARMEO")

local interruptorFarmeo
interruptorFarmeo = crearTarjetaInterruptor(PaginaFarmeo, "Farmeo de nivel",
	"Vuela sobre el NPC más fuerte y lo golpea con el clicador mientras se queda sobre su cabeza.",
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
		else
			Combate.Objetivo = nil
			Combate.EnAlcance = false
			if not hayMovimiento() then Vuelo.activar(false) end
			ponerAviso(false)
		end
	end)
Interruptores.Farmear = interruptorFarmeo

local interruptorCofres
interruptorCofres = crearTarjetaInterruptor(PaginaFarmeo, "Auto cofres",
	"Recorre el mapa volando y abre cofres sin límite de rango.",
	function(encendido)
		if encendido then apagarOtros("Cofres") end
		Estado.Cofres = encendido
		if encendido then
			Vuelo.activar(true)
			Aviso = "Buscando cofres"
		else
			Cofre.Actual, Cofre.Hasta = nil, 0
			if not hayMovimiento() then Vuelo.activar(false) end
			ponerAviso(false)
		end
	end)
Interruptores.Cofres = interruptorCofres

local interruptorJefes
interruptorJefes = crearTarjetaInterruptor(PaginaFarmeo, "Auto jefes",
	"Busca jefes por todo el mapa sin límite de nivel ni de rango y los ataca con el arma elegida.",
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
		else
			Combate.Objetivo = nil
			Combate.EnAlcance = false
			if not hayMovimiento() then Vuelo.activar(false) end
			ponerAviso(false)
		end
	end)
Interruptores.Jefes = interruptorJefes

--// ---------- pestaña Raids y resaltado ----------
local PaginaRaids = Interfaz.CrearPestana("Raids y resaltado")
crearEncabezado(PaginaRaids, "RAIDS Y VISUALIZACIÓN")

local interruptorRaids
interruptorRaids = crearTarjetaInterruptor(PaginaRaids, "Auto raids",
	"Vuela al portal de raid más cercano y lo activa.",
	function(encendido)
		if encendido then apagarOtros("Raids") end
		Estado.Raids = encendido
		if encendido then
			Vuelo.activar(true)
			Aviso = "Buscando raid"
		else
			if not hayMovimiento() then Vuelo.activar(false) end
			ponerAviso(false)
		end
	end)
Interruptores.Raids = interruptorRaids

crearTarjetaInterruptor(PaginaRaids, "Resaltado de islas",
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

--// ---------- pestaña Teletransporte ----------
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
interruptorTeleport = crearTarjetaInterruptor(PaginaTeleport, "Activar teletransporte",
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
--// ---------- pestaña Ajustes ----------
local PaginaAjustes = Interfaz.CrearPestana("Ajustes")

crearEncabezado(PaginaAjustes, "CÁMARA")
crearTarjetaInterruptor(PaginaAjustes, "Bloqueo de cámara",
	"La cámara sigue al objetivo automáticamente. Apágalo si prefieres moverla tú.",
	function(encendido) Estado.BloqueoCamara = encendido end)

crearEncabezado(PaginaAjustes, "MODO DE ENTRADA")

do
	ordenDiseno += 1
	local tarjeta = Instance.new("Frame")
	tarjeta.Size = UDim2.new(1, 0, 0, 88)
	tarjeta.BackgroundColor3 = CONFIGURACION.FondoTarjeta
	tarjeta.BackgroundTransparency = 0.22
	tarjeta.BorderSizePixel = 0
	tarjeta.LayoutOrder = ordenDiseno
	tarjeta.ZIndex = 7
	tarjeta.Parent = PaginaAjustes
	agregarEsquina(tarjeta, 10)
	agregarBorde(tarjeta, Color3.fromRGB(90, 120, 180), 1.1, 0.55)

	local titulo = Instance.new("TextLabel")
	titulo.Size = UDim2.new(1, -24, 0, 22)
	titulo.Position = UDim2.fromOffset(12, 8)
	titulo.BackgroundTransparency = 1
	titulo.Text = "Móvil sin cursor · PC con mouse real"
	titulo.TextColor3 = CONFIGURACION.BlancoTexto
	titulo.Font = Enum.Font.GothamBold
	titulo.TextSize = 12
	titulo.TextXAlignment = Enum.TextXAlignment.Left
	titulo.ZIndex = 8
	titulo.Parent = tarjeta

	local fila = Instance.new("Frame")
	fila.Size = UDim2.new(1, -24, 0, 34)
	fila.Position = UDim2.fromOffset(12, 42)
	fila.BackgroundTransparency = 1
	fila.ZIndex = 8
	fila.Parent = tarjeta

	local listaFila = Instance.new("UIListLayout")
	listaFila.FillDirection = Enum.FillDirection.Horizontal
	listaFila.HorizontalAlignment = Enum.HorizontalAlignment.Center
	listaFila.Padding = UDim.new(0, 8)
	listaFila.Parent = fila

	local botonesModo = {}
	local function aplicarModo(clave)
		Estado.ModoEntrada = clave
		Entrada.modo = detectarModo()
		for k, datos in pairs(botonesModo) do
			local activo = (k == clave)
			animar(datos.Boton, 0.15, {
				BackgroundColor3 = activo and Color3.fromRGB(32, 62, 110) or Color3.fromRGB(22, 28, 46),
			})
			datos.Borde.Color = activo and CONFIGURACION.Cian or Color3.fromRGB(80, 100, 145)
			datos.Borde.Transparency = activo and 0.05 or 0.65
			datos.Boton.TextColor3 = activo and CONFIGURACION.BlancoTexto or CONFIGURACION.TextoApagado
		end
	end

	for _, opcion in ipairs({
		{ Clave = "auto", Texto = "Automático" },
		{ Clave = "movil", Texto = "Móvil" },
		{ Clave = "pc", Texto = "PC" },
	}) do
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
		botonesModo[opcion.Clave] = { Boton = boton, Borde = borde }
		rastrear(boton.MouseButton1Click:Connect(function() aplicarModo(opcion.Clave) end))
	end
	aplicarModo("auto")
end

crearEncabezado(PaginaAjustes, "TAMAÑO DE LA INTERFAZ")

do
	ordenDiseno += 1
	local tarjeta = Instance.new("Frame")
	tarjeta.Size = UDim2.new(1, 0, 0, 86)
	tarjeta.BackgroundColor3 = CONFIGURACION.FondoTarjeta
	tarjeta.BackgroundTransparency = 0.22
	tarjeta.BorderSizePixel = 0
	tarjeta.LayoutOrder = ordenDiseno
	tarjeta.ZIndex = 7
	tarjeta.Parent = PaginaAjustes
	agregarEsquina(tarjeta, 10)
	agregarBorde(tarjeta, Color3.fromRGB(90, 120, 180), 1.1, 0.55)

	local titulo = Instance.new("TextLabel")
	titulo.Size = UDim2.new(1, -24, 0, 22)
	titulo.Position = UDim2.fromOffset(12, 8)
	titulo.BackgroundTransparency = 1
	titulo.Text = "Tamaño de la interfaz"
	titulo.TextColor3 = CONFIGURACION.BlancoTexto
	titulo.Font = Enum.Font.GothamBold
	titulo.TextSize = 13
	titulo.TextXAlignment = Enum.TextXAlignment.Left
	titulo.ZIndex = 8
	titulo.Parent = tarjeta

	local fila = Instance.new("Frame")
	fila.Size = UDim2.new(1, -24, 0, 34)
	fila.Position = UDim2.fromOffset(12, 40)
	fila.BackgroundTransparency = 1
	fila.ZIndex = 8
	fila.Parent = tarjeta

	local listaFila = Instance.new("UIListLayout")
	listaFila.FillDirection = Enum.FillDirection.Horizontal
	listaFila.HorizontalAlignment = Enum.HorizontalAlignment.Center
	listaFila.Padding = UDim.new(0, 8)
	listaFila.Parent = fila

	local botonesTamano = {}
	local function aplicarTamano(clave)
		animar(Interfaz.Escala, 0.20, { Scale = CONFIGURACION.EscalasTamano[clave] or 1.0 })
		for k, datos in pairs(botonesTamano) do
			local activo = (k == clave)
			animar(datos.Boton, 0.15, {
				BackgroundColor3 = activo and Color3.fromRGB(32, 62, 110) or Color3.fromRGB(22, 28, 46),
			})
			datos.Borde.Color = activo and CONFIGURACION.Cian or Color3.fromRGB(80, 100, 145)
			datos.Borde.Transparency = activo and 0.05 or 0.65
			datos.Boton.TextColor3 = activo and CONFIGURACION.BlancoTexto or CONFIGURACION.TextoApagado
		end
	end

	for _, opcion in ipairs({
		{ Clave = "Pequeno", Texto = "Pequeño" },
		{ Clave = "Mediano", Texto = "Mediano" },
		{ Clave = "Grande", Texto = "Grande" },
	}) do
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
		botonesTamano[opcion.Clave] = { Boton = boton, Borde = borde }
		rastrear(boton.MouseButton1Click:Connect(function() aplicarTamano(opcion.Clave) end))
	end
	aplicarTamano("Mediano")
end

--// ---------- confirmación, burbuja y arrastre ----------
do
	local atenuador = Instance.new("Frame")
	atenuador.Size = UDim2.fromScale(1, 1)
	atenuador.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	atenuador.BackgroundTransparency = 0.32
	atenuador.BorderSizePixel = 0
	atenuador.Visible = false
	atenuador.Active = true
	atenuador.ZIndex = 20
	atenuador.Parent = Interfaz.Marco
	Interfaz.Atenuador = atenuador

	local caja = Instance.new("Frame")
	caja.Size = UDim2.fromOffset(315, 145)
	caja.AnchorPoint = Vector2.new(0.5, 0.5)
	caja.Position = UDim2.fromScale(0.5, 0.5)
	caja.BackgroundColor3 = Color3.fromRGB(15, 20, 34)
	caja.BackgroundTransparency = 0.04
	caja.BorderSizePixel = 0
	caja.ZIndex = 21
	caja.Parent = atenuador
	agregarEsquina(caja, 12)
	adjuntarLED(agregarBorde(caja, Color3.fromRGB(255, 255, 255), 1.8, 0.1), 45)

	local mensaje = Instance.new("TextLabel")
	mensaje.Size = UDim2.new(1, -28, 0, 56)
	mensaje.Position = UDim2.fromOffset(14, 16)
	mensaje.BackgroundTransparency = 1
	mensaje.Text = "¿Deseas eliminar el script de la pantalla?"
	mensaje.TextColor3 = CONFIGURACION.BlancoTexto
	mensaje.Font = Enum.Font.GothamSemibold
	mensaje.TextSize = 15
	mensaje.TextWrapped = true
	mensaje.ZIndex = 22
	mensaje.Parent = caja

	local botonSi = Instance.new("TextButton")
	botonSi.Size = UDim2.new(0.5, -20, 0, 38)
	botonSi.Position = UDim2.new(0, 14, 1, -52)
	botonSi.BackgroundColor3 = CONFIGURACION.RojoPeligro
	botonSi.Text = "Confirmar"
	botonSi.TextColor3 = CONFIGURACION.BlancoTexto
	botonSi.Font = Enum.Font.GothamBold
	botonSi.TextSize = 14
	botonSi.ZIndex = 22
	botonSi.Parent = caja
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
	botonNo.ZIndex = 22
	botonNo.Parent = caja
	Interfaz.BotonCancelar = botonNo
	agregarEsquina(botonNo, 8)

	local burbuja = Instance.new("TextButton")
	burbuja.Size = UDim2.fromOffset(CONFIGURACION.TamanoBurbuja, CONFIGURACION.TamanoBurbuja)
	burbuja.AnchorPoint = Vector2.new(0.5, 0.5)
	burbuja.Position = UDim2.new(0.08, 0, 0.35, 0)
	burbuja.BackgroundColor3 = CONFIGURACION.AzulMarino
	burbuja.Text = "HUB"
	burbuja.TextColor3 = Color3.fromRGB(255, 255, 255)
	burbuja.Font = Enum.Font.GothamBlack
	burbuja.TextSize = 14
	burbuja.AutoButtonColor = false
	burbuja.Visible = false
	burbuja.ZIndex = 30
	burbuja.Parent = Interfaz.Pantalla
	Interfaz.Burbuja = burbuja
	agregarEsquina(burbuja, math.floor(CONFIGURACION.TamanoBurbuja / 2))
	adjuntarLED(agregarBorde(burbuja, Color3.fromRGB(255, 255, 255), 2.5, 0), 90)
end

local anguloLED = 0
rastrear(ServicioEjecucion.Heartbeat:Connect(function(dt)
	if #DegradadosLED == 0 then return end
	anguloLED = (anguloLED + dt * 95) % 360
	for i, degradado in ipairs(DegradadosLED) do
		if degradado and degradado.Parent then degradado.Rotation = (anguloLED + (i * 25)) % 360 end
	end
end))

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

local function minimizarInterfaz()
	if Nucleo.Ocupado or Nucleo.Minimizado then return end
	Nucleo.Ocupado = true
	Interfaz.Atenuador.Visible = false
	local a = animar(Interfaz.Marco, 0.18, { Size = UDim2.fromOffset(0, 0) })
	a.Completed:Wait()
	Interfaz.Marco.Visible = false
	Nucleo.Minimizado = true
	Interfaz.Burbuja.Size = UDim2.fromOffset(0, 0)
	Interfaz.Burbuja.Visible = true
	animar(Interfaz.Burbuja, 0.18, {
		Size = UDim2.fromOffset(CONFIGURACION.TamanoBurbuja, CONFIGURACION.TamanoBurbuja),
	})
	Nucleo.Ocupado = false
end

local function restaurarInterfaz()
	if Nucleo.Ocupado or not Nucleo.Minimizado then return end
	Nucleo.Ocupado = true
	local a = animar(Interfaz.Burbuja, 0.14, { Size = UDim2.fromOffset(0, 0) })
	a.Completed:Wait()
	Interfaz.Burbuja.Visible = false
	Nucleo.Minimizado = false
	Interfaz.Marco.Size = UDim2.fromOffset(0, 0)
	Interfaz.Marco.Visible = true
	animar(Interfaz.Marco, 0.20, { Size = Interfaz.BaseSize })
	Nucleo.Ocupado = false
end

local function destruirInterfaz()
	Nucleo.Activo = false
	detenerClicador()
	Estado.Farmear, Estado.Cofres, Estado.Jefes, Estado.Raids, Estado.Resaltado = false, false, false, false, false
	Estado.Arma, Estado.Herramienta = nil, nil
	Teletransporte.Activo, Teletransporte.Fase = false, "inactivo"
	islaElegida = nil
	Cofre.Actual, Cofre.Hasta = nil, 0
	Combate.Objetivo, Combate.Equipada, Combate.Pantalla = nil, nil, nil
	Combate.EnPantalla, Combate.EnAlcance = false, false
	ponerResaltado(false)
	Vuelo.liberar()
	Vuelo.objetivo = nil
	Vuelo.activar(false)
	pcall(function() ServicioEjecucion:UnbindFromRenderStep("KAB_Apuntado") end)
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

rastrear(Interfaz.BotonMinimizar.MouseButton1Click:Connect(minimizarInterfaz))
rastrear(Interfaz.BotonCerrar.MouseButton1Click:Connect(function()
	if Nucleo.Ocupado then return end
	Interfaz.Atenuador.Visible = true
end))
rastrear(Interfaz.BotonCancelar.MouseButton1Click:Connect(function()
	Interfaz.Atenuador.Visible = false
end))
rastrear(Interfaz.BotonConfirmar.MouseButton1Click:Connect(destruirInterfaz))

rastrear(JugadorLocal.CharacterAdded:Connect(function()
	Vuelo.activo, Vuelo.bloqueado, Vuelo.objetivo, Vuelo.posicionFija = false, false, nil, nil
	Vuelo.suave = nil
	Vuelo.direccion = Vector3.new(0, 0, -1)
	Vuelo.velocidad = 0
	Vuelo.aura, Vuelo.auraPartes = nil, {}
	Vuelo.colisionGuardada = nil
	Cofre.Actual, Cofre.Hasta = nil, 0
	Teletransporte.Fase = "inactivo"
	Teletransporte.Activo = false
	Combate.Equipada, Combate.Objetivo, Combate.Pantalla = nil, nil, nil
	Combate.EnPantalla, Combate.EnAlcance = false, false
	local _, _, hum = obtenerPersonaje()
	if hum then
		hum.PlatformStand = false
		hum.WalkSpeed = Vuelo.velocidadGuardada or 16
		hum.AutoRotate = true
	end
	task.delay(1.5, function()
		if not Nucleo.Activo then return end
		refrescarListaArmas()
		local elegida = elegirArmaAutomatica()
		if elegida then DesplegableArmas.PonerTexto(elegida.Name) end
	end)
end))

seleccionarPestana("Farmeo")
local okCarga, errCarga = pcall(escanearTodo)
if not okCarga then warn("[KAB] escaneo inicial: " .. tostring(errCarga)) end
refrescarDesplegable()
ponerAviso(true, "KAB HUB listo · elige arma y opción")
print("[KAB] interfaz lista")
iniciarBuclePrincipal()
