-- ============================================================
-- BetaXUI.lua
-- ============================================================

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Theme = {
    Bg       = Color3.fromRGB(14, 14, 18),
    Surface  = Color3.fromRGB(22, 22, 28),
    Surface2 = Color3.fromRGB(32, 32, 40),
    Border   = Color3.fromRGB(45, 45, 55),
    Primary  = Color3.fromRGB(0, 180, 255),
    Success  = Color3.fromRGB(0, 220, 130),
    Danger   = Color3.fromRGB(255, 70, 70),
    Warning  = Color3.fromRGB(255, 180, 60),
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
    frame.Size = UDim2.new(0, 260, 0, 60)
    frame.Position = UDim2.new(1, 20, 0, 80 + idx * 70)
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
    c.Size = UDim2.new(1, -20, 0, 28)
    c.Position = UDim2.new(0, 12, 0, 26)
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
        { Position = UDim2.new(1, -280, 0, 80 + idx * 70) }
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
    self.state = state or {}
    self.state.features = self.state.features or {}
    self.state.keybinds = self.state.keybinds or {}
    self.state.labels = self.state.labels or {}
    self.keybind = keybindModule
    self.tabs = {}
    self.handles = {}
    self.minimized = false
    self.drag = nil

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
    frame.Size = UDim2.new(0, 540, 0, 380)
    frame.Position = UDim2.new(0.5, -270, 0.5, -190)
    frame.BackgroundColor3 = Theme.Bg
    frame.BorderSizePixel = 0
    corner(frame, 12)
    self.frame = frame

    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = Theme.Border
    stroke.Thickness = 1
    stroke.Transparency = 0.4

    local header = Instance.new("Frame", frame)
    header.Size = UDim2.new(1, 0, 0, 46)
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
    title.Position = UDim2.new(0, 18, 0, 4)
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
    sub.Position = UDim2.new(0, 18, 0, 22)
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
    sidebar.Size = UDim2.new(0, 130, 1, -60)
    sidebar.Position = UDim2.new(0, 10, 0, 54)
    sidebar.BackgroundColor3 = Theme.Surface
    sidebar.BorderSizePixel = 0
    corner(sidebar, 10)
    self.sidebar = sidebar

    local content = Instance.new("Frame", frame)
    content.Size = UDim2.new(1, -160, 1, -64)
    content.Position = UDim2.new(0, 150, 0, 54)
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

function UI:setMinimized(v)
    self.minimized = v
    self.sidebar.Visible = not v
    self.content.Visible = not v
    self.frame.Size = v and UDim2.new(0, 540, 0, 46) or UDim2.new(0, 540, 0, 380)
end

function UI:setSubtitle(text)
    if self.subtitle then self.subtitle.Text = text end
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
-- TABS
-- ============================================================

function UI:addTab(id, name, icon)
    local state = self.state
    local keybind = self.keybind
    local tab = { id = id, name = name }

    local btn = Instance.new("TextButton", self.sidebar)
    btn.Size = UDim2.new(1, -16, 0, 36)
    btn.Position = UDim2.new(0, 8, 0, 8 + #self.tabs * 42)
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

    function tab:CreateSection(title)
        local holder = Instance.new("Frame", container)
        holder.Size = UDim2.new(1, -10, 0, 22)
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
        local featureId = cfg.FeatureId or (cfg.Name or "toggle"):lower():gsub("%s+", "_")
        state.features = state.features or {}
        state.keybinds = state.keybinds or {}
        state.labels = state.labels or {}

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
        titleLbl.Text = cfg.Name or featureId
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
        local boundKey = state.keybinds[featureId]
        keyBtn.BackgroundColor3 = boundKey and Theme.Primary or Theme.Surface2
        keyBtn.Text = boundKey or "key"
        keyBtn.Font = Theme.FontBold
        keyBtn.TextSize = 10
        keyBtn.TextColor3 = boundKey and Theme.Text or Theme.TextDim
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
        local featureId = cfg.FeatureId or (cfg.Name or "slider"):lower():gsub("%s+", "_")
        local minV = cfg.Min or 0
        local maxV = cfg.Max or 100
        local defV = cfg.Default or minV

        state.features = state.features or {}
        state.keybinds = state.keybinds or {}

        local f = state:get(featureId)
        if not f then
            f = state:register(featureId, {
                kind = "slider",
                value = defV,
                onValue = cfg.Callback,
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
        titleLbl.Text = cfg.Name or featureId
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
            local raw = (x - p.X) / s.X
            if raw < 0 then raw = 0 end
            if raw > 1 then raw = 1 end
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

        game:GetService("RunService").RenderStepped:Connect(function()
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

    return tab
end

getgenv().BetaX_Embedded_UI = UI
_G.BetaX_Embedded_UI = UI

return UI