--[[
 KAB HUB : Blox Fruits [PARTE 1 de 3]
 Pega la Parte 2 inmediatamente debajo de esta, y la Parte 3 debajo de la 2,
 en el mismo archivo.
 LocalScript para ejecutor. La UI se construye primero y nunca se bloquea;
 los remotos se resuelven después y con timeout.
 Todo en español. Cada módulo se controla por flag.
 Sin acentos en nombres de variables (Luau no los acepta).
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")
local RS = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local LP = Players.LocalPlayer
local PGui = LP:WaitForChild("PlayerGui")

local S = {
    vuelo = false, velocidadVuelo = 120,
    farm = false, margenNivel = 15, autoHaki = false, modoAtaque = "Combate",
    pesca = false, cofres = false, gacha = false, esp = false,
}

-- ============================================================
-- UTILIDADES
-- ============================================================
local Char, Root, Hum
local iniciarVuelo, detenerVuelo   -- se asignan en la Parte 2

local function esperar(padre, nombre, seg)
    local inst = padre:FindFirstChild(nombre)
    local t = 0
    while not inst and t < (seg or 10) do
        task.wait(0.1); t += 0.1
        inst = padre:FindFirstChild(nombre)
    end
    return inst
end

local function enlazarPersonaje(c)
    Char = c
    Root = c:WaitForChild("HumanoidRootPart", 10)
    Hum = c:WaitForChild("Humanoid", 10)
    if S.vuelo and iniciarVuelo then task.defer(iniciarVuelo) end
end
if LP.Character then enlazarPersonaje(LP.Character) end
LP.CharacterAdded:Connect(enlazarPersonaje)

local function esperarRaiz()
    local t = 0
    while (not Root or not Root.Parent) and t < 10 do task.wait(0.1); t += 0.1 end
    return Root
end

local function nivelJugador()
    local d = LP:FindFirstChild("Data")
    local l = d and d:FindFirstChild("Level")
    return l and tonumber(l.Value) or 1
end

local function avisar(txt)
    pcall(function()
        StarterGui:SetCore("SendNotification", {Title = "KAB HUB", Text = txt, Duration = 3})
    end)
end

local function teletransportar(pos, dur)
    local r = esperarRaiz(); if not r then return end
    dur = dur or math.clamp((r.Position - pos).Magnitude / 400, 0.25, 1.5)
    r.Anchored = true
    local tw = TweenService:Create(r, TweenInfo.new(dur, Enum.EasingStyle.Linear),
        {CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))})
    tw:Play(); tw.Completed:Wait()
    r.Anchored = false
end

-- ============================================================
-- DATOS DE MARES
-- ============================================================
local MARES = {
    [2753915549] = { nombre = "Mar 1", islas = {
        {n = "Molino", lvl = 1, p = Vector3.new(1097, 30, 1220)},
        {n = "Jungla", lvl = 15, p = Vector3.new(-1450, 30, -400)},
        {n = "Pueblo Pirata", lvl = 30, p = Vector3.new(-1145, 15, -1800)},
        {n = "Desierto", lvl = 60, p = Vector3.new(900, 15, 4300)},
        {n = "Aldea Helada", lvl = 90, p = Vector3.new(1200, 15, -1400)},
        {n = "Coliseo", lvl = 120, p = Vector3.new(-1400, 15, -3000)},
        {n = "Fuerte Marino", lvl = 150, p = Vector3.new(-2900, 15, 5500)},
        {n = "Isla del Cielo", lvl = 175, p = Vector3.new(-4650, 90, -1000)},
        {n = "Prisión", lvl = 190, p = Vector3.new(4850, 15, 700)},
        {n = "Villa Magma", lvl = 220, p = Vector3.new(-5200, 20, -2900)},
        {n = "Ciudad Sumergida", lvl = 275, p = Vector3.new(60000, 1500, -2000)},
        {n = "Ciudad Fuente", lvl = 625, p = Vector3.new(-5000, 60, 4000)},
    }},
    [4442272183] = { nombre = "Mar 2", islas = {
        {n = "Reino de la Rosa", lvl = 700, p = Vector3.new(-450, 100, 2900)},
        {n = "Zona Verde", lvl = 750, p = Vector3.new(1200, 100, 3000)},
        {n = "Cementerio", lvl = 900, p = Vector3.new(-9500, 100, 5500)},
        {n = "Montaña Nevada", lvl = 1000, p = Vector3.new(3000, 100, -5000)},
        {n = "Calor y Frío", lvl = 1100, p = Vector3.new(-5500, 100, -1600)},
        {n = "Isla Olvidada", lvl = 1250, p = Vector3.new(-3000, 100, -10500)},
        {n = "Barco Maldito", lvl = 1400, p = Vector3.new(900, 100, 32000)},
        {n = "Castillo de Hielo", lvl = 1500, p = Vector3.new(5500, 60, -6500)},
        {n = "Tortuga Flotante", lvl = 1750, p = Vector3.new(-1500, 100, -8500)},
    }},
    [7449423635] = { nombre = "Mar 3", islas = {
        {n = "Puerto", lvl = 2000, p = Vector3.new(-600, 30, 5000)},
        {n = "Isla Hydra", lvl = 2100, p = Vector3.new(1200, 30, 3000)},
        {n = "Gran Árbol", lvl = 2200, p = Vector3.new(-1300, 100, -3000)},
        {n = "Castillo Marino", lvl = 2300, p = Vector3.new(5500, 30, -2000)},
        {n = "Castillo Embrujado", lvl = 2400, p = Vector3.new(-9500, 30, 5500)},
        {n = "Mar de Dulces", lvl = 2500, p = Vector3.new(3000, 30, 4000)},
        {n = "Puesto Tiki", lvl = 2600, p = Vector3.new(-5500, 30, -1600)},
    }},
}

local IDS_NUEVOS = { [100117331123089] = 7449423635 }
local function marActual()
    local id = IDS_NUEVOS[game.PlaceId] or game.PlaceId
    local mar = MARES[id]
    if mar then return mar end
    local n = nivelJugador()
    if n >= 1500 then return MARES[7449423635] end
    if n >= 700 then return MARES[4442272183] end
    return MARES[2753915549]
end

-- ============================================================
-- LED DE COLORES
-- ============================================================
local function degradadoLED(inst)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 40, 40)),
        ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 170, 0)),
        ColorSequenceKeypoint.new(0.34, Color3.fromRGB(255, 245, 60)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(60, 255, 130)),
        ColorSequenceKeypoint.new(0.67, Color3.fromRGB(50, 200, 255)),
        ColorSequenceKeypoint.new(0.84, Color3.fromRGB(150, 60, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 40, 150)),
    }
    g.Parent = inst
    task.spawn(function()
        while g.Parent do
            g.Offset = Vector2.new((g.Offset.X + 0.01) % 1, 0)
            task.wait(0.05)
        end
    end)
    return g
end

-- ============================================================
-- CONSTRUCTORES
-- ============================================================
local function crear(clase, props, padre)
    local i = Instance.new(clase)
    for k, v in pairs(props) do i[k] = v end
    if padre then i.Parent = padre end
    return i
end

-- limpieza de ejecuciones anteriores
local anterior = PGui:FindFirstChild("KABHUB")
if anterior then anterior:Destroy() end
local espVieja = Workspace:FindFirstChild("KAB_ESP")
if espVieja then espVieja:Destroy() end

local raiz = crear("ScreenGui", {
    Name = "KABHUB", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999,
}, PGui)

local ventana = crear("Frame", {
    Name = "Ventana",
    Size = UDim2.fromOffset(600, 430),
    Position = UDim2.new(0.5, -300, 0.5, -215),
    BackgroundColor3 = Color3.fromRGB(14, 14, 19),
    BackgroundTransparency = 0.04,
    BorderSizePixel = 0, Active = true, ClipsDescendants = true,
}, raiz)
crear("UICorner", {CornerRadius = UDim.new(0, 10)}, ventana)
local bordeLED = crear("UIStroke", {Thickness = 2, Transparency = 0.1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, ventana)
degradadoLED(bordeLED)

local barra = crear("Frame", {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = Color3.fromRGB(24, 24, 32),
    BorderSizePixel = 0,
}, ventana)
crear("UICorner", {CornerRadius = UDim.new(0, 10)}, barra)

local titulo = crear("TextLabel", {
    Size = UDim2.new(1, -120, 1, 0), Position = UDim2.fromOffset(14, 0),
    BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.new(1, 1, 1),
    Text = "KAB HUB : Blox Fruits",
}, barra)
degradadoLED(titulo)

local function botonBarra(texto, color, x)
    local b = crear("TextButton", {
        Size = UDim2.fromOffset(28, 26), Position = UDim2.new(1, x, 0, 8),
        BackgroundColor3 = color, BorderSizePixel = 0,
        Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = Color3.new(1, 1, 1),
        Text = texto, AutoButtonColor = false,
    }, barra)
    crear("UICorner", {CornerRadius = UDim.new(0, 6)}, b)
    return b
end

local arrastrando, inicioArrastre, posInicial
barra.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        arrastrando, inicioArrastre, posInicial = true, i.Position, ventana.Position
    end
end)
UIS.InputChanged:Connect(function(i)
    if arrastrando and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - inicioArrastre
        ventana.Position = UDim2.new(posInicial.X.Scale, posInicial.X.Offset + d.X, posInicial.Y.Scale, posInicial.Y.Offset + d.Y)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        arrastrando = false
    end
end)

local sidebar = crear("Frame", {
    Size = UDim2.fromOffset(160, 372), Position = UDim2.fromOffset(10, 50),
    BackgroundTransparency = 1,
}, ventana)
crear("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, sidebar)

local contenido = crear("Frame", {
    Size = UDim2.new(1, -186, 1, -62), Position = UDim2.fromOffset(176, 50),
    BackgroundTransparency = 1,
}, ventana)

local pestanas = {}
local botonesPestana = {}
local function crearPestana(nombre, orden)
    local marco = crear("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Visible = false, LayoutOrder = orden,
    }, contenido)
    crear("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, marco)
    pestanas[nombre] = marco

    local b = crear("TextButton", {
        Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = Color3.fromRGB(28, 28, 36),
        BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 13,
        TextColor3 = Color3.fromRGB(200, 200, 210), TextXAlignment = Enum.TextXAlignment.Left,
        Text = " " .. nombre, AutoButtonColor = false, LayoutOrder = orden,
    }, sidebar)
    crear("UICorner", {CornerRadius = UDim.new(0, 7)}, b)
    crear("UIPadding", {PaddingLeft = UDim.new(0, 8)}, b)
    botonesPestana[nombre] = b

    b.MouseButton1Click:Connect(function()
        for n, p in pestanas do p.Visible = (n == nombre) end
        for n, bt in botonesPestana do
            bt.BackgroundColor3 = (n == nombre) and Color3.fromRGB(58, 90, 220) or Color3.fromRGB(28, 28, 36)
        end
    end)
    return marco
end
--[[
 KAB HUB : Blox Fruits [PARTE 2 de 3]
 Va justo debajo de la Parte 1. La Parte 3 va justo debajo de esta.
]]

local function fila(padre, alto)
    local f = crear("Frame", {
        Size = UDim2.new(1, 0, 0, alto or 38),
        BackgroundColor3 = Color3.fromRGB(22, 22, 30), BorderSizePixel = 0,
    }, padre)
    crear("UICorner", {CornerRadius = UDim.new(0, 7)}, f)
    crear("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}, f)
    return f
end

local function etiqueta(padre, texto, x, ancho)
    return crear("TextLabel", {
        Size = UDim2.new(0, ancho or 200, 1, 0), Position = UDim2.fromOffset(x or 0, 0),
        BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 13,
        TextColor3 = Color3.fromRGB(220, 220, 230), TextXAlignment = Enum.TextXAlignment.Left,
        Text = texto,
    }, padre)
end

local registros = {}

local function interruptor(padre, texto, inicial, callback)
    local f = fila(padre)
    etiqueta(f, texto, 0, 220)
    local pista = crear("Frame", {
        Size = UDim2.fromOffset(44, 22), Position = UDim2.new(1, -44, 0.5, -11),
        BackgroundColor3 = Color3.fromRGB(50, 50, 62), BorderSizePixel = 0,
    }, f)
    crear("UICorner", {CornerRadius = UDim.new(1, 0)}, pista)
    local pomo = crear("Frame", {
        Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    }, pista)
    crear("UICorner", {CornerRadius = UDim.new(1, 0)}, pomo)

    local estado = inicial or false
    local function pintar()
        TweenService:Create(pista, TweenInfo.new(0.15), {
            BackgroundColor3 = estado and Color3.fromRGB(58, 90, 220) or Color3.fromRGB(50, 50, 62)}):Play()
        TweenService:Create(pomo, TweenInfo.new(0.15), {
            Position = estado and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)}):Play()
    end
    pintar()

    local function fijar(v)
        if estado == v then return end
        estado = v
        pintar()
        if callback then pcall(callback, estado) end
    end

    local botonArea = crear("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
    }, f)
    botonArea.MouseButton1Click:Connect(function() fijar(not estado) end)

    local ctl = { fijar = fijar }
    table.insert(registros, ctl)
    return ctl
end

local function deslizador(padre, texto, minimo, maximo, inicial, callback)
    local f = crear("Frame", {
        Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = Color3.fromRGB(22, 22, 30), BorderSizePixel = 0,
    }, padre)
    crear("UICorner", {CornerRadius = UDim.new(0, 7)}, f)
    crear("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}, f)

    local lbl = etiqueta(f, ("%s: %d"):format(texto, inicial), 0, 240)
    lbl.Size = UDim2.new(1, 0, 0, 20)
    lbl.Position = UDim2.fromOffset(0, 4)

    local pista = crear("Frame", {
        Size = UDim2.new(1, 0, 0, 6), Position = UDim2.fromOffset(0, 34),
        BackgroundColor3 = Color3.fromRGB(50, 50, 62), BorderSizePixel = 0,
    }, f)
    crear("UICorner", {CornerRadius = UDim.new(1, 0)}, pista)

    local relleno = crear("Frame", {
        Size = UDim2.fromScale(math.clamp((inicial - minimo) / math.max(maximo - minimo, 1), 0, 1), 1),
        BackgroundColor3 = Color3.fromRGB(58, 90, 220), BorderSizePixel = 0,
    }, pista)
    crear("UICorner", {CornerRadius = UDim.new(1, 0)}, relleno)

    local area = crear("TextButton", {Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 28),
        BackgroundTransparency = 1, Text = ""}, f)

    local function fijar(x)
        local ancho = math.max(pista.AbsoluteSize.X, 1)
        local rel = math.clamp((x - pista.AbsolutePosition.X) / ancho, 0, 1)
        local valor = math.floor(minimo + (maximo - minimo) * rel + 0.5)
        relleno.Size = UDim2.fromScale(rel, 1)
        lbl.Text = ("%s: %d"):format(texto, valor)
        pcall(callback, valor)
    end

    local pulsado = false
    area.MouseButton1Down:Connect(function() pulsado = true; fijar(UIS:GetMouseLocation().X) end)
    UIS.InputChanged:Connect(function(i)
        if pulsado and i.UserInputType == Enum.UserInputType.MouseMovement then fijar(UIS:GetMouseLocation().X) end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then pulsado = false end
    end)
    return f
end

-- ============================================================
-- REMOTOS (después de la UI, con timeout y sin bloquear)
-- ============================================================
local Remotes = esperar(RS, "Remotes", 15)
local CommF = Remotes and esperar(Remotes, "CommF_", 15)
local hayRemotos = CommF ~= nil

-- ============================================================
-- BURBUJA MINIMIZADA
-- ============================================================
local burbuja
local function crearBurbuja()
    if burbuja or not raiz.Parent then return end
    burbuja = crear("TextButton", {
        Name = "Burbuja", Size = UDim2.fromOffset(58, 58),
        Position = UDim2.new(0, 24, 0.5, -29),
        BackgroundColor3 = Color3.fromRGB(14, 14, 19), BorderSizePixel = 0,
        Font = Enum.Font.GothamBold, TextSize = 13, Text = "HUB",
        TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
    }, raiz)
    crear("UICorner", {CornerRadius = UDim.new(1, 0)}, burbuja)
    local borde = crear("UIStroke", {Thickness = 2}, burbuja)
    degradadoLED(borde)
    degradadoLED(burbuja)

    local arr, ini, pos
    burbuja.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            arr, ini, pos = true, i.Position, burbuja.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if arr and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - ini
            burbuja.Position = UDim2.new(pos.X.Scale, pos.X.Offset + d.X, pos.Y.Scale, pos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            arr = false
        end
    end)
    burbuja.MouseButton1Click:Connect(function()
        if burbuja then burbuja:Destroy(); burbuja = nil end
        if raiz.Parent then ventana.Visible = true end
    end)
end

-- ============================================================
-- MÓDULO: VUELO
-- ============================================================
local conexionVuelo, att, aPos, aOri
local teclas = {}
UIS.InputBegan:Connect(function(i, gp) if not gp and i.KeyCode ~= Enum.KeyCode.Unknown then teclas[i.KeyCode] = true end end)
UIS.InputEnded:Connect(function(i) if i.KeyCode ~= Enum.KeyCode.Unknown then teclas[i.KeyCode] = nil end end)

function detenerVuelo()
    S.vuelo = false
    if conexionVuelo then conexionVuelo:Disconnect(); conexionVuelo = nil end
    if aPos then aPos:Destroy() end
    if aOri then aOri:Destroy() end
    if att then att:Destroy() end
    aPos, aOri, att = nil, nil, nil
    if Hum then Hum.PlatformStand = false end
end

function iniciarVuelo()
    local r = esperarRaiz(); if not r then return end
    detenerVuelo()
    if not Hum or not Hum.Parent then return end
    S.vuelo = true
    Hum.PlatformStand = true
    att = crear("Attachment", {}, r)
    aPos = crear("AlignPosition", {
        Mode = Enum.PositionAlignmentMode.OneAttachment, Attachment0 = att,
        MaxForce = 1e6, Responsiveness = 60, Position = r.Position,
    }, r)
    aOri = crear("AlignOrientation", {
        Mode = Enum.OrientationAlignmentMode.OneAttachment, Attachment0 = att,
        MaxTorque = 1e6, Responsiveness = 60, CFrame = r.CFrame,
    }, r)

    local cam = Workspace.CurrentCamera
    conexionVuelo = RunService.RenderStepped:Connect(function(dt)
        if not S.vuelo or not Root or not Root.Parent then detenerVuelo(); return end
        local dir = Vector3.new(0, 0, 0)
        local cf = cam.CFrame
        if teclas[Enum.KeyCode.W] then dir += cf.LookVector end
        if teclas[Enum.KeyCode.S] then dir -= cf.LookVector end
        if teclas[Enum.KeyCode.D] then dir += cf.RightVector end
        if teclas[Enum.KeyCode.A] then dir -= cf.RightVector end
        if teclas[Enum.KeyCode.Space] then dir += Vector3.new(0, 1, 0) end
        if teclas[Enum.KeyCode.LeftShift] then dir -= Vector3.new(0, 1, 0) end
        if dir.Magnitude > 0 then dir = dir.Unit end
        aPos.Position = Root.Position + dir * (S.velocidadVuelo * dt)
    end)
end

-- ============================================================
-- MÓDULO: ESP
-- ============================================================
local carpetaESP
local function detenerESP()
    S.esp = false
    if carpetaESP then carpetaESP:Destroy(); carpetaESP = nil end
end

local function iniciarESP()
    detenerESP()
    local mar = marActual(); if not mar then avisar("Mar no soportado"); return end
    S.esp = true
    carpetaESP = crear("Folder", {Name = "KAB_ESP"}, Workspace)
    for _, isla in mar.islas do
        local p = crear("Part", {Anchored = true, CanCollide = false, CanQuery = false,
            CastShadow = false, Transparency = 1, Size = Vector3.new(1, 1, 1), Position = isla.p}, carpetaESP)
        local bg = crear("BillboardGui", {Size = UDim2.fromOffset(190, 40), AlwaysOnTop = true,
            StudsOffsetWorldSpace = Vector3.new(0, 14, 0)}, p)
        local txt = crear("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.new(1, 1, 1),
            TextStrokeTransparency = 0.3, Text = ("%s [%d]"):format(isla.n, isla.lvl)}, bg)
        degradadoLED(txt)
    end
end

-- ============================================================
-- MÓDULO: AUTOFARM
-- ============================================================
local function carpetaEnemigos()
    return Workspace:FindFirstChild("Enemies")
        or (Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Enemies"))
end

local PALABRAS = {"Sword","Blade","Katana","Cutlass","Saber","Trident","Spear","Axe","Club","Dagger","Scythe","Mace"}

local function esFruta(t)
    local nombre = t.Name:lower()
    local tip = (t.ToolTip or ""):lower()
    return nombre:find("fruit") ~= nil or tip:find("fruit") ~= nil or nombre:find("fruta") ~= nil
end

local function equiparArma()
    local bp = LP:FindFirstChild("Backpack"); if not bp then return end
    local candidatos = {}
    for _, t in bp:GetChildren() do
        if t:IsA("Tool") then table.insert(candidatos, t) end
    end
    if S.modoAtaque == "Fruta" then
        for _, t in candidatos do
            if esFruta(t) then Hum:EquipTool(t); return end
        end
    end
    for _, t in candidatos do
        local nombre = t.Name
        for _, w in PALABRAS do
            if nombre:find(w) then Hum:EquipTool(t); return end
        end
    end
end

local function mobCercano()
    local carpeta = carpetaEnemigos(); if not carpeta then return nil end
    local r = esperarRaiz(); if not r then return nil end
    local mejor, dist = nil, math.huge
    local maxLvl = nivelJugador() + S.margenNivel
    for _, mob in carpeta:GetChildren() do
        local mHum = mob:FindFirstChildOfClass("Humanoid")
        local mRoot = mob:FindFirstChild("HumanoidRootPart")
        local lvl = mob:FindFirstChild("Level")
        local lv = lvl and tonumber(lvl.Value)
        if mHum and mRoot and mHum.Health > 0 and lv and lv <= maxLvl then
            local d = (r.Position - mRoot.Position).Magnitude
            if d < dist then mejor, dist = mob, d end
        end
    end
    return mejor
end

local ultimoBuso = 0
local function bucleFarm()
    task.spawn(function()
        while S.farm do
            local ok = pcall(function()
                local mob = mobCercano(); if not mob then return end
                local r, mr = esperarRaiz(), mob:FindFirstChild("HumanoidRootPart")
                if not r or not mr then return end
                r.CFrame = mr.CFrame * CFrame.new(0, 0, 4)
                equiparArma()
                if S.autoHaki and hayRemotos and os.clock() - ultimoBuso > 1 then
                    ultimoBuso = os.clock()
                    pcall(function() CommF:InvokeServer("Buso") end)
                end
                local t = Char and Char:FindFirstChildOfClass("Tool")
                if t then pcall(function() t:Activate() end) end
            end)
            task.wait(ok and 0.18 or 0.5)
        end
    end)
end

-- ============================================================
-- MÓDULO: PESCA
-- ============================================================
local function buscarCania()
    if Char then
        for _, t in Char:GetChildren() do
            if t:IsA("Tool") and t.Name:find("Rod") then return t end
        end
    end
    local bp = LP:FindFirstChild("Backpack")
    if bp then
        for _, t in bp:GetChildren() do
            if t:IsA("Tool") and t.Name:find("Rod") then return t end
        end
    end
end

local function clicBoton(nombre)
    local gui = PGui:FindFirstChild("FishingGui")
    local botones = {}
    if gui then
        for _, d in gui:GetDescendants() do
            if d:IsA("GuiButton") then table.insert(botones, d) end
        end
    else
        for _, d in PGui:GetDescendants() do
            if d:IsA("GuiButton") and d.Name:lower():find("shake") then table.insert(botones, d) end
        end
    end
    for _, d in botones do
        local texto = (d:IsA("TextButton") and d.Text or ""):lower()
        if d.Name:lower():find(nombre) or texto:find(nombre) then
            local pos = d.AbsolutePosition + d.AbsoluteSize / 2
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton1(pos)
            end)
            return true
        end
    end
    return false
end

local ctlPesca
local function buclePesca()
    task.spawn(function()
        while S.pesca do
            pcall(function()
                local r = esperarRaiz(); if not r then return end
                local cania = buscarCania()
                if not cania then
                    avisar("Necesitas una caña")
                    if ctlPesca then ctlPesca.fijar(false) else S.pesca = false end
                    return
                end
                if cania.Parent ~= Char then Hum:EquipTool(cania) end
                task.wait(0.4)
                pcall(function() cania:Activate() end)
                task.wait(1.2)
                for _ = 1, 12 do
                    if clicBoton("shake") then break end
                    task.wait(0.1)
                end
                task.wait(1.5)
            end)
            task.wait(0.4)
        end
    end)
end
--[[
 KAB HUB : Blox Fruits [PARTE 3 de 3]
 Va justo debajo de la Parte 2. Cierra el archivo.
]]

-- ============================================================
-- MÓDULO: COFRES
-- ============================================================
local function raicesCofres()
    local lista = {}
    local function explorar(contenedor)
        for _, m in contenedor:GetChildren() do
            if m.Name:lower():find("chest") then
                local root = m:FindFirstChild("HumanoidRootPart") or (m:IsA("BasePart") and m)
                if root and root.Position then table.insert(lista, root) end
            end
        end
    end
    explorar(Workspace)
    local origen = Workspace:FindFirstChild("_WorldOrigin")
    if origen then explorar(origen) end
    return lista
end

local function bucleCofres()
    task.spawn(function()
        while S.cofres do
            local ok = pcall(function()
                local r = esperarRaiz(); if not r then return end
                local mejor, dist = nil, math.huge
                for _, root in raicesCofres() do
                    local d = (r.Position - root.Position).Magnitude
                    if d < dist then mejor, dist = root, d end
                end
                if mejor and dist < 600 then
                    r.CFrame = CFrame.new(mejor.Position + Vector3.new(0, 3, 2))
                    task.wait(0.6)
                end
            end)
            task.wait(ok and 0.3 or 1)
        end
    end)
end

-- ============================================================
-- MÓDULO: GACHA
-- ============================================================
local function bucleGacha()
    task.spawn(function()
        while S.gacha do
            if hayRemotos then pcall(function() CommF:InvokeServer("Cousin", "Buy") end) end
            task.wait(0.4)
        end
    end)
end

-- ============================================================
-- PESTAÑA: FARMEO
-- ============================================================
local ctlFarm, ctlHaki, ctlCofres, ctlEsp, ctlGacha, ctlVuelo

local pFarm = crearPestana("Farmeo", 1)
do
    local f = fila(pFarm)
    etiqueta(f, "Elegir Ataque", 0, 200)
    local function botonModo(texto, x)
        local b = crear("TextButton", {
            Size = UDim2.fromOffset(80, 26), Position = UDim2.new(1, x, 0.5, -13),
            BackgroundColor3 = Color3.fromRGB(40, 40, 52), BorderSizePixel = 0,
            Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Color3.new(1, 1, 1),
            Text = texto, AutoButtonColor = false,
        }, f)
        crear("UICorner", {CornerRadius = UDim.new(0, 6)}, b)
        return b
    end
    local bCombate = botonModo("Combate", -170)
    local bFruta = botonModo("Fruta", -86)
    local function pintarModo()
        bCombate.BackgroundColor3 = S.modoAtaque == "Combate" and Color3.fromRGB(58, 90, 220) or Color3.fromRGB(40, 40, 52)
        bFruta.BackgroundColor3 = S.modoAtaque == "Fruta" and Color3.fromRGB(58, 90, 220) or Color3.fromRGB(40, 40, 52)
    end
    bCombate.MouseButton1Click:Connect(function() S.modoAtaque = "Combate"; pintarModo() end)
    bFruta.MouseButton1Click:Connect(function() S.modoAtaque = "Fruta"; pintarModo() end)
    pintarModo()

    ctlFarm = interruptor(pFarm, "Auto Farm por Nivel", false, function(v)
        S.farm = v
        if v then bucleFarm(); avisar("Farm ON") else avisar("Farm OFF") end
    end)
    deslizador(pFarm, "Margen de nivel", 0, 50, 15, function(v) S.margenNivel = v end)
    ctlHaki = interruptor(pFarm, "Auto Haki", false, function(v) S.autoHaki = v end)
end

-- ============================================================
-- PESTAÑA: COFRES Y PESCA
-- ============================================================
local pCofres = crearPestana("Cofres y Pesca", 2)
ctlCofres = interruptor(pCofres, "Auto Cofres", false, function(v)
    S.cofres = v
    if v then bucleCofres(); avisar("Cofres ON") else avisar("Cofres OFF") end
end)
ctlPesca = interruptor(pCofres, "Auto Pesca", false, function(v)
    S.pesca = v
    if v then buclePesca(); avisar("Pesca ON") else avisar("Pesca OFF") end
end)

-- ============================================================
-- PESTAÑA: TELEPORT
-- ============================================================
local pTp = crearPestana("Teleport", 3)
do
    local caja = crear("TextBox", {
        Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Color3.fromRGB(22, 22, 30),
        BorderSizePixel = 0, Font = Enum.Font.Gotham, TextSize = 13,
        TextColor3 = Color3.fromRGB(220, 220, 230), PlaceholderText = "Buscar isla...",
        Text = "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
    }, pTp)
    crear("UICorner", {CornerRadius = UDim.new(0, 7)}, caja)
    crear("UIPadding", {PaddingLeft = UDim.new(0, 10)}, caja)

    local lista = crear("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -40), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 4,
    }, pTp)
    crear("UIListLayout", {Padding = UDim.new(0, 6)}, lista)

    local function rellenar(filtro)
        for _, c in lista:GetChildren() do
            if c:IsA("TextButton") then c:Destroy() end
        end
        local mar = marActual(); if not mar then return end
        filtro = (filtro or ""):lower()
        for _, isla in mar.islas do
            if filtro == "" or isla.n:lower():find(filtro, 1, true) then
                local b = crear("TextButton", {
                    Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Color3.fromRGB(28, 28, 36),
                    BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 13,
                    TextColor3 = Color3.fromRGB(220, 220, 230), AutoButtonColor = false,
                    Text = ("%s · Nv %d"):format(isla.n, isla.lvl),
                }, lista)
                crear("UICorner", {CornerRadius = UDim.new(0, 7)}, b)
                b.MouseButton1Click:Connect(function()
                    teletransportar(isla.p)
                    avisar("TP a " .. isla.n)
                end)
            end
        end
    end
    caja:GetPropertyChangedSignal("Text"):Connect(function() rellenar(caja.Text) end)
    rellenar("")
end

-- ============================================================
-- PESTAÑA: ESP Y SUERTE
-- ============================================================
local pEsp = crearPestana("ESP y Suerte", 4)
ctlEsp = interruptor(pEsp, "ESP de islas", false, function(v)
    if v then iniciarESP(); avisar("ESP ON") else detenerESP(); avisar("ESP OFF") end
end)
ctlGacha = interruptor(pEsp, "Auto Gacha", false, function(v)
    S.gacha = v
    if v then bucleGacha(); avisar("Gacha ON") else avisar("Gacha OFF") end
end)

-- ============================================================
-- PESTAÑA: AJUSTES
-- ============================================================
local pAjustes = crearPestana("Ajustes", 5)
deslizador(pAjustes, "Velocidad de vuelo", 40, 400, 120, function(v) S.velocidadVuelo = v end)
ctlVuelo = interruptor(pAjustes, "Vuelo", false, function(v)
    if v then iniciarVuelo(); avisar("Vuelo ON") else detenerVuelo(); avisar("Vuelo OFF") end
end)

do
    local b = crear("TextButton", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Color3.fromRGB(150, 40, 40),
        BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 13,
        TextColor3 = Color3.new(1, 1, 1), Text = "Apagar todo", AutoButtonColor = false,
    }, pAjustes)
    crear("UICorner", {CornerRadius = UDim.new(0, 7)}, b)
    b.MouseButton1Click:Connect(function()
        for _, ctl in registros do ctl.fijar(false) end
        avisar("Todo apagado")
    end)
end

crear("TextLabel", {
    Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Font = Enum.Font.Gotham,
    TextSize = 11, TextColor3 = Color3.fromRGB(140, 140, 155), TextXAlignment = Enum.TextXAlignment.Left,
    Text = "KAB HUB v1.2 · Blox Fruits",
}, pAjustes)

-- ============================================================
-- MINIMIZAR / CERRAR
-- ============================================================
botonBarra("-", Color3.fromRGB(58, 90, 220), -68).MouseButton1Click:Connect(function()
    ventana.Visible = false
    crearBurbuja()
end)

botonBarra("X", Color3.fromRGB(200, 55, 55), -36).MouseButton1Click:Connect(function()
    if raiz:FindFirstChild("Confirmacion") then return end
    local velo = crear("Frame", {
        Name = "Confirmacion", Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
    }, raiz)
    local panel = crear("Frame", {
        Size = UDim2.fromOffset(320, 150), Position = UDim2.new(0.5, -160, 0.5, -75),
        BackgroundColor3 = Color3.fromRGB(20, 20, 27), BorderSizePixel = 0,
    }, velo)
    crear("UICorner", {CornerRadius = UDim.new(0, 10)}, panel)
    local borde2 = crear("UIStroke", {Thickness = 2}, panel)
    degradadoLED(borde2)

    crear("TextLabel", {
        Size = UDim2.new(1, -30, 0, 60), Position = UDim2.fromOffset(15, 20),
        BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 14,
        TextWrapped = true, TextColor3 = Color3.fromRGB(230, 230, 240),
        Text = "¿Estás seguro que deseas eliminar el script?",
    }, panel)

    local function botonModal(texto, color, x)
        local b = crear("TextButton", {
            Size = UDim2.fromOffset(130, 34), Position = UDim2.new(0.5, x, 1, -50),
            BackgroundColor3 = color, BorderSizePixel = 0, Font = Enum.Font.GothamBold,
            TextSize = 13, TextColor3 = Color3.new(1, 1, 1), Text = texto, AutoButtonColor = false,
        }, panel)
        crear("UICorner", {CornerRadius = UDim.new(0, 7)}, b)
        return b
    end
    botonModal("Confirmar", Color3.fromRGB(45, 150, 80), -140).MouseButton1Click:Connect(function()
        for _, ctl in registros do ctl.fijar(false) end
        detenerVuelo(); detenerESP()
        if burbuja then burbuja:Destroy(); burbuja = nil end
        raiz:Destroy()
    end)
    botonModal("Cancelar", Color3.fromRGB(60, 60, 72), 10).MouseButton1Click:Connect(function()
        velo:Destroy()
    end)
end)

-- atajo: RightShift abre / cierra
UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode ~= Enum.KeyCode.RightShift then return end
    if not raiz.Parent then return end
    if ventana.Visible then
        ventana.Visible = false
        crearBurbuja()
    else
        ventana.Visible = true
        if burbuja then burbuja:Destroy(); burbuja = nil end
    end
end)

-- pestaña inicial
for n, p in pestanas do p.Visible = (n == "Farmeo") end
botonesPestana["Farmeo"].BackgroundColor3 = Color3.fromRGB(58, 90, 220)

if hayRemotos then
    avisar("KAB HUB cargado")
else
    avisar("KAB HUB cargado sin remotos: farm/haki/gacha limitados")
end
