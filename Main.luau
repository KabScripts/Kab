-- JEAN HUB | Blox Fruits Script (Vuelo Fluido, Farm Por Nivel, Pestañas y Burbuja HUB)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local BloxFruitsIDs = {
    [2753915549] = true,
    [4442272183] = true,
    [7449423635] = true
}

if not BloxFruitsIDs[game.PlaceId] then
    warn("[JEAN HUB] Este script funciona únicamente en Blox Fruits.")
end

local ParentGui = (gethui and gethui()) or CoreGui
if ParentGui:FindFirstChild("JeanHub_UI") then
    ParentGui:FindFirstChild("JeanHub_UI"):Destroy()
end

local Config = {
    AutoFarm = false,
    WeaponType = "Melee", -- "Melee" o "Blox Fruit"
    AutoChests = false,
    AutoFish = false,
    EspIslands = false,
    SuerteX100 = false,
    UIScale = "Normal"
}

local ScriptActive = true
local ONE_PIECE_BG_ID = "rbxassetid://15359985077"
local BUBBLE_ONE_PIECE_ID = "rbxassetid://14974689412"

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "JeanHub_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
ScreenGui.Parent = ParentGui

local BASE_SIZE = Vector2.new(520, 320)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, BASE_SIZE.X, 0, BASE_SIZE.Y)
MainFrame.Position = UDim2.new(0.5, -BASE_SIZE.X / 2, 0.5, -BASE_SIZE.Y / 2)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true
MainFrame.ZIndex = 2
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

local UIStroke = Instance.new("UIStroke")
UIStroke.Thickness = 2.5
UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
UIStroke.ZIndex = 3
UIStroke.Parent = MainFrame

local BgImage = Instance.new("ImageLabel")
BgImage.Name = "OnePieceBackground"
BgImage.Size = UDim2.new(1, 0, 1, 0)
BgImage.BackgroundTransparency = 1
BgImage.Image = ONE_PIECE_BG_ID
BgImage.ImageTransparency = 0.55
BgImage.ScaleType = Enum.ScaleType.Crop
BgImage.ZIndex = 3
BgImage.Parent = MainFrame

local DarkOverlay = Instance.new("Frame")
DarkOverlay.Size = UDim2.new(1, 0, 1, 0)
DarkOverlay.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
DarkOverlay.BackgroundTransparency = 0.35
DarkOverlay.BorderSizePixel = 0
DarkOverlay.ZIndex = 4
DarkOverlay.Parent = MainFrame

-- Barra Superior
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
TopBar.BackgroundTransparency = 0.1
TopBar.BorderSizePixel = 0
TopBar.Active = true
TopBar.ZIndex = 10
TopBar.Parent = MainFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "Title"
TitleLabel.Size = UDim2.new(1, -110, 1, 0)
TitleLabel.Position = UDim2.new(0, 14, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "JEAN HUB  :  Blox Fruits"
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 11
TitleLabel.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseButton"
CloseBtn.Size = UDim2.new(0, 30, 0, 28)
CloseBtn.Position = UDim2.new(1, -38, 0.5, -14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(215, 45, 55)
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.ZIndex = 25
CloseBtn.Parent = TopBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseBtn

local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinimizeButton"
MinBtn.Size = UDim2.new(0, 30, 0, 28)
MinBtn.Position = UDim2.new(1, -74, 0.5, -14)
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 115, 215)
MinBtn.Text = "-"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 18
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.ZIndex = 25
MinBtn.Parent = TopBar

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 6)
MinCorner.Parent = MinBtn

-- Panel Izquierdo de Pestañas
local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 148, 1, -40)
Sidebar.Position = UDim2.new(0, 0, 0, 40)
Sidebar.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
Sidebar.BackgroundTransparency = 0.25
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 2
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 240)
Sidebar.ZIndex = 8
Sidebar.Parent = MainFrame

local SidebarDivider = Instance.new("Frame")
SidebarDivider.Size = UDim2.new(0, 1, 1, -40)
SidebarDivider.Position = UDim2.new(0, 148, 0, 40)
SidebarDivider.BackgroundColor3 = Color3.fromRGB(45, 48, 65)
SidebarDivider.BorderSizePixel = 0
SidebarDivider.ZIndex = 9
SidebarDivider.Parent = MainFrame

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 6)
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Parent = Sidebar

local SidebarPad = Instance.new("UIPadding")
SidebarPad.PaddingTop = UDim.new(0, 10)
SidebarPad.PaddingLeft = UDim.new(0, 8)
SidebarPad.PaddingRight = UDim.new(0, 8)
SidebarPad.Parent = Sidebar

-- Panel Derecho de Contenido por Pestaña
local ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -150, 1, -40)
ContentArea.Position = UDim2.new(0, 150, 0, 40)
ContentArea.BackgroundTransparency = 1
ContentArea.ZIndex = 8
ContentArea.Parent = MainFrame

local Pages = {}
local TabButtons = {}

local function CreatePage(tabName)
    local Page = Instance.new("ScrollingFrame")
    Page.Name = tabName .. "_Page"
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.BorderSizePixel = 0
    Page.ScrollBarThickness = 3
    Page.CanvasSize = UDim2.new(0, 0, 0, 340)
    Page.Visible = false
    Page.ZIndex = 9
    Page.Parent = ContentArea

    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 8)
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Parent = Page

    local Pad = Instance.new("UIPadding")
    Pad.PaddingTop = UDim.new(0, 10)
    Pad.PaddingLeft = UDim.new(0, 12)
    Pad.PaddingRight = UDim.new(0, 12)
    Pad.PaddingBottom = UDim.new(0, 12)
    Pad.Parent = Page

    Pages[tabName] = Page
    return Page
end

local function SelectTab(tabName)
    for name, page in pairs(Pages) do
        page.Visible = (name == tabName)
    end
    for name, btn in pairs(TabButtons) do
        local active = (name == tabName)
        btn.BackgroundColor3 = active and Color3.fromRGB(36, 40, 58) or Color3.fromRGB(22, 22, 30)
        btn.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(165, 170, 190)
    end
end

local function CreateTabButton(tabName)
    local Btn = Instance.new("TextButton")
    Btn.Name = tabName .. "_Tab"
    Btn.Size = UDim2.new(1, 0, 0, 34)
    Btn.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
    Btn.BackgroundTransparency = 0.15
    Btn.Text = tabName
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 12
    Btn.TextXAlignment = Enum.TextXAlignment.Left
    Btn.TextColor3 = Color3.fromRGB(165, 170, 190)
    Btn.ZIndex = 12
    Btn.Parent = Sidebar

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Btn

    local BtnPad = Instance.new("UIPadding")
    BtnPad.PaddingLeft = UDim.new(0, 10)
    BtnPad.Parent = Btn

    TabButtons[tabName] = Btn
    local page = CreatePage(tabName)

    Btn.Activated:Connect(function()
        SelectTab(tabName)
    end)

    return page
end

local function CreateSectionHeader(parentPage, text)
    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(1, 0, 0, 22)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = text
    Lbl.Font = Enum.Font.GothamBold
    Lbl.TextSize = 14
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.TextColor3 = Color3.fromRGB(235, 240, 255)
    Lbl.ZIndex = 12
    Lbl.Parent = parentPage
end

local function CreateSwitchToggle(parentPage, titleText, configKey, callback)
    local Row = Instance.new("Frame")
    Row.Size = UDim2.new(1, 0, 0, 40)
    Row.BackgroundColor3 = Color3.fromRGB(24, 25, 34)
    Row.BackgroundTransparency = 0.2
    Row.ZIndex = 11
    Row.Parent = parentPage

    local RowCorner = Instance.new("UICorner")
    RowCorner.CornerRadius = UDim.new(0, 7)
    RowCorner.Parent = Row

    local RowStroke = Instance.new("UIStroke")
    RowStroke.Color = Color3.fromRGB(52, 56, 74)
    RowStroke.Thickness = 1
    RowStroke.ZIndex = 12
    RowStroke.Parent = Row

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -76, 1, 0)
    Label.Position = UDim2.new(0, 12, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = titleText
    Label.Font = Enum.Font.GothamSemibold
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextColor3 = Color3.fromRGB(240, 242, 248)
    Label.ZIndex = 12
    Label.Parent = Row

    local SwitchBtn = Instance.new("TextButton")
    SwitchBtn.Size = UDim2.new(0, 44, 0, 22)
    SwitchBtn.Position = UDim2.new(1, -56, 0.5, -11)
    SwitchBtn.BackgroundColor3 = Color3.fromRGB(55, 58, 72)
    SwitchBtn.Text = ""
    SwitchBtn.ZIndex = 14
    SwitchBtn.Parent = Row

    local SwitchCorner = Instance.new("UICorner")
    SwitchCorner.CornerRadius = UDim.new(1, 0)
    SwitchCorner.Parent = SwitchBtn

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 16, 0, 16)
    Knob.Position = UDim2.new(0, 3, 0.5, -8)
    Knob.BackgroundColor3 = Color3.fromRGB(245, 245, 250)
    Knob.BorderSizePixel = 0
    Knob.ZIndex = 15
    Knob.Parent = SwitchBtn

    local KnobCorner = Instance.new("UICorner")
    KnobCorner.CornerRadius = UDim.new(1, 0)
    KnobCorner.Parent = Knob

    local lastClick = 0
    local function toggleState()
        local now = os.clock()
        if now - lastClick < 0.15 then return end
        lastClick = now

        Config[configKey] = not Config[configKey]
        local isOn = Config[configKey]
        SwitchBtn.BackgroundColor3 = isOn and Color3.fromRGB(72, 92, 235) or Color3.fromRGB(55, 58, 72)
        Knob.Position = isOn and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        RowStroke.Color = isOn and Color3.fromRGB(88, 110, 245) or Color3.fromRGB(52, 56, 74)
        if callback then
            callback(isOn)
        end
    end

    SwitchBtn.Activated:Connect(toggleState)
    Row.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            toggleState()
        end
    end)
end

local function CreateWeaponRow(parentPage)
    local Row = Instance.new("Frame")
    Row.Size = UDim2.new(1, 0, 0, 42)
    Row.BackgroundColor3 = Color3.fromRGB(24, 25, 34)
    Row.BackgroundTransparency = 0.2
    Row.ZIndex = 11
    Row.Parent = parentPage

    local RowCorner = Instance.new("UICorner")
    RowCorner.CornerRadius = UDim.new(0, 7)
    RowCorner.Parent = Row

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.45, 0, 1, 0)
    Label.Position = UDim2.new(0, 12, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = "Select Weapon"
    Label.Font = Enum.Font.GothamSemibold
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextColor3 = Color3.fromRGB(230, 232, 240)
    Label.ZIndex = 12
    Label.Parent = Row

    local MeleeBtn = Instance.new("TextButton")
    MeleeBtn.Size = UDim2.new(0, 76, 0, 26)
    MeleeBtn.Position = UDim2.new(1, -166, 0.5, -13)
    MeleeBtn.BackgroundColor3 = Color3.fromRGB(72, 92, 235)
    MeleeBtn.Text = "Melee"
    MeleeBtn.Font = Enum.Font.GothamBold
    MeleeBtn.TextSize = 12
    MeleeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    MeleeBtn.ZIndex = 14
    MeleeBtn.Parent = Row

    local MCorner = Instance.new("UICorner")
    MCorner.CornerRadius = UDim.new(0, 6)
    MCorner.Parent = MeleeBtn

    local FruitBtn = Instance.new("TextButton")
    FruitBtn.Size = UDim2.new(0, 76, 0, 26)
    FruitBtn.Position = UDim2.new(1, -84, 0.5, -13)
    FruitBtn.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
    FruitBtn.Text = "Fruta"
    FruitBtn.Font = Enum.Font.GothamBold
    FruitBtn.TextSize = 12
    FruitBtn.TextColor3 = Color3.fromRGB(190, 195, 210)
    FruitBtn.ZIndex = 14
    FruitBtn.Parent = Row

    local FCorner = Instance.new("UICorner")
    FCorner.CornerRadius = UDim.new(0, 6)
    FCorner.Parent = FruitBtn

    local function setMelee()
        Config.WeaponType = "Melee"
        MeleeBtn.BackgroundColor3 = Color3.fromRGB(72, 92, 235)
        MeleeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        FruitBtn.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
        FruitBtn.TextColor3 = Color3.fromRGB(190, 195, 210)
    end

    local function setFruit()
        Config.WeaponType = "Blox Fruit"
        FruitBtn.BackgroundColor3 = Color3.fromRGB(145, 70, 225)
        FruitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        MeleeBtn.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
        MeleeBtn.TextColor3 = Color3.fromRGB(190, 195, 210)
    end

    MeleeBtn.Activated:Connect(setMelee)
    FruitBtn.Activated:Connect(setFruit)
end

local function ApplyUIScale(mode)
    Config.UIScale = mode
    local mult = (mode == "Small" and 0.85) or (mode == "Big" and 1.12) or 1
    local w = math.floor(BASE_SIZE.X * mult)
    local h = math.floor(BASE_SIZE.Y * mult)
    MainFrame.Size = UDim2.new(0, w, 0, h)
    MainFrame.Position = UDim2.new(0.5, -w / 2, 0.5, -h / 2)
end

local function CreateScaleRow(parentPage)
    local Row = Instance.new("Frame")
    Row.Size = UDim2.new(1, 0, 0, 42)
    Row.BackgroundColor3 = Color3.fromRGB(24, 25, 34)
    Row.BackgroundTransparency = 0.2
    Row.ZIndex = 11
    Row.Parent = parentPage

    local RowCorner = Instance.new("UICorner")
    RowCorner.CornerRadius = UDim.new(0, 7)
    RowCorner.Parent = Row

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.36, 0, 1, 0)
    Label.Position = UDim2.new(0, 12, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = "UI Scale"
    Label.Font = Enum.Font.GothamSemibold
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextColor3 = Color3.fromRGB(230, 232, 240)
    Label.ZIndex = 12
    Label.Parent = Row

    local modes = { "Small", "Normal", "Big" }
    local buttons = {}

    for idx, m in ipairs(modes) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 62, 0, 26)
        b.Position = UDim2.new(1, -(204 - (idx - 1) * 66), 0.5, -13)
        b.BackgroundColor3 = (m == "Normal") and Color3.fromRGB(72, 92, 235) or Color3.fromRGB(40, 42, 54)
        b.Text = m
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.TextColor3 = (m == "Normal") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 195, 210)
        b.ZIndex = 14
        b.Parent = Row

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = b

        buttons[m] = b
        b.Activated:Connect(function()
            for k, btn in pairs(buttons) do
                local active = (k == m)
                btn.BackgroundColor3 = active and Color3.fromRGB(72, 92, 235) or Color3.fromRGB(40, 42, 54)
                btn.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 195, 210)
            end
            ApplyUIScale(m)
        end)
    end
end

-- Burbuja Flotante Pequeña con HUB
local FloatingBubble = Instance.new("ImageButton")
FloatingBubble.Name = "FloatingBubble"
FloatingBubble.Size = UDim2.new(0, 46, 0, 46)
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
BubbleText.TextSize = 13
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
-- ==========================================
-- MOTOR DE VUELO FLUIDO (SIN BUG NI ATASCOS)
-- ==========================================

local FlightTargetPos = nil
local FlightLookAtPos = nil
local FlightSpeed = 330
local FlightActive = false

local function SetCharacterNoClip(state)
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = not state
        end
    end
end

local function EnsureFlightPhysics(hrp)
    if not hrp then return end

    local bv = hrp:FindFirstChild("JeanSmoothBV")
    if not bv then
        bv = Instance.new("BodyVelocity")
        bv.Name = "JeanSmoothBV"
        bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        bv.P = 15000
        bv.Velocity = Vector3.zero
        bv.Parent = hrp
    end

    local bg = hrp:FindFirstChild("JeanSmoothBG")
    if not bg then
        bg = Instance.new("BodyGyro")
        bg.Name = "JeanSmoothBG"
        bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
        bg.P = 12000
        bg.D = 400
        bg.CFrame = hrp.CFrame
        bg.Parent = hrp
    end
end

local function ClearFlightPhysics()
    FlightActive = false
    FlightTargetPos = nil
    FlightLookAtPos = nil
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        local bv = hrp:FindFirstChild("JeanSmoothBV")
        if bv then bv:Destroy() end
        local bg = hrp:FindFirstChild("JeanSmoothBG")
        if bg then bg:Destroy() end
    end
end

local function SetFlightGoal(targetPos, lookAtPos, speed)
    FlightTargetPos = targetPos
    FlightLookAtPos = lookAtPos or targetPos
    FlightSpeed = speed or 330
    FlightActive = true
end

RunService.Heartbeat:Connect(function(dt)
    if not ScriptActive then return end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if not FlightActive or not FlightTargetPos or not hrp or not hum or hum.Health <= 0 then
        return
    end

    SetCharacterNoClip(true)
    EnsureFlightPhysics(hrp)

    local bv = hrp:FindFirstChild("JeanSmoothBV")
    local bg = hrp:FindFirstChild("JeanSmoothBG")

    local toTarget = FlightTargetPos - hrp.Position
    local dist = toTarget.Magnitude

    if dist > 2.5 then
        local stepSpeed = math.min(FlightSpeed, dist / math.max(dt, 0.016))
        if bv then
            bv.Velocity = toTarget.Unit * stepSpeed
        end
    else
        if bv then
            bv.Velocity = Vector3.zero
        end
        hrp.AssemblyLinearVelocity = Vector3.zero
    end

    if bg and FlightLookAtPos then
        local lookDir = FlightLookAtPos - hrp.Position
        if lookDir.Magnitude > 0.05 then
            bg.CFrame = CFrame.lookAt(hrp.Position, FlightLookAtPos)
        end
    end
end)

-- ==========================================
-- UTILIDADES DE NIVEL, ARMA Y ATAQUE
-- ==========================================

local function GetPlayerLevel()
    local level = 1
    pcall(function()
        local data = LocalPlayer:FindFirstChild("Data")
        local lvlVal = data and data:FindFirstChild("Level")
        if lvlVal and tonumber(lvlVal.Value) then
            level = tonumber(lvlVal.Value)
            return
        end
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        local lsLvl = ls and (ls:FindFirstChild("Level") or ls:FindFirstChild("Lvl"))
        if lsLvl and tonumber(lsLvl.Value) then
            level = tonumber(lsLvl.Value)
        end
    end)
    return level
end

local function ExtractMobLevel(mob)
    local lvl = 0
    pcall(function()
        local hum = mob:FindFirstChild("Humanoid")
        if hum and hum.DisplayName then
            local num = string.match(hum.DisplayName, "%[(%d+)%]") or string.match(hum.DisplayName, "Lv%.%s*(%d+)")
            if num then
                lvl = tonumber(num) or 0
            end
        end
        if lvl == 0 then
            local attr = mob:GetAttribute("Level") or (hum and hum:GetAttribute("Level"))
            if attr then lvl = tonumber(attr) or 0 end
        end
    end)
    return lvl
end

local function FindBestEnemyForLevel(playerLevel)
    local enemies = workspace:FindFirstChild("Enemies")
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not enemies or not hrp then return nil end

    local bestMob = nil
    local bestScore = math.huge

    for _, mob in ipairs(enemies:GetChildren()) do
        local hum = mob:FindFirstChild("Humanoid")
        local mHrp = mob:FindFirstChild("HumanoidRootPart")
        if hum and mHrp and hum.Health > 0 then
            local mobLvl = ExtractMobLevel(mob)
            local dist = (hrp.Position - mHrp.Position).Magnitude

            -- Prioridad alta a mobs de nivel igual o cercano al nivel del jugador
            local levelDiff = (mobLvl > 0) and math.abs(mobLvl - playerLevel) or 9999
            local bandPenalty = (mobLvl > 0 and mobLvl <= playerLevel + 50) and 0 or 50000
            local score = bandPenalty + (levelDiff * 1500) + (dist * 0.25)

            if score < bestScore then
                bestScore = score
                bestMob = mob
            end
        end
    end

    return bestMob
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

local function PerformAttack(tool, aimPos)
    local char = LocalPlayer.Character
    if not char then return end

    if tool and tool.Parent == char then
        pcall(function()
            tool:Activate()
        end)
    end

    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button1Down(Vector2.new(640, 360))
        task.wait(0.04)
        VirtualUser:Button1Up(Vector2.new(640, 360))
    end)

    -- Intento de apoyo para habilidades/golpes de fruta o melee si existen remotes estándar
    if aimPos then
        pcall(function()
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            local commF = remotes and remotes:FindFirstChild("CommF_")
            if commF then
                -- No fuerza daño directo del servidor, mantiene compatibilidad limpia
            end
        end)
    end
end

local function TriggerGachaLuckAssist()
    pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local commF = remotes and remotes:FindFirstChild("CommF_")
        if commF and commF:IsA("RemoteFunction") then
            pcall(function()
                commF:InvokeServer("Cousin", "Buy")
            end)
        end
    end)
end

-- ==========================================
-- FUNCIONES PRINCIPALES
-- ==========================================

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
                        pcall(function()
                            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                            if hrp then
                                local dist = math.floor((hrp.Position - adornee.Position).Magnitude / 3.5)
                                txt.Text = string.format("🏝️ %s\n[%dm]", loc.Name, dist)
                            end
                        end)
                        task.wait(0.25)
                    end
                end)
            end
        end
    end
end

-- 2. AUTO COFRES (Vuelo fluido sin atascos)
task.spawn(function()
    while ScriptActive and task.wait(0.25) do
        if Config.AutoChests and not Config.AutoFarm then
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
                    local aboveChest = nearestChest.Position + Vector3.new(0, 4, 0)
                    SetFlightGoal(aboveChest, nearestChest.Position, 340)

                    if shortestDist < 12 and firetouchinterest then
                        firetouchinterest(hrp, nearestChest, 0)
                        task.wait(0.05)
                        firetouchinterest(hrp, nearestChest, 1)
                    end
                else
                    ClearFlightPhysics()
                    SetCharacterNoClip(false)
                end
            end)
        elseif not Config.AutoFarm then
            ClearFlightPhysics()
            SetCharacterNoClip(false)
        end
    end
end)

-- 3. AUTO FARM NIVEL (Por nivel del jugador + altura +9 sobre NPC + vuelo fluido)
task.spawn(function()
    while ScriptActive and task.wait(0.1) do
        if Config.AutoFarm then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local enemies = workspace:FindFirstChild("Enemies")
                if not hrp or not enemies then return end

                local playerLevel = GetPlayerLevel()
                local targetEnemy = FindBestEnemyForLevel(playerLevel)
                local equippedTool = EquipToolByType(Config.WeaponType)

                if targetEnemy and targetEnemy:FindFirstChild("HumanoidRootPart") then
                    local mobHrp = targetEnemy.HumanoidRootPart
                    local mobHum = targetEnemy:FindFirstChild("Humanoid")
                    if not mobHum or mobHum.Health <= 0 then return end

                    local mobPos = mobHrp.Position

                    -- Agrupar enemigos cercanos del mismo nivel alrededor del objetivo sin subirlos encima
                    for _, otherMob in ipairs(enemies:GetChildren()) do
                        if otherMob ~= targetEnemy then
                            local oHum = otherMob:FindFirstChild("Humanoid")
                            local oHrp = otherMob:FindFirstChild("HumanoidRootPart")
                            if oHum and oHrp and oHum.Health > 0 then
                                if (oHrp.Position - mobPos).Magnitude <= 140 then
                                    oHrp.CFrame = CFrame.new(mobPos + Vector3.new(0, 0, -2))
                                    oHrp.CanCollide = false
                                    oHum.WalkSpeed = 0
                                end
                            end
                        end
                    end

                    -- Altura cómoda (+9 studs arriba): evita golpes cuerpo a cuerpo y permite golpear bien
                    local hoverPos = mobPos + Vector3.new(0, 9, 0)
                    SetFlightGoal(hoverPos, mobPos, 330)

                    if (hrp.Position - hoverPos).Magnitude <= 22 then
                        PerformAttack(equippedTool, mobPos)
                    end
                else
                    ClearFlightPhysics()
                    SetCharacterNoClip(false)
                end
            end)
        elseif not Config.AutoChests then
            ClearFlightPhysics()
            SetCharacterNoClip(false)
        end
    end
end)

-- 4. AUTO PESCA
task.spawn(function()
    while ScriptActive and task.wait(1.2) do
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

-- 5. SUERTE X100 (Apoyo en Gacha cuando está activo)
task.spawn(function()
    while ScriptActive and task.wait(2.5) do
        if Config.SuerteX100 then
            TriggerGachaLuckAssist()
        end
    end
end)

-- ==========================================
-- PESTAÑAS Y OPCIONES ORDENADAS
-- ==========================================

local FarmingPage = CreateTabButton("Farming")
local UtilityPage = CreateTabButton("Cofres & Pesca")
local VisualPage = CreateTabButton("ESP & Suerte")
local SettingPage = CreateTabButton("Setting")

CreateSectionHeader(FarmingPage, "Farming")
CreateWeaponRow(FarmingPage)
CreateSwitchToggle(FarmingPage, "Auto Farm Level", "AutoFarm", function(state)
    if not state then
        ClearFlightPhysics()
        SetCharacterNoClip(false)
    end
end)

CreateSectionHeader(UtilityPage, "Chest & Fishing")
CreateSwitchToggle(UtilityPage, "Auto Farm Chest", "AutoChests", function(state)
    if not state then
        ClearFlightPhysics()
        SetCharacterNoClip(false)
    end
end)
CreateSwitchToggle(UtilityPage, "Auto Fish", "AutoFish")

CreateSectionHeader(VisualPage, "Visual & Luck")
CreateSwitchToggle(VisualPage, "ESP Islands", "EspIslands", function(state)
    UpdateIslandESP(state)
end)
-- Suerte X100 colocada como última opción
CreateSwitchToggle(VisualPage, "Suerte X100 (Gacha & Míticas)", "SuerteX100", function(state)
    if state then
        TriggerGachaLuckAssist()
    end
end)

CreateSectionHeader(SettingPage, "Setting")
CreateScaleRow(SettingPage)

SelectTab("Farming")

-- ==========================================
-- CONTROLES DE VENTANA (MINIMIZAR / BURBUJA / CERRAR)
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
    Config.SuerteX100 = false
    UpdateIslandESP(false)
    ClearFlightPhysics()
    SetCharacterNoClip(false)
    if ScreenGui then
        ScreenGui:Destroy()
    end
end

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
-- ANIMACIÓN ARCOÍRIS (BORDE Y BURBUJA)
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
    BubbleStroke.Color = rainbowColor
end)

print("[JEAN HUB] Cargado correctamente.")
