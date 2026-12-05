--[[
    EGG SCANNER v4.0 · EGG PREVIEW CARD
    Escanea los huevos spawneados en el servidor, renderiza preview 3D,
    extrae rareza + valor + mascota y los ordena de mayor a menor.
--]]

local Players = game:GetService("Players")
local UIS     = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

--==============================================================
-- CONFIG
--==============================================================
local CONFIG = {
    TOP_N     = 10,
    AUTO_OPEN = true,
    ACCENT    = Color3.fromRGB(255,186,60),
    BG        = Color3.fromRGB(16,16,20),
    BG2       = Color3.fromRGB(24,24,30),
    BG3       = Color3.fromRGB(33,33,42),
    TXT       = Color3.fromRGB(236,236,242),
    DIM       = Color3.fromRGB(148,148,164),
    GREEN     = Color3.fromRGB(110,240,150),
}

local K_EGG    = {"egg","huevo","crate","nest","spawn","nido"}
local K_MONEY  = {"value","worth","price","income","money","cash","cost","valor","precio"}
local K_RARITY = {"rarity","tier","grade","class","rareza"}
local K_PET    = {"pet","mascota","creature","animal","dragon"}
local K_IMAGE  = {"image","icon","decal","texture","photo","img"}

local RARITY_ORDER = {
    comun=1, ["poco comun"]=2, raro=3, epico=4,
    legendario=5, mitico=6, secreto=7, divino=8,
}

local RARITY_WORDS = {
    "comun","common","poco comun","uncommon","raro","rare","epico","epic",
    "legendario","legendary","mitico","mythic","secreto","secret","divino","divine",
}

local RC = {
    comun=Color3.fromRGB(170,170,180), ["poco comun"]=Color3.fromRGB(110,210,120),
    raro=Color3.fromRGB(90,155,255), epico=Color3.fromRGB(180,95,255),
    legendario=Color3.fromRGB(255,190,60), mitico=Color3.fromRGB(255,90,130),
    secreto=Color3.fromRGB(0,240,215), divino=Color3.fromRGB(255,240,160),
}

local UI, DayWatch, Scanner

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

local function parseMoney(v)
    if type(v) == "number" then return v > 0 and v or nil end
    if type(v) ~= "string" then return nil end
    local s = v:gsub("[%$%s,]", "")
    local num, suf = s:match("([%d%.]+)([KkMmBbTt]?)")
    if not num then return nil end
    local n = tonumber(num)
    if not n then return nil end
    local mult = ({K=1e3, M=1e6, B=1e9, T=1e12})[(suf or ""):upper()] or 1
    return n * mult
end

local function money(n)
    n = math.floor(n + 0.5)
    if n >= 1e12 then return "$%.2fT":format(n/1e12) end
    if n >= 1e9  then return "$%.2fB":format(n/1e9) end
    if n >= 1e6  then return "$%.2fM":format(n/1e6) end
    if n >= 1e3  then return "$%.1fK":format(n/1e3) end
    return "$"..tostring(n)
end

local function rarityColor(r)
    if not r then return RC.comun end
    local k = low(r)
    for key, col in pairs(RC) do
        if string.find(k, key, 1, true) then return col end
    end
    return RC.comun
end

local function rarityWeight(r)
    if not r then return 0 end
    local k = low(r)
    for word, w in pairs(RARITY_ORDER) do
        if string.find(k, word, 1, true) then return w end
    end
    return 0
end

local function findRarityWord(text)
    local t = low(text)
    for _, w in ipairs(RARITY_WORDS) do
        if string.find(t, w, 1, true) then return w end
    end
    return nil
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
Scanner = { eggs = {}, entries = {}, dirty = false, lastSig = "" }

function Scanner:isEgg(inst)
    if not inst:IsA("Model") then return false end
    if hit(inst.Name, K_EGG) then return true end
    local p = inst.Parent
    if p and (hit(p.Name, K_EGG) or hit(p.Name, {"nest","nido","spawner"})) then return true end
    -- Modelo con BillboardGui y algún Value dentro
    local hasBill = false
    for _, d in ipairs(inst:GetChildren()) do
        if d:IsA("BillboardGui") then hasBill = true break end
    end
    return hasBill
end

function Scanner:extract(model)
    local e = {
        model = model,
        name  = model.Name,
        rarity = nil,
        value  = 0,
        pet    = nil,
        image  = nil,
        raw    = {},
    }

    -- 1) Atributos del modelo
    for k, v in pairs(model:GetAttributes()) do
        table.insert(e.raw, k .. "=" .. tostring(v))
        if not e.rarity and hit(k, K_RARITY) and type(v) == "string" then
            e.rarity = v
        elseif hit(k, K_MONEY) then
            local n = parseMoney(v)
            if n and n > e.value then e.value = n end
        elseif not e.pet and hit(k, K_PET) and type(v) == "string" and #v < 45 then
            e.pet = v
        end
    end

    -- 2) Hijos y descendientes
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("ValueBase") then
            local n = d.Name
            if d:IsA("StringValue") then
                table.insert(e.raw, n .. "=" .. tostring(d.Value))
                if not e.rarity and hit(n, K_RARITY) then
                    e.rarity = tostring(d.Value)
                elseif not e.pet and hit(n, K_PET) and #tostring(d.Value) < 45 then
                    e.pet = tostring(d.Value)
                elseif hit(n, K_MONEY) then
                    local v = parseMoney(d.Value)
                    if v and v > e.value then e.value = v end
                end
            else
                if hit(n, K_MONEY) then
                    local v = parseMoney(d.Value)
                    if v and v > e.value then e.value = v end
                end
            end
        elseif d:IsA("Decal") or d:IsA("Texture") then
            if not e.image and d.Texture ~= "" then e.image = d.Texture end
        elseif d:IsA("BillboardGui") then
            for _, t in ipairs(d:GetDescendants()) do
                if t:IsA("TextLabel") and t.Text ~= "" then
                    local txt = t.Text
                    table.insert(e.raw, "text=" .. txt)
                    local v = txt:match("%$%s*([%d%.]+)%s*([KkMmBb]?)")
                    if v then
                        local n = parseMoney(v .. (txt:match("%$%s*[%d%.]+%s*([KkMmBb])") or ""))
                        if n and n > e.value then e.value = n end
                    end
                    if not e.rarity then
                        local rw = findRarityWord(txt)
                        if rw then e.rarity = rw end
                    end
                    if not e.pet and #txt < 40 and not txt:match("%$") then
                        e.pet = txt
                    end
                end
            end
        end
    end

    -- 3) Nombre legible
    if e.name:match("^[%w_]+$") and #e.name > 18 then
        e.name = e.pet or e.name
    end
    e.name   = e.name:gsub("_", " ")
    e.rarity = e.rarity or "Común"

    return e
end

function Scanner:scan()
    self.eggs = {}
    for _, inst in ipairs(workspace:GetDescendants()) do
        if self:isEgg(inst) then
            local ok, e = pcall(function() return self:extract(inst) end)
            if ok and e then
                self.eggs[e.model] = e
            end
        end
    end
    self:rebuild()
end

function Scanner:rebuild()
    local list = {}
    for _, e in pairs(self.eggs) do table.insert(list, e) end

    table.sort(list, function(a, b)
        if a.value ~= b.value then return a.value > b.value end
        return rarityWeight(a.rarity) > rarityWeight(b.rarity)
    end)

    local sig = ""
    for i = 1, math.min(#list, 30) do
        sig = sig .. list[i].name .. ":" .. list[i].value .. ";"
    end
    if sig ~= self.lastSig then
        self.lastSig = sig
        self.entries = list
        if UI and UI.refresh then UI.refresh() end
    else
        self.entries = list
    end
end

function Scanner:watch()
    local pending = false
    local function schedule()
        if pending then return end
        pending = true
        task.delay(0.4, function()
            pending = false
            pcall(function() Scanner:scan() end)
        end)
    end

    workspace.DescendantAdded:Connect(function(d)
        if d:IsA("Model") then schedule() end
    end)
    workspace.DescendantRemoving:Connect(function(d)
        if d:IsA("Model") then schedule() end
    end)

    task.spawn(function()
        while true do
            task.wait(15)
            pcall(function() Scanner:scan() end)
        end
    end)
end

--==============================================================
-- DÍA
--==============================================================
DayWatch = { last = nil, day = 1 }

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

function DayWatch:start()
    task.spawn(function()
        while true do
            task.wait(0.5)
            local found, val
            for _, o in ipairs(PG:GetDescendants()) do
                if o:IsA("TextLabel") and o.Visible and #o.Text < 40 then
                    local v = parseTimer(o.Text)
                    if v and v > 0 and v <= 3600 then found, val = o, v break end
                end
            end
            if found then
                if self.last and val > self.last + 5 then
                    self.day += 1
                    pcall(function() Scanner:scan() end)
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
UI = { open = false, tab = "top" }

local function mk(class, props)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    return o
end

local function preview(model, holder)
    local vp = mk("ViewportFrame", {
        Parent = holder, Size = UDim2.fromScale(1,1),
        BackgroundTransparency = 1,
        Ambient = Color3.fromRGB(190,190,200),
        LightColor = Color3.fromRGB(255,255,255),
        LightDirection = Vector3.new(-1,-1,-1),
    })
    local ok, clone = pcall(function() return model:Clone() end)
    if not ok or not clone then return end
    clone.Parent = vp
    local okBox, cf, size = pcall(function() return clone:GetBoundingBox() end)
    if okBox and size then
        local cam = mk("Camera", {Parent = vp, FieldOfView = 32})
        vp.CurrentCamera = cam
        local maxDim = math.max(size.X, size.Y, size.Z, 1)
        local dist = maxDim * 2.6 + 2
        cam.CFrame = CFrame.lookAt(
            cf.Position + Vector3.new(dist*0.65, dist*0.45, dist*0.85),
            cf.Position
        )
    end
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
    local vx = (cam and cam.ViewportSize.X > 100) and cam.ViewportSize.X or 800
    local vy = (cam and cam.ViewportSize.Y > 100) and cam.ViewportSize.Y or 600
    local w = math.min(430, vx - 60)
    local h = math.min(560, vy - 60)

    local btn = mk("TextButton", {
        Parent = gui, Size = UDim2.fromOffset(62,62),
        Position = UDim2.new(1,-80,0.5,40),
        BackgroundColor3 = Color3.fromRGB(22,22,26),
        Text = "🥚", TextSize = 27, BorderSizePixel = 0,
        AutoButtonColor = true, Font = Enum.Font.GothamBlack,
        Active = true, ZIndex = 50,
    })
    mk("UICorner", {CornerRadius = UDim.new(1,0), Parent = btn})
    mk("UIStroke", {Color = CONFIG.ACCENT, Thickness = 2, Parent = btn})

    local panel = mk("Frame", {
        Parent = gui, Size = UDim2.fromOffset(w,h),
        Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5),
        BackgroundColor3 = CONFIG.BG, BorderSizePixel = 0,
        Visible = CONFIG.AUTO_OPEN, ZIndex = 10,
    })
    mk("UICorner", {CornerRadius = UDim.new(0,14), Parent = panel})
    mk("UIStroke", {Color = Color3.fromRGB(58,58,68), Thickness = 1, Parent = panel})
    UI.open = CONFIG.AUTO_OPEN

    mk("TextLabel", {
        Parent = panel, Size = UDim2.new(1,-70,0,50),
        Position = UDim2.fromOffset(16,0), BackgroundTransparency = 1, ZIndex = 11,
        Text = "🥚  EGG PREVIEW", TextColor3 = CONFIG.ACCENT,
        Font = Enum.Font.GothamBlack, TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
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

    local tabs = mk("Frame", {
        Parent = panel, Size = UDim2.new(1,-32,0,36),
        Position = UDim2.fromOffset(16,58), BackgroundTransparency = 1, ZIndex = 11,
    })
    mk("UIListLayout", {Parent = tabs, FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0,7)})

    local halfW = math.max(80, math.floor((w - 32 - 7 - 44 - 44) / 2))
    local function tabBtn(text)
        local b = mk("TextButton", {
            Parent = tabs, Size = UDim2.fromOffset(halfW,36),
            BackgroundColor3 = Color3.fromRGB(32,32,38),
            Text = text, TextColor3 = Color3.fromRGB(200,200,205),
            Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0,
            Active = true, ZIndex = 12,
        })
        mk("UICorner", {CornerRadius = UDim.new(0,8), Parent = b})
        return b
    end

    local tTop = tabBtn("TOP 10")
    local tAll = tabBtn("TODOS")

    local tRef = mk("TextButton", {
        Parent = tabs, Size = UDim2.fromOffset(40,36),
        BackgroundColor3 = Color3.fromRGB(32,32,38),
        Text = "⟳", TextColor3 = CONFIG.ACCENT,
        Font = Enum.Font.GothamBold, TextSize = 17, BorderSizePixel = 0,
        Active = true, ZIndex = 12,
    })
    mk("UICorner", {CornerRadius = UDim.new(0,8), Parent = tRef})

    local tDump = mk("TextButton", {
        Parent = tabs, Size = UDim2.fromOffset(40,36),
        BackgroundColor3 = Color3.fromRGB(32,32,38),
        Text = "🐞", TextColor3 = Color3.fromRGB(200,200,205),
        Font = Enum.Font.GothamBold, TextSize = 15, BorderSizePixel = 0,
        Active = true, ZIndex = 12,
    })
    mk("UICorner", {CornerRadius = UDim.new(0,8), Parent = tDump})

    local scroll = mk("ScrollingFrame", {
        Parent = panel, Size = UDim2.new(1,-32,1,-146),
        Position = UDim2.fromOffset(16,104),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 11,
        ScrollBarThickness = 4, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    })
    mk("UIListLayout", {Parent = scroll, Padding = UDim.new(0,7)})

    local footer = mk("TextLabel", {
        Parent = panel, Size = UDim2.new(1,-32,0,18),
        Position = UDim2.new(0,16,1,-24), BackgroundTransparency = 1,
        Text = "Escaneando huevos...", TextColor3 = CONFIG.DIM,
        Font = Enum.Font.Gotham, TextSize = 11, ZIndex = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    })

    UI.scroll, UI.footer = scroll, footer

    -- TARJETA
    function UI.card(e, i)
        local card = mk("Frame", {
            Parent = scroll, Size = UDim2.new(1,-8,0,72),
            BackgroundColor3 = i % 2 == 0 and CONFIG.BG3 or CONFIG.BG2,
            BorderSizePixel = 0, ZIndex = 12,
        })
        mk("UICorner", {CornerRadius = UDim.new(0,10), Parent = card})
        mk("UIStroke", {Color = rarityColor(e.rarity), Thickness = 1.4, Transparency = 0.4, Parent = card})

        mk("TextLabel", {
            Parent = card, Size = UDim2.fromOffset(26,72), BackgroundTransparency = 1, ZIndex = 13,
            Text = "#"..i,
            TextColor3 = i <= 3 and CONFIG.ACCENT or Color3.fromRGB(135,135,145),
            Font = Enum.Font.GothamBlack, TextSize = i <= 3 and 15 or 11,
        })

        local holder = mk("Frame", {
            Parent = card, Size = UDim2.fromOffset(58,58),
            Position = UDim2.fromOffset(28,7),
            BackgroundColor3 = Color3.fromRGB(40,40,48),
            BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 13,
        })
        mk("UICorner", {CornerRadius = UDim.new(0,8), Parent = holder})

        if e.model and e.model.Parent then
            preview(e.model, holder)
        else
            mk("TextLabel", {
                Parent = holder, Size = UDim2.fromScale(1,1),
                BackgroundTransparency = 1, Text = "?",
                TextColor3 = CONFIG.DIM, Font = Enum.Font.GothamBlack,
                TextSize = 20, ZIndex = 14,
            })
        end

        mk("TextLabel", {
            Parent = card, Size = UDim2.new(1,-190,0,19),
            Position = UDim2.fromOffset(94,7), BackgroundTransparency = 1, ZIndex = 13,
            Text = e.name, TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = CONFIG.TXT, Font = Enum.Font.GothamBold, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
        })

        mk("TextLabel", {
            Parent = card, Size = UDim2.new(1,-190,0,15),
            Position = UDim2.fromOffset(94,26), BackgroundTransparency = 1, ZIndex = 13,
            Text = e.pet and ("Mascota: " .. e.pet) or "Mascota: —",
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Color3.fromRGB(125,125,135), Font = Enum.Font.Gotham,
            TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
        })

        local pill = mk("Frame", {
            Parent = card, Size = UDim2.fromOffset(92,17),
            Position = UDim2.fromOffset(94,45),
            BackgroundColor3 = rarityColor(e.rarity),
            BackgroundTransparency = 0.78, BorderSizePixel = 0, ZIndex = 14,
        })
        mk("UICorner", {CornerRadius = UDim.new(1,0), Parent = pill})
        mk("TextLabel", {
            Parent = pill, Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, ZIndex = 15,
            Text = e.rarity, TextColor3 = rarityColor(e.rarity),
            Font = Enum.Font.GothamBold, TextSize = 10,
        })

        mk("TextLabel", {
            Parent = card, Size = UDim2.fromOffset(96,72),
            Position = UDim2.new(1,-100,0,0), BackgroundTransparency = 1, ZIndex = 13,
            Text = e.value > 0 and money(e.value) or "—",
            TextColor3 = e.value > 0 and CONFIG.GREEN or CONFIG.DIM,
            Font = Enum.Font.GothamBlack, TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Right,
        })
    end

    function UI.refresh()
        for _, c in ipairs(scroll:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() end
        end

        local list = Scanner.entries or {}
        if UI.tab == "top" then
            local cut = {}
            for i = 1, math.min(CONFIG.TOP_N, #list) do cut[i] = list[i] end
            list = cut
        end

        if #list == 0 then
            local box = mk("Frame", {
                Parent = scroll, Size = UDim2.new(1,-8,0,130),
                BackgroundColor3 = CONFIG.BG2, BorderSizePixel = 0, ZIndex = 12,
            })
            mk("UICorner", {CornerRadius = UDim.new(0,10), Parent = box})
            mk("TextLabel", {
                Parent = box, Size = UDim2.new(1,-20,1,-20),
                Position = UDim2.fromOffset(10,10), BackgroundTransparency = 1, ZIndex = 13,
                Text = "No hay huevos en el servidor ahora mismo.\n\n"
                    .. "Espera a que aparezca uno, o pulsa 🐞 para volcar la estructura "
                    .. "de los modelos y ajustar el escáner.",
                TextWrapped = true, TextColor3 = CONFIG.DIM,
                Font = Enum.Font.Gotham, TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
            })
        else
            for i, e in ipairs(list) do UI.card(e, i) end
        end

        footer.Text = string.format("Día %d · %d huevos · %s",
            DayWatch.day, #(Scanner.entries or {}), os.date("%H:%M:%S"))
    end

    local lastTap = 0
    local function togglePanel()
        local now = os.clock()
        if now - lastTap < 0.3 then return end
        lastTap = now
        UI.open = not UI.open
        panel.Visible = UI.open
    end

    btn.Activated:Connect(togglePanel)
    close.Activated:Connect(function() UI.open = false; panel.Visible = false end)

    tRef.Activated:Connect(function() pcall(function() Scanner:scan() end) end)

    tDump.Activated:Connect(function()
        local n = 0
        print("========== DUMP EGG MODELS ==========")
        for _, inst in ipairs(workspace:GetDescendants()) do
            if Scanner:isEgg(inst) then
                n += 1
                print("--- " .. inst:GetFullName())
                for k, v in pairs(inst:GetAttributes()) do
                    print("   attr " .. k .. " = " .. tostring(v))
                end
                for _, d in ipairs(inst:GetDescendants()) do
                    local line = "   " .. d.ClassName .. " [" .. d.Name .. "]"
                    if d:IsA("ValueBase") then line = line .. " = " .. tostring(d.Value) end
                    if d:IsA("TextLabel") then line = line .. " text = " .. tostring(d.Text) end
                    if d:IsA("Decal") or d:IsA("Texture") then line = line .. " img = " .. tostring(d.Texture) end
                    print(line)
                end
                if n >= 3 then break end
            end
        end
        if n == 0 then print("No se encontraron modelos tipo huevo.") end
        print("========== FIN DUMP ==========")
        footer.Text = "Dump enviado a la consola (" .. n .. " huevos)"
    end)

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
pcall(function() Scanner:scan() end)
Scanner:watch()
DayWatch:start()

print("[EggScanner v4.0] Egg Preview activo")
