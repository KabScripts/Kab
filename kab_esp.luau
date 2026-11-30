local M = {}
local N
local carpeta, etiquetas = nil, {}

local function crearEtiqueta(texto, pos)
	local ancla = Instance.new("Part")
	ancla.Anchored, ancla.CanCollide, ancla.CanQuery, ancla.CanTouch = true, false, false, false
	ancla.Transparency, ancla.Size = 1, Vector3.new(1, 1, 1)

	local globo = Instance.new("BillboardGui")
	globo.Size = UDim2.fromOffset(180, 30)
	globo.AlwaysOnTop, globo.MaxDistance = true, 100000
	globo.Adornee = ancla
	globo.Parent = ancla

	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold
	t.TextSize = 12
	t.TextColor3 = Color3.fromRGB(0, 230, 255)
	t.TextStrokeTransparency = 0.4
	t.Text = texto
	t.Parent = globo

	ancla.CFrame = CFrame.new(pos)
	ancla.Parent = carpeta
	return ancla, t
end

local function limpiar()
	for _, e in pairs(etiquetas) do
		if e.Ancla.Parent then e.Ancla:Destroy() end
	end
	table.clear(etiquetas)
	if carpeta and carpeta.Parent then carpeta:Destroy() end
	carpeta = nil
end

function M.Montar(pagina, nucleo)
	N = nucleo
	pagina.Encabezado(pagina, "FRUTAS")
	M.Interruptor = pagina.Interruptor(pagina, "ESP de frutas",
		"Marca solo frutas tiradas en el mapa, con nombre y distancia.",
		function(v)
			N.Estado.EspFrutas = v
			if v then
				N.Util.EscanearObjetos()
			else
				limpiar()
			end
		end)
end

function M.Tick()
	if not N.Estado.EspFrutas then return end
	local _, raiz = N.Util.Char()
	if not raiz then return end
	if not carpeta or not carpeta.Parent then
		carpeta = Instance.new("Folder")
		carpeta.Name = "KAB_ESP_Frutas"
		carpeta.Parent = workspace
	end
	local vivos = {}
	for _, f in ipairs(N.Escaneo.frutas) do
		if f.Objeto.Parent then
			vivos[f.Objeto] = true
			local e = etiquetas[f.Objeto]
			if not e then
				local ancla, texto = crearEtiqueta("", f.Posicion)
				e = { Ancla = ancla, Texto = texto }
				etiquetas[f.Objeto] = e
			end
			local p = f.Parte.Position
			e.Ancla.CFrame = CFrame.new(p)
			e.Texto.Text = string.format("%s · %.0f m", f.Nombre, (p - raiz.Position).Magnitude)
		end
	end
	for objeto, e in pairs(etiquetas) do
		if not vivos[objeto] then
			e.Ancla:Destroy()
			etiquetas[objeto] = nil
		end
	end
end

function M.Detener()
	if M.Interruptor then M.Interruptor.Poner(false, true) end
	N.Estado.EspFrutas = false
	limpiar()
end

return M
