--[[
    EGG SCANNER v2.1  ·  mobile friendly
    Escanea huevos/mascotas, extrae ingreso + rareza + imagen,
    ordena de mayor a menor y muestra el TOP 10 del día.
--]]

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting          = game:GetService("Lighting")
local UIS               = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

--==============================================================
-- CONFIG
--==============================================================
local CONFIG = {
    TOP_N      = 10,
    REFRESH_SEC= 30,
    POLL_SEC   = 0.5,
    AUTO_OPEN  = true,      -- abre el panel al ejecutar
    ACCENT     = Color3.fromRGB(255,186,60),
    BG         = Color3.fromRGB(16,16,20),
    BG2        = Color3.fromRGB(24,24,30),
    BG3        = Color3.fromRGB(33,33,42),
    TXT        = Color3.fromRGB(236,236,242),
    DIM        = Color3.fromRGB(148,148,164),
}

local ROOTS = { workspace, ReplicatedStorage, Lighting }

local K_INCOME = {"income","money","cash","value","worth","earn","persecond","permin","profit","yield","revenue","payout","ganancia","dinero","genera"}
local K_RARITY = {"rarity","tier","class","grade","rank","rareza","nivel"}
local K_IMAGE  = {"image","icon","thumbnail","photo","img","picture","imagen","texture"}
local K_EGG    = {"egg","huevo","crate","nest","spawn"}
local K_PET    = {"pet","mascota","creature","animal","mob"}

local RC = {
    comun=Color3.fromRGB(170,170,180), ["poco comun"]=Color3.fromRGB(110,210,120),
    raro=Color3.fromRGB(90,155,255), epico=Color3.fromRGB(180,95,255),
    legendario=Color3.fromRGB(255,190,60), mitico=Color3.fromRGB(255,90,130),
    secreto=Color3.fromRGB(0,240,215), divino=Color3.fromRGB(255,240,160),
}

--==============================================================
-- HELPERS
--==============================================================
local function low(s) return string.lower(tostring(s)) end

local function hit(name, keys)
    local n = low(name)
    for i = 1, #keys do
        if string.find(n, keys[i], 1, true) then return true end
    end
    return false
end

local function rarityColor(r)
    if not r then return RC.comun end
    local k = low(r)
    for key, col in pairs(RC) do
        if string.find(k, key, 1, true) then return col end
    end
    return RC.comun
end

local function money(n)
    n = math.floor(n + 0.5)
    if n >= 1e12 then return string.format("$%.2fT", n/1e12) end
    if n >= 1e9  then return string.format("$%.2fB", n/1e9) end
    if n >= 1e6  then return string.format("$%.2fM", n/1e6) end
    if n >= 1e3  then return string.format("$%.1fK", n/1e3) end
    return "$"..tostring(n)
end

local function assetId(v)
    if type(v) == "number" and v > 0 then return v end
    if type(v) == "string" then
        local id = v:match("%d+")
        return tonumber(id) or 0
    end
    return 0
end

--==============================================================
-- SCANNER
--==============================================================
local Scanner = { cache = {}, entries = {}, seen = {} }

function Scanner:classify(inst)
    local d = { income=nil, rarity=nil, image=nil, egg=nil }

    for _, c in ipairs(inst:GetDescendants()) do
        local n = c.Name
        if c:IsA("NumberValue") or c:IsA("IntValue") then
            if not d.income and hit(n, K_INCOME) then d.income = tonumber(c.Value) end
        elseif c:IsA("StringValue") then
            if not d.rarity and hit(n, K_RARITY) and c.Value ~= "" then
                d.rarity = tostring(c.Value)
            elseif not d.image and hit(n, K_IMAGE) and c.Value ~= "" then
                d.image = tostring(c.Value)
            elseif not d.egg and hit(n, K_EGG) and c.Value ~= "" then
                d.egg = tostring(c.Value)
            end
        elseif c:IsA("Decal") or c:IsA("Texture") then
            if not d.image and c.Texture ~= "" then d.image = c.Texture end
        end
    end

    for k, v in pairs(inst:GetAttributes()) do
        if not d.income and hit(k, K_INCOME) and tonumber(v) then
            d.income = tonumber(v)
        elseif not d.rarity and hit(k, K_RARITY) and type(v) == "string" and v ~= "" then
            d.rarity = v
        elseif not d.image and hit(k, K_IMAGE) and type(v) == "string" and v ~= "" then
            d.image = v
        elseif not d.egg and hit(k, K_EGG) and type(v) == "string" and v ~= "" then
            d.egg = v
        end
    end
    return d
end

function Scanner:isCandidate(inst)
    if not (inst:IsA("Model") or inst:IsA("Folder")) then return false end
    if hit(inst.Name, K_EGG) or hit(inst.Name, K_PET) then return true end
    for _, c in ipairs(inst:GetChildren()) do
        if c:IsA("ValueBase") and (hit(c.Name, K_INCOME) or hit(c.Name, K_RARITY)) then
            return true
        end
    end
    for k in pairs(inst:GetAttributes()) do
        if hit(k, K_INCOME) or hit(k, K_RARITY) then return true end
    end
    return false
end

function Scanner:scanRoot(root)
    local ok, desc = pcall(function() return root:GetDescendants() end)
    if not ok then return end
    for _, inst in ipairs(desc) do
        if not self.seen[inst] and self:isCandidate(inst) then
            self.seen[inst] = true
            local data = self:classify(inst)
            if data.income and data.income > 0 then
                local isEgg = hit(inst.Name, K_EGG)
                self.cache[inst] = {
                    model  = inst,
                    pet    = inst.Name,
                    egg    = data.egg or (isEgg and inst.Name or "Servidor"),
                    kind   = isEgg and "Huevo" or "Mascota",
                    rarity = data.rarity or "Común",
                    income = data.income,
                    image  = data.image,
                }
            end
        end
    end
end

function Scanner:fullScan()
    self.cache = {}
    self.seen  = {}
    for _, root in ipairs(ROOTS) do
        self:scanRoot(root)
    end
    self:rebuild()
end

function Scanner:rebuild()
    local list, map = {}, {}
    for _, e in pairs(self.cache) do
        local key = low(e.pet) .. "|" .. low(e.egg)
        if not map[key] or e.income > map[key].income then map[key] = e end
    end
    for _, e in pairs(map) do table.insert(list, e) end
    table.sort(list, function(a, b) return a.income > b.income end)
    self.entries = list
    if UI and UI.refresh then UI.refresh() end
end

function Scanner:watch()
    for _, root in ipairs(ROOTS) do
        root.DescendantAdded:Connect(function(d)
            task.delay(0.4, function()
                if d.Parent and not Scanner.seen[d] and Scanner:isCandidate(d) then
                    Scanner.seen[d] = true
                    local data = Scanner:classify(d)
                    if data.income and data.income > 0 then
                        Scanner.cache[d] = {
                            model=d, pet=d.Name,
                            egg = data.egg or "Servidor",
                            kind = hit(d.Name, K_EGG) and "Huevo" or "Mascota",
                            rarity = data.rarity or "Común",
                            income = data.income, image = data.image,
                        }
                        Scanner:rebuild()
                    end
                end
            end)
        end)
    end

    task.spawn(function()
        while true do
            task.wait(CONFIG.REFRESH_SEC)
            Scanner:fullScan()
        end
    end)
end

--==============================================================
-- DETECCIÓN DEL DÍA  (acepta "1:51", "1 minutos 51 segundos", "1m 51s")
--==============================================================
local DayWatch = { last = nil, day = 1 }

local function parseTimer(text)
    local t = low(text)
    local m, s = t:match("(%d+)%s*:%s*(%d%d)")
    if m then return tonumber(m)*60 + tonumber(s) end
    local a, b = t:match("(%d+)%s*minutos?%s*(%d+)%s*segundos?")
    if a then return tonumber(a)*60 + tonumber(b) end
    a, b = t:match("(%d+)%s*m%s*(%d+)%s*s")
    if a then return tonumber(a)*60 + tonumber(b) end
    a = t:match("(%d+)%s*segundos?")
    if a then return tonumber(a) end
    return nil
end

function DayWatch:find()
    for _, o in ipairs(PG:GetDescendants()) do
        if o:IsA("TextLabel") and o.Visible and #o.Text < 40 then
            local v = parseTimer(o.Text)
            if v and v > 0 and v <= 3600 then return o, v end
        end
    end
    return nil
end

function DayWatch:start()
    task.spawn(function()
        while true do
            task.wait(CONFIG.POLL_SEC)
            local label, val = self:find()
            if label then
                if self.last and val > self.last + 5 then
                    self.day += 1
                    Scanner:fullScan()
                end
                self.last = val
            else
                self.last = nil
            end
        end
    end)
end

--==============================================================
-- UI
--==============================================================
local UI = { open = false, tab = "top" }

local function mk(class, props)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    return o
end

function UI.build()
    local old = PG:FindFirstChild("EggScannerGui")
    if old then old:Destroy() end

    local gui = mk("ScreenGui", {
        Name = "EggScannerGui", ResetOnSpawn = false,
        IgnoreGuiInset = true, DisplayOrder = 999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    gui.Parent = PG

    local cam = workspace.CurrentCamera
    local vx = (cam and cam.ViewportSize.X > 0) and cam.ViewportSize.X or 800
    local vy = (cam and cam.ViewportSize.Y > 0) and cam.ViewportSize.Y or 600

    local w = math.min(430, vx - 60)
    local h = math.min(560, vy - 60)

    -- Botón flotante
    local btn = mk("TextButton", {
        Parent = gui, Size = UDim2.fromOffset(62,62),
        Position = UDim2.new(1, -80, 0.5, 40),
        BackgroundColor3 = Color3.fromRGB(22,22,26),
        Text = "🥚", TextSize = 27, BorderSizePixel = 0,
        AutoButtonColor = true, Font = Enum.Font.GothamBlack,
        Active = true, Selectable = true, ZIndex = 50,
    })
    mk("UICorner", {CornerRadius = UDim.new(1,0), Parent = btn})
    mk("UIStroke", {Color = CONFIG.ACCENT, Thickness = 2, Parent = btn})

    -- Panel
    local panel = mk("Frame", {
        Parent = gui, Size = UDim2.fromOffset(w,h),
        Position = UDim2.new(0.5,0,0.5,0),
        AnchorPoint = Vector2.new(0.5,0.5),
        BackgroundColor3 = CONFIG.BG, BorderSizePixel = 0,
        Visible = CONFIG.AUTO_OPEN, ZIndex = 10,
    })
    mk("UICorner", {CornerRadius = UDim.new(0,14), Parent = panel})
    mk("UIStroke", {Color = Color3.fromRGB(58,58,68), Thickness = 1, Parent = panel})
    UI.open = CONFIG.AUTO_OPEN

    -- Header
    mk("TextLabel", {
        Parent = panel, Size = UDim2.new(1,-70,0,50),
        Position = UDim2.fromOffset(16,0), BackgroundTransparency = 1,
        Text = "🥚  EGG SCANNER", TextColor3 = CONFIG.ACCENT,
        Font = Enum.Font.GothamBlack, TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 11,
    })
    mk("Frame", {
        Parent = panel, Size = UDim2.new(1,-32,0,2),
        Position = UDim2.fromOffset(16,50),
        BackgroundColor3 = CONFIG.ACCENT, BorderSizePixel = 0, ZIndex = 11,
    })

    local close = mk("TextButton", {
        Parent = panel, Size = UDim2.fromOffset(38,38),
        Position = UDim2.new(1,-50,0,8),
        BackgroundColor3 = Color3.fromRGB(40,40,46),
        Text = "✕", TextColor3 = Color3.fromRGB(225,225,225),
        Font = Enum.Font.GothamBold, TextSize = 16, BorderSizePixel = 0,
        Active = true, ZIndex = 12,
    })
    mk("UICorner", {CornerRadius = UDim.new(0,9), Parent = close})

    -- Tabs
    local tabs = mk("Frame", {
        Parent = panel, Size = UDim2.new(1,-32,0,36),
        Position = UDim2.fromOffset(16,58), BackgroundTransparency = 1, ZIndex = 11,
    })
    mk("UIListLayout", {Parent = tabs, FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0,7)})

    local function tabBtn(text, width)
        local b = mk("TextButton", {
            Parent = tabs, Size = UDim2.fromOffset(width,36),
            BackgroundColor3 = Color3.fromRGB(32,32,38),
            Text = text, TextColor3 = Color3.fromRGB(200,200,205),
            Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0,
            Active = true, ZIndex = 12,
        })
        mk("UICorner", {CornerRadius = UDim.new(0,8), Parent = b})
        return b
    end

    local tTop = tabBtn("TOP 10 HOY", math.floor((w-32-7-44)/2))
    local tAll = tabBtn("CATÁLOGO", math.floor((w-32-7-44)/2))
    local tRef = mk("TextButton", {
        Parent = tabs, Size = UDim2.fromOffset(44,36),
        BackgroundColor3 = Color3.fromRGB(32,32,38),
        Text = "⟳", TextColor3 = CONFIG.ACCENT,
        Font = Enum.Font.GothamBold, TextSize = 17, BorderSizePixel = 0,
        Active = true, ZIndex = 12,
    })
    mk("UICorner", {CornerRadius = UDim.new(0,8), Parent = tRef})

    -- Buscador
    local search = mk("TextBox", {
        Parent = panel, Size = UDim2.new(1,-32,0,32),
        Position = UDim2.fromOffset(16,100),
        BackgroundColor3 = Color3.fromRGB(28,28,34),
        Text = "", PlaceholderText = "Buscar mascota o huevo...",
        PlaceholderColor3 = Color3.fromRGB(110,110,120),
        TextColor3 = CONFIG.TXT, Font = Enum.Font.Gotham, TextSize = 13,
        BorderSizePixel = 0, ClearTextOnFocus = false, ZIndex = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    mk("UICorner", {CornerRadius = UDim.new(0,8), Parent = search})
    mk("UIPadding", {PaddingLeft = UDim.new(0,10), Parent = search})

    -- Lista
    local scroll = mk("ScrollingFrame", {
        Parent = panel, Size = UDim2.new(1,-32,1,-182),
        Position = UDim2.fromOffset(16,140),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 11,
        ScrollBarThickness = 4, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    })
    mk("UIListLayout", {Parent = scroll, Padding = UDim.new(0,7)})

    local footer = mk("TextLabel", {
        Parent = panel, Size = UDim2.new(1,-32,0,18),
        Position = UDim2.new(0,16,1,-24), BackgroundTransparency = 1,
        Text = "Escaneando...", TextColor3 = CONFIG.DIM,
        Font = Enum.Font.Gotham, TextSize = 11, ZIndex = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    })

    UI.scroll, UI.footer, UI.search = scroll, footer, search

    -- FILA
    function UI.row(entry, i)
        local row = mk("Frame", {
            Parent = scroll, Size = UDim2.new(1,-8,0,62),
            BackgroundColor3 = i % 2 == 0 and CONFIG.BG3 or CONFIG.BG2,
            BorderSizePixel = 0, ZIndex = 12,
        })
        mk("UICorner", {CornerRadius = UDim.new(0,10), Parent = row})
        mk("UIStroke", {Color = rarityColor(entry.rarity), Thickness = 1.4, Transparency = 0.45, Parent = row})

        mk("TextLabel", {
            Parent = row, Size = UDim2.fromOffset(30,62), BackgroundTransparency = 1,
            Text = "#"..i, ZIndex = 13,
            TextColor3 = i <= 3 and CONFIG.ACCENT or Color3.fromRGB(135,135,145),
            Font = Enum.Font.GothamBlack, TextSize = i <= 3 and 16 or 12,
        })

        local holder = mk("Frame", {
            Parent = row, Size = UDim2.fromOffset(46,46),
            Position = UDim2.fromOffset(32,8),
            BackgroundColor3 = Color3.fromRGB(40,40,48),
            BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 13,
        })
        mk("UICorner", {CornerRadius = UDim.new(0,8), Parent = holder})

        local id = assetId(entry.image)
        if id > 0 then
            mk("ImageLabel", {
                Parent = holder, Size = UDim2.fromScale(1,1),
                BackgroundTransparency = 1, ZIndex = 14,
                Image = "rbxthumb://type=Asset&id="..id.."&w=150&h=150",
                ScaleType = Enum.ScaleType.Fit,
            })
        else
            mk("TextLabel", {
                Parent = holder, Size = UDim2.fromScale(1,1),
                BackgroundTransparency = 1, Text = "?",
                TextColor3 = CONFIG.DIM, Font = Enum.Font.GothamBlack,
                TextSize = 18, ZIndex = 14,
            })
        end

        local info = mk("Frame", {
            Parent = row, Size = UDim2.new(1,-216,1,0),
            Position = UDim2.fromOffset(86,0), BackgroundTransparency = 1, ZIndex = 13,
        })
        mk("TextLabel", {
            Parent = info, Size = UDim2.new(1,0,0,19),
            Position = UDim2.fromOffset(0,8), BackgroundTransparency = 1, ZIndex = 14,
            Text = entry.pet, TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = CONFIG.TXT, Font = Enum.Font.GothamBold, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
        })
        mk("TextLabel", {
            Parent = info, Size = UDim2.new(1,0,0,15),
            Position = UDim2.fromOffset(0,27), BackgroundTransparency = 1, ZIndex = 14,
            Text = entry.egg, TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Color3.fromRGB(125,125,135), Font = Enum.Font.Gotham,
            TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
        })

        local pill = mk("Frame", {
            Parent = info, Size = UDim2.fromOffset(92,17),
            Position = UDim2.fromOffset(0,44),
            BackgroundColor3 = rarityColor(entry.rarity),
            BackgroundTransparency = 0.78, BorderSizePixel = 0, ZIndex = 14,
        })
        mk("UICorner", {CornerRadius = UDim.new(1,0), Parent = pill})
        mk("TextLabel", {
            Parent = pill, Size = UDim2.fromScale(1,1),
            BackgroundTransparency = 1, Text = entry.rarity,
            TextColor3 = rarityColor(entry.rarity),
            Font = Enum.Font.GothamBold, TextSize = 10, ZIndex = 15,
        })

        mk("TextLabel", {
            Parent = row, Size = UDim2.fromOffset(92,62),
            Position = UDim2.new(1,-96,0,0), BackgroundTransparency = 1, ZIndex = 13,
            Text = money(entry.income),
            TextColor3 = Color3.fromRGB(110,240,150),
            Font = Enum.Font.GothamBlack, TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Right,
        })
    end

    -- REFRESH
    function UI.refresh()
        for _, c in ipairs(scroll:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() end
        end

        local list = Scanner.entries or {}
        local f = low(UI.search.Text)
        local shown = {}

        for _, e in ipairs(list) do
            if f == "" or string.find(low(e.pet), f, 1, true) or string.find(low(e.egg), f, 1, true) then
                table.insert(shown, e)
            end
        end

        if UI.tab == "top" then
            local cut = {}
            for i = 1, math.min(CONFIG.TOP_N, #shown) do cut[i] = shown[i] end
            shown = cut
        end

        if #shown == 0 then
            local msg = mk("TextLabel", {
                Parent = scroll, Size = UDim2.new(1,-8,0,120),
                BackgroundColor3 = CONFIG.BG2, BorderSizePixel = 0, ZIndex = 12,
                Text = "Sin datos de ingresos en este servidor.\nEl juego no replica los valores al cliente.",
                TextWrapped = true, TextColor3 = CONFIG.DIM,
                Font = Enum.Font.Gotham, TextSize = 12,
            })
            mk("UICorner", {CornerRadius = UDim.new(0,10), Parent = msg})
        else
            for i, e in ipairs(shown) do UI.row(e, i) end
        end

        footer.Text = string.format(
            "Día %d · %d items · %d mostrados · %s",
            DayWatch.day, #list, #shown, os.date("%H:%M:%S")
        )
    end

    -- EVENTOS (Activated funciona con mouse y con toque)
    local lastTap = 0
    local function togglePanel()
        local now = os.clock()
        if now - lastTap < 0.3 then return end
        lastTap = now
        UI.open = not UI.open
        panel.Visible = UI.open
    end

    btn.Activated:Connect(togglePanel)
    btn.MouseButton1Click:Connect(function() end)  -- evita conflicto
    close.Activated:Connect(function()
        UI.open = false
        panel.Visible = false
    end)
    tRef.Activated:Connect(function() Scanner:fullScan() end)
    search:GetPropertyChangedSignal("Text"):Connect(function() UI.refresh() end)

    local function setTab(name, on, off)
        UI.tab = name
        on.BackgroundColor3 = CONFIG.ACCENT
        on.TextColor3 = Color3.fromRGB(20,20,20)
        off.BackgroundColor3 = Color3.fromRGB(32,32,38)
        off.TextColor3 = Color3.fromRGB(200,200,205)
        UI.refresh()
    end
    tTop.Activated:Connect(function() setTab("top", tTop, tAll) end)
    tAll.Activated:Connect(function() setTab("all", tAll, tTop) end)

    -- Arrastrar con el dedo
    local dragging, startPos, startInput = false, nil, nil
    panel.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            startInput = input.Position
            startPos = panel.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = input.Position - startInput
            panel.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)

    setTab("top", tTop, tAll)
end

--==============================================================
-- INIT
--==============================================================
UI.build()
Scanner:fullScan()
Scanner:watch()
DayWatch:start()
print("[EggScanner v2.1] Activo")
