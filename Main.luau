--// ==========================================
--// KAB HUB (INTERFAZ OFICIAL ROBLOX STUDIO) - PARTE 1
--// ==========================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local CONFIG = {
	HubTitle = "KAB HUB",
	BackgroundImage = "rbxassetid://13922481082",
	ImageTransparency = 0.22,
	OverlayTransparency = 0.48,
	BubbleSize = 54,
	SizeScales = {
		Pequeno = 0.84,
		Mediano = 1.00,
		Grande  = 1.16,
	},
	DarkSea = Color3.fromRGB(11, 15, 26),
	SidebarBg = Color3.fromRGB(14, 19, 34),
	PanelBg = Color3.fromRGB(18, 24, 42),
	CardBg = Color3.fromRGB(12, 17, 30),
	AccentGold = Color3.fromRGB(245, 190, 65),
	AccentCyan = Color3.fromRGB(0, 230, 255),
	ActiveGreen = Color3.fromRGB(46, 204, 113),
	DangerRed = Color3.fromRGB(210, 55, 68),
	WarnAmber = Color3.fromRGB(245, 170, 45),
	TextWhite = Color3.fromRGB(245, 248, 255),
	TextMuted = Color3.fromRGB(175, 188, 212),
}

local GUI_NAME = "KAB_HUB_StudioGui"
local existing = PlayerGui:FindFirstChild(GUI_NAME)
if existing then
	existing:Destroy()
end

local Connections = {}
local LEDGradients = {}

local function track(conn)
	table.insert(Connections, conn)
	return conn
end

local function addCorner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function addStroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1.5
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function attachLED(parent, rot)
	local grad = Instance.new("UIGradient")
	grad.Rotation = rot or 0
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 245, 255)),
		ColorSequenceKeypoint.new(0.25, Color3.fromRGB(115, 95, 255)),
		ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 50, 155)),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(255, 195, 50)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 245, 255)),
	})
	grad.Parent = parent
	table.insert(LEDGradients, grad)
	return grad
end

local function tween(obj, duration, props)
	local t = TweenService:Create(obj, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

--// ScreenGui y Ventana Principal
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local BASE_SIZE = UDim2.fromOffset(520, 340)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = BASE_SIZE
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.fromScale(0.5, 0.5)
MainFrame.BackgroundColor3 = CONFIG.DarkSea
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainUIScale = Instance.new("UIScale")
MainUIScale.Scale = CONFIG.SizeScales.Mediano
MainUIScale.Parent = MainFrame

addCorner(MainFrame, 14)
attachLED(addStroke(MainFrame, Color3.fromRGB(255, 255, 255), 2.8, 0), 0)

--// Fondo Temático con Capa de Contraste
local BgImage = Instance.new("ImageLabel")
BgImage.Name = "ThemeBackground"
BgImage.Size = UDim2.fromScale(1, 1)
BgImage.BackgroundTransparency = 1
BgImage.Image = CONFIG.BackgroundImage
BgImage.ImageTransparency = CONFIG.ImageTransparency
BgImage.ScaleType = Enum.ScaleType.Crop
BgImage.Active = false
BgImage.ZIndex = 1
BgImage.Parent = MainFrame

local BgOverlay = Instance.new("Frame")
BgOverlay.Name = "ReadabilityOverlay"
BgOverlay.Size = UDim2.fromScale(1, 1)
BgOverlay.BackgroundColor3 = CONFIG.DarkSea
BgOverlay.BackgroundTransparency = CONFIG.OverlayTransparency
BgOverlay.BorderSizePixel = 0
BgOverlay.Active = false
BgOverlay.ZIndex = 2
BgOverlay.Parent = MainFrame

local OverlayGrad = Instance.new("UIGradient")
OverlayGrad.Rotation = 90
OverlayGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 12, 22)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(14, 20, 36)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 11, 20)),
})
OverlayGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.14),
	NumberSequenceKeypoint.new(0.5, 0.34),
	NumberSequenceKeypoint.new(1, 0.10),
})
OverlayGrad.Parent = BgOverlay

--// Barra Superior (Título LED + Botones - y X)
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BackgroundColor3 = Color3.fromRGB(9, 13, 24)
TopBar.BackgroundTransparency = 0.22
TopBar.BorderSizePixel = 0
TopBar.ZIndex = 5
TopBar.Parent = MainFrame

local TopDivider = Instance.new("Frame")
TopDivider.Size = UDim2.new(1, 0, 0, 2)
TopDivider.Position = UDim2.new(0, 0, 1, -2)
TopDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TopDivider.BackgroundTransparency = 0.25
TopDivider.BorderSizePixel = 0
TopDivider.ZIndex = 5
TopDivider.Parent = TopBar
attachLED(TopDivider, 0)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -110, 1, 0)
TitleLabel.Position = UDim2.fromOffset(16, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = CONFIG.HubTitle
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBlack
TitleLabel.TextSize = 18
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 6
TitleLabel.Parent = TopBar
attachLED(TitleLabel, 20)

local ControlsHolder = Instance.new("Frame")
ControlsHolder.Size = UDim2.fromOffset(74, 30)
ControlsHolder.AnchorPoint = Vector2.new(1, 0.5)
ControlsHolder.Position = UDim2.new(1, -10, 0.5, 0)
ControlsHolder.BackgroundTransparency = 1
ControlsHolder.ZIndex = 6
ControlsHolder.Parent = TopBar

local ControlsLayout = Instance.new("UIListLayout")
ControlsLayout.FillDirection = Enum.FillDirection.Horizontal
ControlsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
ControlsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
ControlsLayout.Padding = UDim.new(0, 8)
ControlsLayout.Parent = ControlsHolder

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.fromOffset(30, 30)
MinimizeBtn.BackgroundColor3 = CONFIG.PanelBg
MinimizeBtn.BackgroundTransparency = 0.15
MinimizeBtn.Text = "-"
MinimizeBtn.TextColor3 = CONFIG.TextWhite
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 20
MinimizeBtn.ZIndex = 7
MinimizeBtn.Parent = ControlsHolder
addCorner(MinimizeBtn, 8)
addStroke(MinimizeBtn, Color3.fromRGB(120, 145, 200), 1, 0.45)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(30, 30)
CloseBtn.BackgroundColor3 = CONFIG.DangerRed
CloseBtn.BackgroundTransparency = 0.15
CloseBtn.Text = "X"
CloseBtn.TextColor3 = CONFIG.TextWhite
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.ZIndex = 7
CloseBtn.Parent = ControlsHolder
addCorner(CloseBtn, 8)
addStroke(CloseBtn, Color3.fromRGB(255, 130, 130), 1, 0.45)

--// Banner Inferior de Aviso
local BottomNotice = Instance.new("Frame")
BottomNotice.Name = "BottomNotice"
BottomNotice.Size = UDim2.new(1, -24, 0, 28)
BottomNotice.AnchorPoint = Vector2.new(0.5, 1)
BottomNotice.Position = UDim2.new(0.5, 0, 1, -8)
BottomNotice.BackgroundColor3 = Color3.fromRGB(32, 22, 12)
BottomNotice.BackgroundTransparency = 0.12
BottomNotice.BorderSizePixel = 0
BottomNotice.Visible = false
BottomNotice.ZIndex = 15
BottomNotice.Parent = MainFrame
addCorner(BottomNotice, 8)
addStroke(BottomNotice, CONFIG.WarnAmber, 1.3, 0.1)

local BottomNoticeLabel = Instance.new("TextLabel")
BottomNoticeLabel.Size = UDim2.fromScale(1, 1)
BottomNoticeLabel.BackgroundTransparency = 1
BottomNoticeLabel.Text = "Equípate la caña de pescar"
BottomNoticeLabel.TextColor3 = CONFIG.WarnAmber
BottomNoticeLabel.Font = Enum.Font.GothamBold
BottomNoticeLabel.TextSize = 12
BottomNoticeLabel.ZIndex = 16
BottomNoticeLabel.Parent = BottomNotice

local function setBottomNotice(visible, text)
	if text then BottomNoticeLabel.Text = text end
	BottomNotice.Visible = visible
end

--// Contenedores Laterales y Constructores de Pestañas
local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 136, 1, -60)
Sidebar.Position = UDim2.fromOffset(10, 50)
Sidebar.BackgroundColor3 = CONFIG.SidebarBg
Sidebar.BackgroundTransparency = 0.34
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 2
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
Sidebar.ZIndex = 5
Sidebar.Parent = MainFrame
addCorner(Sidebar, 10)
addStroke(Sidebar, Color3.fromRGB(90, 120, 180), 1, 0.6)

local SidebarPad = Instance.new("UIPadding")
SidebarPad.PaddingTop = UDim.new(0, 8)
SidebarPad.PaddingBottom = UDim.new(0, 8)
SidebarPad.PaddingLeft = UDim.new(0, 8)
SidebarPad.PaddingRight = UDim.new(0, 8)
SidebarPad.Parent = Sidebar

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 7)
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Parent = Sidebar

local PagesHolder = Instance.new("Frame")
PagesHolder.Name = "PagesHolder"
PagesHolder.Size = UDim2.new(1, -164, 1, -60)
PagesHolder.Position = UDim2.fromOffset(154, 50)
PagesHolder.BackgroundColor3 = CONFIG.PanelBg
PagesHolder.BackgroundTransparency = 0.36
PagesHolder.BorderSizePixel = 0
PagesHolder.ClipsDescendants = true
PagesHolder.ZIndex = 5
PagesHolder.Parent = MainFrame
addCorner(PagesHolder, 10)
addStroke(PagesHolder, Color3.fromRGB(90, 120, 180), 1, 0.6)
--// ==========================================
--// KAB HUB (INTERFAZ OFICIAL ROBLOX STUDIO) - PARTE 2
--// ==========================================
local Tabs = {}

local function selectTab(name)
	for tabName, data in pairs(Tabs) do
		local on = (tabName == name)
		data.Page.Visible = on
		tween(data.Button, 0.15, {
			BackgroundColor3 = on and Color3.fromRGB(28, 42, 76) or Color3.fromRGB(16, 22, 38),
			BackgroundTransparency = on and 0.10 or 0.35,
		})
		data.Stroke.Transparency = on and 0.10 or 0.78
		data.Label.TextColor3 = on and CONFIG.TextWhite or CONFIG.TextMuted
	end
end

local function createTab(tabName)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 36)
	btn.BackgroundColor3 = Color3.fromRGB(16, 22, 38)
	btn.BackgroundTransparency = 0.35
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 6
	btn.Parent = Sidebar
	addCorner(btn, 8)

	local stroke = addStroke(btn, CONFIG.AccentCyan, 1.3, 0.78)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -16, 1, 0)
	lbl.Position = UDim2.fromOffset(10, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = tabName
	lbl.TextColor3 = CONFIG.TextMuted
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 7
	lbl.Parent = btn

	local page = Instance.new("ScrollingFrame")
	page.Name = "Page_" .. tabName
	page.Size = UDim2.fromScale(1, 1)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 4
	page.ScrollBarImageColor3 = CONFIG.AccentCyan
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.ZIndex = 6
	page.Parent = PagesHolder

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 10)
	pad.PaddingBottom = UDim.new(0, 36)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = page

	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 8)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Parent = page

	Tabs[tabName] = { Button = btn, Stroke = stroke, Label = lbl, Page = page }
	track(btn.MouseButton1Click:Connect(function() selectTab(tabName) end))
	return page
end

local function createSectionHeader(parent, text)
	local h = Instance.new("TextLabel")
	h.Size = UDim2.new(1, 0, 0, 18)
	h.BackgroundTransparency = 1
	h.Text = text
	h.TextColor3 = CONFIG.AccentGold
	h.Font = Enum.Font.GothamBlack
	h.TextSize = 11
	h.TextXAlignment = Enum.TextXAlignment.Left
	h.ZIndex = 7
	h.Parent = parent
	return h
end

local function createToggleCard(parent, titleText, descText, onChanged)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 62)
	card.BackgroundColor3 = CONFIG.CardBg
	card.BackgroundTransparency = 0.22
	card.BorderSizePixel = 0
	card.ZIndex = 7
	card.Parent = parent
	addCorner(card, 10)
	local stroke = addStroke(card, Color3.fromRGB(90, 120, 180), 1.1, 0.55)

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -78, 0, 20)
	t.Position = UDim2.fromOffset(12, 9)
	t.BackgroundTransparency = 1
	t.Text = titleText
	t.TextColor3 = CONFIG.TextWhite
	t.Font = Enum.Font.GothamBold
	t.TextSize = 13
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.ZIndex = 8
	t.Parent = card

	local d = Instance.new("TextLabel")
	d.Size = UDim2.new(1, -78, 0, 24)
	d.Position = UDim2.fromOffset(12, 30)
	d.BackgroundTransparency = 1
	d.Text = descText
	d.TextColor3 = CONFIG.TextMuted
	d.Font = Enum.Font.Gotham
	d.TextSize = 11
	d.TextWrapped = true
	d.TextXAlignment = Enum.TextXAlignment.Left
	d.ZIndex = 8
	d.Parent = card

	local switch = Instance.new("TextButton")
	switch.Size = UDim2.fromOffset(48, 24)
	switch.AnchorPoint = Vector2.new(1, 0.5)
	switch.Position = UDim2.new(1, -12, 0.5, 0)
	switch.BackgroundColor3 = Color3.fromRGB(45, 55, 76)
	switch.Text = ""
	switch.AutoButtonColor = false
	switch.ZIndex = 8
	switch.Parent = card
	addCorner(switch, 12)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(18, 18)
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Position = UDim2.new(0, 3, 0.5, 0)
	knob.BackgroundColor3 = CONFIG.TextWhite
	knob.BorderSizePixel = 0
	knob.ZIndex = 9
	knob.Parent = switch
	addCorner(knob, 9)

	local state = false
	local ctrl = {}

	function ctrl.Set(val, silent)
		state = val and true or false
		tween(switch, 0.16, { BackgroundColor3 = state and CONFIG.ActiveGreen or Color3.fromRGB(45, 55, 76) })
		tween(knob, 0.16, { Position = state and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) })
		stroke.Color = state and CONFIG.ActiveGreen or Color3.fromRGB(90, 120, 180)
		stroke.Transparency = state and 0.15 or 0.55
		if not silent and onChanged then onChanged(state) end
	end

	function ctrl.Get() return state end

	track(switch.MouseButton1Click:Connect(function() ctrl.Set(not state, false) end))
	return ctrl
end

--// Conector opcional hacia RemoteEvent de tu propio juego en ReplicatedStorage
local function notifyGameServer(actionName, payload)
	local remote = ReplicatedStorage:FindFirstChild("KABHubAction")
	if remote and remote:IsA("RemoteEvent") then
		remote:FireServer(actionName, payload)
	end
end

--// Detección dinámica de Islas desde una carpeta "Islands" en tu Workspace
local function getMapIslands()
	local islands = {}
	local folder = workspace:FindFirstChild("Islands")
	if folder then
		for _, item in ipairs(folder:GetChildren()) do
			if item:IsA("BasePart") then
				table.insert(islands, { Name = item.Name, Part = item })
			elseif item:IsA("Model") and item.PrimaryPart then
				table.insert(islands, { Name = item.Name, Part = item.PrimaryPart })
			end
		end
	end
	if #islands == 0 then
		table.insert(islands, { Name = "Isla Principal (Ejemplo)", Part = nil })
	end
	return islands
end

--// Pestaña 1: Farmeo
local FarmeoPage = createTab("Farmeo")
createSectionHeader(FarmeoPage, "OPCIONES DE FARMEO")

createToggleCard(FarmeoPage, "Farmeo de nivel", "Activa el modo de entrenamiento por nivel en tu juego.", function(on)
	notifyGameServer("LevelFarm", on)
end)

createToggleCard(FarmeoPage, "Auto cofres", "Activa la recolección automática de cofres configurada en el servidor.", function(on)
	notifyGameServer("AutoChest", on)
end)

--// Pestaña 2: Pescar (con verificación oficial de herramienta equipada)
local PescarPage = createTab("Pescar")
createSectionHeader(PescarPage, "OPCIONES DE PESCA")

local autoFishEnabled = false

local function hasFishingRodEquipped()
	local char = LocalPlayer.Character
	if not char then return false end
	for _, tool in ipairs(char:GetChildren()) do
		if tool:IsA("Tool") then
			local n = tool.Name:lower()
			if n:find("rod") or n:find("caña") or n:find("cana") or n:find("pesc") then
				return true
			end
		end
	end
	return false
end

createToggleCard(PescarPage, "Auto pesca", "Inicia la pesca automática cuando tengas la caña equipada.", function(on)
	autoFishEnabled = on
	if on then
		setBottomNotice(not hasFishingRodEquipped(), "Equípate la caña de pescar")
	else
		setBottomNotice(false)
	end
	notifyGameServer("AutoFish", on)
end)

--// Pestaña 3: Raids y ESP (con BillboardGui oficial sobre las islas de tu mapa)
local RaidsPage = createTab("Raids y ESP")
createSectionHeader(RaidsPage, "RAIDS Y VISUALIZACIÓN DE ISLAS")

local ESPFolder = nil
local ESPLabels = {}

local function toggleIslandESP(on)
	if ESPFolder then
		ESPFolder:Destroy()
		ESPFolder = nil
	end
	table.clear(ESPLabels)
	if not on then return end

	ESPFolder = Instance.new("Folder")
	ESPFolder.Name = "IslandESP"
	ESPFolder.Parent = ScreenGui

	for _, isl in ipairs(getMapIslands()) do
		if isl.Part then
			local bb = Instance.new("BillboardGui")
			bb.Adornee = isl.Part
			bb.Size = UDim2.fromOffset(170, 40)
			bb.AlwaysOnTop = true
			bb.Parent = ESPFolder

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
			lbl.BackgroundTransparency = 0.35
			lbl.Text = isl.Name .. "\n0 m"
			lbl.TextColor3 = CONFIG.AccentCyan
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 12
			lbl.Parent = bb
			addCorner(lbl, 6)
			addStroke(lbl, CONFIG.AccentGold, 1, 0.25)

			table.insert(ESPLabels, { Label = lbl, Name = isl.Name, Part = isl.Part })
		end
	end
end

createToggleCard(RaidsPage, "Auto raids", "Envía al servidor la solicitud para iniciar o unirse a una Raid.", function(on)
	notifyGameServer("AutoRaid", on)
end)

createToggleCard(RaidsPage, "ESP islas", "Muestra el nombre y distancia de las islas registradas en Workspace.Islands.", function(on)
	toggleIslandESP(on)
end)

--// Pestaña 4: Teleport
local TeleportPage = createTab("Teleport")
createSectionHeader(TeleportPage, "SELECCIÓN DE DESTINO")

local selectedIsland = nil

local DropdownContainer = Instance.new("Frame")
DropdownContainer.Size = UDim2.new(1, 0, 0, 38)
DropdownContainer.BackgroundColor3 = CONFIG.CardBg
DropdownContainer.BackgroundTransparency = 0.20
DropdownContainer.BorderSizePixel = 0
DropdownContainer.ClipsDescendants = true
DropdownContainer.ZIndex = 7
DropdownContainer.Parent = TeleportPage
addCorner(DropdownContainer, 9)
addStroke(DropdownContainer, CONFIG.AccentCyan, 1.1, 0.55)

local DropdownHeader = Instance.new("TextButton")
DropdownHeader.Size = UDim2.new(1, 0, 0, 38)
DropdownHeader.BackgroundTransparency = 1
DropdownHeader.Text = ""
DropdownHeader.ZIndex = 8
DropdownHeader.Parent = DropdownContainer

local DropdownTitle = Instance.new("TextLabel")
DropdownTitle.Size = UDim2.new(1, -40, 1, 0)
DropdownTitle.Position = UDim2.fromOffset(12, 0)
DropdownTitle.BackgroundTransparency = 1
DropdownTitle.Text = "Seleccionar isla..."
DropdownTitle.TextColor3 = CONFIG.TextWhite
DropdownTitle.Font = Enum.Font.GothamBold
DropdownTitle.TextSize = 12
DropdownTitle.TextXAlignment = Enum.TextXAlignment.Left
DropdownTitle.ZIndex = 9
DropdownTitle.Parent = DropdownHeader

local DropdownArrow = Instance.new("TextLabel")
DropdownArrow.Size = UDim2.fromOffset(26, 38)
DropdownArrow.Position = UDim2.new(1, -30, 0, 0)
DropdownArrow.BackgroundTransparency = 1
DropdownArrow.Text = "▼"
DropdownArrow.TextColor3 = CONFIG.AccentGold
DropdownArrow.Font = Enum.Font.GothamBold
DropdownArrow.TextSize = 12
DropdownArrow.ZIndex = 9
DropdownArrow.Parent = DropdownHeader

local DropdownScroll = Instance.new("ScrollingFrame")
DropdownScroll.Size = UDim2.new(1, -12, 0, 118)
DropdownScroll.Position = UDim2.fromOffset(6, 40)
DropdownScroll.BackgroundTransparency = 1
DropdownScroll.BorderSizePixel = 0
DropdownScroll.ScrollBarThickness = 3
DropdownScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
DropdownScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
DropdownScroll.ZIndex = 8
DropdownScroll.Parent = DropdownContainer

local ddLayout = Instance.new("UIListLayout")
ddLayout.Padding = UDim.new(0, 4)
ddLayout.Parent = DropdownScroll

local ddOpen = false
track(DropdownHeader.MouseButton1Click:Connect(function()
	ddOpen = not ddOpen
	DropdownArrow.Text = ddOpen and "▲" or "▼"
	tween(DropdownContainer, 0.18, { Size = UDim2.new(1, 0, 0, ddOpen and 164 or 38) })
end))

for _, isl in ipairs(getMapIslands()) do
	local opt = Instance.new("TextButton")
	opt.Size = UDim2.new(1, -6, 0, 28)
	opt.BackgroundColor3 = Color3.fromRGB(22, 30, 52)
	opt.BackgroundTransparency = 0.20
	opt.Text = "  " .. isl.Name
	opt.TextColor3 = CONFIG.TextWhite
	opt.Font = Enum.Font.GothamMedium
	opt.TextSize = 12
	opt.TextXAlignment = Enum.TextXAlignment.Left
	opt.ZIndex = 9
	opt.Parent = DropdownScroll
	addCorner(opt, 6)

	track(opt.MouseButton1Click:Connect(function()
		selectedIsland = isl.Name
		DropdownTitle.Text = "Isla: " .. isl.Name
		ddOpen = false
		DropdownArrow.Text = "▼"
		tween(DropdownContainer, 0.18, { Size = UDim2.new(1, 0, 0, 38) })
	end))
end

createToggleCard(TeleportPage, "Activar Teleport", "Solicita al servidor el viaje a la isla seleccionada.", function(on)
	notifyGameServer("TeleportIsland", { Enabled = on, Island = selectedIsland })
end)

--// Pestaña 5: Ajustes (Tamaño de Interfaz: Pequeño, Mediano, Grande)
local AjustesPage = createTab("Ajustes")
createSectionHeader(AjustesPage, "CONFIGURACIÓN DE LA INTERFAZ")

local SizeCard = Instance.new("Frame")
SizeCard.Size = UDim2.new(1, 0, 0, 86)
SizeCard.BackgroundColor3 = CONFIG.CardBg
SizeCard.BackgroundTransparency = 0.22
SizeCard.BorderSizePixel = 0
SizeCard.ZIndex = 7
SizeCard.Parent = AjustesPage
addCorner(SizeCard, 10)
addStroke(SizeCard, Color3.fromRGB(90, 120, 180), 1.1, 0.55)

local SizeTitle = Instance.new("TextLabel")
SizeTitle.Size = UDim2.new(1, -24, 0, 22)
SizeTitle.Position = UDim2.fromOffset(12, 8)
SizeTitle.BackgroundTransparency = 1
SizeTitle.Text = "Tamaño de la interfaz"
SizeTitle.TextColor3 = CONFIG.TextWhite
SizeTitle.Font = Enum.Font.GothamBold
SizeTitle.TextSize = 13
SizeTitle.TextXAlignment = Enum.TextXAlignment.Left
SizeTitle.ZIndex = 8
SizeTitle.Parent = SizeCard

local BtnRow = Instance.new("Frame")
BtnRow.Size = UDim2.new(1, -24, 0, 34)
BtnRow.Position = UDim2.fromOffset(12, 40)
BtnRow.BackgroundTransparency = 1
BtnRow.ZIndex = 8
BtnRow.Parent = SizeCard

local RowLay = Instance.new("UIListLayout")
RowLay.FillDirection = Enum.FillDirection.Horizontal
RowLay.HorizontalAlignment = Enum.HorizontalAlignment.Center
RowLay.Padding = UDim.new(0, 8)
RowLay.Parent = BtnRow

local sizeButtons = {}
local function applyUISize(selectedKey)
	tween(MainUIScale, 0.20, { Scale = CONFIG.SizeScales[selectedKey] or 1.0 })
	for key, data in pairs(sizeButtons) do
		local active = (key == selectedKey)
		tween(data.Btn, 0.15, {
			BackgroundColor3 = active and Color3.fromRGB(32, 62, 110) or Color3.fromRGB(22, 28, 46),
		})
		data.Stroke.Color = active and CONFIG.AccentCyan or Color3.fromRGB(80, 100, 145)
		data.Stroke.Transparency = active and 0.05 or 0.65
		data.Btn.TextColor3 = active and CONFIG.TextWhite or CONFIG.TextMuted
	end
end

for _, opt in ipairs({
	{ Key = "Pequeno", Text = "Pequeño" },
	{ Key = "Mediano", Text = "Mediano" },
	{ Key = "Grande",  Text = "Grande" },
}) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.333, -6, 1, 0)
	b.BackgroundColor3 = Color3.fromRGB(22, 28, 46)
	b.Text = opt.Text
	b.TextColor3 = CONFIG.TextMuted
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.ZIndex = 9
	b.Parent = BtnRow
	addCorner(b, 8)
	local st = addStroke(b, Color3.fromRGB(80, 100, 145), 1.2, 0.65)
	sizeButtons[opt.Key] = { Btn = b, Stroke = st }
	track(b.MouseButton1Click:Connect(function() applyUISize(opt.Key) end))
end
applyUISize("Mediano")

--// Modal de Confirmación al pulsar (X) y Burbuja Flotante ("HUB")
local ConfirmDimmer = Instance.new("Frame")
ConfirmDimmer.Size = UDim2.fromScale(1, 1)
ConfirmDimmer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
ConfirmDimmer.BackgroundTransparency = 0.32
ConfirmDimmer.BorderSizePixel = 0
ConfirmDimmer.Visible = false
ConfirmDimmer.Active = true
ConfirmDimmer.ZIndex = 20
ConfirmDimmer.Parent = MainFrame

local ConfirmBox = Instance.new("Frame")
ConfirmBox.Size = UDim2.fromOffset(315, 145)
ConfirmBox.AnchorPoint = Vector2.new(0.5, 0.5)
ConfirmBox.Position = UDim2.fromScale(0.5, 0.5)
ConfirmBox.BackgroundColor3 = Color3.fromRGB(15, 20, 34)
ConfirmBox.BackgroundTransparency = 0.04
ConfirmBox.BorderSizePixel = 0
ConfirmBox.ZIndex = 21
ConfirmBox.Parent = ConfirmDimmer
addCorner(ConfirmBox, 12)
attachLED(addStroke(ConfirmBox, Color3.fromRGB(255, 255, 255), 1.8, 0.1), 45)

local ConfirmMsg = Instance.new("TextLabel")
ConfirmMsg.Size = UDim2.new(1, -28, 0, 56)
ConfirmMsg.Position = UDim2.fromOffset(14, 16)
ConfirmMsg.BackgroundTransparency = 1
ConfirmMsg.Text = "¿Deseas eliminar el script de la pantalla?"
ConfirmMsg.TextColor3 = CONFIG.TextWhite
ConfirmMsg.Font = Enum.Font.GothamSemibold
ConfirmMsg.TextSize = 15
ConfirmMsg.TextWrapped = true
ConfirmMsg.ZIndex = 22
ConfirmMsg.Parent = ConfirmBox

local ConfirmBtn = Instance.new("TextButton")
ConfirmBtn.Size = UDim2.new(0.5, -20, 0, 38)
ConfirmBtn.Position = UDim2.new(0, 14, 1, -52)
ConfirmBtn.BackgroundColor3 = CONFIG.DangerRed
ConfirmBtn.Text = "Confirmar"
ConfirmBtn.TextColor3 = CONFIG.TextWhite
ConfirmBtn.Font = Enum.Font.GothamBold
ConfirmBtn.TextSize = 14
ConfirmBtn.ZIndex = 22
ConfirmBtn.Parent = ConfirmBox
addCorner(ConfirmBtn, 8)

local CancelBtn = Instance.new("TextButton")
CancelBtn.Size = UDim2.new(0.5, -20, 0, 38)
CancelBtn.Position = UDim2.new(0.5, 6, 1, -52)
CancelBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 78)
CancelBtn.Text = "Cancelar"
CancelBtn.TextColor3 = CONFIG.TextWhite
CancelBtn.Font = Enum.Font.GothamBold
CancelBtn.TextSize = 14
CancelBtn.ZIndex = 22
CancelBtn.Parent = ConfirmBox
addCorner(CancelBtn, 8)

local HubBubble = Instance.new("TextButton")
HubBubble.Name = "HubBubble"
HubBubble.Size = UDim2.fromOffset(CONFIG.BubbleSize, CONFIG.BubbleSize)
HubBubble.AnchorPoint = Vector2.new(0.5, 0.5)
HubBubble.Position = UDim2.new(0.08, 0, 0.35, 0)
HubBubble.BackgroundColor3 = CONFIG.DarkSea
HubBubble.Text = "HUB"
HubBubble.TextColor3 = Color3.fromRGB(255, 255, 255)
HubBubble.Font = Enum.Font.GothamBlack
HubBubble.TextSize = 14
HubBubble.AutoButtonColor = false
HubBubble.Visible = false
HubBubble.ZIndex = 30
HubBubble.Parent = ScreenGui
addCorner(HubBubble, math.floor(CONFIG.BubbleSize / 2))
attachLED(addStroke(HubBubble, Color3.fromRGB(255, 255, 255), 2.5, 0), 90)
attachLED(HubBubble, 0)

--// Animación LED + Actualización en Vivo de ESP y Aviso de Caña
local ledAngle = 0
track(RunService.RenderStepped:Connect(function(dt)
	ledAngle = (ledAngle + dt * 95) % 360
	for i, grad in ipairs(LEDGradients) do
		if grad and grad.Parent then
			grad.Rotation = (ledAngle + (i * 25)) % 360
		end
	end

	if autoFishEnabled then
		setBottomNotice(not hasFishingRodEquipped(), "Equípate la caña de pescar")
	end

	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root and #ESPLabels > 0 then
		for _, item in ipairs(ESPLabels) do
			if item.Label and item.Label.Parent and item.Part and item.Part.Parent then
				local dist = (item.Part.Position - root.Position).Magnitude
				item.Label.Text = string.format("%s\n%.0f m", item.Name, dist)
			end
		end
	end
end))

--// Arrastre Táctil/Ratón y Controles de Minimizar/Eliminar
local function makeDraggable(handle, target, onTap)
	local dragging, moved, activeInput, startPos, startPx = false, false, nil, nil, nil
	track(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, moved, activeInput, startPos = true, false, input, input.Position
			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local p = target.Position
			startPx = Vector2.new(p.X.Scale * vp.X + p.X.Offset, p.Y.Scale * vp.Y + p.Y.Offset)
		end
	end))
	track(UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input == activeInput or input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = input.Position - startPos
			if delta.Magnitude > 8 then moved = true end
			if moved then
				local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
				local hw, hh = target.AbsoluteSize.X * 0.5, target.AbsoluteSize.Y * 0.5
				target.Position = UDim2.fromOffset(
					math.clamp(startPx.X + delta.X, hw + 6, vp.X - hw - 6),
					math.clamp(startPx.Y + delta.Y, hh + 6, vp.Y - hh - 40)
				)
			end
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if dragging and input == activeInput then
			dragging, activeInput = false, nil
			if not moved and onTap then onTap() end
		end
	end))
end

local transitioning = false
local function minimizeUI()
	if transitioning then return end
	transitioning = true
	ConfirmDimmer.Visible = false
	local t = tween(MainFrame, 0.18, { Size = UDim2.fromOffset(0, 0) })
	t.Completed:Wait()
	MainFrame.Visible = false
	HubBubble.Size = UDim2.fromOffset(0, 0)
	HubBubble.Visible = true
	tween(HubBubble, 0.18, { Size = UDim2.fromOffset(CONFIG.BubbleSize, CONFIG.BubbleSize) })
	transitioning = false
  end

local function restoreUI()
	if transitioning then return end
	transitioning = true
	local t = tween(HubBubble, 0.14, { Size = UDim2.fromOffset(0, 0) })
	t.Completed:Wait()
	HubBubble.Visible = false
	MainFrame.Size = UDim2.fromOffset(0, 0)
	MainFrame.Visible = true
	tween(MainFrame, 0.20, { Size = BASE_SIZE })
	transitioning = false
end

local function destroyUI()
	toggleIslandESP(false)
	for _, conn in ipairs(Connections) do
		if conn.Connected then conn:Disconnect() end
	end
	table.clear(Connections)
	table.clear(LEDGradients)
	ScreenGui:Destroy()
end

makeDraggable(TopBar, MainFrame, nil)
makeDraggable(HubBubble, HubBubble, restoreUI)

track(MinimizeBtn.MouseButton1Click:Connect(minimizeUI))
track(CloseBtn.MouseButton1Click:Connect(function()
	ConfirmBox.Size = UDim2.fromOffset(275, 125)
	ConfirmDimmer.Visible = true
	tween(ConfirmBox, 0.16, { Size = UDim2.fromOffset(315, 145) })
end))
track(CancelBtn.MouseButton1Click:Connect(function() ConfirmDimmer.Visible = false end))
track(ConfirmBtn.MouseButton1Click:Connect(destroyUI))

selectTab("Farmeo")
