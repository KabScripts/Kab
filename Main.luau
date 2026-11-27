-- JEAN HUB | Blox Fruits Script
-- Interfaz con fondo One Piece, Luces Arcoíris, Círculo Flotante y Módulos

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Verificación de juego (Blox Fruits: Sea 1, Sea 2, Sea 3)
local BloxFruitsIDs = {
    [2753915549] = true,
    [4442272183] = true,
    [7449423635] = true
}

if not BloxFruitsIDs[game.PlaceId] then
    warn("[JEAN HUB] Este script funciona únicamente en Blox Fruits.")
    -- return -- Descomenta esta línea si deseas bloquear su carga fuera de Blox Fruits
end

-- Evitar duplicados si se vuelve a ejecutar
local ParentGui = (gethui and gethui()) or CoreGui
if ParentGui:FindFirstChild("JeanHub_UI") then
    ParentGui:FindFirstChild("JeanHub_UI"):Destroy()
end

-- Configuración de estados
local Config = {
    SuerteX100 = false,
    AutoFarm = false,
    WeaponType = "Melee", -- "Melee" o "Blox Fruit"
    AutoChests = false,
    EspIslands = false,
    AutoFish = false
}

-- ID de imagen de One Piece (Asset ID público de Roblox)
-- Puedes cambiar este número por cualquier otro Decal ID de One Piece que prefieras
local ONE_PIECE_BG_ID = "rbxassetid://15359985077"

-- Creación de ScreenGui con prioridad máxima
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "JeanHub_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999999 -- Siempre por encima de los menús del juego
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = ParentGui

-- Marco Principal
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 440, 0, 320)
MainFrame.Position = UDim2.new(0.5, -220, 0.5, -160)
MainFrame.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

-- Borde de Luces Arcoíris
local UIStroke = Instance.new("UIStroke")
UIStroke.Thickness = 3
UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
UIStroke.Parent = MainFrame

-- Imagen de Fondo (One Piece) con transparencia ajustada
local BgImage = Instance.new("ImageLabel")
BgImage.Name = "OnePieceBackground"
BgImage.Size = UDim2.new(1, 0, 1, 0)
BgImage.BackgroundTransparency = 1
BgImage.Image = ONE_PIECE_BG_ID
BgImage.ImageTransparency = 0.45 -- Transparencia balanceada para ver el fondo sin perder lectura
BgImage.ScaleType = Enum.ScaleType.Crop
BgImage.ZIndex = 1
BgImage.Parent = MainFrame

-- Capa oscura semitransparente para garantizar 100% de legibilidad en los textos
local DarkOverlay = Instance.new("Frame")
DarkOverlay.Size = UDim2.new(1, 0, 1, 0)
DarkOverlay.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
DarkOverlay.BackgroundTransparency = 0.42
DarkOverlay.BorderSizePixel = 0
DarkOverlay.ZIndex = 2
DarkOverlay.Parent = MainFrame

-- Barra Superior
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BackgroundColor3 = Color3.fromRGB(10, 10, 16)
TopBar.BackgroundTransparency = 0.2
TopBar.BorderSizePixel = 0
TopBar.ZIndex = 3
TopBar.Parent = MainFrame

-- Título JEAN HUB (Arcoíris)
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "Title"
TitleLabel.Size = UDim2.new(1, -110, 1, 0)
TitleLabel.Position = UDim2.new(0, 16, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "JEAN HUB"
TitleLabel.Font = Enum.Font.FredokaOne
TitleLabel.TextSize = 24
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 4
TitleLabel.Parent = TopBar

-- Botón Cerrar (X)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseButton"
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -38, 0.5, -15)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 45, 55)
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.ZIndex = 4
CloseBtn.Parent = TopBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 8)
CloseCorner.Parent = CloseBtn

-- Botón Minimizar (-)
local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinimizeButton"
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -74, 0.5, -15)
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 220)
MinBtn.Text = "-"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 20
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.ZIndex = 4
MinBtn.Parent = TopBar

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 8)
MinCorner.Parent = MinBtn

-- Contenedor con Scroll para las Opciones
local Container = Instance.new("ScrollingFrame")
Container.Name = "OptionsContainer"
Container.Size = UDim2.new(1, -24, 1, -56)
Container.Position = UDim2.new(0, 12, 0, 50)
Container.BackgroundTransparency = 1
Container.BorderSizePixel = 0
Container.ScrollBarThickness = 4
Container.CanvasSize = UDim2.new(0, 0, 0, 360)
Container.ZIndex = 3
Container.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 8)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Parent = Container

-- Círculo Flotante (Minimizado)
local FloatingCircle = Instance.new("ImageButton")
FloatingCircle.Name = "FloatingCircle"
FloatingCircle.Size = UDim2.new(0, 58, 0, 58)
FloatingCircle.Position = UDim2.new(0.08, 0, 0.25, 0)
FloatingCircle.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
FloatingCircle.Image = ONE_PIECE_BG_ID
FloatingCircle.ImageTransparency = 0.25
FloatingCircle.Visible = false
FloatingCircle.Active = true
FloatingCircle.Draggable = true
FloatingCircle.ZIndex = 10
FloatingCircle.Parent = ScreenGui

local CircleCorner = Instance.new("UICorner")
CircleCorner.CornerRadius = UDim.new(1, 0)
CircleCorner.Parent = FloatingCircle

local CircleStroke = Instance.new("UIStroke")
CircleStroke.Thickness = 3
CircleStroke.Parent = FloatingCircle

local CircleText = Instance.new("TextLabel")
CircleText.Size = UDim2.new(1, 0, 1, 0)
CircleText.BackgroundTransparency = 1
CircleText.Text = "JH"
CircleText.Font = Enum.Font.FredokaOne
CircleText.TextSize = 19
CircleText.TextColor3 = Color3.fromRGB(255, 255, 255)
CircleText.TextStrokeTransparency = 0.3
CircleText.ZIndex = 11
CircleText.Parent = FloatingCircle

-- Helper para crear botones Toggle
local function CreateToggle(titleText, configKey, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -6, 0, 44)
    Btn.BackgroundColor3 = Color3.fromRGB(24, 24, 34)
    Btn.BackgroundTransparency = 0.18
    Btn.Text = ""
    Btn.ZIndex = 4
    Btn.Parent = Container

    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 8)
    BtnCorner.Parent = Btn

    local BtnStroke = Instance.new("UIStroke")
    BtnStroke.Color = Color3.fromRGB(65, 65, 85)
    BtnStroke.Thickness = 1.5
    BtnStroke.Parent = Btn

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -80, 1, 0)
    Label.Position = UDim2.new(0, 14, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = titleText
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 14
    Label.TextColor3 = Color3.fromRGB(245, 245, 250)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.ZIndex = 5
    Label.Parent = Btn

    local Badge = Instance.new("TextLabel")
    Badge.Size = UDim2.new(0, 54, 0, 24)
    Badge.Position = UDim2.new(1, -66, 0.5, -12)
    Badge.BackgroundColor3 = Color3.fromRGB(185, 45, 45)
    Badge.Text = "OFF"
    Badge.Font = Enum.Font.GothamBold
    Badge.TextSize = 12
    Badge.TextColor3 = Color3.fromRGB(255, 255, 255)
    Badge.ZIndex = 5
    Badge.Parent = Btn

    local BadgeCorner = Instance.new("UICorner")
    BadgeCorner.CornerRadius = UDim.new(0, 6)
    BadgeCorner.Parent = Badge

    Btn.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        if Config[configKey] then
            Badge.Text = "ON"
            Badge.BackgroundColor3 = Color3.fromRGB(38, 190, 85)
            BtnStroke.Color = Color3.fromRGB(38, 190, 85)
        else
            Badge.Text = "OFF"
            Badge.BackgroundColor3 = Color3.fromRGB(185, 45, 45)
            BtnStroke.Color = Color3.fromRGB(65, 65, 85)
        end
        if callback then
            callback(Config[configKey])
        end
    end)
end

-- Helper para Selector de Arma (Melee / Fruta) dentro del Auto Farm
local function CreateWeaponSelector()
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -6, 0, 44)
    Frame.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
    Frame.BackgroundTransparency = 0.18
    Frame.ZIndex = 4
    Frame.Parent = Container

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = Frame

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(65, 65, 85)
    Stroke.Thickness = 1.5
    Stroke.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.5, 0, 1, 0)
    Label.Position = UDim2.new(0, 14, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = "Arma Auto Farm:"
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 14
    Label.TextColor3 = Color3.fromRGB(220, 220, 235)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.ZIndex = 5
    Label.Parent = Frame

    local MeleeBtn = Instance.new("TextButton")
    MeleeBtn.Size = UDim2.new(0, 82, 0, 28)
    MeleeBtn.Position = UDim2.new(1, -176, 0.5, -14)
    MeleeBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 220)
    MeleeBtn.Text = "Melee"
    MeleeBtn.Font = Enum.Font.GothamBold
    MeleeBtn.TextSize = 13
    MeleeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    MeleeBtn.ZIndex = 5
    MeleeBtn.Parent = Frame

    local MCorner = Instance.new("UICorner")
    MCorner.CornerRadius = UDim.new(0, 6)
    MCorner.Parent = MeleeBtn

    local FruitBtn = Instance.new("TextButton")
    FruitBtn.Size = UDim2.new(0, 82, 0, 28)
    FruitBtn.Position = UDim2.new(1, -88, 0.5, -14)
    FruitBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    FruitBtn.Text = "Fruta"
    FruitBtn.Font = Enum.Font.GothamBold
    FruitBtn.TextSize = 13
    FruitBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
    FruitBtn.ZIndex = 5
    FruitBtn.Parent = Frame

    local FCorner = Instance.new("UICorner")
    FCorner.CornerRadius = UDim.new(0, 6)
    FCorner.Parent = FruitBtn

    MeleeBtn.MouseButton1Click:Connect(function()
        Config.WeaponType = "Melee"
        MeleeBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 220)
        MeleeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        FruitBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
        FruitBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
    end)

    FruitBtn.MouseButton1Click:Connect(function()
        Config.WeaponType = "Blox Fruit"
        FruitBtn.BackgroundColor3 = Color3.fromRGB(165, 65, 220)
        FruitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        MeleeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
        MeleeBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
    end)
end

-- ==========================================
-- LÓGICA FUNCIONAL DE LOS MÓDULOS
-- ==========================================

-- Función auxiliar para movimiento suave (evita kicks del anti-cheat)
local CurrentTween = nil
local function TweenTo(targetCFrame, speed)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    if CurrentTween then
        CurrentTween:Cancel()
    end

    local dist = (hrp.Position - targetCFrame.Position).Magnitude
    local duration = math.max(dist / (speed or 300), 0.15)
    local info = TweenInfo.new(duration, Enum.EasingStyle.Linear)
    CurrentTween = TweenService:Create(hrp, info, {CFrame = targetCFrame})
    CurrentTween:Play()
end

-- Equipar herramienta según selección (Melee / Blox Fruit / Fishing Rod)
local function EquipToolByType(toolTipType)
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not char or not backpack then return end

    for _, tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") and (tool.ToolTip == toolTipType or string.find(tool.Name:lower(), toolTipType:lower())) then
            return tool
        end
    end

    for _, tool in ipairs(backpack:GetChildren()) do
        if tool:IsA("Tool") and (tool.ToolTip == toolTipType or string.find(tool.Name:lower(), toolTipType:lower())) then
            char.Humanoid:EquipTool(tool)
            return tool
        end
    end
end

-- 1. ESP ISLAS
local IslandBillboards = {}
local function UpdateIslandESP(enabled)
    for _, gui in ipairs(IslandBillboards) do
        if gui and gui.Parent then gui:Destroy() end
    end
    table.clear(IslandBillboards)

    if not enabled then return end

    local locationsFolder = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
    if not locationsFolder then return end

    for _, loc in ipairs(locationsFolder:GetChildren()) do
        if loc:IsA("BasePart") or loc:IsA("Model") then
            local adornee = loc:IsA("BasePart") and loc or loc:FindFirstChildWhichIsA("BasePart")
            if adornee then
                local bb = Instance.new("BillboardGui")
                bb.Name = "JeanIslandESP"
                bb.Adornee = adornee
                bb.Size = UDim2.new(0, 180, 0, 45)
                bb.AlwaysOnTop = true
                bb.MaxDistance = math.huge
                bb.Parent = ScreenGui

                local txt = Instance.new("TextLabel")
                txt.Size = UDim2.new(1, 0, 1, 0)
                txt.BackgroundTransparency = 1
                txt.Font = Enum.Font.GothamBold
                txt.TextSize = 13
                txt.TextColor3 = Color3.fromRGB(255, 225, 85)
                txt.TextStrokeTransparency = 0.2
                txt.Text = loc.Name
                txt.Parent = bb

                table.insert(IslandBillboards, bb)

                task.spawn(function()
                    while Config.EspIslands and bb.Parent and adornee.Parent do
                        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            local dist = math.floor((hrp.Position - adornee.Position).Magnitude / 3.5)
                            txt.Text = string.format("🏝️ %s\n[%dm]", loc.Name, dist)
                        end
                        task.wait(0.25)
                    end
                end)
            end
        end
    end
end

-- 2. AUTO COFRES
task.spawn(function()
    while task.wait(0.3) do
        if Config.AutoChests then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end

                local nearestChest = nil
                local shortestDist = math.huge

                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and string.find(obj.Name, "Chest") and obj:FindFirstChild("TouchInterest") then
                        local d = (hrp.Position - obj.Position).Magnitude
                        if d < shortestDist then
                            shortestDist = d
                            nearestChest = obj
                        end
                    end
                end

                if nearestChest then
                    TweenTo(nearestChest.CFrame, 340)
                    if shortestDist < 12 then
                        firetouchinterest(hrp, nearestChest, 0)
                        task.wait()
                        firetouchinterest(hrp, nearestChest, 1)
                    end
                end
            end)
        end
    end
end)

-- 3. AUTO FARM NIVEL (Vuelo sobre NPC + Magneto + Selección Melee/Fruta)
task.spawn(function()
    while task.wait(0.15) do
        if Config.AutoFarm then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local enemies = workspace:FindFirstChild("Enemies")
                if not hrp or not enemies then return end

                -- Equipar Melee o Blox Fruit según selección del usuario
                EquipToolByType(Config.WeaponType)

                -- Buscar enemigo vivo más cercano (o acorde al nivel en la zona actual)
                local targetEnemy = nil
                local minDist = math.huge

                for _, mob in ipairs(enemies:GetChildren()) do
                    local mobHum = mob:FindFirstChild("Humanoid")
                    local mobHrp = mob:FindFirstChild("HumanoidRootPart")
                    if mobHum and mobHrp and mobHum.Health > 0 then
                        local dist = (hrp.Position - mobHrp.Position).Magnitude
                        if dist < minDist then
                            minDist = dist
                            targetEnemy = mob
                        end
                    end
                end

                if targetEnemy and targetEnemy:FindFirstChild("HumanoidRootPart") then
                    local targetPos = targetEnemy.HumanoidRootPart.CFrame

                    -- Juntar NPCs cercanos (Bring Mobs) para farmear más rápido
                    for _, otherMob in ipairs(enemies:GetChildren()) do
                        local oHum = otherMob:FindFirstChild("Humanoid")
                        local oHrp = otherMob:FindFirstChild("HumanoidRootPart")
                        if oHum and oHrp and oHum.Health > 0 then
                            if (oHrp.Position - targetPos.Position).Magnitude <= 220 then
                                oHrp.CFrame = targetPos
                                oHrp.CanCollide = false
                                oHum.WalkSpeed = 0
                            end
                        end
                    end

                    -- Volar justo encima del NPC (posición segura arriba de su cabeza)
                    local hoverCFrame = targetPos * CFrame.new(0, 14, 0) * CFrame.Angles(math.rad(-90), 0, 0)
                    if (hrp.Position - hoverCFrame.Position).Magnitude > 35 then
                        TweenTo(hoverCFrame, 310)
                    else
                        hrp.CFrame = hoverCFrame
                        hrp.AssemblyLinearVelocity = Vector3.zero
                    end

                    -- Ejecutar ataque automático
                    VirtualUser:CaptureController()
                    VirtualUser:Button1Down(Vector2.new(640, 360))
                end
            end)
        end
    end
end)

-- 4. AUTO PESCA
task.spawn(function()
    while task.wait(0.5) do
        if Config.AutoFish then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end

                local rod = EquipToolByType("Rod")
                if rod then
                    rod:Activate()
                end
            end)
        end
    end
end)

-- ==========================================
-- CREACIÓN DE BOTONES EN EL MENÚ
-- ==========================================

CreateToggle("Suerte X100🍀 (Prob. Míticas)", "SuerteX100", function(state)
    if state then
        warn("[JEAN HUB] Modo Suerte X100 activado en interfaz.")
    end
en
