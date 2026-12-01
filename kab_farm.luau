local M = {}
local N

local function nivelDeMob(nombre)
	if not nombre then return nil end
	local buscado = N.Util.Normalizar(nombre)
	for _, e in ipairs(N.Escaneo.enemigos) do
		if e.Nivel and N.Util.Normalizar(e.Nombre) == buscado then return e.Nivel end
	end
	return nil
end

local function nivelMision(m)
	if not m then return nil end
	if m.Nivel and m.Nivel > 0 then return m.Nivel end
	return nivelDeMob(m.Mob)
end

local function elegirMision()
	local mio = N.Util.NivelJugador() or 1
	local mejor, dif = nil, math.huge
	for _, m in ipairs(N.Escaneo.misiones) do
		local niv = nivelMision(m) or mio
		local d = math.abs(niv - mio)
		if niv <= mio + N.Config.MargenMision and d < dif then
			mejor, dif = m, d
		end
	end
	if mejor then return mejor end
	dif = math.huge
	for _, m in ipairs(N.Escaneo.misiones) do
		local niv = nivelMision(m) or mio
		if niv > mio then
			local d = niv - mio
			if d < dif then
				mejor, dif = m, d
			end
		end
	end
	if mejor then return mejor end
	dif = math.huge
	for _, m in ipairs(N.Escaneo.misiones) do
		local niv = nivelMision(m) or mio
		local d = math.abs(niv - mio)
		if d < dif then
			mejor, dif = m, d
		end
	end
	return mejor
end

local function elegirEnemigo(pos)
	local mio = N.Util.NivelJugador() or 1
	local mob = M.Mob and N.Util.Normalizar(M.Mob) or nil

	local function puntuar(e)
		local nivel = e.Nivel or mio
		local d = math.abs(nivel - mio)
		local ok = mob and N.Util.Normalizar(e.Nombre):find(mob, 1, true)
		local p = (e.Raiz.Position - pos).Magnitude + d * 25
		if nivel < mio then p += 40 end
		if ok then p -= 150 end
		return p, d, ok
	end

	local mejor, mejorP = nil, nil
	for _, e in ipairs(N.Escaneo.enemigos) do
		if N.Util.Vivo(e) then
			local p, d, ok = puntuar(e)
			if d <= N.Config.Tolerancia or ok then
				if not mejorP or p < mejorP then
					mejor, mejorP = e, p
				end
			end
		end
	end
	if mejor then return mejor end
	for _, e in ipairs(N.Escaneo.enemigos) do
		if N.Util.Vivo(e) then
			local p = puntuar(e)
			if not mejorP or p < mejorP then
				mejor, mejorP = e, p
			end
		end
	end
	return mejor
end

local function misionDe(nombre)
	if not nombre then return nil end
	local buscado = N.Util.Normalizar(nombre)
	for _, m in ipairs(N.Escaneo.misiones) do
		if N.Util.Normalizar(m.Mob):find(buscado, 1, true) then return m end
	end
	return nil
end

local function estado()
	return M.Estado or ""
end

local function tickMision(ahora, enemigo)
	local e = estado()
	if e == "Ready" or e == "Reward" then
		if ahora >= M.Espera then
			M.Espera = ahora + 2
			N.Util.Invocar("Reward")
			N.Aviso("Cobrando misión")
		end
		return true
	end
	if not enemigo or ahora < M.Espera then return false end
	if enemigo.Nombre == M.Mob and ahora < (M.UltimoInicio or 0) + 12 then return false end
	M.Mob, M.UltimoInicio = enemigo.Nombre, ahora
	M.Espera = ahora + 3
	N.Util.Invocar("StartQuest", enemigo.Nombre, enemigo.Nivel or N.Util.NivelJugador() or 1)
	N.Aviso("Misión: " .. enemigo.Nombre)
	return false
end

function M.Montar(pagina, nucleo)
	N = nucleo

	local gui = Instance.new("ScreenGui")
	gui.Name = "KAB_Dep"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 80
	pcall(function() gui.Parent = game:GetService("CoreGui") end)
	if not gui.Parent then
		gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	end
	M.Panel = Instance.new("TextLabel")
	M.Panel.Size = UDim2.fromOffset(320, 44)
	M.Panel.Position = UDim2.fromOffset(8, 8)
	M.Panel.BackgroundColor3 = Color3.new(0, 0, 0)
	M.Panel.BackgroundTransparency = 0.35
	M.Panel.TextColor3 = Color3.fromRGB(0, 230, 255)
	M.Panel.Font = Enum.Font.Code
	M.Panel.TextSize = 11
	M.Panel.TextXAlignment = Enum.TextXAlignment.Left
	M.Panel.TextYAlignment = Enum.TextYAlignment.Top
	M.Panel.TextWrapped = true
	M.Panel.ZIndex = 70
	M.Panel.Text = "esperando..."
	M.Panel.Parent = gui

	pagina.Encabezado(pagina, "ARMA")
	local armas = pagina.Desplegable(pagina, "Elegir arma", 160)
	local lista = {}
	for _, a in ipairs(N.Util.Armas()) do
		local tipo = N.Util.Clasificar(a)
		if tipo then
			table.insert(lista, {
				Texto = a.Name,
				AlElegir = function()
					N.Estado.Arma, N.Estado.Herramienta = tipo, a.Name
					N.Util.AsegurarArma(true)
				end,
			})
		end
	end
	armas.PonerOpciones(lista)
	if #lista > 0 then armas.PonerTexto(lista[1].Texto) end

	pagina.Encabezado(pagina, "FARMEO")
	M.Interruptor = pagina.Interruptor(pagina, "Farmeo por nivel",
		"Toma misiones de tu nivel y mata esos mobs. Si no hay de tu nivel, sube a los de nivel superior.",
		function(v)
			if v and not N.Estado.Arma then
				N.Aviso("Elige un arma primero")
				M.Interruptor.Poner(false, true)
				return
			end
			if v then
				N.Reclamar("farm")
                N.Haki()
				N.Resaltar(true)
				N.Despegar()
				N.Util.AsegurarArma(true)
				N.Util.EscanearEnemigos()
				N.Util.EscanearMisiones()
				N.Aviso("Farmeo activado")
			else
				N.Liberar("farm")
                N.Resaltar(false)
			end
		end)
end
function M.Tick(ahora)
	local _, raiz = N.Util.Char()
	if not raiz then return end
	if not M.Refrescando then
		M.Refrescando = true
		task.spawn(function()
			while true do
				local ok, res = pcall(function() return N.Util.Invocar("CheckQuest") end)
				M.Estado = (ok and type(res) == "string") and res or ""
				task.wait(1)
			end
		end)
	end
	if not N.VueloActivo() then N.Despegar() end
	local spawn = N.Util.MejorSpawn()
	if not spawn then
		N.Patrullar(raiz)
		return
	end
	local punto = spawn.Pos
	M.Mob = spawn.Nombre
	local dSpawn = Vector3.new(punto.X - raiz.Position.X, 0, punto.Z - raiz.Position.Z).Magnitude
	local enemigo = nil
	if dSpawn <= 70 then enemigo = elegirEnemigo(raiz.Position) end
	M.Objetivo = enemigo
	if M.Panel and M.Panel.Parent then
		local txt = "enem=" .. #N.Escaneo.enemigos .. " q=" .. tostring(M.Estado)
		txt = txt .. string.format(" | %s Lv%d d=%.0f", spawn.Nombre, spawn.Nivel, dSpawn)
		if enemigo then
			local p = enemigo.Raiz.Position
			local dx = Vector3.new(p.X - raiz.Position.X, 0, p.Z - raiz.Position.Z).Magnitude
			txt = txt .. string.format(" mob=%.0f dy=%.0f", dx, math.abs(p.Y - raiz.Position.Y))
		end
		M.Panel.Text = txt
	end
	if dSpawn > 70 then
		N.IrA(punto + Vector3.new(0, N.Util.AlturaPara(dSpawn), 0))
		N.Aviso(string.format("%s [Lv %d] · %.0f m", spawn.Nombre, spawn.Nivel, dSpawn))
		return
	end
	if enemigo then
		if tickMision(ahora, enemigo) then return end
		N.Combate(enemigo, "Farmeo")
		return
	end
	N.IrA(punto + Vector3.new(0, 10, 0))
	tickMision(ahora, { Nombre = spawn.Nombre, Nivel = spawn.Nivel })
end

function M.Detener()
	if M.Interruptor then M.Interruptor.Poner(false, true) end
end

return M
