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
    Info     = Color3.fromRGB(88, 101, 242),
    Text     = Color3.fromRGB(240, 240, 250),
    TextDim  = Color3.fromRGB(150, 155, 170),
    Font     = Enum.Font.GothamMedium,
    FontBold = Enum.Font.GothamBold,
}

local UI = {}

local activeNotifs = {}

local function corner(parent, radius)
    local c = Instance.new("UICorner", parent)
    c.CornerRadius = UDim.new(0, radius)
    return c
end

-- ============================================================
-- NOTIFICATIONS
-- ============================================================

local function pushNotify(gui, title, content, duration, typeStr)
    if not gui then return end
    duration = duration or 4
    local idx = #activeNotifs

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 270, 0, 62)
    frame.Position = UDim2.new(1, 20, 0, 80 + idx * 72)
    frame.BackgroundColor3 = Theme.Surface
    frame.BorderSizePixel = 0
    frame.ZIndex = 999
    frame.Parent = gui
    corner(frame, 10)

    local color = Theme.Warning
    if typeStr == "error" then color = Theme.Danger
    elseif typeStr == "success" then color = Theme.Success
    elseif typeStr == "info" then color = Theme.Info end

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
        { Position = UDim2.new(1, -290, 0, 80 + idx * 72) }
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

function UI:CreateWindow(opts)
    opts = opts or {}
    local old = Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("BetaX")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "BetaX"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

    local Window = {
        gui = gui,
        tabs = {},
        handles = {},
        minimized = false,
        drag = nil,
        connections = {},
        toggleKey = opts.ToggleKey or Enum.KeyCode.K,
    }

    local frame = Instance.new("Frame", gui)
    frame.Name = "Main"
    frame.Size = UDim2.new(0, 580, 0, 440)
    frame.Position = UDim2.new(0.5, -290, 0.5, -220)
    frame.BackgroundColor3 = Theme.Bg
    frame.BorderSizePixel = 0
    corner(frame, 12)
    Window.frame = frame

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
    title.Text = opts.Title or "BETAX"
    title.TextColor3 = Theme.Primary
    title.TextSize = 15
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Active = true

    local sub = Instance.new("TextLabel", header)
    sub.Size = UDim2.new(1, -100, 0, 18)
    sub.Position = UDim2.new(0, 18, 0, 22)
    sub.BackgroundTransparency = 1
    sub.Font = Theme.Font
    sub.Text = opts.Subtitle or "Loading..."
    sub.TextColor3 = Theme.TextDim
    sub.TextSize = 11
    sub.TextXAlignment = Enum.TextXAlignment.Left
    Window.subtitle = sub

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
    sidebar.Size = UDim2.new(0, 135, 1, -60)
    sidebar.Position = UDim2.new(0, 10, 0, 54)
    sidebar.BackgroundColor3 = Theme.Surface
    sidebar.BorderSizePixel = 0
    corner(sidebar, 10)

    local content = Instance.new("Frame", frame)
    content.Size = UDim2.new(1, -165, 1, -64)
    content.Position = UDim2.new(0, 155, 0, 54)
    content.BackgroundTransparency = 1

    function Window:setMinimized(v)
        self.minimized = v
        sidebar.Visible = not v
        content.Visible = not v
        frame.Size = v and UDim2.new(0, 580, 0, 46) or UDim2.new(0, 580, 0, 440)
    end

    function Window:Notify(t, c, d, typeStr)
        pushNotify(gui, t, c, d, typeStr)
    end

    function Window:Destroy()
        for _, conn in ipairs(Window.connections) do
            pcall(function() conn:Disconnect() end)
        end
        Window.connections = {}
        for _, n in ipairs(activeNotifs) do
            if n and n.Parent then n:Destroy() end
        end
        activeNotifs = {}
        if gui then gui:Destroy() end
    end

    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            Window.drag = {
                start = input.Position,
                frameStart = frame.Position,
            }
        end
    end)

    table.insert(Window.connections, UserInputService.InputChanged:Connect(function(input)
        if not Window.drag then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local d = input.Position - Window.drag.start
            frame.Position = UDim2.new(
                Window.drag.frameStart.X.Scale, Window.drag.frameStart.X.Offset + d.X,
                Window.drag.frameStart.Y.Scale, Window.drag.frameStart.Y.Offset + d.Y
            )
        end
    end))

    table.insert(Window.connections, UserInputService.InputEnded:Connect(function(input)
        if not Window.drag then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            Window.drag = nil
        end
    end))

    table.insert(Window.connections, UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.UserInputType == Enum.UserInputType.Keyboard
            and input.KeyCode == Window.toggleKey then
            Window:setMinimized(not Window.minimized)
        end
    end))

    minBtn.MouseButton1Click:Connect(function()
        Window:setMinimized(not Window.minimized)
    end)

    function Window:CreateTab(name, icon)
        local tab = { name = name, window = Window }

        local btn = Instance.new("TextButton", sidebar)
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

        local container = Instance.new("ScrollingFrame", content)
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

        tab.btn = btn
        tab.container = container

        local function activate()
            for _, t in ipairs(Window.tabs) do
                t.container.Visible = false
                t.btn.BackgroundColor3 = Theme.Surface
                t.btn.TextColor3 = Theme.TextDim
            end
            container.Visible = true
            btn.BackgroundColor3 = Theme.Primary
            btn.TextColor3 = Theme.Text
        end

        btn.MouseButton1Click:Connect(activate)
        table.insert(Window.tabs, tab)
        if #Window.tabs == 1 then activate() end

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

        function tab:CreateToggle(cfg)
            cfg = cfg or {}
            local holder = Instance.new("Frame", container)
            holder.Size = UDim2.new(1, -10, 0, 44)
            holder.BackgroundColor3 = Theme.Surface
            holder.BorderSizePixel = 0
            corner(holder, 6)

            local titleLbl = Instance.new("TextLabel", holder)
            titleLbl.Size = UDim2.new(0.72, 0, 0, 18)
            titleLbl.Position = UDim2.new(0, 10, 0, 5)
            titleLbl.BackgroundTransparency = 1
            titleLbl.Font = Theme.Font
            titleLbl.TextSize = 12
            titleLbl.TextColor3 = Theme.Text
            titleLbl.Text = ((cfg.Icon and (cfg.Icon .. "  ")) or "") .. (cfg.Name or "Toggle")
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left

            local descLbl = Instance.new("TextLabel", holder)
            descLbl.Size = UDim2.new(0.72, 0, 0, 14)
            descLbl.Position = UDim2.new(0, 10, 0, 23)
            descLbl.BackgroundTransparency = 1
            descLbl.Font = Theme.Font
            descLbl.TextSize = 10
            descLbl.TextColor3 = Theme.TextDim
            descLbl.Text = cfg.Description or ""
            descLbl.TextXAlignment = Enum.TextXAlignment.Left

            local state = cfg.Default and true or false

            local tglBtn = Instance.new("TextButton", holder)
            tglBtn.Size = UDim2.new(0, 48, 0, 22)
            tglBtn.Position = UDim2.new(1, -54, 0.5, -11)
            tglBtn.BackgroundColor3 = state and Theme.Success or Theme.Surface2
            tglBtn.Text = state and "ON" or "OFF"
            tglBtn.Font = Theme.FontBold
            tglBtn.TextSize = 10
            tglBtn.TextColor3 = Theme.Text
            tglBtn.AutoButtonColor = false
            corner(tglBtn, 5)

            tglBtn.MouseButton1Click:Connect(function()
                state = not state
                tglBtn.Text = state and "ON" or "OFF"
                tglBtn.BackgroundColor3 = state and Theme.Success or Theme.Surface2
                if cfg.Callback then pcall(cfg.Callback, state) end
            end)
            return holder
        end

        function tab:CreateSlider(cfg)
            cfg = cfg or {}
            local minV = cfg.Min or 0
            local maxV = cfg.Max or 100
            local cur = cfg.Default or minV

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
            titleLbl.Text = ((cfg.Icon and (cfg.Icon .. "  ")) or "") .. (cfg.Name or "Slider")
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left

            local valLbl = Instance.new("TextLabel", holder)
            valLbl.Size = UDim2.new(0.25, 0, 0, 18)
            valLbl.Position = UDim2.new(0.72, 0, 0, 5)
            valLbl.BackgroundTransparency = 1
            valLbl.Font = Theme.FontBold
            valLbl.TextSize = 11
            valLbl.TextColor3 = Theme.Primary
            valLbl.Text = tostring(cur)
            valLbl.TextXAlignment = Enum.TextXAlignment.Right

            local barBg = Instance.new("Frame", holder)
            barBg.Size = UDim2.new(1, -20, 0, 5)
            barBg.Position = UDim2.new(0, 10, 0, 32)
            barBg.BackgroundColor3 = Theme.Surface2
            barBg.BorderSizePixel = 0
            corner(barBg, 999)

            local fill = Instance.new("Frame", barBg)
            fill.Size = UDim2.new((cur - minV) / (maxV - minV), 0, 1, 0)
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
                if cfg.Callback then pcall(cfg.Callback, v) end
            end

            click.MouseButton1Down:Connect(function()
                dragging = true
                update(UserInputService:GetMouseLocation().X)
            end)

            table.insert(Window.connections, UserInputService.InputEnded:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1
                    or i.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end))

            table.insert(Window.connections, game:GetService("RunService").RenderStepped:Connect(function()
                if dragging then
                    update(UserInputService:GetMouseLocation().X)
                end
            end))

            return holder
        end

        function tab:CreateButton(cfg)
            cfg = cfg or {}
            local holder = Instance.new("Frame", container)
            holder.Size = UDim2.new(1, -10, 0, 34)
            holder.BackgroundColor3 = cfg.Danger and Color3.fromRGB(60, 25, 25) or Theme.Surface
            holder.BorderSizePixel = 0
            corner(holder, 6)

            local btn = Instance.new("TextButton", holder)
            btn.Size = UDim2.new(1, 0, 1, 0)
            btn.BackgroundTransparency = 1
            btn.Text = cfg.Name or "Button"
            btn.Font = Theme.Font
            btn.TextColor3 = cfg.Danger and Theme.Danger or Theme.Text
            btn.TextSize = 12
            btn.AutoButtonColor = false

            btn.MouseEnter:Connect(function()
                holder.BackgroundColor3 = cfg.Danger and Color3.fromRGB(80, 30, 30) or Theme.Primary
            end)
            btn.MouseLeave:Connect(function()
                holder.BackgroundColor3 = cfg.Danger and Color3.fromRGB(60, 25, 25) or Theme.Surface
            end)
            btn.MouseButton1Click:Connect(function()
                if cfg.Callback then pcall(cfg.Callback) end
            end)

            return btn
        end

        return tab
    end

    return Window
end

getgenv().BetaX_Embedded_UI = UI
_G.BetaX_Embedded_UI = UI

return UI