--// KAB v2 · capa sobre el hub
if getgenv().KAB_Capa and (tick() - getgenv().KAB_Capa) < 4 then return end
getgenv().KAB_Capa = tick()

local P = game:GetService("Players")
local Jugador = P.LocalPlayer

local CONTENEDORES = {}
local function addC(c)
	if c and not table.find(CONTENEDORES, c) then table.insert(CONTENEDORES, c) end
end
addC(Jugador:FindFirstChild("PlayerGui"))
pcall(function() addC(game:GetService("CoreGui")) end)
pcall(function() if gethui then addC(gethui()) end end)

for _, c in ipairs(CONTENEDORES) do
	print("[KAB] contenedor disponible:", c:GetFullName())
end

local antes = {}
for _, c in ipairs(CONTENEDORES) do
	for _, g in ipairs(c:GetChildren()) do antes[g] = true end
end

local RENOMBRES = {
	["Redz Hub"] = "KAB HUB",
	["RedzHub"] = "KAB HUB",
	["Redz"] = "KAB",
	["REDZ"] = "KAB",
}

local NOMBRES = { "Farmeo", "Jefes", "Frutas", "Viaje", "Ajustes" }
local CONSERVAR = 5

local OCULTAR = {
	"sea event", "race", "haki", "mastery", "elite", "dungeon",
	"bring", "kill aura", "server hop", "spawn fruit", "sniper",
	"max level", "bone", "fragment", "material", "cake prince",
	"dough king", "prehistoric", "volcano", "trade", "inventory",
	"chest", "esp",
}

local function renombrar(d)
	if not (d:IsA("TextLabel") or d:IsA("TextButton")) or d.Text == "" then return end
	local original = d.Text
	for de, a in pairs(RENOMBRES) do
		if original:find(de, 1, true) then
			d.Text = original:gsub(de, a)
			return
		end
	end
end

local function buscarBarra(gui)
	local mejor, mejorN = nil, 0
	for _, d in ipairs(gui:GetDescendants()) do
		if d:IsA("ScrollingFrame") then
			local n = 0
			for _, h in ipairs(d:GetChildren()) do
				if h:IsA("TextButton") then n += 1 end
			end
			if n > mejorN then mejor, mejorN = d, n end
		end
	end
	return mejor, mejorN
end

local function ordenar(contenedor)
	local lista = {}
	for _, h in ipairs(contenedor:GetChildren()) do table.insert(lista, h) end
	table.sort(lista, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
	return lista
end

local function buscarPaginas(gui, barra, n)
	for _, d in ipairs(gui:GetDescendants()) do
		if d ~= barra and (d:IsA("Frame") or d:IsA("ScrollingFrame"))
			and d:FindFirstChildOfClass("UIListLayout") then
			local cuenta = 0
			for _, h in ipairs(d:GetChildren()) do
				if h:IsA("GuiObject") then cuenta += 1 end
			end
			if cuenta == n then return ordenar(d) end
		end
	end
	return {}
end

local function ocultarFila(etiqueta)
	local nodo = etiqueta
	for _ = 1, 5 do
		local padre = nodo.Parent
		if not padre then break end
		if padre:IsA("ScrollingFrame") then
			nodo.Visible = false
			return
		end
		nodo = padre
	end
	etiqueta.Visible = false
end

local function pulsar(boton)
	if firesignal then
		pcall(firesignal, boton.MouseButton1Click)
	else
		pcall(function() boton:Fire("MouseButton1Click") end)
	end
end

local function procesar(gui)
	for _, d in ipairs(gui:GetDescendants()) do renombrar(d) end

	local barra, n = buscarBarra(gui)
	if barra and n >= 3 then
		local botones = ordenar(barra)
		local paginas = buscarPaginas(gui, barra, n)
		print(string.format("[KAB] pestañas detectadas: %d · páginas emparejadas: %d", n, #paginas))

		for i, b in ipairs(botones) do
			if not b:IsA("TextButton") then continue end
			if i > CONSERVAR then
				b.Visible = false
				if paginas[i] then paginas[i].Visible = false end
			elseif NOMBRES[i] then
				local etiqueta = b:FindFirstChildWhichIsA("TextLabel")
				if etiqueta then etiqueta.Text = NOMBRES[i] else b.Text = NOMBRES[i] end
			end
		end
		if botones[1] and botones[1]:IsA("TextButton") then pulsar(botones[1]) end
	end

	for _, d in ipairs(gui:GetDescendants()) do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then
			local t = d.Text:lower()
			for _, clave in ipairs(OCULTAR) do
				if t:find(clave, 1, true) then
					ocultarFila(d)
					break
				end
			end
		end
	end
end

local function esHub(g)
	if #g:GetDescendants() < 20 then return false end
	for _, d in ipairs(g:GetDescendants()) do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text:lower():find("redz", 1, true) then
			return true
		end
	end
	return false
end

task.spawn(function()
	for _ = 1, 150 do
		task.wait(0.8)
		for _, c in ipairs(CONTENEDORES) do
			for _, g in ipairs(c:GetChildren()) do
				if not antes[g] and g:IsA("ScreenGui") and esHub(g) then
					procesar(g)
				end
			end
		end
	end
end)
loadstring(game:HttpGet("https://raw.githubusercontent.com/newredzv3/Scripts/main/main.luau"))()
