local M = {}
local N
local elegida

function M.Montar(pagina, nucleo)
	N = nucleo
	pagina.Encabezado(pagina, "ISLAS")
	local lista = pagina.Desplegable(pagina, "Elegir destino", 170)
	local opciones = {}
	for _, isla in ipairs(N.Escaneo.islas) do
		table.insert(opciones, {
			Texto = isla.Nombre,
			AlElegir = function() elegida = isla end,
		})
	end
	lista.PonerOpciones(opciones)
	if #opciones > 0 then lista.PonerTexto(opciones[1].Texto) end

	pagina.Encabezado(pagina, "TELETRANSPORTE")
	M.Interruptor = pagina.Interruptor(pagina, "Ir a la isla",
		"Vuela al destino, aterriza y bloquea al personaje en el suelo.",
		function(v)
			if not v then
				N.Liberar("viaje")
				return
			end
			if not elegida or not elegida.Objeto.Parent then
				N.Aviso("Elige una isla primero")
				M.Interruptor.Poner(false, true)
				return
			end
			N.Reclamar("viaje")
			N.Despegar()
			M.Destino = N.Util.SueloEn(elegida.Posicion) or elegida.Posicion
			N.Aviso("Calculando ruta")
		end)
end

function M.Tick()
	local _, raiz = N.Util.Char()
	if not raiz or not M.Destino then return end
	local d = (M.Destino - raiz.Position).Magnitude
	if d > 14 then
		N.Volar(M.Destino, N.Util.AlturaPara(d))
		N.Aviso(string.format("Viaje · %.0f m", d))
		return
	end
	N.Bloquear(M.Destino + Vector3.new(0, 3, 0))
	N.Aviso("Llegada")
end

function M.Detener()
	if M.Interruptor then M.Interruptor.Poner(false, true) end
	M.Destino = nil
	N.Vuelo.bloqueado, N.Vuelo.fijo = false, nil
end

return M
