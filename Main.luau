local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local BloxFruitsIDs = {
    [2753915549] = true,
    [4442272183] = true,
    [7449423635] = true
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
    WeaponType = "Melee",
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
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 240)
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
    Label.Text = "Elegir Ataque"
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
    MeleeBtn.Text = "Puño / Melee"
    MeleeBtn.Font = Enum.Font.GothamBold
    MeleeBtn.TextSize = 11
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
local FlightTargetPos = nil
local FlightLookAtPos = nil
local FlightSpeed = 360
local FlightActive = false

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
        bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        bv.P = 24000
        bv.Velocity = Vector3.zero
        bv.Parent = hrp
    end
end

local function ClearFlightPhysics()
    FlightActive = false
    FlightTargetPos = nil
    FlightLookAtPos = nil
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.PlatformStand = false
    end
    if hrp then
        local bv = hrp:FindFirstChild("KabSteadyBV")
        if bv then bv:Destroy() end
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
end

local function SetFlightGoal(targetPos, lookAtPos, speed)
    FlightTargetPos = targetPos
    FlightLookAtPos = lookAtPos or targetPos
    FlightSpeed = speed or 360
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
    EnsureFlightVelocity(hrp)

    local bv = hrp:FindFirstChild("KabSteadyBV")
    local toTarget = FlightTargetPos - hrp.Position
    local dist = toTarget.Magnitude

    local flatLook = FlightLookAtPos and Vector3.new(FlightLookAtPos.X, hrp.Position.Y, FlightLookAtPos.Z) or (hrp.Position + Vector3.new(0, 0, -1))
    if (flatLook - hrp.Position).Magnitude > 0.1 then
        hrp.CFrame = CFrame.lookAt(hrp.Position, flatLook)
    end
    hrp.AssemblyAngularVelocity = Vector3.zero

    if dist > 2 then
        local alpha = math.clamp(dt * 12, 0.05, 0.45)
        local desiredVel = toTarget.Unit * math.min(FlightSpeed, dist * 7)
        if bv then
            bv.Velocity = bv.Velocity:Lerp(desiredVel, alpha)
        end
    else
        if bv then
            bv.Velocity = Vector3.zero
        end
        hrp.AssemblyLinearVelocity = Vector3.zero
    end
end)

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
                    lvl = tonumber(num) or 0
                end
            end
        end
    end)
    return lvl
end

-- Selecciona NPC con máximo 300 niveles por debajo del jugador (ej: jugador 1500 -> mínimo 1200)
local function FindTargetEnemyByLevelRange(playerLevel)
    local enemies = workspace:FindFirstChild("Enemies")
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not enemies or not hrp then return nil end

    local minAllowedLevel = math.max(1, playerLevel - 300)
    local bestInRange = nil
    local bestInRangeScore = math.huge

    local fallbackAboveMin = nil
    local fallbackScore = math.huge

    for _, mob in ipairs(enemies:GetChildren()) do
        local hum = mob:FindFirstChildOfClass("Humanoid")
        local mHrp = mob:FindFirstChild("HumanoidRootPart")
        if hum and mHrp and hum.Health > 0 then
            local mobLvl = ExtractMobLevel(mob)
            local dist = (hrp.Position - mHrp.Position).Magnitude

            if mobLvl >= minAllowedLevel and mobLvl <= playerLevel then
                -- Prioriza niveles cercanos al jugador y dentro de [-300, NivelJugador]
                local lvlGap = playerLevel - mobLvl
                local score = (lvlGap * 1500) + (dist * 0.015)
                if score < bestInRangeScore then
                    bestInRangeScore = score
                    bestInRange = mob
                end
            elseif mobLvl >= minAllowedLevel then
                local lvlGap = math.abs(mobLvl - playerLevel)
                local score = (lvlGap * 2000) + (dist * 0.02)
                if score < fallbackScore then
                    fallbackScore = score
                    fallbackAboveMin = mob
                end
            end
        end
    end

    return bestInRange or fallbackAboveMin
end

local lastQuestAttempt = 0
local function EnsureQuestAndIsland(targetMob)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end

    local questGui = LocalPlayer:FindFirstChild("PlayerGui")
        and LocalPlayer.PlayerGui:FindFirstChild("Main")
        and LocalPlayer.PlayerGui.Main:FindFirstChild("Quest")

    local hasActiveQuest = questGui and questGui.Visible

    local npcsFolder = workspace:FindFirstChild("NPCs")
    local closestNpc = nil
    local bestNpcDist = math.huge
    local refPos = (targetMob and targetMob:FindFirstChild("HumanoidRootPart") and targetMob.HumanoidRootPart.Position) or hrp.Position

    if npcsFolder then
        for _, npc in ipairs(npcsFolder:GetChildren()) do
            local nLower = npc.Name:lower()
            if string.find(nLower, "quest", 1, true) or string.find(nLower, "mision", 1, true) or string.find(nLower, "giver", 1, true) then
                local part = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChildWhichIsA("BasePart")
                if part then
                    local d = (part.Position - refPos).Magnitude
                    if d < bestNpcDist then
                        bestNpcDist = d
                        closestNpc = part
                    end
                end
            end
        end
    end

    if not hasActiveQuest and closestNpc and bestNpcDist < 550 then
        local npcPos = closestNpc.Position
        local standPos = npcPos + Vector3.new(0, 4.5, 4)
        SetFlightGoal(standPos, npcPos, 360)

        local now = os.clock()
        if (hrp.Position - standPos).Magnitude <= 14 and (now - lastQuestAttempt >= 1.1) then
            lastQuestAttempt = now
            pcall(function()
                local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                local commF = remotes and remotes:FindFirstChild("CommF_")
                if commF and commF:IsA("RemoteFunction") then
                    for questNum = 1, 4 do
                        local ok = pcall(function()
                            commF:InvokeServer("StartQuest", "ForgottenQuest", questNum)
                        end)
                        if ok then break end
                    end
                end
            end)
        end
        return false
    end

    -- Viaja hacia la isla / zona del NPC objetivo
    if targetMob and targetMob:FindFirstChild("HumanoidRootPart") then
        local mobPos = targetMob.HumanoidRootPart.Position
        if (hrp.Position - mobPos).Magnitude > 85 then
            SetFlightGoal(mobPos + Vector3.new(0, 6.5, 0), mobPos, 360)
            return false
        end
    end

    return true
end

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

local function EquipFishingRod()
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not char or not backpack then return nil end

    for _, tool in ipairs(char:GetChildren()) do
        if IsRodTool(tool) then
            return tool
        end
    end

    for _, tool in ipairs(backpack:GetChildren()) do
        if IsRodTool(tool) then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                pcall(function()
                    hum:EquipTool(tool)
                end)
            end
            return tool
        end
    end

    return nil
end

-- Ubica la zona verde / puente del NPC pescador para pescar sin ahogarse ni perder vida
local function FindGreenZoneFisherBridgeSpot(hrp)
    local fisherPart = nil
    local bridgePart = nil
    local greenZonePart = nil

    pcall(function()
        local npcs = workspace:FindFirstChild("NPCs")
        if npcs then
            for _, npc in ipairs(npcs:GetChildren()) do
                local n = npc.Name:lower()
                if string.find(n, "fish", 1, true) or string.find(n, "pesca", 1, true) or string.find(n, "angler", 1, true) then
                    fisherPart = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChildWhichIsA("BasePart")
                    if fisherPart then break end
                end
            end
        end
    end)

    pcall(function()
        local mapFolder = workspace:FindFirstChild("Map")
        if mapFolder then
            for _, desc in ipairs(mapFolder:GetDescendants()) do
                if desc:IsA("BasePart") then
                    local n = desc.Name:lower()
                    if not bridgePart and (string.find(n, "bridge", 1, true) or string.find(n, "puente", 1, true) or string.find(n, "dock", 1, true) or string.find(n, "pier", 1, true)) then
                        bridgePart = desc
                    elseif not greenZonePart and (string.find(n, "green", 1, true) or string.find(n, "verde", 1, true) or string.find(n, "grass", 1, true) or string.find(n, "jungle", 1, true)) then
                        greenZonePart = desc
                    end
                end
            end
        end
    end)

    if fisherPart then
        local safeStand = fisherPart.Position + Vector3.new(0, 4.2, 4.5)
        local waterAim = safeStand + (fisherPart.CFrame.LookVector * 12) + Vector3.new(0, -4.5, 0)
        return { standPos = safeStand, waterPos = waterAim }
    end

    if bridgePart then
        local topY = bridgePart.Position.Y + (bridgePart.Size.Y * 0.5) + 3.5
        local safeStand = Vector3.new(bridgePart.Position.X, topY, bridgePart.Position.Z)
        local waterAim = Vector3.new(bridgePart.Position.X + 10, topY - 4.0, bridgePart.Position.Z)
        return { standPos = safeStand, waterPos = waterAim }
    end

    if greenZonePart then
        local topY = greenZonePart.Position.Y + (greenZonePart.Size.Y * 0.5) + 4.0
        local safeStand = Vector3.new(greenZonePart.Position.X, topY, greenZonePart.Position.Z)
        local waterAim = Vector3.new(greenZonePart.Position.X + 12, topY - 4.5, greenZonePart.Position.Z)
        return { standPos = safeStand, waterPos = waterAim }
    end

    local safeStand = Vector3.new(hrp.Position.X + 12, math.max(hrp.Position.Y, 6), hrp.Position.Z + 12)
    local waterAim = Vector3.new(safeStand.X + 10, safeStand.Y - 5, safeStand.Z)
    return { standPos = safeStand, waterPos = waterAim }
end

local lastPickupScan = 0
local function CollectNearbyPickups(hrp)
    if not hrp or not firetouchinterest then return end
    local now = os.clock()
    if now - lastPickupScan < 0.45 then return end
    lastPickupScan = now

    pcall(function()
        for _, child in ipairs(workspace:GetChildren()) do
            if child:IsA("BasePart") and child:FindFirstChild("TouchInterest") then
                if (hrp.Position - child.Position).Magnitude < 45 then
                    firetouchinterest(hrp, child, 0)
                    firetouchinterest(hrp, child, 1)
                end
            elseif child:IsA("Tool") and child:FindFirstChild("Handle") then
                if (hrp.Position - child.Handle.Position).Magnitude < 45 then
                    firetouchinterest(hrp, child.Handle, 0)
                    firetouchinterest(hrp, child.Handle, 1)
                end
            end
        end
    end)
end

local function IsToolMatch(tool, toolTipType)
    if not tool:IsA("Tool") then return false end
    local nameLower = tool.Name:lower()
    local tip = tostring(tool.ToolTip or "")

    if toolTipType == "Blox Fruit" then
        return tip == "Blox Fruit"
            or string.find(nameLower, "fruit", 1, true) ~= nil
            or string.find(nameLower, "fruta", 1, true) ~= nil
    elseif toolTipType == "Melee" then
        if tip == "Melee" then return true end
        local keywords = {
            "combat", "step", "claw", "breath", "dragon", "godhuman",
            "electric", "water", "kung fu", "sanguine", "fist", "puño", "melee"
        }
        for _, kw in ipairs(keywords) do
            if string.find(nameLower, kw, 1, true) then
                return true
            end
        end
        return tip ~= "Blox Fruit" and tip ~= "Sword" and tip ~= "Gun"
            and not IsRodTool(tool)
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
                pcall(function()
                    hum:EquipTool(tool)
                end)
            end
            return tool
        end
    end

    return nil
end

local skillIndex = 1
local skillKeys = { Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V }
local lastAttackTick = 0
local lastSkillTick = 0

-- Ataque limpio sin puntero en pantalla (Melee básico o Fruta con habilidades)
local function AttackEnemy(tool, isFruitMode)
    local now = os.clock()
    if now - lastAttackTick < 0.16 then return end
    lastAttackTick = now

    local char = LocalPlayer.Character
    if not char then return end

    if tool and tool.Parent == char then
        pcall(function()
            tool:Activate()
        end)
    end

    if isFruitMode and (now - lastSkillTick >= 1.2) then
        lastSkillTick = now
        local keyCode = skillKeys[skillIndex]
        skillIndex = (skillIndex % #skillKeys) + 1
        pcall(function()
            if VirtualInputManager then
                VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
                task.wait(0.03)
                VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
            end
        end)
    end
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

-- Auto Cofres fluido
task.spawn(function()
    while ScriptActive and task.wait(0.35) do
        if Config.AutoChests and not Config.AutoFarm and not Config.AutoFish then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end

                CollectNearbyPickups(hrp)

                local nearestChest = nil
                local shortestDist = math.huge

                for _, child in ipairs(workspace:GetChildren()) do
                    if child:IsA("BasePart") and string.find(child.Name, "Chest", 1, true) and child:FindFirstChild("TouchInterest") then
                        local d = (hrp.Position - child.Position).Magnitude
                        if d < shortestDist then
                            shortestDist = d
                            nearestChest = child
                        end
                    end
                end

                if nearestChest then
                    local aboveChest = nearestChest.Position + Vector3.new(0, 3.5, 0)
                    SetFlightGoal(aboveChest, nearestChest.Position, 360)

                    if shortestDist < 12 and firetouchinterest then
                        firetouchinterest(hrp, nearestChest, 0)
                        firetouchinterest(hrp, nearestChest, 1)
                    end
                else
                    ClearFlightPhysics()
                    SetCharacterNoClip(false)
                end
            end)
        elseif not Config.AutoFarm and not Config.AutoFish then
            ClearFlightPhysics()
            SetCharacterNoClip(false)
        end
    end
end)

-- Auto Farm Nivel con margen máximo de 300 niveles por debajo + Misión/Isla + Daño Melee/Fruta
task.spawn(function()
    while ScriptActive and task.wait(0.12) do
        if Config.AutoFarm then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local enemies = workspace:FindFirstChild("Enemies")
                if not hrp or not enemies then return end

                CollectNearbyPickups(hrp)

                local playerLevel = GetPlayerLevel()
                local targetEnemy = FindTargetEnemyByLevelRange(playerLevel)
                local equippedTool = EquipToolByType(Config.WeaponType)

                if targetEnemy and targetEnemy:FindFirstChild("HumanoidRootPart") then
                    local mobHrp = targetEnemy.HumanoidRootPart
                    local mobHum = targetEnemy:FindFirstChildOfClass("Humanoid")
                    if not mobHum or mobHum.Health <= 0 then return end

                    local readyToFight = EnsureQuestAndIsland(targetEnemy)
                    if not readyToFight then return end

                    local mobPos = mobHrp.Position
                    local isFruit = (Config.WeaponType == "Blox Fruit")
                    local attackOffset = isFruit and Vector3.new(0, 5.5, 4.5) or Vector3.new(0, 2.2, 3.0)
                    local hoverPos = mobPos + attackOffset

                    SetFlightGoal(hoverPos, mobPos, 360)

                    if (hrp.Position - hoverPos).Magnitude <= 24 then
                        AttackEnemy(equippedTool, isFruit)
                    end
                else
                    ClearFlightPhysics()
                    SetCharacterNoClip(false)
                end
            end)
        elseif not Config.AutoChests and not Config.AutoFish then
            ClearFlightPhysics()
            SetCharacterNoClip(false)
        end
    end
end)

-- Auto Pesca en zona verde / puente del NPC pescador sin sumergirse
task.spawn(function()
    while ScriptActive and task.wait(0.55) do
        if Config.AutoFish then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not char or not hrp or not hum then return end

                CollectNearbyPickups(hrp)

                local spot = FindGreenZoneFisherBridgeSpot(hrp)
                SetFlightGoal(spot.standPos, spot.waterPos, 340)

                local rod = EquipFishingRod()

                if (hrp.Position - spot.standPos).Magnitude <= 8 then
                    ClearFlightPhysics()
                    SetCharacterNoClip(false)
                    hrp.CFrame = CFrame.lookAt(spot.standPos, Vector3.new(spot.waterPos.X, spot.standPos.Y, spot.waterPos.Z))

                    if rod and rod.Parent == char then
                        pcall(function()
                            rod:Activate()
                        end)
                    end
                end
            end)
        elseif not Config.AutoFarm and not Config.AutoChests then
            ClearFlightPhysics()
            SetCharacterNoClip(false)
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
local VisualPage = CreateTabButton("ESP y Suerte")
local SettingPage = CreateTabButton("Ajustes")

CreateSectionHeader(FarmingPage, "Farmeo")
CreateWeaponRow(FarmingPage)
CreateSwitchToggle(FarmingPage, "Auto Farm Nivel", "AutoFarm", function(state)
    if not state and not Config.AutoChests and not Config.AutoFish then
        ClearFlightPhysics()
        SetCharacterNoClip(false)
    end
end)

CreateSectionHeader(UtilityPage, "Cofres y Pesca")
CreateSwitchToggle(UtilityPage, "Auto Cofres", "AutoChests", function(state)
    if not state and not Config.AutoFarm and not Config.AutoFish then
        ClearFlightPhysics()
        SetCharacterNoClip(false)
    end
end)
CreateSwitchToggle(UtilityPage, "Auto Pesca", "AutoFish", function(state)
    if not state and not Config.AutoFarm and not Config.AutoChests then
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
