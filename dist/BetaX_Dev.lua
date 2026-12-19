-- BetaX DEV BUNDLE • 2026-12-19T22:14:20.625Z
-- Cole tudo isso no executor para testar

-- === BetaXUI (embutido) ===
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
    Text     = Color3.fromRGB(240, 240, 250),
    TextDim  = Color3.fromRGB(150, 155, 170),
    Font     = Enum.Font.GothamMedium,
    FontBold = Enum.Font.GothamBold,
}

local UI = {}
UI.__index = UI
UI.Theme = Theme

local function corner(parent, radius)
    local c = Instance.new("UICorner", parent)
    c.CornerRadius = UDim.new(0, radius)
    return c
end

-- ============================================================
-- NOTIFICATIONS
-- ============================================================

local activeNotifs = {}

function UI.notify(title, content, duration, isError)
    if not UI._gui then return end
    duration = duration or 4
    local idx = #activeNotifs

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 260, 0, 62)
    frame.Position = UDim2.new(1, 20, 0, 80 + idx * 72)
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
        TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        { Position = UDim2.new(1, -280, 0, 80 + idx * 72) }
    ):Play()

    delay(duration, function()
        for i, n in ipairs(activeNotifs) do
            if n == frame then
                table.remove(activeNotifs, i)
                break
            end
        end
        if not frame or not frame.Parent then return end
        TweenService:Create(
            frame,
            TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
            { Position = UDim2.new(1, 20, 0, frame.Position.Y.Offset) }
        ):Play()
        wait(0.35)
        if frame and frame.Parent then frame:Destroy() end
    end)
end

-- ============================================================
-- UI BUILDER
-- ============================================================

function UI.new(state, keybindModule)
    local self = setmetatable({}, UI)
    self.state = state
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
    header.Size = UDim2.new(1, 0, 0, 45)
    header.BackgroundColor3 = Theme.Surface
    header.BorderSizePixel = 0
    corner(header, 12)

    local fix = Instance.new("Frame", header)
    fix.Size = UDim2.new(1, 0, 0, 12)
    fix.Position = UDim2.new(0, 0, 1, -12)
    fix.BackgroundColor3 = Theme.Surface
    fix.BorderSizePixel = 0

    local title = Instance.new("TextLabel", header)
    title.Size = UDim2.new(1, -100, 0, 22)
    title.Position = UDim2.new(0, 20, 0, 4)
    title.BackgroundTransparency = 1
    title.Font = Theme.FontBold
    title.Text = "BETAX"
    title.TextColor3 = Theme.Primary
    title.TextSize = 15
    title.TextXAlignment = Enum.TextXAlignment.Left

    local sub = Instance.new("TextLabel", header)
    sub.Size = UDim2.new(1, -100, 0, 18)
    sub.Position = UDim2.new(0, 20, 0, 23)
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
    sidebar.Size = UDim2.new(0, 140, 1, -60)
    sidebar.Position = UDim2.new(0, 10, 0, 55)
    sidebar.BackgroundColor3 = Theme.Surface
    sidebar.BorderSizePixel = 0
    corner(sidebar, 10)
    self.sidebar = sidebar

    local content = Instance.new("Frame", frame)
    content.Size = UDim2.new(1, -170, 1, -65)
    content.Position = UDim2.new(0, 160, 0, 55)
    content.BackgroundTransparency = 1
    self.content = content

    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            self.drag = {
                input = input,
                start = input.Position,
                frameStart = frame.Position,
            }
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if self.drag and input == self.drag.input then
            local d = input.Position - self.drag.start
            frame.Position = UDim2.new(
                self.drag.frameStart.X.Scale, self.drag.frameStart.X.Offset + d.X,
                self.drag.frameStart.Y.Scale, self.drag.frameStart.Y.Offset + d.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if self.drag and input == self.drag.input then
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
    if v then
        self.frame.Size = UDim2.new(0, 620, 0, 45)
    else
        self.frame.Size = UDim2.new(0, 620, 0, 480)
    end
end

function UI:setSubtitle(text)
    if self.subtitle then self.subtitle.Text = text end
end

function UI:addTab(id, name, icon)
    local tab = { id = id, name = name }
    local state = self.state
    local keybind = self.keybind

    local btn = Instance.new("TextButton", self.sidebar)
    btn.Size = UDim2.new(1, -16, 0, 38)
    btn.Position = UDim2.new(0, 8, 0, 8 + #self.tabs * 44)
    btn.BackgroundColor3 = Theme.Surface
    btn.BorderSizePixel = 0
    btn.Text = "  " .. icon .. "   " .. name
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
    pad.Size = UDim2.new(1, 0, 0, 10)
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

    function tab:toggle(label, featureId, opts)
        opts = opts or {}
        local f = state:get(featureId)
        if not f then
            f = state:register(featureId, {
                kind = "toggle",
                default = opts.default or false,
                onToggle = opts.onToggle,
                keybind = opts.keybind,
                label = label,
            })
        end

        local holder = Instance.new("Frame", container)
        holder.Size = UDim2.new(1, -10, 0, 36)
        holder.BackgroundColor3 = Theme.Surface
        holder.BorderSizePixel = 0
        corner(holder, 6)

        local lbl = Instance.new("TextLabel", holder)
        lbl.Size = UDim2.new(0.5, 0, 1, 0)
        lbl.Position = UDim2.new(0, 12, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Theme.Font
        lbl.TextSize = 12
        lbl.TextColor3 = Theme.Text
        lbl.Text = label
        lbl.TextXAlignment = Enum.TextXAlignment.Left

        local keyBtn = Instance.new("TextButton", holder)
        keyBtn.Size = UDim2.new(0, 50, 0, 22)
        keyBtn.Position = UDim2.new(0.55, 0, 0.5, -11)
        keyBtn.BackgroundColor3 = state.keybinds[featureId] and Theme.Primary or Theme.Surface2
        keyBtn.Text = state.keybinds[featureId] or "key"
        keyBtn.Font = Theme.FontBold
        keyBtn.TextSize = 11
        keyBtn.TextColor3 = state.keybinds[featureId] and Theme.Text or Theme.TextDim
        keyBtn.AutoButtonColor = false
        corner(keyBtn, 6)

        local tglBtn = Instance.new("TextButton", holder)
        tglBtn.Size = UDim2.new(0, 50, 0, 22)
        tglBtn.Position = UDim2.new(1, -58, 0.5, -11)
        tglBtn.BackgroundColor3 = f.enabled and Theme.Success or Theme.Surface2
        tglBtn.Text = f.enabled and "ON" or "OFF"
        tglBtn.Font = Theme.FontBold
        tglBtn.TextSize = 11
        tglBtn.TextColor3 = Theme.Text
        tglBtn.AutoButtonColor = false
        corner(tglBtn, 6)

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

    function tab:slider(label, min, max, default, featureId, opts)
        opts = opts or {}
        local f = state:get(featureId)
        if not f then
            f = state:register(featureId, {
                kind = "slider",
                value = default,
                onValue = opts.onValue,
                keybind = opts.keybind,
                label = label,
            })
        end

        local holder = Instance.new("Frame", container)
        holder.Size = UDim2.new(1, -10, 0, 44)
        holder.BackgroundColor3 = Theme.Surface
        holder.BorderSizePixel = 0
        corner(holder, 6)

        local lbl = Instance.new("TextLabel", holder)
        lbl.Size = UDim2.new(0.6, 0, 0, 18)
        lbl.Position = UDim2.new(0, 12, 0, 4)
        lbl.BackgroundTransparency = 1
        lbl.Font = Theme.Font
        lbl.TextSize = 11
        lbl.TextColor3 = Theme.Text
        lbl.Text = label
        lbl.TextXAlignment = Enum.TextXAlignment.Left

        local valLbl = Instance.new("TextLabel", holder)
        valLbl.Size = UDim2.new(0.35, 0, 0, 18)
        valLbl.Position = UDim2.new(0.6, 0, 0, 4)
        valLbl.BackgroundTransparency = 1
        valLbl.Font = Theme.FontBold
        valLbl.TextSize = 11
        valLbl.TextColor3 = Theme.Primary
        valLbl.Text = tostring(f.value or default)
        valLbl.TextXAlignment = Enum.TextXAlignment.Right

        local barBg = Instance.new("Frame", holder)
        barBg.Size = UDim2.new(1, -24, 0, 5)
        barBg.Position = UDim2.new(0, 12, 0, 30)
        barBg.BackgroundColor3 = Theme.Surface2
        barBg.BorderSizePixel = 0
        corner(barBg, 999)

        local rel = ((f.value or default) - min) / (max - min)
        local fill = Instance.new("Frame", barBg)
        fill.Size = UDim2.new(rel, 0, 1, 0)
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
            local raw = (x - p.X) / s.X
            if raw < 0 then raw = 0 end
            if raw > 1 then raw = 1 end
            local v = math.floor(min + (max - min) * raw)
            fill.Size = UDim2.new(raw, 0, 1, 0)
            valLbl.Text = tostring(v)
            state:setValue(featureId, v)
        end

        click.MouseButton1Down:Connect(function()
            dragging = true
            update(UserInputService:GetMouseLocation().X)
        end)

        UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then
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
                local v = state:getValue(featureId)
                valLbl.Text = tostring(v)
                fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
            end,
        }
        self.handles[featureId] = handle
        return handle
    end

    function tab:button(label, callback, opts)
        opts = opts or {}
        local featureId = opts.id

        if featureId then
            state:register(featureId, {
                kind = "action",
                onToggle = callback,
                keybind = opts.keybind,
                label = label,
            })

            local holder = Instance.new("Frame", container)
            holder.Size = UDim2.new(1, -10, 0, 36)
            holder.BackgroundColor3 = Theme.Surface
            holder.BorderSizePixel = 0
            corner(holder, 6)

            local btn = Instance.new("TextButton", holder)
            btn.Size = UDim2.new(1, -64, 1, 0)
            btn.BackgroundTransparency = 1
            btn.Text = label
            btn.Font = Theme.Font
            btn.TextColor3 = Theme.Text
            btn.TextSize = 12
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.Position = UDim2.new(0, 12, 0, 0)
            btn.AutoButtonColor = false

            btn.MouseButton1Click:Connect(function()
                if callback then pcall(callback) end
            end)

            if opts.keybind then
                local kBtn = Instance.new("TextButton", holder)
                kBtn.Size = UDim2.new(0, 50, 0, 22)
                kBtn.Position = UDim2.new(1, -58, 0.5, -11)
                kBtn.BackgroundColor3 = Theme.Primary
                kBtn.Text = opts.keybind
                kBtn.Font = Theme.FontBold
                kBtn.TextSize = 11
                kBtn.TextColor3 = Theme.Text
                kBtn.AutoButtonColor = false
                corner(kBtn, 6)

                kBtn.MouseButton1Click:Connect(function()
                    if keybind then
                        keybind.startRecording(featureId, self, state)
                    end
                end)

                self.handles[featureId] = {
                    id = featureId,
                    keyBtn = kBtn,
                    setKeybind = function(key)
                        state.keybinds[featureId] = key
                        kBtn.Text = key or "key"
                        kBtn.BackgroundColor3 = key and Theme.Primary or Theme.Surface2
                    end,
                }
            end
            return btn
        end

        local btn = Instance.new("TextButton", container)
        btn.Size = UDim2.new(1, -10, 0, 34)
        btn.BackgroundColor3 = opts.style == "danger" and Color3.fromRGB(60, 25, 25) or Theme.Surface
        btn.BorderSizePixel = 0
        btn.Text = label
        btn.Font = Theme.Font
        btn.TextColor3 = opts.style == "danger" and Theme.Danger or Theme.Text
        btn.TextSize = 12
        btn.AutoButtonColor = false
        corner(btn, 6)

        btn.MouseEnter:Connect(function()
            btn.BackgroundColor3 = opts.style == "danger"
                and Color3.fromRGB(80, 30, 30) or Theme.Primary
        end)
        btn.MouseLeave:Connect(function()
            btn.BackgroundColor3 = opts.style == "danger"
                and Color3.fromRGB(60, 25, 25) or Theme.Surface
        end)
        btn.MouseButton1Click:Connect(function()
            if callback then pcall(callback) end
        end)
        return btn
    end

    function tab:label(text, color)
        local lbl = Instance.new("TextLabel", container)
        lbl.Size = UDim2.new(1, -10, 0, 18)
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

function UI:syncAll()
    for _, h in pairs(self.handles) do
        if h.sync then h.sync() end
    end
end

function UI:destroy()
    if self.gui then
        self.gui:Destroy()
        UI._gui = nil
    end
end

return UI
end)()

-- === Arsenal (embutido) ===
getgenv().BetaX_Embedded_GAME_NAME = "arsenal"
getgenv().BetaX_Embedded_GAME_SOURCE = [==========[
-- ============================================================
-- arsenal.lua
-- ============================================================

return function(BetaX)
    local RunService = game:GetService("RunService")
    local UIS        = game:GetService("UserInputService")
    local Players    = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local VirtualInputManager = game:GetService("VirtualInputManager")

    local LocalPlayer = Players.LocalPlayer
    local Camera      = workspace.CurrentCamera

    local State  = BetaX.State
    local Entity = BetaX.Entity
    local Notify = BetaX.Notify
    local Config = BetaX.Config
    local UI     = BetaX.UI

    Entity.teamMode = "ffa"

    local combatTab   = UI:addTab("combat",   "Combat",   "C")
    local weaponTab   = UI:addTab("weapons",  "Weapon",   "W")
    local moveTab     = UI:addTab("movement", "Movement", "M")
    local visualTab   = UI:addTab("visuals",  "Visuals",  "V")
    local settingsTab = UI:addTab("settings", "Settings", "S")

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
    -- COMBAT
    -- ========================================================

    combatTab:toggle("Silent Aim", "silentAim", {
        keybind = "X",
        label = "Silent Aim",
    })
    combatTab:slider("Silent FOV", 30, 300, 120, "silentFov")
    combatTab:toggle("Aim Lock", "aimLock")
    combatTab:toggle("Aimbot", "aimbot")

    local silentHolding = false
    local silentTarget  = nil
    local silentOriginalCam = nil

    local function closestHeadInFov(fovPx)
        local m = UIS:GetMouseLocation()
        local closest, best = nil, fovPx
        for _, p in ipairs(Players:GetPlayers()) do
            if Entity.isEnemy(p) then
                local head = Entity.getHead(p)
                if head then
                    local sp, onScreen = Camera:WorldToViewportPoint(head.Position)
                    if onScreen then
                        local dx = sp.X - m.X
                        local dy = sp.Y - m.Y
                        local d = math.sqrt(dx * dx + dy * dy)
                        if d < best then
                            best = d
                            closest = p
                        end
                    end
                end
            end
        end
        return closest
    end

    UIS.InputBegan:Connect(function(input, gp)
        if gp or State.unloaded then return end
        if not State:isEnabled("silentAim") then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

        silentOriginalCam = Camera.CFrame
        local target = closestHeadInFov(State:getValue("silentFov") or 120)
        if not target then return end

        silentTarget = target
        silentHolding = true
    end)

    UIS.InputEnded:Connect(function(input, gp)
        if gp or State.unloaded then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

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

    local hitboxSaved = {}

    local function restorePlayer(p)
        local saved = hitboxSaved[p]
        if not saved then return end
        for part, size in pairs(saved) do
            if part and part.Parent then
                pcall(function() part.Size = size end)
            end
        end
        hitboxSaved[p] = nil
    end

    local function restoreAllHitboxes()
        for p in pairs(hitboxSaved) do
            restorePlayer(p)
        end
        hitboxSaved = {}
    end

    local function saveOriginal(p, part)
        if not hitboxSaved[p] then hitboxSaved[p] = {} end
        if not hitboxSaved[p][part] then
            hitboxSaved[p][part] = part.Size
        end
    end

    local function expandPlayer(p, size)
        local head = Entity.getHead(p)
        if head then
            saveOriginal(p, head)
            local base = hitboxSaved[p][head]
            head.Size = Vector3.new(
                base.X * size,
                base.Y * math.min(size, 4),
                base.Z * size
            )
            head.Transparency = 0.7
            head.CanCollide = false
        end
    end

    combatTab:toggle("Head Expander", "headExpander", {
        onToggle = function(v)
            if not v then restoreAllHitboxes() end
        end,
    })
    combatTab:slider("Head Size", 1, 8, 3, "headExpanderSize")

    BetaX:onHeartbeat(function()
        if not State:isEnabled("headExpander") then return end
        local size = State:getValue("headExpanderSize") or 3
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                if Entity.isEnemy(p) then
                    if p.Character then expandPlayer(p, size) end
                elseif hitboxSaved[p] then
                    restorePlayer(p)
                end
            end
        end
    end)

    local backstabLock = { active = false, target = nil, endTime = 0 }

    local function doBackstab()
        if State.unloaded then return end
        local myHRP = Entity.getLocalHRP()
        if not myHRP then return end

        local closest, bestD = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if Entity.isEnemy(p) then
                local hrp = Entity.getHRP(p)
                if hrp then
                    local d = (hrp.Position - myHRP.Position).Magnitude
                    if d < bestD then
                        bestD = d
                        closest = p
                    end
                end
            end
        end

        if not closest then
            Notify("Backstab", "No enemy nearby", 3, true)
            return
        end

        local targetHRP = Entity.getHRP(closest)
        if not targetHRP then return end

        myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 0, 2)
        backstabLock.active = true
        backstabLock.target = closest
        backstabLock.endTime = tick() + 0.5

        wait(0.08)
        Camera.CFrame = CFrame.new(myHRP.Position, targetHRP.Position)
        wait(0.02)

        for _ = 1, 3 do
            pcall(function()
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                wait(0.02)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            end)
            wait(0.05)
        end

        backstabLock.active = false
        backstabLock.target = nil
    end

    combatTab:button("Backstab", doBackstab, {
        id = "backstab",
        keybind = "E",
    })

    BetaX:onTick(function()
        if fovCircle then
            local m = UIS:GetMouseLocation()
            fovCircle.Position = Vector2.new(m.X, m.Y)
            if State:isEnabled("silentAim") then
                fovCircle.Visible = true
                fovCircle.Radius = (State:getValue("silentFov") or 120) / 6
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
                local t = backstabLock.target
                if t and t.Character then
                    local tHRP = Entity.getHRP(t)
                    local mHRP = Entity.getLocalHRP()
                    if tHRP and mHRP then
                        Camera.CFrame = CFrame.new(mHRP.Position, tHRP.Position)
                    end
                end
            end
        end

        if silentHolding and silentTarget and silentTarget.Character then
            local head = Entity.getHead(silentTarget)
            if head then
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position + Vector3.new(0, 0.15, 0))
            end
            return
        end

        if State:isEnabled("aimLock") then
            local myHead = Entity.getLocalHead()
            if myHead then
                local myPos = myHead.Position
                for _, p in ipairs(Players:GetPlayers()) do
                    if Entity.isEnemy(p) then
                        local head = Entity.getHead(p)
                        if head then
                            local lookVec = head.CFrame.LookVector
                            local toMe = (myPos - head.Position).Unit
                            local dot = lookVec:Dot(toMe)
                            if dot > 1 then dot = 1 end
                            if dot < -1 then dot = -1 end
                            local angle = math.deg(math.acos(dot))
                            if angle < 25 then
                                Camera.CFrame = CFrame.new(
                                    Camera.CFrame.Position,
                                    head.Position + Vector3.new(0, 0.15, 0)
                                )
                                return
                            end
                        end
                    end
                end
            end
        end

        if State:isEnabled("aimbot") then
            local m = UIS:GetMouseLocation()
            local closest, best = nil, 25
            for _, p in ipairs(Players:GetPlayers()) do
                if Entity.isEnemy(p) then
                    local head = Entity.getHead(p)
                    if head then
                        local sp, onScreen = Camera:WorldToViewportPoint(head.Position)
                        if onScreen then
                            local dx = sp.X - m.X
                            local dy = sp.Y - m.Y
                            local d = math.sqrt(dx * dx + dy * dy)
                            if d < best then
                                best = d
                                closest = p
                            end
                        end
                    end
                end
            end
            if closest then
                local head = Entity.getHead(closest)
                if head then
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
                end
            end
        end
    end)

    -- ========================================================
    -- WEAPONS
    -- ========================================================

    weaponTab:toggle("No-Recoil", "noRecoil")
    weaponTab:toggle("Rapid Fire", "rapidFire")

    local reloadOriginals = {}

    local function restoreReload()
        for v, orig in pairs(reloadOriginals) do
            pcall(function() v.Value = orig end)
        end
        reloadOriginals = {}
    end

    weaponTab:toggle("Fast Reload", "fastReload", {
        onToggle = function(v)
            if not v then restoreReload() end
        end,
    })
    weaponTab:toggle("Insta-Reload", "instaReload")

    local function patchTool(tool)
        if not tool or not tool:IsA("Tool") then return end

        if State:isEnabled("rapidFire") then
            pcall(function()
                local names = { "FireRate", "BFireRate", "RateOfFire" }
                for _, name in ipairs(names) do
                    local f = tool:FindFirstChild(name)
                    if f and (f:IsA("NumberValue") or f:IsA("IntValue")) then
                        f.Value = 0.03
                    end
                end
                local cnames = { "Cooldown", "EquipTime", "EquipCooldown", "SwapCooldown" }
                for _, name in ipairs(cnames) do
                    local f = tool:FindFirstChild(name)
                    if f and (f:IsA("NumberValue") or f:IsA("IntValue")) then
                        f.Value = 0
                    end
                end
            end)
        end

        if State:isEnabled("noRecoil") then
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

        if State:isEnabled("instaReload") then
            pcall(function()
                for _, d in ipairs(tool:GetDescendants()) do
                    if d:IsA("NumberValue") or d:IsA("IntValue") then
                        if d.Name:lower():find("reload") then
                            d.Value = 0
                        end
                    end
                end
            end)
        elseif State:isEnabled("fastReload") then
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
    end

    BetaX:onHeartbeat(function()
        if not (State:isEnabled("rapidFire") or State:isEnabled("noRecoil")
            or State:isEnabled("fastReload") or State:isEnabled("instaReload")) then
            return
        end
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
    end)

    -- ========================================================
    -- MOVEMENT
    -- ========================================================

    moveTab:toggle("Speed", "speed", {
        onToggle = function(v)
            if not v then
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then hum.WalkSpeed = 16 end
            end
        end,
    })

    local airJumpConn = nil

    local function startAirJump()
        if airJumpConn then airJumpConn:Disconnect() end
        local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local hum = char:WaitForChild("Humanoid")
        hum.JumpPower = 70
        airJumpConn = UIS.JumpRequest:Connect(function()
            if State.unloaded then return end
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

    moveTab:toggle("Air Jump", "airJump", {
        onToggle = function(v)
            if v then startAirJump() else stopAirJump() end
        end,
    })

    BetaX:onTick(function()
        if not State:isEnabled("speed") then return end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.WalkSpeed ~= 50 then
            hum.WalkSpeed = 50
        end
    end)

    -- ========================================================
    -- VISUALS
    -- ========================================================

    local espData = {}

    local function clearAllESP()
        for p in pairs(espData) do
            local d = espData[p]
            if d then
                if d.chams then d.chams:Destroy() end
                local keys = { "box", "name", "distance", "health", "tracer" }
                for _, k in ipairs(keys) do
                    local dr = d[k]
                    if dr and dr.Remove then
                        pcall(function() dr:Remove() end)
                    end
                end
            end
            espData[p] = nil
        end
        espData = {}
    end

    visualTab:toggle("ESP", "esp", {
        onToggle = function(v)
            if not v then clearAllESP() end
        end,
    })
    visualTab:slider("Max Distance", 100, 10000, 500, "espMaxDistance")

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
        if espData[p] then return end
        if not p.Character then return end

        local chams = Instance.new("Highlight")
        chams.Adornee = p.Character
        chams.FillColor = Color3.fromRGB(255, 60, 60)
        chams.FillTransparency = 0.6
        chams.OutlineColor = Color3.fromRGB(255, 255, 255)
        chams.OutlineTransparency = 0.3
        chams.Parent = p.Character

        espData[p] = {
            chams    = chams,
            box      = newDrawing("Square", { Thickness = 1.5, Color = Color3.fromRGB(0, 200, 255), Filled = false, Transparency = 1 }),
            name     = newDrawing("Text",   { Size = 14, Center = true, Outline = true, Color = Color3.fromRGB(255, 255, 255) }),
            distance = newDrawing("Text",   { Size = 12, Center = true, Outline = true, Color = Color3.fromRGB(0, 200, 255) }),
            health   = newDrawing("Line",   { Thickness = 3, Color = Color3.fromRGB(0, 255, 0) }),
            tracer   = newDrawing("Line",   { Thickness = 1.2, Color = Color3.fromRGB(0, 200, 255) }),
        }
    end

    local function hideESP(p)
        local d = espData[p]
        if not d then return end
        local keys = { "box", "name", "distance", "health", "tracer" }
        for _, k in ipairs(keys) do
            if d[k] then d[k].Visible = false end
        end
        if d.chams then d.chams.Enabled = false end
    end

    local function removeESP(p)
        local d = espData[p]
        if not d then return end
        if d.chams then d.chams:Destroy() end
        local keys = { "box", "name", "distance", "health", "tracer" }
        for _, k in ipairs(keys) do
            local dr = d[k]
            if dr and dr.Remove then
                pcall(function() dr:Remove() end)
            end
        end
        espData[p] = nil
    end

    local function updateESP(p)
        local d = espData[p]
        if not d then return end
        if not State:isEnabled("esp") or not Entity.isEnemy(p) then
            hideESP(p)
            return
        end

        local char = p.Character
        if not char then hideESP(p); return end

        local hum = char:FindFirstChildOfClass("Humanoid")
        local head = Entity.getHead(p)
        local hrp  = Entity.getHRP(p)
        if not hum or hum.Health <= 0 or not head or not hrp then
            hideESP(p)
            return
        end

        local myHRP = Entity.getLocalHRP()
        if not myHRP then return end

        local dist = math.floor((head.Position - myHRP.Position).Magnitude)
        local maxDist = State:getValue("espMaxDistance") or 500
        if dist > maxDist then
            hideESP(p)
            return
        end

        if d.chams then d.chams.Enabled = true end

        local headSp, headOn = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
        local hrpSp, hrpOn   = Camera:WorldToViewportPoint(hrp.Position)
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
            local hr = hum.Health / hum.MaxHealth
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
    end

    BetaX:onTick(function()
        if not State:isEnabled("esp") then return end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                if not espData[p] then createESP(p) end
                updateESP(p)
            end
        end
    end)

    Players.PlayerRemoving:Connect(function(p)
        removeESP(p)
    end)

    -- ========================================================
    -- SETTINGS
    -- ========================================================

    settingsTab:label("Configuration")
    settingsTab:button("Save Config", function()
        local ok = Config.save(State, "arsenal")
        if ok then
            Notify("Config", "Settings saved", 3, false)
        else
            Notify("Error", "Executor does not support writefile", 3, true)
        end
    end)
    settingsTab:button("Load Config", function()
        local ok, err = Config.load(State, "arsenal")
        if ok then
            for id, h in pairs(UI.handles) do
                if h.setKeybind then
                    h.setKeybind(State.keybinds[id])
                end
            end
            UI:syncAll()
            for id, f in pairs(State.features) do
                if f.onToggle and f.enabled then
                    pcall(f.onToggle, true)
                end
            end
            Notify("Config", "Settings loaded", 3, false)
        else
            Notify("Error", "Config: " .. tostring(err), 3, true)
        end
    end)
    settingsTab:label(" ")
    settingsTab:label("Info")
    settingsTab:label("K = Minimize UI")
    settingsTab:label("Each feature has its own keybind")
    settingsTab:button("Unload Script", function()
        if getgenv().BetaX_Unload then
            getgenv().BetaX_Unload()
        end
    end, { style = "danger" })

    -- ========================================================
    -- UNLOAD CLEANUP
    -- ========================================================

    BetaX:onUnload(function()
        restoreAllHitboxes()
        clearAllESP()
        restoreReload()
        if fovCircle and fovCircle.Remove then
            pcall(function() fovCircle:Remove() end)
        end
        stopAirJump()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 end
        if silentOriginalCam then
            Camera.CFrame = silentOriginalCam
            silentOriginalCam = nil
        end
    end)

    print("[BetaX] Arsenal loaded.")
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
    self.features[id] = {
        id       = id,
        enabled  = opts.default or false,
        value    = opts.value,
        onToggle = opts.onToggle,
        onValue  = opts.onValue,
        kind     = opts.kind or "toggle",
        label    = opts.label or id,
    }
    if opts.keybind then
        self.keybinds[id] = opts.keybind
    end
    if opts.label then
        self.labels[id] = opts.label
    end
    return self.features[id]
end

function State:get(id)
    return self.features[id]
end

function State:isEnabled(id)
    local f = self.features[id]
    return f and f.enabled or false
end

function State:setEnabled(id, v, silent)
    local f = self.features[id]
    if not f or f.enabled == v then return end
    f.enabled = v
    if not silent and f.onToggle then
        pcall(f.onToggle, v)
    end
end

function State:toggle(id, silent)
    local f = self.features[id]
    if not f then return end
    self:setEnabled(id, not f.enabled, silent)
end

function State:getValue(id)
    local f = self.features[id]
    return f and f.value
end

function State:setValue(id, v, silent)
    local f = self.features[id]
    if not f then return end
    f.value = v
    if not silent and f.onValue then
        pcall(f.onValue, v)
    end
end

function State:trigger(id)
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

-- ============================================================
-- CONFIG
-- ============================================================

local Config = {}

local function configFile(gameName)
    return "BetaX_" .. (gameName or "global") .. ".json"
end

function Config.save(state, gameName)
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

-- ============================================================
-- KEYBINDS
-- ============================================================

local Keybind = { recordingFor = nil }

function Keybind.bind(state, ui, notifyFn)
    UserInputService.InputBegan:Connect(function(input, gp)
        if gp or state.unloaded then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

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
                    else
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

spawn(function()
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