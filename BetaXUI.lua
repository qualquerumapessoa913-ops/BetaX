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