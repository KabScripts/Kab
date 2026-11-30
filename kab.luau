--// KAB · capa sobre el hub
if getgenv().KAB_Capa and (tick() - getgenv().KAB_Capa) < 4 then return end
getgenv().KAB_Capa = tick()

local P = game:GetService("Players")
local Jugador = P.LocalPlayer
local PG = Jugador:WaitForChild("PlayerGui")

local antes = {}
for _, g in ipairs(PG:GetChildren()) do antes[g] = true end

local RENOMBRES = {
	["Redz Hub"] = "KAB HUB",
	["RedzHub"] = "KAB HUB",
	["Redz"] = "KAB",
	["REDZ"] = "KAB",
}

local OCULTAR = {
	"sea event", "race", "haki", "mastery", "elite", "dungeon",
	"bring", "kill aura", "server hop", "spawn fruit", "sniper",
	"max level", "bone", "fragment", "material", "cake prince",
	"dough king", "prehistoric", "volcano", "trade", "inventory",
	"chest", "esp", "player",
}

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

local function procesar(gui)
	for _, d in ipairs(gui:GetDescendants()) do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then
			local original = d.Text
			for de, a in pairs(RENOMBRES) do
				if original:find(de, 1, true) then
					d.Text = original:gsub(de, a)
					break
				end
			end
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
	return #g:GetDescendants() > 20
end

task.spawn(function()
	for _ = 1, 90 do
		task.wait(1)
		for _, g in ipairs(PG:GetChildren()) do
			if not antes[g] and g:IsA("ScreenGui") and esHub(g) then
				procesar(g)
			end
		end
	end
end)
loadstring(game:HttpGet("https://raw.githubusercontent.com/newredzv3/Scripts/main/main.luau"))()
