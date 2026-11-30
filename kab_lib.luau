--// KAB HUB · librería de interfaz
local Tween = game:GetService("TweenService")
local Run = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Jugadores = game:GetService("Players")
local Jugador = Jugadores.LocalPlayer
local PG = Jugador:WaitForChild("PlayerGui")
local Camara = workspace.CurrentCamera

local Lib = {}
local C = {
	Fondo = Color3.fromRGB(11, 15, 26),
	Barra = Color3.fromRGB(9, 13, 24),
	Panel = Color3.fromRGB(18, 24, 42),
	Tarjeta = Color3.fromRGB(13, 18, 32),
	Borde = Color3.fromRGB(90, 120, 180),
	Oro = Color3.fromRGB(245, 190, 65),
	Cian = Color3.fromRGB(0, 230, 255),
	Verde = Color3.fromRGB(46, 204, 113),
	Rojo = Color3.fromRGB(210, 55, 68),
	Texto = Color3.fromRGB(245, 248, 255),
	Apagado = Color3.fromRGB(170, 184, 208),
}
Lib.C = C

local Conexiones, LED = {}, {}

local function rastrear(c)
	table.insert(Conexiones, c)
	return c
end

local function esquina(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
	return c
end

local function borde(o, color, grosor, trans)
	local b = Instance.new("UIStroke")
	b.Color = color
	b.Thickness = grosor or 1.2
	b.Transparency = trans or 0
	b.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	b.Parent = o
	return b
end

local function led(o, rot)
	local g = Instance.new("UIGradient")
	g.Rotation = rot or 0
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 245, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 50, 155)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 245, 255)),
	})
	g.Parent = o
	table.insert(LED, g)
	return g
end

local function animar(o, d, props)
	local t = Tween:Create(o, TweenInfo.new(d, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local angulo = 0
rastrear(Run.Heartbeat:Connect(function(dt)
	if #LED == 0 then return end
	angulo = (angulo + dt * 90) % 360
	for i, g in ipairs(LED) do
		if g.Parent then g.Rotation = (angulo + i * 23) % 360 end
	end
end))

local function arrastrar(asa, destino, alTocar)
	local activo, movido, inicio, base = false, false, nil, nil
	local function vp()
		return Camara and Camara.ViewportSize or Vector2.new(1280, 720)
	end
	rastrear(asa.InputBegan:Connect(function(e)
		if e.UserInputType ~= Enum.UserInputType.MouseButton1
			and e.UserInputType ~= Enum.UserInputType.Touch then return end
		activo, movido = true, false
		inicio = e.Position
		local p, t = destino.Position, vp()
		base = Vector2.new(p.X.Scale * t.X + p.X.Offset, p.Y.Scale * t.Y + p.Y.Offset)
	end))
	rastrear(Input.InputChanged:Connect(function(e)
		if not activo or not destino.Parent then return end
		local delta = e.Position - inicio
		if delta.Magnitude > 8 then movido = true end
		if not movido then return end
		local t, mitad = vp(), destino.AbsoluteSize * 0.5
		destino.Position = UDim2.fromOffset(
			math.clamp(base.X + delta.X, mitad.X + 6, t.X - mitad.X - 6),
			math.clamp(base.Y + delta.Y, mitad.Y + 6, t.Y - mitad.Y - 46)
		)
	end))
	rastrear(Input.InputEnded:Connect(function()
		if not activo then return end
		activo = false
		if not movido and alTocar then alTocar() end
	end))
end

function Lib.Carga()
	local pantalla = Instance.new("ScreenGui")
	pantalla.Name = "KAB_Carga"
	pantalla.ResetOnSpawn = false
	pantalla.DisplayOrder = 50
	pantalla.Parent = PG

	local caja = Instance.new("Frame")
	caja.Size = UDim2.fromOffset(320, 140)
	caja.AnchorPoint = Vector2.new(0.5, 0.5)
	caja.Position = UDim2.fromScale(0.5, 0.5)
	caja.BackgroundColor3 = C.Barra
	caja.BorderSizePixel = 0
	caja.Parent = pantalla
	esquina(caja, 12)
	led(borde(caja, Color3.new(1, 1, 1), 2, 0), 0)

	local titulo = Instance.new("TextLabel")
	titulo.Size = UDim2.new(1, -20, 0, 28)
	titulo.Position = UDim2.fromOffset(10, 14)
	titulo.BackgroundTransparency = 1
	titulo.Text = "KAB HUB DOMINA"
	titulo.TextColor3 = Color3.new(1, 1, 1)
	titulo.Font = Enum.Font.GothamBlack
	titulo.TextSize = 19
	titulo.Parent = caja
	led(titulo, 15)

	local barra = Instance.new("Frame")
	barra.Size = UDim2.new(1, -32, 0, 8)
	barra.Position = UDim2.fromOffset(16, 58)
	barra.BackgroundColor3 = C.Panel
	barra.BorderSizePixel = 0
	barra.Parent = caja
	esquina(barra, 4)

	local relleno = Instance.new("Frame")
	relleno.Size = UDim2.fromScale(0, 1)
	relleno.BackgroundColor3 = C.Cian
	relleno.BorderSizePixel = 0
	relleno.Parent = barra
	esquina(relleno, 4)

	local estado = Instance.new("TextLabel")
	estado.Size = UDim2.new(1, -20, 0, 44)
	estado.Position = UDim2.fromOffset(10, 74)
	estado.BackgroundTransparency = 1
	estado.Text = "Iniciando"
	estado.TextColor3 = C.Apagado
	estado.Font = Enum.Font.GothamMedium
	estado.TextSize = 11
	estado.TextWrapped = true
	estado.TextYAlignment = Enum.TextYAlignment.Top
	estado.Parent = caja

	local api = {}
	function api.Progreso(texto, avance)
		if estado.Parent then estado.Text = string.format("%s · %.0f%%", texto, avance * 100) end
		if relleno.Parent then animar(relleno, 0.15, { Size = UDim2.fromScale(avance, 1) }) end
	end
	function api.Cerrar()
		if not pantalla.Parent then return end
		local t = animar(caja, 0.25, { BackgroundTransparency = 1 })
		t.Completed:Wait()
		pantalla:Destroy()
	end
	return api
end

function Lib.Crear()
	local pantalla = Instance.new("ScreenGui")
	pantalla.Name = "KAB_Panel"
	pantalla.ResetOnSpawn = false
	pantalla.DisplayOrder = 60
	pantalla.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	pantalla.Parent = PG

	local atenuador = Instance.new("Frame")
	atenuador.Size = UDim2.fromScale(1, 1)
	atenuador.BackgroundColor3 = Color3.new(0, 0, 0)
	atenuador.BackgroundTransparency = 0.45
	atenuador.BorderSizePixel = 0
	atenuador.Visible = false
	atenuador.Active = true
	atenuador.ZIndex = 40
	atenuador.Parent = pantalla

	local marco = Instance.new("Frame")
	marco.Size = UDim2.fromOffset(520, 340)
	marco.AnchorPoint = Vector2.new(0.5, 0.5)
	marco.Position = UDim2.fromScale(0.5, 0.5)
	marco.BackgroundColor3 = C.Fondo
	marco.BorderSizePixel = 0
	marco.ClipsDescendants = true
	marco.Visible = false
	marco.Parent = pantalla
	esquina(marco, 14)
	led(borde(marco, Color3.new(1, 1, 1), 2.4, 0), 0)

	local escala = Instance.new("UIScale")
	escala.Scale = 1
	escala.Parent = marco

	local barra = Instance.new("Frame")
	barra.Size = UDim2.new(1, 0, 0, 44)
	barra.BackgroundColor3 = C.Barra
	barra.BorderSizePixel = 0
	barra.Parent = marco

	local titulo = Instance.new("TextLabel")
	titulo.Size = UDim2.new(1, -150, 1, 0)
	titulo.Position = UDim2.fromOffset(16, 0)
	titulo.BackgroundTransparency = 1
	titulo.Text = "KAB HUB"
	titulo.TextColor3 = Color3.new(1, 1, 1)
	titulo.Font = Enum.Font.GothamBlack
	titulo.TextSize = 17
	titulo.TextXAlignment = Enum.TextXAlignment.Left
	titulo.Parent = barra
	led(titulo, 20)

	local fila = Instance.new("Frame")
	fila.Size = UDim2.fromOffset(112, 30)
	fila.AnchorPoint = Vector2.new(1, 0.5)
	fila.Position = UDim2.new(1, -10, 0.5, 0)
	fila.BackgroundTransparency = 1
	fila.Parent = barra

	local lista = Instance.new("UIListLayout")
	lista.FillDirection = Enum.FillDirection.Horizontal
	lista.HorizontalAlignment = Enum.HorizontalAlignment.Right
	lista.VerticalAlignment = Enum.VerticalAlignment.Center
	lista.Padding = UDim.new(0, 8)
	lista.Parent = fila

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
		b.Parent = fila
		esquina(b, 8)
		borde(b, textoColor, 1, 0.45)
		return b
	end

	local bSoltar = botonBarra("v", Color3.fromRGB(30, 70, 50), C.Verde)
	local bMin = botonBarra("-", C.Panel, C.Texto)
	bMin.TextSize = 20
	local bCerrar = botonBarra("X", C.Rojo, Color3.fromRGB(255, 130, 130))

	local avisoCaja = Instance.new("Frame")
	avisoCaja.Size = UDim2.new(1, -24, 0, 28)
	avisoCaja.AnchorPoint = Vector2.new(0.5, 1)
	avisoCaja.Position = UDim2.new(0.5, 0, 1, -8)
	avisoCaja.BackgroundColor3 = Color3.fromRGB(32, 22, 12)
	avisoCaja.BorderSizePixel = 0
	avisoCaja.Visible = false
	avisoCaja.ZIndex = 30
	avisoCaja.Parent = marco
	esquina(avisoCaja, 8)
	borde(avisoCaja, C.Oro, 1.2, 0.1)

	local avisoTexto = Instance.new("TextLabel")
	avisoTexto.Size = UDim2.fromScale(1, 1)
	avisoTexto.BackgroundTransparency = 1
	avisoTexto.Text = ""
	avisoTexto.TextColor3 = C.Oro
	avisoTexto.Font = Enum.Font.GothamBold
	avisoTexto.TextSize = 12
	avisoTexto.ZIndex = 31
	avisoTexto.Parent = avisoCaja

	local ultimoAviso = 0
	rastrear(Run.Heartbeat:Connect(function()
		if avisoCaja.Visible and os.clock() - ultimoAviso > 2.5 then
			avisoCaja.Visible = false
		end
	end))

	local burbuja = Instance.new("TextButton")
	burbuja.Size = UDim2.fromOffset(54, 54)
	burbuja.AnchorPoint = Vector2.new(0.5, 0.5)
	burbuja.Position = UDim2.new(0.08, 0, 0.22, 0)
	burbuja.BackgroundColor3 = C.Fondo
	burbuja.Text = "HUB"
	burbuja.TextColor3 = Color3.new(1, 1, 1)
	burbuja.Font = Enum.Font.GothamBlack
	burbuja.TextSize = 13
	burbuja.AutoButtonColor = false
	burbuja.Visible = false
	burbuja.ZIndex = 45
	burbuja.Parent = pantalla
	esquina(burbuja, 27)
	led(borde(burbuja, Color3.new(1, 1, 1), 2.4, 0), 90)

	local lateral = Instance.new("ScrollingFrame")
	lateral.Size = UDim2.new(0, 136, 1, -60)
	lateral.Position = UDim2.fromOffset(10, 50)
	lateral.BackgroundColor3 = C.Barra
	lateral.BackgroundTransparency = 0.3
	lateral.BorderSizePixel = 0
	lateral.ScrollBarThickness = 2
	lateral.AutomaticCanvasSize = Enum.AutomaticSize.Y
	lateral.Parent = marco
	esquina(lateral, 10)
	borde(lateral, C.Borde, 1, 0.6)

	local relleno = Instance.new("UIPadding")
	relleno.PaddingTop = UDim.new(0, 8)
	relleno.PaddingBottom = UDim.new(0, 8)
	relleno.PaddingLeft = UDim.new(0, 8)
	relleno.PaddingRight = UDim.new(0, 8)
	relleno.Parent = lateral

	local listaTabs = Instance.new("UIListLayout")
	listaTabs.Padding = UDim.new(0, 7)
	listaTabs.SortOrder = Enum.SortOrder.LayoutOrder
	listaTabs.Parent = lateral

	local contenedor = Instance.new("Frame")
	contenedor.Size = UDim2.new(1, -164, 1, -60)
	contenedor.Position = UDim2.fromOffset(154, 50)
	contenedor.BackgroundColor3 = C.Panel
	contenedor.BackgroundTransparency = 0.35
	contenedor.BorderSizePixel = 0
	contenedor.ClipsDescendants = true
	contenedor.Parent = marco
	esquina(contenedor, 10)
	borde(contenedor, C.Borde, 1, 0.6)

	local Ventana = {}
	local Pestanas = {}
	local orden = 0

	function Ventana.Seleccionar(nombre)
		for clave, datos in pairs(Pestanas) do
			local activa = clave == nombre
			datos.Pagina.Visible = activa
			animar(datos.Boton, 0.15, {
				BackgroundColor3 = activa and Color3.fromRGB(28, 42, 76) or Color3.fromRGB(16, 22, 38),
			})
			datos.Borde.Transparency = activa and 0.1 or 0.8
			datos.Etiqueta.TextColor3 = activa and C.Texto or C.Apagado
		end
	end

	function Ventana.Pestana(nombre)
		orden += 1
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, 0, 0, 36)
		b.BackgroundColor3 = Color3.fromRGB(16, 22, 38)
		b.BackgroundTransparency = 0.35
		b.Text = ""
		b.AutoButtonColor = false
		b.LayoutOrder = orden
		b.Parent = lateral
		esquina(b, 8)
		local linea = borde(b, C.Cian, 1.2, 0.8)

		local e = Instance.new("TextLabel")
		e.Size = UDim2.new(1, -16, 1, 0)
		e.Position = UDim2.fromOffset(10, 0)
		e.BackgroundTransparency = 1
		e.Text = nombre
		e.TextColor3 = C.Apagado
		e.Font = Enum.Font.GothamBold
		e.TextSize = 13
		e.TextXAlignment = Enum.TextXAlignment.Left
		e.Parent = b

		local p = Instance.new("ScrollingFrame")
		p.Size = UDim2.fromScale(1, 1)
		p.BackgroundTransparency = 1
		p.BorderSizePixel = 0
		p.ScrollBarThickness = 4
		p.ScrollBarImageColor3 = C.Cian
		p.AutomaticCanvasSize = Enum.AutomaticSize.Y
		p.Visible = false
		p.Parent = contenedor

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 10)
		pad.PaddingBottom = UDim.new(0, 36)
		pad.PaddingLeft = UDim.new(0, 10)
		pad.PaddingRight = UDim.new(0, 10)
		pad.Parent = p

		local l = Instance.new("UIListLayout")
		l.Padding = UDim.new(0, 8)
		l.SortOrder = Enum.SortOrder.LayoutOrder
		l.Parent = p

		Pestanas[nombre] = { Boton = b, Borde = linea, Etiqueta = e, Pagina = p }
		rastrear(b.MouseButton1Click:Connect(function() Ventana.Seleccionar(nombre) end))
		return p
	end

	function Ventana.Encabezado(padre, texto)
		orden += 1
		local e = Instance.new("TextLabel")
		e.Size = UDim2.new(1, 0, 0, 18)
		e.BackgroundTransparency = 1
		e.Text = texto
		e.TextColor3 = C.Oro
		e.Font = Enum.Font.GothamBlack
		e.TextSize = 11
		e.TextXAlignment = Enum.TextXAlignment.Left
		e.LayoutOrder = orden
		e.Parent = padre
		return e
	end

	function Ventana.Tarjeta(padre, alto)
		orden += 1
		local t = Instance.new("Frame")
		t.Size = UDim2.new(1, 0, 0, alto)
		t.BackgroundColor3 = C.Tarjeta
		t.BackgroundTransparency = 0.2
		t.BorderSizePixel = 0
		t.LayoutOrder = orden
		t.Parent = padre
		esquina(t, 10)
		local linea = borde(t, C.Borde, 1.1, 0.55)
		return t, linea
	end

	function Ventana.Interruptor(padre, titulo, descripcion, alCambiar)
		local tarjeta, linea = Ventana.Tarjeta(padre, 62)

		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -78, 0, 20)
		t.Position = UDim2.fromOffset(12, 9)
		t.BackgroundTransparency = 1
		t.Text = titulo
		t.TextColor3 = C.Texto
		t.Font = Enum.Font.GothamBold
		t.TextSize = 13
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.Parent = tarjeta

		local d = Instance.new("TextLabel")
		d.Size = UDim2.new(1, -78, 0, 24)
		d.Position = UDim2.fromOffset(12, 30)
		d.BackgroundTransparency = 1
		d.Text = descripcion
		d.TextColor3 = C.Apagado
		d.Font = Enum.Font.Gotham
		d.TextSize = 11
		d.TextWrapped = true
		d.TextXAlignment = Enum.TextXAlignment.Left
		d.Parent = tarjeta

		local palanca = Instance.new("TextButton")
		palanca.Size = UDim2.fromOffset(48, 24)
		palanca.AnchorPoint = Vector2.new(1, 0.5)
		palanca.Position = UDim2.new(1, -12, 0.5, 0)
		palanca.BackgroundColor3 = Color3.fromRGB(45, 55, 76)
		palanca.Text = ""
		palanca.AutoButtonColor = false
		palanca.Parent = tarjeta
		esquina(palanca, 12)

		local perilla = Instance.new("Frame")
		perilla.Size = UDim2.fromOffset(18, 18)
		perilla.AnchorPoint = Vector2.new(0, 0.5)
		perilla.Position = UDim2.new(0, 3, 0.5, 0)
		perilla.BackgroundColor3 = C.Texto
		perilla.BorderSizePixel = 0
		perilla.Parent = palanca
		esquina(perilla, 9)

		local encendido = false
		local control = {}

		function control.Leer() return encendido end

		function control.Poner(valor, silencioso)
			encendido = valor and true or false
			animar(palanca, 0.16, {
				BackgroundColor3 = encendido and C.Verde or Color3.fromRGB(45, 55, 76),
			})
			animar(perilla, 0.16, {
				Position = encendido and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			})
			linea.Color = encendido and C.Verde or C.Borde
			linea.Transparency = encendido and 0.15 or 0.55
			if not silencioso and alCambiar then
				local ok, err = pcall(alCambiar, encendido)
				if not ok then warn("[KAB] interruptor: " .. tostring(err)) end
			end
		end

		rastrear(palanca.MouseButton1Click:Connect(function() control.Poner(not encendido) end))
		return control
	end

	function Ventana.Desplegable(padre, marcador, altoAbierto)
		orden += 1
		local caja = Instance.new("Frame")
		caja.Size = UDim2.new(1, 0, 0, 38)
		caja.BackgroundColor3 = C.Tarjeta
		caja.BorderSizePixel = 0
		caja.ClipsDescendants = true
		caja.LayoutOrder = orden
		caja.Parent = padre
		esquina(caja, 9)
		borde(caja, C.Cian, 1.1, 0.55)

		local cabecera = Instance.new("TextButton")
		cabecera.Size = UDim2.new(1, 0, 0, 38)
		cabecera.BackgroundTransparency = 1
		cabecera.Text = ""
		cabecera.Parent = caja

		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -40, 1, 0)
		t.Position = UDim2.fromOffset(12, 0)
		t.BackgroundTransparency = 1
		t.Text = marcador
		t.TextColor3 = C.Texto
		t.Font = Enum.Font.GothamBold
		t.TextSize = 12
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.Parent = cabecera

		local flecha = Instance.new("TextLabel")
		flecha.Size = UDim2.fromOffset(26, 38)
		flecha.Position = UDim2.new(1, -30, 0, 0)
		flecha.BackgroundTransparency = 1
		flecha.Text = "v"
		flecha.TextColor3 = C.Oro
		flecha.Font = Enum.Font.GothamBold
		flecha.TextSize = 12
		flecha.Parent = cabecera

		local listaOpc = Instance.new("ScrollingFrame")
		listaOpc.Size = UDim2.new(1, -12, 0, altoAbierto - 46)
		listaOpc.Position = UDim2.fromOffset(6, 40)
		listaOpc.BackgroundTransparency = 1
		listaOpc.BorderSizePixel = 0
		listaOpc.ScrollBarThickness = 3
		listaOpc.AutomaticCanvasSize = Enum.AutomaticSize.Y
		listaOpc.Parent = caja

		local l = Instance.new("UIListLayout")
		l.Padding = UDim.new(0, 4)
		l.Parent = listaOpc

		local abierto = false
		local api = {}

		function api.PonerAbierto(valor)
			abierto = valor and true or false
			flecha.Text = abierto and "^" or "v"
			animar(caja, 0.18, { Size = UDim2.new(1, 0, 0, abierto and altoAbierto or 38) })
		end

		function api.PonerTexto(texto)
			t.Text = texto
		end

		function api.PonerOpciones(opciones)
			for _, h in ipairs(listaOpc:GetChildren()) do
				if h:IsA("TextButton") or h:IsA("TextLabel") then h:Destroy() end
			end
			if #opciones == 0 then
				local v = Instance.new("TextLabel")
				v.Size = UDim2.new(1, -6, 0, 26)
				v.BackgroundTransparency = 1
				v.Text = "Nada detectado"
				v.TextColor3 = C.Apagado
				v.Font = Enum.Font.Gotham
				v.TextSize = 12
				v.TextXAlignment = Enum.TextXAlignment.Left
				v.Parent = listaOpc
				return
			end
			for _, item in ipairs(opciones) do
				local o = Instance.new("TextButton")
				o.Size = UDim2.new(1, -6, 0, 28)
				o.BackgroundColor3 = Color3.fromRGB(22, 30, 52)
				o.Text = "  " .. item.Texto
				o.TextColor3 = C.Texto
				o.Font = Enum.Font.GothamMedium
				o.TextSize = 12
				o.TextXAlignment = Enum.TextXAlignment.Left
				o.Parent = listaOpc
				esquina(o, 6)
				rastrear(o.MouseButton1Click:Connect(function()
					api.PonerTexto(item.Texto)
					api.PonerAbierto(false)
					if item.AlElegir then pcall(item.AlElegir) end
				end))
			end
		end

		rastrear(cabecera.MouseButton1Click:Connect(function() api.PonerAbierto(not abierto) end))
		return api
	end

	function Ventana.Segmentado(padre, titulo, opciones, alElegir)
		local tarjeta = Ventana.Tarjeta(padre, 80)

		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -24, 0, 22)
		t.Position = UDim2.fromOffset(12, 8)
		t.BackgroundTransparency = 1
		t.Text = titulo
		t.TextColor3 = C.Texto
		t.Font = Enum.Font.GothamBold
		t.TextSize = 12
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.Parent = tarjeta

		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, -24, 0, 34)
		f.Position = UDim2.fromOffset(12, 36)
		f.BackgroundTransparency = 1
		f.Parent = tarjeta

		local l = Instance.new("UIListLayout")
		l.FillDirection = Enum.FillDirection.Horizontal
		l.HorizontalAlignment = Enum.HorizontalAlignment.Center
		l.Padding = UDim.new(0, 8)
		l.Parent = f

		local botones, api = {}, {}
		function api.Aplicar(clave)
			for k, datos in pairs(botones) do
				local activo = k == clave
				animar(datos.Boton, 0.15, {
					BackgroundColor3 = activo and Color3.fromRGB(32, 62, 110) or Color3.fromRGB(22, 28, 46),
				})
				datos.Borde.Transparency = activo and 0.05 or 0.65
			end
			if alElegir then pcall(alElegir, clave) end
		end

		for _, opcion in ipairs(opciones) do
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(0.333, -6, 1, 0)
			b.BackgroundColor3 = Color3.fromRGB(22, 28, 46)
			b.Text = opcion.Texto
			b.TextColor3 = C.Apagado
			b.Font = Enum.Font.GothamBold
			b.TextSize = 12
			b.Parent = f
			esquina(b, 8)
			botones[opcion.Clave] = { Boton = b, Borde = borde(b, C.Borde, 1.2, 0.65) }
			rastrear(b.MouseButton1Click:Connect(function() api.Aplicar(opcion.Clave) end))
		end
		return api
	end

	function Ventana.Etiqueta(padre, texto, alto)
		orden += 1
		local e = Instance.new("TextLabel")
		e.Size = UDim2.new(1, 0, 0, alto or 28)
		e.BackgroundColor3 = C.Barra
		e.BackgroundTransparency = 0.25
		e.BorderSizePixel = 0
		e.Text = texto
		e.TextColor3 = C.Apagado
		e.Font = Enum.Font.Code
		e.TextSize = 10
		e.TextWrapped = true
		e.TextXAlignment = Enum.TextXAlignment.Left
		e.TextYAlignment = Enum.TextYAlignment.Top
		e.LayoutOrder = orden
		e.Parent = padre
		esquina(e, 6)
		return e
	end

	function Ventana.Aviso(texto)
		if texto == nil then
			avisoCaja.Visible = false
			return
		end
		avisoTexto.Text = tostring(texto)
		avisoCaja.Visible = true
		ultimoAviso = os.clock()
	end

	function Ventana.Minimizar()
		marco.Visible = false
		burbuja.Visible = true
	end

	function Ventana.Restaurar()
		burbuja.Visible = false
		marco.Visible = true
	end

	function Ventana.Mostrar()
		marco.Visible = true
	end

	function Ventana.Escala(valor)
		animar(escala, 0.2, { Scale = valor })
	end

	function Ventana.Atenuador(visible)
		atenuador.Visible = visible
	end

	function Ventana.Confirmacion(alCerrar)
		local caja = Instance.new("Frame")
		caja.Size = UDim2.fromOffset(315, 145)
		caja.AnchorPoint = Vector2.new(0.5, 0.5)
		caja.Position = UDim2.fromScale(0.5, 0.5)
		caja.BackgroundColor3 = Color3.fromRGB(15, 20, 34)
		caja.BorderSizePixel = 0
		caja.ZIndex = 41
		caja.Parent = atenuador
		esquina(caja, 12)
		led(borde(caja, Color3.new(1, 1, 1), 1.8, 0.1), 45)

		local m = Instance.new("TextLabel")
		m.Size = UDim2.new(1, -28, 0, 56)
		m.Position = UDim2.fromOffset(14, 16)
		m.BackgroundTransparency = 1
		m.Text = "¿Cerrar KAB HUB?"
		m.TextColor3 = C.Texto
		m.Font = Enum.Font.GothamSemibold
		m.TextSize = 15
		m.TextWrapped = true
		m.ZIndex = 42
		m.Parent = caja

		local si = Instance.new("TextButton")
		si.Size = UDim2.new(0.5, -20, 0, 38)
		si.Position = UDim2.new(0, 14, 1, -52)
		si.BackgroundColor3 = C.Rojo
		si.Text = "Cerrar"
		si.TextColor3 = C.Texto
		si.Font = Enum.Font.GothamBold
		si.TextSize = 14
		si.ZIndex = 42
		si.Parent = caja
		esquina(si, 8)

		local no = Instance.new("TextButton")
		no.Size = UDim2.new(0.5, -20, 0, 38)
		no.Position = UDim2.new(0.5, 6, 1, -52)
		no.BackgroundColor3 = Color3.fromRGB(45, 55, 78)
		no.Text = "Cancelar"
		no.TextColor3 = C.Texto
		no.Font = Enum.Font.GothamBold
		no.TextSize = 14
		no.ZIndex = 42
		no.Parent = caja
		esquina(no, 8)

		rastrear(no.MouseButton1Click:Connect(function() Ventana.Atenuador(false) end))
		rastrear(si.MouseButton1Click:Connect(alCerrar))
		return caja
	end

	rastrear(bMin.MouseButton1Click:Connect(Ventana.Minimizar))
	rastrear(burbuja.MouseButton1Click:Connect(Ventana.Restaurar))

	arrastrar(barra, marco, nil)
	arrastrar(burbuja, burbuja, Ventana.Restaurar)

	Ventana.BotonSoltar = bSoltar
	Ventana.BotonCerrar = bCerrar
	Ventana.Pantalla = pantalla
	Ventana.Marco = marco

	function Ventana.Destruir()
		for _, c in ipairs(Conexiones) do
			if typeof(c) == "RBXScriptConnection" and c.Connected then c:Disconnect() end
		end
		table.clear(Conexiones)
		table.clear(LED)
		if pantalla.Parent then pantalla:Destroy() end
	end

	return Ventana
end

return Lib
