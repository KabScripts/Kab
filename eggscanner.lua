--[[
    EGG SCANNER v2.0
    Escanea huevos/mascotas, extrae ingreso + rareza + imagen,
    ordena de mayor a menor y muestra el TOP 10 del día.
    Roots: workspace / ReplicatedStorage / Lighting
--]]

local Players          = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local Lighting         = game:GetService("Lighting")
local RunService       = game:GetService("RunService")
local TweenService     = game:GetService("TweenService")

local LP  = Players.LocalPlayer
local PG  = LP:WaitForChild("PlayerGui")

--==============================================================
-- 1) CONFIG
--==============================================================
local CONFIG = {
    TOP_N        = 10,
    REFRESH_SEC  = 30,     -- re-escaneo de respaldo
    POLL_SEC     = 0.5,    -- vigilancia del reloj del día
    MAX_DEPTH    = 8,
    ROOTS        = { workspace, ReplicatedStorage, Lighting },
    ACCENT       = Color3.fromRGB(255, 186, 60),
    BG           = Color3.fromRGB(16, 16, 20),
    BG2          = Color3.fromRGB(24, 24, 30),
    BG3          = Color3.fromRGB(33, 33, 42),
    TXT          = Color3.fromRGB(236, 236, 242),
    DIM          = Color3.fromRGB(148, 148, 164),
}

local K_INCOME = {"income","money","cash","value","worth","earn","persecond","permin","profit","yield","revenue","payout","ganancia","dinero"}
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
-- 2) HELPERS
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
-- 3) SCANNER
--==============================================================
local Scanner = { cache = {}, entries = {}, seen = {} }

function Scanner:classify(inst)
    local d = { income = nil, rarity = nil, image = nil, egg = nil }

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
        if self.seen[inst] then continue end
        if self:isCandidate(inst) then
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
    for _, root in ipairs(CONFIG.ROOTS) do
        self:scanRoot(root)
    end
    self:rebuild()
end

function Scanner:rebuild()
    local list, map = {}, {}
    for _, e in pairs(self.cache) do
        local key = low(e.pet) .. "|" .. low(e.egg)
        if not map[key] or e.income > map[key].income then
            map[key] = e
        end
    end
    for _, e in pairs(map) do table.insert(list, e) end
    table.sort(list, function(a, b) return a.income > b.income end)

    self.entries = list
    if UI and UI.refresh then UI.refresh() end
end

function Scanner:watch()
    local conns = {}
    for _, root in ipairs(CONFIG.ROOTS) do
        table.insert(conns, root.DescendantAdded:Connect(function(d)
            task.delay(0.4, function()
                if d.Parent and self:isCandidate(d) and not self.seen[d] then
                    self.seen[d] = true
                    local data = self:classify(d)
                    if data.income and data.income > 0 then
                        self.cache[d] = {
                            model = d, pet = d.Name,
                            egg = data.egg or "Servidor",
                            kind = hit(d.Name, K_EGG) and "Huevo" or "Mascota",
                            rarity = data.rarity or "Común",
                            income = data.income, image = data.image,
                        }
                        self:rebuild()
                    end
                end
            end)
        end))
    end

    task.spawn(function()
        while true do
            task.wait(CONFIG.REFRESH_SEC)
            self:fullScan()
        end
    end)
end

--==============================================================
-- 4) DETECCIÓN DEL REINICIO DEL DÍA
--==============================================================
local DayWatch = { last = nil, label = nil, day = 1 }

function DayWatch:find()
    for _, o in ipairs(PG:GetDescendants()) do
        if o:IsA("TextLabel") and o.Visible then
            local m, s = o.Text:match("(%d+)%s*:%s*(%d%d)")
            if m and s then
                local total = tonumber(m)*60 + tonumber(s)
                if total > 0 and total <= 3600 then return o, total end
            end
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
                    if UI and UI.refresh then UI.refresh() end
                end
                self.last = val
            else
                self.last = nil
            end
        end
    end)
end

--==============================================================
-- 5) UI
--==============================================================
local UI = { open = false, tab = "top", filter = "", rarity = "Todas" }

local function mk(class, props, kids)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    if kids then for _, c in ipairs(kids) do c.Parent = o end end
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

    -- Botón flotante
    local btn = mk("TextButton", {
        Parent = gui, Size = UDim2.fromOffset(56,56),
        Position = UDim2.new(1,-76,0.5,0),
        BackgroundColor3 = Color3.fromRGB(22,22,26),
        Text = "🥚", TextSize = 26, BorderSizePixel = 0,
        AutoButtonColor = true, Font = Enum.Font.GothamBlack,
    })
    mk("UICorner", {CornerRadius = UDim.new(1,0), Parent = btn})
    mk("UIStroke", {Color = CONFIG.ACCENT, Thickness = 2, Parent = btn})

    -- Panel
    local panel = mk("Frame", {
        Parent = gui, Size = UDim2.fromOffset(430,570),
        Position = UDim2.new(1,-460,0.5,-285),
        BackgroundColor3 = CONFIG.BG, BorderSizePixel = 0,
        Visible = false,
    })
    mk("UICorner", {CornerRadius = UDim.new(0,14), Parent = panel})
    mk("UIStroke", {Color = Color3.fromRGB(58,58,68), Thickness = 1, Parent = panel})

    -- Header
    mk("TextLabel", {
        Parent = panel, Size = UDim2.new(1,-70,0,52),
        Position = UDim2.fromOffset(18,0), BackgroundTransparency = 1,
        Text = "🥚  EGG SCANNER", TextColor3 = CONFIG.ACCENT,
        Font = Enum.Font.GothamBlack, TextSize = 19,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    mk("Frame", {
        Parent = panel, Size = UDim2.new(1,-36,0,2),
        Position = UDim2.fromOffset(18,52),
        BackgroundColor3 = CONFIG.ACCENT, BorderSizePixel = 0,
    })

    local close = mk("TextButton", {
        Parent = panel, Size = UDim2.fromOffset(32,32),
        Position = UDim2.new(1,-44,0,10),
        BackgroundColor3 = Color3.fromRGB(40,40,46),
        Text = "✕", TextColor3 = Color3.fromRGB(225,225,225),
        Font = Enum.Font.GothamBold, TextSize = 15, BorderSizePixel = 0,
    })
    mk("UICorner", {CornerRadius = UDim.new(0,8), Parent = close})

    -- Tabs
    local tabs = mk("Frame", {
        Parent = panel, Size = UDim2.new(1,-36,0,36),
        Position = UDim2.fromOffset(18,60), BackgroundTransparency = 1,
    })
    mk("UIListLayout", {Parent = tabs, FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0,8)})

    local function tabBtn(text)
        local b = mk("TextButton", {
            Parent = tabs, Size = UDim2.fromOffset(133,36),
            BackgroundColor3 = Color3.fromRGB(32,32,38),
            Text = text, TextColor3 = Color3.fromRGB(200,200,205),
            Font = Enum.Font.GothamBold, TextSize = 13, BorderSizePixel = 0,
        })
        mk("UICorner", {CornerRadius = UDim.new(0,8), Parent = b})
        return b
    end
    local tTop = tabBtn("TOP 10 HOY")
    local tAll = tabBtn("CATÁLOGO")
    local tRef = mk("TextButton", {
        Parent = tabs, Size = UDim2.fromOffset(48,36),
        BackgroundColor3 = Color3.fromRGB(32,32,38),
        Text = "⟳", TextColor3 = CONFIG.ACCENT,
        Font = Enum.Font.GothamBold, TextSize = 17, BorderSizePixel = 0,
    })
    mk("UICorner", {CornerRadius = UDim.new(0,8), Parent = tRef})

    -- Buscador
    local search = mk("TextBox", {
        Parent = panel, Size = UDim2.new(1,-36,0,32),
        Position = UDim2.fromOffset(18,104),
        BackgroundColor3 = Color3.fromRGB(28,28,34),
        Text = "", PlaceholderText = "Buscar mascota o huevo...",
        PlaceholderColor3 = Color3.fromRGB(110,110,120),
        TextColor3 = CONFIG.TXT, Font = Enum.Font.Gotham, TextSize = 13,
        BorderSizePixel = 0, ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    mk("UICorner", {CornerRadius = UDim.new(0,8), Parent = search})
    mk("UIPadding", {PaddingLeft = UDim.new(0,10), Parent = search})

    -- Lista
    local scroll = mk("ScrollingFrame", {
        Parent = panel, Size = UDim2.new(1,-36,1,-190),
        Position = UDim2.fromOffset(18,146),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 4, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    })
    mk("UIListLayout", {Parent = scroll, Padding = UDim.new(0,7)})

    -- Footer
    local footer = mk("TextLabel", {
        Parent = panel, Size = UDim2.new(1,-36,0,18),
        Position = UDim2.new(0,18,1,-26), BackgroundTransparency = 1,
        Text = "Escaneando...", TextColor3 = CONFIG.DIM,
        Font = Enum.Font.Gotham, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    })

    UI.gui, UI.panel, UI.scroll, UI.footer = gui, panel, scroll, footer
    UI.tTop, UI.tAll, UI.search = tTop, tAll, search

    -- ROW
    function UI.row(entry, i)
        local row = mk("Frame", {
            Parent = scroll, Size = UDim2.new(1,-8,0,64),
            BackgroundColor3 = i % 2 == 0 and CONFIG.BG3 or CONFIG.BG2,
            BorderSizePixel = 0,
        })
        mk("UICorner", {CornerRadius = UDim.new(0,10), Parent = row})
        mk("UIStroke", {Color = rarityColor(entry.rarity), Thickness = 1.4, Transparency = 0.45, Parent = row})

        mk("TextLabel", {
            Parent = row, Size = UDim2.fromOffset(32,64), BackgroundTransparency = 1,
            Text = "#"..i,
            TextColor3 = i <= 3 and CONFIG.ACCENT or Color3.fromRGB(135,135,145),
            Font = Enum.Font.GothamBlack, TextSize = i <= 3 and 17 or 13,
        })

        local holder = mk("Frame", {
            Parent = row, Size = UDim2.fromOffset(50,50),
            Position = UDim2.fromOffset(36,7),
            BackgroundColor3 = Color3.fromRGB(40,40,48),
            BorderSizePixel = 0, ClipsDescendants = true,
        })
        mk("UICorner", {CornerRadius = UDim.new(0,8), Parent = holder})

        local id = assetId(entry.image)
        if id > 0 then
            mk("ImageLabel", {
                Parent = holder, Size = UDim2.fromScale(1,1),
                BackgroundTransparency = 1,
                Image = "rbxthumb://type=Asset&id="..id.."&w=150&h=150",
                ScaleType = Enum.ScaleType.Fit,
            })
        elseif entry.model and entry.model:IsA("Model") then
            local vp = mk("ViewportFrame", {
                Parent = holder, Size = UDim2.fromScale(1,1),
                BackgroundTransparency = 1,
                Ambient = Color3.fromRGB(190,190,200),
                LightColor = Color3.fromRGB(255,255,255),
                LightDirection = Vector3.new(-1,-1,-1),
            })
            local clone = entry.model:Clone()
            clone.Parent = vp
            local okBox, cf, size = pcall(function()
                return clone:GetBoundingBox()
            end)
            if okBox then
                local cam = mk("Camera", {Parent = vp, FieldOfView = 32})
                vp.CurrentCamera = cam
                local maxDim = math.max(size.X, size.Y, size.Z)
                local dist = maxDim * 2.6 + 2
                cam.CFrame = CFrame.lookAt(
                    cf.Position + Vector3.new(dist*0.65, dist*0.45, dist*0.85),
                    cf.Position
                )
            end
        else
            mk("TextLabel", {
                Parent = holder, Size = UDim2.fromScale(1,1),
                BackgroundTransparency = 1, Text = "?",
                TextColor3 = CONFIG.DIM, Font = Enum.Font.GothamBlack, TextSize = 18,
            })
        end

        local info = mk("Frame", {
            Parent = row, Size = UDim2.new(1,-230,1,0),
            Position = UDim2.fromOffset(94,0), BackgroundTransparency = 1,
        })
        mk("TextLabel", {
            Parent = info, Size = UDim2.new(1,0,0,20),
            Position = UDim2.fromOffset(0,9), BackgroundTransparency = 1,
            Text = entry.pet, TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = CONFIG.TXT, Font = Enum.Font.GothamBold, TextSize = 13.5,
            TextXAlignment = Enum.TextXAlignment.Left,
        })
        mk("TextLabel", {
            Parent = info, Size = UDim2.new(1,0,0,16),
            Position = UDim2.fromOffset(0,29), BackgroundTransparency = 1,
            Text = entry.egg, TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Color3.fromRGB(125,125,135), Font = Enum.Font.Gotham, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
        })

        local pill = mk("Frame", {
            Parent = info, Size = UDim2.fromOffset(96,18),
            Position = UDim2.fromOffset(0,46),
            BackgroundColor3 = rarityColor(entry.rarity),
            BackgroundTransparency = 0.78, BorderSizePixel = 0,
        })
        mk("UICorner", {CornerRadius = UDim.new(1,0), Parent = pill})
        mk("TextLabel", {
            Parent = pill, Size = UDim2.fromScale(1,1), BackgroundTransparency = 1,
            Text = entry.rarity, TextColor3 = rarityColor(entry.rarity),
            Font = Enum.Font.GothamBold, TextSize = 10,
        })

        mk("TextLabel", {
            Parent = row, Size = UDim2.fromOffset(96,64),
            Position = UDim2.new(1,-100,0,0), BackgroundTransparency = 1,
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

        local list = Scanner.entries
        local f = low(UI.search.Text)

        local shown = {}
        for _, e in ipairs(list) do
            local okText = (f == "") or string.find(low(e.pet), f, 1, true) or string.find(low(e.egg), f, 1, true)
            if okText then table.insert(shown, e) end
        end

        if UI.tab == "top" then
            local cut = {}
            for i = 1, math.min(CONFIG.TOP_N, #shown) do cut[i] = shown[i] end
            shown = cut
        end

        for i, e in ipairs(shown) do UI.row(e, i) end

        footer.Text = string.format(
            "Día %d · %d items · %d mostrados · %s",
            DayWatch.day, #list, #shown, os.date("%H:%M:%S")
        )
    end

    -- Eventos
    btn.MouseButton1Click:Connect(function()
        UI.open = not UI.open
        panel.Visible = UI.open
    end)
    close.MouseButton1Click:Connect(function()
        UI.open = false; panel.Visible = false
    end)
    tRef.MouseButton1Click:Connect(function()
        Scanner:fullScan()
    end)
    search:GetPropertyChangedSignal("Text"):Connect(function() UI.refresh() end)

    local function setTab(name, on, off)
        UI.tab = name
        on.BackgroundColor3 = CONFIG.ACCENT
        on.TextColor3 = Color3.fromRGB(20,20,20)
        off.BackgroundColor3 = Color3.fromRGB(32,32,38)
        off.TextColor3 = Color3.fromRGB(200,200,205)
        UI.refresh()
    end
    tTop.MouseButton1Click:Connect(function() setTab("top", tTop, tAll) end)
    tAll.MouseButton1Click:Connect(function() setTab("all", tAll, tTop) end)

    -- Drag
    local dragging, startPos, startInput = false, nil, nil
    panel.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            startPos = panel.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - startInput
            panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    setTab("top", tTop, tAll)
end

--==============================================================
-- 6) INIT
--==============================================================
UI.build()
Scanner:fullScan()
Scanner:watch()
DayWatch:start()
print("[EggScanner v2.0] Activo. Botón 🥚 en el borde derecho.")
