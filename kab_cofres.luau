local M = {}
local N

function M.Montar(pagina, nucleo)
	N = nucleo
	pagina.Encabezado(pagina, "COFRES")
	M.Interruptor = pagina.Interruptor(pagina, "Auto cofres",
		"Vuela al cofre más cercano y lo abre por prompt, clic y toque.",
		function(v)
			if v then
				N.Reclamar("cofres")
				N.Despegar()
				N.Util.EscanearObjetos()
			else
				N.Liberar("cofres")
			end
		end)
end

function M.Tick(ahora)
	local _, raiz = N.Util.Char()
	if not raiz then return end
	if not N.VueloActivo() then N.Despegar() end
	if ahora < (M.Espera or 0) then return end

	if M.Objetivo and (not M.Objetivo.Objeto.Parent or M.Saqueado) then M.Objetivo = nil end
	if not M.Objetivo then
		M.Saqueado = false
		M.Objetivo = N.Util.MasCercano(N.Escaneo.cofres, raiz.Position,
			function(c) return c.Posicion end,
			function(c) return c.Objeto.Parent ~= nil end)
	end
	local cofre = M.Objetivo
	if not cofre then
		N.Patrullar(raiz)
		return
	end
	local d = (cofre.Posicion - raiz.Position).Magnitude
	N.IrA(cofre.Posicion + Vector3.new(0, 3, 0))
	N.Aviso(string.format("Cofre · %.0f m", d))
	if d < N.Config.AlcanceCofre then
		M.Saqueado = true
		N.Util.Prompt(cofre.Prompt)
		N.Util.Clic(cofre.Detector)
		N.Util.Tocar(cofre.Parte)
		M.Espera = ahora + 0.5
	end
end

function M.Detener()
	if M.Interruptor then M.Interruptor.Poner(false, true) end
	M.Objetivo = nil
end

return M
