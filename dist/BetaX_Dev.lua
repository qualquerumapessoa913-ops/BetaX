-- BetaX DEV BUNDLE - 2026-12-19T22:55:45.123Z

-- === BetaXUI ===
getgenv().BetaX_Embedded_UI = (function()
-- ============================================================
-- BetaXUI.lua
-- ============================================================

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Theme = {
    Bg       = Color3.fromRGB(14, 14, 18),
    Surface  = Color3.fromRGB(22, 22, 28),
    Surface2 = Color3.fromRGB(32, 32, 40),
    Border   = Color3.fromRGB(45, 45, 55),
    Primary  = Color3.fromRGB(0, 180, 255),
    Success  = Color3.fromRGB(0, 220, 130),
    Danger   = Color3.fromRGB(255, 70, 70),
    Warning  = Color3.fromRGB(255, 180, 60),
    Info     = Color3.fromRGB(88, 101, 242),
    Text     = Color3.fromRGB(240, 240, 250),
    TextDim  = Color3.fromRGB(150, 155, 170),
    Font     = Enum.Font.GothamMedium,
    FontBold = Enum.Font.GothamBold,
}

local UI = {}
UI.__index = UI
UI.Theme = Theme
UI._gui = nil

local activeNotifs = {}

local function corner(parent, radius)
    local c = Instance.new("UICorner", parent)
    c.CornerRadius = UDim.new(0, radius)
    return c
end

-- ============================================================
-- NOTIFICATIONS
-- ============================================================

function UI.notify(title, content, duration, isError)
    if not UI._gui then return end
    duration = duration or 4
    local idx = #activeNotifs

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 270, 0, 64)
    frame.Position = UDim2.new(1, 20, 0, 80 + idx * 74)
    frame.BackgroundColor3 = Theme.Surface
    frame.BorderSizePixel = 0
    frame.ZIndex = 999
    frame.Parent = UI._gui
    corner(frame, 10)

    local color = isError and Theme.Danger or Theme.Warning
    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = color
    stroke.Thickness = 1.5
    stroke.Transparency = 0.2

    local t = Instance.new("TextLabel", frame)
    t.Size = UDim2.new(1, -20, 0, 22)
    t.Position = UDim2.new(0, 12, 0, 8)
    t.BackgroundTransparency = 1
    t.Font = Theme.FontBold
    t.TextSize = 12
    t.TextColor3 = color
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Text = title
    t.ZIndex = 1000

    local c = Instance.new("TextLabel", frame)
    c.Size = UDim2.new(1, -20, 0, 30)
    c.Position = UDim2.new(0, 12, 0, 28)
    c.BackgroundTransparency = 1
    c.Font = Theme.Font
    c.TextSize = 11
    c.TextColor3 = Theme.Text
    c.TextXAlignment = Enum.TextXAlignment.Left
    c.TextWrapped = true
    c.Text = content
    c.ZIndex = 1000

    table.insert(activeNotifs, frame)

    TweenService:Create(
        frame,
        TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        { Position = UDim2.new(1, -290, 0, 80 + idx * 74) }
    ):Play()

    task.delay(duration, function()
        for i, n in ipairs(activeNotifs) do
            if n == frame then
                table.remove(activeNotifs, i)
                break
            end
        end
        if not frame or not frame.Parent then return end
        TweenService:Create(
            frame,
            TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
            { Position = UDim2.new(1, 20, 0, frame.Position.Y.Offset) }
        ):Play()
        task.wait(0.3)
        if frame and frame.Parent then frame:Destroy() end
    end)
end

-- ============================================================
-- WINDOW BUILDER
-- ============================================================

function UI.new(state, keybindModule)
    local self = setmetatable({}, UI)
    self.state = state
    self.keybind = keybindModule
    self.tabs = {}
    self.handles = {}
    self.minimized = false
    self.drag = nil
    self.toggleKey = Enum.KeyCode.K

    self:_build()
    UI._gui = self.gui
    return self
end

function UI:_build()
    local old = Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("BetaX")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "BetaX"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    self.gui = gui

    local frame = Instance.new("Frame", gui)
    frame.Name = "Main"
    frame.Size = UDim2.new(0, 620, 0, 480)
    frame.Position = UDim2.new(0.5, -310, 0.5, -240)
    frame.BackgroundColor3 = Theme.Bg
    frame.BorderSizePixel = 0
    corner(frame, 12)
    self.frame = frame

    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = Theme.Border
    stroke.Thickness = 1
    stroke.Transparency = 0.4

    local header = Instance.new("Frame", frame)
    header.Size = UDim2.new(1, 0, 0, 48)
    header.BackgroundColor3 = Theme.Surface
    header.BorderSizePixel = 0
    header.Active = true
    corner(header, 12)
    self.header = header

    local fix = Instance.new("Frame", header)
    fix.Size = UDim2.new(1, 0, 0, 12)
    fix.Position = UDim2.new(0, 0, 1, -12)
    fix.BackgroundColor3 = Theme.Surface
    fix.BorderSizePixel = 0

    local title = Instance.new("TextLabel", header)
    title.Size = UDim2.new(1, -100, 0, 22)
    title.Position = UDim2.new(0, 18, 0, 5)
    title.BackgroundTransparency = 1
    title.Font = Theme.FontBold
    title.Text = "BETAX"
    title.TextColor3 = Theme.Primary
    title.TextSize = 15
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Active = true
    self.windowTitle = title

    local sub = Instance.new("TextLabel", header)
    sub.Size = UDim2.new(1, -100, 0, 18)
    sub.Position = UDim2.new(0, 18, 0, 24)
    sub.BackgroundTransparency = 1
    sub.Font = Theme.Font
    sub.Text = "Loading..."
    sub.TextColor3 = Theme.TextDim
    sub.TextSize = 11
    sub.TextXAlignment = Enum.TextXAlignment.Left
    self.subtitle = sub

    local minBtn = Instance.new("TextButton", header)
    minBtn.Size = UDim2.new(0, 30, 0, 30)
    minBtn.Position = UDim2.new(1, -40, 0.5, -15)
    minBtn.BackgroundColor3 = Theme.Surface2
    minBtn.Text = "-"
    minBtn.Font = Theme.FontBold
    minBtn.TextSize = 18
    minBtn.TextColor3 = Theme.Text
    minBtn.AutoButtonColor = false
    corner(minBtn, 6)

    local sidebar = Instance.new("Frame", frame)
    sidebar.Size = UDim2.new(0, 140, 1, -62)
    sidebar.Position = UDim2.new(0, 10, 0, 56)
    sidebar.BackgroundColor3 = Theme.Surface
    sidebar.BorderSizePixel = 0
    corner(sidebar, 10)
    self.sidebar = sidebar

    local content = Instance.new("Frame", frame)
    content.Size = UDim2.new(1, -170, 1, -66)
    content.Position = UDim2.new(0, 160, 0, 56)
    content.BackgroundTransparency = 1
    self.content = content

    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            self.drag = {
                start = input.Position,
                frameStart = frame.Position,
            }
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not self.drag then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local d = input.Position - self.drag.start
            frame.Position = UDim2.new(
                self.drag.frameStart.X.Scale, self.drag.frameStart.X.Offset + d.X,
                self.drag.frameStart.Y.Scale, self.drag.frameStart.Y.Offset + d.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if not self.drag then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            self.drag = nil
        end
    end)

    minBtn.MouseButton1Click:Connect(function()
        self:setMinimized(not self.minimized)
    end)
end

function UI:CreateWindow(opts)
    opts = opts or {}
    if opts.Title then
        self.windowTitle.Text = opts.Title
    end
    if opts.Subtitle then
        self:setSubtitle(opts.Subtitle)
    end
    if opts.ToggleKey then
        self.toggleKey = opts.ToggleKey
    end
    return self
end

function UI:setMinimized(v)
    self.minimized = v
    self.sidebar.Visible = not v
    self.content.Visible = not v
    self.frame.Size = v and UDim2.new(0, 620, 0, 48) or UDim2.new(0, 620, 0, 480)
end

function UI:setSubtitle(text)
    if self.subtitle then
        self.subtitle.Text = text
    end
end

function UI:Notify(title, content, duration, typeStr)
    local isError = (typeStr == "error")
    UI.notify(title, content, duration, isError)
end

function UI:syncAll()
    for _, h in pairs(self.handles) do
        if h.sync then pcall(h.sync) end
    end
end

function UI:destroy()
    for _, n in ipairs(activeNotifs) do
        if n and n.Parent then n:Destroy() end
    end
    activeNotifs = {}
    if self.gui then
        self.gui:Destroy()
        UI._gui = nil
    end
end

-- ============================================================
-- TABS & COMPONENTS
-- ============================================================

function UI:CreateTab(name, icon)
    local state = self.state
    local keybind = self.keybind
    local tab = { id = name, name = name }

    state.features = state.features or {}
    state.keybinds = state.keybinds or {}
    state.labels = state.labels or {}

    local btn = Instance.new("TextButton", self.sidebar)
    btn.Size = UDim2.new(1, -16, 0, 38)
    btn.Position = UDim2.new(0, 8, 0, 8 + #self.tabs * 44)
    btn.BackgroundColor3 = Theme.Surface
    btn.BorderSizePixel = 0
    btn.Text = "  " .. (icon or "•") .. "   " .. name
    btn.Font = Theme.Font
    btn.TextColor3 = Theme.TextDim
    btn.TextSize = 12
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    corner(btn, 8)

    local container = Instance.new("ScrollingFrame", self.content)
    container.Size = UDim2.new(1, 0, 1, 0)
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0
    container.CanvasSize = UDim2.new(0, 0, 0, 0)
    container.AutomaticCanvasSize = Enum.AutomaticSize.Y
    container.ScrollBarThickness = 4
    container.ScrollBarImageColor3 = Theme.Primary
    container.ScrollBarImageTransparency = 0.4
    container.Visible = false

    local layout = Instance.new("UIListLayout", container)
    layout.FillDirection = Enum.FillDirection.Vertical
    layout.Padding = UDim.new(0, 6)

    local pad = Instance.new("Frame", container)
    pad.Size = UDim2.new(1, 0, 0, 8)
    pad.BackgroundTransparency = 1

    tab.container = container
    tab.btn = btn

    local function activate()
        for _, t in ipairs(self.tabs) do
            t.container.Visible = false
            t.btn.BackgroundColor3 = Theme.Surface
            t.btn.TextColor3 = Theme.TextDim
        end
        container.Visible = true
        btn.BackgroundColor3 = Theme.Primary
        btn.TextColor3 = Theme.Text
    end

    btn.MouseButton1Click:Connect(activate)
    table.insert(self.tabs, tab)
    if #self.tabs == 1 then activate() end

    local function slugify(str)
        local s = str:lower():gsub("[^%w]+", "_")
        return s
    end

    function tab:CreateSection(title)
        local holder = Instance.new("Frame", container)
        holder.Size = UDim2.new(1, -10, 0, 24)
        holder.BackgroundTransparency = 1

        local lbl = Instance.new("TextLabel", holder)
        lbl.Size = UDim2.new(1, -8, 1, 0)
        lbl.Position = UDim2.new(0, 4, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Theme.FontBold
        lbl.TextSize = 11
        lbl.TextColor3 = Theme.Primary
        lbl.Text = title:upper()
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        return holder
    end

    function tab:CreateToggle(cfg)
        cfg = cfg or {}
        local featureId = cfg.FeatureId or slugify(cfg.Name or "toggle")
        local f = state:get(featureId)
        if not f then
            f = state:register(featureId, {
                kind = "toggle",
                default = cfg.Default or false,
                onToggle = cfg.Callback,
                keybind = cfg.Keybind,
                label = cfg.Name or featureId,
            })
        end

        local holder = Instance.new("Frame", container)
        holder.Size = UDim2.new(1, -10, 0, 44)
        holder.BackgroundColor3 = Theme.Surface
        holder.BorderSizePixel = 0
        corner(holder, 6)

        local titleLbl = Instance.new("TextLabel", holder)
        titleLbl.Size = UDim2.new(0.68, 0, 0, 18)
        titleLbl.Position = UDim2.new(0, 10, 0, 5)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Font = Theme.Font
        titleLbl.TextSize = 12
        titleLbl.TextColor3 = Theme.Text
        titleLbl.Text = ((cfg.Icon and (cfg.Icon .. "  ")) or "") .. (cfg.Name or featureId)
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left

        local descLbl = Instance.new("TextLabel", holder)
        descLbl.Size = UDim2.new(0.68, 0, 0, 14)
        descLbl.Position = UDim2.new(0, 10, 0, 23)
        descLbl.BackgroundTransparency = 1
        descLbl.Font = Theme.Font
        descLbl.TextSize = 10
        descLbl.TextColor3 = Theme.TextDim
        descLbl.Text = cfg.Description or ""
        descLbl.TextXAlignment = Enum.TextXAlignment.Left

        local keyBtn = Instance.new("TextButton", holder)
        keyBtn.Size = UDim2.new(0, 42, 0, 22)
        keyBtn.Position = UDim2.new(1, -96, 0.5, -11)
        keyBtn.BackgroundColor3 = state.keybinds[featureId] and Theme.Primary or Theme.Surface2
        keyBtn.Text = state.keybinds[featureId] or "key"
        keyBtn.Font = Theme.FontBold
        keyBtn.TextSize = 10
        keyBtn.TextColor3 = state.keybinds[featureId] and Theme.Text or Theme.TextDim
        keyBtn.AutoButtonColor = false
        corner(keyBtn, 5)

        local tglBtn = Instance.new("TextButton", holder)
        tglBtn.Size = UDim2.new(0, 44, 0, 22)
        tglBtn.Position = UDim2.new(1, -48, 0.5, -11)
        tglBtn.BackgroundColor3 = f.enabled and Theme.Success or Theme.Surface2
        tglBtn.Text = f.enabled and "ON" or "OFF"
        tglBtn.Font = Theme.FontBold
        tglBtn.TextSize = 10
        tglBtn.TextColor3 = Theme.Text
        tglBtn.AutoButtonColor = false
        corner(tglBtn, 5)

        local handle = {
            id = featureId,
            keyBtn = keyBtn,
            setKeybind = function(key)
                state.keybinds[featureId] = key
                keyBtn.Text = key or "key"
                keyBtn.BackgroundColor3 = key and Theme.Primary or Theme.Surface2
                keyBtn.TextColor3 = key and Theme.Text or Theme.TextDim
            end,
            sync = function()
                local cur = state:get(featureId)
                if not cur then return end
                tglBtn.Text = cur.enabled and "ON" or "OFF"
                tglBtn.BackgroundColor3 = cur.enabled and Theme.Success or Theme.Surface2
            end,
        }

        tglBtn.MouseButton1Click:Connect(function()
            state:toggle(featureId)
            handle.sync()
        end)

        keyBtn.MouseButton1Click:Connect(function()
            if keybind then
                keybind.startRecording(featureId, self, state)
            end
        end)

        self.handles[featureId] = handle
        return handle
    end

    function tab:CreateSlider(cfg)
        cfg = cfg or {}
        local featureId = cfg.FeatureId or slugify(cfg.Name or "slider")
        local minV = cfg.Min or 0
        local maxV = cfg.Max or 100
        local defV = cfg.Default or minV

        local f = state:get(featureId)
        if not f then
            f = state:register(featureId, {
                kind = "slider",
                value = defV,
                onValue = cfg.Callback,
                keybind = cfg.Keybind,
                label = cfg.Name or featureId,
            })
        end

        local holder = Instance.new("Frame", container)
        holder.Size = UDim2.new(1, -10, 0, 48)
        holder.BackgroundColor3 = Theme.Surface
        holder.BorderSizePixel = 0
        corner(holder, 6)

        local titleLbl = Instance.new("TextLabel", holder)
        titleLbl.Size = UDim2.new(0.7, 0, 0, 18)
        titleLbl.Position = UDim2.new(0, 10, 0, 5)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Font = Theme.Font
        titleLbl.TextSize = 12
        titleLbl.TextColor3 = Theme.Text
        titleLbl.Text = ((cfg.Icon and (cfg.Icon .. "  ")) or "") .. (cfg.Name or featureId)
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left

        local valLbl = Instance.new("TextLabel", holder)
        valLbl.Size = UDim2.new(0.25, 0, 0, 18)
        valLbl.Position = UDim2.new(0.72, 0, 0, 5)
        valLbl.BackgroundTransparency = 1
        valLbl.Font = Theme.FontBold
        valLbl.TextSize = 11
        valLbl.TextColor3 = Theme.Primary
        valLbl.Text = tostring(f.value or defV)
        valLbl.TextXAlignment = Enum.TextXAlignment.Right

        local barBg = Instance.new("Frame", holder)
        barBg.Size = UDim2.new(1, -20, 0, 5)
        barBg.Position = UDim2.new(0, 10, 0, 32)
        barBg.BackgroundColor3 = Theme.Surface2
        barBg.BorderSizePixel = 0
        corner(barBg, 999)

        local curRel = ((f.value or defV) - minV) / (maxV - minV)
        local fill = Instance.new("Frame", barBg)
        fill.Size = UDim2.new(curRel, 0, 1, 0)
        fill.BackgroundColor3 = Theme.Primary
        fill.BorderSizePixel = 0
        corner(fill, 999)

        local click = Instance.new("TextButton", holder)
        click.Size = UDim2.new(1, 0, 1, 0)
        click.BackgroundTransparency = 1
        click.Text = ""

        local dragging = false
        local function update(x)
            local p = barBg.AbsolutePosition
            local s = barBg.AbsoluteSize
            if s.X <= 0 then return end
            local raw = math.clamp((x - p.X) / s.X, 0, 1)
            local v = math.floor(minV + (maxV - minV) * raw)
            fill.Size = UDim2.new(raw, 0, 1, 0)
            valLbl.Text = tostring(v)
            state:setValue(featureId, v)
        end

        click.MouseButton1Down:Connect(function()
            dragging = true
            update(UserInputService:GetMouseLocation().X)
        end)

        UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1
                or i.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)

        RunService.RenderStepped:Connect(function()
            if dragging and not state.unloaded then
                update(UserInputService:GetMouseLocation().X)
            end
        end)

        local handle = {
            id = featureId,
            sync = function()
                local v = state:getValue(featureId) or defV
                valLbl.Text = tostring(v)
                fill.Size = UDim2.new((v - minV) / (maxV - minV), 0, 1, 0)
            end,
        }
        self.handles[featureId] = handle
        return handle
    end

    function tab:CreateButton(cfg)
        cfg = cfg or {}
        local featureId = cfg.FeatureId
        if cfg.Keybind and not featureId then
            featureId = slugify(cfg.Name or "action")
        end
        if featureId then
            state:register(featureId, {
                kind = "action",
                onToggle = cfg.Callback,
                keybind = cfg.Keybind,
                label = cfg.Name or featureId,
            })
        end

        local btn = Instance.new("TextButton", container)
        btn.Size = UDim2.new(1, -10, 0, 34)
        btn.BackgroundColor3 = cfg.Danger and Color3.fromRGB(60, 25, 25) or Theme.Surface
        btn.BorderSizePixel = 0
        btn.Text = cfg.Name or "Button"
        btn.Font = Theme.Font
        btn.TextColor3 = cfg.Danger and Theme.Danger or Theme.Text
        btn.TextSize = 12
        btn.AutoButtonColor = false
        corner(btn, 6)

        btn.MouseEnter:Connect(function()
            btn.BackgroundColor3 = cfg.Danger and Color3.fromRGB(80, 30, 30) or Theme.Primary
        end)
        btn.MouseLeave:Connect(function()
            btn.BackgroundColor3 = cfg.Danger and Color3.fromRGB(60, 25, 25) or Theme.Surface
        end)
        btn.MouseButton1Click:Connect(function()
            if cfg.Callback then pcall(cfg.Callback) end
        end)

        if featureId and cfg.Keybind then
            local kBtn = Instance.new("TextButton", container)
            kBtn.Size = UDim2.new(0, 46, 0, 22)
            kBtn.Position = UDim2.new(1, -54, 0, 6)
            kBtn.BackgroundColor3 = Theme.Primary
            kBtn.Text = cfg.Keybind
            kBtn.Font = Theme.FontBold
            kBtn.TextSize = 10
            kBtn.TextColor3 = Theme.Text
            kBtn.AutoButtonColor = false
            corner(kBtn, 5)
            kBtn.MouseButton1Click:Connect(function()
                if keybind then keybind.startRecording(featureId, self, state) end
            end)
            self.handles[featureId] = {
                id = featureId,
                keyBtn = kBtn,
                setKeybind = function(key)
                    state.keybinds[featureId] = key
                    kBtn.Text = key or "key"
                end,
            }
        end

        return btn
    end

    function tab:CreateLabel(text, color)
        local lbl = Instance.new("TextLabel", container)
        lbl.Size = UDim2.new(1, -10, 0, 20)
        lbl.BackgroundTransparency = 1
        lbl.Font = Theme.Font
        lbl.TextSize = 11
        lbl.TextColor3 = color or Theme.TextDim
        lbl.Text = text
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        return lbl
    end

    return tab
end

return UI
end)()

-- === Arsenal ===
getgenv().BetaX_Embedded_GAME_NAME = "arsenal"
getgenv().BetaX_Embedded_GAME_SOURCE = [==========[
-- ============================================================
-- arsenal.lua
-- ============================================================

return function(BetaX)
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local VirtualInput = game:GetService("VirtualInputManager")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Lighting = game:GetService("Lighting")

    local LocalPlayer = Players.LocalPlayer
    local Camera = workspace.CurrentCamera

    local State  = BetaX.State
    local Entity = BetaX.Entity
    local Notify = BetaX.Notify
    local Config = BetaX.Config
    local UI     = BetaX.UI

    local GAME_VERSION = "1.2"
    local FULL_VERSION = "BetaX V" .. GAME_VERSION .. " - arsenal"
    local SHORT_VERSION = "V" .. GAME_VERSION .. " - arsenal"

    Entity.teamMode = "ffa"

    local Window = UI:CreateWindow({
        Title = "BETAX",
        Subtitle = SHORT_VERSION,
        ToggleKey = Enum.KeyCode.K,
    })

    -- ========================================================
    -- FOV CIRCLE
    -- ========================================================

    local fovCircle = nil
    if Drawing and Drawing.new then
        local ok, c = pcall(function()
            local dr = Drawing.new("Circle")
            dr.Color = Color3.fromRGB(0, 200, 255)
            dr.Thickness = 1.5
            dr.Filled = false
            dr.NumSides = 100
            dr.Transparency = 1
            dr.Radius = 25
            dr.Visible = false
            return dr
        end)
        if ok then fovCircle = c end
    end

    -- ========================================================
    -- COMBAT LOGIC
    -- ========================================================

    local silentHolding, silentTarget, silentOriginalCam = false, nil, nil

    local function getClosestHeadInFov(fovPx)
        local mouse = UserInputService:GetMouseLocation()
        local closest, minDist = nil, fovPx
        for _, p in ipairs(Players:GetPlayers()) do
            if Entity.isEnemy(p) and p.Character then
                local head = p.Character:FindFirstChild("Head")
                if head and head:IsA("BasePart") then
                    local sp, onScreen, depth = Camera:WorldToViewportPoint(head.Position)
                    if onScreen and depth and depth > 0 then
                        local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                        if d and d < minDist then
                            minDist = d
                            closest = p
                        end
                    end
                end
            end
        end
        return closest
    end

    UserInputService.InputBegan:Connect(function(input, gp)
        if gp or State.unloaded then return end
        if not State:isEnabled("silent_headshot") then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end

        silentOriginalCam = Camera.CFrame
        local fov = State:getValue("silent_fov") or 120
        local target = getClosestHeadInFov(fov)
        if not target or not target.Character then return end

        silentTarget = target
        silentHolding = true
        local head = target.Character:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position + Vector3.new(0, 0.15, 0))
        end
    end)

    UserInputService.InputEnded:Connect(function(input, gp)
        if gp or State.unloaded then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        if silentHolding then
            silentHolding = false
            silentTarget = nil
            if silentOriginalCam then
                Camera.CFrame = silentOriginalCam
                silentOriginalCam = nil
            end
        end
    end)

    LocalPlayer.CharacterAdded:Connect(function()
        silentHolding = false
        silentTarget = nil
        silentOriginalCam = nil
    end)

    -- ========================================================
    -- HEAD EXPANDER LOGIC
    -- ========================================================

    local hitboxSaved = {}

    local function getBasePart(parent, ...)
        if not parent then return nil end
        for _, name in ipairs({ ... }) do
            for _, child in ipairs(parent:GetChildren()) do
                if child.Name == name and child:IsA("BasePart") then
                    return child
                end
            end
        end
        return nil
    end

    local function saveOriginal(player, part)
        if not player or not part then return end
        if not part:IsA("BasePart") then return end
        if not hitboxSaved[player] then hitboxSaved[player] = {} end
        if not hitboxSaved[player][part] then
            local ok, sz = pcall(function() return part.Size end)
            if ok and sz then hitboxSaved[player][part] = sz end
        end
    end

    local function restorePlayer(player)
        if not hitboxSaved[player] then return end
        for part, size in pairs(hitboxSaved[player]) do
            if part and part.Parent and part:IsA("BasePart") then
                pcall(function() part.Size = size end)
            end
        end
        hitboxSaved[player] = nil
    end

    local function restoreAllHitboxes()
        for player in pairs(hitboxSaved) do
            restorePlayer(player)
        end
        hitboxSaved = {}
    end

    local function expandPlayer(p, size)
        if not p.Character then return end
        local head = getBasePart(p.Character, "Head")
        if head then
            saveOriginal(p, head)
            local base = hitboxSaved[p] and hitboxSaved[p][head]
            if base then
                pcall(function()
                    head.Size = Vector3.new(base.X * size, base.Y * math.min(size, 4), base.Z * size)
                    head.Transparency = 0.7
                    head.CanCollide = false
                    head.Massless = true
                end)
            end
        end
        local headHB = getBasePart(p.Character, "HeadHB")
        if headHB then
            saveOriginal(p, headHB)
            local base = hitboxSaved[p] and hitboxSaved[p][headHB]
            if base then
                local hbMult = math.min(size * 1.5, 12)
                pcall(function()
                    headHB.Size = Vector3.new(base.X * hbMult, base.Y * hbMult, base.Z * hbMult)
                    headHB.Transparency = 1
                    headHB.CanCollide = false
                    headHB.Massless = true
                end)
            end
        end
        local torso = getBasePart(p.Character, "Torso", "UpperTorso")
        if torso then
            saveOriginal(p, torso)
            local base = hitboxSaved[p] and hitboxSaved[p][torso]
            if base then
                local tMult = math.min(size * 0.7, 3)
                pcall(function()
                    torso.Size = Vector3.new(base.X * tMult, base.Y * tMult, base.Z * tMult)
                    torso.Transparency = 0.7
                    torso.CanCollide = false
                    torso.Massless = true
                end)
            end
        end
    end

    -- ========================================================
    -- BACKSTAB LOGIC
    -- ========================================================

    local backstabLock = { active = false, target = nil, endTime = 0 }

    local function getClosestEnemyAnywhere()
        local myHRP = Entity.getLocalHRP()
        if not myHRP then return nil end
        local closest, closestDist = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if Entity.isEnemy(p) and p.Character then
                local hrp = Entity.getHRP(p)
                if hrp and hrp:IsA("BasePart") then
                    local d = (hrp.Position - myHRP.Position).Magnitude
                    if d and d < closestDist then
                        closestDist = d
                        closest = p
                    end
                end
            end
        end
        return closest
    end

    local function doBackstab()
        if State.unloaded then return end
        local target = getClosestEnemyAnywhere()
        if not target or not target.Character then
            Notify("Backstab", "No enemy nearby", 3, true)
            return
        end
        local tHRP = Entity.getHRP(target)
        local mHRP = Entity.getLocalHRP()
        if not tHRP or not mHRP then return end
        if not tHRP:IsA("BasePart") or not mHRP:IsA("BasePart") then return end

        mHRP.CFrame = tHRP.CFrame * CFrame.new(0, 0, 2)
        backstabLock.active = true
        backstabLock.target = target
        backstabLock.endTime = tick() + 0.5
        Camera.CFrame = CFrame.new(mHRP.Position, tHRP.Position)
        task.wait(0.08)
        Camera.CFrame = CFrame.new(mHRP.Position, tHRP.Position)
        task.wait(0.02)

        for _ = 1, 3 do
            pcall(function()
                VirtualInput:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                task.wait(0.02)
                VirtualInput:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            end)
            pcall(function() mouse1click() end)
            task.wait(0.05)
        end
    end

    -- ========================================================
    -- WEAPON LOGIC
    -- ========================================================

    local reloadOriginals = {}

    local function restoreReload()
        for value, original in pairs(reloadOriginals) do
            pcall(function() value.Value = original end)
        end
        reloadOriginals = {}
    end

    local function patchTool(tool)
        if not tool or not tool:IsA("Tool") then return end

        if State:isEnabled("rapid_fire") then
            pcall(function()
                for _, name in ipairs({ "FireRate", "BFireRate", "RateOfFire" }) do
                    local f = tool:FindFirstChild(name)
                    if f and (f:IsA("NumberValue") or f:IsA("IntValue")) then
                        f.Value = 0.03
                    end
                end
                for _, name in ipairs({ "Cooldown", "EquipTime", "EquipCooldown", "SwapCooldown", "NextFire" }) do
                    local f = tool:FindFirstChild(name)
                    if f and (f:IsA("NumberValue") or f:IsA("IntValue")) then
                        f.Value = 0
                    end
                end
            end)
        end

        if State:isEnabled("no_recoil") then
            pcall(function()
                for _, d in ipairs(tool:GetDescendants()) do
                    if d:IsA("NumberValue") or d:IsA("IntValue") then
                        local n = d.Name:lower()
                        if n:find("recoil") or n:find("kick") or n:find("spread") then
                            d.Value = 0
                        end
                    end
                end
            end)
        end

        if State:isEnabled("fast_reload") and not State:isEnabled("insta_reload") then
            pcall(function()
                for _, d in ipairs(tool:GetDescendants()) do
                    if d:IsA("NumberValue") or d:IsA("IntValue") then
                        if d.Name:lower():find("reload") then
                            if not reloadOriginals[d] then
                                reloadOriginals[d] = d.Value
                            end
                            d.Value = reloadOriginals[d] * 0.3
                        end
                    end
                end
            end)
        end

        if State:isEnabled("insta_reload") then
            pcall(function()
                for _, d in ipairs(tool:GetDescendants()) do
                    if d:IsA("NumberValue") or d:IsA("IntValue") then
                        if d.Name:lower():find("reload") then
                            d.Value = 0
                        end
                    end
                end
            end)
        end
    end

    -- ========================================================
    -- MOVEMENT LOGIC
    -- ========================================================

    local airJumpConn = nil

    local function startAirJump()
        if airJumpConn then airJumpConn:Disconnect() end
        local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local hum = char:WaitForChild("Humanoid")
        hum.JumpPower = 70
        airJumpConn = UserInputService.JumpRequest:Connect(function()
            if State.unloaded or not State:isEnabled("infinite_jump") then return end
            if hum and hum:GetState() ~= Enum.HumanoidStateType.Dead then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end

    local function stopAirJump()
        if airJumpConn then
            airJumpConn:Disconnect()
            airJumpConn = nil
        end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower = 50 end
    end

    -- ========================================================
    -- ESP LOGIC
    -- ========================================================

    local espData = {}

    local function newDrawing(class, props)
        if not Drawing or not Drawing.new then return nil end
        local ok, d = pcall(function()
            local dr = Drawing.new(class)
            for k, v in pairs(props) do dr[k] = v end
            dr.Visible = false
            return dr
        end)
        return ok and d or nil
    end

    local function createESP(p)
        if espData[p] or not p.Character then return end
        local chams = Instance.new("Highlight")
        chams.Adornee = p.Character
        chams.FillColor = Color3.fromRGB(255, 30, 40)
        chams.FillTransparency = 0.6
        chams.OutlineColor = Color3.fromRGB(255, 255, 255)
        chams.OutlineTransparency = 0.3
        chams.Parent = p.Character

        espData[p] = {
            chams    = chams,
            box      = newDrawing("Square", { Thickness = 1.5, Color = Color3.fromRGB(255, 30, 40), Filled = false, Transparency = 1 }),
            name     = newDrawing("Text",   { Size = 14, Center = true, Outline = true, Color = Color3.fromRGB(255, 255, 255) }),
            distance = newDrawing("Text",   { Size = 12, Center = true, Outline = true, Color = Color3.fromRGB(255, 80, 80) }),
            health   = newDrawing("Line",   { Thickness = 3, Color = Color3.fromRGB(0, 255, 0) }),
            tracer   = newDrawing("Line",   { Thickness = 1.2, Color = Color3.fromRGB(255, 30, 40) }),
            headDot  = newDrawing("Circle", { Radius = 4, NumSides = 20, Thickness = 1, Filled = false, Color = Color3.fromRGB(255, 255, 255) }),
        }
    end

    local function hideESP(p)
        local d = espData[p]
        if not d then return end
        for _, key in ipairs({ "box", "name", "distance", "health", "tracer", "headDot" }) do
            if d[key] then d[key].Visible = false end
        end
        if d.chams then d.chams.Enabled = false end
    end

    local function removeESP(p)
        local d = espData[p]
        if not d then return end
        if d.chams then d.chams:Destroy() end
        for _, key in ipairs({ "box", "name", "distance", "health", "tracer", "headDot" }) do
            local dr = d[key]
            if dr and dr.Remove then pcall(function() dr:Remove() end) end
        end
        espData[p] = nil
    end

    local function clearAllESP()
        for p in pairs(espData) do
            removeESP(p)
        end
        espData = {}
    end

    local function updateESP(p, char)
        local d = espData[p]
        if not d then return end
        if not State:isEnabled("player_esp") or not Entity.isEnemy(p) then
            hideESP(p)
            return
        end

        local hum = char:FindFirstChildOfClass("Humanoid")
        local head = char:FindFirstChild("Head")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hum or hum.Health <= 0 or not head or not hrp then
            hideESP(p)
            return
        end
        if not head:IsA("BasePart") or not hrp:IsA("BasePart") then
            hideESP(p)
            return
        end

        local myHRP = Entity.getLocalHRP()
        if not myHRP then return end

        local dist = math.floor((head.Position - myHRP.Position).Magnitude)
        local maxDist = State:getValue("max_distance") or 500
        if dist > maxDist then
            hideESP(p)
            return
        end

        if d.chams then d.chams.Enabled = true end

        local headSp, headOn = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
        local hrpSp, hrpOn = Camera:WorldToViewportPoint(hrp.Position)
        local footSp, footOn = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))

        if headOn and footOn and d.box then
            local h = math.abs(footSp.Y - headSp.Y)
            local w = h * 0.6
            local cx = (headSp.X + footSp.X) / 2
            local cy = (headSp.Y + footSp.Y) / 2
            d.box.Position = Vector2.new(cx - w / 2, cy - h / 2)
            d.box.Size = Vector2.new(w, h)
            d.box.Visible = true
        elseif d.box then
            d.box.Visible = false
        end

        if headOn and d.name then
            d.name.Position = Vector2.new(headSp.X, headSp.Y - 20)
            d.name.Text = p.Name
            d.name.Visible = true
        elseif d.name then
            d.name.Visible = false
        end

        if headOn and d.distance then
            d.distance.Position = Vector2.new(headSp.X, headSp.Y - 6)
            d.distance.Text = dist .. "m"
            d.distance.Visible = true
        elseif d.distance then
            d.distance.Visible = false
        end

        if headOn and footOn and d.health then
            local h = math.abs(footSp.Y - headSp.Y)
            local maxHP = hum.MaxHealth
            local hr = 1
            if maxHP and maxHP > 0 then
                hr = math.clamp(hum.Health / maxHP, 0, 1)
            end
            local bx = headSp.X + (h * 0.6) / 2 + 5
            local by = headSp.Y + h
            local fy = by - (h * hr)
            d.health.From = Vector2.new(bx, fy)
            d.health.To = Vector2.new(bx, by)
            if hr > 0.6 then
                d.health.Color = Color3.fromRGB(0, 255, 0)
            elseif hr > 0.3 then
                d.health.Color = Color3.fromRGB(255, 200, 0)
            else
                d.health.Color = Color3.fromRGB(255, 40, 40)
            end
            d.health.Visible = true
        elseif d.health then
            d.health.Visible = false
        end

        if hrpOn and d.tracer then
            d.tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
            d.tracer.To = Vector2.new(hrpSp.X, hrpSp.Y)
            d.tracer.Visible = true
        elseif d.tracer then
            d.tracer.Visible = false
        end

        if headOn and d.headDot then
            d.headDot.Position = Vector2.new(headSp.X, headSp.Y)
            d.headDot.Visible = true
        elseif d.headDot then
            d.headDot.Visible = false
        end
    end

    -- ========================================================
    -- OPTIMIZATIONS
    -- ========================================================

    local optBackup = {
        fogEnd = Lighting.FogEnd,
        fogStart = Lighting.FogStart,
        globalShadows = Lighting.GlobalShadows,
        qualityLevel = nil,
        atmosphereData = {},
        particles = {},
    }

    for _, c in ipairs(Lighting:GetChildren()) do
        if c:IsA("Atmosphere") then
            table.insert(optBackup.atmosphereData, {
                obj = c,
                D = c.Density,
                H = c.Haze,
                G = c.Glare,
            })
        end
    end

    pcall(function()
        optBackup.qualityLevel = settings().Rendering.QualityLevel
    end)

    local function applyLowGraphics(v)
        if v then
            pcall(function()
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            end)
        else
            if optBackup.qualityLevel then
                pcall(function()
                    settings().Rendering.QualityLevel = optBackup.qualityLevel
                end)
            end
        end
    end

    local function applyNoShadows(v)
        pcall(function()
            Lighting.GlobalShadows = not v
        end)
        if v then
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
                    pcall(function() d.CastShadow = false end)
                end
            end
        else
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
                    pcall(function() d.CastShadow = true end)
                end
            end
        end
    end

    local function applyNoFog(v)
        if v then
            Lighting.FogEnd = 100000
            Lighting.FogStart = 0
            for _, c in ipairs(Lighting:GetChildren()) do
                if c:IsA("Atmosphere") then
                    c.Density = 0
                    c.Haze = 0
                    c.Glare = 0
                end
            end
        else
            Lighting.FogEnd = optBackup.fogEnd
            Lighting.FogStart = optBackup.fogStart
            for _, data in ipairs(optBackup.atmosphereData) do
                if data.obj and data.obj.Parent then
                    pcall(function()
                        data.obj.Density = data.D
                        data.obj.Haze = data.H
                        data.obj.Glare = data.G
                    end)
                end
            end
        end
    end

    local function applyNoParticles(v)
        if v then
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("ParticleEmitter") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") or d:IsA("Trail") then
                    if optBackup.particles[d] == nil then
                        optBackup.particles[d] = d.Enabled
                    end
                    pcall(function() d.Enabled = false end)
                end
            end
        else
            for obj, orig in pairs(optBackup.particles) do
                if obj and obj.Parent then
                    pcall(function() obj.Enabled = orig end)
                end
            end
            optBackup.particles = {}
        end
    end

    -- ========================================================
    -- LOOPS
    -- ========================================================

    BetaX:onTick(function()
        if fovCircle then
            local mouse = UserInputService:GetMouseLocation()
            fovCircle.Position = Vector2.new(mouse.X, mouse.Y)
            if State:isEnabled("silent_headshot") then
                fovCircle.Visible = true
                fovCircle.Radius = (State:getValue("silent_fov") or 120) / 6
            elseif State:isEnabled("auto_shoot") then
                fovCircle.Visible = true
                fovCircle.Radius = (State:getValue("auto_shoot_fov") or 100) / 6
            elseif State:isEnabled("aimbot") then
                fovCircle.Visible = true
                fovCircle.Radius = 25
            else
                fovCircle.Visible = false
            end
        end

        if backstabLock.active then
            if tick() >= backstabLock.endTime then
                backstabLock.active = false
                backstabLock.target = nil
            else
                local target = backstabLock.target
                if target and target.Character then
                    local tHRP = Entity.getHRP(target)
                    local mHRP = Entity.getLocalHRP()
                    if tHRP and mHRP and tHRP:IsA("BasePart") and mHRP:IsA("BasePart") then
                        Camera.CFrame = CFrame.new(mHRP.Position, tHRP.Position)
                    end
                end
            end
        end

        if silentHolding and silentTarget and silentTarget.Character then
            local head = Entity.getHead(silentTarget)
            if head and head:IsA("BasePart") then
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position + Vector3.new(0, 0.15, 0))
            end
            return
        end

        if State:isEnabled("aimbot") then
            local mouse = UserInputService:GetMouseLocation()
            local closest, minDist = nil, 25
            for _, p in ipairs(Players:GetPlayers()) do
                if Entity.isEnemy(p) and p.Character then
                    local head = p.Character:FindFirstChild("Head")
                    if head and head:IsA("BasePart") then
                        local sp, onScreen, depth = Camera:WorldToViewportPoint(head.Position)
                        if onScreen and depth and depth > 0 then
                            local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                            if d and d < minDist then
                                minDist = d
                                closest = p
                            end
                        end
                    end
                end
            end
            if closest and closest.Character then
                local head = closest.Character:FindFirstChild("Head")
                if head and head:IsA("BasePart") then
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
                end
            end
        end
    end)

    local heTick = 0
    BetaX:onHeartbeat(function()
        if State:isEnabled("head_expander") then
            heTick = heTick + 1
            if heTick % 3 == 0 then
                local size = State:getValue("head_size") or 3
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer then
                        if Entity.isEnemy(p) then
                            if p.Character then expandPlayer(p, size) end
                        elseif hitboxSaved[p] then
                            restorePlayer(p)
                        end
                    end
                end
            end
        end

        if State:isEnabled("auto_shoot") then
            local mouse = UserInputService:GetMouseLocation()
            local fov = State:getValue("auto_shoot_fov") or 100
            local targetInFov = false
            for _, p in ipairs(Players:GetPlayers()) do
                if Entity.isEnemy(p) and p.Character then
                    local head = p.Character:FindFirstChild("Head")
                    if head and head:IsA("BasePart") then
                        local sp, onScreen, depth = Camera:WorldToViewportPoint(head.Position)
                        if onScreen and depth and depth > 0 then
                            local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                            if d and d < fov and Entity.hasLineOfSight(Camera.CFrame.Position, head) then
                                targetInFov = true
                                break
                            end
                        end
                    end
                end
            end
            if targetInFov then
                pcall(function()
                    VirtualInput:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                    VirtualInput:SendMouseButtonEvent(0, 0, 0, false, game, 0)
                end)
                pcall(function() mouse1click() end)
            end
        end

        if State:isEnabled("rapid_fire")
            or State:isEnabled("no_recoil")
            or State:isEnabled("fast_reload")
            or State:isEnabled("insta_reload") then
            local char = LocalPlayer.Character
            if char then
                for _, c in ipairs(char:GetChildren()) do
                    if c:IsA("Tool") then patchTool(c) end
                end
            end
            local bp = LocalPlayer:FindFirstChild("Backpack")
            if bp then
                for _, c in ipairs(bp:GetChildren()) do
                    if c:IsA("Tool") then patchTool(c) end
                end
            end
        end

        if State:isEnabled("no_particles") then
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("ParticleEmitter") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") then
                    pcall(function() d.Enabled = false end)
                end
            end
        end
    end)

    BetaX:onTick(function()
        if State:isEnabled("speed") then
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                local spd = State:getValue("speed_value") or 50
                if hum and hum.WalkSpeed ~= spd then
                    hum.WalkSpeed = spd
                end
            end
        end

        if State:isEnabled("player_esp") then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    if not espData[p] then createESP(p) end
                    updateESP(p, p.Character)
                end
            end
        end
    end)

    Players.PlayerRemoving:Connect(function(p)
        removeESP(p)
    end)

    task.spawn(function()
        while not State.unloaded do
            if State:isEnabled("rapid_fire")
                or State:isEnabled("no_recoil")
                or State:isEnabled("fast_reload")
                or State:isEnabled("insta_reload") then
                pcall(function()
                    local wFolder = ReplicatedStorage:FindFirstChild("Weapons")
                    if wFolder then
                        for _, d in ipairs(wFolder:GetDescendants()) do
                            if d:IsA("NumberValue") or d:IsA("IntValue") then
                                local n = d.Name:lower()
                                if State:isEnabled("rapid_fire")
                                    and (n == "firerate" or n == "bfirerate" or n == "rateoffire") then
                                    d.Value = 0.03
                                elseif State:isEnabled("rapid_fire")
                                    and (n:find("cooldown") or n:find("equip") or n:find("swap")) then
                                    d.Value = 0
                                elseif State:isEnabled("no_recoil")
                                    and (n == "recoilcontrol" or n:find("recoil")) then
                                    d.Value = 0
                                elseif State:isEnabled("fast_reload")
                                    and not State:isEnabled("insta_reload")
                                    and n:find("reload") then
                                    if not reloadOriginals[d] then
                                        reloadOriginals[d] = d.Value
                                    end
                                    d.Value = reloadOriginals[d] * 0.3
                                elseif State:isEnabled("insta_reload")
                                    and n:find("reload") then
                                    d.Value = 0
                                end
                            end
                        end
                    end
                end)
            end
            task.wait(1)
        end
    end)

    -- ========================================================
    -- TABS
    -- ========================================================

    local CombatTab = Window:CreateTab("Combat", "⚔️")
    CombatTab:CreateSection("Aim")

    CombatTab:CreateToggle({
        Name = "Silent Headshot",
        Description = "Lock camera to enemy head when holding click",
        Icon = "🎯",
        FeatureId = "silent_headshot",
        Keybind = "X",
        Default = false,
        Callback = function(v) State:setEnabled("silent_headshot", v, true) end,
    })

    CombatTab:CreateSlider({
        Name = "Silent FOV",
        Description = "Field of view radius for silent aim",
        Icon = "📐",
        FeatureId = "silent_fov",
        Min = 30,
        Max = 300,
        Default = 120,
    })

    CombatTab:CreateToggle({
        Name = "Aimbot",
        Description = "Continuous camera lock on closest enemy",
        Icon = "🤖",
        FeatureId = "aimbot",
        Default = false,
        Callback = function(v) State:setEnabled("aimbot", v, true) end,
    })

    CombatTab:CreateSection("Hitbox")

    CombatTab:CreateToggle({
        Name = "Head Expander",
        Description = "Enlarge enemy head hitbox",
        Icon = "🔴",
        FeatureId = "head_expander",
        Default = false,
        Callback = function(v)
            State:setEnabled("head_expander", v, true)
            if not v then restoreAllHitboxes() end
        end,
    })

    CombatTab:CreateSlider({
        Name = "Head Size",
        Description = "Multiplier for head size",
        Icon = "📏",
        FeatureId = "head_size",
        Min = 1,
        Max = 8,
        Default = 3,
    })

    CombatTab:CreateSection("Melee")

    CombatTab:CreateToggle({
        Name = "Backstab",
        Description = "Teleport behind closest enemy (Keybind E)",
        Icon = "🗡️",
        FeatureId = "backstab",
        Keybind = "E",
        Default = false,
        Callback = function(v)
            State:setEnabled("backstab", v, true)
            if v then doBackstab() end
        end,
    })

    local WeaponTab = Window:CreateTab("Weapon", "🔫")
    WeaponTab:CreateSection("Recoil")

    WeaponTab:CreateToggle({
        Name = "No Recoil",
        Description = "Remove all weapon recoil",
        Icon = "🎯",
        FeatureId = "no_recoil",
        Default = false,
    })

    WeaponTab:CreateSection("Fire Rate")

    WeaponTab:CreateToggle({
        Name = "Rapid Fire",
        Description = "Reduce fire delay to minimum",
        Icon = "⚡",
        FeatureId = "rapid_fire",
        Default = false,
    })

    WeaponTab:CreateToggle({
        Name = "Fast Reload",
        Description = "Faster reload animation",
        Icon = "🔄",
        FeatureId = "fast_reload",
        Default = false,
        Callback = function(v)
            State:setEnabled("fast_reload", v, true)
            if not v then restoreReload() end
        end,
    })

    WeaponTab:CreateToggle({
        Name = "Insta Reload",
        Description = "Instant reload",
        Icon = "💨",
        FeatureId = "insta_reload",
        Default = false,
    })

    WeaponTab:CreateSection("Auto")

    WeaponTab:CreateToggle({
        Name = "Auto Shoot",
        Description = "Auto-fire when enemy enters FOV",
        Icon = "🔥",
        FeatureId = "auto_shoot",
        Default = false,
    })

    WeaponTab:CreateSlider({
        Name = "Auto Shoot FOV",
        Description = "Radius for auto-fire",
        Icon = "📐",
        FeatureId = "auto_shoot_fov",
        Min = 30,
        Max = 300,
        Default = 100,
    })

    local MoveTab = Window:CreateTab("Movement", "🏃")
    MoveTab:CreateSection("Speed")

    MoveTab:CreateToggle({
        Name = "Speed",
        Description = "Custom walkspeed",
        Icon = "⚡",
        FeatureId = "speed",
        Default = false,
        Callback = function(v)
            State:setEnabled("speed", v, true)
            if not v then
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then hum.WalkSpeed = 16 end
            end
        end,
    })

    MoveTab:CreateSlider({
        Name = "Speed Value",
        Description = "WalkSpeed value",
        Icon = "📏",
        FeatureId = "speed_value",
        Min = 16,
        Max = 300,
        Default = 50,
    })

    MoveTab:CreateSection("Jump")

    MoveTab:CreateToggle({
        Name = "Infinite Jump",
        Description = "Jump mid-air infinitely",
        Icon = "🦘",
        FeatureId = "infinite_jump",
        Default = false,
        Callback = function(v)
            State:setEnabled("infinite_jump", v, true)
            if v then startAirJump() else stopAirJump() end
        end,
    })

    local VisualsTab = Window:CreateTab("Visuals", "👁️")
    VisualsTab:CreateSection("ESP")

    VisualsTab:CreateToggle({
        Name = "Player ESP",
        Description = "Highlight enemies through walls",
        Icon = "👤",
        FeatureId = "player_esp",
        Default = false,
        Callback = function(v)
            State:setEnabled("player_esp", v, true)
            if v then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character then
                        createESP(p)
                    end
                end
            else
                clearAllESP()
            end
        end,
    })

    VisualsTab:CreateSlider({
        Name = "Max Distance",
        Description = "ESP render range",
        Icon = "📐",
        FeatureId = "max_distance",
        Min = 100,
        Max = 10000,
        Default = 500,
    })

    VisualsTab:CreateSection("Environment")

    VisualsTab:CreateToggle({
        Name = "Low Graphics",
        Description = "Reduce rendering quality for FPS",
        Icon = "📉",
        FeatureId = "low_graphics",
        Default = false,
        Callback = function(v)
            State:setEnabled("low_graphics", v, true)
            applyLowGraphics(v)
        end,
    })

    VisualsTab:CreateToggle({
        Name = "No Shadows",
        Description = "Remove all shadows",
        Icon = "🌑",
        FeatureId = "no_shadows",
        Default = false,
        Callback = function(v)
            State:setEnabled("no_shadows", v, true)
            applyNoShadows(v)
        end,
    })

    VisualsTab:CreateToggle({
        Name = "No Fog",
        Description = "Remove fog and atmosphere",
        Icon = "🌫️",
        FeatureId = "no_fog",
        Default = false,
        Callback = function(v)
            State:setEnabled("no_fog", v, true)
            applyNoFog(v)
        end,
    })

    VisualsTab:CreateToggle({
        Name = "No Particles",
        Description = "Remove all particle effects",
        Icon = "✨",
        FeatureId = "no_particles",
        Default = false,
        Callback = function(v)
            State:setEnabled("no_particles", v, true)
            applyNoParticles(v)
        end,
    })

    -- ========================================================
    -- SETTINGS TAB & NAMED CONFIGS
    -- ========================================================

    local SettingsTab = Window:CreateTab("Settings", "⚙️")
    SettingsTab:CreateSection("Create Config")

    local configInputFrame = Instance.new("Frame", SettingsTab.container)
    configInputFrame.Size = UDim2.new(1, -10, 0, 40)
    configInputFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    configInputFrame.BorderSizePixel = 0
    Instance.new("UICorner", configInputFrame).CornerRadius = UDim.new(0, 8)

    local cInput = Instance.new("TextBox", configInputFrame)
    cInput.Size = UDim2.new(1, -20, 1, -10)
    cInput.Position = UDim2.new(0, 10, 0, 5)
    cInput.BackgroundTransparency = 1
    cInput.Font = Enum.Font.GothamMedium
    cInput.TextSize = 12
    cInput.TextColor3 = Color3.fromRGB(240, 240, 245)
    cInput.PlaceholderText = "Config name + Enter to save..."
    cInput.PlaceholderColor3 = Color3.fromRGB(90, 90, 105)
    cInput.Text = ""
    cInput.ClearTextOnFocus = false
    cInput.TextXAlignment = Enum.TextXAlignment.Left

    SettingsTab:CreateSection("Saved Configs")

    local configListFrame = Instance.new("Frame", SettingsTab.container)
    configListFrame.Size = UDim2.new(1, -10, 0, 160)
    configListFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    configListFrame.BorderSizePixel = 0
    Instance.new("UICorner", configListFrame).CornerRadius = UDim.new(0, 8)

    local configScroll = Instance.new("ScrollingFrame", configListFrame)
    configScroll.Size = UDim2.new(1, -12, 1, -12)
    configScroll.Position = UDim2.new(0, 6, 0, 6)
    configScroll.BackgroundTransparency = 1
    configScroll.BorderSizePixel = 0
    configScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    configScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    configScroll.ScrollBarThickness = 3
    configScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 180, 255)

    local configListLayout = Instance.new("UIListLayout", configScroll)
    configListLayout.Padding = UDim.new(0, 4)

    local function applyLoadedOptimizations()
        if State:isEnabled("low_graphics") then applyLowGraphics(true) end
        if State:isEnabled("no_shadows") then applyNoShadows(true) end
        if State:isEnabled("no_fog") then applyNoFog(true) end
        if State:isEnabled("no_particles") then applyNoParticles(true) end
    end

    local function refreshConfigList()
        for _, child in ipairs(configScroll:GetChildren()) do
            if child:IsA("TextButton") or child:IsA("Frame") then
                child:Destroy()
            end
        end

        local configs = Config.listNamed("arsenal")
        local currentAutoload = Config.getAutoload()

        if #configs == 0 then
            local empty = Instance.new("TextLabel", configScroll)
            empty.Size = UDim2.new(1, 0, 0, 30)
            empty.BackgroundTransparency = 1
            empty.Font = Enum.Font.Gotham
            empty.TextSize = 11
            empty.TextColor3 = Color3.fromRGB(90, 90, 105)
            empty.Text = "No configs saved yet."
            return
        end

        for _, name in ipairs(configs) do
            local entry = Instance.new("Frame", configScroll)
            entry.Size = UDim2.new(1, -4, 0, 32)
            entry.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
            entry.BorderSizePixel = 0
            Instance.new("UICorner", entry).CornerRadius = UDim.new(0, 6)

            local nameLbl = Instance.new("TextLabel", entry)
            nameLbl.Size = UDim2.new(0.5, 0, 1, 0)
            nameLbl.Position = UDim2.new(0, 10, 0, 0)
            nameLbl.BackgroundTransparency = 1
            nameLbl.Font = Enum.Font.GothamBold
            nameLbl.TextSize = 11
            nameLbl.TextColor3 = (currentAutoload == name) and Color3.fromRGB(255, 180, 50) or Color3.fromRGB(240, 240, 245)
            nameLbl.Text = (currentAutoload == name and "⚡ " or "") .. name
            nameLbl.TextXAlignment = Enum.TextXAlignment.Left

            local loadBtn = Instance.new("TextButton", entry)
            loadBtn.Size = UDim2.new(0, 50, 0, 22)
            loadBtn.Position = UDim2.new(1, -110, 0.5, -11)
            loadBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 255)
            loadBtn.Text = "Load"
            loadBtn.Font = Enum.Font.GothamBold
            loadBtn.TextSize = 10
            loadBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
            loadBtn.AutoButtonColor = false
            Instance.new("UICorner", loadBtn).CornerRadius = UDim.new(0, 4)
            loadBtn.MouseButton1Click:Connect(function()
                local ok, err = Config.loadNamed(State, "arsenal", name)
                if ok then
                    UI:syncAll()
                    applyLoadedOptimizations()
                    Window:Notify("Config", "Loaded: " .. name, 3, "success")
                else
                    Window:Notify("Error", tostring(err), 3, "error")
                end
                refreshConfigList()
            end)

            local autoBtn = Instance.new("TextButton", entry)
            autoBtn.Size = UDim2.new(0, 22, 0, 22)
            autoBtn.Position = UDim2.new(1, -55, 0.5, -11)
            autoBtn.BackgroundColor3 = (currentAutoload == name) and Color3.fromRGB(255, 180, 50) or Color3.fromRGB(35, 35, 45)
            autoBtn.Text = "⚡"
            autoBtn.Font = Enum.Font.GothamBold
            autoBtn.TextSize = 11
            autoBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
            autoBtn.AutoButtonColor = false
            Instance.new("UICorner", autoBtn).CornerRadius = UDim.new(0, 4)
            autoBtn.MouseButton1Click:Connect(function()
                if currentAutoload == name then
                    Config.clearAutoload()
                    Window:Notify("Autoload", "Disabled", 3, "info")
                else
                    Config.setAutoload(name)
                    Window:Notify("Autoload", "Set: " .. name, 3, "success")
                end
                refreshConfigList()
            end)

            local delBtn = Instance.new("TextButton", entry)
            delBtn.Size = UDim2.new(0, 22, 0, 22)
            delBtn.Position = UDim2.new(1, -28, 0.5, -11)
            delBtn.BackgroundColor3 = Color3.fromRGB(60, 15, 20)
            delBtn.Text = "×"
            delBtn.Font = Enum.Font.GothamBold
            delBtn.TextSize = 14
            delBtn.TextColor3 = Color3.fromRGB(255, 40, 40)
            delBtn.AutoButtonColor = false
            Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 4)
            delBtn.MouseButton1Click:Connect(function()
                Config.deleteNamed("arsenal", name)
                Window:Notify("Delete", "Deleted: " .. name, 3, "info")
                refreshConfigList()
            end)
        end
    end

    cInput.FocusLost:Connect(function(enterPressed)
        if enterPressed and cInput.Text ~= "" then
            Config.saveNamed(State, "arsenal", cInput.Text)
            Window:Notify("Config", "Saved: " .. cInput.Text, 3, "success")
            cInput.Text = ""
            refreshConfigList()
        end
    end)

    SettingsTab:CreateButton({
        Name = "🔄 Refresh List",
        Callback = function()
            refreshConfigList()
            Window:Notify("Refresh", "Config list updated", 2, "info")
        end,
    })

    SettingsTab:CreateButton({
        Name = "🚫 Disable Autoload",
        Callback = function()
            Config.clearAutoload()
            refreshConfigList()
        end,
    })

    refreshConfigList()

    SettingsTab:CreateSection("Optimizations")

    SettingsTab:CreateButton({
        Name = "⚡ Max FPS Boost",
        Callback = function()
            State:setEnabled("low_graphics", true)
            applyLowGraphics(true)
            State:setEnabled("no_shadows", true)
            applyNoShadows(true)
            State:setEnabled("no_fog", true)
            applyNoFog(true)
            State:setEnabled("no_particles", true)
            applyNoParticles(true)
            UI:syncAll()
            Window:Notify("Boost", "All optimizations enabled", 3, "success")
        end,
    })

    SettingsTab:CreateButton({
        Name = "🔄 Reset Optimizations",
        Callback = function()
            State:setEnabled("low_graphics", false)
            applyLowGraphics(false)
            State:setEnabled("no_shadows", false)
            applyNoShadows(false)
            State:setEnabled("no_fog", false)
            applyNoFog(false)
            State:setEnabled("no_particles", false)
            applyNoParticles(false)
            UI:syncAll()
            Window:Notify("Reset", "Optimizations reset", 3, "info")
        end,
    })

    SettingsTab:CreateSection("Danger Zone")

    SettingsTab:CreateButton({
        Name = "Unload Script",
        Danger = true,
        Callback = function()
            if getgenv().BetaX_Unload then
                getgenv().BetaX_Unload()
            end
        end,
    })

    -- ========================================================
    -- CREDITS TAB
    -- ========================================================

    local CreditsTab = Window:CreateTab("Credits", "➕")
    CreditsTab:CreateSection("Founder & Developer")
    CreditsTab:CreateLabel("Sr Red", Color3.fromRGB(255, 50, 50))

    CreditsTab:CreateSection("Community")
    CreditsTab:CreateLabel("discord.gg/ScZfU2mAGm", Color3.fromRGB(88, 101, 242))
    CreditsTab:CreateButton({
        Name = "📋 Copy Discord Link",
        Callback = function()
            if setclipboard then
                setclipboard("https://discord.gg/ScZfU2mAGm")
                Window:Notify("Copied", "Discord link copied!", 3, "success")
            end
        end,
    })

    CreditsTab:CreateSection("Version")
    CreditsTab:CreateLabel(FULL_VERSION, Color3.fromRGB(140, 140, 155))
    CreditsTab:CreateLabel("© 2026 Sr Red", Color3.fromRGB(90, 90, 105))

    -- ========================================================
    -- AUTOLOAD & CLEANUP
    -- ========================================================

    task.defer(function()
        local autoloadName = Config.getAutoload()
        if autoloadName then
            task.wait(1)
            local ok = Config.loadNamed(State, "arsenal", autoloadName)
            if ok then
                UI:syncAll()
                applyLoadedOptimizations()
                Window:Notify("Autoload", "Loaded: " .. autoloadName, 3, "success")
            end
        end
    end)

    BetaX:onUnload(function()
        restoreAllHitboxes()
        clearAllESP()
        restoreReload()
        stopAirJump()
        if fovCircle and fovCircle.Remove then
            pcall(function() fovCircle:Remove() end)
        end
        applyLowGraphics(false)
        applyNoShadows(false)
        applyNoFog(false)
        applyNoParticles(false)
        if silentOriginalCam then
            Camera.CFrame = silentOriginalCam
            silentOriginalCam = nil
        end
    end)

    print("[BetaX] " .. FULL_VERSION .. " loaded.")
end
]==========]

-- === BetaXLoader ===
-- ============================================================
-- BetaXLoader.lua
-- ============================================================

local Players           = game:GetService("Players")
local UserInputService  = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")
local HttpService       = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

local BASE_URL = "https://raw.githubusercontent.com/SEU_USER/BetaX/main/dist/"

-- ============================================================
-- UI LOADER
-- ============================================================

local function loadUI()
    if getgenv().BetaX_Embedded_UI then
        return getgenv().BetaX_Embedded_UI
    end
    local ok, src = pcall(function()
        return game:HttpGet(BASE_URL .. "BetaXUI.lua")
    end)
    if not ok or not src then
        error("[BetaX] Failed to load BetaXUI.lua: " .. tostring(src))
    end
    local fn, err = loadstring(src)
    if not fn then
        error("[BetaX] Compile error in BetaXUI.lua: " .. tostring(err))
    end
    return fn()
end

local UI = loadUI()

-- ============================================================
-- STATE
-- ============================================================

local State = {
    features = {},
    keybinds = {},
    labels   = {},
    unloaded = false,
}

function State:register(id, opts)
    opts = opts or {}
    self.features = self.features or {}
    self.keybinds = self.keybinds or {}
    self.labels = self.labels or {}

    if not self.features[id] then
        self.features[id] = {
            id       = id,
            enabled  = opts.default or false,
            value    = opts.value,
            onToggle = opts.onToggle,
            onValue  = opts.onValue,
            kind     = opts.kind or "toggle",
            label    = opts.label or id,
        }
    else
        if opts.onToggle ~= nil then self.features[id].onToggle = opts.onToggle end
        if opts.onValue ~= nil then self.features[id].onValue = opts.onValue end
        if opts.value ~= nil and self.features[id].value == nil then
            self.features[id].value = opts.value
        end
        if opts.label ~= nil then self.features[id].label = opts.label end
    end

    if opts.keybind then
        self.keybinds[id] = opts.keybind
    end
    if opts.label then
        self.labels[id] = opts.label
    end
    return self.features[id]
end

function State:get(id)
    self.features = self.features or {}
    return self.features[id]
end

function State:isEnabled(id)
    self.features = self.features or {}
    local f = self.features[id]
    return f and f.enabled or false
end

function State:setEnabled(id, v, silent)
    self.features = self.features or {}
    local f = self.features[id]
    if not f or f.enabled == v then return end
    f.enabled = v
    if not silent and f.onToggle then
        pcall(f.onToggle, v)
    end
end

function State:toggle(id, silent)
    self.features = self.features or {}
    local f = self.features[id]
    if not f then return end
    self:setEnabled(id, not f.enabled, silent)
end

function State:getValue(id)
    self.features = self.features or {}
    local f = self.features[id]
    return f and f.value
end

function State:setValue(id, v, silent)
    self.features = self.features or {}
    local f = self.features[id]
    if not f then return end
    f.value = v
    if not silent and f.onValue then
        pcall(f.onValue, v)
    end
end

function State:trigger(id)
    self.features = self.features or {}
    local f = self.features[id]
    if not f then return end
    if f.onToggle then pcall(f.onToggle) end
end

-- ============================================================
-- ENTITY
-- ============================================================

local Entity = { teamMode = "auto" }

function Entity.isEnemy(player)
    if player == LocalPlayer then return false end
    if not player.Character then return false end

    local hum = player.Character:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end

    if Entity.teamMode == "ffa" then return true end

    local myTeam = LocalPlayer.Team
    if myTeam == nil then return true end
    if player.Team == nil then return false end
    return player.Team ~= myTeam
end

function Entity.getLocalHRP()
    local c = LocalPlayer.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

function Entity.getLocalHead()
    local c = LocalPlayer.Character
    return c and c:FindFirstChild("Head")
end

function Entity.getHead(player)
    local c = player.Character
    return c and c:FindFirstChild("Head")
end

function Entity.getHRP(player)
    local c = player.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

function Entity.hasLineOfSight(fromPos, targetPart)
    if not targetPart or not targetPart.Parent then return false end
    if not targetPart:IsA("BasePart") then return false end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
    local exclusions = {}
    if LocalPlayer.Character then
        table.insert(exclusions, LocalPlayer.Character)
    end
    table.insert(exclusions, targetPart.Parent)
    params.FilterDescendantsInstances = exclusions
    local direction = targetPart.Position - fromPos
    local distance = direction.Magnitude
    if distance < 0.1 then return true end
    local unitDir = direction.Unit
    local origin = fromPos + unitDir * 2
    local rayLength = distance - 2
    if rayLength <= 0 then return true end
    return workspace:Raycast(origin, unitDir * rayLength, params) == nil
end

-- ============================================================
-- CONFIG
-- ============================================================

local Config = {}

local BASE_FOLDER = "BetaX_Configs"
local AUTOLOAD_FILE = "BetaX_Arsenal_Autoload.txt"

local function ensureFolder()
    if makefolder then
        if not isfolder(BASE_FOLDER) then
            pcall(function() makefolder(BASE_FOLDER) end)
        end
    end
end

local function configFolder(gameName)
    return BASE_FOLDER .. "/" .. (gameName or "global")
end

local function configFile(gameName, name)
    if name and name ~= "" then
        return configFolder(gameName) .. "/" .. name .. ".json"
    end
    return "BetaX_" .. (gameName or "global") .. ".json"
end

function Config.save(state, gameName)
    state.features = state.features or {}
    state.keybinds = state.keybinds or {}

    local data = { features = {}, keybinds = state.keybinds }
    for id, f in pairs(state.features) do
        data.features[id] = { enabled = f.enabled, value = f.value }
    end
    local ok, err = pcall(function()
        writefile(configFile(gameName), HttpService:JSONEncode(data))
    end)
    return ok, err
end

function Config.load(state, gameName)
    local ok, raw = pcall(readfile, configFile(gameName))
    if not ok or not raw then return false, "No saved config" end

    local ok2, data = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not ok2 or not data then return false, "Corrupted config file" end

    state.features = state.features or {}
    state.keybinds = state.keybinds or {}

    if data.keybinds then
        for id, key in pairs(data.keybinds) do
            state.keybinds[id] = key
        end
    end
    if data.features then
        for id, saved in pairs(data.features) do
            local f = state.features[id]
            if f then
                f.enabled = saved.enabled
                f.value   = saved.value
            end
        end
    end
    return true
end

function Config.saveNamed(state, gameName, name)
    ensureFolder()
    local folder = configFolder(gameName)
    if isfolder and not isfolder(folder) then
        pcall(function() makefolder(folder) end)
    end

    state.features = state.features or {}
    state.keybinds = state.keybinds or {}

    local data = { features = {}, keybinds = state.keybinds }
    for id, f in pairs(state.features) do
        data.features[id] = { enabled = f.enabled, value = f.value }
    end
    local ok = pcall(function()
        writefile(configFile(gameName, name), HttpService:JSONEncode(data))
    end)
    return ok
end

function Config.loadNamed(state, gameName, name)
    local ok, raw = pcall(readfile, configFile(gameName, name))
    if not ok or not raw then return false, "Config not found" end

    local ok2, data = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not ok2 or not data then return false, "Corrupted config" end

    state.features = state.features or {}
    state.keybinds = state.keybinds or {}

    if data.keybinds then
        for id, key in pairs(data.keybinds) do
            state.keybinds[id] = key
        end
    end
    if data.features then
        for id, saved in pairs(data.features) do
            local f = state.features[id]
            if f then
                f.enabled = saved.enabled
                f.value   = saved.value
            end
        end
    end
    return true
end

function Config.deleteNamed(gameName, name)
    local path = configFile(gameName, name)
    if isfile and isfile(path) then
        pcall(function() delfile(path) end)
        return true
    end
    return false
end

function Config.listNamed(gameName)
    local list = {}
    local folder = configFolder(gameName)
    if listfiles and isfolder and isfolder(folder) then
        for _, file in ipairs(listfiles(folder)) do
            if file:sub(-5) == ".json" then
                local name = file:match("([^/\\]+)%.json$")
                if name then table.insert(list, name) end
            end
        end
    end
    return list
end

function Config.setAutoload(name)
    ensureFolder()
    local ok = pcall(function()
        writefile(AUTOLOAD_FILE, name)
    end)
    return ok
end

function Config.clearAutoload()
    pcall(function()
        if isfile and isfile(AUTOLOAD_FILE) then
            delfile(AUTOLOAD_FILE)
        end
    end)
end

function Config.getAutoload()
    local ok, content = pcall(function()
        return readfile(AUTOLOAD_FILE)
    end)
    if ok and content and content ~= "" then
        return content
    end
    return nil
end

-- ============================================================
-- KEYBINDS
-- ============================================================

local Keybind = { recordingFor = nil }

function Keybind.bind(state, ui, notifyFn)
    UserInputService.InputBegan:Connect(function(input, gp)
        if gp or state.unloaded then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

        state.keybinds = state.keybinds or {}
        state.features = state.features or {}

        if Keybind.recordingFor then
            local featId = Keybind.recordingFor
            local function restore()
                Keybind.recordingFor = nil
                local h = ui.handles[featId]
                if h and h.setKeybind then
                    h.setKeybind(state.keybinds[featId])
                end
            end

            if input.KeyCode == Enum.KeyCode.Escape then
                restore()
                return
            end

            local newKey = input.KeyCode.Name

            if newKey == "K" then
                notifyFn("Keybind Blocked", "K is reserved for Minimize", 4, true)
                restore()
                return
            end

            for otherId, otherKey in pairs(state.keybinds) do
                if otherKey == newKey and otherId ~= featId then
                    local lbl = state.labels[otherId] or otherId
                    notifyFn("Keybind In Use", newKey .. " is already bound to: " .. lbl, 4, true)
                    restore()
                    return
                end
            end

            state.keybinds[featId] = newKey
            Keybind.recordingFor = nil
            local h = ui.handles[featId]
            if h and h.setKeybind then
                h.setKeybind(newKey)
            end
            return
        end

        if input.KeyCode == Enum.KeyCode.K then
            ui:setMinimized(not ui.minimized)
            return
        end

        local keyName = input.KeyCode.Name
        for featId, key in pairs(state.keybinds) do
            if key == keyName then
                local f = state:get(featId)
                if f then
                    if f.kind == "action" then
                        state:trigger(featId)
                    elseif f.kind == "toggle" then
                        state:toggle(featId)
                        local h = ui.handles[featId]
                        if h and h.sync then h.sync() end
                    end
                end
            end
        end
    end)
end

function Keybind.startRecording(featId, ui, state)
    Keybind.recordingFor = featId
    local h = ui and ui.handles[featId]
    if h and h.keyBtn then
        h.keyBtn.Text = "..."
        h.keyBtn.BackgroundColor3 = Color3.fromRGB(255, 180, 60)
    end
end

-- ============================================================
-- HUB INIT
-- ============================================================

local ui = UI.new(State, Keybind)

local function notify(title, content, duration, isError)
    UI.notify(title, content, duration, isError)
end

Keybind.bind(State, ui, notify)

local unloadCallbacks = {}

local function addLoop(service, fn)
    return service:Connect(function()
        if State.unloaded then return end
        pcall(fn)
    end)
end

local BetaX = {
    UI       = ui,
    State    = State,
    Notify   = notify,
    Config   = Config,
    Keybind  = Keybind,
    Entity   = Entity,
    GameName = nil,
    onTick = function(_, fn)
        return addLoop(RunService.RenderStepped, fn)
    end,
    onHeartbeat = function(_, fn)
        return addLoop(RunService.Heartbeat, fn)
    end,
    onUnload = function(_, fn)
        table.insert(unloadCallbacks, fn)
    end,
}

getgenv().BetaX = BetaX
_G.BetaX = BetaX

-- ============================================================
-- GAME LOADER
-- ============================================================

local GAMES = {
    [286090429] = "arsenal",
}

local function loadGameModule(gameName)
    if getgenv().BetaX_Embedded_GAME_NAME == gameName
        and getgenv().BetaX_Embedded_GAME_SOURCE then
        local fn, err = loadstring(getgenv().BetaX_Embedded_GAME_SOURCE)
        if not fn then return nil, "Dev error: " .. tostring(err) end
        return fn()
    end

    local url = BASE_URL .. "games/" .. gameName .. ".lua"
    local ok, src = pcall(function()
        return game:HttpGet(url)
    end)
    if not ok or not src then
        return nil, "Failed to download " .. url .. " (" .. tostring(src) .. ")"
    end

    local fn, err = loadstring(src)
    if not fn then
        return nil, "Compile error in " .. gameName .. ": " .. tostring(err)
    end
    return fn()
end

local gameName = GAMES[game.PlaceId]
if not gameName then
    ui:setSubtitle("This game is not supported")
    notify("Not Supported", "PlaceId: " .. tostring(game.PlaceId), 5, true)
    warn("[BetaX] Unsupported PlaceId: " .. tostring(game.PlaceId))
    return
end

ui:setSubtitle("Loading " .. gameName .. "...")
BetaX.GameName = gameName

task.spawn(function()
    local gameInit, err = loadGameModule(gameName)
    if not gameInit then
        ui:setSubtitle("Game Not Supported")
        notify("Not Supported", tostring(err), 5, true)
        warn("[BetaX] " .. tostring(err))
        return
    end

    local ok, initErr = pcall(gameInit, BetaX)
    if not ok then
        ui:setSubtitle("Init Error")
        notify("Init Error", tostring(initErr), 5, true)
        warn("[BetaX] Init error: " .. tostring(initErr))
        return
    end

    ui:setSubtitle(gameName .. " • BetaX")
    notify("BetaX Loaded", gameName .. " is ready", 3, false)
end)

-- ============================================================
-- UNLOAD
-- ============================================================

getgenv().BetaX_Unload = function()
    State.unloaded = true
    for _, fn in ipairs(unloadCallbacks) do
        pcall(fn)
    end
    ui:destroy()
    print("[BetaX] Unloaded.")
end

_G.__BETAX_UNLOAD = getgenv().BetaX_Unload

print("[BetaX] Loaded. PlaceId: " .. tostring(game.PlaceId))
print("[BetaX] K = Minimize UI")