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
	if os.clock() - M.Actualizado < 1.2 then return M.Estado end
	M.Actualizado = os.clock()
	local res = N.Util.Invocar("CheckQuest")
	M.Estado = (type(res) == "string" and res) or ""
	return M.Estado
end

local function tickMision(ahora, raiz)
	local e = estado()
	if e == "Ready" or e == "Reward" then
		local m = misionDe(M.Mob)
		if not m then return false end
		local d = (m.Posicion - raiz.Position).Magnitude
		N.Volar(m.Posicion, N.Util.AlturaPara(d))
		N.Aviso(string.format("Entregar misión · %.0f m", d))
		if d < N.Config.DistanciaMision then
			N.Util.Prompt(m.Prompt)
			if ahora >= M.Espera then
				M.Espera = ahora + 2
				N.Util.Invocar("Reward")
			end
		end
		return true
	end
	if ahora < M.Espera then return true end
	local m = elegirMision()
	if not m then return false end
	M.Prompt, M.Mob = m.Prompt, m.Mob
	local d = (m.Posicion - raiz.Position).Magnitude
	N.Volar(m.Posicion, N.Util.AlturaPara(d))
	N.Aviso(string.format("Misión %s [Lv %s] · %.0f m", m.Mob, tostring(nivelMision(m) or "?"), d))
	if d < N.Config.DistanciaMision then
		N.Util.Prompt(m.Prompt)
	 N.Util.Invocar("StartQuest", m.Mob, nivelMision(m) or m.Nivel or 1)
		M.Espera = ahora + 2
	end
	return true
end

function M.Montar(pagina, nucleo)
	N = nucleo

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
				N.Despegar()
				N.Util.AsegurarArma(true)
				N.Util.EscanearEnemigos()
				N.Util.EscanearMisiones()
				N.Aviso("Farmeo activado")
			else
				N.Liberar("farm")
			end
		end)
end

function M.Tick(ahora)
	local _, raiz = N.Util.Char()
	if not raiz then return end
	if not N.VueloActivo() then N.Despegar() end
	local enemigo = elegirEnemigo(raiz.Position)
	if enemigo and N.Combate(enemigo, "Farmeo") then return end
	if tickMision(ahora, raiz) then return end
	N.Patrullar(raiz)
end

function M.Detener()
	if M.Interruptor then M.Interruptor.Poner(false, true) end
end

return M
