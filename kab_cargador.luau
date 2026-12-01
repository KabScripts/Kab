--// KAB HUB · cargador
if type(getgenv().KAB_Salir) == "function" then pcall(getgenv().KAB_Salir) end
getgenv().KAB_Salir = nil

local marca = getgenv().KAB_Marca
if marca and (tick() - marca) < 4 then return end
getgenv().KAB_Marca = tick()

local Jugadores = game:GetService("Players")
local RAIZ = "https://raw.githubusercontent.com/jancarlosd48-design/Jean-hub/main/"
local SUFIJO = "?v=12"

local function traer(ruta)
	local ok, res = pcall(function() return game:HttpGet(RAIZ .. ruta .. SUFIJO) end)
	if ok and type(res) == "string" and #res > 20 and not res:find("404: Not Found") then
		return res
	end
	return nil
end

local function cargar(ruta, ...)
	local fuente = traer(ruta)
	if not fuente then return nil, "no se pudo bajar " .. ruta end
	local fn, err = loadstring(fuente, "KAB_" .. ruta)
	if not fn then return nil, "sintaxis en " .. ruta .. ": " .. tostring(err) end
	local ok, res = pcall(fn, ...)
	if not ok then return nil, "inicio de " .. ruta .. ": " .. tostring(res) end
	return res
end

local function aviso(texto)
	local m = Instance.new("Message")
	m.Text = "KAB HUB · " .. texto
	m.Parent = workspace
	task.delay(9, function() if m.Parent then m:Destroy() end end)
end

repeat task.wait(0.1) until Jugadores.LocalPlayer
if game.GameId ~= 994732206 then aviso("esto es solo para Blox Fruits") end

local Lib, errLib = cargar("kab_lib.luau")
if not Lib then aviso(errLib) return end

local Nucleo, errNucleo = cargar("kab_nucleo.luau", Lib, traer)
if not Nucleo then aviso(errNucleo) return end

getgenv().KAB_Salir = Nucleo.Salir
Nucleo.Arrancar()
