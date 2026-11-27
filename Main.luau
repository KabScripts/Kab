-- JEAN HUB | Blox Fruits Script
-- Interfaz con fondo One Piece, Luces Arcoíris, Burbuja Flotante y Módulos

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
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

local ScriptActive = true
local ONE_PIECE_BG_ID = "rbxassetid://15359985077"
local BUBBLE_ONE_PIECE_ID = "rbxassetid://14974689412"

-- Creación de ScreenGui con prioridad máxima
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "JeanHub_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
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
MainFrame.ZIndex = 2
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

-- Borde de Luces Arcoíris
local UIStroke = Instance.new("UIStroke")
UIStroke.Thickness = 3
UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
UIStroke.ZIndex = 3
UIStroke.Parent = MainFrame

-- Imagen de Fondo (One Piece)
local BgImage = Instance.new("ImageLabel")
BgImage.Name = "OnePieceBackground"
BgImage.Size = UDim2.new(1, 0, 1, 0)
BgImage.BackgroundTransparency = 1
BgImage.Image = ONE_PIECE_BG_ID
BgImage.ImageTransparency = 0.45
BgImage.ScaleType = Enum.ScaleType.Crop
BgImage.ZIndex = 3
BgImage.Parent = MainFrame

-- Capa oscura semitransparente
local DarkOverlay = Instance.new("Frame")
DarkOverlay.Size = UDim2.new(1, 0, 1, 0)
DarkOverlay.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
DarkOverlay.BackgroundTransparency = 0.42
DarkOverlay.BorderSizePixel = 0
DarkOverlay.ZIndex = 4
DarkOverlay.Parent = MainFrame

-- Barra Superior
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BackgroundColor3 = Color3.fromRGB(10, 10, 16)
TopBar.BackgroundTransparency = 0.15
TopBar.BorderSizePixel = 0
TopBar.Active = true
TopBar.ZIndex = 10
TopBar.Parent = MainFrame

-- Título JEAN HUB
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "Title"
TitleLabel.Size = UDim2.new(1, -120, 1, 0)
TitleLabel.Position = UDim2.new(0, 16, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "JEAN HUB"
TitleLabel.Font = Enum.Font.FredokaOne
TitleLabel.TextSize = 24
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 11
TitleLabel.Parent = TopBar

-- Botón Cerrar (X)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseButton"
CloseBtn.Size = UDim2.new(0, 34, 0, 32)
CloseBtn.Position = UDim2.new(1, -42, 0.5, -16)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 45, 55)
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.AutoButtonColor = true
CloseBtn.ZIndex = 25
CloseBtn.Parent = TopBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 8)
CloseCorner.Parent = CloseBtn

-- Botón Minimizar (-)
local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinimizeButton"
MinBtn.Size = UDim2.new(0, 34, 0, 32)
MinBtn.Position = UDim2.new(1, -82, 0.5, -16)
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 220)
MinBtn.Text = "-"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 22
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.AutoButtonColor = true
MinBtn.ZIndex = 25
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
Container.ZIndex = 6
Container.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 8)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Parent = Container

-- Burbuja Flotante (Más pequeña, imagen One Piece y texto HUB)
local FloatingBubble = Instance.new("ImageButton")
FloatingBubble.Name = "FloatingBubble"
FloatingBubble.Size = UDim2.new(0, 48, 0, 48)
FloatingBubble.Position = UDim2.new(0.08, 0, 0.25, 0)
FloatingBubble.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
FloatingBubble.Image = BUBBLE_ONE_PIECE_ID
FloatingBubble.ImageTransparency = 0.15
FloatingBubble.ScaleType = Enum.ScaleType.Crop
FloatingBubble.Visible = false
FloatingBubble.Active = true
FloatingBubble.Draggable = false
FloatingBubble.ZIndex = 30
FloatingBubble.Parent = ScreenGui

local BubbleCorner = Instance.new("UICorner")
BubbleCorner.CornerRadius = UDim.new(1, 0)
BubbleCorner.Parent = FloatingBubble

local BubbleStroke = Instance.new("UIStroke")
BubbleStroke.Thickness = 2.5
BubbleStroke.ZIndex = 31
BubbleStroke.Parent = FloatingBubble

local BubbleText = Instance.new("TextLabel")
BubbleText.Size = UDim2.new(1, 0, 1, 0)
BubbleText.BackgroundTransparency = 1
BubbleText.Text = "HUB"
BubbleText.Font = Enum.Font.FredokaOne
BubbleText.TextSize = 14
BubbleText.TextColor3 = Color3.fromRGB(255, 255, 255)
BubbleText.TextStrokeTransparency = 0.15
BubbleText.ZIndex = 32
BubbleText.Parent = FloatingBubble

-- Modal de Confirmación al pulsar X
local ConfirmBackdrop = Instance.new("Frame")
ConfirmBackdrop.Name = "ConfirmBackdrop"
ConfirmBackdrop.Size = UDim2.new(1, 0, 1, 0)
ConfirmBackdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
ConfirmBackdrop.BackgroundTransparency = 0.55
ConfirmBackdrop.BorderSizePixel = 0
ConfirmBackdrop.Visible = false
ConfirmBackdrop.Active = true
ConfirmBackdrop.ZIndex = 50
ConfirmBackdrop.Parent = ScreenGui

local ConfirmBox = Instance.new("Frame")
ConfirmBox.Name = "ConfirmBox"
ConfirmBox.Size = UDim2.new(0, 320, 0, 155)
ConfirmBox.Position = UDim2.new(0.5, -160, 0.5, -77)
ConfirmBox.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
ConfirmBox.BorderSizePixel = 0
ConfirmBox.ZIndex = 51
ConfirmBox.Parent = ConfirmBackdrop

local ConfirmCorner = Instance.new("UICorner")
ConfirmCorner.CornerRadius = UDim.new(0, 12)
ConfirmCorner.Parent = ConfirmBox

local ConfirmStroke = Instance.new("UIStroke")
ConfirmStroke.Thickness = 2.5
ConfirmStroke.Color = Color3.fromRGB(220, 45, 55)
ConfirmStroke.ZIndex = 52
ConfirmStroke.Parent = ConfirmBox

local ConfirmLabel = Instance.new("TextLabel")
ConfirmLabel.Size = UDim2.new(1, -24, 0, 74)
ConfirmLabel.Position = UDim2.new(0, 12, 0, 12)
ConfirmLabel.BackgroundTransparency = 1
ConfirmLabel.Text = "deseeas eliminar el script de la pantalla"
ConfirmLabel.Font = Enum.Font.GothamBold
ConfirmLabel.TextSize = 15
ConfirmLabel.TextWrapped = true
ConfirmLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
ConfirmLabel.ZIndex = 52
ConfirmLabel.Parent = ConfirmBox

local ConfirmYesBtn = Instance.new("TextButton")
ConfirmYesBtn.Name = "ConfirmButton"
ConfirmYesBtn.Size = UDim2.new(0, 130, 0, 38)
ConfirmYesBtn.Position = UDim2.new(0, 20, 1, -52)
ConfirmYesBtn.BackgroundColor3 = Color3.fromRGB(215, 45, 55)
ConfirmYesBtn.Text = "confirmar"
ConfirmYesBtn.Font = Enum.Font.GothamBold
ConfirmYesBtn.TextSize = 14
ConfirmYesBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ConfirmYesBtn.ZIndex = 55
ConfirmYesBtn.Parent = ConfirmBox

local YesCorner = Instance.new("UICorner")
YesCorner.CornerRadius = UDim.new(0, 8)
YesCorner.Parent = ConfirmYesBtn

local ConfirmNoBtn = Instance.new("TextButton")
ConfirmNoBtn.Name = "CancelButton"
ConfirmNoBtn.Size = UDim2.new(0, 130, 0, 38)
ConfirmNoBtn.Position = UDim2.new(1, -150, 1, -52)
ConfirmNoBtn.BackgroundColor3 = Color3.fromRGB(55, 60, 78)
ConfirmNoBtn.Text = "cancelar"
ConfirmNoBtn.Font = Enum.Font.GothamBold
ConfirmNoBtn.TextSize = 14
ConfirmNoBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ConfirmNoBtn.ZIndex = 55
ConfirmNoBtn.Parent = ConfirmBox

local NoCorner = Instance.new("UICorner")
NoCorner.CornerRadius = UDim.new(0, 8)
NoCorner.Parent = ConfirmNoBtn

-- Helper para crear botones Toggle
local function CreateToggle(titleText, configKey, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -6, 0, 44)
    Btn.BackgroundColor3 = Color3.fromRGB(24, 24, 34)
    Btn.BackgroundTransparency = 0.18
    Btn.Text = ""
    Btn.ZIndex = 12
    Btn.Parent = Container

    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 8)
    BtnCorner.Parent = Btn

    local BtnStroke = Instance.new("UIStroke")
    BtnStroke.Color = Color3.fromRGB(65, 65, 85)
    BtnStroke.Thickness = 1.5
    BtnStroke.ZIndex = 13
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
    Label.ZIndex = 13
    Label.Parent = Btn

    local Badge = Instance.new("TextLabel")
    Badge.Size = UDim2.new(0, 54, 0, 24)
    Badge.Position = UDim2.new(1, -66, 0.5, -12)
    Badge.BackgroundColor3 = Color3.fromRGB(185, 45, 45)
    Badge.Text = "OFF"
    Badge.Font = Enum.Font.GothamBold
    Badge.TextSize = 12
    Badge.TextColor3 = Color3.fromRGB(255, 255, 255)
    Badge.ZIndex = 13
    Badge.Parent = Btn

    local BadgeCorner = Instance.new("UICorner")
    BadgeCorner.CornerRadius = UDim.new(0, 6)
    BadgeCorner.Parent = Badge

    local lastToggle = 0
    local function toggleAction()
        local now = os.clock()
        if now - lastToggle < 0.15 then return end
        lastToggle = now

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
    end

    Btn.Activated:Connect(toggleAction)
end

-- Helper para Selector de Arma (Melee / Fruta)
local function CreateWeaponSelector()
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -6, 0, 44)
    Frame.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
    Frame.BackgroundTransparency = 0.18
    Frame.ZIndex = 12
    Frame.Parent = Container

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = Frame

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(65, 65, 85)
    Stroke.Thickness = 1.5
    Stroke.ZIndex = 13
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
    Label.ZIndex = 13
    Label.Parent = Frame

    local MeleeBtn = Instance.new("TextButton")
    MeleeBtn.Size = UDim2.new(0, 82, 0, 28)
    MeleeBtn.Position = UDim2.new(1, -176, 0.5, -14)
    MeleeBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 220)
    MeleeBtn.Text = "Melee"
    MeleeBtn.Font = Enum.Font.GothamBold
    MeleeBtn.TextSize = 13
    MeleeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    MeleeBtn.ZIndex = 14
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
    FruitBtn.ZIndex = 14
    FruitBtn.Parent = Frame

    local FCorner = Instance.new("UICorner")
    FCorner.CornerRadius = UDim.new(0, 6)
    FCorner.Parent = FruitBtn

    local function selectMelee()
        Config.WeaponType = "Melee"
        MeleeBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 220)
        MeleeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        FruitBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
        FruitBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
    end

    local function selectFruit()
        Config.WeaponType = "Blox Fruit"
        FruitBtn.BackgroundColor3 = Color3.fromRGB(165, 65, 220)
        FruitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        MeleeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
        MeleeBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
    end

    MeleeBtn.Activated:Connect(selectMelee)
    FruitBtn.Activated:Connect(selectFruit)
end
-- ==========================================
-- LÓGICA FUNCIONAL Y ANTI-ATASCO
-- ==========================================

local CurrentTween = nil

local function SetCharacterNoClip(state)
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = not state
        end
    end
end

local function EnsureHoverBodyVelocity(hrp)
    if not hrp then return end
    local bv = hrp:FindFirstChild("JeanHoverVelocity")
    if not bv then
        bv = Instance.new("BodyVelocity")
        bv.Name = "JeanHoverVelocity"
        bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bv.Velocity = Vector3.zero
        bv.Parent = hrp
    else
        bv.Velocity = Vector3.zero
    end
end

local function ClearHoverBodyVelocity()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local bv = hrp and hrp:FindFirstChild("JeanHoverVelocity")
    if bv then
        bv:Destroy()
    end
end

local function TweenTo(targetCFrame, speed)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    if CurrentTween then
        CurrentTween:Cancel()
    end

    SetCharacterNoClip(true)
    EnsureHoverBodyVelocity(hrp)

    local dist = (hrp.Position - targetCFrame.Position).Magnitude
    local duration = math.max(dist / (speed or 320), 0.12)
    local info = TweenInfo.new(duration, Enum.EasingStyle.Linear)
    CurrentTween = TweenService:Create(hrp, info, {CFrame = targetCFrame})
    CurrentTween:Play()
end

local function IsToolMatch(tool, toolTipType)
    if not tool:IsA("Tool") then return false end
    local nameLower = tool.Name:lower()
    local tip = tostring(tool.ToolTip or "")

    if toolTipType == "Blox Fruit" then
        return tip == "Blox Fruit" or string.find(nameLower, "fruit", 1, true) ~= nil or string.find(nameLower, "fruta", 1, true) ~= nil
    elseif toolTipType == "Melee" then
        if tip == "Melee" then return true end
        local keywords = { "combat", "step", "claw", "breath", "dragon", "godhuman", "electric", "water", "kung fu", "sanguine" }
        for _, kw in ipairs(keywords) do
            if string.find(nameLower, kw, 1, true) then
                return true
            end
        end
        return tip ~= "Blox Fruit" and tip ~= "Sword" and tip ~= "Gun" and nameLower ~= "rod" and string.find(nameLower, "rod", 1, true) == nil
    else
        return tip == toolTipType or string.find(nameLower, toolTipType:lower(), 1, true) ~= nil
    end
end

local function EquipToolByType(toolTipType)
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not char or not backpack then return nil end

    for _, tool in ipairs(char:GetChildren()) do
        if IsToolMatch(tool, toolTipType) then
            return tool
        end
    end

    for _, tool in ipairs(backpack:GetChildren()) do
        if IsToolMatch(tool, toolTipType) then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum:EquipTool(tool)
            end
            return tool
        end
    end

    return nil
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
                    while ScriptActive and Config.EspIslands and bb.Parent and adornee.Parent do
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
    while ScriptActive and task.wait(0.3) do
        if Config.AutoChests then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end

                local nearestChest = nil
                local shortestDist = math.huge

                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and string.find(obj.Name, "Chest", 1, true) and obj:FindFirstChild("TouchInterest") then
                        local d = (hrp.Position - obj.Position).Magnitude
                        if d < shortestDist then
                            shortestDist = d
                            nearestChest = obj
                        end
                    end
                end

                if nearestChest then
                    TweenTo(nearestChest.CFrame * CFrame.new(0, 3, 0), 340)
                    if shortestDist < 14 and firetouchinterest then
                        firetouchinterest(hrp, nearestChest, 0)
                        task.wait()
                        firetouchinterest(hrp, nearestChest, 1)
                    end
                end
            end)
        end
    end
end)

-- 3. AUTO FARM NIVEL
task.spawn(function()
    while ScriptActive and task.wait(0.12) do
        if Config.AutoFarm then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local enemies = workspace:FindFirstChild("Enemies")
                if not hrp or not enemies then return end

                SetCharacterNoClip(true)
                EnsureHoverBodyVelocity(hrp)

                local equippedTool = EquipToolByType(Config.WeaponType)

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

                    for _, otherMob in ipairs(enemies:GetChildren()) do
                        local oHum = otherMob:FindFirstChild("Humanoid")
                        local oHrp = otherMob:FindFirstChild("HumanoidRootPart")
                        if oHum and oHrp and oHum.Health > 0 then
                            if (oHrp.Position - targetPos.Position).Magnitude <= 220 then
                                oHrp.CFrame = targetPos * CFrame.new(0, 0, -2)
                                oHrp.CanCollide = false
                                oHum.WalkSpeed = 0
                            end
                        end
                    end

                    local safeHeightCFrame = CFrame.lookAt(
                        (targetPos * CFrame.new(0, 22, 0)).Position,
                        targetPos.Position
                    )

                    if (hrp.Position - safeHeightCFrame.Position).Magnitude > 28 then
                        TweenTo(safeHeightCFrame, 320)
                    else
                        if CurrentTween then
                            CurrentTween:Cancel()
                        end
                        hrp.CFrame = safeHeightCFrame
                        hrp.AssemblyLinearVelocity = Vector3.zero
                        hrp.AssemblyAngularVelocity = Vector3.zero
                    end

                    if equippedTool and equippedTool.Parent == char then
                        equippedTool:Activate()
                    end
                    VirtualUser:CaptureController()
                    VirtualUser:Button1Down(Vector2.new(640, 360))
                end
            end)
        else
            if CurrentTween then
                CurrentTween:Cancel()
                CurrentTween = nil
            end
            ClearHoverBodyVelocity()
            SetCharacterNoClip(false)
        end
    end
end)

-- 4. AUTO PESCA
task.spawn(function()
    while ScriptActive and task.wait(0.5) do
        if Config.AutoFish then
            pcall(function()
                local char = LocalPlayer.Character
                if not char then return end
                local rod = EquipToolByType("Rod")
                if rod and rod.Parent == char then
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
end)

CreateToggle("Auto Farm Nivel ⚔️", "AutoFarm", function(state)
    if not state then
        if CurrentTween then CurrentTween:Cancel() end
        ClearHoverBodyVelocity()
        SetCharacterNoClip(false)
    end
end)

CreateWeaponSelector()
CreateToggle("Auto Cofres 💰", "AutoChests")
CreateToggle("ESP Islas 🏝️", "EspIslands", function(state)
    UpdateIslandESP(state)
end)
CreateToggle("Auto Pesca 🎣", "AutoFish")

Container.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 12)

-- ==========================================
-- CONTROLES DE VENTANA (MINIMIZAR / BURBUJA TÁCTIL / CERRAR)
-- ==========================================

local function minimizeToBubble()
    ConfirmBackdrop.Visible = false
    MainFrame.Visible = false
    FloatingBubble.Visible = true
end

local function restoreFromBubble()
    FloatingBubble.Visible = false
    MainFrame.Visible = true
end

local function openCloseConfirm()
    ConfirmBackdrop.Visible = true
end

local function cancelCloseConfirm()
    ConfirmBackdrop.Visible = false
end

local function confirmDestroyScript()
    ScriptActive = false
    Config.AutoFarm = false
    Config.AutoChests = false
    Config.EspIslands = false
    Config.AutoFish = false
    UpdateIslandESP(false)
    if CurrentTween then
        CurrentTween:Cancel()
    end
    ClearHoverBodyVelocity()
    SetCharacterNoClip(false)
    if ScreenGui then
        ScreenGui:Destroy()
    end
end

-- Arrastre suave en burbuja que permite abrir al tocar sin arrastrar
local draggingBubble = false
local dragInputObj = nil
local dragStartPos = Vector3.zero
local bubbleStartPos = UDim2.new()
local movedDistance = 0

FloatingBubble.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingBubble = true
        dragInputObj = input
        dragStartPos = input.Position
        bubbleStartPos = FloatingBubble.Position
        movedDistance = 0
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if draggingBubble and input == dragInputObj then
        local delta = input.Position - dragStartPos
        movedDistance = math.max(movedDistance, delta.Magnitude)
        if movedDistance > 6 then
            FloatingBubble.Position = UDim2.new(
                bubbleStartPos.X.Scale,
                bubbleStartPos.X.Offset + delta.X,
                bubbleStartPos.Y.Scale,
                bubbleStartPos.Y.Offset + delta.Y
            )
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if draggingBubble and input == dragInputObj then
        draggingBubble = false
        local wasTap = movedDistance <= 6
        dragInputObj = nil
        if wasTap and FloatingBubble.Visible then
            restoreFromBubble()
        end
    end
end)

MinBtn.Activated:Connect(minimizeToBubble)
CloseBtn.Activated:Connect(openCloseConfirm)
ConfirmYesBtn.Activated:Connect(confirmDestroyScript)
ConfirmNoBtn.Activated:Connect(cancelCloseConfirm)

-- ==========================================
-- ANIMACIÓN ARCOÍRIS (BORDE, TÍTULO Y BURBUJA)
-- ==========================================

local hue = 0
local rainbowConn
rainbowConn = RunService.RenderStepped:Connect(function(dt)
    if not ScriptActive or not ScreenGui or not ScreenGui.Parent then
        if rainbowConn then rainbowConn:Disconnect() end
        return
    end
    hue = (hue + dt * 0.25) % 1
    local rainbowColor = Color3.fromHSV(hue, 0.9, 1)
    UIStroke.Color = rainbowColor
    TitleLabel.TextColor3 = rainbowColor
    BubbleStroke.Color = rainbowColor
end)

print("[JEAN HUB] Cargado correctamente.")
