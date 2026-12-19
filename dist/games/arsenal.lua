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