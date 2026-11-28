local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local BloxFruitsIDs = {
    [2753915549] = 1,
    [4442272183] = 2,
    [7449423635] = 3
}

if not BloxFruitsIDs[game.PlaceId] then
    warn("[KAB HUB] Este script funciona únicamente en Blox Fruits.")
end

local ParentGui = (gethui and gethui()) or CoreGui
if ParentGui:FindFirstChild("KabHub_UI") then
    ParentGui:FindFirstChild("KabHub_UI"):Destroy()
end

local Config = {
    AutoFarm = false,
    WeaponType = "Combat",
    AutoChests = false,
    AutoFish = false,
    EspIslands = false,
    SuerteX100 = false,
    TeleportIslandActive = false,
    SelectedIslandName = nil,
    UIScale = "Normal"
}

local ScriptActive = true
local ONE_PIECE_BG_ID = "rbxassetid://15359985077"
local BUBBLE_ONE_PIECE_ID = "rbxassetid://14974689412"

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KabHub_UI"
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

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
TopBar.BackgroundTransparency = 0.12
TopBar.BorderSizePixel = 0
TopBar.Active = true
TopBar.ZIndex = 10
TopBar.Parent = MainFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "Title"
TitleLabel.Size = UDim2.new(1, -110, 1, 0)
TitleLabel.Position = UDim2.new(0, 14, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "KAB HUB  :  Blox Fruits"
TitleLabel.Font = Enum.Font.GothamBlack
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextStrokeTransparency = 0.25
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

local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 148, 1, -42)
Sidebar.Position = UDim2.new(0, 0, 0, 42)
Sidebar.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
Sidebar.BackgroundTransparency = 0.25
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 2
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 260)
Sidebar.ZIndex = 8
Sidebar.Parent = MainFrame

local SidebarDivider = Instance.new("Frame")
SidebarDivider.Size = UDim2.new(0, 1, 1, -42)
SidebarDivider.Position = UDim2.new(0, 148, 0, 42)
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

local ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -150, 1, -42)
ContentArea.Position = UDim2.new(0, 150, 0, 42)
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
    Page.CanvasSize = UDim2.new(0, 0, 0, 460)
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
    local function setVisual(isOn)
        SwitchBtn.BackgroundColor3 = isOn and Color3.fromRGB(72, 92, 235) or Color3.fromRGB(55, 58, 72)
        Knob.Position = isOn and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        RowStroke.Color = isOn and Color3.fromRGB(88, 110, 245) or Color3.fromRGB(52, 56, 74)
    end

    local function toggleState()
        local now = os.clock()
        if now - lastClick < 0.15 then return end
        lastClick = now

        Config[configKey] = not Config[configKey]
        local isOn = Config[configKey]
        setVisual(isOn)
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

    return {
        SetState = function(val)
            Config[configKey] = val
            setVisual(val)
        end
    }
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
    Label.Text = "Elegir Ataque"
    Label.Font = Enum.Font.GothamSemibold
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextColor3 = Color3.fromRGB(230, 232, 240)
    Label.ZIndex = 12
    Label.Parent = Row

    local CombatBtn = Instance.new("TextButton")
    CombatBtn.Size = UDim2.new(0, 76, 0, 26)
    CombatBtn.Position = UDim2.new(1, -166, 0.5, -13)
    CombatBtn.BackgroundColor3 = Color3.fromRGB(72, 92, 235)
    CombatBtn.Text = "Combate"
    CombatBtn.Font = Enum.Font.GothamBold
    CombatBtn.TextSize = 12
    CombatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CombatBtn.ZIndex = 14
    CombatBtn.Parent = Row

    local CCorner = Instance.new("UICorner")
    CCorner.CornerRadius = UDim.new(0, 6)
    CCorner.Parent = CombatBtn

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

    local function setCombat()
        Config.WeaponType = "Combat"
        CombatBtn.BackgroundColor3 = Color3.fromRGB(72, 92, 235)
        CombatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        FruitBtn.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
        FruitBtn.TextColor3 = Color3.fromRGB(190, 195, 210)
    end

    local function setFruit()
        Config.WeaponType = "Blox Fruit"
        FruitBtn.BackgroundColor3 = Color3.fromRGB(145, 70, 225)
        FruitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        CombatBtn.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
        CombatBtn.TextColor3 = Color3.fromRGB(190, 195, 210)
    end

    CombatBtn.Activated:Connect(setCombat)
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
    Label.Text = "Tamaño Menú"
    Label.Font = Enum.Font.GothamSemibold
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextColor3 = Color3.fromRGB(230, 232, 240)
    Label.ZIndex = 12
    Label.Parent = Row

    local options = {
        { key = "Small", label = "Pequeño" },
        { key = "Normal", label = "Normal" },
        { key = "Big", label = "Grande" }
    }
    local buttons = {}

    for idx, opt in ipairs(options) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 64, 0, 26)
        b.Position = UDim2.new(1, -(208 - (idx - 1) * 68), 0.5, -13)
        b.BackgroundColor3 = (opt.key == "Normal") and Color3.fromRGB(72, 92, 235) or Color3.fromRGB(40, 42, 54)
        b.Text = opt.label
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.TextColor3 = (opt.key == "Normal") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 195, 210)
        b.ZIndex = 14
        b.Parent = Row

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = b

        buttons[opt.key] = b
        b.Activated:Connect(function()
            for k, btn in pairs(buttons) do
                local active = (k == opt.key)
                btn.BackgroundColor3 = active and Color3.fromRGB(72, 92, 235) or Color3.fromRGB(40, 42, 54)
                btn.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 195, 210)
            end
            ApplyUIScale(opt.key)
        end)
    end
end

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
local WorldIslands = {
    [1] = {
        { name = "Isla Inicial (Pirata / Marina)", pos = Vector3.new(1050, 16, 1545) },
        { name = "Jungla", pos = Vector3.new(-1250, 12, 350) },
        { name = "Villa Pirata", pos = Vector3.new(-1140, 5, 3830) },
        { name = "Desierto", pos = Vector3.new(945, 21, 4375) },
        { name = "Villa Helada", pos = Vector3.new(1350, 87, -1325) },
        { name = "Fortaleza Marina", pos = Vector3.new(-4505, 21, 4260) },
        { name = "Islas del Cielo", pos = Vector3.new(-4895, 718, -2620) },
        { name = "Prisión", pos = Vector3.new(4855, 6, 735) },
        { name = "Coliseo", pos = Vector3.new(-1425, 8, -2725) },
        { name = "Villa Magma", pos = Vector3.new(-5230, 9, 8450) },
        { name = "Ciudad Submarina", pos = Vector3.new(61165, 19, 1565) },
        { name = "Ciudad Fuente", pos = Vector3.new(5130, 4, 4035) }
    },
    [2] = {
        { name = "Reino de Rosa", pos = Vector3.new(-395, 73, 299) },
        { name = "Café", pos = Vector3.new(-385, 74, 298) },
        { name = "Zona Verde", pos = Vector3.new(-2445, 73, -3210) },
        { name = "Cementerio", pos = Vector3.new(-5415, 49, -720) },
        { name = "Montaña Nevada", pos = Vector3.new(750, 402, -5270) },
        { name = "Caliente y Frío", pos = Vector3.new(-5675, 16, -5280) },
        { name = "Barco Maldito", pos = Vector3.new(923, 125, 32850) },
        { name = "Castillo de Hielo", pos = Vector3.new(5410, 402, -5960) },
        { name = "Isla Olvidada", pos = Vector3.new(-3035, 240, -10195) },
        { name = "Arena Oscura", pos = Vector3.new(3780, 15, -3495) }
    },
    [3] = {
        { name = "Ciudad Puerto", pos = Vector3.new(-290, 44, 5430) },
        { name = "Isla Hidra", pos = Vector3.new(5230, 605, 750) },
        { name = "Árbol Gigante", pos = Vector3.new(2280, 26, -6440) },
        { name = "Tortuga Flotante", pos = Vector3.new(-13235, 332, -7625) },
        { name = "Mansión", pos = Vector3.new(-12550, 337, -7425) },
        { name = "Castillo en el Mar", pos = Vector3.new(-5545, 314, -2950) },
        { name = "Castillo Embrujado", pos = Vector3.new(-9515, 142, 5535) },
        { name = "Mar de Dulces", pos = Vector3.new(-2025, 37, -12025) },
        { name = "Avanzada Tiki", pos = Vector3.new(-16220, 10, 430) }
    }
}

local function DetectCurrentSea()
    local foundSea = nil

    pcall(function()
        local pGui = LocalPlayer:FindFirstChild("PlayerGui")
        if pGui then
            for _, gui in ipairs(pGui:GetChildren()) do
                if gui:IsA("ScreenGui") then
                    for _, desc in ipairs(gui:GetDescendants()) do
                        if desc:IsA("TextLabel") and typeof(desc.Text) == "string" then
                            local t = desc.Text
                            if string.find(t, "Sea3", 1, true) or string.find(t, "Sea 3", 1, true) then
                                foundSea = 3
                                return
                            elseif string.find(t, "Sea2", 1, true) or string.find(t, "Sea 2", 1, true) then
                                foundSea = 2
                                return
                            elseif string.find(t, "Sea1", 1, true) or string.find(t, "Sea 1", 1, true) then
                                foundSea = 1
                                return
                            end
                        end
                    end
                end
            end
        end
    end)

    if foundSea then
        return foundSea
    end

    if BloxFruitsIDs[game.PlaceId] then
        return BloxFruitsIDs[game.PlaceId]
    end

    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp then
        if hrp.Position.Z > 15000 then
            return 2
        elseif hrp.Position.X < -8000 or hrp.Position.Z < -8500 then
            return 3
        end
    end

    return 1
end

-- Verifica que una posición pertenezca al mismo Sea en el que está el jugador
local function IsPositionInCurrentSea(pos, seaNum)
    if not pos then return false end
    if seaNum == 2 then
        return pos.Z > 15000 or (pos.X > -9000 and pos.X < 9000 and pos.Z > -12000 and pos.Z < 1000)
    elseif seaNum == 3 then
        return pos.X < -7500 or pos.Z < -8500 or (pos.X > -2000 and pos.X < 7000 and pos.Z > 0 and pos.Z < 9000)
    end
    return true
end

local FlightTargetPos = nil
local FlightLookAtPos = nil
local FlightSpeed = 420
local FlightActive = false
local LockAfterArrival = false
local HasArrived = false

local function SetCharacterNoClip(state)
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetChildren()) do
        if part:IsA("BasePart") then
            part.CanCollide = not state
        end
    end
end

local function EnsureFlightVelocity(hrp)
    if not hrp then return end
    local bv = hrp:FindFirstChild("KabSteadyBV")
    if not bv then
        bv = Instance.new("BodyVelocity")
        bv.Name = "KabSteadyBV"
        bv.MaxForce = Vector3.new(1e7, 1e7, 1e7)
        bv.P = 35000
        bv.Velocity = Vector3.zero
        bv.Parent = hrp
    end
end

local function ReleaseMovementLock()
    LockAfterArrival = false
    HasArrived = false
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = 16
        hum.JumpPower = 50
        hum.UseJumpPower = true
        hum.PlatformStand = false
    end
end

local function ClearFlightPhysics()
    FlightActive = false
    FlightTargetPos = nil
    FlightLookAtPos = nil
    ReleaseMovementLock()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        local bv = hrp:FindFirstChild("KabSteadyBV")
        if bv then bv:Destroy() end
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
end

local function SetFlightGoal(targetPos, lookAtPos, speed, lockOnArrival)
    FlightTargetPos = targetPos
    FlightLookAtPos = lookAtPos or targetPos
    FlightSpeed = speed or 420
    FlightActive = true
    LockAfterArrival = lockOnArrival and true or false
    HasArrived = false
end

RunService.Heartbeat:Connect(function()
    if not ScriptActive then return end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if not hrp or not hum or hum.Health <= 0 then
        return
    end

    if LockAfterArrival and Config.TeleportIslandActive and HasArrived then
        local bv = hrp:FindFirstChild("KabSteadyBV")
        if bv then bv:Destroy() end
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hum.WalkSpeed = 0
        hum.JumpPower = 0
        SetCharacterNoClip(false)
        return
    end

    if not FlightActive or not FlightTargetPos then
        return
    end

    SetCharacterNoClip(true)
    EnsureFlightVelocity(hrp)

    local bv = hrp:FindFirstChild("KabSteadyBV")
    local toTarget = FlightTargetPos - hrp.Position
    local dist = toTarget.Magnitude

    if FlightLookAtPos and (FlightLookAtPos - hrp.Position).Magnitude > 0.2 then
        hrp.CFrame = CFrame.lookAt(hrp.Position, FlightLookAtPos)
    end
    hrp.AssemblyAngularVelocity = Vector3.zero

    if dist > 2.2 then
        local speedNow = math.min(FlightSpeed, math.max(130, dist * 12))
        if bv then
            bv.Velocity = toTarget.Unit * speedNow
        end
    else
        if bv then
            bv.Velocity = Vector3.zero
        end
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        SetCharacterNoClip(false)

        if LockAfterArrival and Config.TeleportIslandActive then
            FlightActive = false
            HasArrived = true
            hum.WalkSpeed = 0
            hum.JumpPower = 0
        end
    end
end)

local function IsRodTool(tool)
    if not tool:IsA("Tool") then return false end
    local n = tool.Name:lower()
    local tip = tostring(tool.ToolTip or ""):lower()
    return string.find(n, "rod", 1, true) ~= nil
        or string.find(n, "fish", 1, true) ~= nil
        or string.find(n, "caña", 1, true) ~= nil
        or string.find(n, "pesca", 1, true) ~= nil
        or string.find(tip, "rod", 1, true) ~= nil
        or string.find(tip, "fish", 1, true) ~= nil
end

local function IsCombatStyleTool(tool)
    if not tool:IsA("Tool") then return false end
    local nameLower = tool.Name:lower()
    local tip = tostring(tool.ToolTip or ""):lower()

    if IsRodTool(tool) then return false end
    if tip == "blox fruit" or string.find(nameLower, "fruit", 1, true) or string.find(nameLower, "fruta", 1, true) then
        return false
    end
    if tip == "sword" or tip == "gun" then
        return false
    end
    return true
end

local function IsFruitTool(tool)
    if not tool:IsA("Tool") then return false end
    local nameLower = tool.Name:lower()
    local tip = tostring(tool.ToolTip or ""):lower()
    return tip == "blox fruit"
        or string.find(nameLower, "fruit", 1, true) ~= nil
        or string.find(nameLower, "fruta", 1, true) ~= nil
end

local function EquipCombatOrFruitTool(toolTipType)
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not backpack or not hum then return nil end

    local matchFn = (toolTipType == "Blox Fruit") and IsFruitTool or IsCombatStyleTool
    local candidates = {}

    for _, tool in ipairs(char:GetChildren()) do
        if matchFn(tool) then
            table.insert(candidates, tool)
        end
    end
    for _, tool in ipairs(backpack:GetChildren()) do
        if matchFn(tool) then
            table.insert(candidates, tool)
        end
    end

    if #candidates == 0 then
        return nil
    end

    table.sort(candidates, function(a, b)
        local slotA = tonumber(a:GetAttribute("Slot") or a:GetAttribute("HotbarSlot") or a:GetAttribute("Order")) or math.huge
        local slotB = tonumber(b:GetAttribute("Slot") or b:GetAttribute("HotbarSlot") or b:GetAttribute("Order")) or math.huge
        if slotA ~= slotB then
            return slotA < slotB
        end
        return tostring(a.Name) < tostring(b.Name)
    end)

    local chosen = candidates[1]
    if chosen.Parent ~= char then
        pcall(function()
            hum:EquipTool(chosen)
        end)
    end
    return chosen
end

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
    local lvl = nil
    pcall(function()
        local attr = mob:GetAttribute("Level") or mob:GetAttribute("Lvl")
        if attr and tonumber(attr) then
            lvl = tonumber(attr)
            return
        end
        local hum = mob:FindFirstChildOfClass("Humanoid")
        if hum then
            local hAttr = hum:GetAttribute("Level") or hum:GetAttribute("Lvl")
            if hAttr and tonumber(hAttr) then
                lvl = tonumber(hAttr)
                return
            end
            if hum.DisplayName then
                local num = string.match(hum.DisplayName, "%[(%d+)%]")
                    or string.match(hum.DisplayName, "Lv%.%s*(%d+)")
                    or string.match(hum.DisplayName, "Nivel%s*(%d+)")
                if num then
                    lvl = tonumber(num)
                end
            end
        end
        local head = mob:FindFirstChild("Head")
        if head and not lvl then
            for _, desc in ipairs(head:GetDescendants()) do
                if desc:IsA("TextLabel") and typeof(desc.Text) == "string" then
                    local num = string.match(desc.Text, "%[(%d+)%]")
                        or string.match(desc.Text, "Lv%.%s*(%d+)")
                        or string.match(desc.Text, "Nivel%s*(%d+)")
                    if num then
                        lvl = tonumber(num)
                        break
                    end
                end
            end
        end
    end)
    return lvl
end

-- Busca el NPC enemigo acorde al nivel del personaje en el Sea actual, sin límite de distancia en ese Sea
local function FindEnemyMatchingPlayerLevel(hrp)
    if not hrp then return nil end
    local playerLevel = GetPlayerLevel()
    local currentSea = DetectCurrentSea()

    local bestExactOrClosest = nil
    local bestDiff = math.huge
    local bestDistAtSameDiff = math.huge

    local enemiesFolder = workspace:FindFirstChild("Enemies")
    local scanList = {}

    if enemiesFolder then
        for _, obj in ipairs(enemiesFolder:GetChildren()) do
            table.insert(scanList, obj)
        end
    end

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= LocalPlayer.Character then
            table.insert(scanList, obj)
        end
    end

    for _, obj in ipairs(scanList) do
        if obj:IsA("Model") and obj ~= LocalPlayer.Character and not Players:GetPlayerFromCharacter(obj) then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local mHrp = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
            if hum and mHrp and hum.Health > 0 and IsPositionInCurrentSea(mHrp.Position, currentSea) then
                local mobLvl = ExtractMobLevel(obj)
                local dist = (hrp.Position - mHrp.Position).Magnitude

                -- Si el enemigo tiene nivel detectado, prioriza el que coincida o esté más cerca del nivel del jugador (alcance ilimitado en el Sea actual)
                local diff = (mobLvl ~= nil) and math.abs(playerLevel - mobLvl) or 999999
                if diff < bestDiff or (diff == bestDiff and dist < bestDistAtSameDiff) then
                    bestDiff = diff
                    bestDistAtSameDiff = dist
                    bestExactOrClosest = {
                        model = obj,
                        hrp = mHrp,
                        hum = hum,
                        level = mobLvl
                    }
                end
            end
        end
    end

    return bestExactOrClosest
end

local function HasActiveQuest()
    local active = false
    pcall(function()
        local pGui = LocalPlayer:FindFirstChild("PlayerGui")
        local mainGui = pGui and pGui:FindFirstChild("Main")
        local questFrame = mainGui and mainGui:FindFirstChild("Quest")
        if questFrame and questFrame.Visible then
            active = true
        end
    end)
    return active
end

local lastQuestAttempt = 0
local function EnsureQuestAccepted(hrp, target)
    if HasActiveQuest() then return true end
    if not target or not target.hrp then return true end

    local now = os.clock()
    if now - lastQuestAttempt < 1.2 then return false end
    lastQuestAttempt = now

    local currentSea = DetectCurrentSea()
    local mobPos = target.hrp.Position
    local npcsFolder = workspace:FindFirstChild("NPCs")
    local bestQuestNpcPart = nil
    local bestQuestDist = math.huge

    if npcsFolder then
        for _, npc in ipairs(npcsFolder:GetChildren()) do
            local nLower = npc.Name:lower()
            if string.find(nLower, "quest", 1, true) or string.find(nLower, "mision", 1, true) or string.find(nLower, "giver", 1, true) then
                local part = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChildWhichIsA("BasePart")
                if part and IsPositionInCurrentSea(part.Position, currentSea) then
                    local d = (part.Position - mobPos).Magnitude
                    if d < bestQuestDist then
                        bestQuestDist = d
                        bestQuestNpcPart = part
                    end
                end
            end
        end
    end

    -- Si hay un NPC de misión del nivel/zona en este Sea, vuela hacia él para tomar la misión
    if bestQuestNpcPart and (hrp.Position - bestQuestNpcPart.Position).Magnitude > 10 then
        SetFlightGoal(bestQuestNpcPart.Position + Vector3.new(0, 3.5, 3.5), bestQuestNpcPart.Position, 420, false)
        return false
    end

    pcall(function()
        if bestQuestNpcPart and bestQuestNpcPart.Parent then
            local prompt = bestQuestNpcPart.Parent:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt and fireproximityprompt then
                fireproximityprompt(prompt)
            end
            local cd = bestQuestNpcPart.Parent:FindFirstChildWhichIsA("ClickDetector", true)
            if cd and fireclickdetector then
                fireclickdetector(cd)
            end
        end
    end)

    pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local commF = remotes and remotes:FindFirstChild("CommF_")
        if commF and commF:IsA("RemoteFunction") then
            local cleanMobName = tostring(target.model.Name):gsub("%s*%[.-%]", ""):gsub("^%s+", ""):gsub("%s+$", "")
            for qNum = 1, 4 do
                commF:InvokeServer("StartQuest", cleanMobName .. "Quest", qNum)
            end
        end
    end)

    return true
end

local function AimAtWorldPosition(worldPos)
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam and VirtualInputManager then
            local screenPos, onScreen = cam:WorldToViewportPoint(worldPos)
            if onScreen then
                VirtualInputManager:SendMouseMoveEvent(screenPos.X, screenPos.Y, game)
                return screenPos.X, screenPos.Y
            end
        end
    end)
    return 600, 400
end

local skillIndex = 1
local skillKeys = { Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V }
local lastAttackTick = 0
local lastSkillTick = 0

local function AttackEnemy(tool, targetPos, isFruitMode)
    local now = os.clock()
    if now - lastAttackTick < 0.14 then return end
    lastAttackTick = now

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not hrp then return end

    hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(targetPos.X, hrp.Position.Y, targetPos.Z))
    local mx, my = AimAtWorldPosition(targetPos)

    if tool and tool.Parent == char then
        pcall(function()
            tool:Activate()
        end)
    end

    pcall(function()
        if VirtualInputManager then
            VirtualInputManager:SendMouseButtonEvent(mx, my, 0, true, game, 1)
            task.wait(0.02)
            VirtualInputManager:SendMouseButtonEvent(mx, my, 0, false, game, 1)
        end
    end)

    if (now - lastSkillTick >= 1.15) then
        lastSkillTick = now
        local keyCode = skillKeys[skillIndex]
        skillIndex = (skillIndex % #skillKeys) + 1
        AimAtWorldPosition(targetPos)
        pcall(function()
            if VirtualInputManager then
                VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
                task.wait(0.03)
                VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
            end
        end)
    end
end

local function CollectNearbyPickups(hrp)
    if not hrp then return end
    pcall(function()
        for _, child in ipairs(workspace:GetDescendants()) do
            if child:IsA("BasePart") and child:FindFirstChild("TouchInterest") then
                if (hrp.Position - child.Position).Magnitude < 35 then
                    if firetouchinterest then
                        firetouchinterest(hrp, child, 0)
                        firetouchinterest(hrp, child, 1)
                    end
                end
            end
        end
    end)
end

local function FindNearestChest(hrp)
    if not hrp then return nil end
    local currentSea = DetectCurrentSea()
    local bestPart = nil
    local bestDist = math.huge

    for _, desc in ipairs(workspace:GetDescendants()) do
        if desc:IsA("BasePart") and IsPositionInCurrentSea(desc.Position, currentSea) then
            local nameLower = desc.Name:lower()
            local parentName = desc.Parent and desc.Parent.Name:lower() or ""
            if (string.find(nameLower, "chest", 1, true) or string.find(parentName, "chest", 1, true))
                and (desc:FindFirstChild("TouchInterest") or desc:FindFirstChildWhichIsA("ClickDetector")) then
                local d = (hrp.Position - desc.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestPart = desc
                end
            end
        end
    end

    return bestPart, bestDist
end

local function EquipFishingRod()
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not backpack or not hum then return nil end

    for _, tool in ipairs(char:GetChildren()) do
        if IsRodTool(tool) then
            return tool
        end
    end

    for _, tool in ipairs(backpack:GetChildren()) do
        if IsRodTool(tool) then
            pcall(function()
                hum:EquipTool(tool)
            end)
            task.wait(0.2)
            for _, equipped in ipairs(char:GetChildren()) do
                if IsRodTool(equipped) then
                    return equipped
                end
            end
            return tool
        end
    end

    return nil
end

local function TriggerGachaLuckAssist()
    pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local commF = remotes and remotes:FindFirstChild("CommF_")
        if commF and commF:IsA("RemoteFunction") then
            commF:InvokeServer("Cousin", "Buy")
        end
    end)
end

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
                bb.Name = "KabIslandESP"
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
                        task.wait(0.4)
                    end
                end)
            end
        end
    end
end

local function FindIslandByName(seaNum, islandName)
    local list = WorldIslands[seaNum] or WorldIslands[1]
    for _, item in ipairs(list) do
        if item.name == islandName then
            return item
        end
    end
    return list[1]
end

local function GetLandingSpotForIsland(islandItem)
    local basePos = islandItem.pos
    local rayOrigin = Vector3.new(basePos.X, basePos.Y + 120, basePos.Z)
    local rayDir = Vector3.new(0, -250, 0)

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    if LocalPlayer.Character then
        params.FilterDescendantsInstances = { LocalPlayer.Character }
    end

    local result = workspace:Raycast(rayOrigin, rayDir, params)
    if result then
        return Vector3.new(basePos.X, result.Position.Y + 3.5, basePos.Z)
    end
    return Vector3.new(basePos.X, basePos.Y + 3.5, basePos.Z)
end

-- Auto Farm Nivel: busca el NPC acorde al nivel del personaje en el Sea actual (sin límite de alcance en ese Sea) y toma su misión
task.spawn(function()
    while ScriptActive and task.wait(0.08) do
        if Config.AutoFarm and not Config.TeleportIslandActive then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not hrp or not hum or hum.Health <= 0 then return end

                CollectNearbyPickups(hrp)
                local equippedTool = EquipCombatOrFruitTool(Config.WeaponType)
                local target = FindEnemyMatchingPlayerLevel(hrp)

                if target and target.hrp and target.hum and target.hum.Health > 0 then
                    local questReady = EnsureQuestAccepted(hrp, target)
                    if not questReady then return end

                    local mobPos = target.hrp.Position
                    local aboveNpcPos = Vector3.new(mobPos.X, mobPos.Y + 6.0, mobPos.Z)
                    SetFlightGoal(aboveNpcPos, mobPos, 430, false)

                    local horizDist = (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(mobPos.X, 0, mobPos.Z)).Magnitude
                    local vertDist = math.abs(hrp.Position.Y - mobPos.Y)
                    if horizDist <= 15 and vertDist <= 13 then
                        AttackEnemy(equippedTool, mobPos, Config.WeaponType == "Blox Fruit")
                    end
                elseif not Config.AutoChests and not Config.AutoFish then
                    ClearFlightPhysics()
                    SetCharacterNoClip(false)
                end
            end)
        elseif not Config.AutoChests and not Config.AutoFish and not Config.TeleportIslandActive then
            ClearFlightPhysics()
            SetCharacterNoClip(false)
        end
    end
end)

-- Auto Cofres
task.spawn(function()
    while ScriptActive and task.wait(0.25) do
        if Config.AutoChests and not Config.TeleportIslandActive then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not hrp or not hum or hum.Health <= 0 then return end

                CollectNearbyPickups(hrp)
                local chestPart, dist = FindNearestChest(hrp)

                if chestPart then
                    local goalPos = chestPart.Position + Vector3.new(0, 3.0, 0)
                    SetFlightGoal(goalPos, chestPart.Position, 380, false)

                    if dist and dist <= 14 then
                        if firetouchinterest then
                            firetouchinterest(hrp, chestPart, 0)
                            firetouchinterest(hrp, chestPart, 1)
                        end
                        local cd = chestPart:FindFirstChildWhichIsA("ClickDetector") or (chestPart.Parent and chestPart.Parent:FindFirstChildWhichIsA("ClickDetector"))
                        if cd and fireclickdetector then
                            fireclickdetector(cd)
                        end
                    end
                elseif not Config.AutoFarm and not Config.AutoFish then
                    ClearFlightPhysics()
                    SetCharacterNoClip(false)
                end
            end)
        elseif not Config.AutoFarm and not Config.AutoFish and not Config.TeleportIslandActive then
            ClearFlightPhysics()
            SetCharacterNoClip(false)
        end
    end
end)

-- Auto Pesca
task.spawn(function()
    while ScriptActive and task.wait(0.5) do
        if Config.AutoFish and not Config.TeleportIslandActive then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not char or not hrp or not hum or hum.Health <= 0 then return end

                local rod = EquipFishingRod()
                if not rod then return end

                local waterAimWorld = hrp.Position + (hrp.CFrame.LookVector * 14) + Vector3.new(0, -4, 0)
                hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(waterAimWorld.X, hrp.Position.Y, waterAimWorld.Z))
                local wx, wy = AimAtWorldPosition(waterAimWorld)

                if rod.Parent == char then
                    pcall(function()
                        rod:Activate()
                    end)
                    if VirtualInputManager then
                        VirtualInputManager:SendMouseButtonEvent(wx, wy, 0, true, game, 1)
                        task.wait(0.05)
                        VirtualInputManager:SendMouseButtonEvent(wx, wy, 0, false, game, 1)
                    end
                end

                task.wait(2.2)

                if rod.Parent == char then
                    pcall(function()
                        rod:Activate()
                    end)
                    if VirtualInputManager then
                        VirtualInputManager:SendMouseButtonEvent(wx, wy, 0, true, game, 1)
                        task.wait(0.05)
                        VirtualInputManager:SendMouseButtonEvent(wx, wy, 0, false, game, 1)
                    end
                end

                CollectNearbyPickups(hrp)
            end)
        end
    end
end)

-- Suerte X100
task.spawn(function()
    while ScriptActive and task.wait(3) do
        if Config.SuerteX100 then
            TriggerGachaLuckAssist()
        end
    end
end)

local FarmingPage = CreateTabButton("Farmeo")
local UtilityPage = CreateTabButton("Cofres y Pesca")
local TeleportPage = CreateTabButton("Teleport")
local VisualPage = CreateTabButton("ESP y Suerte")
local SettingPage = CreateTabButton("Ajustes")

CreateSectionHeader(FarmingPage, "Farmeo")
CreateWeaponRow(FarmingPage)
local autoFarmToggle = CreateSwitchToggle(FarmingPage, "Auto Farm Nivel", "AutoFarm", function(state)
    if not state and not Config.AutoChests and not Config.AutoFish and not Config.TeleportIslandActive then
        ClearFlightPhysics()
        SetCharacterNoClip(false)
    end
end)

CreateSectionHeader(UtilityPage, "Cofres y Pesca")
local autoChestsToggle = CreateSwitchToggle(UtilityPage, "Auto Cofres", "AutoChests", function(state)
    if not state and not Config.AutoFarm and not Config.AutoFish and not Config.TeleportIslandActive then
        ClearFlightPhysics()
        SetCharacterNoClip(false)
    end
end)
local autoFishToggle = CreateSwitchToggle(UtilityPage, "Auto Pesca", "AutoFish", function(state)
    if not state and not Config.AutoFarm and not Config.AutoChests and not Config.TeleportIslandActive then
        ClearFlightPhysics()
        SetCharacterNoClip(false)
    end
end)

CreateSectionHeader(TeleportPage, "Teleport")

local currentSea = DetectCurrentSea()
local seaIslandList = WorldIslands[currentSea] or WorldIslands[1]
Config.SelectedIslandName = seaIslandList[1].name

local IslandHeaderRow = Instance.new("Frame")
IslandHeaderRow.Size = UDim2.new(1, 0, 0, 40)
IslandHeaderRow.BackgroundColor3 = Color3.fromRGB(24, 25, 34)
IslandHeaderRow.BackgroundTransparency = 0.2
IslandHeaderRow.ZIndex = 11
IslandHeaderRow.Parent = TeleportPage

local IHCorner = Instance.new("UICorner")
IHCorner.CornerRadius = UDim.new(0, 7)
IHCorner.Parent = IslandHeaderRow

local IHStroke = Instance.new("UIStroke")
IHStroke.Color = Color3.fromRGB(52, 56, 74)
IHStroke.Thickness = 1
IHStroke.ZIndex = 12
IHStroke.Parent = IslandHeaderRow

local IslandTitleLbl = Instance.new("TextLabel")
IslandTitleLbl.Size = UDim2.new(0.45, 0, 1, 0)
IslandTitleLbl.Position = UDim2.new(0, 12, 0, 0)
IslandTitleLbl.BackgroundTransparency = 1
IslandTitleLbl.Text = "Islas (Sea " .. tostring(currentSea) .. ")"
IslandTitleLbl.Font = Enum.Font.GothamSemibold
IslandTitleLbl.TextSize = 13
IslandTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
IslandTitleLbl.TextColor3 = Color3.fromRGB(240, 242, 248)
IslandTitleLbl.ZIndex = 12
IslandTitleLbl.Parent = IslandHeaderRow

local SelectedIslandBadge = Instance.new("TextButton")
SelectedIslandBadge.Size = UDim2.new(0, 146, 0, 26)
SelectedIslandBadge.Position = UDim2.new(1, -184, 0.5, -13)
SelectedIslandBadge.BackgroundColor3 = Color3.fromRGB(34, 38, 52)
SelectedIslandBadge.Text = Config.SelectedIslandName
SelectedIslandBadge.Font = Enum.Font.GothamBold
SelectedIslandBadge.TextSize = 11
SelectedIslandBadge.TextTruncate = Enum.TextTruncate.AtEnd
SelectedIslandBadge.TextColor3 = Color3.fromRGB(225, 232, 255)
SelectedIslandBadge.ZIndex = 14
SelectedIslandBadge.Parent = IslandHeaderRow

local BadgeCorner = Instance.new("UICorner")
BadgeCorner.CornerRadius = UDim.new(0, 6)
BadgeCorner.Parent = SelectedIslandBadge

local ArrowBtn = Instance.new("TextButton")
ArrowBtn.Size = UDim2.new(0, 28, 0, 26)
ArrowBtn.Position = UDim2.new(1, -34, 0.5, -13)
ArrowBtn.BackgroundColor3 = Color3.fromRGB(72, 92, 235)
ArrowBtn.Text = "▸"
ArrowBtn.Font = Enum.Font.GothamBold
ArrowBtn.TextSize = 14
ArrowBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ArrowBtn.ZIndex = 15
ArrowBtn.Parent = IslandHeaderRow

local ArrowCorner = Instance.new("UICorner")
ArrowCorner.CornerRadius = UDim.new(0, 6)
ArrowCorner.Parent = ArrowBtn

local DropdownList = Instance.new("ScrollingFrame")
DropdownList.Name = "IslandDropdownList"
DropdownList.Size = UDim2.new(1, 0, 0, 132)
DropdownList.BackgroundColor3 = Color3.fromRGB(18, 19, 27)
DropdownList.BackgroundTransparency = 0.1
DropdownList.BorderSizePixel = 0
DropdownList.ScrollBarThickness = 3
DropdownList.CanvasSize = UDim2.new(0, 0, 0, #seaIslandList * 30 + 8)
DropdownList.Visible = false
DropdownList.ZIndex = 20
DropdownList.Parent = TeleportPage

local DDCorner = Instance.new("UICorner")
DDCorner.CornerRadius = UDim.new(0, 7)
DDCorner.Parent = DropdownList

local DDStroke = Instance.new("UIStroke")
DDStroke.Color = Color3.fromRGB(72, 92, 235)
DDStroke.Thickness = 1
DDStroke.ZIndex = 21
DDStroke.Parent = DropdownList

local DDLayout = Instance.new("UIListLayout")
DDLayout.Padding = UDim.new(0, 4)
DDLayout.SortOrder = Enum.SortOrder.LayoutOrder
DDLayout.Parent = DropdownList

local DDPad = Instance.new("UIPadding")
DDPad.PaddingTop = UDim.new(0, 4)
DDPad.PaddingLeft = UDim.new(0, 6)
DDPad.PaddingRight = UDim.new(0, 6)
DDPad.PaddingBottom = UDim.new(0, 4)
DDPad.Parent = DropdownList

local function RebuildIslandDropdownForSea(seaNum)
    for _, child in ipairs(DropdownList:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    local list = WorldIslands[seaNum] or WorldIslands[1]
    IslandTitleLbl.Text = "Islas (Sea " .. tostring(seaNum) .. ")"
    DropdownList.CanvasSize = UDim2.new(0, 0, 0, #list * 30 + 8)

    local exists = false
    for _, item in ipairs(list) do
        if item.name == Config.SelectedIslandName then
            exists = true
            break
        end
    end
    if not exists then
        Config.SelectedIslandName = list[1].name
    end
    SelectedIslandBadge.Text = Config.SelectedIslandName

    for _, isl in ipairs(list) do
        local optBtn = Instance.new("TextButton")
        optBtn.Size = UDim2.new(1, 0, 0, 26)
        optBtn.BackgroundColor3 = Color3.fromRGB(28, 30, 42)
        optBtn.Text = isl.name
        optBtn.Font = Enum.Font.GothamSemibold
        optBtn.TextSize = 11
        optBtn.TextXAlignment = Enum.TextXAlignment.Left
        optBtn.TextColor3 = Color3.fromRGB(235, 240, 255)
        optBtn.ZIndex = 22
        optBtn.Parent = DropdownList

        local optCorner = Instance.new("UICorner")
        optCorner.CornerRadius = UDim.new(0, 5)
        optCorner.Parent = optBtn

        local optPad = Instance.new("UIPadding")
        optPad.PaddingLeft = UDim.new(0, 8)
        optPad.Parent = optBtn

        optBtn.Activated:Connect(function()
            Config.SelectedIslandName = isl.name
            SelectedIslandBadge.Text = isl.name
            DropdownList.Visible = false
            ArrowBtn.Text = "▸"
        end)
    end
end

RebuildIslandDropdownForSea(currentSea)

task.spawn(function()
    while ScriptActive and task.wait(2) do
        local detected = DetectCurrentSea()
        if detected ~= currentSea then
            currentSea = detected
            RebuildIslandDropdownForSea(currentSea)
        end
    end
end)

local function toggleDropdown()
    DropdownList.Visible = not DropdownList.Visible
    ArrowBtn.Text = DropdownList.Visible and "▾" or "▸"
end

ArrowBtn.Activated:Connect(toggleDropdown)
SelectedIslandBadge.Activated:Connect(toggleDropdown)

local teleportSwitch = CreateSwitchToggle(TeleportPage, "Ir a la isla", "TeleportIslandActive", function(state)
    if state then
        Config.AutoFarm = false
        Config.AutoChests = false
        Config.AutoFish = false
        autoFarmToggle.SetState(false)
        autoChestsToggle.SetState(false)
        autoFishToggle.SetState(false)

        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local sea = DetectCurrentSea()
            local chosen = FindIslandByName(sea, Config.SelectedIslandName)
            local landPos = GetLandingSpotForIsland(chosen)
            SetFlightGoal(landPos, chosen.pos, 460, true)
        end
    else
        ClearFlightPhysics()
        SetCharacterNoClip(false)
    end
end)

CreateSectionHeader(VisualPage, "ESP y Suerte")
CreateSwitchToggle(VisualPage, "ESP Islas", "EspIslands", function(state)
    UpdateIslandESP(state)
end)
CreateSwitchToggle(VisualPage, "Suerte X100 (Gacha y Míticas)", "SuerteX100", function(state)
    if state then
        TriggerGachaLuckAssist()
    end
end)

CreateSectionHeader(SettingPage, "Ajustes")
CreateScaleRow(SettingPage)

SelectTab("Farmeo")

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
    Config.TeleportIslandActive = false
    UpdateIslandESP(false)
    ClearFlightPhysics()
    SetCharacterNoClip(false)
    if ScreenGui then
        ScreenGui:Destroy()
    end
end

local bubbleDragActive = false
local bubbleActiveInput = nil
local bubblePressPos = Vector3.zero
local bubbleInitPos = UDim2.new()
local bubbleDragged = false

FloatingBubble.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        bubbleDragActive = true
        bubbleActiveInput = input
        bubblePressPos = input.Position
        bubbleInitPos = FloatingBubble.Position
        bubbleDragged = false
    end
end)

FloatingBubble.InputChanged:Connect(function(input)
    if bubbleDragActive and input == bubbleActiveInput then
        local delta = input.Position - bubblePressPos
        if delta.Magnitude > 6 then
            bubbleDragged = true
            FloatingBubble.Position = UDim2.new(
                bubbleInitPos.X.Scale,
                bubbleInitPos.X.Offset + delta.X,
                bubbleInitPos.Y.Scale,
                bubbleInitPos.Y.Offset + delta.Y
            )
        end
    end
end)

FloatingBubble.InputEnded:Connect(function(input)
    if bubbleDragActive and input == bubbleActiveInput then
        local wasTap = not bubbleDragged
        bubbleDragActive = false
        bubbleActiveInput = nil
        bubbleDragged = false
        if wasTap and FloatingBubble.Visible then
            restoreFromBubble()
        end
    end
end)

MinBtn.Activated:Connect(minimizeToBubble)
CloseBtn.Activated:Connect(openCloseConfirm)
ConfirmYesBtn.Activated:Connect(confirmDestroyScript)
ConfirmNoBtn.Activated:Connect(cancelCloseConfirm)

local hue = 0
local rainbowConn
rainbowConn = RunService.RenderStepped:Connect(function(dt)
    if not ScriptActive or not ScreenGui or not ScreenGui.Parent then
        if rainbowConn then rainbowConn:Disconnect() end
        return
    end
    hue = (hue + dt * 0.28) % 1
    local mainLed = Color3.fromHSV(hue, 0.92, 1)
    UIStroke.Color = mainLed
    BubbleStroke.Color = mainLed
    TitleLabel.TextColor3 = mainLed
end)

print("[KAB HUB] Cargado correctamente.")
